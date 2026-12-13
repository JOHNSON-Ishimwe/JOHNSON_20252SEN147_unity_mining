-- ============================================================
-- Name: [ishimwemuhire johnson]      Student ID: [20252SEN147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase IV - Test queries (joins, GROUP BY, subqueries, views)
-- ============================================================
-- Run as the PDB admin user. Keep the results as screenshots showing your PDB name.
SET LINESIZE 200
SET PAGESIZE 100
COLUMN concession_name FORMAT A45
COLUMN company_name FORMAT A40

-- 1. JOIN across four tables: concessions with company, investor country and commodity.
SELECT c.concession_id, c.concession_name, co.company_name, ct.country_name, cm.commodity_name
  FROM concession c
  JOIN company co ON co.company_id = c.company_id
  JOIN country ct ON ct.country_id = co.country_id
  JOIN concession_commodity cc ON cc.concession_id = c.concession_id
  JOIN commodity cm ON cm.commodity_id = cc.commodity_id
 ORDER BY c.concession_id
 FETCH FIRST 15 ROWS ONLY;

-- 2. GROUP BY: concessions and total hectares per investor country.
SELECT ct.country_name, COUNT(*) AS concessions, SUM(c.size_hectares) AS total_hectares
  FROM concession c
  JOIN company co ON co.company_id = c.company_id
  JOIN country ct ON ct.country_id = co.country_id
 GROUP BY ct.country_name
 ORDER BY concessions DESC;

-- 3. GROUP BY with HAVING: commodities found in more than 10 concessions.
SELECT cm.commodity_name, COUNT(*) AS concessions
  FROM concession_commodity cc JOIN commodity cm ON cm.commodity_id = cc.commodity_id
 GROUP BY cm.commodity_name HAVING COUNT(*) > 10 ORDER BY concessions DESC;

-- 4. Subquery: concessions larger than the average size.
SELECT concession_id, concession_name, size_hectares
  FROM concession
 WHERE size_hectares > (SELECT AVG(size_hectares) FROM concession)
 ORDER BY size_hectares DESC
 FETCH FIRST 10 ROWS ONLY;

-- 5. Subquery: companies that hold more than one concession.
SELECT company_name FROM company
 WHERE company_id IN (SELECT company_id FROM concession WHERE company_id IS NOT NULL
                       GROUP BY company_id HAVING COUNT(*) > 1);

-- 6. The three views from script 04.
SELECT * FROM vw_concession_report FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_province_summary ORDER BY concession_count DESC;
SELECT * FROM vw_eia_pending FETCH FIRST 10 ROWS ONLY;
