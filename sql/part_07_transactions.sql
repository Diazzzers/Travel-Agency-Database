-- TRAVEL AGENCY | PROJECT PART 7
-- Sissingali Yeldar | Sarkytkali Dias
-- PostgreSQL
-- Read the accompanying report before execution.

-- ===================================================================
-- 7.1  Baseline verification
-- ===================================================================
-- Run in the travel_agency database as a role with INSERT/UPDATE permissions.
-- The sample departure was in October 2026; this is a HISTORICAL test case.
SELECT d.departure_id, t.tour_name, d.departure_date,
       d.available_seats, t.price
FROM public.departures d
JOIN public.tours t ON t.tour_id = d.tour_id
WHERE d.departure_id = 5;

SELECT COUNT(*) AS existing_demo_passengers
FROM public.passengers
WHERE passport_number = 'P7-DEMO-001';

-- ===================================================================
-- 7.2  Atomic booking and payment: COMMIT
-- ===================================================================
-- All four business changes succeed or none of them is committed.
-- Execute once only; the marker check prevents accidentally charging twice.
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

-- ===================================================================
-- 7.3  Verify all linked records
-- ===================================================================
SELECT b.booking_id, b.status, d.departure_id,
       d.available_seats, p.full_name, p.passport_number,
       pay.amount, pay.payment_method
FROM public.passengers p
JOIN public.bookings b ON b.booking_id = p.booking_id
JOIN public.departures d ON d.departure_id = b.departure_id
JOIN public.payments pay ON pay.booking_id = b.booking_id
WHERE p.passport_number = 'P7-DEMO-001';

-- ===================================================================
-- 7.4  ROLLBACK demonstration
-- ===================================================================
-- Intentional temporary change: this MUST NOT remain after ROLLBACK.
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
