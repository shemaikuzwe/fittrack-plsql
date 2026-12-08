-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV constraint verification
SET ECHO ON
SET LINESIZE 200


SELECT c.table_name, c.constraint_name, c.constraint_type, c.status, c.validated
FROM user_constraints c
WHERE c.table_name IN ('BRANCH','MEMBERSHIP_PLANS','TRAINERS','MEMBER','SUBSCRIPTION','PAYMENT','ATTENDANCE','ALERTS','AUDIT_LOG')
ORDER BY c.table_name, c.constraint_type, c.constraint_name;