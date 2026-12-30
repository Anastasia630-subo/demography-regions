-- В pgAdmin выберите demography и откройте Query Tool.
-- Выполняйте выделенные запросы по одному.

-- 1. Число загруженных записей
SELECT (SELECT count(*) FROM districts) AS "Округа",
       (SELECT count(*) FROM regions) AS "Регионы",
       (SELECT count(*) FROM region_year) AS "Регион и год",
       (SELECT count(*) FROM age_current) AS "Возраст и пол";

-- 2. Где миграция компенсировала естественную убыль?
SELECT region AS "Регион", births AS "Родились", deaths AS "Умерли",
       natural_change AS "Естественный прирост",
       migration_change AS "Миграционный прирост", total_change AS "Общий прирост"
FROM region_year
WHERE year=2023 AND region IN ('Калининградская область','Мурманская область')
ORDER BY region;

-- 3. Сравнение пяти лет. В 2024 году данные предварительные.
SELECT year, count(*) AS regions, sum(start_population) AS residents,
       sum(natural_change) AS natural_change, sum(migration_change) AS migration_change,
       sum(total_change) AS total_change, bool_or(preliminary) AS preliminary
FROM region_year GROUP BY year ORDER BY year;

-- 4. Возрастно-половая пирамида. Верхняя группа открытая.
SELECT CASE WHEN age_from=85 THEN '85+' ELSE age_from::text||'–'||(age_from+4)::text END AS "Возраст",
       men AS "Мужчины", women AS "Женщины"
FROM age_pyramid p JOIN regions r ON r.id=p.region_id
WHERE r.name='Калининградская область' AND observed_on=DATE '2024-01-01'
ORDER BY age_from DESC;

-- 5. Состав населения на 1 января 2025 года
SELECT r.name, s.urban, s.rural FROM settlement s JOIN regions r ON s.region_id=r.id
WHERE s.observed_on=DATE '2025-01-01' ORDER BY r.name;
