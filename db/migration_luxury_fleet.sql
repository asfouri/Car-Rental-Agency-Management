-- Upgrade an existing 60-car AutoLoc demo fleet to the luxury catalogue.
-- Vehicle ids and category ids stay the same so rentals, reservations and
-- maintenance records remain attached to the correct fleet entries.
USE car_rental_agency;
START TRANSACTION;

UPDATE vehicle_categories SET
    name = CASE id
        WHEN 1 THEN 'Berline Prestige'
        WHEN 2 THEN 'Berline Premium'
        WHEN 3 THEN 'Sport & Grand Tourisme'
        WHEN 4 THEN 'SUV Prestige'
        WHEN 5 THEN 'Van & Aventure Premium'
        ELSE name
    END,
    description = CASE id
        WHEN 1 THEN 'Grandes berlines haut de gamme, confort et élégance'
        WHEN 2 THEN 'Berlines premium et électriques pour la ville'
        WHEN 3 THEN 'Coupés sportifs et voitures de grand tourisme'
        WHEN 4 THEN 'SUV haut de gamme pour voyager avec confort'
        WHEN 5 THEN 'Vans de luxe et 4x4 premium spacieux'
        ELSE description
    END
WHERE id BETWEEN 1 AND 5;

UPDATE vehicles SET
    brand = CASE
        WHEN id BETWEEN 1 AND 4 THEN 'Mercedes-Benz'
        WHEN id BETWEEN 5 AND 8 THEN 'BMW'
        WHEN id BETWEEN 9 AND 12 THEN 'Audi'
        WHEN id BETWEEN 13 AND 16 THEN 'Porsche'
        WHEN id BETWEEN 17 AND 20 THEN 'Mercedes-Benz'
        WHEN id BETWEEN 21 AND 24 THEN 'BMW'
        WHEN id BETWEEN 25 AND 27 THEN 'Audi'
        WHEN id BETWEEN 28 AND 32 THEN 'Tesla'
        WHEN id BETWEEN 33 AND 36 THEN 'Porsche'
        WHEN id BETWEEN 37 AND 40 THEN 'Maserati'
        WHEN id BETWEEN 41 AND 44 THEN 'Jaguar'
        WHEN id BETWEEN 45 AND 48 THEN 'Land Rover'
        WHEN id BETWEEN 49 AND 52 THEN 'Porsche'
        WHEN id BETWEEN 53 AND 57 THEN 'Mercedes-Benz'
        WHEN id BETWEEN 58 AND 60 THEN 'Land Rover'
        ELSE brand
    END,
    model = CASE
        WHEN id BETWEEN 1 AND 4 THEN 'S-Class'
        WHEN id BETWEEN 5 AND 8 THEN '7 Series'
        WHEN id BETWEEN 9 AND 12 THEN 'A8'
        WHEN id BETWEEN 13 AND 16 THEN 'Panamera'
        WHEN id BETWEEN 17 AND 20 THEN 'E-Class'
        WHEN id BETWEEN 21 AND 24 THEN '5 Series'
        WHEN id BETWEEN 25 AND 27 THEN 'A6'
        WHEN id BETWEEN 28 AND 32 THEN 'Model S'
        WHEN id BETWEEN 33 AND 36 THEN '911'
        WHEN id BETWEEN 37 AND 40 THEN 'GranTurismo'
        WHEN id BETWEEN 41 AND 44 THEN 'F-Type'
        WHEN id BETWEEN 45 AND 48 THEN 'Range Rover Sport'
        WHEN id BETWEEN 49 AND 52 THEN 'Cayenne'
        WHEN id BETWEEN 53 AND 54 THEN 'GLE'
        WHEN id BETWEEN 55 AND 57 THEN 'V-Class'
        WHEN id BETWEEN 58 AND 60 THEN 'Defender 110'
        ELSE model
    END,
    category_id = CASE
        WHEN id BETWEEN 1 AND 16 THEN 1
        WHEN id BETWEEN 17 AND 32 THEN 2
        WHEN id BETWEEN 33 AND 44 THEN 3
        WHEN id BETWEEN 45 AND 54 THEN 4
        WHEN id BETWEEN 55 AND 60 THEN 5
        ELSE category_id
    END,
    fuel_type = CASE
        WHEN id BETWEEN 1 AND 8 THEN 'HYBRID'
        WHEN id BETWEEN 9 AND 12 THEN 'PETROL'
        WHEN id BETWEEN 13 AND 16 THEN 'HYBRID'
        WHEN id BETWEEN 17 AND 27 THEN 'HYBRID'
        WHEN id BETWEEN 28 AND 32 THEN 'ELECTRIC'
        WHEN id BETWEEN 33 AND 44 THEN 'PETROL'
        WHEN id BETWEEN 45 AND 54 THEN 'HYBRID'
        WHEN id BETWEEN 55 AND 60 THEN 'DIESEL'
        ELSE fuel_type
    END,
    gearbox = 'AUTOMATIC',
    seats = CASE
        WHEN id BETWEEN 33 AND 36 OR id BETWEEN 37 AND 40 THEN 4
        WHEN id BETWEEN 41 AND 44 THEN 2
        WHEN id BETWEEN 55 AND 60 THEN 7
        ELSE 5
    END,
    daily_rate = CASE
        WHEN id BETWEEN 1 AND 4 THEN 3400
        WHEN id BETWEEN 5 AND 8 THEN 3200
        WHEN id BETWEEN 9 AND 12 THEN 3000
        WHEN id BETWEEN 13 AND 16 THEN 3600
        WHEN id BETWEEN 17 AND 20 THEN 2500
        WHEN id BETWEEN 21 AND 24 THEN 2400
        WHEN id BETWEEN 25 AND 27 THEN 2300
        WHEN id BETWEEN 28 AND 32 THEN 2800
        WHEN id BETWEEN 33 AND 36 THEN 4200
        WHEN id BETWEEN 37 AND 40 THEN 4000
        WHEN id BETWEEN 41 AND 44 THEN 3800
        WHEN id BETWEEN 45 AND 48 THEN 3500
        WHEN id BETWEEN 49 AND 52 THEN 3300
        WHEN id BETWEEN 53 AND 54 THEN 3100
        WHEN id BETWEEN 55 AND 57 THEN 2900
        WHEN id BETWEEN 58 AND 60 THEN 3200
        ELSE daily_rate
    END + CASE MOD(id, 3) WHEN 0 THEN -100 WHEN 1 THEN 0 ELSE 100 END
WHERE id BETWEEN 1 AND 60;

COMMIT;
