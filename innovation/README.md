# Innovation: Oracle APEX Registry App

**Option:** User interface. **Tool:** Oracle APEX. Connected to my own Oracle 21c pluggable database `[YOUR PDB NAME]`.

## What it does
An officer uses a web app to search concessions, register a new one, change its status, record an environmental assessment (EIA), see what information is missing, and review the audit log. The app only calls my PL/SQL package, and the database triggers enforce the rules, so the same rules apply from SQL Developer.

## How it helps the problem
The problem is incomplete concession records and no way to stop a concession being treated as active without a completed EIA. The app shows what is missing, and the database blocks the unsafe action with a clear message.

## How to run it
1. Run the Phase III to VI scripts in order (see the main README).
2. Run `plsql/triggers/09_apex_user_and_demo_mode.sql`.
3. In APEX, import `[YOUR EXPORT FILE NAME].sql` into a workspace whose parsing schema is `[YOUR ADMIN USER]`. (Export it from APEX and keep it in this folder.)
4. For a demo on a weekday: `UPDATE demo_settings SET demo_date = DATE '2026-12-19'; COMMIT;` and switch it off afterwards with `demo_date = NULL`.
5. Open the app and sign in as `[APP USER]`.

## Pages
See `apex_page_sources.md` for each page's source and process.

## Demo script (about 4 minutes)
| Step | Action | What the audience sees |
|---|---|---|
| 1 | Open the home page | Counts of concessions, missing EIA, active, denied today |
| 2 | Register concession 900201 | Success message, new row in the register |
| 3 | Try to set it ACTIVE | Blocked: the EIA is not complete |
| 4 | Update its EIA to Complete | New completeness score is shown |
| 5 | Set it ACTIVE again | Allowed |
| 6 | Open the audit log | Allowed and denied attempts with the user name |
| 7 | Switch demo mode off and try a change | Blocked with the weekday message |

## Screenshots
[Add screenshots of each page and of the blocked messages in `innovation/screenshots/`, showing the PDB name where possible.]

## Honest limits
Demo mode is a switch for demonstration only. On a real system it would be removed, and the weekday rule would apply as written.
