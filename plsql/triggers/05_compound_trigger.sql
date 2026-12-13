-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: compound trigger on CONCESSION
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

-- Task 3b: one compound trigger on CONCESSION.
-- Why compound: the EIA rule must read CONCESSION (through eia_complete). Inside a row-level trigger that would raise
-- ORA-04091 (mutating table). A compound trigger collects the changed ids row by row, then checks them in the
-- AFTER STATEMENT section, where reading the table is allowed. It also keeps the row count for one log line per statement.
CREATE OR REPLACE TRIGGER trg_concession_compound
FOR INSERT OR UPDATE OR DELETE ON concession
COMPOUND TRIGGER
  TYPE t_ids IS TABLE OF concession.concession_id%TYPE INDEX BY PLS_INTEGER;
  g_active_ids t_ids;
  g_rows       PLS_INTEGER := 0;
  g_operation  VARCHAR2(10);

  BEFORE STATEMENT IS
    v_status VARCHAR2(10);
  BEGIN
    g_operation := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    g_rows := 0;
    g_active_ids.DELETE;
    v_status := day_status;
    IF v_status <> 'OPEN' THEN
      log_attempt('CONCESSION', g_operation, 'DENIED', 'Blocked day: ' || v_status);
      RAISE_APPLICATION_ERROR(-20100, deny_message(v_status));
    END IF;
  END BEFORE STATEMENT;

  BEFORE EACH ROW IS
  BEGIN
    g_rows := g_rows + 1;
    IF (INSERTING OR UPDATING) AND :NEW.registry_status = 'ACTIVE' THEN
      g_active_ids(g_active_ids.COUNT + 1) := :NEW.concession_id;
    END IF;
  END BEFORE EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    FOR i IN 1 .. g_active_ids.COUNT LOOP
      IF eia_complete(g_active_ids(i)) = 0 THEN
        log_attempt('CONCESSION', g_operation, 'DENIED',
                    'Concession ' || g_active_ids(i) || ' cannot be ACTIVE: EIA not complete', g_rows);
        RAISE_APPLICATION_ERROR(-20010, 'Concession ' || g_active_ids(i) || ' cannot be ACTIVE: the EIA is not complete.');
      END IF;
    END LOOP;
    log_attempt('CONCESSION', g_operation, 'ALLOWED', NULL, g_rows);
  END AFTER STATEMENT;
END trg_concession_compound;
/
SHOW ERRORS
