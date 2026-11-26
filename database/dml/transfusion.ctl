-- SQL*Loader control file for the raw UCI file (used by 05_staging_load.sql).
-- Every column is loaded as text and blanks are preserved, so no row is
-- rejected and the cleaning step can count what it changes.
-- Brian Ganza GISAGARA, 27267, Wednesday Group C, bloodtrack
OPTIONS (SKIP=1)
LOAD DATA
INFILE 'data/raw/transfusion.data'
TRUNCATE
INTO TABLE stg_transfusion
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  file_line_no     RECNUM,
  recency_txt      CHAR(20) PRESERVE BLANKS,
  frequency_txt    CHAR(20) PRESERVE BLANKS,
  monetary_txt     CHAR(20) PRESERVE BLANKS,
  time_txt         CHAR(20) PRESERVE BLANKS,
  donated_mar_txt  CHAR(20) PRESERVE BLANKS
)
