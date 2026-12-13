-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: rule package and day-status function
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

-- Test-date switch. Lets you pretend today is a weekend or holiday. It is per session and only the admin can run it.
-- On a real system you would delete this package.
CREATE OR REPLACE PACKAGE rule_pkg AS
  PROCEDURE set_test_date (p_date IN DATE);
  PROCEDURE clear_test_date;
  FUNCTION  effective_date RETURN DATE;
END rule_pkg;
/
CREATE OR REPLACE PACKAGE BODY rule_pkg AS
  g_test_date DATE;
  PROCEDURE set_test_date (p_date IN DATE) IS BEGIN g_test_date := p_date; END;
  PROCEDURE clear_test_date IS BEGIN g_test_date := NULL; END;
  FUNCTION effective_date RETURN DATE IS BEGIN RETURN NVL(g_test_date, SYSDATE); END;
END rule_pkg;
/

-- Task 2: is the day a weekday or a holiday?
-- Holiday window: from the first day of the month of the checked date to the last day of the NEXT month,
-- using ADD_MONTHS so December correctly rolls into January of the next year.
-- Interpretation to confirm with your instructor: a date is blocked when it is a holiday listed in that window.
CREATE OR REPLACE FUNCTION day_status (p_date IN DATE DEFAULT NULL) RETURN VARCHAR2 IS
  v_date  DATE := TRUNC(NVL(p_date, rule_pkg.effective_date));
  v_day   VARCHAR2(3) := TO_CHAR(v_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');   -- English, so it works in any language setting
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM holidays
   WHERE holiday_date = v_date
     AND holiday_date BETWEEN TRUNC(v_date, 'MM') AND LAST_DAY(ADD_MONTHS(v_date, 1));
  IF v_count > 0 THEN RETURN 'HOLIDAY'; END IF;
  IF v_day IN ('MON', 'TUE', 'WED', 'THU', 'FRI') THEN RETURN 'WEEKDAY'; END IF;
  RETURN 'OPEN';
END day_status;
/
CREATE OR REPLACE FUNCTION can_modify_today RETURN NUMBER IS
BEGIN
  RETURN CASE WHEN day_status = 'OPEN' THEN 1 ELSE 0 END;
END can_modify_today;
/
SHOW ERRORS
