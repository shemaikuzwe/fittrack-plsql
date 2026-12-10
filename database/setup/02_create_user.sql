-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase III schema admin and connection
SET SERVEROUTPUT ON
SET DEFINE ON

ALTER SESSION SET CONTAINER = wed_28924_elie_fittrack_db;


GRANT DBA TO elie_shema;


COLUMN username FORMAT A20
COLUMN account_status FORMAT A20

SELECT username, account_status
FROM   dba_users
WHERE  username = 'ELIE_SHEMA';


-- Prompts for the same password chosen for ELIE_SHEMA in 01_create_pdb.sql.
CONNECT elie_shema/&schema_password@localhost:1521/wed_28924_elie_fittrack_db

COLUMN current_pdb FORMAT A32
COLUMN connected_as FORMAT A20

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_pdb,
       USER                                AS connected_as
FROM   dual;
