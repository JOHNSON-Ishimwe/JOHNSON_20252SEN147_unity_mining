-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: simple triggers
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
SET LINESIZE 200
SET PAGESIZE 100

-- Task 3a: simple statement-level triggers on COMPANY and COMMODITY.
CREATE OR REPLACE TRIGGER trg_company_day_rule
BEFORE INSERT OR UPDATE OR DELETE ON company
BEGIN
  enforce_day_rule('COMPANY', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_company_day_rule;
/
CREATE OR REPLACE TRIGGER trg_commodity_day_rule
BEFORE INSERT OR UPDATE OR DELETE ON commodity
BEGIN
  enforce_day_rule('COMMODITY', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END);
END trg_commodity_day_rule;
/
-- The audit log itself must not be changed: nobody can update or delete its rows.
CREATE OR REPLACE TRIGGER trg_audit_log_protect
BEFORE UPDATE OR DELETE ON audit_log
BEGIN
  RAISE_APPLICATION_ERROR(-20101, 'The audit log cannot be changed or deleted.');
END trg_audit_log_protect;
/
SHOW ERRORS
