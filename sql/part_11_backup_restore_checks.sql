-- TRAVEL AGENCY | PROJECT PART 11
-- Sissingali Yeldar | Sarkytkali Dias
-- PostgreSQL
-- Read the accompanying report before execution.

-- ===================================================================
-- 11.1  Original database / list tables
-- ===================================================================
-- Connect to ORIGINAL database: travel_agency.
SELECT current_database() AS db, table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;

-- ===================================================================
-- 11.2  Original database / data and row counts
-- ===================================================================
-- Run on ORIGINAL database and save the result screenshot.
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

-- ===================================================================
-- 11.3  Separate destination database
-- ===================================================================
-- Create a NEW empty database in pgAdmin:
-- Databases -> Create -> Database -> travel_agency_restored.
-- Alternatively, connect to the postgres administrative database,
-- then run this standalone statement (not inside BEGIN):
CREATE DATABASE travel_agency_restored;

-- ===================================================================
-- 11.4  Restore verification
-- ===================================================================
-- Connect to RESTORED database: travel_agency_restored.
-- Run exactly the 11.1 and 11.2 queries again in this database.
-- Schema: 13 tables; tour catalog and count/checksum should match.
SELECT current_database() AS restored_database;
SELECT COUNT(*) AS restored_tour_rows FROM public.tours;
SELECT COUNT(*) AS restored_booking_rows FROM public.bookings;
SELECT tour_id, tour_name, duration_days, price
FROM public.tours ORDER BY tour_id;
