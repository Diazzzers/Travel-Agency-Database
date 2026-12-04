-- TRAVEL AGENCY — PROJECT PART 1
-- Run in psql (SQL Shell), not pgAdmin Query Tool.
-- Create C:/temp first.

-- Export 1
\copy (SELECT     t.tour_id,     t.tour_name,     c.country_name,     d.city AS destination_city,     t.duration_days,     t.price FROM tours AS t JOIN destinations AS d ON t.destination_id = d.destination_id JOIN countries AS c ON d.country_id = c.country_id WHERE t.price BETWEEN 600 AND 1000   AND c.country_name IN ('Turkey', 'Italy', 'France') ORDER BY t.price ASC, t.tour_name ASC) TO 'C:/temp/travel_tours_export.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');

-- Export 2
\copy (SELECT     t.tour_name,     b.status,     COUNT(DISTINCT b.booking_id) AS booking_count,     COALESCE(SUM(p.amount), 0) AS total_paid FROM bookings AS b JOIN departures AS dep ON b.departure_id = dep.departure_id JOIN tours AS t ON dep.tour_id = t.tour_id LEFT JOIN payments AS p ON b.booking_id = p.booking_id WHERE b.status IN ('confirmed', 'pending') GROUP BY t.tour_name, b.status ORDER BY total_paid DESC, t.tour_name ASC) TO 'C:/temp/travel_bookings_export.csv' WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8');
