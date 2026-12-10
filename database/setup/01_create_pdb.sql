-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase III PDB creation
SET ECHO ON
SET SERVEROUTPUT ON
SET DEFINE ON

-- Prompts for the PDB admin password (8+ characters). Nothing is stored here.
CREATE PLUGGABLE DATABASE wed_28924_elie_fittrack_db
  ADMIN USER elie_shema IDENTIFIED BY &pdb_admin_password
  CREATE_FILE_DEST = '/opt/oracle/oradata/XE';

ALTER PLUGGABLE DATABASE wed_28924_elie_fittrack_db OPEN READ WRITE;

ALTER PLUGGABLE DATABASE wed_28924_elie_fittrack_db SAVE STATE;

COLUMN name FORMAT A32
COLUMN open_mode FORMAT A20

SELECT name, open_mode
FROM   v$pdbs
WHERE  name = 'WED_28924_ELIE_FITTRACK_DB';
