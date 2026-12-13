OPTIONS (SKIP=1)
LOAD DATA
INFILE '../../data/staging/mining_staging.csv'
APPEND
INTO TABLE stg_mining
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' TRAILING NULLCOLS
(
  map_id CHAR(500),
  min_name CHAR(500),
  in_country CHAR(500),
  com_web CHAR(500),
  con_date CHAR(500),
  issu_minis CHAR(500),
  con_size_h CHAR(500),
  duration CHAR(500),
  inv_intent CHAR(500),
  commodity CHAR(500),
  min_status CHAR(500),
  imp_status CHAR(500),
  eia_date CHAR(500),
  eia_status CHAR(500),
  area_name CHAR(500),
  province CHAR(500),
  district CHAR(500),
  commune CHAR(500),
  data_class CHAR(500),
  reference CHAR(500),
  last_updat CHAR(500),
  cap_inv CHAR(500)
)
