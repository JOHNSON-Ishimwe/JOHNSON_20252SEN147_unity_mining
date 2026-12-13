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
DEFINE pdb   = '&grp._&stuid._&fname._&proj._db'
-- Run as the PDB admin user, not as SYSDBA.
SET VERIFY OFF
ACCEPT dbpw CHAR PROMPT 'Password for &fname._admin: ' HIDE
CONNECT &fname._admin/&dbpw@localhost:1521/&pdb
SET ECHO ON
SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

-- Private and public code. get_or_create_company is PRIVATE: it is not in the specification.
CREATE OR REPLACE PACKAGE BODY concession_pkg AS
  e_check_violated EXCEPTION;  PRAGMA EXCEPTION_INIT(e_check_violated, -2290);
  e_parent_missing EXCEPTION;  PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);

  -- PRIVATE helper: find a company by name or create it.
  FUNCTION get_or_create_company (p_name IN company.company_name%TYPE)
    RETURN company.company_id%TYPE IS
    v_id company.company_id%TYPE;
  BEGIN
    SELECT company_id INTO v_id FROM company WHERE UPPER(company_name) = UPPER(TRIM(p_name));
    RETURN v_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO company (company_name) VALUES (TRIM(p_name)) RETURNING company_id INTO v_id;
      RETURN v_id;
  END get_or_create_company;

  PROCEDURE register_concession (
    p_concession_id IN  concession.concession_id%TYPE,
    p_name          IN  concession.concession_name%TYPE,
    p_company_name  IN  company.company_name%TYPE,
    p_data_class    IN  data_class.class_name%TYPE,
    p_size_ha       IN  concession.size_hectares%TYPE,
    p_message       OUT VARCHAR2) IS
    v_company_id company.company_id%TYPE;
    v_class_id   data_class.data_class_id%TYPE;
  BEGIN
    SAVEPOINT sp_register;   -- the new company and the concession succeed or fail together
    BEGIN
      SELECT data_class_id INTO v_class_id FROM data_class
       WHERE UPPER(class_name) = UPPER(TRIM(p_data_class));
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20015, 'Unknown data class: ' || p_data_class);
    END;
    IF p_company_name IS NOT NULL THEN
      v_company_id := get_or_create_company(p_company_name);
    END IF;
    INSERT INTO concession (concession_id, concession_name, company_id, data_class_id,
                            size_hectares, registry_status)
    VALUES (p_concession_id, p_name, v_company_id, v_class_id, p_size_ha, c_status_draft);
    p_message := 'Concession ' || p_concession_id || ' registered as ' || c_status_draft || '.';
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK TO sp_register;
      RAISE_APPLICATION_ERROR(-20012, 'Concession ' || p_concession_id || ' already exists.');
    WHEN e_check_violated THEN
      ROLLBACK TO sp_register;
      RAISE_APPLICATION_ERROR(-20016, 'A value breaks a rule, for example a negative size.');
    WHEN OTHERS THEN
      ROLLBACK TO sp_register;
      RAISE;
  END register_concession;

  PROCEDURE set_status (
    p_concession_id IN     concession.concession_id%TYPE,
    p_status        IN OUT concession.registry_status%TYPE) IS
  BEGIN
    p_status := UPPER(TRIM(p_status));   -- IN OUT: the caller gets back the cleaned value
    IF p_status IS NULL OR p_status NOT IN (c_status_draft, c_status_active, c_status_on_hold, c_status_archived) THEN
      RAISE_APPLICATION_ERROR(-20013, 'Invalid status: ' || NVL(p_status, 'NULL'));
    END IF;
    IF p_status = c_status_active AND eia_complete(p_concession_id) = 0 THEN
      RAISE_APPLICATION_ERROR(-20010, 'Concession ' || p_concession_id || ' cannot be ACTIVE: the EIA is not complete.');
    END IF;
    UPDATE concession SET registry_status = p_status WHERE concession_id = p_concession_id;
    IF SQL%ROWCOUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20011, 'Concession ' || p_concession_id || ' was not found.');
    END IF;
  END set_status;

  PROCEDURE add_commodity (
    p_concession_id IN concession.concession_id%TYPE,
    p_commodity     IN commodity.commodity_name%TYPE) IS
    v_name commodity.commodity_name%TYPE := UPPER(SUBSTR(TRIM(p_commodity), 1, 1)) || LOWER(SUBSTR(TRIM(p_commodity), 2));
    v_id   commodity.commodity_id%TYPE;
  BEGIN
    SAVEPOINT sp_commodity;
    BEGIN
      SELECT commodity_id INTO v_id FROM commodity WHERE commodity_name = v_name;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        INSERT INTO commodity (commodity_name) VALUES (v_name) RETURNING commodity_id INTO v_id;
    END;
    INSERT INTO concession_commodity (concession_id, commodity_id) VALUES (p_concession_id, v_id);
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK TO sp_commodity;
      RAISE_APPLICATION_ERROR(-20012, 'Concession ' || p_concession_id || ' already lists ' || v_name || '.');
    WHEN e_parent_missing THEN
      ROLLBACK TO sp_commodity;
      RAISE_APPLICATION_ERROR(-20011, 'Concession ' || p_concession_id || ' was not found.');
  END add_commodity;

  PROCEDURE update_eia (
    p_concession_id IN  concession.concession_id%TYPE,
    p_eia_status    IN  concession.eia_status%TYPE,
    p_eia_date      IN  concession.eia_date%TYPE DEFAULT NULL,
    p_score         OUT NUMBER) IS
  BEGIN
    UPDATE concession
       SET eia_status = p_eia_status,
           eia_date   = NVL(p_eia_date, eia_date)
     WHERE concession_id = p_concession_id;
    IF SQL%ROWCOUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20011, 'Concession ' || p_concession_id || ' was not found.');
    END IF;
    p_score := completeness_score(p_concession_id);   -- OUT parameter returns the new score
  END update_eia;

  -- Explicit cursor + BULK COLLECT ... LIMIT: reads many rows in batches instead of one at a time.
  PROCEDURE report_missing_data (p_batch_size IN PLS_INTEGER DEFAULT 20) IS
    CURSOR cur_missing IS
      SELECT concession_id, concession_name
        FROM concession
       WHERE eia_status IS NULL OR contract_date IS NULL
       ORDER BY concession_id;
    TYPE t_rows IS TABLE OF cur_missing%ROWTYPE;
    v_rows  t_rows;
    v_total PLS_INTEGER := 0;
    v_first BOOLEAN := TRUE;
  BEGIN
    OPEN cur_missing;
    LOOP
      FETCH cur_missing BULK COLLECT INTO v_rows LIMIT p_batch_size;
      EXIT WHEN v_rows.COUNT = 0;
      v_total := v_total + v_rows.COUNT;
      IF v_first THEN   -- print only the first batch
        FOR i IN 1 .. v_rows.COUNT LOOP
          DBMS_OUTPUT.PUT_LINE(v_rows(i).concession_id || '  ' || NVL(v_rows(i).concession_name, '(no name)'));
        END LOOP;
        v_first := FALSE;
      END IF;
    END LOOP;
    CLOSE cur_missing;
    DBMS_OUTPUT.PUT_LINE('Concessions missing an EIA status or a contract date: ' || v_total);
  END report_missing_data;
END concession_pkg;
/
SHOW ERRORS
