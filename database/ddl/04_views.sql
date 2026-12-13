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

-- Script 04: three views.
SPOOL 04_views.log

-- 1. Reporting view: joins four tables into one readable result.
CREATE OR REPLACE VIEW vw_concession_report AS
SELECT c.concession_id, c.concession_name, co.company_name, ct.country_name AS investor_country,
       dc.class_name AS data_class, c.contract_date, c.size_hectares, c.eia_status, c.registry_status
  FROM concession c
  LEFT JOIN company co    ON co.company_id = c.company_id
  LEFT JOIN country ct    ON ct.country_id = co.country_id
  JOIN data_class dc      ON dc.data_class_id = c.data_class_id;

-- 2. Summary view: GROUP BY province.
CREATE OR REPLACE VIEW vw_province_summary AS
SELECT p.province_name, COUNT(*) AS concession_count, SUM(c.size_hectares) AS total_hectares
  FROM province p
  JOIN concession_province cp ON cp.province_id = p.province_id
  JOIN concession c           ON c.concession_id = cp.concession_id
 GROUP BY p.province_name;

-- 3. Protected view: WITH READ ONLY so nobody can change concessions through it.
-- I chose READ ONLY because it is a monitoring list and should never be edited.
CREATE OR REPLACE VIEW vw_eia_pending AS
SELECT concession_id, concession_name, registry_status, eia_status
  FROM concession
 WHERE eia_status IS NULL AND registry_status <> 'ARCHIVED'
WITH READ ONLY;

-- Query each view (after the data is loaded) and keep the results:
-- SELECT * FROM vw_concession_report;
-- SELECT * FROM vw_province_summary ORDER BY concession_count DESC;
-- SELECT * FROM vw_eia_pending;
SPOOL OFF
