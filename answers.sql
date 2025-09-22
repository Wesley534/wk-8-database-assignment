-- MySQL schema for a Car Hiring System

DROP DATABASE IF EXISTS car_hiring;
CREATE DATABASE car_hiring CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE car_hiring;

-- USERS & ROLES

CREATE TABLE roles (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,   -- PRIMARY KEY
    name VARCHAR(50) NOT NULL UNIQUE,             -- NOT NULL + UNIQUE constraint
    description VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,   -- PRIMARY KEY
    role_id INT UNSIGNED NOT NULL,                -- FOREIGN KEY to roles (One-to-Many: one role -> many users)
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,           -- UNIQUE + NOT NULL
    phone VARCHAR(30),
    password_hash VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_user_role FOREIGN KEY (role_id) REFERENCES roles(id) 
        ON UPDATE CASCADE ON DELETE RESTRICT       -- FOREIGN KEY constraint
) ENGINE=InnoDB;

-- CARS & MODELS

CREATE TABLE manufacturers (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,   -- PRIMARY KEY
    name VARCHAR(100) NOT NULL UNIQUE             -- UNIQUE manufacturer name
) ENGINE=InnoDB;

CREATE TABLE car_models (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,   -- PRIMARY KEY
    manufacturer_id INT UNSIGNED NOT NULL,        -- FOREIGN KEY to manufacturers (One-to-Many)
    model_name VARCHAR(100) NOT NULL,
    CONSTRAINT uq_model UNIQUE (manufacturer_id, model_name), -- UNIQUE per manufacturer
    CONSTRAINT fk_model_manufacturer FOREIGN KEY (manufacturer_id) REFERENCES manufacturers(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE cars (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,   -- PRIMARY KEY
    vin VARCHAR(64) NOT NULL UNIQUE,              -- UNIQUE VIN
    registration_plate VARCHAR(32) NOT NULL UNIQUE, -- UNIQUE registration
    model_id INT UNSIGNED NOT NULL,               -- FOREIGN KEY to car_models (One-to-Many: one model -> many cars)
    year YEAR,
    color VARCHAR(50),
    status ENUM('available','rented','maintenance') DEFAULT 'available',
    daily_rate DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_car_model FOREIGN KEY (model_id) REFERENCES car_models(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- BOOKINGS

CREATE TABLE bookings (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, -- PRIMARY KEY
    user_id INT UNSIGNED NOT NULL,                -- FOREIGN KEY to users (One-to-Many: one user -> many bookings)
    car_id INT UNSIGNED NOT NULL,                 -- FOREIGN KEY to cars (One-to-Many: one car -> many bookings)
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status ENUM('pending','confirmed','completed','cancelled') DEFAULT 'pending',
    total_cost DECIMAL(10,2),

    CONSTRAINT fk_booking_user FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_booking_car FOREIGN KEY (car_id) REFERENCES cars(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_dates CHECK (end_date > start_date) -- CHECK constraint
) ENGINE=InnoDB;

-- PAYMENTS

CREATE TABLE payments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, -- PRIMARY KEY
    booking_id BIGINT UNSIGNED NOT NULL,           -- FOREIGN KEY to bookings (One-to-One: one booking -> one payment)
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0), -- NOT NULL + CHECK
    method ENUM('cash','card','mpesa') NOT NULL,
    paid_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id) REFERENCES bookings(id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- CAR FEATURES (MANY-TO-MANY)

CREATE TABLE features (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,   -- PRIMARY KEY
    name VARCHAR(100) NOT NULL UNIQUE             -- UNIQUE feature name
) ENGINE=InnoDB;

CREATE TABLE car_features (
    car_id INT UNSIGNED NOT NULL,
    feature_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (car_id, feature_id),             -- COMPOSITE PRIMARY KEY (Many-to-Many)
    CONSTRAINT fk_cf_car FOREIGN KEY (car_id) REFERENCES cars(id) 
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cf_feature FOREIGN KEY (feature_id) REFERENCES features(id) 
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- SEED DATA

INSERT INTO roles (name, description) VALUES
('customer','Regular customer'),
('admin','System administrator');

INSERT INTO users (role_id, first_name, last_name, email) VALUES
(1,'Jonte','Fresh','jontefresh@cars.com');

INSERT INTO manufacturers (name) VALUES ('Toyota');
INSERT INTO car_models (manufacturer_id, model_name) VALUES (1,'Corolla');
INSERT INTO cars (vin, registration_plate, model_id, year, color, daily_rate) 
VALUES ('JTDBR32E720000001','KDU 674A',1,2020,'Silver',2500.00);

INSERT INTO bookings (user_id, car_id, start_date, end_date, status, total_cost) 
VALUES (1,1,'2025-10-01','2025-10-05','confirmed',10000.00);

INSERT INTO payments (booking_id, amount, method) VALUES (1,10000.00,'mpesa');

INSERT INTO features (name) VALUES ('GPS'), ('Child Seat');
INSERT INTO car_features (car_id, feature_id) VALUES (1,1);
