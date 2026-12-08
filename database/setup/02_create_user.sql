
SET SERVEROUTPUT ON


ALTER SESSION SET CONTAINER = wed_28924_elie_fittrack_db;


GRANT DBA TO elie_shema;


COLUMN username FORMAT A20
COLUMN account_status FORMAT A20

SELECT username, account_status
FROM   dba_users
WHERE  username = 'ELIE_SHEMA';


CONNECT elie_shema/1234@localhost:1521/wed_28924_elie_fittrack_db

COLUMN current_pdb FORMAT A32
COLUMN connected_as FORMAT A20

SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS current_pdb,
       USER                                AS connected_as
FROM   dual;
