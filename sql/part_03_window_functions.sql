-- Travel Agency — Project Part 3
-- Authors: Sissingali Yeldar, Sarkytkali Dias
-- Run on existing Travel Agency database in pgAdmin Query Tool.

-- 1. ROW_NUMBER — Tour price order
-- List tours from most expensive to cheapest and assign each a unique sequence number.
SELECT tour_id, tour_name, price,
       ROW_NUMBER() OVER (ORDER BY price DESC) AS price_position
FROM tours
ORDER BY price DESC;

-- 2. RANK and DENSE_RANK — Tour duration
-- Compare tour durations. RANK can skip positions after ties; DENSE_RANK does not.
SELECT tour_name, duration_days,
       RANK() OVER (ORDER BY duration_days DESC) AS duration_rank,
       DENSE_RANK() OVER (ORDER BY duration_days DESC) AS dense_duration_rank
FROM tours
ORDER BY duration_days DESC, tour_name;

-- 3. AVG OVER PARTITION BY — Average tour price by country
-- Show each tour next to the average price for its destination country.
SELECT c.country_name, t.tour_name, t.price,
       ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2) AS country_avg_price
FROM tours t
JOIN destinations d ON d.destination_id = t.destination_id
JOIN countries c ON c.country_id = d.country_id
ORDER BY c.country_name, t.tour_name;

-- 4. SUM OVER ORDER BY — Running tour price total
-- Calculate a running total after arranging tour prices from lowest to highest.
SELECT tour_name, price,
       SUM(price) OVER (ORDER BY price, tour_id
                        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM tours
ORDER BY price, tour_id;

-- 5. COUNT OVER PARTITION BY — Booking status totals
-- Show each booking alongside the number of bookings with the same status.
SELECT booking_id, booking_date, status,
       COUNT(*) OVER (PARTITION BY status) AS bookings_with_status
FROM bookings
ORDER BY status, booking_id;

-- 6. ROW_NUMBER OVER PARTITION BY — Employee booking sequence
-- Number bookings separately for each employee by booking date.
SELECT e.first_name || ' ' || e.last_name AS employee,
       b.booking_id, b.booking_date,
       ROW_NUMBER() OVER (PARTITION BY e.employee_id
                          ORDER BY b.booking_date, b.booking_id) AS employee_booking_number
FROM bookings b
JOIN employees e ON e.employee_id = b.employee_id
ORDER BY employee, employee_booking_number;

-- 7. LAG — Difference from previous tour price
-- Compare each tour price against the previous price in ascending order.
SELECT tour_name, price,
       LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
       price - LAG(price) OVER (ORDER BY price, tour_id) AS price_difference
FROM tours
ORDER BY price, tour_id;

-- 8. NTILE — Tour price segments
-- Split tours into three price groups (1 = cheaper, 3 = more expensive).
SELECT tour_name, price,
       NTILE(3) OVER (ORDER BY price, tour_id) AS price_segment
FROM tours
ORDER BY price, tour_id;
