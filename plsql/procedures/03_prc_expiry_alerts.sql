-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone procedure
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE PROCEDURE prc_expiry_alerts(
  p_as_of IN DATE,
  p_days_ahead IN PLS_INTEGER,
  p_alert_count OUT PLS_INTEGER
) IS
BEGIN
  fittrack_api.prc_expiry_alerts(p_as_of, p_days_ahead, p_alert_count);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20130, 'Expiry alert procedure failed: ' || SQLERRM);
END prc_expiry_alerts;
/
