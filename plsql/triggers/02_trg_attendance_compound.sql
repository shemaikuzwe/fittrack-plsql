-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI compound guard trigger
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE TRIGGER trg_guard_attendance
FOR INSERT OR UPDATE OR DELETE ON attendance
COMPOUND TRIGGER
  l_action audit_log.action%TYPE;
  l_decision VARCHAR2(7);

  BEFORE STATEMENT IS
  BEGIN
    IF INSERTING THEN l_action := 'INSERT';
    ELSIF UPDATING THEN l_action := 'UPDATE';
    ELSE l_action := 'DELETE';
    END IF;
    l_decision := fn_dml_decision;
  END BEFORE STATEMENT;

  BEFORE EACH ROW IS
  BEGIN
    IF l_decision = 'DENIED' THEN
      prc_guard_dml('ATTENDANCE', l_action);
    END IF;
  END BEFORE EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    -- One record per statement, allowed or denied. When the statement matched
    -- no rows the row section never fired, so a blocked attempt is recorded
    -- here instead.
    prc_guard_dml('ATTENDANCE', l_action);
  END AFTER STATEMENT;
END;
/
