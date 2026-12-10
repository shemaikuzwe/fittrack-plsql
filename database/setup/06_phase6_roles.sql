-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI roles and least-privilege grants
-- Run as the schema owner (DBA in the PDB) after 06_install_phase6.sql.
SET ECHO ON
SET DEFINE ON

CREATE ROLE ft_admin;
CREATE ROLE ft_employee;

-- Employees can change operational data, but never the holiday calendar and
-- never the audit trail. The guard package is not executable by them either:
-- its logic runs inside the definer-rights triggers.
GRANT SELECT, INSERT, UPDATE, DELETE ON member TO ft_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON subscription TO ft_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON payment TO ft_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON attendance TO ft_employee;
GRANT SELECT, INSERT, UPDATE, DELETE ON alerts TO ft_employee;
GRANT SELECT ON branch, membership_plans, trainers, holidays TO ft_employee;

-- Administrators maintain the calendar and the reference tables and may work
-- outside the weekday rule.
GRANT SELECT, INSERT, UPDATE, DELETE ON holidays TO ft_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON branch, membership_plans, trainers TO ft_admin;
GRANT SELECT ON member, subscription, payment, attendance, alerts, audit_log TO ft_admin;
GRANT ft_employee TO ft_admin;

GRANT ft_admin TO elie_shema;
GRANT ft_employee TO elie_shema;

-- Prompts for a throwaway password for the two demo logins.
CREATE USER ft_clerk IDENTIFIED BY "&demo_password"
  DEFAULT TABLESPACE fittrack_data QUOTA 0 ON fittrack_data;
GRANT CREATE SESSION TO ft_clerk;
GRANT ft_employee TO ft_clerk;
ALTER USER ft_clerk DEFAULT ROLE ft_employee;

-- A login with no object privileges at all, used for the access-control test.
CREATE USER ft_outsider IDENTIFIED BY "&demo_password"
  DEFAULT TABLESPACE fittrack_data QUOTA 0 ON fittrack_data;
GRANT CREATE SESSION TO ft_outsider;

SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee IN ('ELIE_SHEMA','FT_ADMIN','FT_EMPLOYEE','FT_CLERK')
ORDER BY grantee, granted_role;
