-- ============================================================
-- Name: [YOUR FULL NAME]      Student ID: [YOUR ID]
-- Group: [YOUR GROUP]         Project: Mining Concession Registry (Cambodia)
-- Pre-Phase VII check: tests what Phases III to VI have created so far.
-- ============================================================
-- HOW TO RUN: connect as your admin user to YOUR PDB (not as SYSDBA at the root), then run the whole file.
--   SQL Developer: open the file, choose your connection, press F5.
--   SQL*Plus: sqlplus johnson_admin@localhost:1521/<your_pdb_name>   then   @pre_phase7_check.sql
-- It only reads data and changes nothing.
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200

DECLARE
  n_pass  PLS_INTEGER := 0;
  n_fail  PLS_INTEGER := 0;
  n_later PLS_INTEGER := 0;
  v       NUMBER;
  s       VARCHAR2(2000);
  v_def   VARCHAR2(128);
  v_tmp   VARCHAR2(128);
  TYPE t_names IS TABLE OF VARCHAR2(40);

  PROCEDURE out (p_tag IN VARCHAR2, p_msg IN VARCHAR2) IS
  BEGIN DBMS_OUTPUT.PUT_LINE(RPAD(p_tag, 10) || p_msg); END;

  FUNCTION cnt (p_sql IN VARCHAR2) RETURN NUMBER IS
    r NUMBER;
  BEGIN EXECUTE IMMEDIATE p_sql INTO r; RETURN r;
  EXCEPTION WHEN OTHERS THEN RETURN -1; END;

  PROCEDURE chk (p_msg IN VARCHAR2, p_ok IN BOOLEAN, p_detail IN VARCHAR2 DEFAULT NULL) IS
  BEGIN
    IF p_ok THEN n_pass := n_pass + 1; ELSE n_fail := n_fail + 1; END IF;
    out(CASE WHEN p_ok THEN '[PASS]' ELSE '[FAIL]' END, p_msg || CASE WHEN p_detail IS NOT NULL THEN '   (' || p_detail || ')' END);
  END;

  -- For work that may simply not be done yet (Phase VI and VII).
  PROCEDURE later (p_msg IN VARCHAR2, p_ok IN BOOLEAN, p_detail IN VARCHAR2 DEFAULT NULL) IS
  BEGIN
    IF p_ok THEN n_pass := n_pass + 1; ELSE n_later := n_later + 1; END IF;
    out(CASE WHEN p_ok THEN '[PASS]' ELSE '[NOT YET]' END, p_msg || CASE WHEN p_detail IS NOT NULL THEN '   (' || p_detail || ')' END);
  END;

  FUNCTION exists_obj (p_name IN VARCHAR2, p_type IN VARCHAR2, p_valid IN BOOLEAN DEFAULT TRUE) RETURN BOOLEAN IS
  BEGIN
    RETURN cnt('SELECT COUNT(*) FROM user_objects WHERE object_name = ''' || p_name || ''' AND object_type = ''' || p_type || '''' ||
               CASE WHEN p_valid THEN ' AND status = ''VALID''' END) = 1;
  END;
BEGIN
  out('[INFO]', 'Connected as ' || USER || ' in container ' || SYS_CONTEXT('USERENV', 'CON_NAME'));
  out('[INFO]', 'Today the rule status is: ' || NVL(CASE WHEN cnt('SELECT COUNT(*) FROM user_objects WHERE object_name = ''DAY_STATUS''') = 1 THEN 'see Phase VI' END, 'Phase VI not installed'));

  out('-----', 'PHASE III: pluggable database');
  v := LENGTH(SYS_CONTEXT('USERENV', 'CON_NAME'));
  chk('PDB name is 30 characters or fewer', v <= 30, v || ' characters');
  chk('PDB is open READ WRITE', cnt('SELECT COUNT(*) FROM v$pdbs WHERE open_mode = ''READ WRITE''') >= 1);
  SELECT default_tablespace, temporary_tablespace INTO v_def, v_tmp FROM user_users;
  chk('Default tablespace ends in _DATA', v_def LIKE '%\_DATA' ESCAPE '\', v_def);
  chk('Temporary tablespace ends in _TEMP', v_tmp LIKE '%\_TEMP' ESCAPE '\', v_tmp);
  chk('Data tablespace autoextends to 1 GB', cnt('SELECT COUNT(*) FROM dba_data_files WHERE tablespace_name = ''' || v_def || ''' AND autoextensible = ''YES'' AND maxbytes = 1073741824') >= 1);
  chk('Index tablespace exists (*_IDX)', cnt('SELECT COUNT(*) FROM dba_tablespaces WHERE tablespace_name LIKE ''%\_IDX'' ESCAPE ''\''') >= 1);
  SELECT log_mode INTO s FROM v$database;
  out('[INFO]', 'Archive log mode: ' || s || ' (Task 4 expects ARCHIVELOG on your own PC)');

  out('-----', 'PHASE IV: tables and data');
  DECLARE
    v_tables t_names := t_names('PROVINCE','DISTRICT','COMMUNE','COUNTRY','COMPANY','COMMODITY','DATA_CLASS','SOURCE_DOCUMENT',
                                'CONCESSION','CONCESSION_COMMODITY','CONCESSION_PROVINCE','CONCESSION_DISTRICT','CONCESSION_COMMUNE','CONCESSION_SOURCE');
    v_missing VARCHAR2(500);
  BEGIN
    FOR i IN 1 .. v_tables.COUNT LOOP
      IF cnt('SELECT COUNT(*) FROM user_tables WHERE table_name = ''' || v_tables(i) || '''') = 0 THEN v_missing := v_missing || v_tables(i) || ' '; END IF;
    END LOOP;
    chk('All 14 project tables exist', v_missing IS NULL, NVL(v_missing, 'none missing'));
  END;
  v := cnt('SELECT COUNT(*) FROM stg_mining');
  chk('Staging table holds the loaded CSV (307 rows, or 306 after cleaning)', v IN (306, 307), v || ' rows');
  v := cnt('SELECT COUNT(*) FROM concession');
  chk('CONCESSION is loaded (about 306 rows)', v >= 300, v || ' rows');
  out('[INFO]', 'Rows: province ' || cnt('SELECT COUNT(*) FROM province') || ', district ' || cnt('SELECT COUNT(*) FROM district') ||
                ', commune ' || cnt('SELECT COUNT(*) FROM commune') || ', company ' || cnt('SELECT COUNT(*) FROM company') ||
                ', commodity ' || cnt('SELECT COUNT(*) FROM commodity') || ', concession_commodity ' || cnt('SELECT COUNT(*) FROM concession_commodity'));
  chk('Every constraint is ENABLED and VALIDATED',
      cnt('SELECT COUNT(*) FROM user_constraints WHERE constraint_type NOT IN (''O'',''V'') AND (status <> ''ENABLED'' OR validated <> ''VALIDATED'')') = 0);
  chk('No constraint has a system-generated (SYS_C) name',
      cnt('SELECT COUNT(*) FROM user_constraints WHERE constraint_name LIKE ''SYS\_C%'' ESCAPE ''\''') = 0);
  v := cnt('SELECT COUNT(*) FROM user_indexes WHERE index_name LIKE ''IDX\_%'' ESCAPE ''\''');
  chk('At least 13 named indexes (IDX_...)', v >= 13, v || ' found');
  chk('The 3 views exist', cnt('SELECT COUNT(*) FROM user_views WHERE view_name IN (''VW_CONCESSION_REPORT'',''VW_PROVINCE_SUMMARY'',''VW_EIA_PENDING'')') = 3);
  chk('No concession without a data class (no orphans)', cnt('SELECT COUNT(*) FROM concession c WHERE NOT EXISTS (SELECT 1 FROM data_class d WHERE d.data_class_id = c.data_class_id)') = 0);

  out('-----', 'PHASE V: PL/SQL');
  chk('Function EIA_COMPLETE is valid', exists_obj('EIA_COMPLETE', 'FUNCTION'));
  chk('Function COMPLETENESS_SCORE is valid', exists_obj('COMPLETENESS_SCORE', 'FUNCTION'));
  chk('Function CONCESSION_COUNT is valid', exists_obj('CONCESSION_COUNT', 'FUNCTION'));
  chk('Package CONCESSION_PKG specification is valid', exists_obj('CONCESSION_PKG', 'PACKAGE'));
  chk('Package CONCESSION_PKG body is valid', exists_obj('CONCESSION_PKG', 'PACKAGE BODY'));
  chk('No compile errors recorded (USER_ERRORS is empty)', cnt('SELECT COUNT(*) FROM user_errors') = 0);
  v := cnt('SELECT eia_complete(MIN(concession_id)) FROM concession');
  chk('eia_complete runs on a real concession', v IN (0, 1), 'returned ' || v);
  v := cnt('SELECT completeness_score(MIN(concession_id)) FROM concession');
  chk('completeness_score runs on a real concession', v >= 0, 'returned ' || v);
  v := cnt('SELECT concession_count(''Siem Reap'') FROM dual');
  chk('concession_count runs', v >= 0, 'Siem Reap: ' || v);

  out('-----', 'PHASE VI: rules, audit and security (NOT YET is normal if you have not installed it)');
  later('Table HOLIDAYS exists with rows', cnt('SELECT COUNT(*) FROM holidays') > 0, cnt('SELECT COUNT(*) FROM holidays') || ' holidays');
  later('Table AUDIT_LOG exists', cnt('SELECT COUNT(*) FROM audit_log') >= 0, cnt('SELECT COUNT(*) FROM audit_log') || ' rows');
  later('Function DAY_STATUS is valid', exists_obj('DAY_STATUS', 'FUNCTION'));
  later('Function CAN_MODIFY_TODAY is valid', exists_obj('CAN_MODIFY_TODAY', 'FUNCTION'));
  later('Procedure LOG_ATTEMPT is valid', exists_obj('LOG_ATTEMPT', 'PROCEDURE'));
  later('Procedure ENFORCE_DAY_RULE is valid', exists_obj('ENFORCE_DAY_RULE', 'PROCEDURE'));
  later('Compound trigger on CONCESSION is enabled', cnt('SELECT COUNT(*) FROM user_triggers WHERE trigger_name = ''TRG_CONCESSION_COMPOUND'' AND status = ''ENABLED''') = 1);
  later('Simple triggers on COMPANY and COMMODITY are enabled', cnt('SELECT COUNT(*) FROM user_triggers WHERE trigger_name IN (''TRG_COMPANY_DAY_RULE'',''TRG_COMMODITY_DAY_RULE'') AND status = ''ENABLED''') = 2);
  later('Audit-log protection trigger is enabled', cnt('SELECT COUNT(*) FROM user_triggers WHERE trigger_name = ''TRG_AUDIT_LOG_PROTECT'' AND status = ''ENABLED''') = 1);
  later('Roles REGISTRY_OFFICER_ROLE and REGISTRY_VIEWER_ROLE exist', cnt('SELECT COUNT(*) FROM dba_roles WHERE role IN (''REGISTRY_OFFICER_ROLE'',''REGISTRY_VIEWER_ROLE'')') = 2);
  later('Users OFFICER_USER and VIEWER_USER exist', cnt('SELECT COUNT(*) FROM dba_users WHERE username IN (''OFFICER_USER'',''VIEWER_USER'')') = 2);
  later('Safe search procedure SEARCH_CONCESSIONS_SAFE exists', exists_obj('SEARCH_CONCESSIONS_SAFE', 'PROCEDURE'));
  later('Unsafe demo procedure has been dropped', NOT exists_obj('SEARCH_CONCESSIONS_UNSAFE', 'PROCEDURE', FALSE));

  out('-----', 'PHASE VII: innovation');
  later('APEX is installed in this PDB', cnt('SELECT COUNT(*) FROM dba_registry WHERE comp_id = ''APEX''') >= 1);
  later('Demo-mode table DEMO_SETTINGS exists (script 09)', cnt('SELECT COUNT(*) FROM demo_settings') >= 0);

  out('-----', 'SUMMARY');
  out('[INFO]', n_pass || ' passed, ' || n_fail || ' failed, ' || n_later || ' not yet done.');
  IF n_fail = 0 THEN out('[INFO]', 'No failures in phases III to V. Fix anything marked [FAIL] before moving on.');
  ELSE out('[INFO]', 'Fix every [FAIL] above before starting the next phase. Send me the first one.'); END IF;
END;
/
