-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase V standalone procedure
SET ECHO ON
SET DEFINE OFF

CREATE OR REPLACE PROCEDURE prc_update_member_goal(
  p_member_id IN member.member_id%TYPE,
  p_primary_goal IN member.primary_goal%TYPE,
  p_updated_count OUT PLS_INTEGER
) IS
BEGIN
  IF p_primary_goal IS NULL OR LENGTH(TRIM(p_primary_goal)) = 0 THEN
    RAISE_APPLICATION_ERROR(-20120, 'A primary goal is required.');
  END IF;
  UPDATE member SET primary_goal = TRIM(p_primary_goal) WHERE member_id = p_member_id;
  p_updated_count := SQL%ROWCOUNT;
  IF p_updated_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20121, 'Member was not found.');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE BETWEEN -20199 AND -20100 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20122, 'Member goal was not updated: ' || SQLERRM);
END prc_update_member_goal;
/
