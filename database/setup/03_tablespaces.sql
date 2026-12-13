-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Cona)
-- Phase III - Database (PDB) creation
-- ============================================================
-- Script 03 (Task 3): create data, index and temporary tablespaces.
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

SET ECHO ON
SPOOL 03_tablespaces.log
ALTER SESSION SET CONTAINER = &pdb;

-- Find the folder that holds this PDB's files and paste it below (no trailing slash).
SELECT file_name FROM dba_data_files WHERE tablespace_name = 'SYSTEM';
DEFINE datadir = 'C:\USERS\HP\DESKTOP\ORADATA\ORCL\B_20252SEN147_JOHNSON_CON_DB'

CREATE TABLESPACE &proj._data
  DATAFILE '&datadir\&proj._data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE &proj._idx
  DATAFILE '&datadir\&proj._idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE &proj._temp
  TEMPFILE '&datadir\&proj._temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Make them the admin user's defaults, with unlimited quota on data and index.
ALTER USER &fname._admin
  DEFAULT TABLESPACE &proj._data
  TEMPORARY TABLESPACE &proj._temp
  QUOTA UNLIMITED ON &proj._data
  QUOTA UNLIMITED ON &proj._idx;
SPOOL OFF
