# Travel Agency Database Project

**Course:** Database Theory  
**Team:** Sissingali Yeldar, Sarkytkali Dias  
**Database:** PostgreSQL

## About the project

We designed a relational database for a travel agency. It stores destinations, tours, hotels, departure dates, clients, bookings, passengers, payments, employees, offices and customer reviews. The main schema contains 13 related tables and uses primary keys, foreign keys and other constraints.

Our assignments cover data exports, window functions, PostgreSQL roles and permissions, transactions, indexes, system catalogs, query monitoring, and database backup and recovery.

## Repository contents

- `database/travel_agency.sql` — database structure and sample records. **Warning:** it drops and recreates the project tables; run only on a separate project database.
- `reports/Travel_Agency_Project_Parts_0-11.md` — text copy of the combined report. The illustrated Word document is distributed separately until uploaded to this repository.
- `sql/` — SQL scripts for the practical parts. Part 6 is included in the combined report.
- `exports/` — example CSV and JSON files generated from the project sample data.

## How to run the database

1. Install PostgreSQL and pgAdmin.
2. In pgAdmin, connect to your PostgreSQL server and create a database named `travel_agency`.
3. Open Query Tool for `travel_agency`.
4. Open `database/travel_agency.sql` and execute it. This creates and fills the 13 tables.
5. Check the imported tables:

```sql
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public' AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

To check the number of tours:

```sql
SELECT COUNT(*) AS total_tours FROM public.tours;
```

The initial sample data contains five tours. Numbers may change after running later assignments.

## Practical assignments

| Part | Topic |
| --- | --- |
| 0 | Database design, schema and normalization |
| 1 | Exporting query results to CSV |
| 2 | Exporting query results to JSON |
| 3 | Window functions and ranking |
| 4 | Advanced window functions and frames |
| 5 | Group and user roles |
| 6 | Privileges and role verification (in report) |
| 7 | Transactions, COMMIT and ROLLBACK |
| 8 | Indexes and EXPLAIN ANALYZE |
| 9 | System catalogs and constraints |
| 10 | pg_stat_statements monitoring |
| 11 | Backup, restore and verification |

**Note:** Some tasks require PostgreSQL configuration, administrator privileges, psql, or pgAdmin dialogs. For Parts 8, 10 and 11, measurements and screenshots must be taken from the local PostgreSQL installation. Do not run all SQL scripts blindly as one batch: roles, test transactions, and database creation have separate prerequisites. Follow the report for each part.

## Backup and sensitive information

We do not store live `.backup`/`.dump` database files, passwords, or production data in the repository. Sample personal details in the project SQL are demonstration records. Use a private repository until all content has been checked before public sharing.