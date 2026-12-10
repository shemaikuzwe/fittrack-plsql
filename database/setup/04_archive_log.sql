-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase III archive log mode
SET SERVEROUTPUT ON

COLUMN log_mode FORMAT A15

SELECT log_mode FROM v$database;

ARCHIVE LOG LIST;


ALTER SYSTEM SET db_recovery_file_dest_size = 2G SCOPE = SPFILE;

ALTER SYSTEM SET db_recovery_file_dest = '/opt/oracle/oradata/XE/fast_recovery_area'
  SCOPE = SPFILE;

SHUTDOWN IMMEDIATE;

STARTUP MOUNT;

ALTER DATABASE ARCHIVELOG;

ALTER DATABASE OPEN;

-- Reopen the PDBs and keep their state across restarts.
ALTER PLUGGABLE DATABASE ALL OPEN;

ALTER PLUGGABLE DATABASE ALL SAVE STATE;


SELECT log_mode FROM v$database;
