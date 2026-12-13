-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase IV - Validation (Task 10)
-- ============================================================
-- Use the same values as in your Phase III scripts.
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
SET LINESIZE 200
SET PAGESIZE 100

-- Script 10: row counts, orphan checks, constraint status. Take screenshots of each result.
SPOOL 10_validation.log

-- 1. Row counts: staging against the tables. A difference must be explained.
SELECT 'stg_mining' AS table_name, COUNT(*) AS row_count FROM stg_mining
UNION ALL SELECT 'concession', COUNT(*) FROM concession
UNION ALL SELECT 'company', COUNT(*) FROM company
UNION ALL SELECT 'country', COUNT(*) FROM country
UNION ALL SELECT 'province', COUNT(*) FROM province
UNION ALL SELECT 'district', COUNT(*) FROM district
UNION ALL SELECT 'commune', COUNT(*) FROM commune
UNION ALL SELECT 'commodity', COUNT(*) FROM commodity
UNION ALL SELECT 'source_document', COUNT(*) FROM source_document
UNION ALL SELECT 'concession_commodity', COUNT(*) FROM concession_commodity
UNION ALL SELECT 'concession_province', COUNT(*) FROM concession_province
UNION ALL SELECT 'concession_district', COUNT(*) FROM concession_district
UNION ALL SELECT 'concession_commune', COUNT(*) FROM concession_commune
UNION ALL SELECT 'concession_source', COUNT(*) FROM concession_source;

-- Which staging rows did not reach CONCESSION? (expected: the duplicate removed in script 06 is not here, so this should be 0)
SELECT COUNT(*) AS staging_rows_not_loaded
  FROM stg_mining s WHERE TO_NUMBER(s.map_id) NOT IN (SELECT concession_id FROM concession);

-- 2. Orphans: child rows with no parent. Every result must be 0.
SELECT 'concession without data class' AS check_name, COUNT(*) AS orphans
  FROM concession c WHERE NOT EXISTS (SELECT 1 FROM data_class d WHERE d.data_class_id = c.data_class_id)
UNION ALL SELECT 'concession with missing company', COUNT(*)
  FROM concession c WHERE c.company_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM company x WHERE x.company_id = c.company_id)
UNION ALL SELECT 'concession_commodity without concession', COUNT(*)
  FROM concession_commodity j WHERE NOT EXISTS (SELECT 1 FROM concession c WHERE c.concession_id = j.concession_id)
UNION ALL SELECT 'concession_commodity without commodity', COUNT(*)
  FROM concession_commodity j WHERE NOT EXISTS (SELECT 1 FROM commodity m WHERE m.commodity_id = j.commodity_id)
UNION ALL SELECT 'concession_province without province', COUNT(*)
  FROM concession_province j WHERE NOT EXISTS (SELECT 1 FROM province p WHERE p.province_id = j.province_id)
UNION ALL SELECT 'district with missing province', COUNT(*)
  FROM district d WHERE d.province_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM province p WHERE p.province_id = d.province_id);

-- 3. Every constraint must be ENABLED and VALIDATED.
SELECT status, validated, COUNT(*) AS constraint_count FROM user_constraints GROUP BY status, validated;
SELECT constraint_name, table_name, status, validated FROM user_constraints
 WHERE status <> 'ENABLED' OR validated <> 'VALIDATED';

-- 4. Concessions with no company, no commodity and no location (a data quality picture to explain in your report).
SELECT COUNT(*) AS without_company FROM concession WHERE company_id IS NULL;
SELECT COUNT(*) AS without_commodity FROM concession c WHERE NOT EXISTS (SELECT 1 FROM concession_commodity j WHERE j.concession_id = c.concession_id);
SPOOL OFF
