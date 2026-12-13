-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase IV - Referential action tests (Task 4 proof)
-- ============================================================
-- Use the same values as in your Phase III scripts.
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

-- Script 09: shows ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION working. Every test ends with ROLLBACK, so no data changes.
SPOOL 09_cascade_tests.log

-- 1. ON DELETE CASCADE: deleting a concession deletes its link rows.
DECLARE
  v_dc NUMBER; v_cm NUMBER; v_before NUMBER; v_after NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  SELECT MIN(commodity_id) INTO v_cm FROM commodity;
  INSERT INTO concession (concession_id, data_class_id) VALUES (900002, v_dc);
  INSERT INTO concession_commodity (concession_id, commodity_id) VALUES (900002, v_cm);
  SELECT COUNT(*) INTO v_before FROM concession_commodity WHERE concession_id = 900002;
  DELETE FROM concession WHERE concession_id = 900002;
  SELECT COUNT(*) INTO v_after FROM concession_commodity WHERE concession_id = 900002;
  DBMS_OUTPUT.PUT_LINE('CASCADE: link rows before delete = ' || v_before || ', after = ' || v_after);
  ROLLBACK;
END;
/

-- 2. ON DELETE SET NULL: deleting a province keeps its districts but empties their province_id.
DECLARE
  v_p NUMBER; v_d NUMBER; v_after NUMBER;
BEGIN
  INSERT INTO province (province_name) VALUES ('TEST PROVINCE') RETURNING province_id INTO v_p;
  INSERT INTO district (district_name, province_id) VALUES ('TEST DISTRICT', v_p) RETURNING district_id INTO v_d;
  DELETE FROM province WHERE province_id = v_p;
  SELECT province_id INTO v_after FROM district WHERE district_id = v_d;
  DBMS_OUTPUT.PUT_LINE('SET NULL: district ' || v_d || ' now has province_id = ' || NVL(TO_CHAR(v_after), 'NULL'));
  ROLLBACK;
END;
/

-- 3. NO ACTION: a data class or company in use cannot be deleted.
DECLARE
  v NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v FROM concession;
  DELETE FROM data_class WHERE data_class_id = v;
  DBMS_OUTPUT.PUT_LINE('NO ACTION (data class): UNEXPECTEDLY DELETED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('NO ACTION (data class): delete rejected -> ' || SQLERRM);
    ROLLBACK;
END;
/
DECLARE
  v NUMBER;
BEGIN
  SELECT MIN(company_id) INTO v FROM concession;
  DELETE FROM company WHERE company_id = v;
  DBMS_OUTPUT.PUT_LINE('NO ACTION (company): UNEXPECTEDLY DELETED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('NO ACTION (company): delete rejected -> ' || SQLERRM);
    ROLLBACK;
END;
/
SPOOL OFF
