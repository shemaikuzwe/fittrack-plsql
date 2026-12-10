-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase III tablespaces
SET ECHO ON
SET SERVEROUTPUT ON


CREATE TABLESPACE fittrack_data
  DATAFILE SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;


CREATE TABLESPACE fittrack_idx
  DATAFILE SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Temporary tablespace: 50M, grows by 10M, caps at 500M.
CREATE TEMPORARY TABLESPACE fittrack_temp
  TEMPFILE SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M
  EXTENT MANAGEMENT LOCAL UNIFORM SIZE 1M;


ALTER USER elie_shema
  DEFAULT TABLESPACE fittrack_data
  TEMPORARY TABLESPACE fittrack_temp
  QUOTA UNLIMITED ON fittrack_data
  QUOTA UNLIMITED ON fittrack_idx;


COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20

SELECT username,
       default_tablespace,
       temporary_tablespace
FROM   dba_users
WHERE  username = 'ELIE_SHEMA';

COLUMN tablespace_name FORMAT A20

SELECT tablespace_name,
       bytes / 1024 / 1024 AS quota_mb,
       max_bytes
FROM   dba_ts_quotas
WHERE  username = 'ELIE_SHEMA'
ORDER  BY tablespace_name;
