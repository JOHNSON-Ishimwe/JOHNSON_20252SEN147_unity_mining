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
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

-- Test harness: every line shows the test, the expected result and the actual result, then PASS or FAIL.
-- Everything is rolled back at the end, so no data changes. Keep the output as your recorded results.
SPOOL phase5_tests.log
DECLARE
  v_actual   VARCHAR2(200);
  v_msg      VARCHAR2(200);
  v_status   concession.registry_status%TYPE;
  v_score    NUMBER;
  v_complete concession.concession_id%TYPE;
  v_count    NUMBER;

  PROCEDURE check_result (p_test IN VARCHAR2, p_expected IN VARCHAR2, p_actual IN VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_test, 52) || ' expected: ' || RPAD(NVL(p_expected, 'NULL'), 14) ||
                         ' actual: ' || RPAD(NVL(p_actual, 'NULL'), 14) ||
                         CASE WHEN NVL(p_expected, '~') = NVL(p_actual, '~') THEN ' PASS' ELSE ' FAIL' END);
  END check_result;
BEGIN
  -- a concession whose EIA is Complete (may not exist in your data; tests below adapt)
  SELECT MIN(concession_id) INTO v_complete FROM concession WHERE UPPER(eia_status) = 'COMPLETE';

  -- ---- eia_complete
  v_actual := TO_CHAR(eia_complete(v_complete));
  check_result('eia_complete: concession with Complete EIA', '1', v_actual);
  SELECT MIN(concession_id) INTO v_count FROM concession WHERE eia_status IS NULL;
  check_result('eia_complete: concession with no EIA', '0', TO_CHAR(eia_complete(v_count)));
  BEGIN v_actual := TO_CHAR(eia_complete(-1)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('eia_complete: invalid id', '-20011', v_actual);

  -- ---- completeness_score (edge: a concession with only the required fields scores low)
  INSERT INTO concession (concession_id, data_class_id)
    VALUES (900100, (SELECT MIN(data_class_id) FROM data_class));
  check_result('completeness_score: only required fields', '0', TO_CHAR(completeness_score(900100)));
  BEGIN v_actual := TO_CHAR(completeness_score(-1)); EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('completeness_score: invalid id', '-20011', v_actual);

  -- ---- concession_count (normal, edge with case and spaces, invalid name)
  v_count := concession_count('Siem Reap');
  check_result('concession_count: case and spaces ignored', TO_CHAR(v_count), TO_CHAR(concession_count('  siem reap ')));
  check_result('concession_count: unknown province', '0', TO_CHAR(concession_count('Atlantis')));

  -- ---- register_concession
  BEGIN concession_pkg.register_concession(900101, 'TEST A', 'TEST CO', 'Other data', 100, v_msg); v_actual := 'ok';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('register: normal input', 'ok', v_actual);
  BEGIN concession_pkg.register_concession(900102, 'TEST B', NULL, 'Other data', 0, v_msg); v_actual := 'ok';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('register: edge size 0 and no company', 'ok', v_actual);
  BEGIN concession_pkg.register_concession(900101, 'TEST A', 'TEST CO', 'Other data', 100, v_msg); v_actual := 'ok';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('register: duplicate id', '-20012', v_actual);
  BEGIN concession_pkg.register_concession(900103, 'TEST C', 'TEST CO', 'No such class', 10, v_msg); v_actual := 'ok';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('register: unknown data class', '-20015', v_actual);
  BEGIN concession_pkg.register_concession(900104, 'TEST D', 'TEST CO 2', 'Other data', -5, v_msg); v_actual := 'ok';
  EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('register: negative size', '-20016', v_actual);
  SELECT COUNT(*) INTO v_count FROM company WHERE company_name = 'TEST CO 2';
  check_result('register: failed call leaves no new company', '0', TO_CHAR(v_count));

  -- ---- set_status
  v_status := ' on_hold ';
  concession_pkg.set_status(900101, v_status);
  check_result('set_status: IN OUT returns cleaned value', 'ON_HOLD', v_status);
  v_status := 'ACTIVE';
  BEGIN concession_pkg.set_status(900101, v_status); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('set_status: ACTIVE without complete EIA', '-20010', v_actual);
  v_status := 'BANANA';
  BEGIN concession_pkg.set_status(900101, v_status); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('set_status: invalid status', '-20013', v_actual);
  v_status := 'DRAFT';
  BEGIN concession_pkg.set_status(-1, v_status); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('set_status: concession not found', '-20011', v_actual);

  -- ---- update_eia then ACTIVE becomes allowed
  concession_pkg.update_eia(900101, 'Complete', SYSDATE, v_score);
  check_result('update_eia: OUT score is returned', 'not null', CASE WHEN v_score IS NOT NULL THEN 'not null' END);
  v_status := 'ACTIVE';
  BEGIN concession_pkg.set_status(900101, v_status); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('set_status: ACTIVE after EIA complete', 'ok', v_actual);

  -- ---- add_commodity
  BEGIN concession_pkg.add_commodity(900101, ' gold '); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('add_commodity: normal input', 'ok', v_actual);
  BEGIN concession_pkg.add_commodity(900101, 'GOLD'); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('add_commodity: same commodity twice', '-20012', v_actual);
  BEGIN concession_pkg.add_commodity(-1, 'Gold'); v_actual := 'ok'; EXCEPTION WHEN OTHERS THEN v_actual := TO_CHAR(SQLCODE); END;
  check_result('add_commodity: concession not found', '-20011', v_actual);

  -- ---- report_missing_data (explicit cursor, BULK COLLECT)
  concession_pkg.report_missing_data(5);

  -- ---- transaction proof: a rollback leaves the data as it was
  SELECT COUNT(*) INTO v_count FROM concession WHERE concession_id >= 900100;
  ROLLBACK;
  SELECT COUNT(*) INTO v_count FROM concession WHERE concession_id >= 900100;
  check_result('rollback: test rows gone', '0', TO_CHAR(v_count));
END;
/
SPOOL OFF
