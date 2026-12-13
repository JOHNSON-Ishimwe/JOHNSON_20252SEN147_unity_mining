# Data Pipeline: what your diagram must show

> Phase VII says you must **draw this yourself** in draw.io, Lucidchart or Canva and save it as `docs/pipeline/data_pipeline.png`. This table is only the content checklist: one box per stage, left to right or top to bottom, with arrows between them. Use your real numbers once you have run the scripts.

| # | Stage | Phase | Put in the box |
|---|---|---|---|
| 1 | Data source | 0, II | Open Development Cambodia, link, licence [fill in], 307 records, file in `data/raw/` |
| 2 | Quality check and design | II | Issue counts from the dataset card, UNF to 3NF, ERD and data dictionary |
| 3 | Database | III | Your PDB name, admin user, data/index/temp tablespaces |
| 4 | Cleaning and loading | IV | Staging table (text), cleaning steps with counts, load into 3NF tables |
| 5 | Business logic | V | Package with 5 procedures, 3 functions, cursor, window-function analyses |
| 6 | Rules, security and auditing | VI | Compound and simple triggers, weekday/holiday rule, `AUDIT_LOG` |
| 7 | Innovation | VII | Oracle APEX app, what it reads (views) and calls (`concession_pkg`) |
| 8 | Final results | VII | Reports, KPIs, the missing-information list, the audit log view |
