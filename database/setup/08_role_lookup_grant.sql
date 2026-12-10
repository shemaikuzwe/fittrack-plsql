-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI role lookup grant
-- Run as SYSDBA in the CDB root. fn_dml_decision runs inside definer-rights
-- triggers, where privileges granted through roles are disabled; this direct
-- grant lets it read role grants for the session user.
ALTER SESSION SET CONTAINER = wed_28924_elie_fittrack_db;

GRANT SELECT ON sys.dba_role_privs TO elie_shema;

SELECT grantee, owner, table_name, privilege
FROM   dba_tab_privs
WHERE  grantee = 'ELIE_SHEMA'
  AND  table_name = 'DBA_ROLE_PRIVS';
