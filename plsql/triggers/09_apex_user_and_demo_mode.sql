-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VII - Innovation support: APEX user in the audit log and demo mode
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

-- Part 1: log the APEX application user, not just the database schema.
-- In APEX every page runs as the same database schema, so SESSION_USER would always be the same name.
-- I believe the context APEX$SESSION / APP_USER holds the signed-in app user; check it works on your APEX version.
CREATE OR REPLACE PROCEDURE log_attempt (
  p_table     IN audit_log.table_name%TYPE,
  p_operation IN audit_log.operation%TYPE,
  p_result    IN audit_log.result%TYPE,
  p_reason    IN audit_log.reason%TYPE DEFAULT NULL,
  p_rows      IN audit_log.rows_affected%TYPE DEFAULT NULL
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (user_name, table_name, operation, result, reason, rows_affected)
  VALUES (NVL(SYS_CONTEXT('APEX$SESSION', 'APP_USER'), SYS_CONTEXT('USERENV', 'SESSION_USER')),
          UPPER(p_table), p_operation, p_result, p_reason, p_rows);
  COMMIT;
END log_attempt;
/

-- Part 2: demo mode. The weekday rule would block your live demo on a weekday, and rule_pkg.set_test_date only
-- lasts for one database session (APEX uses many). This stores a demo date in a table instead.
-- Say clearly in your defence that this switch exists, who can use it, and that it is for demonstration only.
CREATE TABLE demo_settings (demo_date DATE);
INSERT INTO demo_settings (demo_date) VALUES (NULL);
COMMIT;

CREATE OR REPLACE PACKAGE BODY rule_pkg AS
  g_test_date DATE;
  PROCEDURE set_test_date (p_date IN DATE) IS BEGIN g_test_date := p_date; END;
  PROCEDURE clear_test_date IS BEGIN g_test_date := NULL; END;
  FUNCTION effective_date RETURN DATE IS
    v_demo DATE;
  BEGIN
    IF g_test_date IS NOT NULL THEN RETURN g_test_date; END IF;
    SELECT MAX(demo_date) INTO v_demo FROM demo_settings;
    RETURN NVL(v_demo, SYSDATE);
  END effective_date;
END rule_pkg;
/
SHOW ERRORS

-- Switch ON before the demo (pick a Saturday), OFF afterwards:
--   UPDATE demo_settings SET demo_date = DATE '2026-12-19'; COMMIT;
--   UPDATE demo_settings SET demo_date = NULL; COMMIT;
