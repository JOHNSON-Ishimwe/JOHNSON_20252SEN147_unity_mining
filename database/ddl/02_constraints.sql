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
SET VERIFY OFF
ACCEPT dbpw CHAR PROMPT 'Password for &fname._admin: ' HIDE
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb
SET ECHO ON

-- Script 02: named PRIMARY KEY, UNIQUE, FOREIGN KEY and CHECK constraints.
SPOOL 02_constraints.log

-- PRIMARY KEYS (index stored in the index tablespace)
ALTER TABLE province ADD CONSTRAINT pk_province PRIMARY KEY (province_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE district ADD CONSTRAINT pk_district PRIMARY KEY (district_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE commune ADD CONSTRAINT pk_commune PRIMARY KEY (commune_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE country ADD CONSTRAINT pk_country PRIMARY KEY (country_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE company ADD CONSTRAINT pk_company PRIMARY KEY (company_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE commodity ADD CONSTRAINT pk_commodity PRIMARY KEY (commodity_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE data_class ADD CONSTRAINT pk_data_class PRIMARY KEY (data_class_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE source_document ADD CONSTRAINT pk_source_document PRIMARY KEY (source_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE concession ADD CONSTRAINT pk_concession PRIMARY KEY (concession_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE concession_commodity ADD CONSTRAINT pk_concession_commodity PRIMARY KEY (concession_id, commodity_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE concession_province ADD CONSTRAINT pk_concession_province PRIMARY KEY (concession_id, province_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE concession_district ADD CONSTRAINT pk_concession_district PRIMARY KEY (concession_id, district_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE concession_commune ADD CONSTRAINT pk_concession_commune PRIMARY KEY (concession_id, commune_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE concession_source ADD CONSTRAINT pk_concession_source PRIMARY KEY (concession_id, source_id) USING INDEX TABLESPACE &proj._idx;

-- UNIQUE
ALTER TABLE province ADD CONSTRAINT uq_province_province_name UNIQUE (province_name) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE country ADD CONSTRAINT uq_country_country_name UNIQUE (country_name) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE company ADD CONSTRAINT uq_company_company_name UNIQUE (company_name) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE commodity ADD CONSTRAINT uq_commodity_commodity_name UNIQUE (commodity_name) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE data_class ADD CONSTRAINT uq_data_class_class_name UNIQUE (class_name) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE source_document ADD CONSTRAINT uq_source_document_file_name UNIQUE (file_name) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE district ADD CONSTRAINT uq_district_name_province UNIQUE (district_name, province_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE commune ADD CONSTRAINT uq_commune_name_district UNIQUE (commune_name, district_id) USING INDEX TABLESPACE &proj._idx;

-- FOREIGN KEYS with the delete rule chosen for each
ALTER TABLE district ADD CONSTRAINT fk_district_province FOREIGN KEY (province_id) REFERENCES province (province_id) ON DELETE SET NULL;
ALTER TABLE commune ADD CONSTRAINT fk_commune_district FOREIGN KEY (district_id) REFERENCES district (district_id) ON DELETE SET NULL;
ALTER TABLE company ADD CONSTRAINT fk_company_country FOREIGN KEY (country_id) REFERENCES country (country_id) ON DELETE SET NULL;
ALTER TABLE concession ADD CONSTRAINT fk_concession_company FOREIGN KEY (company_id) REFERENCES company (company_id);
ALTER TABLE concession ADD CONSTRAINT fk_concession_data_class FOREIGN KEY (data_class_id) REFERENCES data_class (data_class_id);
ALTER TABLE concession_commodity ADD CONSTRAINT fk_concession_commodity_concession FOREIGN KEY (concession_id) REFERENCES concession (concession_id) ON DELETE CASCADE;
ALTER TABLE concession_commodity ADD CONSTRAINT fk_concession_commodity_commodity FOREIGN KEY (commodity_id) REFERENCES commodity (commodity_id);
ALTER TABLE concession_province ADD CONSTRAINT fk_concession_province_concession FOREIGN KEY (concession_id) REFERENCES concession (concession_id) ON DELETE CASCADE;
ALTER TABLE concession_province ADD CONSTRAINT fk_concession_province_province FOREIGN KEY (province_id) REFERENCES province (province_id);
ALTER TABLE concession_district ADD CONSTRAINT fk_concession_district_concession FOREIGN KEY (concession_id) REFERENCES concession (concession_id) ON DELETE CASCADE;
ALTER TABLE concession_district ADD CONSTRAINT fk_concession_district_district FOREIGN KEY (district_id) REFERENCES district (district_id);
ALTER TABLE concession_commune ADD CONSTRAINT fk_concession_commune_concession FOREIGN KEY (concession_id) REFERENCES concession (concession_id) ON DELETE CASCADE;
ALTER TABLE concession_commune ADD CONSTRAINT fk_concession_commune_commune FOREIGN KEY (commune_id) REFERENCES commune (commune_id);
ALTER TABLE concession_source ADD CONSTRAINT fk_concession_source_concession FOREIGN KEY (concession_id) REFERENCES concession (concession_id) ON DELETE CASCADE;
ALTER TABLE concession_source ADD CONSTRAINT fk_concession_source_source_document FOREIGN KEY (source_id) REFERENCES source_document (source_id);

-- CHECK constraints that protect the data
ALTER TABLE concession ADD CONSTRAINT ck_concession_size_hectares CHECK (size_hectares IS NULL OR size_hectares >= 0);
ALTER TABLE concession ADD CONSTRAINT ck_concession_duration_years CHECK (duration_years IS NULL OR duration_years > 0);
ALTER TABLE concession ADD CONSTRAINT ck_concession_capital_invested CHECK (capital_invested IS NULL OR capital_invested >= 0);
ALTER TABLE concession ADD CONSTRAINT ck_concession_contract_date CHECK (contract_date IS NULL OR contract_date >= DATE '1990-01-01');
ALTER TABLE concession ADD CONSTRAINT ck_concession_registry_status CHECK (registry_status IN ('DRAFT','ACTIVE','ON_HOLD','ARCHIVED'));
ALTER TABLE concession ADD CONSTRAINT ck_concession_data_origin CHECK (data_origin IN ('REAL','SIMULATED'));

-- Proof: every constraint ENABLED and VALIDATED, and none with a system name
COLUMN constraint_name FORMAT A45
SELECT constraint_name, constraint_type, table_name, status, validated
  FROM user_constraints ORDER BY table_name, constraint_type;
SELECT constraint_name FROM user_constraints WHERE constraint_name LIKE 'SYS\_C%' ESCAPE '\';
SPOOL OFF
