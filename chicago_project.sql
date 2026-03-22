CREATE DATABASE chicago_food_inspections;
USE chicago_food_inspections;

CREATE TABLE food_inspections (
    inspection_id        VARCHAR(50),
    dba_name             VARCHAR(255),
    aka_name             VARCHAR(255),
    license_no           VARCHAR(50),
    facility_type        VARCHAR(100),
    risk                 VARCHAR(50),
    address              VARCHAR(255),
    city                 VARCHAR(100),
    state                CHAR(5),
    zip                  VARCHAR(10),
    inspection_date      VARCHAR(30),
    inspection_type      VARCHAR(100),
    results              VARCHAR(50),
    violations           TEXT,
    latitude             VARCHAR(30),
    longitude            VARCHAR(30),
    location             TEXT,
    historical_wards     VARCHAR(50),
    zip_codes            VARCHAR(50),
    community_areas      VARCHAR(50),
    census_tracts        VARCHAR(50),
    wards                VARCHAR(50)
);

SELECT * FROM food_inspections LIMIT 5;

SELECT 
    results,
    COUNT(*) AS total_inspections,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM food_inspections), 2) AS percentage
FROM food_inspections
WHERE results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY results
ORDER BY total_inspections DESC;


SELECT 
    facility_type,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections
WHERE facility_type IS NOT NULL
GROUP BY facility_type
HAVING COUNT(*) > 50
ORDER BY fail_rate_pct DESC
LIMIT 15;


SELECT 
    zip,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections
WHERE zip IS NOT NULL AND results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY zip
HAVING COUNT(*) > 100
ORDER BY fail_rate_pct DESC
LIMIT 15;

SELECT 
    dba_name,
    address,
    zip,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct,
    RANK() OVER (ORDER BY SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) DESC) AS fail_rank
FROM food_inspections
WHERE results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY dba_name, address, zip
HAVING total_fails >= 5
ORDER BY total_fails DESC
LIMIT 20;


SELECT 
    LEFT(inspection_date, 4) AS inspection_year,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections
WHERE results IN ('Pass', 'Fail', 'Pass w/ Conditions')
AND inspection_date IS NOT NULL
GROUP BY inspection_year
ORDER BY inspection_year ASC;


SELECT 
    dba_name,
    facility_type,
    address,
    zip,
    risk,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    RANK() OVER (PARTITION BY zip ORDER BY SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) DESC) AS rank_in_zip
FROM food_inspections
WHERE risk = 'Risk 1 (High)'
AND results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY dba_name, facility_type, address, zip, risk
HAVING total_fails >= 3
ORDER BY total_fails DESC
LIMIT 20;

SELECT 
    inspection_type,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections
WHERE results IN ('Pass', 'Fail', 'Pass w/ Conditions')
AND inspection_type IS NOT NULL
GROUP BY inspection_type
HAVING COUNT(*) > 100
ORDER BY fail_rate_pct DESC;


SELECT 
    f.risk,
    f.facility_type,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN f.results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN f.results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections f
JOIN (
    SELECT DISTINCT risk 
    FROM food_inspections 
    WHERE risk IS NOT NULL
) r ON f.risk = r.risk
WHERE f.results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY f.risk, f.facility_type
HAVING COUNT(*) > 100
ORDER BY fail_rate_pct DESC
LIMIT 15;

