-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase III - Database (PDB) creation
-- =======================================
-- ============================================================
-- Script 04 (Task 4): archive logging.
-- Run as SYSDBA in the CDB root.
-- your group name, lowercase
DEFINE grp   = 'b'
-- your student ID
DEFINE stuid = '20252SEN147'
-- your first name, lowercase
DEFINE fname = 'johnson'
-- short project name
DEFINE proj  = 'con'
-- Full name = group_studentid_firstname_project_db, max 30 characters
DEFINE pdb   = '&grp._&stuid._&fname._&proj._db'
-- Run as the PDB admin user, not as SYSDBA.
SET VERIFY OFF
ACCEPT dbpw CHAR PROMPT 'Password for &fname._admin: ' HIDE
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb
SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

-- Lookup function: how many concessions touch a province. Ignores case and extra spaces. Unknown province returns 0.
CREATE OR REPLACE FUNCTION concession_count (
  p_province_name IN province.province_name%TYPE
) RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  SELECT COUNT(DISTINCT cp.concession_id)
    INTO v_count
    FROM concession_province cp
    JOIN province p ON p.province_id = cp.province_id
   WHERE UPPER(p.province_name) = UPPER(TRIM(p_province_name));
  RETURN v_count;
END concession_count;
/
SHOW ERRORS
