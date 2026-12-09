-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone function
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE FUNCTION fn_member_visit_count(
  p_member_id IN member.member_id%TYPE
) RETURN PLS_INTEGER IS
BEGIN
  RETURN fittrack_api.fn_member_visit_count(p_member_id);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20102, 'Member visit count failed: ' || SQLERRM);
END fn_member_visit_count;
/
