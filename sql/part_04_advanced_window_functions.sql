-- TRAVEL AGENCY — PROJECT PART 4
-- Sissingali Yeldar / Sarkytkali Dias
-- Run one SELECT query at a time in pgAdmin Query Tool.
-- Read-only statements: existing tables and data are not modified.

-- 1. ROWS — Cumulative tour price
-- Calculate a running total of prices from the cheapest tour to the most expensive. The ROWS frame includes every previous row.
SELECT tour_name, price,
       SUM(price) OVER (
           ORDER BY price, tour_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_price
FROM tours
ORDER BY price, tour_id;

-- 2. ROWS — Three-tour moving average
-- Compute a moving average using the preceding tour, current tour and next tour; edge rows use the available neighbors.
SELECT tour_name, price,
       ROUND(AVG(price) OVER (
           ORDER BY price, tour_id
           ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING
       ), 2) AS moving_avg_price
FROM tours
ORDER BY price, tour_id;

-- 3. RANGE — Price threshold cumulative sum
-- Use a value-based RANGE frame to sum tour prices up to the current price level, including all rows tied at that price.
SELECT tour_name, price,
       SUM(price) OVER (
           ORDER BY price
           RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS range_price_total
FROM tours
ORDER BY price, tour_id;

-- 4. LAG — Previous tour and price difference
-- Use LAG() to compare every tour with the preceding cheaper tour.
SELECT tour_name, price,
       LAG(tour_name) OVER (ORDER BY price, tour_id) AS previous_tour,
       LAG(price) OVER (ORDER BY price, tour_id) AS previous_price,
       price - LAG(price) OVER (ORDER BY price, tour_id) AS difference_from_previous
FROM tours
ORDER BY price, tour_id;

-- 5. LEAD — Next tour and price difference
-- Use LEAD() to look ahead to the next more expensive tour and calculate the price gap.
SELECT tour_name, price,
       LEAD(tour_name) OVER (ORDER BY price, tour_id) AS next_tour,
       LEAD(price) OVER (ORDER BY price, tour_id) AS next_price,
       LEAD(price) OVER (ORDER BY price, tour_id) - price AS difference_to_next
FROM tours
ORDER BY price, tour_id;

-- 6. FIRST_VALUE — Cheapest tour in each country
-- Within each country, show the least expensive tour alongside each tour from that country.
SELECT c.country_name, t.tour_name, t.price,
       FIRST_VALUE(t.tour_name) OVER (
           PARTITION BY c.country_id
           ORDER BY t.price, t.tour_id
       ) AS cheapest_tour_in_country
FROM tours t
JOIN destinations d ON d.destination_id = t.destination_id
JOIN countries c ON c.country_id = d.country_id
ORDER BY c.country_name, t.price, t.tour_id;

-- 7. LAST_VALUE — Most expensive tour in each country
-- Identify the most expensive tour in each country. The explicit full partition ROWS frame ensures LAST_VALUE() reaches the actual last row.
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

-- 8. NTH_VALUE — Second cheapest tour
-- Use NTH_VALUE(..., 2) to display the second cheapest tour in the entire catalog. An explicit full window frame provides a consistent answer.
SELECT tour_name, price,
       NTH_VALUE(tour_name, 2) OVER (
           ORDER BY price, tour_id
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
       ) AS second_cheapest_tour
FROM tours
ORDER BY price, tour_id;
