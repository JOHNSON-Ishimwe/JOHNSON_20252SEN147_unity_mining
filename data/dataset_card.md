# Dataset Card: Mining Concessions in Cambodia

> Draft. Items marked **[FILL IN]** must be completed by you from the source page. Do not leave them blank.

## 1. Source
| Item | Value |
|---|---|
| Name | Mining concessions in Cambodia |
| Publisher | Open Development Cambodia (ODC) |
| Link | https://opendevelopmentcambodia.net/profiles/mining-concessions/ |

| File as downloaded | `mining_en_30042024-2.sqlite` |
| Format | SQLite database, one data table `mining_en` |
| Size | 1,335,296 bytes (about 1.3 MB) |
| Location in repo | `data/raw/` (never edited) |

## 2. What one record represents
One row is one mining concession (an area allocated for mineral extraction), identified by `map_id`. It holds the company, location, commodity, dates, status and the source of the information.

## 3. Size
- **307 rows**, **31 columns** (including `ogc_fid` and a map `GEOMETRY` column).
- `map_id` is unique for all 307 rows.

## 4. Quality check (counts only, nothing fixed yet)
"Missing" means empty, NULL or the text "Not found".

| Issue | Count |
|---|---|
| Missing concession name (`min_name`) | 12 |
| Missing investor country (`in_country`) | 92 |
| Missing company address (`address`) | 106 |
| Missing director name (`dir_name`) | 121 (186 rows contain a name) |
| Missing contract date (`con_date`) | 254, plus 8 marked "Not yet available" |
| Missing duration (`duration`) | 266, plus 8 marked "Not yet available" |
| Rows with both a contract date and a duration | 3 |
| Missing size in hectares (`con_size_h`) | 120 |
| Missing commodity | 93 |
| Missing mining status (`min_status`) | 269 |
| Missing EIA status (`eia_status`) | 295 |
| Missing district / commune | 36 / 201 |
| Concession names that appear more than once (`min_name`) | 28 |
| Exact duplicate rows (every field equal except `map_id`) | 1 |
| Cells with leading or trailing spaces | 3 |
| Dates found in the issuing-ministry column (`issu_minis`) | 4 |
| Dates stored as text, in mixed formats (for example `5/14/2008` and ` 15 July 2011`) | all rows with a date |
| Durations in mixed forms (`6 years`, `2`, `99 years`, `2 months`) | all rows with a duration |
| Numeric size (`con_size_h`) stored as text | all rows |
| `min_status` mixes dates and sentences | most filled rows |
| Columns that are almost empty (`mining_reg`, `issu_minis`, `imp_status`, `eia_date`, `cap_inv`, `cap_inv_m`) | 293 to 298 missing each |

## 5. Personal data
- `dir_name` holds names of company directors (186 rows). **Personal data.**
- `address`, `com_web` and `dir_nation` may also identify people or companies.
- **Action:** in the working copy, remove or mask `dir_name`, and note it here. The raw file stays unchanged. **[CONFIRM the exact rule with the instructor.]**

## Working copy for loading
`data/staging/mining_staging.csv` is a text export of 22 of the 31 columns, made from the raw file without changing any value. The excluded columns are `GEOMETRY`, `ogc_fid`, `dir_name`, `dir_nation`, `address`, `mining_reg`, `cap_inv_m`, `referen_kh`, `language`. `dir_name`, `dir_nation` and `address` are dropped because they can identify people. `GEOMETRY` (map shape) and `ogc_fid` (a row number) carry no business data, and the rest are empty, duplicated or in another language. The raw file itself stays untouched in `data/raw/`.

## 6. Real and simulated data
| Data | Origin |
|---|---|
| The 307 concession rows | **Real** (ODC) |
| Any activity log, alert, inspection or renewal rows added for testing | **Simulated**, created by the student. Each carries `data_origin = 'SIMULATED'` |

## 7. Known limits

- Only 3 rows allow an expiry date to be calculated, so expiry-based rules use simulated data.
