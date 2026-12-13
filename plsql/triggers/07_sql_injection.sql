-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: SQL injection demo and safe search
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

-- Task 6: where injection could happen = anywhere user text is joined into a SQL string.
-- The package code uses static SQL with variables (safe). This file shows the dangerous pattern and the fix.

-- UNSAFE demo: user text is concatenated into the statement. Used only to prove the attack works, then dropped.
CREATE OR REPLACE PROCEDURE search_concessions_unsafe (p_name IN VARCHAR2, p_count OUT NUMBER) IS
  v_sql VARCHAR2(500);
BEGIN
  v_sql := 'SELECT COUNT(*) FROM concession WHERE concession_name LIKE ''%' || p_name || '%''';
  EXECUTE IMMEDIATE v_sql INTO p_count;
END search_concessions_unsafe;
/
-- SAFE version: a bind variable for the text, and a whitelist for the one part that cannot be bound (ORDER BY).
CREATE OR REPLACE PROCEDURE search_concessions_safe (
  p_name   IN  VARCHAR2,
  p_sort   IN  VARCHAR2 DEFAULT 'CONCESSION_ID',
  p_cursor OUT SYS_REFCURSOR
) IS
  v_sort VARCHAR2(30);
BEGIN
  v_sort := CASE UPPER(p_sort)
              WHEN 'CONCESSION_ID'   THEN 'concession_id'
              WHEN 'CONCESSION_NAME' THEN 'concession_name'
              WHEN 'SIZE_HECTARES'   THEN 'size_hectares'
            END;
  IF v_sort IS NULL THEN
    RAISE_APPLICATION_ERROR(-20102, 'Invalid sort column.');
  END IF;
  OPEN p_cursor FOR
    'SELECT concession_id, concession_name FROM concession WHERE UPPER(concession_name) LIKE ''%'' || UPPER(:name) || ''%'' ORDER BY ' || v_sort
    USING p_name;
END search_concessions_safe;
/
GRANT EXECUTE ON search_concessions_safe TO registry_officer_role;

-- Test: the attack text 'zzz' OR 1=1 -- should match nothing, but the unsafe version returns every row.
DECLARE
  v_total  NUMBER;
  v_unsafe NUMBER;
  v_cursor SYS_REFCURSOR;
  v_id     concession.concession_id%TYPE;
  v_name   concession.concession_name%TYPE;
  v_safe   PLS_INTEGER := 0;
BEGIN
  SELECT COUNT(*) INTO v_total FROM concession;
  search_concessions_unsafe('zzz'' OR 1=1 --', v_unsafe);
  DBMS_OUTPUT.PUT_LINE('Concessions in table: ' || v_total || ', UNSAFE search with attack text returned: ' || v_unsafe);

  search_concessions_safe('zzz'' OR 1=1 --', 'CONCESSION_ID', v_cursor);
  LOOP FETCH v_cursor INTO v_id, v_name; EXIT WHEN v_cursor%NOTFOUND; v_safe := v_safe + 1; END LOOP;
  CLOSE v_cursor;
  DBMS_OUTPUT.PUT_LINE('SAFE search with the same attack text returned: ' || v_safe || ' (the injection failed)');

  BEGIN
    search_concessions_safe('x', 'concession_id; DROP TABLE concession', v_cursor);
  EXCEPTION WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('SAFE search with a malicious sort column: ' || SQLERRM);
  END;
END;
/
-- Remove the unsafe demo once the evidence is taken.
DROP PROCEDURE search_concessions_unsafe;
