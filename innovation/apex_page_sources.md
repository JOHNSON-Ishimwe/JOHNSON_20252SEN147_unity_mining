# APEX Page Sources (copy into the page builder)

> Draft for **Oracle APEX**. I have not seen your APEX version, so menu names may differ a little. All business rules stay in PL/SQL: APEX only calls the package and shows its error messages.

## Before you start
1. Check APEX is installed. In SQL*Plus as SYSDBA, inside your PDB: `SELECT version FROM dba_registry WHERE comp_id = 'APEX';` If there is no row, ask your instructor whether to install it or use a hosted workspace (a hosted workspace would **not** be your own PDB).
2. Create a workspace whose **parsing schema is your admin user**, then create a new application.
3. Run `plsql/triggers/09_apex_user_and_demo_mode.sql` once, and switch demo mode on before you demonstrate.

## Pages
| # | Page | Type | Source |
|---|---|---|---|
| 1 | Home | Cards / badges | KPI queries below |
| 2 | Concession register | Interactive Report | Report query below |
| 3 | Register concession | Form with PL/SQL process | `register_concession` |
| 4 | Change status | Form with PL/SQL process | `set_status` |
| 5 | Update EIA | Form with PL/SQL process | `update_eia` |
| 6 | Missing information | Report | `vw_eia_pending` |
| 7 | Audit log | Report + chart | `audit_log` |

## Page 1: KPI queries (one per card)
```sql
SELECT COUNT(*) FROM concession;
SELECT COUNT(*) FROM vw_eia_pending;
SELECT COUNT(*) FROM concession WHERE registry_status = 'ACTIVE';
SELECT COUNT(*) FROM audit_log WHERE result = 'DENIED' AND TRUNC(action_time) = TRUNC(SYSDATE);
```

## Page 2: report query
```sql
SELECT r.concession_id, r.concession_name, r.company_name, r.investor_country,
       r.registry_status, r.eia_status, r.size_hectares,
       completeness_score(r.concession_id) AS completeness_pct
  FROM vw_concession_report r
```

## Page 3: register concession
Items: `P3_ID` (number), `P3_NAME`, `P3_COMPANY`, `P3_CLASS` (select list: `SELECT class_name d, class_name r FROM data_class ORDER BY 1`), `P3_SIZE` (number), `P3_MESSAGE` (hidden).
Process (Processing, after submit):
```sql
BEGIN
  concession_pkg.register_concession(:P3_ID, :P3_NAME, :P3_COMPANY, :P3_CLASS, :P3_SIZE, :P3_MESSAGE);
END;
```
Success message: `&P3_MESSAGE.` If the package or a trigger raises an error, APEX shows its text (for example "Concession ... already exists" or the weekday message). APEX commits at the end of the request, so the procedure does not commit.

## Page 4: change status
Items: `P4_ID` (select list: `SELECT concession_name || ' (' || concession_id || ')' d, concession_id r FROM concession ORDER BY concession_id`), `P4_STATUS` (static list: DRAFT, ACTIVE, ON_HOLD, ARCHIVED).
```sql
DECLARE
  v_status concession.registry_status%TYPE := :P4_STATUS;
BEGIN
  concession_pkg.set_status(:P4_ID, v_status);
  :P4_STATUS := v_status;
END;
```

## Page 5: update EIA
Items: `P5_ID`, `P5_EIA_STATUS` (static list: Feasibility Study, ESIA, Complete), `P5_EIA_DATE` (date), `P5_SCORE` (display only).
```sql
BEGIN
  concession_pkg.update_eia(:P5_ID, :P5_EIA_STATUS, :P5_EIA_DATE, :P5_SCORE);
END;
```

## Page 6: missing information
```sql
SELECT concession_id, concession_name, registry_status, eia_status,
       completeness_score(concession_id) AS completeness_pct
  FROM vw_eia_pending
 ORDER BY completeness_pct
```

## Page 7: audit log (read only) and chart
```sql
SELECT audit_id, user_name, action_time, table_name, operation, result, reason, rows_affected
  FROM audit_log ORDER BY audit_id DESC
```
Chart query (denied attempts per day):
```sql
SELECT TRUNC(action_time) AS day, COUNT(*) AS denied_attempts
  FROM audit_log WHERE result = 'DENIED' GROUP BY TRUNC(action_time) ORDER BY 1
```

## Safety notes
- Never build SQL by joining page item text. If you add a search box, call `search_concessions_safe` (it uses a bind variable).
- Do not give the app write access to tables directly. Use the package.
