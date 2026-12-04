-- TRAVEL AGENCY | PROJECT PART 10
-- Sissingali Yeldar | Sarkytkali Dias
-- PostgreSQL
-- Read the accompanying report before execution.

-- ===================================================================
-- 10.1  Verify server configuration
-- ===================================================================
SELECT name, setting, context, pending_restart
FROM pg_catalog.pg_settings
WHERE name IN ('shared_preload_libraries',
               'compute_query_id', 'pg_stat_statements.track')
ORDER BY name;
SHOW shared_preload_libraries;

-- ===================================================================
-- 10.2  Enable extension (run with suitable admin rights)
-- ===================================================================
-- If pg_stat_statements is NOT in shared_preload_libraries:
-- 1) set it in postgresql.conf or run as superuser:
--    ALTER SYSTEM SET shared_preload_libraries = 'pg_stat_statements';
-- 2) RESTART PostgreSQL (not just reconnect).
-- 3) Open pgAdmin Query Tool again in the travel_agency database.
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;
SELECT extname, extversion
FROM pg_catalog.pg_extension
WHERE extname = 'pg_stat_statements';

-- ===================================================================
-- 10.3  Produce a project-relevant workload
-- ===================================================================
-- Execute this SELECT several times (e.g. 5 or more) in pgAdmin.
-- Database statement statistics are shared by all sessions.
SELECT t.tour_id, t.tour_name, t.price, d.city
FROM public.tours t
JOIN public.destinations d ON d.destination_id = t.destination_id
WHERE t.price BETWEEN 600 AND 1000
ORDER BY t.price, t.tour_id;

-- ===================================================================
-- 10.4  Show pg_stat_statements rows
-- ===================================================================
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

-- ===================================================================
-- 10.5  Inspect and describe one tour query row
-- ===================================================================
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
