-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: roles, users and grants
-- ============================================================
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

-- Task 6: least privilege. Run as the admin user.
-- Officers change data ONLY through the package (the package runs with its owner's rights). Viewers can only read views.
CREATE ROLE registry_officer_role;
CREATE ROLE registry_viewer_role;

GRANT EXECUTE ON concession_pkg      TO registry_officer_role;
GRANT EXECUTE ON eia_complete        TO registry_officer_role;
GRANT EXECUTE ON completeness_score  TO registry_officer_role;
GRANT EXECUTE ON concession_count    TO registry_officer_role;
GRANT SELECT ON vw_concession_report TO registry_officer_role;
GRANT SELECT ON vw_province_summary  TO registry_officer_role;
GRANT SELECT ON vw_eia_pending       TO registry_officer_role;

GRANT SELECT ON vw_concession_report TO registry_viewer_role;
GRANT SELECT ON vw_province_summary  TO registry_viewer_role;

-- Passwords are typed when asked and never saved in this file.
ACCEPT officerpw CHAR PROMPT 'Password for officer_user: ' HIDE
ACCEPT viewerpw CHAR PROMPT 'Password for viewer_user: ' HIDE
CREATE USER officer_user IDENTIFIED BY "&officerpw";
CREATE USER viewer_user  IDENTIFIED BY "&viewerpw";
GRANT CREATE SESSION TO officer_user, viewer_user;
GRANT registry_officer_role TO officer_user;
GRANT registry_viewer_role  TO viewer_user;
