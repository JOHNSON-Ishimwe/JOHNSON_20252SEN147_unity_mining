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

-- Runs the checklist from the Phase VI document. Keep the output and screenshots.
-- Test dates: Monday 2026-12-14 (weekday), Saturday 2026-12-19 (open), Saturday 2026-12-26 (Boxing Day holiday).
SPOOL phase6_tests.log
COLUMN user_name FORMAT A14
COLUMN reason FORMAT A60

PROMPT ===== Test 1: weekday - INSERT, UPDATE and DELETE must be denied =====
EXEC rule_pkg.set_test_date(DATE '2026-12-14');
SELECT day_status AS status_today FROM dual;
INSERT INTO company (company_name) VALUES ('P6 TEST CO');
UPDATE company SET website = 'x' WHERE company_id = (SELECT MIN(company_id) FROM company);
DELETE FROM company WHERE company_id = (SELECT MIN(company_id) FROM company);
UPDATE concession SET area_name = area_name WHERE concession_id = (SELECT MIN(concession_id) FROM concession);

PROMPT ===== Test 2: weekend - INSERT must be allowed =====
EXEC rule_pkg.set_test_date(DATE '2026-12-19');
SELECT day_status AS status_today FROM dual;
INSERT INTO company (company_name) VALUES ('P6 TEST CO');
ROLLBACK;

PROMPT ===== Test 3: holiday (Boxing Day, a Saturday) - INSERT must be denied =====
EXEC rule_pkg.set_test_date(DATE '2026-12-26');
SELECT day_status AS status_today FROM dual;
INSERT INTO company (company_name) VALUES ('P6 TEST CO');

PROMPT ===== Test 4: EIA rule on a weekend - ACTIVE without a complete EIA must be denied =====
EXEC rule_pkg.set_test_date(DATE '2026-12-19');
UPDATE concession SET registry_status = 'ACTIVE'
 WHERE concession_id = (SELECT MIN(concession_id) FROM concession WHERE eia_status IS NULL);
UPDATE concession SET registry_status = 'ACTIVE'
 WHERE concession_id = (SELECT MIN(concession_id) FROM concession WHERE UPPER(eia_status) = 'COMPLETE');
ROLLBACK;

PROMPT ===== Test 5: every attempt, allowed or denied, with the user name =====
SELECT audit_id, user_name, action_time, table_name, operation, result, reason, rows_affected
  FROM audit_log ORDER BY audit_id;

PROMPT ===== Test 6: the audit log cannot be changed =====
DELETE FROM audit_log;

EXEC rule_pkg.clear_test_date;

PROMPT ===== Test 7: users without privileges are blocked =====
ACCEPT viewerpw CHAR PROMPT 'Password for viewer_user: ' HIDE
CONNECT viewer_user/&viewerpw@localhost:1521/&pdb
INSERT INTO &fname._admin.company (company_name) VALUES ('X');
SELECT COUNT(*) AS views_visible FROM &fname._admin.vw_province_summary;
ACCEPT officerpw CHAR PROMPT 'Password for officer_user: ' HIDE
CONNECT officer_user/&officerpw@localhost:1521/&pdb
INSERT INTO &fname._admin.company (company_name) VALUES ('X');
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb

PROMPT ===== Test 8: SQL injection - see 07_sql_injection.sql for the test and its output =====
SPOOL OFF
