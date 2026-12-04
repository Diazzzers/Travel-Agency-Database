-- TRAVEL AGENCY | PROJECT PART 8
-- Sissingali Yeldar | Sarkytkali Dias
-- PostgreSQL
-- Read the accompanying report before execution.

-- ===================================================================
-- 8.0  Experiment setup
-- ===================================================================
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

-- ===================================================================
-- 8.1  Sales catalog / Part 1.1
-- ===================================================================
-- Source query: take screenshot of its result grid.
SELECT t.tour_id, t.tour_name, c.country_name,
       d.city AS destination_city, t.duration_days, t.price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
WHERE t.price BETWEEN 600 AND 1000
  AND c.country_name IN ('Turkey', 'Italy', 'France')
ORDER BY t.price ASC, t.tour_name ASC;

-- Baseline: capture full plan including Execution Time.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT t.tour_id, t.tour_name, c.country_name,
       d.city AS destination_city, t.duration_days, t.price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
WHERE t.price BETWEEN 600 AND 1000
  AND c.country_name IN ('Turkey', 'Italy', 'France')
ORDER BY t.price ASC, t.tour_name ASC;

-- Index creation: capture Messages.
CREATE INDEX idx_p8_tours_price ON public.tours (price);
ANALYZE public.tours;

-- Repeat same EXPLAIN, record Execution Time and plan nodes.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT t.tour_id, t.tour_name, c.country_name,
       d.city AS destination_city, t.duration_days, t.price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
WHERE t.price BETWEEN 600 AND 1000
  AND c.country_name IN ('Turkey', 'Italy', 'France')
ORDER BY t.price ASC, t.tour_name ASC;

-- Isolate this experiment from the next test.
DROP INDEX IF EXISTS public.idx_p8_tours_price;

-- ===================================================================
-- 8.2  Booking/payment totals / Part 1.2
-- ===================================================================
-- Source query: take screenshot of its result grid.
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

-- Baseline: capture full plan including Execution Time.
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

-- Index creation: capture Messages.
CREATE INDEX idx_p8_bookings_status_departure ON public.bookings (status, departure_id);
ANALYZE public.bookings;

-- Repeat same EXPLAIN, record Execution Time and plan nodes.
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

-- Isolate this experiment from the next test.
DROP INDEX IF EXISTS public.idx_p8_bookings_status_departure;

-- ===================================================================
-- 8.3  Detailed booking summary / Part 2.2
-- ===================================================================
-- Source query: take screenshot of its result grid.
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

-- Baseline: capture full plan including Execution Time.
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

-- Index creation: capture Messages.
CREATE INDEX idx_p8_payments_booking_id ON public.payments (booking_id);
ANALYZE public.payments;

-- Repeat same EXPLAIN, record Execution Time and plan nodes.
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

-- Isolate this experiment from the next test.
DROP INDEX IF EXISTS public.idx_p8_payments_booking_id;

-- ===================================================================
-- 8.4  Average tour price per country / Part 3.3
-- ===================================================================
-- Source query: take screenshot of its result grid.
SELECT c.country_name, t.tour_name, t.price,
       ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2)
           AS country_avg_price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
ORDER BY c.country_name, t.tour_name;

-- Baseline: capture full plan including Execution Time.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT c.country_name, t.tour_name, t.price,
       ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2)
           AS country_avg_price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
ORDER BY c.country_name, t.tour_name;

-- Index creation: capture Messages.
CREATE INDEX idx_p8_tours_destination ON public.tours (destination_id);
ANALYZE public.tours;

-- Repeat same EXPLAIN, record Execution Time and plan nodes.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT c.country_name, t.tour_name, t.price,
       ROUND(AVG(t.price) OVER (PARTITION BY c.country_id), 2)
           AS country_avg_price
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
JOIN public.countries c ON c.country_id = d.country_id
ORDER BY c.country_name, t.tour_name;

-- Isolate this experiment from the next test.
DROP INDEX IF EXISTS public.idx_p8_tours_destination;

-- ===================================================================
-- 8.5  Previous tour price / Part 3.7
-- ===================================================================
-- Source query: take screenshot of its result grid.
SELECT tour_name, price,
       LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
       price - LAG(price) OVER (ORDER BY price, tour_id)
           AS price_difference
FROM public.tours
ORDER BY price, tour_id;

-- Baseline: capture full plan including Execution Time.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT tour_name, price,
       LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
       price - LAG(price) OVER (ORDER BY price, tour_id)
           AS price_difference
FROM public.tours
ORDER BY price, tour_id;

-- Index creation: capture Messages.
CREATE INDEX idx_p8_tours_price_id ON public.tours (price, tour_id);
ANALYZE public.tours;

-- Repeat same EXPLAIN, record Execution Time and plan nodes.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT tour_name, price,
       LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
       price - LAG(price) OVER (ORDER BY price, tour_id)
           AS price_difference
FROM public.tours
ORDER BY price, tour_id;

-- Isolate this experiment from the next test.
DROP INDEX IF EXISTS public.idx_p8_tours_price_id;
