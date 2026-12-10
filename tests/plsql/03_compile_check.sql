-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V compilation verification
SET SERVEROUTPUT ON
SET LINESIZE 200
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'FITTRACK_API'
ORDER BY object_type;
SELECT name, type, line, position, text
FROM user_errors
WHERE name = 'FITTRACK_API'
ORDER BY type, sequence;

DECLARE
  l_bad PLS_INTEGER;
  l_errors PLS_INTEGER;
BEGIN
  SELECT COUNT(*) INTO l_bad
  FROM user_objects
  WHERE object_name = 'FITTRACK_API' AND status <> 'VALID';
  SELECT COUNT(*) INTO l_errors FROM user_errors WHERE name = 'FITTRACK_API';
  IF l_bad <> 0 OR l_errors <> 0 THEN
    RAISE_APPLICATION_ERROR(-20990, 'FITTRACK_API is invalid or has compile errors.');
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: FITTRACK_API compiles with no errors.');
END;
/
