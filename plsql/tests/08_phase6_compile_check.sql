-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI compilation verification
SET LINESIZE 200
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('FN_DAY_IS_LOCKED','FN_DML_DECISION','PRC_LOG_ATTEMPT','PRC_GUARD_DML')
   OR object_name LIKE 'TRG_GUARD%'
ORDER BY object_type, object_name;
SELECT name, type, line, position, text
FROM user_errors
WHERE name IN ('FN_DAY_IS_LOCKED','FN_DML_DECISION','PRC_LOG_ATTEMPT','PRC_GUARD_DML')
   OR name LIKE 'TRG_GUARD%'
ORDER BY name, type, sequence;
