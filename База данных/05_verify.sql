\set ON_ERROR_STOP on
\pset pager off
BEGIN READ ONLY;
SELECT current_database() AS database, current_date AS checked_on,
       count(*) FILTER (WHERE table_type='BASE TABLE') AS tables,
       count(*) FILTER (WHERE table_type='VIEW') AS views
FROM information_schema.tables WHERE table_schema='public';
SELECT count(*) AS foreign_keys FROM information_schema.table_constraints
WHERE table_schema='public' AND constraint_type='FOREIGN KEY';
\copy (SELECT c.relname, pg_get_constraintdef(k.oid) FROM pg_constraint k JOIN pg_class c ON c.oid=k.conrelid WHERE c.relnamespace='public'::regnamespace AND k.contype IN ('p','f') ORDER BY 1,2) TO 'keys_live.csv' CSV
\ir 04_demo.sql
COMMIT;
