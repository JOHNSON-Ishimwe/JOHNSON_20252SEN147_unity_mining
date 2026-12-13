-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase IV - Constraint tests (Task 3 proof)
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

-- Script 08: one rejected action per constraint type, with the Oracle error message. Take a screenshot of this output.
SPOOL 08_constraint_tests.log

-- PRIMARY KEY (duplicate concession_id)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id) VALUES ((SELECT MIN(concession_id) FROM concession), v_dc);
  DBMS_OUTPUT.PUT_LINE('PRIMARY KEY (duplicate concession_id): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('PRIMARY KEY (duplicate concession_id): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- UNIQUE (duplicate country name)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO country (country_name) SELECT MIN(country_name) FROM country;
  DBMS_OUTPUT.PUT_LINE('UNIQUE (duplicate country name): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('UNIQUE (duplicate country name): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- FOREIGN KEY (data class that does not exist)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id) VALUES (900001, -1);
  DBMS_OUTPUT.PUT_LINE('FOREIGN KEY (data class that does not exist): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('FOREIGN KEY (data class that does not exist): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- NOT NULL (missing data class)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id) VALUES (900001, NULL);
  DBMS_OUTPUT.PUT_LINE('NOT NULL (missing data class): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('NOT NULL (missing data class): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- CHECK size_hectares (negative size)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id, size_hectares) VALUES (900001, v_dc, -5);
  DBMS_OUTPUT.PUT_LINE('CHECK size_hectares (negative size): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('CHECK size_hectares (negative size): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- CHECK duration_years (zero)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id, duration_years) VALUES (900001, v_dc, 0);
  DBMS_OUTPUT.PUT_LINE('CHECK duration_years (zero): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('CHECK duration_years (zero): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- CHECK registry_status (invalid value)
DECLARE
  v_dc NUMBER;
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id, registry_status) VALUES (900001, v_dc, 'XYZ');
  DBMS_OUTPUT.PUT_LINE('CHECK registry_status (invalid value): UNEXPECTEDLY ACCEPTED');
  ROLLBACK;
EXCEPTION
  WHEN OTHERS THEN
    DBMS_OUTPUT.PUT_LINE('CHECK registry_status (invalid value): rejected as expected -> ' || SQLERRM);
    ROLLBACK;
END;
/

-- DEFAULT: an insert without status columns gets DRAFT and REAL. This one is meant to succeed.
DECLARE
  v_dc NUMBER; v_status VARCHAR2(20); v_origin VARCHAR2(10);
BEGIN
  SELECT MIN(data_class_id) INTO v_dc FROM data_class;
  INSERT INTO concession (concession_id, data_class_id) VALUES (900003, v_dc);
  SELECT registry_status, data_origin INTO v_status, v_origin FROM concession WHERE concession_id = 900003;
  DBMS_OUTPUT.PUT_LINE('DEFAULT test: registry_status = ' || v_status || ', data_origin = ' || v_origin);
  ROLLBACK;
END;
/
SPOOL OFF
