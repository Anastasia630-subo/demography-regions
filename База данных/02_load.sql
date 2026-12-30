INSERT INTO sources(id,title,publisher,url) VALUES
(1,'Родившиеся','ЕМИСС','https://www.fedstat.ru/indicator/31606'),
(2,'Умершие','ЕМИСС','https://www.fedstat.ru/indicator/31617'),
(3,'Прибывшие','ЕМИСС','https://www.fedstat.ru/indicator/43514'),
(4,'Выбывшие','ЕМИСС','https://www.fedstat.ru/indicator/43513'),
(5,'2024, предварительные итоги','Росстат','https://www.rosstat.gov.ru/storage/mediabank/osn-01-2025.pdf#page=286'),
(6,'Численность на конец года','Росстат','https://rosstat.gov.ru/storage/mediabank/Region_Pokaz_2024.pdf#page=46'),
(7,'Оценка на 01.01.2025','Миркарт по данным Росстата','https://www.xn--80apggvco.xn--p1ai/chislennost-naseleniya-rossii-po-regionam-2025'),
(8,'Мужчины','ЕМИСС','https://www.fedstat.ru/indicator/31548'),
(9,'Женщины','ЕМИСС','https://www.fedstat.ru/indicator/33459');
INSERT INTO imports(source_id,filename,rows_added,status)
SELECT id,'stats.csv',CASE WHEN id IN (5,7) THEN 85 ELSE 340 END,'loaded' FROM sources WHERE id<=7 ORDER BY id;
INSERT INTO imports(source_id,filename,rows_added,status) VALUES
(8,'age.csv',42925,'loaded'),(9,'age.csv',42925,'loaded'),(7,'settlement.csv',85,'loaded');
\copy districts(id,name) FROM 'districts.csv' CSV
\copy regions(id,district_id,name) FROM 'regions.csv' CSV
\copy demographic_stats(region_id,year,births,deaths,arrivals,departures,published_end_population,precision_people,preliminary,reconstructed) FROM 'stats.csv' CSV
\copy age_sex(region_id,observed_on,age,men,women,male_import,female_import) FROM 'age.csv' CSV
\copy settlement(region_id,observed_on,urban,rural,import_id) FROM 'settlement.csv' CSV
INSERT INTO stats_imports
SELECT s.id, x.i,x.metric FROM demographic_stats s CROSS JOIN
(VALUES (1,'births'),(2,'deaths'),(3,'arrivals'),(4,'departures'),(5,'movement'),(6,'population'),(7,'population')) x(i,metric)
WHERE (s.year=2024)=(x.i IN (5,7));
INSERT INTO topics(title,position) VALUES ('Численность и размещение населения России',1),('Рождаемость, смертность и естественный прирост',2),('Миграция населения',3),('Возрастной и половой состав населения',4),('Городское и сельское население',5),('Демографическая динамика и моделирование',6);
INSERT INTO task_types(name,grading) VALUES ('Один ответ','auto'),('Несколько ответов','auto'),('Числовой ответ','auto'),('Соответствие','auto'),('Последовательность','auto'),('Анализ диаграммы','auto'),('Развёрнутый ответ','manual');
INSERT INTO achievements(name,rule_code,threshold) VALUES ('Первое знакомство','lesson',1),('Исследователь','regions10',10),('Знаток России','regions85',85),('Демограф','calculation',20),('Без ошибок','perfect',1),('Аналитик','scenario',5),('Отличник','above90',5),('Географ','topic',6);
CREATE VIEW age_current AS SELECT DISTINCT ON (region_id,observed_on,age) * FROM age_sex ORDER BY region_id,observed_on,age,version_no DESC;
CREATE VIEW age_pyramid AS SELECT region_id,observed_on,least(age/5*5,85) AS age_from,sum(men) AS men,sum(women) AS women FROM age_current GROUP BY 1,2,3;
CREATE VIEW region_year AS
SELECT r.name AS region, s.year, p.start_population, s.births,s.deaths,s.arrivals,s.departures,
s.births-s.deaths AS natural_change,s.arrivals-s.departures AS migration_change,
s.births-s.deaths+s.arrivals-s.departures AS total_change,s.preliminary,s.reconstructed
FROM (SELECT DISTINCT ON (region_id,year) * FROM demographic_stats ORDER BY region_id,year,version_no DESC) s
JOIN regions r ON r.id=s.region_id
LEFT JOIN (SELECT region_id,observed_on,sum(men+women) AS start_population FROM age_current GROUP BY 1,2) p
ON p.region_id=s.region_id AND p.observed_on=make_date(s.year,1,1);
CREATE VIEW group_recipients AS SELECT a.id AS assignment_id,m.student_id FROM assignments a JOIN memberships m ON m.group_id=a.group_id AND m.joined_at<=a.assigned_at AND (m.left_at IS NULL OR a.assigned_at<m.left_at) UNION SELECT id,student_id FROM assignments WHERE student_id IS NOT NULL;
