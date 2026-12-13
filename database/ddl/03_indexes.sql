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

-- Script 03: indexes, all stored in the index tablespace.
SPOOL 03_indexes.log

-- Foreign key columns
CREATE INDEX idx_district_province_id ON district (province_id) TABLESPACE &proj._idx;
CREATE INDEX idx_commune_district_id ON commune (district_id) TABLESPACE &proj._idx;
CREATE INDEX idx_company_country_id ON company (country_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_company_id ON concession (company_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_data_class_id ON concession (data_class_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_commodity_commodity_id ON concession_commodity (commodity_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_province_province_id ON concession_province (province_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_district_district_id ON concession_district (district_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_commune_commune_id ON concession_commune (commune_id) TABLESPACE &proj._idx;
CREATE INDEX idx_concession_source_source_id ON concession_source (source_id) TABLESPACE &proj._idx;

-- Composite index: the EIA check filters on both columns together
CREATE INDEX idx_concession_status_eia ON concession (registry_status, eia_status) TABLESPACE &proj._idx;
-- Date searches
CREATE INDEX idx_concession_contract_date ON concession (contract_date) TABLESPACE &proj._idx;
-- Function-based index: case-insensitive company search
CREATE INDEX idx_company_upper_name ON company (UPPER(company_name)) TABLESPACE &proj._idx;

-- Execution plan before and after (run after the data is loaded in Task 9).
-- 1. Run this, then drop the index and run it again to compare:
--    EXPLAIN PLAN FOR SELECT * FROM company WHERE UPPER(company_name) = 'CHEA RAVY CO., LTD.';
--    SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);
--    DROP INDEX idx_company_upper_name;   -- then repeat the two lines above and recreate it
SPOOL OFF
