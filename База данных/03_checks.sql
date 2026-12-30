CREATE TEMP TABLE expected(y integer,b integer,d integer,n integer,a integer,l integer,m integer,t integer) ON COMMIT DROP;
\copy expected FROM 'check_totals.csv' CSV
DO $$
BEGIN
 IF (SELECT count(*) FROM regions)<>85 OR (SELECT count(*) FROM districts)<>8 OR
 (SELECT count(*) FROM region_year WHERE start_population IS NOT NULL)<>425 OR
 (SELECT count(*) FROM age_current)<>42925 OR (SELECT count(*) FROM age_pyramid)<>7650 OR
 (SELECT count(*) FROM settlement)<>85 OR
 (SELECT count(*) FROM region_year WHERE reconstructed)<>4 OR
 (SELECT count(*) FROM region_year WHERE preliminary)<>85 OR
 (SELECT count(*) FROM expected)<>5 OR EXISTS (
 SELECT * FROM expected EXCEPT SELECT year,sum(births),sum(deaths),sum(natural_change),sum(arrivals),sum(departures),sum(migration_change),sum(total_change) FROM region_year GROUP BY year)
 THEN RAISE EXCEPTION 'Data checks failed'; END IF;
END $$;
SELECT year,count(*) AS regions,sum(start_population) AS residents,sum(natural_change) AS natural_change,sum(migration_change) AS migration_change FROM region_year GROUP BY year ORDER BY year;
SELECT count(*) AS tables FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE';
SELECT * FROM region_year WHERE region='Калининградская область' AND year=2023;
