# Data Dictionary (Phase IV draft)

> Generated from `database/ddl/01_create_tables.sql` and `02_constraints.sql`, so the types and constraints match the tables. The **Why** column is a draft: rewrite each reason in your own words, because the exam grades it. Phase VI will add HOLIDAYS and AUDIT_LOG.

Naming convention: `pk_`, `fk_<child>_<parent>`, `uq_`, `ck_`, `idx_`, `vw_`, and `nn_` for NOT NULL.

## PROVINCE
**Purpose:** Provinces named in the source.  
**Normalization:** Own table because one province serves many concessions (removes repetition).  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| province_id | NUMBER(10) | No | PK `pk_province`; identity | Surrogate key: province names are text and may be corrected, so a stable number is the key. |
| province_name | VARCHAR2(50) | No | UQ `uq_province_province_name` | One province per row. Unique so the same province is never stored twice. |

## DISTRICT
**Purpose:** Districts, with their province when known.  
**Normalization:** Separated from the concession to remove the district-to-province dependency.  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| district_id | NUMBER(10) | No | PK `pk_district`; identity | Surrogate key: 10 district names occur in more than one province, so the name cannot identify a row. |
| district_name | VARCHAR2(50) | No | UQ `uq_district_name_province` | District name from the source, required because a district row without a name is meaningless. |
| province_id | NUMBER(10) | Yes | UQ `uq_district_name_province`; FK `fk_district_province` -> province | Province this district belongs to, only filled when the source row names a single province. |

## COMMUNE
**Purpose:** Communes, with their district when known.  
**Normalization:** Separated for the same reason; the source never states which commune is in which district, so the parent is optional.  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| commune_id | NUMBER(10) | No | PK `pk_commune`; identity | Surrogate key, for the same reason as districts (5 commune names repeat). |
| commune_name | VARCHAR2(60) | No | UQ `uq_commune_name_district` | Commune name from the source. |
| district_id | NUMBER(10) | Yes | UQ `uq_commune_name_district`; FK `fk_commune_district` -> district | District this commune belongs to, only filled when known. |

## COUNTRY
**Purpose:** Investor countries.  
**Normalization:** Lookup table so country names are consistent.  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| country_id | NUMBER(10) | No | PK `pk_country`; identity | Surrogate key for the investor country lookup. |
| country_name | VARCHAR2(50) | No | UQ `uq_country_country_name` | Investor country. Unique to keep spelling consistent (21 countries in the data). |

## COMPANY
**Purpose:** Companies holding concessions.  
**Normalization:** The investor country depends on the company, not on the concession (transitive dependency).  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| company_id | NUMBER(10) | No | PK `pk_company`; identity | Surrogate key for the company. |
| company_name | VARCHAR2(150) | No | UQ `uq_company_company_name` | Taken from `min_name`. Unique because one company can hold several concessions. |
| country_id | NUMBER(10) | Yes | FK `fk_company_country` -> country | Investor country of the company. Optional because the country is missing in 92 source rows. |
| website | VARCHAR2(200) | Yes | - | Optional company website (most are missing in the source). |

## COMMODITY
**Purpose:** Minerals and materials.  
**Normalization:** Own table because one concession can list several minerals (repeating group).  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| commodity_id | NUMBER(10) | No | PK `pk_commodity`; identity | Surrogate key for the mineral lookup. |
| commodity_name | VARCHAR2(50) | No | UQ `uq_commodity_commodity_name` | Mineral or material. Unique so 'Gold' is stored once and linked many times. |

## DATA_CLASS
**Purpose:** Reliability classes of the source data.  
**Normalization:** Lookup table for four repeated labels (a design choice, not a removed dependency).  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| data_class_id | NUMBER(10) | No | PK `pk_data_class`; identity | Surrogate key for the source-reliability class. |
| class_name | VARCHAR2(50) | No | UQ `uq_data_class_class_name` | Reliability class of the record (4 values). Unique. |

## SOURCE_DOCUMENT
**Purpose:** Documents cited in the `reference` field.  
**Normalization:** Own table because one concession cites several documents (repeating group).  
**Key:** surrogate identity key.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| source_id | NUMBER(10) | No | PK `pk_source_document`; identity | Surrogate key for a source document. |
| file_name | VARCHAR2(200) | No | UQ `uq_source_document_file_name` | One document name from the semicolon-separated `reference` field. Unique. |

## CONCESSION
**Purpose:** The mining concessions, one row each.  
**Normalization:** Every non-key column depends only on `concession_id`, with company, class and places moved out, so it is in 3NF.  
**Key:** natural key from the source.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| concession_id | NUMBER(10) | No | PK `pk_concession` | Natural key: the source's `map_id`, which is unique for all 307 rows, so no new key is needed. |
| concession_name | VARCHAR2(150) | Yes | - | Taken from `min_name`. Optional because 12 are missing in the source. |
| company_id | NUMBER(10) | Yes | FK `fk_concession_company` -> company | Company holding the concession. Optional because 12 names are missing. |
| data_class_id | NUMBER(10) | No | FK `fk_concession_data_class` -> data_class | Reliability class of the record. Required, because the source always has one. |
| contract_date | DATE | Yes | CK `ck_concession_contract_date` | Converted from text to DATE. Optional (most are missing). The check blocks dates before 1990. |
| duration_years | NUMBER(6,2) | Yes | CK `ck_concession_duration_years` | Contract length in years. Months are divided by 12, bare numbers are read as years. Must be above zero. |
| size_hectares | NUMBER(12,2) | Yes | CK `ck_concession_size_hectares` | Area in hectares, converted from text. Cannot be negative. |
| investment_intent | VARCHAR2(50) | Yes | - | What the investor plans to do, with spelling merged during cleaning. |
| mining_status | VARCHAR2(300) | Yes | - | Free-text status from the source (long, up to about 200 characters). |
| implementation_status | VARCHAR2(150) | Yes | - | Free-text implementation status from the source. |
| eia_date | DATE | Yes | - | Date of the environmental assessment, when known. |
| eia_status | VARCHAR2(50) | Yes | - | Status of the environmental assessment. The Phase VI trigger reads it before a concession can become ACTIVE. |
| area_name | VARCHAR2(100) | Yes | - | Name of the area where the concession lies. |
| issuing_ministry | VARCHAR2(100) | Yes | - | Ministry that issued the concession. |
| capital_invested | NUMBER(15,0) | Yes | CK `ck_concession_capital_invested` | Capital invested, in whole currency units. Cannot be negative. |
| last_updated | DATE | Yes | - | When the source record was last updated. |
| registry_status | VARCHAR2(20) | No | CK `ck_concession_registry_status`; DEFAULT 'DRAFT' | Workflow status added by this project (not in the source). Starts as DRAFT, and the trigger decides when it may become ACTIVE. |
| data_origin | VARCHAR2(10) | No | CK `ck_concession_data_origin`; DEFAULT 'REAL' | REAL for source data, SIMULATED for test rows added by the student. Defaults to REAL. |

## CONCESSION_COMMODITY
**Purpose:** Junction table linking CONCESSION and COMMODITY (many-to-many).  
**Normalization:** Removes a repeating group, because one concession lists several values in one source cell.  
**Key:** composite primary key of the two foreign keys.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| concession_id | NUMBER(10) | No | PK `pk_concession_commodity`; FK `fk_concession_commodity_concession` -> concession | Part of the link table's composite key, which also stops the same pair being stored twice. |
| commodity_id | NUMBER(10) | No | PK `pk_concession_commodity`; FK `fk_concession_commodity_commodity` -> commodity | Part of the link table's composite key, which also stops the same pair being stored twice. |

## CONCESSION_PROVINCE
**Purpose:** Junction table linking CONCESSION and PROVINCE (many-to-many).  
**Normalization:** Removes a repeating group, because one concession lists several values in one source cell.  
**Key:** composite primary key of the two foreign keys.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| concession_id | NUMBER(10) | No | PK `pk_concession_province`; FK `fk_concession_province_concession` -> concession | Part of the link table's composite key, which also stops the same pair being stored twice. |
| province_id | NUMBER(10) | No | PK `pk_concession_province`; FK `fk_concession_province_province` -> province | Part of the link table's composite key, which also stops the same pair being stored twice. |

## CONCESSION_DISTRICT
**Purpose:** Junction table linking CONCESSION and DISTRICT (many-to-many).  
**Normalization:** Removes a repeating group, because one concession lists several values in one source cell.  
**Key:** composite primary key of the two foreign keys.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| concession_id | NUMBER(10) | No | PK `pk_concession_district`; FK `fk_concession_district_concession` -> concession | Part of the link table's composite key, which also stops the same pair being stored twice. |
| district_id | NUMBER(10) | No | PK `pk_concession_district`; FK `fk_concession_district_district` -> district | Part of the link table's composite key, which also stops the same pair being stored twice. |

## CONCESSION_COMMUNE
**Purpose:** Junction table linking CONCESSION and COMMUNE (many-to-many).  
**Normalization:** Removes a repeating group, because one concession lists several values in one source cell.  
**Key:** composite primary key of the two foreign keys.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| concession_id | NUMBER(10) | No | PK `pk_concession_commune`; FK `fk_concession_commune_concession` -> concession | Part of the link table's composite key, which also stops the same pair being stored twice. |
| commune_id | NUMBER(10) | No | PK `pk_concession_commune`; FK `fk_concession_commune_commune` -> commune | Part of the link table's composite key, which also stops the same pair being stored twice. |

## CONCESSION_SOURCE
**Purpose:** Junction table linking CONCESSION and SOURCE (many-to-many).  
**Normalization:** Removes a repeating group, because one concession lists several values in one source cell.  
**Key:** composite primary key of the two foreign keys.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| concession_id | NUMBER(10) | No | PK `pk_concession_source`; FK `fk_concession_source_concession` -> concession | Part of the link table's composite key, which also stops the same pair being stored twice. |
| source_id | NUMBER(10) | No | PK `pk_concession_source`; FK `fk_concession_source_source_document` -> source_document | Part of the link table's composite key, which also stops the same pair being stored twice. |

## Referential actions

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | The child rows are deleted with the parent | When a child cannot exist without its parent, such as a link row without its concession |
| ON DELETE SET NULL | Supported (FK column must be nullable) | The child rows stay and the FK column becomes NULL | When the parent is optional information and the child must stay on record |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). RESTRICT is not supported in Oracle | The delete of the parent is rejected while children exist | When history must never be lost, such as a company with concessions |
| ON UPDATE CASCADE | Not supported in Oracle | Not available | Not used. Keys never change (surrogate keys and the source's `map_id`) |

### Foreign-key decision table

| Foreign key | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_district_province | DISTRICT | PROVINCE | ON DELETE SET NULL | A district stays on record if its province row is removed. |
| fk_commune_district | COMMUNE | DISTRICT | ON DELETE SET NULL | A commune stays on record if its district row is removed. |
| fk_company_country | COMPANY | COUNTRY | ON DELETE SET NULL | A company stays on record if the country row is removed. |
| fk_concession_company | CONCESSION | COMPANY | NO ACTION | Concession history must never be lost by deleting a company. |
| fk_concession_data_class | CONCESSION | DATA_CLASS | NO ACTION | A reliability class in use must not be deleted. |
| fk_concession_commodity_concession | CONCESSION_COMMODITY | CONCESSION | ON DELETE CASCADE | A link row cannot exist without its concession. |
| fk_concession_commodity_commodity | CONCESSION_COMMODITY | COMMODITY | NO ACTION | A commodity in use by a concession must not be deleted. |
| fk_concession_province_concession | CONCESSION_PROVINCE | CONCESSION | ON DELETE CASCADE | A link row cannot exist without its concession. |
| fk_concession_province_province | CONCESSION_PROVINCE | PROVINCE | NO ACTION | A province in use by a concession must not be deleted. |
| fk_concession_district_concession | CONCESSION_DISTRICT | CONCESSION | ON DELETE CASCADE | A link row cannot exist without its concession. |
| fk_concession_district_district | CONCESSION_DISTRICT | DISTRICT | NO ACTION | A district in use by a concession must not be deleted. |
| fk_concession_commune_concession | CONCESSION_COMMUNE | CONCESSION | ON DELETE CASCADE | A link row cannot exist without its concession. |
| fk_concession_commune_commune | CONCESSION_COMMUNE | COMMUNE | NO ACTION | A commune in use by a concession must not be deleted. |
| fk_concession_source_concession | CONCESSION_SOURCE | CONCESSION | ON DELETE CASCADE | A link row cannot exist without its concession. |
| fk_concession_source_source_document | CONCESSION_SOURCE | SOURCE_DOCUMENT | NO ACTION | A source document in use by a concession must not be deleted. |

### Handling key updates in Oracle

[Write 3 to 5 lines in your own words: Oracle has no ON UPDATE CASCADE, so how do you handle a key that must change?]
