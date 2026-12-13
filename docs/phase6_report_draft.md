# Phase VI Report 

> The exam wants your own report with screenshots and honest feedback as `docs/phase6_report.pdf`. These drafts are a starting point: check each one against your own results and rewrite it in your own words. Question 4 and question 8 can only be answered by you, from your own trace output and experience.

**1. Holidays.** `day_status` looks for the checked date in `HOLIDAYS`, within a window from the first day of its month to the last day of the next month (`LAST_DAY(ADD_MONTHS(date, 1))`). `ADD_MONTHS` handles the end of a month and rolls December into January of the next year. Assumption to confirm with the instructor: a date is blocked when it is a listed holiday in that window.

**2. Triggers.** The EIA rule has to read `CONCESSION` through `eia_complete`. In a row-level trigger that raises the mutating-table error ORA-04091. The compound trigger collects the changed ids row by row and checks them in the `AFTER STATEMENT` section, where reading the table is allowed. It also counts rows for one log line per statement. With simple triggers only, I would have to give up the EIA check or log every row separately.

**3. Auditing.** When a rule denies a change, the statement is cancelled and its changes are rolled back. `log_attempt` is an autonomous transaction, so its insert is committed separately and the denied attempt stays in `AUDIT_LOG`.

**4. Performance.** [Compare the parse, execute and fetch counts and times in your two TKPROF files and say what you would change.]

**5. Access control.** `officer_user` can only execute `concession_pkg` and read three views; `viewer_user` can only read two views. Neither has any direct INSERT, UPDATE or DELETE privilege on tables, enforced with roles and grants (`06_security.sql`). Test 7 shows the blocked attempts.

**6. SQL injection.** Injection is possible wherever user text is joined into a SQL string. The package uses static SQL with variables. `search_concessions_unsafe` proved the attack (it returned every row), while `search_concessions_safe` uses a bind variable and a whitelist for the sort column and returned none. The unsafe demo was then dropped. APEX pages must call the safe procedure.

**7. Testing the date rule.** `rule_pkg.set_test_date` makes the rule behave as if today were any chosen date, so weekend and holiday tests run on a normal weekday. The switch is per session and available only to the admin.

**8. Feedback.** [What worked, what was difficult, what you would improve. Write this yourself.]
