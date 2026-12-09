-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V compilation verification
SET LINESIZE 200
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name = 'FITTRACK_API'
ORDER BY object_type;
SELECT name, type, line, position, text
FROM user_errors
WHERE name = 'FITTRACK_API'
ORDER BY type, sequence;
