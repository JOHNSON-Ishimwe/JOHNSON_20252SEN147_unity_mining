-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Cona)
-- Phase III - Database (PDB) creation
-- =======================================
-- ============================================================
-- Script 05 (Tasks 5 and 6): EM Express and verification queries.
-- Run as SYSDBA.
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
-- 55 + the last two digits of your student ID
DEFINE emport = '5547'

SET ECHO ON
SET LINESIZE 200
SET PAGESIZE 100
COLUMN tablespace_name FORMAT A20
COLUMN file_name FORMAT A70
COLUMN username FORMAT A20
COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20
SPOOL 05_verify.log
ALTER SESSION SET CONTAINER = &pdb;

-- Task 5: EM Express HTTPS port for this PDB, then open https://localhost:&emport/em
-- If the page does not open on your version, use SQL Developer's DBA panel instead.
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(&emport);
SELECT DBMS_XDB_CONFIG.GETHTTPSPORT FROM dual;

-- Task 6, check 1: the PDB exists and is open.
SELECT name, open_mode FROM v$pdbs;

-- Check 2: the admin user's default and temporary tablespaces.
SELECT username, default_tablespace, temporary_tablespace
  FROM dba_users WHERE username = UPPER('&fname._admin');

-- Check 3: each tablespace with size, autoextend and maximum size.
SELECT tablespace_name, file_name, bytes/1024/1024 AS size_mb,
       autoextensible, maxbytes/1024/1024 AS max_mb
  FROM dba_data_files
 WHERE tablespace_name LIKE UPPER('&proj.%')
UNION ALL
SELECT tablespace_name, file_name, bytes/1024/1024,
       autoextensible, maxbytes/1024/1024
  FROM dba_temp_files
 WHERE tablespace_name LIKE UPPER('&proj.%');

-- Check 4: the archive log mode.
SELECT log_mode FROM v$database;
SPOOL OFF
