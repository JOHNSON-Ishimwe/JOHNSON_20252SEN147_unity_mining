-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase IV - Data loading, cleaning and validation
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

-- Script 05 (Task 7): staging table. Every column is text, so no row is rejected during the load.
SPOOL 05_staging_load.log
CREATE TABLE stg_mining (
  map_id VARCHAR2(500),
  min_name VARCHAR2(500),
  in_country VARCHAR2(500),
  com_web VARCHAR2(500),
  con_date VARCHAR2(500),
  issu_minis VARCHAR2(500),
  con_size_h VARCHAR2(500),
  duration VARCHAR2(500),
  inv_intent VARCHAR2(500),
  commodity VARCHAR2(500),
  min_status VARCHAR2(500),
  imp_status VARCHAR2(500),
  eia_date VARCHAR2(500),
  eia_status VARCHAR2(500),
  area_name VARCHAR2(500),
  province VARCHAR2(500),
  district VARCHAR2(500),
  commune VARCHAR2(500),
  data_class VARCHAR2(500),
  reference VARCHAR2(500),
  last_updat VARCHAR2(500),
  cap_inv VARCHAR2(500)
) TABLESPACE &proj._data;

-- Load data/staging/mining_staging.csv with SQL*Loader (run in a Windows or Linux terminal, not SQL*Plus):
--   sqlldr userid=<your_admin_user>/<your_password>@localhost:1521/<your_pdb_name> control=mining_staging.ctl log=mining_staging.log
-- or use SQL Developer: right-click the table STG_MINING > Import Data > choose the CSV, header row yes.

-- Check after loading: the file has 307 data rows.
SELECT COUNT(*) AS staging_rows FROM stg_mining;
SPOOL OFF
