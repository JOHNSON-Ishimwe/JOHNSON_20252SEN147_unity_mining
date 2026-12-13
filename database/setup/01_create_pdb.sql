-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Cona)
-- Phase III - Database (PDB) creation
-- =======================================
-- ============================================================
-- Script 01 (Task 1): create the pluggable database.
-- Run in the CDB root:   sqlplus / as sysdba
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
SPOOL 01_create_pdb.log
SHOW CON_NAME

-- Step 1: look at where the seed database files live.
-- Copy the folder word exactly as shown (for example PDBSEED) into seedpat.
SELECT name FROM v$datafile
 WHERE con_id = (SELECT con_id FROM v$pdbs WHERE name = 'PDB$SEED');

-- change the case to match the output above
DEFINE seedpat = 'PDBSEED'

SET VERIFY OFF
ACCEPT pdbpw CHAR PROMPT 'Choose a password for the PDB creation user pdb_adm: ' HIDE
-- Step 2: create the PDB from the seed. pdb_adm is only the creation admin.
CREATE PLUGGABLE DATABASE &pdb
  ADMIN USER pdb_adm IDENTIFIED BY "&pdbpw"
  FILE_NAME_CONVERT = ('&seedpat', '&pdb');

-- Step 3: open it and save its state so it opens after a restart.
ALTER PLUGGABLE DATABASE &pdb OPEN;
ALTER PLUGGABLE DATABASE &pdb SAVE STATE;

SHOW PDBS
SPOOL OFF
