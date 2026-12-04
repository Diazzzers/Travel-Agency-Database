-- =========================================================
-- TRAVEL AGENCY DATABASE
-- PostgreSQL implementation, normalized to 3NF
-- =========================================================

-- Drop tables if they already exist (for re-running the script)
DROP TABLE IF EXISTS reviews, payments, passengers, bookings,
    tour_hotels, departures, tours, hotels, employees, offices,
    destinations, clients, countries CASCADE;

-- =========================================================
-- 1. countries
-- =========================================================
CREATE TABLE countries (
    country_id   SERIAL PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL UNIQUE
);

-- =========================================================
-- 2. destinations
-- =========================================================
CREATE TABLE destinations (
    destination_id SERIAL PRIMARY KEY,
    city           VARCHAR(100) NOT NULL,
    country_id     INTEGER NOT NULL REFERENCES countries(country_id)
);

-- =========================================================
-- 3. hotels
-- =========================================================
CREATE TABLE hotels (
    hotel_id       SERIAL PRIMARY KEY,
    hotel_name     VARCHAR(150) NOT NULL,
    stars          SMALLINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
    address        VARCHAR(200),
    destination_id INTEGER NOT NULL REFERENCES destinations(destination_id)
);

-- =========================================================
-- 4. tours
-- =========================================================
CREATE TABLE tours (
    tour_id        SERIAL PRIMARY KEY,
    tour_name      VARCHAR(150) NOT NULL,
    duration_days  SMALLINT NOT NULL CHECK (duration_days > 0),
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    description    TEXT,
    destination_id INTEGER NOT NULL REFERENCES destinations(destination_id)
);

-- =========================================================
-- 5. tour_hotels (junction table, M:N between tours and hotels)
-- =========================================================
CREATE TABLE tour_hotels (
    tour_id  INTEGER NOT NULL REFERENCES tours(tour_id),
    hotel_id INTEGER NOT NULL REFERENCES hotels(hotel_id),
    PRIMARY KEY (tour_id, hotel_id)
);

-- =========================================================
-- 6. departures
-- =========================================================
CREATE TABLE departures (
    departure_id     SERIAL PRIMARY KEY,
    departure_date   DATE NOT NULL,
    return_date      DATE NOT NULL,
    available_seats  SMALLINT NOT NULL CHECK (available_seats >= 0),
    tour_id          INTEGER NOT NULL REFERENCES tours(tour_id),
    CHECK (return_date > departure_date)
);

-- =========================================================
-- 7. offices
-- =========================================================
CREATE TABLE offices (
    office_id SERIAL PRIMARY KEY,
    city      VARCHAR(100) NOT NULL,
    address   VARCHAR(200) NOT NULL,
    phone     VARCHAR(30) NOT NULL
);

-- =========================================================
-- 8. employees
-- =========================================================
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(60) NOT NULL,
    last_name   VARCHAR(60) NOT NULL,
    position    VARCHAR(60) NOT NULL,
    hire_date   DATE NOT NULL,
    salary      NUMERIC(10,2) NOT NULL CHECK (salary >= 0),
    office_id   INTEGER NOT NULL REFERENCES offices(office_id)
);

-- =========================================================
-- 9. clients
-- =========================================================
CREATE TABLE clients (
    client_id  SERIAL PRIMARY KEY,
    first_name VARCHAR(60) NOT NULL,
    last_name  VARCHAR(60) NOT NULL,
    email      VARCHAR(120) NOT NULL UNIQUE,
    phone      VARCHAR(30),
    birth_date DATE
);

-- =========================================================
-- 10. bookings
-- =========================================================
CREATE TABLE bookings (
    booking_id    SERIAL PRIMARY KEY,
    booking_date  DATE NOT NULL DEFAULT CURRENT_DATE,
    status        VARCHAR(20) NOT NULL
                   CHECK (status IN ('pending','confirmed','cancelled','completed')),
    client_id     INTEGER NOT NULL REFERENCES clients(client_id),
    departure_id  INTEGER NOT NULL REFERENCES departures(departure_id),
    employee_id   INTEGER NOT NULL REFERENCES employees(employee_id)
);

-- =========================================================
-- 11. passengers
-- =========================================================
CREATE TABLE passengers (
    passenger_id    SERIAL PRIMARY KEY,
    full_name       VARCHAR(120) NOT NULL,
    passport_number VARCHAR(30) NOT NULL,
    birth_date      DATE NOT NULL,
    booking_id      INTEGER NOT NULL REFERENCES bookings(booking_id)
);

-- =========================================================
-- 12. payments
-- =========================================================
CREATE TABLE payments (
    payment_id     SERIAL PRIMARY KEY,
    payment_date   DATE NOT NULL DEFAULT CURRENT_DATE,
    amount         NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    payment_method VARCHAR(30) NOT NULL
                     CHECK (payment_method IN ('card','cash','bank_transfer')),
    booking_id     INTEGER NOT NULL REFERENCES bookings(booking_id)
);

-- =========================================================
-- 13. reviews
-- =========================================================
CREATE TABLE reviews (
    review_id   SERIAL PRIMARY KEY,
    rating      SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    review_date DATE NOT NULL DEFAULT CURRENT_DATE,
    client_id   INTEGER NOT NULL REFERENCES clients(client_id),
    tour_id     INTEGER NOT NULL REFERENCES tours(tour_id)
);

-- =========================================================
-- INSERT DATA
-- =========================================================

-- countries
INSERT INTO countries (country_name) VALUES
('Turkey'),
('Italy'),
('Thailand'),
('France');

-- destinations
INSERT INTO destinations (city, country_id) VALUES
('Antalya', 1),
('Rome', 2),
('Phuket', 3),
('Paris', 4),
('Istanbul', 1);

-- hotels
INSERT INTO hotels (hotel_name, stars, address, destination_id) VALUES
('Sunset Beach Resort', 5, 'Konyaalti Blvd 12', 1),
('Roma Central Hotel', 4, 'Via Nazionale 45', 2),
('Phuket Bay View', 4, 'Patong Rd 88', 3),
('Le Paris Grand', 5, 'Rue de Rivoli 20', 4),
('Bosphorus Palace', 5, 'Sirkeci St 3', 5);

-- tours
INSERT INTO tours (tour_name, duration_days, price, description, destination_id) VALUES
('Antalya All-Inclusive', 7, 650.00, 'Beach holiday with all-inclusive service', 1),
('Classic Rome', 5, 890.00, 'Guided tour of ancient Rome and the Vatican', 2),
('Phuket Island Escape', 8, 1200.00, 'Tropical islands and diving excursions', 3),
('Paris Romance', 4, 950.00, 'Romantic weekend in the city of lights', 4),
('Istanbul Discovery', 6, 780.00, 'Historical and cultural tour of Istanbul', 5);

-- tour_hotels (M:N)
INSERT INTO tour_hotels (tour_id, hotel_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5),
(1, 5);

-- departures
INSERT INTO departures (departure_date, return_date, available_seats, tour_id) VALUES
('2026-06-10', '2026-06-17', 20, 1),
('2026-07-01', '2026-07-06', 15, 2),
('2026-08-05', '2026-08-13', 10, 3),
('2026-09-12', '2026-09-16', 25, 4),
('2026-10-03', '2026-10-09', 18, 5);

-- offices
INSERT INTO offices (city, address, phone) VALUES
('Almaty', 'Abay Ave 10', '+7 727 200 1010'),
('Astana', 'Mangilik El 5', '+7 717 200 2020'),
('Shymkent', 'Tauke Khan St 22', '+7 725 200 3030');

-- employees
INSERT INTO employees (first_name, last_name, position, hire_date, salary, office_id) VALUES
('Aigerim', 'Tulegenova', 'Travel Agent', '2022-03-01', 350000, 1),
('Nurlan', 'Bekov', 'Senior Travel Agent', '2020-06-15', 450000, 1),
('Dana', 'Serikova', 'Travel Agent', '2023-01-10', 320000, 2),
('Yerlan', 'Amirov', 'Branch Manager', '2019-09-01', 550000, 3);

-- clients
INSERT INTO clients (first_name, last_name, email, phone, birth_date) VALUES
('Alibek', 'Kairov', 'alibek.kairov@mail.com', '+7 701 111 2233', '1990-04-12'),
('Madina', 'Yerbolova', 'madina.y@mail.com', '+7 702 222 3344', '1988-11-23'),
('Timur', 'Sagatov', 'timur.sagatov@mail.com', '+7 705 333 4455', '1995-02-17'),
('Aliya', 'Nurpeisova', 'aliya.n@mail.com', '+7 707 444 5566', '1993-07-30');

-- bookings
INSERT INTO bookings (booking_date, status, client_id, departure_id, employee_id) VALUES
('2026-04-01', 'confirmed', 1, 1, 1),
('2026-04-05', 'pending', 2, 2, 2),
('2026-04-10', 'confirmed', 3, 3, 3),
('2026-04-15', 'cancelled', 4, 4, 1);

-- passengers
INSERT INTO passengers (full_name, passport_number, birth_date, booking_id) VALUES
('Alibek Kairov', 'N12345678', '1990-04-12', 1),
('Madina Yerbolova', 'N23456789', '1988-11-23', 2),
('Timur Sagatov', 'N34567890', '1995-02-17', 3),
('Aliya Nurpeisova', 'N45678901', '1993-07-30', 4);

-- payments
INSERT INTO payments (payment_date, amount, payment_method, booking_id) VALUES
('2026-04-01', 650.00, 'card', 1),
('2026-04-05', 890.00, 'bank_transfer', 2),
('2026-04-10', 1200.00, 'cash', 3);

-- reviews
INSERT INTO reviews (rating, comment, review_date, client_id, tour_id) VALUES
(5, 'Amazing beach and great service!', '2026-06-20', 1, 1),
(4, 'Beautiful city, tour was a bit rushed.', '2026-07-08', 2, 2),
(5, 'Perfect islands, would go again.', '2026-08-15', 3, 3);