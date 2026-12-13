-- ============================================================
-- Name: [ishimwe muhire johnson]      Student ID: [20252sen147]
-- Group: [b]         Project: Mining Concession Registry (Con)
-- Phase VI - Advanced programming and auditing: HOLIDAYS and AUDIT_LOG tables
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

-- Task 1: the HOLIDAYS table and the audit log.
CREATE TABLE holidays (
  holiday_id   NUMBER(10) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_holidays_holiday_id NOT NULL,
  holiday_date DATE CONSTRAINT nn_holidays_holiday_date NOT NULL,
  holiday_name VARCHAR2(100) CONSTRAINT nn_holidays_holiday_name NOT NULL
) TABLESPACE &proj._data;
ALTER TABLE holidays ADD CONSTRAINT pk_holidays PRIMARY KEY (holiday_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE holidays ADD CONSTRAINT uq_holidays_holiday_date UNIQUE (holiday_date) USING INDEX TABLESPACE &proj._idx;

-- SAMPLE entries only (fixed-date holidays). Check them against the official Rwanda calendar and add movable holidays yourself.
-- 2026-12-26 is a Saturday, which lets you test "holiday denied" without a weekday also blocking it.
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'National Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-04', 'Liberation Day');
COMMIT;

CREATE TABLE audit_log (
  audit_id      NUMBER(12) GENERATED ALWAYS AS IDENTITY CONSTRAINT nn_audit_log_audit_id NOT NULL,
  user_name     VARCHAR2(128) CONSTRAINT nn_audit_log_user_name NOT NULL,
  action_time   TIMESTAMP DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_log_action_time NOT NULL,
  table_name    VARCHAR2(30) CONSTRAINT nn_audit_log_table_name NOT NULL,
  operation     VARCHAR2(10) CONSTRAINT nn_audit_log_operation NOT NULL,
  result        VARCHAR2(10) CONSTRAINT nn_audit_log_result NOT NULL,
  reason        VARCHAR2(200),
  rows_affected NUMBER(10)
) TABLESPACE &proj._data;
ALTER TABLE audit_log ADD CONSTRAINT pk_audit_log PRIMARY KEY (audit_id) USING INDEX TABLESPACE &proj._idx;
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE'));
ALTER TABLE audit_log ADD CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED', 'DENIED'));
CREATE INDEX idx_audit_log_user_name ON audit_log (user_name, action_time) TABLESPACE &proj._idx;
