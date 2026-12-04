# Travel Agency — Project Report (Parts 0–11)

**Team:** Sissingali Yeldar and Sarkytkali Dias  
**DBMS:** PostgreSQL

> Text edition of the student report for browsing on GitHub. Screenshots, embedded ER diagrams and exact Word formatting are only available in the original DOCX report.

---

DATABASE THEORY
POSTGRESQL IMPLEMENTATION

TRAVEL AGENCY
PROJECT • PARTS 0–11
Database Theory project report | Parts 0–11


Team members
Sissingali Yeldar
Sarkytkali Dias

DBMS: PostgreSQL

Project topic: Travel Agency Database (13 tables, 3NF)

CONTENTS
Part 0 Database design, ER diagram, full schema, 3NF, user groups and threats

Part 1 Two CSV exports using COPY / psql \copy; Excel checks

Part 2 Two JSON exports using COPY / psql \copy

Part 3 Eight analytical window-function queries

Part 4 Eight ROWS/RANGE and value-function queries

Part 5 Two group roles, four user roles, privileges and membership

Part 6 Privilege grants and verification using SET ROLE

Part 7 Atomic transactions and rollback

Part 8 Five index optimization experiments

Part 9 Catalogs, roles, privileges and constraints

Part 10 pg_stat_statements monitoring

Part 11 Backup and restore verification

PART 0 / POSTGRESQL DATABASE IMPLEMENTATION
For our project, we chose a travel agency. We designed the database in PostgreSQL, built the ER diagram, and
organized the data into related tables. We also described the main user groups and the security risks.

0.1 Subject area
We chose Travel Agency because its database has several connected processes. Clients choose tours and departure
dates, employees handle bookings, and each booking can include passengers and payments. We also keep details
about countries, hotels, offices and reviews. This gives us enough related tables to work with throughout the project.

0.2 ER diagram and normalization
We divided the information into 13 tables. Countries and destinations are stored separately, while tour_hotels
connects tours with hotels. Every booking refers to a client, a departure and an employee. Passenger and payment
records are stored in their own tables because one booking can contain several of each. This structure follows 3NF
and avoids repeating the same details in different places.


 Table                                   Purpose                                         Seed rows
 countries                               Country reference                               4
 destinations                            Cities and country references                   5
 hotels                                  Partner hotels and destinations                 5
 tours                                   Packages, duration and price                    5
 tour_hotels                             Many-to-many tour/hotel assignment              6
 departures                              Tour dates and available seats                  5
 offices                                 Agency locations                                3
 employees                               Staff members by office                         4
 clients                                 Customer contact records                        4
 bookings                                Reservations made by customers                  4
 passengers                              Travelers within bookings                       4
 payments                                Payments linked to bookings                     3
 reviews                                 Customer ratings and feedback                   3

0.3 Complete PostgreSQL SQL — CREATE TABLE and INSERT
We created the project database under the name travel_agency. The first command is used once, while connected to
the postgres administrative database:
  CREATE DATABASE travel_agency;
Next, we used the CREATE TABLE and INSERT statements below to build the 13 tables and add the initial records. We
defined primary keys, foreign keys and checks for valid values.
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
       country_id SERIAL PRIMARY KEY,
       country_name VARCHAR(100) NOT NULL UNIQUE
  );

  -- =========================================================
  -- 2. destinations
  -- =========================================================
  CREATE TABLE destinations (
     destination_id SERIAL PRIMARY KEY,
     city       VARCHAR(100) NOT NULL,
     country_id INTEGER NOT NULL REFERENCES countries(country_id)
  );

  -- =========================================================
  -- 3. hotels
  -- =========================================================
  CREATE TABLE hotels (
     hotel_id    SERIAL PRIMARY KEY,
     hotel_name VARCHAR(150) NOT NULL,
     stars     SMALLINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
     address     VARCHAR(200),
     destination_id INTEGER NOT NULL REFERENCES destinations(destination_id)
  );

  -- =========================================================
  -- 4. tours
  -- =========================================================
  CREATE TABLE tours (
       tour_id    SERIAL PRIMARY KEY,
       tour_name     VARCHAR(150) NOT NULL,
       duration_days SMALLINT NOT NULL CHECK (duration_days > 0),
       price     NUMERIC(10,2) NOT NULL CHECK (price >= 0),
       description TEXT,
       destination_id INTEGER NOT NULL REFERENCES destinations(destination_id)
  );

  -- =========================================================
  -- 5. tour_hotels (junction table, M:N between tours and hotels)
  -- =========================================================
  CREATE TABLE tour_hotels (
     tour_id INTEGER NOT NULL REFERENCES tours(tour_id),
     hotel_id INTEGER NOT NULL REFERENCES hotels(hotel_id),

     PRIMARY KEY (tour_id, hotel_id)
);

-- =========================================================
-- 6. departures
-- =========================================================
CREATE TABLE departures (
   departure_id SERIAL PRIMARY KEY,
   departure_date DATE NOT NULL,
   return_date    DATE NOT NULL,
   available_seats SMALLINT NOT NULL CHECK (available_seats >= 0),
   tour_id      INTEGER NOT NULL REFERENCES tours(tour_id),
   CHECK (return_date > departure_date)
);

-- =========================================================
-- 7. offices
-- =========================================================
CREATE TABLE offices (
   office_id SERIAL PRIMARY KEY,
   city     VARCHAR(100) NOT NULL,
   address VARCHAR(200) NOT NULL,
   phone VARCHAR(30) NOT NULL
);

-- =========================================================
-- 8. employees
-- =========================================================
CREATE TABLE employees (
   employee_id SERIAL PRIMARY KEY,
   first_name VARCHAR(60) NOT NULL,
   last_name VARCHAR(60) NOT NULL,
   position VARCHAR(60) NOT NULL,
   hire_date DATE NOT NULL,
   salary    NUMERIC(10,2) NOT NULL CHECK (salary >= 0),
   office_id INTEGER NOT NULL REFERENCES offices(office_id)
);

-- =========================================================
-- 9. clients
-- =========================================================
CREATE TABLE clients (
     client_id SERIAL PRIMARY KEY,
     first_name VARCHAR(60) NOT NULL,
     last_name VARCHAR(60) NOT NULL,
     email    VARCHAR(120) NOT NULL UNIQUE,
     phone     VARCHAR(30),
     birth_date DATE
);

-- =========================================================
-- 10. bookings
-- =========================================================
CREATE TABLE bookings (
   booking_id SERIAL PRIMARY KEY,
   booking_date DATE NOT NULL DEFAULT CURRENT_DATE,
     status    VARCHAR(20) NOT NULL
              CHECK (status IN ('pending','confirmed','cancelled','completed')),
     client_id INTEGER NOT NULL REFERENCES clients(client_id),
     departure_id INTEGER NOT NULL REFERENCES departures(departure_id),
     employee_id INTEGER NOT NULL REFERENCES employees(employee_id)
);

-- =========================================================
-- 11. passengers
-- =========================================================

CREATE TABLE passengers (
  passenger_id SERIAL PRIMARY KEY,
  full_name   VARCHAR(120) NOT NULL,
  passport_number VARCHAR(30) NOT NULL,
     birth_date    DATE NOT NULL,
     booking_id    INTEGER NOT NULL REFERENCES bookings(booking_id)
);

-- =========================================================
-- 12. payments
-- =========================================================
CREATE TABLE payments (
   payment_id SERIAL PRIMARY KEY,
   payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
   amount      NUMERIC(10,2) NOT NULL CHECK (amount > 0),
   payment_method VARCHAR(30) NOT NULL
            CHECK (payment_method IN ('card','cash','bank_transfer')),
   booking_id INTEGER NOT NULL REFERENCES bookings(booking_id)
);

-- =========================================================
-- 13. reviews
-- =========================================================
CREATE TABLE reviews (
   review_id SERIAL PRIMARY KEY,
   rating    SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
   comment TEXT,
   review_date DATE NOT NULL DEFAULT CURRENT_DATE,
   client_id INTEGER NOT NULL REFERENCES clients(client_id),
   tour_id INTEGER NOT NULL REFERENCES tours(tour_id)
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

0.4 Verification query
  SELECT table_name
  FROM information_schema.tables
  WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
  ORDER BY table_name;

  SELECT 'countries' AS tbl, COUNT(*) AS row_count FROM countries
  UNION ALL SELECT 'destinations', COUNT(*) FROM destinations
  UNION ALL SELECT 'hotels', COUNT(*) FROM hotels
  UNION ALL SELECT 'tours', COUNT(*) FROM tours
  UNION ALL SELECT 'tour_hotels', COUNT(*) FROM tour_hotels
  UNION ALL SELECT 'departures', COUNT(*) FROM departures
  UNION ALL SELECT 'offices', COUNT(*) FROM offices
  UNION ALL SELECT 'employees', COUNT(*) FROM employees
  UNION ALL SELECT 'clients', COUNT(*) FROM clients
  UNION ALL SELECT 'bookings', COUNT(*) FROM bookings
  UNION ALL SELECT 'passengers', COUNT(*) FROM passengers
  UNION ALL SELECT 'payments', COUNT(*) FROM payments
  UNION ALL SELECT 'reviews', COUNT(*) FROM reviews
  ORDER BY tbl;


0.5 Two user groups and table-level permissions
We created two access groups. The first group is for travel agents. They need to add and update clients, bookings,
passengers and payments, but they only need to read information about tours, hotels, destinations, offices, employees
and reviews.

The second group is for customers. They can browse the tour catalog and should only be able to manage their own
bookings, passengers and reviews. They should not see internal employee information or other people’s personal
details. For that reason, giving customers access to individual rows would need row-level security (RLS) or checks in
the application.

For our SQL demonstration, we kept the customer role read-only on the shared catalog tables. We did not give it
unrestricted access to bookings or passport records, because ordinary GRANT permissions cannot limit a user to only
their own rows.

0.6 Threats and countermeasures
 Threat                                      Travel Agency example                            Mitigation
 Theft and fraud                             Unauthorized modification of payments or         Least privilege, audit logs, transaction
                                             fake bookings                                    validation
 Loss of confidentiality                     Exposure of email, telephone or passport         Limit table access; encryption; views
                                             numbers
 Loss of privacy                             Unauthorized linking of client data across       Anonymize reports; audit; row-level rules
                                             tables
 Loss of integrity                           Seat counts manipulated, overbooking             FK/CHECK constraints, transactions,
                                                                                              business rules
 Loss of availability                        Outage, destructive SQL injection or             Backups, recovery plan, parameterized

overloaded server                               queries, monitoring

PART 1 / CSV EXPORT
In Part 1, we used two SQL queries to prepare CSV exports. The first query gives the sales team a filtered tour list, and
the second one summarizes bookings and payments.

We used the psql \copy command to save the query output on a Windows computer. For this part, we used the C:\temp
folder. The SELECT queries can be checked in pgAdmin, while \copy itself is run in SQL Shell (psql).

1.1 Export 1: Tour catalog
For the first file, we selected tours in Turkey, Italy and France with prices between 600 and 1000. We sorted the list by
price so the sales team can compare the offers easily.

SQL query (run in pgAdmin Query Tool)
  SELECT
    t.tour_id,
    t.tour_name,
    c.country_name,
    d.city AS destination_city,
    t.duration_days,
    t.price
  FROM tours AS t
  JOIN destinations AS d ON t.destination_id = d.destination_id
  JOIN countries AS c ON d.country_id = c.country_id
  WHERE t.price BETWEEN 600 AND 1000
   AND c.country_name IN ('Turkey', 'Italy', 'France')
  ORDER BY t.price ASC, t.tour_name ASC;



 tour_id                 tour_name               country_name             destination_city        duration_days   price
 1                       Antalya All-Inclusive   Turkey                   Antalya                 7               650.00
 5                       Istanbul Discovery      Turkey                   Istanbul                6               780.00
 2                       Classic Rome            Italy                    Rome                    5               890.00
 4                       Paris Romance           France                   Paris                   4               950.00


1.2 Export 2: Bookings and payments
For the second file, we joined bookings with tours and payments. We included confirmed and pending bookings,
counted reservations and calculated the amount paid for each tour.

SQL query (run in pgAdmin Query Tool)
  SELECT
    t.tour_name,
    b.status,
    COUNT(DISTINCT b.booking_id) AS booking_count,
    COALESCE(SUM(p.amount), 0) AS total_paid
  FROM bookings AS b

  JOIN departures AS dep ON b.departure_id = dep.departure_id
  JOIN tours AS t ON dep.tour_id = t.tour_id
  LEFT JOIN payments AS p ON b.booking_id = p.booking_id
  WHERE b.status IN ('confirmed', 'pending')
  GROUP BY t.tour_name, b.status
  ORDER BY total_paid DESC, t.tour_name ASC;

COPY export command (run in psql)
  \copy (SELECT t.tour_name, b.status, COUNT(DISTINCT b.booking_id) AS booking_count, COALESCE(SUM(p.amount), 0) AS
  total_paid FROM bookings AS b JOIN departures AS dep ON b.departure_id = dep.departure_id JOIN tours AS t ON dep.tour_id = t.tour_id
  LEFT JOIN payments AS p ON b.booking_id = p.booking_id WHERE b.status IN ('confirmed', 'pending') GROUP BY t.tour_name, b.status
  ORDER BY total_paid DESC, t.tour_name ASC) TO 'C:/temp/travel_bookings_export.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING
  'UTF8');
The table below shows the results from the original sample records.

 tour_name                         status                               booking_count                   total_paid
 Phuket Island Escape              confirmed                            1                               1200.00
 Classic Rome                      pending                              1                               890.00
 Antalya All-Inclusive             confirmed                            1                               650.00



PART 2 / JSON EXPORT
In Part 2, we worked with JSON exports because this format is useful when sharing information between different
applications.

We prepared two JSON files: one with tour information and one with booking details. In our queries, row_to_json
converts each result row into an object, and json_agg combines the objects into one array. We then use \copy to export
that array.

2.1 Tour catalog JSON
For the tour file, we joined tours with destinations and countries and kept offers with prices from 600 to 1000.

Complete psql COPY command
  \copy (SELECT COALESCE(json_agg(row_to_json(src)), '[]'::json) FROM (SELECT t.tour_id, t.tour_name, d.city AS destination_city,
  c.country_name, t.duration_days, t.price FROM tours t JOIN destinations d ON d.destination_id = t.destination_id JOIN countries c ON
  c.country_id = d.country_id WHERE t.price BETWEEN 600 AND 1000 ORDER BY t.price ASC) AS src) TO 'C:/temp/travel_tours.json' WITH
  (FORMAT text, ENCODING 'UTF8');

Verification query in pgAdmin
  SELECT jsonb_pretty(COALESCE(jsonb_agg(to_jsonb(src)), '[]'::jsonb)) FROM (SELECT t.tour_id, t.tour_name, d.city AS destination_city,
     c.country_name, t.duration_days, t.price
  FROM tours t
  JOIN destinations d ON d.destination_id = t.destination_id
  JOIN countries c ON c.country_id = d.country_id
  WHERE t.price BETWEEN 600 AND 1000
  ORDER BY t.price ASC) AS src;
JSON result for travel_tours.json, based on our initial tour records:

  [
      {
        "tour_id": 1,
        "tour_name": "Antalya All-Inclusive",
        "destination_city": "Antalya",
        "country_name": "Turkey",
        "duration_days": 7,
        "price": 650.0
      },
      {
        "tour_id": 5,
        "tour_name": "Istanbul Discovery",
        "destination_city": "Istanbul",
        "country_name": "Turkey",
        "duration_days": 6,
        "price": 780.0
      },
      {
        "tour_id": 2,
        "tour_name": "Classic Rome",
        "destination_city": "Rome",
        "country_name": "Italy",
        "duration_days": 5,
        "price": 890.0
      },
      {
        "tour_id": 4,
        "tour_name": "Paris Romance",
          "destination_city": "Paris",
          "country_name": "France",
          "duration_days": 4,
          "price": 950.0
      }
  ]

2.2 Booking summary JSON
For the booking file, we included the client name, tour, booking date, status and total payment. We used LEFT JOIN so
the query also works when a booking has no recorded payment.

Complete psql COPY command
  \copy (SELECT COALESCE(json_agg(row_to_json(src)), '[]'::json) FROM (SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS
  client_name,      t.tour_name, b.status, b.booking_date,     COALESCE(SUM(p.amount), 0) AS total_paid FROM bookings b JOIN clients cl
  ON cl.client_id = b.client_id JOIN departures dep ON dep.departure_id = b.departure_id JOIN tours t ON t.tour_id = dep.tour_id LEFT JOIN
  payments p ON p.booking_id = b.booking_id WHERE b.status IN ('confirmed', 'pending') GROUP BY b.booking_id, cl.first_name,
  cl.last_name, t.tour_name,        b.status, b.booking_date ORDER BY b.booking_id) AS src) TO 'C:/temp/travel_bookings.json' WITH
  (FORMAT text, ENCODING 'UTF8');

Verification query in pgAdmin
  SELECT jsonb_pretty(COALESCE(jsonb_agg(to_jsonb(src)), '[]'::jsonb)) FROM (SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS
  client_name,
      t.tour_name, b.status, b.booking_date,
      COALESCE(SUM(p.amount), 0) AS total_paid
  FROM bookings b
  JOIN clients cl ON cl.client_id = b.client_id
  JOIN departures dep ON dep.departure_id = b.departure_id
  JOIN tours t ON t.tour_id = dep.tour_id
  LEFT JOIN payments p ON p.booking_id = b.booking_id
  WHERE b.status IN ('confirmed', 'pending')
  GROUP BY b.booking_id, cl.first_name, cl.last_name, t.tour_name,
        b.status, b.booking_date
  ORDER BY b.booking_id) AS src;
JSON result for travel_bookings.json, based on our initial booking records:

  [
      {
        "booking_id": 1,
        "client_name": "Alibek Kairov",
        "tour_name": "Antalya All-Inclusive",
        "status": "confirmed",
        "booking_date": "2026-04-01",
        "total_paid": 650.0
      },
      {
        "booking_id": 2,
        "client_name": "Madina Yerbolova",
        "tour_name": "Classic Rome",
        "status": "pending",
        "booking_date": "2026-04-05",
        "total_paid": 890.0
      },
      {
        "booking_id": 3,
        "client_name": "Timur Sagatov",
        "tour_name": "Phuket Island Escape",
        "status": "confirmed",
        "booking_date": "2026-04-10",
        "total_paid": 1200.0
      }
  ]



PART 3 / WINDOW FUNCTIONS — PART 1
In Part 3, we wrote eight queries with window functions. We used them to rank tours, compare prices and calculate
totals without losing individual rows.

3.1 ROW_NUMBER — Tour price order
We used ROW_NUMBER() to number the tours from the highest price to the lowest. This makes the price order easy to
see.
  SELECT tour_id, tour_name, price,
     ROW_NUMBER() OVER (ORDER BY price DESC) AS price_position
  FROM tours
  ORDER BY price DESC;



 tour_id                        tour_name                            price                  price_position
 3                              Phuket Island Escape                 1200                   1
 4                              Paris Romance                        950                    2
 2                              Classic Rome                         890                    3
 5                              Istanbul Discovery                   780                    4
 1                              Antalya All-Inclusive                650                    5


3.2 RANK and DENSE_RANK — Tour duration
We compared tour durations using RANK() and DENSE_RANK(). Both give the same positions in this sample, but their
results would differ if two tours had the same duration.
  SELECT tour_name, duration_days,
     RANK() OVER (ORDER BY duration_days DESC) AS duration_rank,
     DENSE_RANK() OVER (ORDER BY duration_days DESC) AS dense_duration_rank
  FROM tours
  ORDER BY duration_days DESC, tour_name;



 tour_name                      duration_days                        duration_rank          dense_duration_rank
 Phuket Island Escape           8                                    1                      1
 Antalya All-Inclusive          7                                    2                      2
 Istanbul Discovery             6                                    3                      3
 Classic Rome                   5                                    4                      4
 Paris Romance                  4                                    5                      5

3.3 AVG OVER PARTITION BY — Average tour price by country
We used AVG() with PARTITION BY to show each tour together with the average price for its country. For Turkey, the
two tours are included in the same group.
 SELECT c.country_name, t.tour_name, t.price,
    ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2) AS country_avg_price
 FROM tours t
 JOIN destinations d ON d.destination_id = t.destination_id
 JOIN countries c ON c.country_id = d.country_id
 ORDER BY c.country_name, t.tour_name;



 country_name                    tour_name                            price                  country_avg_price
 France                          Paris Romance                        950                    950.0
 Italy                           Classic Rome                         890                    890.0
 Thailand                        Phuket Island Escape                 1200                   1200.0
 Turkey                          Antalya All-Inclusive                650                    715.0
 Turkey                          Istanbul Discovery                   780                    715.0


3.4 SUM OVER ORDER BY — Running tour price total
We used SUM() with ORDER BY to calculate a running total after sorting the tours from cheapest to most expensive.
 SELECT tour_name, price,
    SUM(price) OVER (ORDER BY price, tour_id
             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
 FROM tours
 ORDER BY price, tour_id;

 tour_name                                   price                                           running_total
 Antalya All-Inclusive                       650                                             650
 Istanbul Discovery                          780                                             1430
 Classic Rome                                890                                             2320
 Paris Romance                               950                                             3270
 Phuket Island Escape                        1200                                            4470


                                                                                                                              3.5
COUNT OVER PARTITION BY — Booking status totals
We counted bookings in each status group using COUNT() OVER (PARTITION BY status). This lets us see the status total
beside every booking.
 SELECT booking_id, booking_date, status,
    COUNT(*) OVER (PARTITION BY status) AS bookings_with_status
 FROM bookings
 ORDER BY status, booking_id;



 booking_id                     booking_date                          status                           bookings_with_status
 4                              2026-04-15                            cancelled                        1
 1                              2026-04-01                            confirmed                        2
 3                              2026-04-10                            confirmed                        2
 2                              2026-04-05                            pending                          1


                                                                                                                               3
.6 ROW_NUMBER OVER PARTITION BY — Employee booking sequence
We numbered each employee’s bookings separately using ROW_NUMBER() and PARTITION BY. The numbering starts
again for every employee.
 SELECT e.first_name || ' ' || e.last_name AS employee,
    b.booking_id, b.booking_date,
    ROW_NUMBER() OVER (PARTITION BY e.employee_id
               ORDER BY b.booking_date, b.booking_id) AS employee_booking_number
 FROM bookings b

  JOIN employees e ON e.employee_id = b.employee_id
  ORDER BY employee, employee_booking_number;



 employee                          booking_id                           booking_date           employee_booking_number
 Aigerim Tulegenova                1                                    2026-04-01             1
 Aigerim Tulegenova                4                                    2026-04-15             2
 Dana Serikova                     3                                    2026-04-10             1
 Nurlan Bekov                      2                                    2026-04-05             1


3.7 LAG — Difference from previous tour price
We used LAG() to compare a tour with the previous, cheaper tour and calculate the price difference.
  SELECT tour_name, price,
     LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
     price - LAG(price) OVER (ORDER BY price, tour_id) AS price_difference
  FROM tours
  ORDER BY price, tour_id;



 tour_name                         price                                previous_price         price_difference
 Antalya All-Inclusive             650                                  NULL                   NULL
 Istanbul Discovery                780                                  650                    130
 Classic Rome                      890                                  780                    110
 Paris Romance                     950                                  890                    60
 Phuket Island Escape              1200                                 950                    250


3.8 NTILE — Tour price segments
We used NTILE(3) to split the tours into three price groups. Group 1 contains the cheaper tours and group 3 contains
the most expensive.
  SELECT tour_name, price,
     NTILE(3) OVER (ORDER BY price, tour_id) AS price_segment

FROM tours
ORDER BY price, tour_id;



tour_name                  price                                           price_segment
Antalya All-Inclusive      650                                             1
Istanbul Discovery         780                                             1
Classic Rome               890                                             2
Paris Romance              950                                             2
Phuket Island Escape       1200                                            3

PART 4 / WINDOW FUNCTIONS — PART 2
In Part 4, we continued working with window functions. This time we focused on ROWS, RANGE and functions that
return values from other rows.

4.1 ROWS — Cumulative tour price
We calculated the cumulative sum of tour prices using ROWS. Each result includes the current tour and all the
previous tours in the chosen order.
  SELECT tour_name, price,
     SUM(price) OVER (
        ORDER BY price, tour_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
     ) AS cumulative_price
  FROM tours
  ORDER BY price, tour_id;



 tour_name                               price                                           cumulative_price
 Antalya All-Inclusive                   650                                             650
 Istanbul Discovery                      780                                             1430
 Classic Rome                            890                                             2320
 Paris Romance                           950                                             3270
 Phuket Island Escape                    1200                                            4470


                                                                                                            4.2 ROWS —
Three-tour moving average
We calculated a moving average using the previous tour, the current tour and the next tour. The first and last rows
use the available neighbouring values.
  SELECT tour_name, price,
     ROUND(AVG(price) OVER (
        ORDER BY price, tour_id
        ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
     ), 2) AS moving_avg_price
  FROM tours
  ORDER BY price, tour_id;



 tour_name                               price                                           moving_avg_price
 Antalya All-Inclusive                   650                                             715.0
 Istanbul Discovery                      780                                             773.33
 Classic Rome                            890                                             873.33
 Paris Romance                           950                                             1013.33

 Phuket Island Escape                  1200                                            1075.0


                                                                                                           4.3 RANGE
— Price threshold cumulative sum
We used RANGE to add up prices up to the current price level. Unlike a ROWS frame, RANGE also includes other rows
with the same ordering value.
 SELECT tour_name, price,
    SUM(price) OVER (
       ORDER BY price
       RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS range_price_total
 FROM tours
 ORDER BY price, tour_id;



 tour_name                             price                                           range_price_total
 Antalya All-Inclusive                 650                                             650
 Istanbul Discovery                    780                                             1430
 Classic Rome                          890                                             2320
 Paris Romance                         950                                             3270
 Phuket Island Escape                  1200                                            4470

                                                                                                                         4.4 LAG
— Previous tour and price difference
We used LAG() to show the preceding tour and compare its price with the current one.
  SELECT tour_name, price,
     LAG(tour_name) OVER (ORDER BY price, tour_id) AS previous_tour,
     LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
     price - LAG(price) OVER (ORDER BY price, tour_id) AS difference_from_previous
  FROM tours
  ORDER BY price, tour_id;



 tour_name                  price                       previous_tour                     previous_price   difference_from_previou
                                                                                                           s
 Antalya All-Inclusive      650                         NULL                              NULL             NULL
 Istanbul Discovery         780                         Antalya All-Inclusive             650              130
 Classic Rome               890                         Istanbul Discovery                780              110
 Paris Romance              950                         Classic Rome                      890              60
 Phuket Island Escape       1200                        Paris Romance                     950              250


4.5 LEAD — Next tour and price difference
We used LEAD() to look at the next tour in price order. The query also calculates how much more that tour costs.
  SELECT tour_name, price,
     LEAD(tour_name) OVER (ORDER BY price, tour_id) AS next_tour,
     LEAD(price) OVER (ORDER BY price, tour_id) AS next_price,
     LEAD(price) OVER (ORDER BY price, tour_id) - price AS difference_to_next
  FROM tours
  ORDER BY price, tour_id;

 tour_name                  price                           next_tour                      next_price          difference_to_next
 Antalya All-Inclusive      650                             Istanbul Discovery             780                 130
 Istanbul Discovery         780                             Classic Rome                   890                 110
 Classic Rome               890                             Paris Romance                  950                 60
 Paris Romance              950                             Phuket Island Escape           1200                250
 Phuket Island Escape       1200                            NULL                           NULL                NULL


4.6 FIRST_VALUE — Cheapest tour in each country
We used FIRST_VALUE() to show the cheapest tour for each country beside every tour in that country.
 SELECT c.country_name, t.tour_name, t.price,
    FIRST_VALUE(t.tour_name) OVER (
       PARTITION BY c.country_id
       ORDER BY t.price, t.tour_id
    ) AS cheapest_tour_in_country
 FROM tours t
 JOIN destinations d ON d.destination_id = t.destination_id
 JOIN countries c ON c.country_id = d.country_id
 ORDER BY c.country_name, t.price, t.tour_id;



 country_name                       tour_name                             price                         cheapest_tour_in_country
 France                             Paris Romance                         950                           Paris Romance
 Italy                              Classic Rome                          890                           Classic Rome
 Thailand                           Phuket Island Escape                  1200                          Phuket Island Escape
 Turkey                             Antalya All-Inclusive                 650                           Antalya All-Inclusive
 Turkey                             Istanbul Discovery                    780                           Antalya All-Inclusive

4.7 LAST_VALUE — Most expensive tour in each country
We used LAST_VALUE() to find the most expensive tour within each country. We set the window frame explicitly so it
covers the whole country group.
 SELECT c.country_name, t.tour_name, t.price,
    LAST_VALUE(t.tour_name) OVER (
       PARTITION BY c.country_id
       ORDER BY t.price, t.tour_id
       ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS most_expensive_tour_in_country
 FROM tours t
 JOIN destinations d ON d.destination_id = t.destination_id
 JOIN countries c ON c.country_id = d.country_id
 ORDER BY c.country_name, t.price, t.tour_id;



 country_name                 tour_name                            price                  most_expensive_tour_in_coun
                                                                                          try
 France                       Paris Romance                        950                    Paris Romance
 Italy                        Classic Rome                         890                    Classic Rome
 Thailand                     Phuket Island Escape                 1200                   Phuket Island Escape
 Turkey                       Antalya All-Inclusive                650                    Istanbul Discovery
 Turkey                       Istanbul Discovery                   780                    Istanbul Discovery


4.8 NTH_VALUE — Second cheapest tour
We used NTH_VALUE() to find the second-cheapest tour in the catalog. We set a full window frame so every row
shows the same second tour.
 SELECT tour_name, price,
    NTH_VALUE(tour_name, 2) OVER (
       ORDER BY price, tour_id

       ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) AS second_cheapest_tour
 FROM tours
 ORDER BY price, tour_id;

tour_name               price                                           second_cheapest_tour
Antalya All-Inclusive   650                                             Istanbul Discovery
Istanbul Discovery      780                                             Istanbul Discovery
Classic Rome            890                                             Istanbul Discovery
Paris Romance           950                                             Istanbul Discovery
Phuket Island Escape    1200                                            Istanbul Discovery

PART 5 / ROLES AND ROLE MEMBERSHIP
In Part 5, we added two group roles to separate access for agency staff and customers. We also defined two user
accounts in each group.

We named the groups travel_agents_group and travel_customers_group. Both groups use NOLOGIN. The agent group
has INHERIT, while the customer group has NOINHERIT, so their settings are different. We kept passwords out of the
SQL file.

 Group role                               Attributes                                      User members
 travel_agents_group                      NOLOGIN, INHERIT                                agent_yeldar; agent_dias
 travel_customers_group                   NOLOGIN, NOINHERIT                              customer_aliya; customer_alibek



5.1 Create two group roles
We created the agent and customer groups with different inheritance settings. These group roles are used for
permissions rather than direct logins.
  CREATE ROLE travel_agents_group NOLOGIN INHERIT;
  CREATE ROLE travel_customers_group NOLOGIN NOINHERIT;


5.2 Create four user roles
We added four LOGIN roles: two agents and two customers. For a real login, each account would need its own
password set privately in pgAdmin or psql.
  CREATE ROLE agent_yeldar LOGIN INHERIT;
  CREATE ROLE agent_dias LOGIN INHERIT;
  CREATE ROLE customer_aliya LOGIN INHERIT;
  CREATE ROLE customer_alibek LOGIN INHERIT;

5.3 Add users to their groups
We used GRANT to add each user to the correct group. Each group has two members.
 GRANT travel_agents_group TO agent_yeldar, agent_dias;
 GRANT travel_customers_group TO customer_aliya, customer_alibek;

5.4 Assign group-level privileges
We gave agents the permissions needed for bookings and payments. We allowed customers to read public tour
information, but we kept private bookings, passports and payments restricted.
 GRANT USAGE ON SCHEMA public
   TO travel_agents_group, travel_customers_group;

 GRANT SELECT ON countries, destinations, hotels,
   tours, tour_hotels, departures, offices, employees, reviews
   TO travel_agents_group;
 GRANT SELECT, INSERT, UPDATE ON clients, bookings, passengers, payments
   TO travel_agents_group;
 GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public
   TO travel_agents_group;

 GRANT SELECT ON countries, destinations, hotels,
   tours, tour_hotels, departures, reviews
   TO travel_customers_group;

5.5 Verify created roles and properties
We used this query to check the six role names and compare their LOGIN and INHERIT settings.
 SELECT rolname, rolcanlogin, rolinherit
 FROM pg_roles
 WHERE rolname IN (
   'travel_agents_group', 'travel_customers_group',
   'agent_yeldar', 'agent_dias',
   'customer_aliya', 'customer_alibek'
 )
 ORDER BY rolname;

5.6 Verify memberships
We checked group membership to see which individual accounts were assigned to each group.
 SELECT g.rolname AS group_role,
     u.rolname AS user_role
 FROM pg_auth_members m
 JOIN pg_roles g ON g.oid = m.roleid
 JOIN pg_roles u ON u.oid = m.member
 WHERE g.rolname IN (
   'travel_agents_group', 'travel_customers_group'
 )
 ORDER BY g.rolname, u.rolname;

5.7 Verify effective table privileges
We used PostgreSQL privilege functions to compare access for an agent and a customer.
 SELECT x.username,
    has_table_privilege(x.username, 'public.tours', 'SELECT')
      AS can_read_tours,
    has_table_privilege(x.username, 'public.bookings', 'INSERT')
      AS can_insert_bookings,
    has_table_privilege(x.username, 'public.payments', 'SELECT')
      AS can_read_payments
 FROM (VALUES ('agent_dias'), ('customer_aliya')) AS x(username);



PART 6 / PRIVILEGES AND SET ROLE
In Part 6, we set up table permissions for the groups from Part 5 and tested the differences with SET ROLE.

Our agents need access to operational tables, while customers only need public catalog information. For this version,
we did not allow customers to change shared booking and passenger tables directly because access to their own rows
is not implemented.

6.1 Grant privileges to the two groups
We used the travel_agency database for the permission queries. The GRANT commands below are grouped by the role
that receives access.
  -- Optional: GRANT CONNECT ON DATABASE your_db_name TO travel_agents_group, travel_customers_group;
  GRANT USAGE ON SCHEMA public TO travel_agents_group, travel_customers_group;

  GRANT SELECT ON public.countries, public.destinations, public.hotels,
    public.tours, public.tour_hotels, public.departures,
    public.offices, public.employees, public.reviews
    TO travel_agents_group;
  GRANT SELECT, INSERT, UPDATE ON public.clients, public.bookings,
    public.passengers, public.payments TO travel_agents_group;
  GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public
    TO travel_agents_group;

  GRANT SELECT ON public.countries, public.destinations,
    public.hotels, public.tours, public.tour_hotels,
    public.departures, public.reviews
    TO travel_customers_group;


6.2 Verify travel agent access using SET ROLE
  SET ROLE travel_agents_group;
  SELECT current_user AS active_role;
  SELECT tour_id, tour_name, price FROM public.tours ORDER BY tour_id LIMIT 3;
  SELECT
    has_table_privilege(current_user, 'public.tours', 'SELECT') AS can_select_tours,

   has_table_privilege(current_user, 'public.bookings', 'INSERT') AS can_insert_bookings,
   has_table_privilege(current_user, 'public.payments', 'UPDATE') AS can_update_payments;
 RESET ROLE;


6.3 Verify customer access using SET ROLE
 SET ROLE travel_customers_group;
 SELECT current_user AS active_role;
 SELECT tour_id, tour_name, price FROM public.tours ORDER BY tour_id LIMIT 3;
 SELECT
   has_table_privilege(current_user, 'public.tours', 'SELECT') AS can_select_tours,
   has_table_privilege(current_user, 'public.bookings', 'INSERT') AS can_insert_bookings,
   has_table_privilege(current_user, 'public.payments', 'SELECT') AS can_select_payments;
 RESET ROLE;

6.4 Verify privileges assigned to each group
 SELECT grantee, table_name, privilege_type
 FROM information_schema.role_table_grants
 WHERE table_schema = 'public'
  AND grantee IN ('travel_agents_group','travel_customers_group')
 ORDER BY grantee, table_name, privilege_type;

6.5 Interpretation
We used SET ROLE to check access from different roles. An agent can read tours and work with booking information,
while the customer group can view the catalog but has no direct access to payment records. RESET ROLE returns the
session to its original role.

PARTS 0–6 / SUMMARY
In Parts 0–6, we designed our relational database, added sample data, prepared CSV and JSON queries, used window
functions and set up user roles. We kept the same Travel Agency tables throughout these parts, which made it easier
to compare the results.

The sample tables and JSON examples in this section come from the records inserted into our database script. We also
included the SQL used to check them in PostgreSQL.

We kept the initial database script separate from the later tasks because it includes DROP TABLE commands. For CSV
and JSON, we used psql for \copy; for role testing, we used the groups created in Part 5.

PART 7 / TRANSACTIONS
TRAVEL AGENCY DATABASE / POSTGRESQL
Sissingali Yeldar | Sarkytkali Dias

In Part 7, we chose a booking as an example of a transaction. We wrote the SQL so related changes are either saved
together or rolled back together.

We used the existing bookings, passengers, payments and departures tables for this example.

7.1 Business case and atomicity
When someone books a tour, several things have to happen together. We need to reduce the number of free seats, add
the booking, save passenger information and record the payment. If only some of these changes are saved, the
booking data becomes inconsistent. That is why we put these steps in one transaction.

We used BEGIN, a PL/pgSQL DO block and COMMIT. The UPDATE checks that a seat is still available before it reduces
the count. The example uses departure 5 from our sample data, so it is a test case rather than a real customer
reservation.

 ACID property                                                         How the solution illustrates it

 Atomicity                                                             All four modifications either commit or roll back together.

 Consistency                                                           FK/CHECK constraints and positive available_seats are
                                                                       maintained.

 Isolation                                                             Concurrent updates of the same departure row are serialized
                                                                       via row locking.

 Durability                                                            After COMMIT, subsequent queries can retrieve the new
                                                                       booking and payment.


7.1 Baseline verification

 SELECT d.departure_id, t.tour_name, d.departure_date,
    d.available_seats, t.price
 FROM public.departures d
 JOIN public.tours t ON t.tour_id = d.tour_id
 WHERE d.departure_id = 5;

 SELECT COUNT(*) AS existing_demo_passengers
 FROM public.passengers
 WHERE passport_number = 'P7-DEMO-001';

7.2 Atomic booking and payment: COMMIT

 BEGIN;
 DO $$

DECLARE
  v_booking_id integer;
  v_departure_id integer;
  v_tour_price numeric(10,2);
BEGIN
  IF EXISTS (SELECT 1 FROM public.passengers
        WHERE passport_number = 'P7-DEMO-001') THEN
    RAISE EXCEPTION 'Part 7 demo booking already exists';
  END IF;

  UPDATE public.departures
  SET available_seats = available_seats - 1
  WHERE departure_id = 5 AND available_seats >= 1
  RETURNING departure_id INTO v_departure_id;

  IF v_departure_id IS NULL THEN
    RAISE EXCEPTION 'Departure 5 has no available seat';
  END IF;

  SELECT t.price INTO STRICT v_tour_price
  FROM public.departures d
  JOIN public.tours t ON t.tour_id = d.tour_id
  WHERE d.departure_id = v_departure_id;

  INSERT INTO public.bookings
    (booking_date, status, client_id, departure_id, employee_id)
  VALUES (CURRENT_DATE, 'confirmed', 1, v_departure_id, 1)
  RETURNING booking_id INTO v_booking_id;

  INSERT INTO public.passengers
    (full_name, passport_number, birth_date, booking_id)
  VALUES ('Demo Guest Part 7', 'P7-DEMO-001', DATE '2000-01-01',
       v_booking_id);

  INSERT INTO public.payments
    (payment_date, amount, payment_method, booking_id)
  VALUES (CURRENT_DATE, v_tour_price, 'card', v_booking_id);

  RAISE NOTICE 'Committed booking candidate ID: %', v_booking_id;
END;
$$;
COMMIT;

7.3 Verify all linked records

 SELECT b.booking_id, b.status, d.departure_id,
    d.available_seats, p.full_name, p.passport_number,
    pay.amount, pay.payment_method
 FROM public.passengers p
 JOIN public.bookings b ON b.booking_id = p.booking_id
 JOIN public.departures d ON d.departure_id = b.departure_id
 JOIN public.payments pay ON pay.booking_id = b.booking_id
 WHERE p.passport_number = 'P7-DEMO-001';

7.4 ROLLBACK demonstration

 BEGIN;
 SELECT departure_id, available_seats AS before_rollback_test
 FROM public.departures WHERE departure_id = 5;
 UPDATE public.departures
 SET available_seats = available_seats - 1
 WHERE departure_id = 5 AND available_seats > 0;
 SELECT departure_id, available_seats AS inside_transaction
 FROM public.departures WHERE departure_id = 5;
 ROLLBACK;
 SELECT departure_id, available_seats AS after_rollback
 FROM public.departures WHERE departure_id = 5;

7.5 Result and precautions
With the original sample data, departure 5 starts with 18 free seats. After the COMMIT example, the expected count is
17, and booking P7-DEMO-001 should be linked to a passenger and a payment of 780.00. The ROLLBACK example
should leave the original seat count unchanged.

We designed the COMMIT example to be run once. Repeating it with the same test passenger raises an error, which
helps avoid duplicate sample bookings. We keep a database backup before testing changes.

PART 8 / INDEXES AND EXPLAIN ANALYZE
TRAVEL AGENCY DATABASE / POSTGRESQL
Sissingali Yeldar | Sarkytkali Dias

In Part 8, we compared five SQL queries from earlier parts and looked at their execution plans before and after
adding indexes.

For each query, we kept the SELECT statement the same so the comparison is based on the index change.

8.1 Experimental method
We chose five queries from Parts 1–3. For each one, we ran the SELECT, checked its EXPLAIN ANALYZE plan, created a
B-tree index and checked the plan again. We kept each test separate so one test index would not affect the next.

Our tables contain only a few sample records, so an index may not make the query faster. PostgreSQL can choose a
sequential scan for a small table, and that is not necessarily a problem. We compare the plans and execution times
instead of assuming that every index improves performance.

8.2 Preparation

 -- Do not run index tests on an important production database.
 -- Only removes indexes owned by this Part 8 demonstration.
 DROP INDEX IF EXISTS public.idx_p8_tours_price;
 DROP INDEX IF EXISTS public.idx_p8_bookings_status_departure;
 DROP INDEX IF EXISTS public.idx_p8_payments_booking_id;
 DROP INDEX IF EXISTS public.idx_p8_tours_destination;
 DROP INDEX IF EXISTS public.idx_p8_tours_price_id;
 ANALYZE public.tours;
 ANALYZE public.bookings;
 ANALYZE public.payments;
 ANALYZE public.destinations;

8.3 Query 1 — Sales catalog
We tested an index on tour prices because this query filters tours by a price range.


 SELECT t.tour_id, t.tour_name, c.country_name,
    d.city AS destination_city, t.duration_days, t.price
 FROM public.tours t
 JOIN public.destinations d ON d.destination_id = t.destination_id
 JOIN public.countries c ON c.country_id = d.country_id
 WHERE t.price BETWEEN 600 AND 1000
  AND c.country_name IN ('Turkey', 'Italy', 'France')
 ORDER BY t.price ASC, t.tour_name ASC;



 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT t.tour_id, t.tour_name, c.country_name,
    d.city AS destination_city, t.duration_days, t.price
 FROM public.tours t
 JOIN public.destinations d ON d.destination_id = t.destination_id
 JOIN public.countries c ON c.country_id = d.country_id
 WHERE t.price BETWEEN 600 AND 1000
  AND c.country_name IN ('Turkey', 'Italy', 'France')
 ORDER BY t.price ASC, t.tour_name ASC;



 CREATE INDEX idx_p8_tours_price ON public.tours (price);
 ANALYZE public.tours;



 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT t.tour_id, t.tour_name, c.country_name,

   d.city AS destination_city, t.duration_days, t.price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
WHERE t.price BETWEEN 600 AND 1000
 AND c.country_name IN ('Turkey', 'Italy', 'France')
ORDER BY t.price ASC, t.tour_name ASC;

DROP INDEX IF EXISTS public.idx_p8_tours_price;


8.4 Query 2 — Booking and payment totals
We tested an index related to the booking status filter before joining booking and payment data.


 SELECT t.tour_name, b.status,
    COUNT(DISTINCT b.booking_id) AS booking_count,
    COALESCE(SUM(p.amount), 0) AS total_paid
 FROM public.bookings b

 JOIN public.departures d ON d.departure_id = b.departure_id
 JOIN public.tours t ON t.tour_id = d.tour_id
 LEFT JOIN public.payments p ON p.booking_id = b.booking_id
 WHERE b.status IN ('confirmed', 'pending')
 GROUP BY t.tour_name, b.status
 ORDER BY total_paid DESC, t.tour_name ASC;



 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT t.tour_name, b.status,
    COUNT(DISTINCT b.booking_id) AS booking_count,
    COALESCE(SUM(p.amount), 0) AS total_paid
 FROM public.bookings b
 JOIN public.departures d ON d.departure_id = b.departure_id
 JOIN public.tours t ON t.tour_id = d.tour_id
 LEFT JOIN public.payments p ON p.booking_id = b.booking_id
 WHERE b.status IN ('confirmed', 'pending')
 GROUP BY t.tour_name, b.status
 ORDER BY total_paid DESC, t.tour_name ASC;



 CREATE INDEX idx_p8_bookings_status_departure ON public.bookings (status, departure_id);

ANALYZE public.bookings;



EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT t.tour_name, b.status,
   COUNT(DISTINCT b.booking_id) AS booking_count,
   COALESCE(SUM(p.amount), 0) AS total_paid
FROM public.bookings b
JOIN public.departures d ON d.departure_id = b.departure_id
JOIN public.tours t ON t.tour_id = d.tour_id
LEFT JOIN public.payments p ON p.booking_id = b.booking_id
WHERE b.status IN ('confirmed', 'pending')
GROUP BY t.tour_name, b.status
ORDER BY total_paid DESC, t.tour_name ASC;

DROP INDEX IF EXISTS public.idx_p8_bookings_status_departure;


8.5 Query 3 — Detailed booking summary
We tested an index for joining payments with bookings by booking_id.

 SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS client_name,
    t.tour_name, b.status, b.booking_date,
    COALESCE(SUM(p.amount), 0) AS total_paid
 FROM public.bookings b
 JOIN public.clients cl ON cl.client_id = b.client_id
 JOIN public.departures d ON d.departure_id = b.departure_id
 JOIN public.tours t ON t.tour_id = d.tour_id
 LEFT JOIN public.payments p ON p.booking_id = b.booking_id
 WHERE b.status IN ('confirmed', 'pending')
 GROUP BY b.booking_id, cl.first_name, cl.last_name,
      t.tour_name, b.status, b.booking_date
 ORDER BY b.booking_id;

 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS client_name,
    t.tour_name, b.status, b.booking_date,
    COALESCE(SUM(p.amount), 0) AS total_paid
 FROM public.bookings b
 JOIN public.clients cl ON cl.client_id = b.client_id
 JOIN public.departures d ON d.departure_id = b.departure_id
 JOIN public.tours t ON t.tour_id = d.tour_id
 LEFT JOIN public.payments p ON p.booking_id = b.booking_id
 WHERE b.status IN ('confirmed', 'pending')
 GROUP BY b.booking_id, cl.first_name, cl.last_name,
      t.tour_name, b.status, b.booking_date
 ORDER BY b.booking_id;

 CREATE INDEX idx_p8_payments_booking_id ON public.payments (booking_id);

ANALYZE public.payments;

EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS client_name,
   t.tour_name, b.status, b.booking_date,
   COALESCE(SUM(p.amount), 0) AS total_paid
FROM public.bookings b
JOIN public.clients cl ON cl.client_id = b.client_id
JOIN public.departures d ON d.departure_id = b.departure_id
JOIN public.tours t ON t.tour_id = d.tour_id
LEFT JOIN public.payments p ON p.booking_id = b.booking_id
WHERE b.status IN ('confirmed', 'pending')
GROUP BY b.booking_id, cl.first_name, cl.last_name,
     t.tour_name, b.status, b.booking_date
ORDER BY b.booking_id;

DROP INDEX IF EXISTS public.idx_p8_payments_booking_id;


8.6 Query 4 — Average tour prices
We tested an index on the destination relationship used when calculating average tour prices by country.

 SELECT c.country_name, t.tour_name, t.price,
    ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2)
       AS country_avg_price
 FROM public.tours t
 JOIN public.destinations d ON d.destination_id = t.destination_id
 JOIN public.countries c ON c.country_id = d.country_id
 ORDER BY c.country_name, t.tour_name;

 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT c.country_name, t.tour_name, t.price,
    ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2)
       AS country_avg_price
 FROM public.tours t
 JOIN public.destinations d ON d.destination_id = t.destination_id
 JOIN public.countries c ON c.country_id = d.country_id
 ORDER BY c.country_name, t.tour_name;

 CREATE INDEX idx_p8_tours_destination ON public.tours (destination_id);
 ANALYZE public.tours;

 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT c.country_name, t.tour_name, t.price,
    ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2)
       AS country_avg_price
 FROM public.tours t
 JOIN public.destinations d ON d.destination_id = t.destination_id

JOIN public.countries c ON c.country_id = d.country_id
ORDER BY c.country_name, t.tour_name;

DROP INDEX IF EXISTS public.idx_p8_tours_destination;


8.7 Query 5 — Previous tour price
We tested an index on tour prices to see whether the ordered LAG() query could benefit from it.

 SELECT tour_name, price,
    LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
    price - LAG(price) OVER (ORDER BY price, tour_id)
      AS price_difference
 FROM public.tours
 ORDER BY price, tour_id;

 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT tour_name, price,
    LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
    price - LAG(price) OVER (ORDER BY price, tour_id)
      AS price_difference
 FROM public.tours
 ORDER BY price, tour_id;

 CREATE INDEX idx_p8_tours_price_id ON public.tours (price, tour_id);
 ANALYZE public.tours;

 EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
 SELECT tour_name, price,
    LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
    price - LAG(price) OVER (ORDER BY price, tour_id)
      AS price_difference
 FROM public.tours
 ORDER BY price, tour_id;

 DROP INDEX IF EXISTS public.idx_p8_tours_price_id;



8.8 Results and discussion
We compared the plan type, Planning Time and Execution Time for the five queries. On a database this small, small
time differences do not prove that an index is always better. A larger set of bookings and tours would be better for a
more reliable performance test.

 Query                          Before ms                           After ms

 1 8.1 Sales catalog            32                                  39
 2 8.2 Booking/payment          39                                  36
 totals

 3 8.3 Detailed booking         49                                  33
 summary

 4 8.4 Average tour price per   35                                  31
 country

 5 8.5 Previous tour price      40                                  28

PART 9 / SYSTEM CATALOGS AND INFORMATION
FUNCTIONS
TRAVEL AGENCY DATABASE / POSTGRESQL
Sissingali Yeldar | Sarkytkali Dias

In Part 9, we used PostgreSQL system catalogs and information functions to inspect the server, roles, privileges, tables
and constraints.

We used the same roles and database structure that we defined in the earlier parts.

We looked for the two group roles and four user accounts from Part 5. The queries also show whether their
permissions match the decisions we made in Part 6. The results depend on which roles exist on the connected
PostgreSQL server.

9.1 PostgreSQL version
We used version() to check the PostgreSQL server version. This is different from the pgAdmin application version.

 SELECT version() AS postgresql_version;


9.2 Current user
We compared current_user and session_user. The first shows the role active in the current session, while the second
shows the account used to log in.

 SELECT current_user AS current_username, session_user AS login_username;


9.3 Current database
We used current_database() to confirm that the Query Tool is connected to our project database.

 SELECT current_database() AS database_name;

9.4 Previously created roles
We checked which roles can log in and whether they use INHERIT. The other columns show additional role properties.

 SELECT rolname, rolcanlogin, rolinherit, rolsuper,
      rolcreatedb, rolcreaterole, rolreplication
 FROM pg_catalog.pg_roles
 WHERE rolname IN (
   'travel_agents_group', 'travel_customers_group',
   'agent_yeldar', 'agent_dias', 'customer_aliya', 'customer_alibek'
 )
 ORDER BY rolname;

9.5 Memberships and privileges
We used pg_auth_members for memberships and the privilege functions to see which tables each role can access.

 -- Memberships created in Part 5.
 SELECT g.rolname AS group_role, m.rolname AS member_role,
     am.admin_option
 FROM pg_catalog.pg_auth_members am
 JOIN pg_catalog.pg_roles g ON g.oid = am.roleid
 JOIN pg_catalog.pg_roles m ON m.oid = am.member
 WHERE g.rolname IN ('travel_agents_group', 'travel_customers_group')
 ORDER BY group_role, member_role;

 -- Direct grants shown in Part 6 (not necessarily effective rights).
 SELECT grantee, table_name, privilege_type
 FROM information_schema.role_table_grants
 WHERE table_schema = 'public'
   AND grantee IN ('travel_agents_group','travel_customers_group')
 ORDER BY grantee, table_name, privilege_type;

 -- Effective rights inherited by representative login roles.
 SELECT r.role_name,
      has_table_privilege(r.role_name,'public.tours','SELECT') AS read_tours,
      has_table_privilege(r.role_name,'public.bookings','INSERT') AS insert_booking,
      has_table_privilege(r.role_name,'public.payments','SELECT') AS read_payments
 FROM (VALUES ('agent_dias'), ('customer_aliya')) AS r(role_name);

9.6 All project tables
We used pg_tables to list the tables in the public schema. Our original design contains 13 tables.

 SELECT schemaname, tablename, tableowner
 FROM pg_catalog.pg_tables
 WHERE schemaname = 'public'
 ORDER BY tablename;

9.7 NOT NULL attributes
We checked NOT NULL columns through information_schema.columns, including columns that are automatically NOT
NULL because they are primary keys.

 SELECT table_name, column_name, data_type, is_nullable
 FROM information_schema.columns
 WHERE table_schema = 'public'
  AND is_nullable = 'NO'
 ORDER BY table_name, ordinal_position;

9.8 Other table constraints
We used pg_constraint to list primary keys, foreign keys, unique constraints and checks. pg_get_constraintdef shows
how each constraint is defined.

 SELECT rel.relname AS table_name,
    con.conname AS constraint_name,
    con.contype AS constraint_type,
    pg_get_constraintdef(con.oid) AS definition
 FROM pg_catalog.pg_constraint con
 JOIN pg_catalog.pg_class rel ON rel.oid = con.conrelid
 JOIN pg_catalog.pg_namespace ns ON ns.oid = rel.relnamespace
 WHERE ns.nspname = 'public'
 ORDER BY rel.relname, con.contype, con.conname;

p=PRIMARY KEY, f=FOREIGN KEY, u=UNIQUE,
-- c=CHECK, x=EXCLUSION.


Finally, we compared the catalog results with our table design and group roles from Parts 0, 5 and 6.
Cross-check the list of 13 tables with Part 0. Confirm 2 group roles and 4 users from Part 5, their membership links,
and the restricted customer privileges from Part 6. Missing rows usually mean a wrong database, a missing role-
creation step, or execution with insufficient catalog visibility.

PART 10 / DATABASE ACTIVITY MONITORING
TRAVEL AGENCY DATABASE / POSTGRESQL
Sissingali Yeldar | Sarkytkali Dias

In Part 10, we worked with pg_stat_statements to monitor SQL queries in our Travel Agency database.

We checked the server settings before reading the query statistics.

10.1 Prerequisites
For query monitoring, PostgreSQL needs pg_stat_statements in shared_preload_libraries. If it is not loaded, the server
has to be restarted after changing the setting. We checked the setting before using CREATE EXTENSION in our
database.

The pg_stat_statements view may be installed outside the public schema. We can find its schema through pg_extension
and pg_namespace if the query needs a different schema name.

10.2 Check server configuration
We checked the shared_preload_libraries setting and pending_restart. The second value shows whether a restart is
still required.

  SELECT name, setting, context, pending_restart
  FROM pg_catalog.pg_settings
  WHERE name IN ('shared_preload_libraries',
         'compute_query_id', 'pg_stat_statements.track')
  ORDER BY name;
  SHOW shared_preload_libraries;

10.3 Enable the extension
We used the configuration commands to enable the extension where needed. We then checked that the extension
appeared in our database.

 CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
 SELECT extname, extversion
 FROM pg_catalog.pg_extension
 WHERE extname = 'pg_stat_statements';

10.4 Run a tour query
We used a tour query as the workload for monitoring and repeated it several times so that pg_stat_statements could
count the calls.

 -- Execute this SELECT several times (e.g. 5 or more) in pgAdmin.
 -- Database statement statistics are shared by all sessions.
 SELECT t.tour_id, t.tour_name, t.price, d.city
 FROM public.tours t
 JOIN public.destinations d ON d.destination_id = t.destination_id
 WHERE t.price BETWEEN 600 AND 1000
 ORDER BY t.price, t.tour_id;

10.5 Review query statistics
We selected the query statistics columns that show call count, rows and execution time. Their values come from the
connected PostgreSQL server.

 SELECT s.queryid, s.calls, s.rows,
    ROUND(s.total_exec_time::numeric, 3) AS total_ms,
    ROUND(s.mean_exec_time::numeric, 3) AS mean_ms,
    s.shared_blks_hit, s.shared_blks_read,
    LEFT(s.query, 250) AS query_text
 FROM public.pg_stat_statements s
 WHERE s.dbid = (SELECT oid FROM pg_catalog.pg_database
         WHERE datname = current_database())
 ORDER BY s.total_exec_time DESC
 LIMIT 20;

10.6 Select one query for analysis
We focused on a query that uses our tours table because it relates directly to our project.

 SELECT s.userid::regrole AS executed_as,
    s.queryid, s.calls, s.rows,
    ROUND(s.total_exec_time::numeric, 3) AS total_ms,
    ROUND(s.mean_exec_time::numeric, 3) AS mean_ms,
    ROUND(s.min_exec_time::numeric, 3) AS min_ms,
    ROUND(s.max_exec_time::numeric, 3) AS max_ms,
    s.shared_blks_hit, s.shared_blks_read,
    s.query
 FROM public.pg_stat_statements s
 WHERE s.dbid = (SELECT oid FROM pg_catalog.pg_database
         WHERE datname = current_database())
  AND s.query ILIKE '%tours%'
 ORDER BY s.calls DESC, s.total_exec_time DESC
 LIMIT 10;

10.7 Monitoring results
 Column                                                  Explanation and recorded value

 queryid                                                 Identifier for normalized statement, may depend on server
                                                         settings. Actual: 7372436992095082624

 query                                                   SQL text tracked by the extension. Actual:

                                                         7372436992095082624

 calls                                                   Number of executions of that normalized statement. Actual: 10

 rows                                                    Total rows returned/affected across calls. Actual:40

 total_exec_time                                         Cumulative execution time in milliseconds. Actual: 0.36

 mean_exec_time                                          Average execution time per call (ms). Actual:0..37

 min_exec_time / max_exec_time                           Shortest/longest tracked execution time (ms). Actual: 0.027

 shared_blks_hit                                         Shared-buffer blocks found in memory cache. Actual: 26

 shared_blks_read                                        Shared-buffer blocks read into shared buffers. Actual: 0

PART 11 / BACKUP AND RECOVERY
TRAVEL AGENCY DATABASE / POSTGRESQL
Sissingali Yeldar | Sarkytkali Dias

In Part 11, we worked on backup and recovery for the Travel Agency database. We chose three backup options,
planned the restore into a second database and prepared SQL checks for comparing the data.

We used travel_agency as the source database and travel_agency_restored as the separate recovery database.

11.1 Backup settings — three chosen options
 Option                                   Selected value                                  Purpose

 Format                                   Custom (-Fc)                                    Creates a pg_restore-compatible archive;
                                                                                          suitable for selective object restoration.

 Encoding                                 UTF8 (-E UTF8)                                  Exports textual data with UTF-8 encoding
                                                                                          for international characters.

 Blobs                                    Yes (-b)                                        Includes PostgreSQL large objects if
                                                                                          present; safe even when demo DB has
                                                                                          none.


11.2 Backup in pgAdmin
We started by checking the 13 tables in our original travel_agency database.

We used the folder C:\temp as the location for the backup file.

In pgAdmin, we opened the Backup window for the travel_agency database.

On the General tab, we selected Custom format, the UTF8 encoding and the filename C:\temp\travel_agency.backup.

On the Data Options tab, we selected Blobs = Yes and kept both schema and data in the backup.

We included the backup settings in the report so the process can be repeated.

The final step of the backup is to run the job and check its status in pgAdmin.

The same backup settings can also be used from the command line:

11.3 Restore without overwriting original
For restoration, we use a separate database named travel_agency_restored on the same PostgreSQL server.

We select Custom format and the backup file C:\temp\travel_agency.backup in the Restore window.

Because the restored database starts empty, we keep Clean before restore disabled and include both schema and data.

After running Restore, we check the job messages for errors.

We then refresh the database tree and compare the restored public tables with the original tables.

The command-line version of the restore procedure is:

 createdb -h localhost -p 5432 -U postgres travel_agency_restored
 pg_restore -h localhost -p 5432 -U postgres --no-owner --verbose -d travel_agency_restored "C:\temp\travel_agency.backup"



We use a separate database to avoid replacing the original information. A normal pg_dump archive contains the
database objects and data, but PostgreSQL roles are stored at server level and are not included as new global roles in
this backup.

Backup and restore windows in pgAdmin

Backup and restore view in pgAdmin.

11.4 Compare original and restored databases
To compare the two databases, we use the same SELECT queries in both Query Tool windows. We check the table
names, the number of rows in tours and bookings, and the actual tour records. We also include a checksum query for
a stricter comparison.

11.4.1 Tables in the original database

 -- Connect to ORIGINAL database: travel_agency.
 SELECT current_database() AS db, table_name
 FROM information_schema.tables
 WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
 ORDER BY table_name;



11.4.2 Rows and tour data in the original database

 SELECT 'countries' AS table_name, COUNT(*) AS rows FROM public.countries
 UNION ALL SELECT 'destinations', COUNT(*) FROM public.destinations
 UNION ALL SELECT 'hotels', COUNT(*) FROM public.hotels
 UNION ALL SELECT 'tours', COUNT(*) FROM public.tours
 UNION ALL SELECT 'tour_hotels', COUNT(*) FROM public.tour_hotels
 UNION ALL SELECT 'departures', COUNT(*) FROM public.departures
 UNION ALL SELECT 'offices', COUNT(*) FROM public.offices
 UNION ALL SELECT 'employees', COUNT(*) FROM public.employees
 UNION ALL SELECT 'clients', COUNT(*) FROM public.clients
 UNION ALL SELECT 'bookings', COUNT(*) FROM public.bookings
 UNION ALL SELECT 'passengers', COUNT(*) FROM public.passengers
 UNION ALL SELECT 'payments', COUNT(*) FROM public.payments
 UNION ALL SELECT 'reviews', COUNT(*) FROM public.reviews
 ORDER BY table_name;

 SELECT tour_id, tour_name, duration_days, price
 FROM public.tours ORDER BY tour_id;

 SELECT COUNT(*) AS tour_rows,
    md5(COALESCE(string_agg(row_to_json(t)::text, '|'
          ORDER BY t.tour_id), '')) AS tours_checksum
 FROM (SELECT tour_id, tour_name, duration_days, price,
       description, destination_id
    FROM public.tours) t;


11.4.3 Data in the restored database

 -- Connect to RESTORED database: travel_agency_restored.
 SELECT current_database() AS restored_database;
 SELECT COUNT(*) AS restored_tour_rows FROM public.tours;
 SELECT COUNT(*) AS restored_booking_rows FROM public.bookings;
 SELECT tour_id, tour_name, duration_days, price
 FROM public.tours ORDER BY tour_id;



11.5 Conclusion
We compare the table list, tour records and row counts after restoring. Matching results, together with a successful
Restore job, show that the copy contains the same project data. If there is any difference, we check the restore settings
and the database connection before drawing a conclusion.

FINAL PROJECT CONCLUSION / PARTS 0–11
In this project, we used one Travel Agency database throughout all twelve parts. We designed the tables, exported
data to CSV and JSON, used window functions, assigned roles and permissions, and wrote SQL for transactions,
indexes, catalog inspection, monitoring and recovery. This helped us see how the same database can be used for
different administration and analysis tasks.

The SQL and sample outputs are included in the report. For results that depend on the running PostgreSQL server, we
compare them directly in pgAdmin with our queries and screenshots instead of using fixed values.

We kept the original database separate from our restore tests. We also used a backup before data changes and did not
repeat the initial DROP TABLE script after building the project.
