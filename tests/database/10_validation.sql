-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase IV data validation
-- Run as the schema owner. Read-only: reports row counts, orphan checks and
-- constraint state, then asserts the expected clean values.
SET SERVEROUTPUT ON
SET DEFINE OFF
SET LINESIZE 200

COLUMN table_name FORMAT A22
SELECT 'MEMBER' AS table_name, COUNT(*) AS row_count FROM member
UNION ALL SELECT 'MEMBERSHIP_PLANS', COUNT(*) FROM membership_plans
UNION ALL SELECT 'BRANCH', COUNT(*) FROM branch
UNION ALL SELECT 'TRAINERS', COUNT(*) FROM trainers
UNION ALL SELECT 'SUBSCRIPTION', COUNT(*) FROM subscription
UNION ALL SELECT 'PAYMENT', COUNT(*) FROM payment
UNION ALL SELECT 'ATTENDANCE', COUNT(*) FROM attendance
UNION ALL SELECT 'ALERTS', COUNT(*) FROM alerts;

COLUMN relationship FORMAT A24
SELECT 'SUBSCRIPTION_MEMBER' AS relationship, COUNT(*) AS orphan_count
FROM subscription s
WHERE NOT EXISTS (SELECT 1 FROM member m WHERE m.member_id = s.member_id)
UNION ALL
SELECT 'PAYMENT_SUBSCRIPTION', COUNT(*)
FROM payment p
WHERE NOT EXISTS (SELECT 1 FROM subscription s WHERE s.subscription_id = p.subscription_id)
UNION ALL
SELECT 'ATTENDANCE_MEMBER', COUNT(*)
FROM attendance a
WHERE NOT EXISTS (SELECT 1 FROM member m WHERE m.member_id = a.member_id);

DECLARE
  l_orphans PLS_INTEGER;
  l_bad_constraints PLS_INTEGER;
  l_negative_payments PLS_INTEGER;
BEGIN
  SELECT (SELECT COUNT(*) FROM subscription s
          WHERE NOT EXISTS (SELECT 1 FROM member m WHERE m.member_id = s.member_id))
       + (SELECT COUNT(*) FROM payment p
          WHERE NOT EXISTS (SELECT 1 FROM subscription s WHERE s.subscription_id = p.subscription_id))
       + (SELECT COUNT(*) FROM attendance a
          WHERE NOT EXISTS (SELECT 1 FROM member m WHERE m.member_id = a.member_id))
  INTO l_orphans
  FROM dual;

  SELECT COUNT(*) INTO l_bad_constraints
  FROM user_constraints
  WHERE table_name IN (SELECT table_name FROM user_tables)
    AND (status <> 'ENABLED' OR validated <> 'VALIDATED');

  SELECT COUNT(*) INTO l_negative_payments FROM payment WHERE amount <= 0;

  IF l_orphans <> 0 THEN
    RAISE_APPLICATION_ERROR(-20980, 'Referential orphans found: ' || l_orphans);
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: no orphan rows in SUBSCRIPTION, PAYMENT or ATTENDANCE.');

  IF l_bad_constraints <> 0 THEN
    RAISE_APPLICATION_ERROR(-20981, 'Disabled or unvalidated constraints: ' || l_bad_constraints);
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: every constraint is ENABLED and VALIDATED.');

  IF l_negative_payments <> 0 THEN
    RAISE_APPLICATION_ERROR(-20982, 'Non-positive payments found: ' || l_negative_payments);
  END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: every payment amount is positive.');
END;
/
