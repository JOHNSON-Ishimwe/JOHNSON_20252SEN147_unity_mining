-- ============================================================
-- Name: [ishimwemuhire johnson]      Student ID: [20252SEN147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: audit log queries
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

COLUMN user_name FORMAT A14
COLUMN reason FORMAT A60
-- All attempts, newest first
SELECT audit_id, user_name, action_time, table_name, operation, result, reason, rows_affected
  FROM audit_log ORDER BY audit_id DESC;
-- Denied attempts per user per day (the example from the Phase 0 security-monitoring option)
SELECT user_name, TRUNC(action_time) AS day, COUNT(*) AS denied_attempts
  FROM audit_log WHERE result = 'DENIED' GROUP BY user_name, TRUNC(action_time) ORDER BY day DESC, denied_attempts DESC;
-- Allowed against denied per table
SELECT table_name, result, COUNT(*) AS attempts FROM audit_log GROUP BY table_name, result ORDER BY table_name, result;
