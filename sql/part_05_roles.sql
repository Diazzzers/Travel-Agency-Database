-- TRAVEL AGENCY DATABASE / PROJECT PART 5
-- Authors: Sissingali Yeldar, Sarkytkali Dias
-- PostgreSQL role management
-- Run in pgAdmin Query Tool connected to Travel Agency database as a
-- PostgreSQL account permitted to CREATE ROLE and GRANT privileges.
-- Assumes the 13 original tables exist in schema public.
-- Run sections separately and capture actual execution screenshots.
-- Role creation is intended for one-time execution; re-running CREATE ROLE
-- for an existing role results in an already-exists error.
-- No passwords are included; use pgAdmin or psql \password to set them
-- separately if login tests are required.

-- 1. Create two group roles
-- The travel_agents_group is an inheritable group for internal staff; travel_customers_group is configured with NOINHERIT to demonstrate a different role property. Both are NOLOGIN group roles.
CREATE ROLE travel_agents_group NOLOGIN INHERIT;
CREATE ROLE travel_customers_group NOLOGIN NOINHERIT;

-- 2. Create four user roles
-- Create two individual accounts for each group. They can log in, but no password is stored in the submitted SQL file. Set their passwords separately and securely if interactive login is needed.
CREATE ROLE agent_yeldar LOGIN INHERIT;
CREATE ROLE agent_dias LOGIN INHERIT;
CREATE ROLE customer_aliya LOGIN INHERIT;
CREATE ROLE customer_alibek LOGIN INHERIT;

-- 3. Add users to their groups
-- GRANT group_role TO user_role makes each individual user a member of the assigned group. Each group receives exactly two members.
GRANT travel_agents_group TO agent_yeldar, agent_dias;
GRANT travel_customers_group TO customer_aliya, customer_alibek;

-- 4. Assign group-level privileges
-- Travel agents can manage clients, bookings, passengers and payments, while customers can view public catalog information. Do not give client logins direct access to private bookings, passport information or payments without row-level restrictions.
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

-- 5. Verify created roles and properties
-- This query confirms that all six roles exist and displays the LOGIN and INHERIT attributes.
SELECT rolname, rolcanlogin, rolinherit
FROM pg_roles
WHERE rolname IN (
    'travel_agents_group', 'travel_customers_group',
    'agent_yeldar', 'agent_dias',
    'customer_aliya', 'customer_alibek'
)
ORDER BY rolname;

-- 6. Verify memberships
-- This query shows which users belong to each group.
SELECT g.rolname AS group_role,
       u.rolname AS user_role
FROM pg_auth_members m
JOIN pg_roles g ON g.oid = m.roleid
JOIN pg_roles u ON u.oid = m.member
WHERE g.rolname IN (
    'travel_agents_group', 'travel_customers_group'
)
ORDER BY g.rolname, u.rolname;

-- 7. Verify effective table privileges
-- Use built-in PostgreSQL functions to compare the database rights inherited by an agent and a customer.
SELECT x.username,
       has_table_privilege(x.username, 'public.tours', 'SELECT')
           AS can_read_tours,
       has_table_privilege(x.username, 'public.bookings', 'INSERT')
           AS can_insert_bookings,
       has_table_privilege(x.username, 'public.payments', 'SELECT')
           AS can_read_payments
FROM (VALUES ('agent_dias'), ('customer_aliya')) AS x(username);