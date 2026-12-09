-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI row-level guard triggers
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE TRIGGER trg_guard_member
BEFORE INSERT OR UPDATE OR DELETE ON member
FOR EACH ROW
DECLARE
  l_action audit_log.action%TYPE;
BEGIN
  IF INSERTING THEN l_action := 'INSERT';
  ELSIF UPDATING THEN l_action := 'UPDATE';
  ELSE l_action := 'DELETE';
  END IF;
  prc_guard_dml('MEMBER', l_action);
END;
/

CREATE OR REPLACE TRIGGER trg_guard_subscription
BEFORE INSERT OR UPDATE OR DELETE ON subscription
FOR EACH ROW
DECLARE
  l_action audit_log.action%TYPE;
BEGIN
  IF INSERTING THEN l_action := 'INSERT';
  ELSIF UPDATING THEN l_action := 'UPDATE';
  ELSE l_action := 'DELETE';
  END IF;
  prc_guard_dml('SUBSCRIPTION', l_action);
END;
/

CREATE OR REPLACE TRIGGER trg_guard_payment
BEFORE INSERT OR UPDATE OR DELETE ON payment
FOR EACH ROW
DECLARE
  l_action audit_log.action%TYPE;
BEGIN
  IF INSERTING THEN l_action := 'INSERT';
  ELSIF UPDATING THEN l_action := 'UPDATE';
  ELSE l_action := 'DELETE';
  END IF;
  prc_guard_dml('PAYMENT', l_action);
END;
/

CREATE OR REPLACE TRIGGER trg_guard_alerts
BEFORE INSERT OR UPDATE OR DELETE ON alerts
FOR EACH ROW
DECLARE
  l_action audit_log.action%TYPE;
BEGIN
  IF INSERTING THEN l_action := 'INSERT';
  ELSIF UPDATING THEN l_action := 'UPDATE';
  ELSE l_action := 'DELETE';
  END IF;
  prc_guard_dml('ALERTS', l_action);
END;
/
