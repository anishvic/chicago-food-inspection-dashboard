# Chicago Food Inspection Intelligence Dashboard

## Project Overview
This project analyzes 196,825 public food inspection records from the City of Chicago to uncover failure patterns, repeat violations, and high-risk establishments. The analysis was conducted using SQL for data extraction and aggregation, and Power BI for interactive dashboard visualization.

---

## Tools and Technologies
| Tool | Purpose |
|------|---------|
| MySQL | Data storage and SQL analysis |
| Power BI | Interactive dashboard and visualization |
| Git | Version control |
| Dataset | City of Chicago Open Data Portal |

---

## Project Structure
```
chicago-food-inspection-dashboard/
│
├── dataset/
│   └── food-inspections.csv        
│
├── chicago_project.sql             
├── Chicago_Food_Dashboard.pbix     
├── screenshots/
│   └── dashboard.png               
└── README.md
```

---

## Dashboard Preview
![Dashboard](screenshots/dashboard.png)

---

## SQL Analysis

### Query 1 — Overall Pass/Fail Breakdown
```sql
SELECT 
    results,
    COUNT(*) AS total_inspections,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM food_inspections), 2) AS percentage
FROM food_inspections
WHERE results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY results
ORDER BY total_inspections DESC;
```
**Finding:** 19.35% of all Chicago food inspections result in a failure.

---

### Query 2 — Failure Rate by Facility Type
```sql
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
```
**Finding:** Identifies which facility types carry the highest failure rates across the city.

---

### Query 3 — High Risk ZIP Codes
```sql
SELECT 
    zip,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections
WHERE zip IS NOT NULL 
AND results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY zip
HAVING COUNT(*) > 100
ORDER BY fail_rate_pct DESC
LIMIT 15;
```
**Finding:** ZIP code 60619 has the highest failure rate at 30.11%.

---

### Query 4 — Repeat Violators
```sql
SELECT 
    dba_name, address, zip,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    RANK() OVER (ORDER BY SUM(CASE WHEN results = 'Fail' THEN 1 ELSE 0 END) DESC) AS fail_rank
FROM food_inspections
WHERE results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY dba_name, address, zip
HAVING total_fails >= 5
ORDER BY total_fails DESC
LIMIT 20;
```
**Finding:** Ranks establishments with repeated failures to support targeted inspection prioritization.

---

### Query 5 — Violation Trends Over Time
```sql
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
```
**Finding:** Failure rates declined from 25.91% in 2010 to approximately 22% in recent years.

---

### Query 6 — High Risk Establishments Ranked by ZIP Code
```sql
SELECT 
    dba_name, facility_type, address, zip, risk,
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
```
**Finding:** Ranks the highest-risk establishments within each ZIP code using window functions.

---

### Query 7 — Inspection Type vs Failure Rate
```sql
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
```
**Finding:** License-Task Force inspections carry the highest failure rate at 60.86%.

---

### Query 8 — Risk Level vs Failure Rate by Facility Type (JOIN)
```sql
SELECT 
    f.risk, f.facility_type,
    COUNT(*) AS total_inspections,
    SUM(CASE WHEN f.results = 'Fail' THEN 1 ELSE 0 END) AS total_fails,
    ROUND(SUM(CASE WHEN f.results = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS fail_rate_pct
FROM food_inspections f
JOIN (
    SELECT DISTINCT risk FROM food_inspections WHERE risk IS NOT NULL
) r ON f.risk = r.risk
WHERE f.results IN ('Pass', 'Fail', 'Pass w/ Conditions')
GROUP BY f.risk, f.facility_type
HAVING COUNT(*) > 100
ORDER BY fail_rate_pct DESC
LIMIT 15;
```
**Finding:** Cross-analyzes official risk classification against actual inspection outcomes by facility type.

---

## Key Findings
- 19.35% of all inspections result in a failure
- ZIP code 60619 recorded the highest failure rate at 30.11%
- License-Task Force inspections fail at a rate of 60.86%
- Failure rates have declined from 25.91% in 2010 to approximately 22% in recent years
- Restaurants account for the largest volume of failed inspections across all facility types

---

## Dataset
- **Source:** City of Chicago Open Data Portal
- **Records:** 196,825 inspections
- **Period:** January 2010 to Present
- **Link:** https://data.cityofchicago.org/Health-Human-Services/Food-Inspections/4ijn-s7e5

---

## Author
**Anish Bipin Vichare**  
MS Information Systems — Applied Data Science, Binghamton University  
LinkedIn: https://linkedin.com/in/anish-vichare
