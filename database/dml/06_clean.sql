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

-- Script 06 (Task 8): cleaning. Each step prints how many rows it changed. Keep the output as evidence.
SPOOL 06_clean.log

-- Step 1: trim spaces in every text column.
BEGIN
  FOR c IN (SELECT column_name FROM user_tab_columns WHERE table_name = 'STG_MINING') LOOP
    EXECUTE IMMEDIATE 'UPDATE stg_mining SET ' || c.column_name || ' = TRIM(' || c.column_name ||
                      ') WHERE ' || c.column_name || ' <> TRIM(' || c.column_name || ')';
    IF SQL%ROWCOUNT > 0 THEN DBMS_OUTPUT.PUT_LINE('Step 1 trimmed ' || c.column_name || ': ' || SQL%ROWCOUNT); END IF;
  END LOOP;
  COMMIT;
END;
/

-- Step 2: placeholder text becomes NULL ("Not found", "Not yet available").
BEGIN
  FOR c IN (SELECT column_name FROM user_tab_columns WHERE table_name = 'STG_MINING' AND column_name <> 'MAP_ID') LOOP
    EXECUTE IMMEDIATE 'UPDATE stg_mining SET ' || c.column_name || ' = NULL WHERE UPPER(' || c.column_name ||
                      ') IN (''NOT FOUND'', ''NOT YET AVAILABLE'')';
    IF SQL%ROWCOUNT > 0 THEN DBMS_OUTPUT.PUT_LINE('Step 2 placeholders to NULL in ' || c.column_name || ': ' || SQL%ROWCOUNT); END IF;
  END LOOP;
  COMMIT;
END;
/

-- Step 3: merge spelling variants.
DECLARE n NUMBER;
BEGIN
  UPDATE stg_mining SET inv_intent = 'Concession for mining'
   WHERE LOWER(inv_intent) = 'concession for mining' AND inv_intent <> 'Concession for mining';
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 3 inv_intent spelling merged: ' || n);
  UPDATE stg_mining SET commodity = REGEXP_REPLACE(commodity, '\s*;\s*', '; ')
   WHERE commodity LIKE '%;%' AND commodity <> REGEXP_REPLACE(commodity, '\s*;\s*', '; ');
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 3 commodity separators tidied: ' || n);
  COMMIT;
END;
/

-- Step 4: dates found in the issuing ministry column are not ministries, so they become NULL.
-- Assumption: I do not treat them as contract dates. Change this only if you can justify it.
DECLARE n NUMBER;
BEGIN
  UPDATE stg_mining SET issu_minis = NULL WHERE REGEXP_LIKE(issu_minis, '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$');
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 4 date values removed from issu_minis: ' || n);
  COMMIT;
END;
/

-- Step 5: exact duplicate rows (all columns equal except map_id). Look first, then delete.
SELECT map_id, min_name, province, district FROM stg_mining s
 WHERE EXISTS (SELECT 1 FROM stg_mining t WHERE t.map_id <> s.map_id
   AND DECODE(t.min_name,s.min_name,1,0)=1 AND DECODE(t.province,s.province,1,0)=1
   AND DECODE(t.district,s.district,1,0)=1 AND DECODE(t.commune,s.commune,1,0)=1
   AND DECODE(t.commodity,s.commodity,1,0)=1 AND DECODE(t.con_size_h,s.con_size_h,1,0)=1
   AND DECODE(t.reference,s.reference,1,0)=1 AND DECODE(t.data_class,s.data_class,1,0)=1)
 ORDER BY min_name, TO_NUMBER(map_id);

-- Keep the lowest map_id of each duplicate group.
DECLARE n NUMBER;
BEGIN
  DELETE FROM stg_mining WHERE ROWID IN (
    SELECT rid FROM (
      SELECT ROWID AS rid,
             ROW_NUMBER() OVER (PARTITION BY min_name, in_country, com_web, con_date, issu_minis, con_size_h,
                                duration, inv_intent, commodity, min_status, imp_status, eia_date, eia_status,
                                area_name, province, district, commune, data_class, reference, last_updat, cap_inv
                                ORDER BY TO_NUMBER(map_id)) AS rn
        FROM stg_mining) WHERE rn > 1);
  n := SQL%ROWCOUNT; DBMS_OUTPUT.PUT_LINE('Step 5 duplicate rows removed: ' || n);
  COMMIT;
END;
/
SELECT COUNT(*) AS rows_after_cleaning FROM stg_mining;
SPOOL OFF
