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
SET VERIFY OFF
ACCEPT dbpw CHAR PROMPT 'Password for &fname._admin: ' HIDE
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb
SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

-- Validation function: returns 1 when the concession's EIA status is Complete, otherwise 0.
-- Returns NUMBER (not BOOLEAN) so the same function can be used in SQL and in triggers.
CREATE OR REPLACE FUNCTION eia_complete (
  p_concession_id IN concession.concession_id%TYPE
) RETURN NUMBER IS
  c_complete CONSTANT concession.eia_status%TYPE := 'COMPLETE';
  v_status   concession.eia_status%TYPE;
BEGIN
  SELECT eia_status INTO v_status FROM concession WHERE concession_id = p_concession_id;
  IF v_status IS NOT NULL AND UPPER(TRIM(v_status)) = c_complete THEN
    RETURN 1;
  END IF;
  RETURN 0;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20011, 'Concession ' || p_concession_id || ' was not found.');
END eia_complete;
/
SHOW ERRORS
