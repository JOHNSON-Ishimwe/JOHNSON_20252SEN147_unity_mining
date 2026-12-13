-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Cona)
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

SET ECHO ON
SPOOL 04_archive_log.log
SHOW CON_NAME

-- Why archive logging cannot be set for one PDB (rewrite this in your own words):
-- Archive logging copies filled redo log files. All containers in a CDB share
-- one set of redo logs and control files, so archiving is decided once for the
-- whole CDB. A PDB has no redo logs of its own to archive, and changing the mode
-- needs SYSDBA and a restart of the entire CDB.

-- Step 1: show the current mode.
SELECT log_mode FROM v$database;
ARCHIVE LOG LIST

-- Step 2: enable ARCHIVELOG on your OWN PC only. Never run this on a shared lab server.
-- I have not verified that your 21c edition allows it. If it fails, keep the error message as evidence.
SHUTDOWN IMMEDIATE
STARTUP MOUNT
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
-- Your PDB reopens by itself because its state was saved in script 01.

-- Step 3: confirm.
SELECT log_mode FROM v$database;
SHOW PDBS
SPOOL OFF
