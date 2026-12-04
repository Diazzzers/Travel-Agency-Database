-- Travel Agency | Project Part 2 | PostgreSQL -> JSON
-- Authors: Sissingali Yeldar, Sarkytkali Dias
-- Run in psql (SQL Shell); create C:/temp beforehand.
-- JSON is built as one array and written with text COPY format.
-- Note: These demo data values have no backslashes or control characters.

-- Tours JSON export
\copy (SELECT COALESCE(json_agg(row_to_json(src)), '[]'::json) FROM (SELECT t.tour_id, t.tour_name, d.city AS destination_city,        c.country_name, t.duration_days, t.price FROM tours t JOIN destinations d ON d.destination_id = t.destination_id JOIN countries c ON c.country_id = d.country_id WHERE t.price BETWEEN 600 AND 1000 ORDER BY t.price ASC) AS src) TO 'C:/temp/travel_tours.json' WITH (FORMAT text, ENCODING 'UTF8');

-- Verify tours JSON with this query in pgAdmin Query Tool:
SELECT jsonb_pretty(COALESCE(jsonb_agg(to_jsonb(src)), '[]'::jsonb)) FROM (SELECT t.tour_id, t.tour_name, d.city AS destination_city,
       c.country_name, t.duration_days, t.price
FROM tours t
JOIN destinations d ON d.destination_id = t.destination_id
JOIN countries c ON c.country_id = d.country_id
WHERE t.price BETWEEN 600 AND 1000
ORDER BY t.price ASC) AS src;

-- Bookings JSON export
\copy (SELECT COALESCE(json_agg(row_to_json(src)), '[]'::json) FROM (SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS client_name,        t.tour_name, b.status, b.booking_date,        COALESCE(SUM(p.amount), 0) AS total_paid FROM bookings b JOIN clients cl ON cl.client_id = b.client_id JOIN departures dep ON dep.departure_id = b.departure_id JOIN tours t ON t.tour_id = dep.tour_id LEFT JOIN payments p ON p.booking_id = b.booking_id WHERE b.status IN ('confirmed', 'pending') GROUP BY b.booking_id, cl.first_name, cl.last_name, t.tour_name,          b.status, b.booking_date ORDER BY b.booking_id) AS src) TO 'C:/temp/travel_bookings.json' WITH (FORMAT text, ENCODING 'UTF8');

-- Verify bookings JSON with this query in pgAdmin Query Tool:
SELECT jsonb_pretty(COALESCE(jsonb_agg(to_jsonb(src)), '[]'::jsonb)) FROM (SELECT b.booking_id, cl.first_name || ' ' || cl.last_name AS client_name,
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
