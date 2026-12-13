# Normalization: Mining Concessions in Cambodia (Phase II draft)

> Draft built from real rows of `mining_en`. Check every value against your own file before you submit. `dir_name` is left out because it is personal data.

Source rows used: map_id 161, 262 and 5.

## UNF (unnormalised)
One row holds several values in one cell (repeating groups).

| map_id | concession | investor_country | commodity | province | district | commune | data_class |
|---|---|---|---|---|---|---|---|
| 161 | Indochine Mining Limited (Koh Pang) | Australia | Gold; Copper | Ratanak Kiri | Ta Veng; Veun Sai | Koh Pang; Ta Veng Kraom | Secondary source data |
| 262 | Brighton Mining Group Limited | Australia | Gold; base metal | Mondul Kiri | Pech Chreada | Pu Chrey | Secondary source data |
| 5 | Chea Ravy Co., Ltd. | Cambodia | Laterite | Siem Reap | Chi Kreng | Khvav | Government data partial |

Counts in the file (307 rows): commodity has several values in 35 rows, province in 27, district in 65, commune in 50, reference in 192.

## 1NF
**Dependency removed: repeating groups.** Every cell holds one value, so commodity and location move to their own rows.

CONCESSION_COMMODITY (key: map_id + commodity)

| map_id | commodity |
|---|---|
| 161 | Gold |
| 161 | Copper |
| 262 | Gold |
| 262 | base metal |
| 5 | Laterite |

District and commune lists are split the same way, for example row 161 gives districts Ta Veng and Veun Sai, and communes Koh Pang and Ta Veng Kraom. **The source does not say which commune belongs to which district**, so the pairs cannot be rebuilt from this file.

## 2NF
**Dependency removed: partial dependency.** With the key (map_id, commodity), the columns concession, investor_country and data_class depend only on map_id, so they move to CONCESSION. Commodity stays in the junction table.

CONCESSION: 161 | Indochine Mining Limited (Koh Pang) | Australia | Secondary source data

## 3NF
**Dependency removed: transitive dependency.** In map_id 262 and 266 the same company, Brighton Mining Group Limited, appears with different sizes (1100 and 14600 hectares). Investor country depends on the company, not on the concession, so it moves to COMPANY.

| company_id | company_name | country |
|---|---|---|
| 1 | Brighton Mining Group Limited | Australia |
| 2 | Chea Ravy Co., Ltd. | Cambodia |

Caution: `min_name` is sometimes a company and sometimes a site (for example "Meas Narithy Quarry"), so state this decision in your field mapping.

Location is also separated into PROVINCE, DISTRICT and COMMUNE. District names repeat across provinces in 10 cases and commune names across districts in 5, so use surrogate keys.

## Resulting tables
PROVINCE, DISTRICT, COMMUNE, COUNTRY, COMPANY, COMMODITY, DATA_CLASS, SOURCE_DOCUMENT, CONCESSION, and the junction tables CONCESSION_COMMODITY, CONCESSION_PROVINCE, CONCESSION_DISTRICT, CONCESSION_COMMUNE and CONCESSION_SOURCE.

Lookup tables for COUNTRY and DATA_CLASS keep spelling consistent. They are a design choice and do not remove a true transitive dependency, so say that if asked.
