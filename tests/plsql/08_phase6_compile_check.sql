-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI compilation verification
SET SERVEROUTPUT ON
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

DECLARE
  l_bad PLS_INTEGER;
  l_errors PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO l_bad
  FROM user_objects
  WHERE (object_name IN ('FN_DAY_IS_LOCKED','FN_DML_DECISION','PRC_LOG_ATTEMPT','PRC_GUARD_DML')
     OR object_name LIKE 'TRG_GUARD%')
    AND status <> 'VALID';
  SELECT COUNT(*) INTO l_errors
  FROM user_errors
  WHERE name IN ('FN_DAY_IS_LOCKED','FN_DML_DECISION','PRC_LOG_ATTEMPT','PRC_GUARD_DML')
     OR name LIKE 'TRG_GUARD%';
  IF l_bad <> 0 OR l_errors <> 0 THEN
    RAISE_APPLICATION_ERROR(-20991, 'A guard object is invalid or has compile errors.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: every guard and audit object compiles with no errors.');
END;
/
