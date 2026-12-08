-- Student: [YOUR NAME] | Student ID: [YOUR ID] | Group: [YOUR GROUP]
-- Project: FitTrack Gym Operations | Phase IV validation
SET ECHO ON
SET LINESIZE 200
SELECT 'STG_MEMBERS' table_name, COUNT(*) row_count FROM stg_members
UNION ALL SELECT 'MEMBER', COUNT(*) FROM member
UNION ALL SELECT 'STG_SUBSCRIPTIONS', COUNT(*) FROM stg_subscriptions
UNION ALL SELECT 'SUBSCRIPTION', COUNT(*) FROM subscription
UNION ALL SELECT 'PAYMENT', COUNT(*) FROM payment
UNION ALL SELECT 'STG_ATTENDANCE', COUNT(*) FROM stg_attendance
UNION ALL SELECT 'ATTENDANCE', COUNT(*) FROM attendance;

SELECT 'SUBSCRIPTION_MEMBER' relationship, COUNT(*) orphan_count FROM subscription s
WHERE NOT EXISTS (SELECT 1 FROM member m WHERE m.member_id=s.member_id)
UNION ALL SELECT 'PAYMENT_SUBSCRIPTION', COUNT(*) FROM payment p
WHERE NOT EXISTS (SELECT 1 FROM subscription s WHERE s.subscription_id=p.subscription_id)
UNION ALL SELECT 'ATTENDANCE_MEMBER', COUNT(*) FROM attendance a
WHERE NOT EXISTS (SELECT 1 FROM member m WHERE m.member_id=a.member_id);

SELECT c.table_name,c.constraint_name,c.status,c.validated
FROM user_constraints c ORDER BY c.table_name,c.constraint_name;
SELECT b.city, COUNT(*) attendance_count FROM attendance a JOIN branch b ON b.branch_id=a.branch_id GROUP BY b.city ORDER BY attendance_count DESC;
SELECT member_id FROM subscription GROUP BY member_id HAVING COUNT(*) > (SELECT AVG(n) FROM (SELECT COUNT(*) n FROM subscription GROUP BY member_id));
