-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI autonomous audit writer
SET ECHO ON
SET DEFINE OFF

-- Autonomous transaction: a denied statement rolls back, but its audit row must
-- survive, so this routine commits independently of the caller.
CREATE OR REPLACE PROCEDURE prc_log_attempt(
  p_table_name IN audit_log.table_name%TYPE,
  p_action IN audit_log.action%TYPE,
  p_result IN audit_log.result%TYPE,
  p_message IN audit_log.message%TYPE DEFAULT NULL
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (log_id, table_name, action, result, changed_by, changed_at, message)
  VALUES (
    seq_audit_log_id.NEXTVAL, p_table_name, p_action, p_result,
    -- Definer-rights triggers see USER as the schema owner; the login user is
    -- what the rule must name, so the session user is recorded.
    SYS_CONTEXT('USERENV', 'SESSION_USER'), SYSTIMESTAMP, p_message
  );
  COMMIT;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    RAISE_APPLICATION_ERROR(-20160, 'Audit log write failed: ' || SQLERRM);
END prc_log_attempt;
/
