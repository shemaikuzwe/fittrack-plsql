-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI day-lock function
SET ECHO ON
SET DEFINE OFF

-- Returns 'Y' when p_date is a weekday or a stored public holiday, 'N' when
-- data changes are allowed. The date is a parameter so the rule can be tested
-- for any calendar day without changing the server clock.
CREATE OR REPLACE FUNCTION fn_day_is_locked(
  p_date IN DATE DEFAULT SYSDATE
) RETURN CHAR IS
  l_day_name VARCHAR2(3);
  l_holiday_count PLS_INTEGER;
BEGIN
  l_day_name := TO_CHAR(p_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');

  SELECT COUNT(*) INTO l_holiday_count
  FROM holidays
  WHERE holiday_date = TRUNC(p_date);

  IF l_day_name IN ('SAT','SUN') AND l_holiday_count = 0 THEN
    RETURN 'N';
  END IF;

  RETURN 'Y';
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20150, 'Day lock check failed: ' || SQLERRM);
END fn_day_is_locked;
/
