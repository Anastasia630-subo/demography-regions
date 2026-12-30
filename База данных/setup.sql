\set ON_ERROR_STOP on
\encoding UTF8
SELECT EXISTS(SELECT 1 FROM pg_database WHERE datname='demography') AS taken \gset
\if :taken
  \echo Database demography already exists. No changes were made.
  \quit
\endif
CREATE DATABASE demography WITH TEMPLATE template0 ENCODING 'UTF8';
\connect demography
BEGIN;
\ir 01_schema.sql
\ir 02_load.sql
\ir 03_checks.sql
COMMIT;
\echo SUCCESS: demography
