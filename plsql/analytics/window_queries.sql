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
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

-- Five analyses, each with the business question it answers and the decision it could support.

-- 1. RANK: Which provinces hold the most concessions?
-- Decision: where the registry office should focus monitoring.
SELECT p.province_name, COUNT(*) AS concessions,
       RANK() OVER (ORDER BY COUNT(*) DESC) AS province_rank
  FROM concession_province cp JOIN province p ON p.province_id = cp.province_id
 GROUP BY p.province_name
 ORDER BY province_rank;

-- 2. Running total: how do hectares build up inside each province?
-- Decision: how quickly a province's land is being allocated.
SELECT p.province_name, c.concession_id, c.size_hectares,
       SUM(c.size_hectares) OVER (PARTITION BY p.province_name ORDER BY c.concession_id) AS running_hectares
  FROM concession c
  JOIN concession_province cp ON cp.concession_id = c.concession_id
  JOIN province p ON p.province_id = cp.province_id
 WHERE c.size_hectares IS NOT NULL
 ORDER BY p.province_name, c.concession_id;

-- 3. LAG: how does each concession's size compare with the previous one in the same province?
-- Decision: spotting unusually large allocations for review.
SELECT p.province_name, c.concession_id, c.size_hectares,
       LAG(c.size_hectares) OVER (PARTITION BY p.province_name ORDER BY c.concession_id) AS previous_size,
       c.size_hectares - LAG(c.size_hectares) OVER (PARTITION BY p.province_name ORDER BY c.concession_id) AS change_in_size
  FROM concession c
  JOIN concession_province cp ON cp.concession_id = c.concession_id
  JOIN province p ON p.province_id = cp.province_id
 WHERE c.size_hectares IS NOT NULL
 ORDER BY p.province_name, c.concession_id;

-- 4. DENSE_RANK: which companies hold the most land?
-- Decision: which holders deserve closer compliance review.
SELECT co.company_name, SUM(c.size_hectares) AS total_hectares,
       DENSE_RANK() OVER (ORDER BY SUM(c.size_hectares) DESC) AS land_rank
  FROM concession c JOIN company co ON co.company_id = c.company_id
 WHERE c.size_hectares IS NOT NULL
 GROUP BY co.company_name
 ORDER BY land_rank
 FETCH FIRST 15 ROWS ONLY;

-- 5. ROW_NUMBER: what are the three largest concessions of each investor country?
-- Decision: comparing how different investor countries use land.
SELECT * FROM (
  SELECT ct.country_name, c.concession_id, c.concession_name, c.size_hectares,
         ROW_NUMBER() OVER (PARTITION BY ct.country_name ORDER BY c.size_hectares DESC) AS rn
    FROM concession c
    JOIN company co ON co.company_id = c.company_id
    JOIN country ct ON ct.country_id = co.country_id
   WHERE c.size_hectares IS NOT NULL)
 WHERE rn <= 3
 ORDER BY country_name, rn;
