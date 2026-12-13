-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: audit logging and rule enforcement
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

-- Task 4: log every attempt. AUTONOMOUS_TRANSACTION means the log row is saved on its own, so it
-- survives even when the triggering statement is cancelled by RAISE_APPLICATION_ERROR (report question 3).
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
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'), UPPER(p_table), p_operation, p_result, p_reason, p_rows);
  COMMIT;
END log_attempt;
/
CREATE OR REPLACE FUNCTION deny_message (p_status IN VARCHAR2) RETURN VARCHAR2 IS
BEGIN
  RETURN CASE p_status
           WHEN 'WEEKDAY' THEN 'Changes are not allowed on weekdays (Monday to Friday). Please try again on Saturday or Sunday.'
           ELSE 'Changes are not allowed on public holidays.'
         END;
END deny_message;
/
-- Used by the simple triggers: check the day, log the attempt, and block it when forbidden.
CREATE OR REPLACE PROCEDURE enforce_day_rule (
  p_table     IN VARCHAR2,
  p_operation IN VARCHAR2
) IS
  v_status VARCHAR2(10) := day_status;
BEGIN
  IF v_status = 'OPEN' THEN
    log_attempt(p_table, p_operation, 'ALLOWED');
  ELSE
    log_attempt(p_table, p_operation, 'DENIED', 'Blocked day: ' || v_status);
    RAISE_APPLICATION_ERROR(-20100, deny_message(v_status));
  END IF;
END enforce_day_rule;
/
SHOW ERRORS
