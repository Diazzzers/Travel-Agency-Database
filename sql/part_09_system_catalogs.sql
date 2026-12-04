-- TRAVEL AGENCY | PROJECT PART 9
-- Sissingali Yeldar | Sarkytkali Dias
-- PostgreSQL
-- Read the accompanying report before execution.

-- ===================================================================
-- 9.1  PostgreSQL version
-- ===================================================================
SELECT version() AS postgresql_version;

-- ===================================================================
-- 9.2  Current user
-- ===================================================================
SELECT current_user AS current_username, session_user AS login_username;

-- ===================================================================
-- 9.3  Current database
-- ===================================================================
SELECT current_database() AS database_name;

-- ===================================================================
-- 9.4  Previously created roles
-- ===================================================================
SELECT rolname, rolcanlogin, rolinherit, rolsuper,
       rolcreatedb, rolcreaterole, rolreplication
FROM pg_catalog.pg_roles
WHERE rolname IN (
  'travel_agents_group', 'travel_customers_group',
  'agent_yeldar', 'agent_dias', 'customer_aliya', 'customer_alibek'
)
ORDER BY rolname;

-- ===================================================================
-- 9.5  Memberships and privileges
-- ===================================================================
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

-- ===================================================================
-- 9.6  All project tables
-- ===================================================================
SELECT schemaname, tablename, tableowner
FROM pg_catalog.pg_tables
WHERE schemaname = 'public'
ORDER BY tablename;

-- ===================================================================
-- 9.7  NOT NULL attributes
-- ===================================================================
SELECT table_name, column_name, data_type, is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
  AND is_nullable = 'NO'
ORDER BY table_name, ordinal_position;

-- ===================================================================
-- 9.8  Other table constraints
-- ===================================================================
-- Types: p=PRIMARY KEY, f=FOREIGN KEY, u=UNIQUE,
-- c=CHECK, x=EXCLUSION.
SELECT rel.relname AS table_name,
       con.conname AS constraint_name,
       con.contype AS constraint_type,
       pg_get_constraintdef(con.oid) AS definition
FROM pg_catalog.pg_constraint con
JOIN pg_catalog.pg_class rel ON rel.oid = con.conrelid
JOIN pg_catalog.pg_namespace ns ON ns.oid = rel.relnamespace
WHERE ns.nspname = 'public'
ORDER BY rel.relname, con.contype, con.conname;
