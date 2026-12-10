-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase III setup verification
SET ECHO ON
SET SERVEROUTPUT ON
SET PAGESIZE 100
SET LINESIZE 200
SET FEEDBACK ON

PROMPT
PROMPT === 1. Current PDB and the connected user ===============================
PROMPT

COLUMN current_pdb FORMAT A32
COLUMN connected_as FORMAT A20
COLUMN current_time FORMAT A30

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_pdb,
       USER                                AS connected_as,
       TO_CHAR(SYSDATE, 'DD-MON-YYYY HH24:MI:SS') AS current_time
FROM   dual;

COLUMN name FORMAT A32
COLUMN open_mode FORMAT A20

SELECT name, open_mode
FROM   v$pdbs;

PROMPT
PROMPT === 2. Admin user's default and temporary tablespaces ===================
PROMPT

COLUMN default_tablespace FORMAT A20
COLUMN temporary_tablespace FORMAT A20

SELECT username,
       default_tablespace,
       temporary_tablespace
FROM   dba_users
WHERE  username = 'ELIE_SHEMA';

PROMPT
PROMPT === 3. Tablespaces: size, autoextend and maximum size ===================
PROMPT

COLUMN contents FORMAT A10
COLUMN size_mb FORMAT 9999
COLUMN next_mb FORMAT 9999
COLUMN max_mb FORMAT 9999

SELECT t.tablespace_name,
       t.contents,
       ROUND(d.bytes / 1024 / 1024)                          AS size_mb,
       d.autoextensible,
       ROUND(d.increment_by * t.block_size / 1024 / 1024)    AS next_mb,
       ROUND(d.maxbytes / 1024 / 1024)                       AS max_mb
FROM   dba_tablespaces t
JOIN   dba_data_files d ON d.tablespace_name = t.tablespace_name
WHERE  t.tablespace_name LIKE 'FITTRACK%'
UNION ALL
SELECT t.tablespace_name,
       t.contents,
       ROUND(f.bytes / 1024 / 1024),
       f.autoextensible,
       ROUND(f.increment_by * t.block_size / 1024 / 1024),
       ROUND(f.maxbytes / 1024 / 1024)
FROM   dba_tablespaces t
JOIN   dba_temp_files f ON f.tablespace_name = t.tablespace_name
WHERE  t.tablespace_name LIKE 'FITTRACK%'
ORDER  BY 1;

PROMPT
PROMPT === 4. Archive log mode of the database ================================
PROMPT

COLUMN log_mode FORMAT A15

SELECT log_mode FROM v$database;
