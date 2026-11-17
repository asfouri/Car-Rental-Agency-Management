-- AutoLoc demonstration history. Run after seed_base_data.sql on a demo database.
-- Generates 106 complete weeks, with category/season, weekend and customer patterns.
USE car_rental_agency;
SET NAMES utf8mb4;

DROP PROCEDURE IF EXISTS autoloc_seed_history;
DELIMITER //
CREATE PROCEDURE autoloc_seed_history()
BEGIN
    DECLARE week_index INT DEFAULT 0;
    DECLARE category INT;
    DECLARE slot INT;
    DECLARE weekly_count INT;
    DECLARE vehicle_offset INT;
    DECLARE fleet_size INT;
    DECLARE vehicle BIGINT;
    DECLARE customer BIGINT;
    DECLARE agent BIGINT;
    DECLARE reservation BIGINT;
    DECLARE rental BIGINT;
    DECLARE item BIGINT;
    DECLARE mileage INT;
    DECLARE day_offset INT;
    DECLARE rental_days INT;
    DECLARE late_days INT;
    DECLARE current_monday DATE;
    DECLARE week_start DATE;
    DECLARE pickup_day DATE;
    DECLARE planned_return DATE;
    DECLARE actual_return DATE;
    DECLARE return_time DATETIME;
    DECLARE daily_rate DECIMAL(10,2);
    DECLARE equipment_price DECIMAL(10,2);
    DECLARE rental_total DECIMAL(12,2);
    DECLARE extras DECIMAL(12,2);
    DECLARE late_fee DECIMAL(12,2);
    DECLARE subtotal DECIMAL(12,2);
    DECLARE vat DECIMAL(12,2);
    DECLARE vat_rate DECIMAL(5,2);
    DECLARE late_rate DECIMAL(6,2);
    DECLARE currency CHAR(3);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF EXISTS (SELECT 1 FROM reservations LIMIT 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seed requires an empty demo reservation table';
    END IF;
    IF (SELECT COUNT(*) FROM users WHERE id BETWEEN 6 AND 305) <> 300
        OR (SELECT COUNT(*) FROM vehicle_categories WHERE id BETWEEN 1 AND 5) <> 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Import seed_base_data.sql before generating history';
    END IF;

    SET current_monday = DATE_SUB(CURRENT_DATE(), INTERVAL WEEKDAY(CURRENT_DATE()) DAY);
    SELECT vat_rate_pct, late_fee_rate_pct, currency_code INTO vat_rate, late_rate, currency
    FROM app_settings WHERE id = 1;

    START TRANSACTION;
    WHILE week_index < 106 DO
        SET week_start = DATE_ADD(DATE_SUB(current_monday, INTERVAL 106 WEEK), INTERVAL week_index WEEK);
        SET category = 1;
        WHILE category <= 5 DO
            -- Economy and city cars have steady demand. SUV demand peaks in summer
            -- and utility demand rises near year-end.
            SET weekly_count = CASE category
                WHEN 1 THEN 3 + MOD(week_index, 2)
                WHEN 2 THEN 3 + MOD(week_index + 1, 3)
                WHEN 3 THEN 2 + MOD(week_index, 3)
                WHEN 4 THEN 2 + IF(MONTH(week_start) BETWEEN 6 AND 8, 4, 0) + MOD(week_index, 2)
                ELSE 2 + IF(MONTH(week_start) IN (11, 12), 2, 0)
            END;
            SELECT COUNT(*) INTO fleet_size FROM vehicles
            WHERE category_id = category AND status = 'AVAILABLE' AND is_active = TRUE;
            IF fleet_size < weekly_count THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Demo fleet has too few available vehicles';
            END IF;
            SET slot = 0;
            WHILE slot < weekly_count DO
                SET vehicle_offset = MOD(week_index + slot, fleet_size);
                SELECT v.id, v.daily_rate, v.current_mileage INTO vehicle, daily_rate, mileage
                FROM vehicles v WHERE v.category_id = category AND v.status = 'AVAILABLE' AND v.is_active = TRUE
                ORDER BY v.id LIMIT vehicle_offset, 1;

                -- Economy/city groups reuse frequent customers. Other groups draw
                -- from the wider customer base. Most departures fall Thursday–Saturday.
                SET customer = 6 + IF(category <= 2, MOD(week_index * 11 + slot * 7 + category, 75),
                    75 + MOD(week_index * 23 + slot * 13 + category, 225));
                SET agent = 2 + MOD(week_index + slot + category, 3);
                SET day_offset = IF(MOD(week_index + slot + category, 4) = 0, MOD(slot + week_index, 3),
                    3 + MOD(slot + category, 3));
                SET late_days = IF(day_offset < 5 AND MOD(week_index * 7 + slot * 5 + category * 3, 17) = 0, 1, 0);
                SET rental_days = LEAST(1 + MOD(week_index + slot + category, 4), 6 - day_offset - late_days);
                SET pickup_day = DATE_ADD(week_start, INTERVAL day_offset DAY);
                SET planned_return = DATE_ADD(pickup_day, INTERVAL rental_days DAY);
                SET actual_return = DATE_ADD(planned_return, INTERVAL late_days DAY);
                SET return_time = TIMESTAMP(actual_return, '17:00:00');

                INSERT INTO reservations (customer_id, vehicle_id, pickup_date, planned_return_date,
                    vehicle_daily_rate, status, created_at)
                VALUES (customer, vehicle, pickup_day, planned_return, daily_rate, 'COMPLETED',
                    TIMESTAMP(DATE_SUB(pickup_day, INTERVAL 5 DAY), '10:00:00'));
                SET reservation = LAST_INSERT_ID();

                SET extras = 0;
                IF MOD(week_index + slot, 3) = 0 OR (category = 4 AND MOD(slot, 2) = 0) THEN
                    SET item = IF(category = 4, 1, 1 + MOD(week_index + slot + category, 3));
                    SELECT daily_price INTO equipment_price FROM equipment WHERE id = item;
                    INSERT INTO reservation_equipment (reservation_id, equipment_id, quantity, booked_daily_price)
                    VALUES (reservation, item, 1, equipment_price);
                    SET extras = equipment_price * rental_days;
                END IF;

                -- Mileages grow chronologically and finish below the current demo odometer.
                SET mileage = GREATEST(0, mileage - (106 - week_index) * 300);
                INSERT INTO rentals (reservation_id, category_id_snapshot, pickup_agent_id, return_agent_id,
                    pickup_at, returned_at, pickup_mileage, return_mileage, pickup_fuel_pct, return_fuel_pct, status, created_at)
                VALUES (reservation, category, agent, agent, TIMESTAMP(pickup_day, '09:00:00'), return_time,
                    mileage, mileage + 40 + MOD(week_index * 11 + slot * 17, 180), 100, 55 + MOD(slot * 13, 46),
                    'RETURNED', TIMESTAMP(pickup_day, '09:00:00'));
                SET rental = LAST_INSERT_ID();

                SET rental_total = rental_days * daily_rate;
                SET late_fee = ROUND(late_days * daily_rate * late_rate / 100, 2);
                SET subtotal = rental_total + extras + late_fee;
                SET vat = ROUND(subtotal * vat_rate / 100, 2);
                INSERT INTO invoices (rental_id, invoice_number, issued_at, planned_rental_days, late_days,
                    vehicle_daily_rate, rental_amount, equipment_amount, late_fee_rate_pct, late_fee_amount,
                    subtotal, vat_rate_pct, vat_amount, total_amount, currency_code)
                VALUES (rental, CONCAT('F-', rental), return_time, rental_days, late_days, daily_rate,
                    rental_total, extras, late_rate, late_fee, subtotal, vat_rate, vat, subtotal + vat, currency);

                SET slot = slot + 1;
            END WHILE;
            SET category = category + 1;
        END WHILE;
        SET week_index = week_index + 1;
    END WHILE;
    COMMIT;
END//
DELIMITER ;

CALL autoloc_seed_history();
DROP PROCEDURE autoloc_seed_history;
