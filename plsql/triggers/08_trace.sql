-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: SQL Trace and TKPROF steps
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

-- Task 5: trace two different transactions, then compare them with TKPROF.
-- Transaction 1 = an ALLOWED insert (test date is a Saturday). Transaction 2 = a DENIED insert (test date is a Monday).
-- Run in SQL*Plus or SQL Developer as the admin user. Find your trace file path with the query printed after each step.

-- ---- Transaction 1: allowed
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'tx_allowed';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
EXEC rule_pkg.set_test_date(DATE '2026-12-19');
INSERT INTO company (company_name) VALUES ('TRACE TEST CO');
ROLLBACK;
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';

-- ---- Transaction 2: denied (use a NEW session so the trace file is separate)
-- CONNECT &fname._admin/<your_password>@localhost:1521/&pdb
ALTER SESSION SET TRACEFILE_IDENTIFIER = 'tx_denied';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
EXEC rule_pkg.set_test_date(DATE '2026-12-14');
INSERT INTO company (company_name) VALUES ('TRACE TEST CO');
ROLLBACK;
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;
SELECT value AS trace_file FROM v$diag_info WHERE name = 'Default Trace File';

-- ---- Format both files in an operating-system terminal (replace the paths with the two printed above):
--   tkprof "C:\path\to\xxx_tx_allowed.trc" trace\tx_allowed.txt sys=no sort=prsela,exeela,fchela
--   tkprof "C:\path\to\xxx_tx_denied.trc"  trace\tx_denied.txt  sys=no sort=prsela,exeela,fchela
-- Then compare the parse, execute and fetch counts and times in the two output files (report question 4).
