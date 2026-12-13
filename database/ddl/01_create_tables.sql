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

-- Script 01: tables, parents before children. Columns carry named NOT NULL and DEFAULT.
SPOOL 01_create_tables.log

CREATE TABLE province (
  province_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_province_province_id NOT NULL,
  province_name VARCHAR2(50) CONSTRAINT nn_province_province_name NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE district (
  district_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_district_district_id NOT NULL,
  district_name VARCHAR2(50) CONSTRAINT nn_district_district_name NOT NULL,
  province_id NUMBER(10)
) TABLESPACE &proj._data;

CREATE TABLE commune (
  commune_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_commune_commune_id NOT NULL,
  commune_name VARCHAR2(60) CONSTRAINT nn_commune_commune_name NOT NULL,
  district_id NUMBER(10)
) TABLESPACE &proj._data;

CREATE TABLE country (
  country_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_country_country_id NOT NULL,
  country_name VARCHAR2(50) CONSTRAINT nn_country_country_name NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE company (
  company_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_company_company_id NOT NULL,
  company_name VARCHAR2(150) CONSTRAINT nn_company_company_name NOT NULL,
  country_id NUMBER(10),
  website VARCHAR2(200)
) TABLESPACE &proj._data;

CREATE TABLE commodity (
  commodity_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_commodity_commodity_id NOT NULL,
  commodity_name VARCHAR2(50) CONSTRAINT nn_commodity_commodity_name NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE data_class (
  data_class_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_data_class_data_class_id NOT NULL,
  class_name VARCHAR2(50) CONSTRAINT nn_data_class_class_name NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE source_document (
  source_id NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_source_document_source_id NOT NULL,
  file_name VARCHAR2(200) CONSTRAINT nn_source_document_file_name NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE concession (
  concession_id NUMBER(10) CONSTRAINT nn_concession_concession_id NOT NULL,
  concession_name VARCHAR2(150),
  company_id NUMBER(10),
  data_class_id NUMBER(10) CONSTRAINT nn_concession_data_class_id NOT NULL,
  contract_date DATE,
  duration_years NUMBER(6,2),
  size_hectares NUMBER(12,2),
  investment_intent VARCHAR2(50),
  mining_status VARCHAR2(300),
  implementation_status VARCHAR2(150),
  eia_date DATE,
  eia_status VARCHAR2(50),
  area_name VARCHAR2(100),
  issuing_ministry VARCHAR2(100),
  capital_invested NUMBER(15,0),
  last_updated DATE,
  registry_status VARCHAR2(20) DEFAULT 'DRAFT' CONSTRAINT nn_concession_registry_status NOT NULL,
  data_origin VARCHAR2(10) DEFAULT 'REAL' CONSTRAINT nn_concession_data_origin NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE concession_commodity (
  concession_id NUMBER(10) CONSTRAINT nn_concession_commodity_concession_id NOT NULL,
  commodity_id NUMBER(10) CONSTRAINT nn_concession_commodity_commodity_id NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE concession_province (
  concession_id NUMBER(10) CONSTRAINT nn_concession_province_concession_id NOT NULL,
  province_id NUMBER(10) CONSTRAINT nn_concession_province_province_id NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE concession_district (
  concession_id NUMBER(10) CONSTRAINT nn_concession_district_concession_id NOT NULL,
  district_id NUMBER(10) CONSTRAINT nn_concession_district_district_id NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE concession_commune (
  concession_id NUMBER(10) CONSTRAINT nn_concession_commune_concession_id NOT NULL,
  commune_id NUMBER(10) CONSTRAINT nn_concession_commune_commune_id NOT NULL
) TABLESPACE &proj._data;

CREATE TABLE concession_source (
  concession_id NUMBER(10) CONSTRAINT nn_concession_source_concession_id NOT NULL,
  source_id NUMBER(10) CONSTRAINT nn_concession_source_source_id NOT NULL
) TABLESPACE &proj._data;

SPOOL OFF
