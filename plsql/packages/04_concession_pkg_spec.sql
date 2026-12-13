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

-- Public part of the package. Everything declared here can be called from outside.
CREATE OR REPLACE PACKAGE concession_pkg AS
  -- Values that could change later are named once here instead of being typed in the code.
  c_status_draft    CONSTANT concession.registry_status%TYPE := 'DRAFT';
  c_status_active   CONSTANT concession.registry_status%TYPE := 'ACTIVE';
  c_status_on_hold  CONSTANT concession.registry_status%TYPE := 'ON_HOLD';
  c_status_archived CONSTANT concession.registry_status%TYPE := 'ARCHIVED';

  -- User-defined exceptions
  e_eia_incomplete  EXCEPTION;  PRAGMA EXCEPTION_INIT(e_eia_incomplete, -20010);
  e_not_found       EXCEPTION;  PRAGMA EXCEPTION_INIT(e_not_found,      -20011);
  e_duplicate       EXCEPTION;  PRAGMA EXCEPTION_INIT(e_duplicate,      -20012);
  e_invalid_status  EXCEPTION;  PRAGMA EXCEPTION_INIT(e_invalid_status, -20013);

  PROCEDURE register_concession (
    p_concession_id IN  concession.concession_id%TYPE,
    p_name          IN  concession.concession_name%TYPE,
    p_company_name  IN  company.company_name%TYPE,
    p_data_class    IN  data_class.class_name%TYPE,
    p_size_ha       IN  concession.size_hectares%TYPE,
    p_message       OUT VARCHAR2);

  PROCEDURE set_status (
    p_concession_id IN     concession.concession_id%TYPE,
    p_status        IN OUT concession.registry_status%TYPE);

  PROCEDURE add_commodity (
    p_concession_id IN concession.concession_id%TYPE,
    p_commodity     IN commodity.commodity_name%TYPE);

  PROCEDURE update_eia (
    p_concession_id IN  concession.concession_id%TYPE,
    p_eia_status    IN  concession.eia_status%TYPE,
    p_eia_date      IN  concession.eia_date%TYPE DEFAULT NULL,
    p_score         OUT NUMBER);

  PROCEDURE report_missing_data (p_batch_size IN PLS_INTEGER DEFAULT 20);
END concession_pkg;
/
SHOW ERRORS
