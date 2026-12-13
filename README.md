# Mining Concession Registry and Compliance Monitor for Cambodia

## Identity
| Item | Value |
|---|---|
| Project title | Mining Concession Registry and Compliance Monitor for Cambodia |
| Student | [ishimwe muhire johnson] |
| Student ID | [20252SEN147] |
| Group | [B] |
| PDB name | `[B]_[20252SEN147]_[JOHNSON]_cON_db` |
| Course | INSY 8311 Database Development with PL/SQL, instructor Eric Maniraguha |

## Problem and objectives
**Problem.** Mining concessions in Cambodia are documented across government papers, news and company profiles, and the public record is incomplete. In the dataset used here, 295 of 307 concessions have no environmental impact assessment (EIA) status, 254 have no contract date and 266 have no duration. Officers cannot easily see what is missing or stop a concession being treated as active without a completed assessment.

**Main objective.** Design and implement an Oracle PL/SQL database that stores Cambodian mining concession records and enforces compliance rules on them.

**Specific objectives**
1. Normalise the Open Development Cambodia data into 3NF tables.
2. Build procedures, functions, a cursor and a package that register concessions and check their completeness.
3. Use triggers to block a concession from becoming ACTIVE without a completed EIA and to block changes on weekdays and holidays, with every attempt recorded in an audit log.
4. Build an Oracle APEX application so an officer can enter and view data, while all rules stay in PL/SQL.

## Data source
- **Dataset:** Mining concessions in Cambodia, Open Development Cambodia, https://opendevelopmentcambodia.net/profiles/mining-concessions/
- **Size:** 307 records, 31 fields (below the 500-record minimum in Phase II; instructor decision: [FILL IN])
- **Details:** see [`data/dataset_card.md`](data/dataset_card.md). Director names and other identifying columns are not in the working copy. Test rows added by me are marked `data_origin = 'SIMULATED'`.

## Business process (Phase I)
- **Modeling tool:** [draw.io / Lucidchart / Canva]
- **Published diagram link:** [PASTE LINK]
- **Description and explanation:** [write 2 lines], see `docs/business_process/`

## Database design (Phase II and IV)
- ERD: `docs/design/erd.png` (insert the image here: `![ERD](docs/design/erd.png)`)
- Data dictionary: [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md)
- Normalization: [`docs/design/normalization.md`](docs/design/normalization.md)
- 14 tables: `PROVINCE`, `DISTRICT`, `COMMUNE`, `COUNTRY`, `COMPANY`, `COMMODITY`, `DATA_CLASS`, `SOURCE_DOCUMENT`, `CONCESSION` and five junction tables, plus `HOLIDAYS` and `AUDIT_LOG` from Phase VI.

## How to run (in this order)
Use SQL*Plus or SQL Developer. Each script asks for the passwords it needs, so none are stored in the repository. Edit the `DEFINE` lines at the top of each script (group, student ID, first name, project word) first.

| Step | Script(s) | Run as | What it does |
|---|---|---|---|
| 1 | `database/setup/01_create_pdb.sql` to `05_verify.sql` | SYSDBA | PDB, admin user, tablespaces, archive log, verification (Phase III) |
| 2 | `database/ddl/01_create_tables.sql` to `04_views.sql` | admin user | Tables, constraints, indexes, views (Phase IV) |
| 3 | `database/dml/05_staging_load.sql`, then load `data/staging/mining_staging.csv` with `mining_staging.ctl`, then `06_clean.sql`, `07_load_tables.sql` | admin user | Staging, cleaning, loading |
| 4 | `database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql`, `queries/test_queries.sql` | admin user | Constraint, cascade and validation tests |
| 5 | `plsql/functions/01` to `03`, `plsql/packages/04`, `05`, `tests/phase5_compile_check.sql`, `tests/phase5_tests.sql`, `plsql/analytics/window_queries.sql` | admin user | Phase V logic and tests |
| 6 | `plsql/triggers/01` to `07`, `tests/phase6_tests.sql`, `queries/audit_queries.sql`; `08_trace.sql` for TKPROF | admin user | Phase VI rules, security, audit (install the triggers **last**: after them, changes on weekdays are denied) |
| 7 | `plsql/triggers/09_apex_user_and_demo_mode.sql`, then the APEX app in `innovation/` | admin user | Innovation setup |

To re-run steps 2 to 5 after the triggers exist, set a weekend test date first: `EXEC rule_pkg.set_test_date(DATE '2026-12-19');`

## PL/SQL, triggers and security
- **Procedures** (inside `concession_pkg`): `register_concession`, `set_status`, `add_commodity`, `update_eia`, `report_missing_data` (cursor with `BULK COLLECT`).
- **Functions:** `eia_complete`, `completeness_score`, `concession_count`, `day_status`, `can_modify_today`.
- **Package:** `concession_pkg`, with a private helper and user-defined exceptions.
- **Window functions:** five analyses in `plsql/analytics/window_queries.sql`.
- **Triggers:** a compound trigger on `CONCESSION` (weekday and holiday rule, and no ACTIVE status without a complete EIA), simple triggers on `COMPANY` and `COMMODITY`, and a trigger that makes `AUDIT_LOG` read-only.
- **Audit log:** every attempt is saved as ALLOWED or DENIED with user, time, table, operation and reason, using an autonomous transaction so denied attempts are still recorded.
- **Access control:** `registry_officer_role` can only run the package and read three views; `registry_viewer_role` can only read two views.
- **SQL injection:** the package uses static SQL with variables. `07_sql_injection.sql` shows an attack succeeding on a string-built query and failing on the bind-variable version.
- **Trace:** SQL Trace and TKPROF output in `trace/`.
- **Report:** `docs/phase6_report.pdf`.

## Innovation
**Option:** User interface. **Tool:** Oracle APEX [version]. An officer registers concessions, changes status, records EIA information, and reads the missing-information list and the audit log. The app calls `concession_pkg` and cannot change tables directly, so the same triggers apply. See [`innovation/`](innovation/).

## Data pipeline, challenges and future work
![Data pipeline](docs/pipeline/data_pipeline.png)

**Challenges and how I met them** (replace with what really happened to you)
- **Missing and mixed data.** Most contract dates and durations were missing, and only 3 rows had both. I counted the problems in the dataset card, did not invent values, and labelled test rows as simulated.
- **Several values in one cell.** Commodities, provinces, districts, communes and references held lists. I split them into junction tables.
- **Location pairs unknown.** The source never says which commune is in which district, so the parent link is filled only when the source row names a single province or district.
- **Values in the wrong column.** A few issuing-ministry values were dates. The cleaning script removes them and counts them.
- **A weekday rule versus a live demo.** The Phase VI rule blocks weekday changes, so I used a test-date switch and demo mode, and I show the denial with the switch off.
- [Add the errors you met when running the scripts and how you fixed them.]

**Future work.** Add map display from the source's geometry, a scheduled job that alerts officers about missing EIA data, more countries' registers with real expiry dates, and application users with finer roles.

## References
Kim, M. (2017). *Cambodia's mineral exploration licensing process: Governance risk assessment*. Transparency International Cambodia. https://www.ticambodia.org/cambodias-mineral-exploration-licensing-process-governance-risk-assessment/

Open Development Cambodia. (n.d.). *Mining concessions in Cambodia (1995-2022)* [Data set]. https://opendevelopmentcambodia.net/profiles/mining-concessions/

Prasetya, [initials], & Tsai, [initials]. (2025). Deep learning-based multitemporal spatial analytics for assessing reclamation compliance of coal mining permits in Kalimantan with satellite images. *Remote Sensing, 17*, 3477.
