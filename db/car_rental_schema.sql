-- ============================================================================
-- Car Rental Agency Management - MySQL 8.0+ schema
-- Semester project: Advanced Web Development (JEE) 2026/2027
-- Designed for Java 17 + Hibernate/JPA + DAO / Metier / Web layered architecture
-- ============================================================================
-- Run this script on a NEW database; no destructive DROP statements are used.
-- All cross-entity business rules (availability, lifecycle, invoice calculation,
-- role authorization, ML) MUST be implemented in the Java business layer.
-- Money: use DECIMAL, never FLOAT/DOUBLE.
-- Time policy: reservation intervals are [pickup_date, planned_return_date),
-- i.e. end is EXCLUSIVE; a one-day booking is Monday -> Tuesday.
-- Demo settings below are NOT statutory VAT/fee recommendations.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS car_rental_agency
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE car_rental_agency;

-- 01. Accounts and permissions ------------------------------------------------
CREATE TABLE users (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    first_name       VARCHAR(80) NOT NULL,
    last_name        VARCHAR(80) NOT NULL,
    email            VARCHAR(254) NOT NULL,
    password_hash    VARCHAR(255) NOT NULL,
    phone            VARCHAR(30) NULL,
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

CREATE TABLE roles (
    id               SMALLINT NOT NULL AUTO_INCREMENT,
    code             VARCHAR(20) NOT NULL,
    label            VARCHAR(60) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_roles_code (code)
) ENGINE=InnoDB;

-- Genuine many-to-many mapping in Hibernate: User <-> Role via user_roles.
CREATE TABLE user_roles (
    user_id          BIGINT NOT NULL,
    role_id          SMALLINT NOT NULL,
    PRIMARY KEY (user_id, role_id),
    KEY idx_user_roles_role (role_id),
    CONSTRAINT fk_user_roles_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_user_roles_role FOREIGN KEY (role_id)
        REFERENCES roles(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Only users with the CUSTOMER role should have a customer profile.
-- This cross-table rule must be validated by the metier layer.
CREATE TABLE customer_profiles (
    user_id               BIGINT NOT NULL,
    driving_licence_no    VARCHAR(80) NULL,
    licence_expiry_date   DATE NULL,
    address               VARCHAR(300) NULL,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_customer_licence (driving_licence_no),
    CONSTRAINT fk_customer_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 02. Fleet and equipment -----------------------------------------------------
CREATE TABLE vehicle_categories (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    name             VARCHAR(80) NOT NULL,
    description      VARCHAR(500) NULL,
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_categories_name (name)
) ENGINE=InnoDB;

CREATE TABLE vehicles (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    category_id      BIGINT NOT NULL,
    brand            VARCHAR(80) NOT NULL,
    model            VARCHAR(100) NOT NULL,
    licence_plate    VARCHAR(30) NOT NULL,
    fuel_type        VARCHAR(20) NOT NULL,
    gearbox          VARCHAR(20) NOT NULL,
    seats            SMALLINT NOT NULL,
    daily_rate       DECIMAL(10,2) NOT NULL,
    current_mileage  INT NOT NULL DEFAULT 0,
    photo_url        VARCHAR(500) NULL,
    status           VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    lock_version     INT NOT NULL DEFAULT 0,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_vehicles_plate (licence_plate),
    KEY idx_vehicles_catalog (category_id, fuel_type, gearbox, daily_rate, status),
    CONSTRAINT fk_vehicle_category FOREIGN KEY (category_id)
        REFERENCES vehicle_categories(id) ON DELETE RESTRICT,
    CONSTRAINT chk_vehicle_fuel CHECK (fuel_type IN
        ('PETROL','DIESEL','HYBRID','ELECTRIC','OTHER')),
    CONSTRAINT chk_vehicle_gearbox CHECK (gearbox IN ('MANUAL','AUTOMATIC')),
    CONSTRAINT chk_vehicle_seats CHECK (seats BETWEEN 1 AND 30),
    CONSTRAINT chk_vehicle_rate CHECK (daily_rate >= 0),
    CONSTRAINT chk_vehicle_mileage CHECK (current_mileage >= 0),
    CONSTRAINT chk_vehicle_status CHECK (status IN
        ('AVAILABLE','RENTED','MAINTENANCE')),
    CONSTRAINT chk_vehicle_version CHECK (lock_version >= 0)
) ENGINE=InnoDB;

CREATE TABLE maintenance_records (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    vehicle_id       BIGINT NOT NULL,
    performed_on     DATE NOT NULL,
    maintenance_type VARCHAR(100) NOT NULL,
    cost             DECIMAL(12,2) NOT NULL DEFAULT 0,
    mileage          INT NOT NULL,
    notes            TEXT NULL,
    recorded_by_id   BIGINT NULL,
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_maintenance_vehicle_date (vehicle_id, performed_on),
    KEY idx_maintenance_recorded_by (recorded_by_id),
    CONSTRAINT fk_maintenance_vehicle FOREIGN KEY (vehicle_id)
        REFERENCES vehicles(id) ON DELETE RESTRICT,
    CONSTRAINT fk_maintenance_agent FOREIGN KEY (recorded_by_id)
        REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT chk_maintenance_cost CHECK (cost >= 0),
    CONSTRAINT chk_maintenance_mileage CHECK (mileage >= 0)
) ENGINE=InnoDB;

CREATE TABLE equipment (
    id               BIGINT NOT NULL AUTO_INCREMENT,
    name             VARCHAR(100) NOT NULL,
    description      VARCHAR(500) NULL,
    daily_price      DECIMAL(10,2) NOT NULL,
    is_active        BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_equipment_name (name),
    CONSTRAINT chk_equipment_price CHECK (daily_price >= 0)
) ENGINE=InnoDB;

-- 03. Booking -----------------------------------------------------------------
CREATE TABLE reservations (
    id                        BIGINT NOT NULL AUTO_INCREMENT,
    customer_id               BIGINT NOT NULL,
    vehicle_id                BIGINT NOT NULL,
    pickup_date               DATE NOT NULL,
    planned_return_date       DATE NOT NULL,
    -- Copy the vehicle's rate at booking: historical bookings retain the quote.
    vehicle_daily_rate        DECIMAL(10,2) NOT NULL,
    status                    VARCHAR(20) NOT NULL DEFAULT 'CONFIRMED',
    created_at                DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cancelled_at              DATETIME NULL,
    cancellation_reason       VARCHAR(500) NULL,
    PRIMARY KEY (id),
    KEY idx_res_vehicle_period (vehicle_id, pickup_date, planned_return_date, status),
    KEY idx_res_customer_date (customer_id, created_at),
    CONSTRAINT fk_reservation_customer FOREIGN KEY (customer_id)
        REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT fk_reservation_vehicle FOREIGN KEY (vehicle_id)
        REFERENCES vehicles(id) ON DELETE RESTRICT,
    CONSTRAINT chk_reservation_period CHECK (planned_return_date > pickup_date),
    CONSTRAINT chk_reservation_rate CHECK (vehicle_daily_rate >= 0),
    CONSTRAINT chk_reservation_status CHECK (status IN
        ('CONFIRMED','CANCELLED','PICKED_UP','COMPLETED')),
    CONSTRAINT chk_reservation_cancel CHECK
        (status <> 'CANCELLED' OR cancelled_at IS NOT NULL)
) ENGINE=InnoDB;

-- Physical many-to-many Reservation <-> Equipment, modelled as an association
-- entity because quantity and original daily price must be preserved.
CREATE TABLE reservation_equipment (
    reservation_id        BIGINT NOT NULL,
    equipment_id          BIGINT NOT NULL,
    quantity              SMALLINT NOT NULL DEFAULT 1,
    booked_daily_price    DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (reservation_id, equipment_id),
    KEY idx_res_equipment_equipment (equipment_id),
    CONSTRAINT fk_res_equipment_reservation FOREIGN KEY (reservation_id)
        REFERENCES reservations(id) ON DELETE CASCADE,
    CONSTRAINT fk_res_equipment_equipment FOREIGN KEY (equipment_id)
        REFERENCES equipment(id) ON DELETE RESTRICT,
    CONSTRAINT chk_res_equipment_qty CHECK (quantity >= 1),
    CONSTRAINT chk_res_equipment_rate CHECK (booked_daily_price >= 0)
) ENGINE=InnoDB;

-- 04. Pick-up, return and billing --------------------------------------------
CREATE TABLE rentals (
    id                    BIGINT NOT NULL AUTO_INCREMENT,
    reservation_id        BIGINT NOT NULL,
    -- Historical category for accurate revenue-by-category reporting if a
    -- vehicle changes categories later.
    category_id_snapshot  BIGINT NOT NULL,
    pickup_agent_id       BIGINT NOT NULL,
    return_agent_id       BIGINT NULL,
    pickup_at             DATETIME NOT NULL,
    returned_at           DATETIME NULL,
    pickup_mileage        INT NOT NULL,
    return_mileage        INT NULL,
    pickup_fuel_pct       DECIMAL(5,2) NOT NULL,
    return_fuel_pct       DECIMAL(5,2) NULL,
    status                VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    notes                 TEXT NULL,
    created_at            DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_rentals_reservation (reservation_id),
    KEY idx_rentals_pickup_agent (pickup_agent_id),
    KEY idx_rentals_return_agent (return_agent_id),
    KEY idx_rentals_category (category_id_snapshot),
    KEY idx_rentals_status (status, pickup_at),
    CONSTRAINT fk_rentals_reservation FOREIGN KEY (reservation_id)
        REFERENCES reservations(id) ON DELETE RESTRICT,
    CONSTRAINT fk_rentals_category FOREIGN KEY (category_id_snapshot)
        REFERENCES vehicle_categories(id) ON DELETE RESTRICT,
    CONSTRAINT fk_rentals_pickup_agent FOREIGN KEY (pickup_agent_id)
        REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT fk_rentals_return_agent FOREIGN KEY (return_agent_id)
        REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT chk_rentals_pickup_mileage CHECK (pickup_mileage >= 0),
    CONSTRAINT chk_rentals_return_mileage CHECK
        (return_mileage IS NULL OR return_mileage >= pickup_mileage),
    CONSTRAINT chk_rentals_pickup_fuel CHECK (pickup_fuel_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_rentals_return_fuel CHECK
        (return_fuel_pct IS NULL OR return_fuel_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_rentals_status CHECK (status IN ('ACTIVE','RETURNED')),
    CONSTRAINT chk_rentals_return_date CHECK
        (returned_at IS NULL OR returned_at >= pickup_at),
    CONSTRAINT chk_rentals_completed CHECK (
        (status = 'ACTIVE' AND returned_at IS NULL
         AND return_mileage IS NULL AND return_fuel_pct IS NULL
         AND return_agent_id IS NULL)
        OR
        (status = 'RETURNED' AND returned_at IS NOT NULL
         AND return_mileage IS NOT NULL AND return_fuel_pct IS NOT NULL
         AND return_agent_id IS NOT NULL)
    )
) ENGINE=InnoDB;

-- One invoice per returned rental. No calculation trigger: the Java metier
-- computes values, then persists the full invoice within one transaction.
CREATE TABLE invoices (
    id                    BIGINT NOT NULL AUTO_INCREMENT,
    rental_id             BIGINT NOT NULL,
    invoice_number        VARCHAR(50) NOT NULL,
    issued_at             DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    planned_rental_days   INT NOT NULL,
    late_days             INT NOT NULL DEFAULT 0,
    vehicle_daily_rate    DECIMAL(10,2) NOT NULL,
    rental_amount         DECIMAL(12,2) NOT NULL,
    equipment_amount      DECIMAL(12,2) NOT NULL DEFAULT 0,
    late_fee_rate_pct     DECIMAL(6,2) NOT NULL,
    late_fee_amount       DECIMAL(12,2) NOT NULL DEFAULT 0,
    subtotal              DECIMAL(12,2) NOT NULL,
    vat_rate_pct          DECIMAL(5,2) NOT NULL,
    vat_amount            DECIMAL(12,2) NOT NULL,
    total_amount          DECIMAL(12,2) NOT NULL,
    currency_code         CHAR(3) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_invoices_rental (rental_id),
    UNIQUE KEY uq_invoices_number (invoice_number),
    KEY idx_invoices_issued_at (issued_at),
    CONSTRAINT fk_invoices_rental FOREIGN KEY (rental_id)
        REFERENCES rentals(id) ON DELETE RESTRICT,
    CONSTRAINT chk_invoice_days CHECK (planned_rental_days >= 1 AND late_days >= 0),
    CONSTRAINT chk_invoice_rates CHECK
        (vehicle_daily_rate >= 0 AND late_fee_rate_pct >= 0
         AND vat_rate_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_invoice_amounts CHECK
        (rental_amount >= 0 AND equipment_amount >= 0 AND late_fee_amount >= 0
         AND subtotal >= 0 AND vat_amount >= 0 AND total_amount >= 0)
) ENGINE=InnoDB;

-- 05. Admin-configurable billing ---------------------------------------------
-- A single global settings row; monetary values are copied into invoices.
-- Late fee definition: pct of vehicle's booked daily rate, per late calendar day.
CREATE TABLE app_settings (
    id                  TINYINT NOT NULL,
    vat_rate_pct        DECIMAL(5,2) NOT NULL,
    late_fee_rate_pct   DECIMAL(6,2) NOT NULL,
    currency_code       CHAR(3) NOT NULL DEFAULT 'MAD',
    updated_by_id       BIGINT NULL,
    updated_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_settings_updated_by FOREIGN KEY (updated_by_id)
        REFERENCES users(id) ON DELETE SET NULL,
    CONSTRAINT chk_settings_singleton CHECK (id = 1),
    CONSTRAINT chk_settings_vat CHECK (vat_rate_pct BETWEEN 0 AND 100),
    CONSTRAINT chk_settings_late_fee CHECK (late_fee_rate_pct >= 0)
) ENGINE=InnoDB;

-- 06. ML: chosen implementation = weekly rental demand forecast per category --
-- Training data MUST be queried via the DAO from rentals/reservations/categories.
-- Save model files OUTSIDE the deployed WAR; store only their location here.
CREATE TABLE ml_training_runs (
    id                  BIGINT NOT NULL AUTO_INCREMENT,
    task_type           VARCHAR(60) NOT NULL DEFAULT 'RENTAL_DEMAND_FORECAST',
    algorithm           VARCHAR(100) NOT NULL,
    baseline_algorithm  VARCHAR(100) NOT NULL,
    status              VARCHAR(20) NOT NULL DEFAULT 'TRAINING',
    train_samples       INT NOT NULL DEFAULT 0,
    test_samples        INT NOT NULL DEFAULT 0,
    mae                 DECIMAL(12,4) NULL,
    rmse                DECIMAL(12,4) NULL,
    baseline_mae        DECIMAL(12,4) NULL,
    baseline_rmse       DECIMAL(12,4) NULL,
    model_file_path     VARCHAR(500) NULL,
    triggered_by_id     BIGINT NOT NULL,
    started_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    finished_at         DATETIME NULL,
    error_message       TEXT NULL,
    PRIMARY KEY (id),
    KEY idx_ml_runs_date (started_at),
    KEY idx_ml_runs_triggered_by (triggered_by_id),
    CONSTRAINT fk_ml_training_admin FOREIGN KEY (triggered_by_id)
        REFERENCES users(id) ON DELETE RESTRICT,
    CONSTRAINT chk_ml_training_status CHECK (status IN
        ('TRAINING','SUCCEEDED','FAILED')),
    CONSTRAINT chk_ml_sample_sizes CHECK (train_samples >= 0 AND test_samples >= 0)
) ENGINE=InnoDB;

CREATE TABLE ml_forecasts (
    id                  BIGINT NOT NULL AUTO_INCREMENT,
    training_run_id     BIGINT NOT NULL,
    category_id         BIGINT NOT NULL,
    week_start          DATE NOT NULL,
    predicted_rentals   DECIMAL(10,2) NOT NULL,
    created_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uq_forecast_run_category_week
        (training_run_id, category_id, week_start),
    KEY idx_forecast_category_week (category_id, week_start),
    CONSTRAINT fk_forecast_training FOREIGN KEY (training_run_id)
        REFERENCES ml_training_runs(id) ON DELETE CASCADE,
    CONSTRAINT fk_forecast_category FOREIGN KEY (category_id)
        REFERENCES vehicle_categories(id) ON DELETE RESTRICT,
    CONSTRAINT chk_forecast_nonnegative CHECK (predicted_rentals >= 0)
) ENGINE=InnoDB;

-- 07. Minimal reference rows --------------------------------------------------
INSERT INTO roles (code, label) VALUES
    ('ADMIN', 'Administrator'),
    ('AGENT', 'Counter agent'),
    ('CUSTOMER', 'Customer');

-- ILLUSTRATIVE TEST CONFIGURATION ONLY.
-- Confirm actual rates and currency with the project team before deployment.
INSERT INTO app_settings
    (id, vat_rate_pct, late_fee_rate_pct, currency_code)
VALUES
    (1, 20.00, 50.00, 'MAD');

-- Optional catalogue examples; uncomment and customize if useful:
-- INSERT INTO vehicle_categories (name) VALUES ('Economy'),('Compact'),('SUV');
-- INSERT INTO equipment (name, daily_price) VALUES
--    ('GPS', 30.00), ('Child seat', 20.00), ('Extra driver', 40.00);

-- END OF SCHEMA
