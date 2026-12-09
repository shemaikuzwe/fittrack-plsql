-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VII innovation application logins
SET ECHO ON
SET DEFINE ON

CREATE ROLE ft_auditor;
GRANT SELECT ON elie_shema.audit_log TO ft_auditor;

CREATE USER ft_app IDENTIFIED BY "&app_password"
  DEFAULT TABLESPACE fittrack_data QUOTA 0 ON fittrack_data;
GRANT CREATE SESSION TO ft_app;
GRANT ft_employee TO ft_app;
GRANT ft_auditor TO ft_app;
GRANT EXECUTE ON elie_shema.fittrack_api TO ft_app;
GRANT EXECUTE ON elie_shema.fn_day_is_locked TO ft_app;
GRANT SELECT ON elie_shema.vw_daily_attendance TO ft_app;
ALTER USER ft_app DEFAULT ROLE ft_employee, ft_auditor;

CREATE USER ft_app_admin IDENTIFIED BY "&app_admin_password"
  DEFAULT TABLESPACE fittrack_data QUOTA 0 ON fittrack_data;
GRANT CREATE SESSION TO ft_app_admin;
GRANT ft_admin TO ft_app_admin;
GRANT ft_auditor TO ft_app_admin;
GRANT EXECUTE ON elie_shema.fittrack_api TO ft_app_admin;
GRANT EXECUTE ON elie_shema.fn_day_is_locked TO ft_app_admin;
ALTER USER ft_app_admin DEFAULT ROLE ft_admin, ft_auditor;

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee IN ('FT_APP', 'FT_APP_ADMIN')
ORDER BY grantee, granted_role;
