-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V expiry-alert and transaction tests
SET SERVEROUTPUT ON
SET DEFINE OFF

DECLARE
  l_count PLS_INTEGER;
  l_before PLS_INTEGER;
  l_after PLS_INTEGER;
  l_bulk_count PLS_INTEGER;
BEGIN
  SAVEPOINT before_alert_tests;
  fittrack_api.prc_expiry_alerts(DATE '1900-01-01', 0, l_count);
  IF l_count != 0 THEN RAISE_APPLICATION_ERROR(-20910, 'No-expiry boundary should create zero alerts.'); END IF;
  fittrack_api.prc_bulk_expiry_alerts(DATE '1900-01-01', 0, l_bulk_count);
  IF l_bulk_count != 0 THEN RAISE_APPLICATION_ERROR(-20911, 'Bulk no-expiry boundary should create zero alerts.'); END IF;
  SELECT COUNT(*) INTO l_before FROM alerts;
  -- Caller rollback must undo successful DML in the same transaction.
  INSERT INTO alerts(alert_id, member_id, message)
  SELECT seq_alert_id.NEXTVAL, member_id, 'Transaction rollback proof'
  FROM (SELECT member_id FROM member WHERE ROWNUM = 1);
  ROLLBACK TO before_alert_tests;
  SELECT COUNT(*) INTO l_after FROM alerts;
  IF l_after != l_before THEN RAISE_APPLICATION_ERROR(-20912, 'Rollback did not restore alert count.'); END IF;
  DBMS_OUTPUT.PUT_LINE('PASS: alert boundaries and rollback leave data unchanged.');
  ROLLBACK;
END;
/
