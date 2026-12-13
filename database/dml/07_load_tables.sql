-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase IV - Data loading, cleaning and validation
-- ============================================================
DEFINE grp   = 'b'
DEFINE stuid = '20252SEN147'
DEFINE fname = 'johnson'
DEFINE proj  = 'con'
DEFINE pdb   = '&grp._&stuid._&fname._&proj._db'
-- Run as the PDB admin user, not as SYSDBA.
SET VERIFY OFF
ACCEPT dbpw CHAR PROMPT 'Password for &fname._admin: ' HIDE
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb
SET ECHO ON
SET SERVEROUTPUT ON

-- Script 07 (Task 9): move data from staging into the tables, parents first.
SPOOL 07_load_tables.log

-- 1 Lookups
INSERT INTO country (country_name) SELECT DISTINCT in_country FROM stg_mining WHERE in_country IS NOT NULL;
INSERT INTO data_class (class_name) SELECT DISTINCT data_class FROM stg_mining WHERE data_class IS NOT NULL;
INSERT INTO commodity (commodity_name)
SELECT DISTINCT UPPER(SUBSTR(part, 1, 1)) || LOWER(SUBSTR(part, 2)) FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.commodity, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.commodity, ';') + 1
         WHERE s.commodity IS NOT NULL) WHERE part IS NOT NULL;
INSERT INTO source_document (file_name) SELECT DISTINCT part FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.reference, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.reference, ';') + 1
         WHERE s.reference IS NOT NULL) WHERE part IS NOT NULL;

-- 2 Provinces, then districts and communes.
-- The source does not say which commune belongs to which district, so the parent is filled only when the
-- row has a single province (or district) and left NULL otherwise.
INSERT INTO province (province_name) SELECT DISTINCT part FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.province, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.province, ';') + 1
         WHERE s.province IS NOT NULL) WHERE part IS NOT NULL;

INSERT INTO district (district_name, province_id)
SELECT DISTINCT TRIM(s.district), p.province_id
  FROM stg_mining s JOIN province p ON p.province_name = TRIM(s.province)
 WHERE s.district IS NOT NULL AND s.district NOT LIKE '%;%' AND s.province NOT LIKE '%;%';
INSERT INTO district (district_name)
SELECT DISTINCT part FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.district, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.district, ';') + 1
         WHERE s.district IS NOT NULL) WHERE part IS NOT NULL
   AND part NOT IN (SELECT district_name FROM district);

INSERT INTO commune (commune_name, district_id)
SELECT DISTINCT TRIM(s.commune), d.district_id
  FROM stg_mining s JOIN district d ON d.district_name = TRIM(s.district)
 WHERE s.commune IS NOT NULL AND s.commune NOT LIKE '%;%' AND s.district NOT LIKE '%;%'
   AND (SELECT COUNT(*) FROM district d2 WHERE d2.district_name = d.district_name) = 1;
INSERT INTO commune (commune_name)
SELECT DISTINCT part FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.commune, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.commune, ';') + 1
         WHERE s.commune IS NOT NULL) WHERE part IS NOT NULL
   AND part NOT IN (SELECT commune_name FROM commune);

-- 3 Companies (the concession name is used as the company name, see the field mapping decision)
INSERT INTO company (company_name, country_id, website)
SELECT s.min_name, MIN(ct.country_id), MIN(s.com_web)
  FROM stg_mining s LEFT JOIN country ct ON ct.country_name = s.in_country
 WHERE s.min_name IS NOT NULL GROUP BY s.min_name;

-- 4 Concessions: text converted to DATE and NUMBER; a value that cannot convert becomes NULL, not an error.
INSERT INTO concession (concession_id, concession_name, company_id, data_class_id, contract_date, duration_years,
                        size_hectares, investment_intent, mining_status, implementation_status, eia_date,
                        eia_status, area_name, issuing_ministry, capital_invested, last_updated)
SELECT TO_NUMBER(s.map_id), s.min_name, co.company_id, dc.data_class_id,
       COALESCE(TO_DATE(s.con_date DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
                TO_DATE(s.con_date DEFAULT NULL ON CONVERSION ERROR, 'DD Month YYYY', 'NLS_DATE_LANGUAGE=ENGLISH')),
       -- A bare number is read as years (assumption, say so in your report).
       CASE WHEN REGEXP_LIKE(s.duration, '^[0-9]+(\.[0-9]+)?$') THEN TO_NUMBER(s.duration)
            WHEN REGEXP_LIKE(s.duration, '^[0-9]+ years?$', 'i') THEN TO_NUMBER(REGEXP_SUBSTR(s.duration, '[0-9]+'))
            WHEN REGEXP_LIKE(s.duration, '^[0-9]+ months?$', 'i') THEN ROUND(TO_NUMBER(REGEXP_SUBSTR(s.duration, '[0-9]+')) / 12, 2)
       END,
       TO_NUMBER(s.con_size_h DEFAULT NULL ON CONVERSION ERROR), s.inv_intent, s.min_status, s.imp_status,
       TO_DATE(s.eia_date DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
       s.eia_status, s.area_name, s.issu_minis,
       TO_NUMBER(s.cap_inv DEFAULT NULL ON CONVERSION ERROR),
       TO_DATE(s.last_updat DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY')
  FROM stg_mining s
  LEFT JOIN company co    ON co.company_name = s.min_name
  JOIN data_class dc      ON dc.class_name = s.data_class;

-- 5 Junction tables
INSERT INTO concession_commodity (concession_id, commodity_id)
SELECT DISTINCT TO_NUMBER(x.map_id), cm.commodity_id
  FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.commodity, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.commodity, ';') + 1
         WHERE s.commodity IS NOT NULL) x
  JOIN commodity cm ON cm.commodity_name = UPPER(SUBSTR(x.part, 1, 1)) || LOWER(SUBSTR(x.part, 2))
 WHERE x.part IS NOT NULL AND TO_NUMBER(x.map_id) IN (SELECT concession_id FROM concession);

INSERT INTO concession_source (concession_id, source_id)
SELECT DISTINCT TO_NUMBER(x.map_id), sd.source_id
  FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.reference, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.reference, ';') + 1
         WHERE s.reference IS NOT NULL) x JOIN source_document sd ON sd.file_name = x.part
 WHERE x.part IS NOT NULL AND TO_NUMBER(x.map_id) IN (SELECT concession_id FROM concession);

INSERT INTO concession_province (concession_id, province_id)
SELECT DISTINCT TO_NUMBER(x.map_id), p.province_id
  FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.province, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.province, ';') + 1
         WHERE s.province IS NOT NULL) x JOIN province p ON p.province_name = x.part
 WHERE x.part IS NOT NULL AND TO_NUMBER(x.map_id) IN (SELECT concession_id FROM concession);

-- Districts: when a name exists under several provinces, prefer the one in the concession's own province.
INSERT INTO concession_district (concession_id, district_id)
SELECT DISTINCT TO_NUMBER(x.map_id),
       (SELECT d.district_id FROM district d WHERE d.district_name = x.part
         ORDER BY CASE WHEN d.province_id IN (SELECT cp.province_id FROM concession_province cp
                                               WHERE cp.concession_id = TO_NUMBER(x.map_id)) THEN 0 ELSE 1 END, d.district_id
         FETCH FIRST 1 ROW ONLY)
  FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.district, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.district, ';') + 1
         WHERE s.district IS NOT NULL) x
 WHERE x.part IS NOT NULL AND TO_NUMBER(x.map_id) IN (SELECT concession_id FROM concession);

INSERT INTO concession_commune (concession_id, commune_id)
SELECT DISTINCT TO_NUMBER(x.map_id),
       (SELECT m.commune_id FROM commune m WHERE m.commune_name = x.part
         ORDER BY CASE WHEN m.district_id IN (SELECT cd.district_id FROM concession_district cd
                                               WHERE cd.concession_id = TO_NUMBER(x.map_id)) THEN 0 ELSE 1 END, m.commune_id
         FETCH FIRST 1 ROW ONLY)
  FROM (SELECT s.map_id, TRIM(REGEXP_SUBSTR(s.commune, '[^;]+', 1, n.lvl)) AS part
          FROM stg_mining s
          JOIN (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 30) n ON n.lvl <= REGEXP_COUNT(s.commune, ';') + 1
         WHERE s.commune IS NOT NULL) x
 WHERE x.part IS NOT NULL AND TO_NUMBER(x.map_id) IN (SELECT concession_id FROM concession);

COMMIT;

-- Row counts per table (keep as evidence)
SELECT 'stg_mining' AS table_name, COUNT(*) AS row_count FROM stg_mining
UNION ALL SELECT 'concession', COUNT(*) FROM concession
UNION ALL SELECT 'company', COUNT(*) FROM company
UNION ALL SELECT 'province', COUNT(*) FROM province
UNION ALL SELECT 'district', COUNT(*) FROM district
UNION ALL SELECT 'commune', COUNT(*) FROM commune
UNION ALL SELECT 'commodity', COUNT(*) FROM commodity
UNION ALL SELECT 'concession_commodity', COUNT(*) FROM concession_commodity;
SPOOL OFF
