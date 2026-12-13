-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Cona)
-- Phase III - Database (PDB) creation
-- =======================================
-- ============================================================
-- Script 02 (Task 2): create the PDB admin user.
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
SPOOL 02_create_user.log
ALTER SESSION SET CONTAINER = &pdb;
SHOW CON_NAME

-- The exam convention is password = first name (lab only). It is typed when asked and never saved in this file.
SET VERIFY OFF
ACCEPT dbpw CHAR PROMPT 'Password for &fname._admin: ' HIDE
CREATE USER &fname._admin IDENTIFIED BY "&dbpw";
GRANT DBA TO &fname._admin;

-- Prove the connection works. The PDB name is also its service name.
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb
SHOW USER
SHOW CON_NAME
SPOOL OFF
