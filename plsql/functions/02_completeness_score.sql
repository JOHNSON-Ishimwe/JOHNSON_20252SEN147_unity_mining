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

-- Calculation function: percentage of 8 key fields that are filled in for one concession.
CREATE OR REPLACE FUNCTION completeness_score (
  p_concession_id IN concession.concession_id%TYPE
) RETURN NUMBER IS
  c_fields CONSTANT PLS_INTEGER := 8;
  v_filled PLS_INTEGER;
BEGIN
  SELECT NVL2(concession_name, 1, 0) + NVL2(company_id, 1, 0) + NVL2(contract_date, 1, 0)
       + NVL2(duration_years, 1, 0) + NVL2(size_hectares, 1, 0) + NVL2(eia_status, 1, 0)
       + NVL2(mining_status, 1, 0) + NVL2(issuing_ministry, 1, 0)
    INTO v_filled
    FROM concession
   WHERE concession_id = p_concession_id;
  RETURN ROUND(v_filled * 100 / c_fields, 1);
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20011, 'Concession ' || p_concession_id || ' was not found.');
END completeness_score;
/
SHOW ERRORS
