-- Student: Ikuzwe Shema Elie | Student ID: 28924 | Group: Wednesday
-- Project: FitTrack Gym Operations | Phase VI holidays table and audit-log extension
SET ECHO ON
SET DEFINE OFF


CREATE TABLE holidays (
  holiday_date DATE CONSTRAINT pk_holidays PRIMARY KEY,
  holiday_name VARCHAR2(80) NOT NULL,
  created_at TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL
) TABLESPACE fittrack_data;


ALTER TABLE audit_log ADD (
  result VARCHAR2(7) DEFAULT 'ALLOWED' NOT NULL,
  message VARCHAR2(400)
);

ALTER TABLE audit_log
  ADD CONSTRAINT ck_audit_log_result CHECK (result IN ('ALLOWED','DENIED'));

CREATE INDEX idx_audit_log_changed_at ON audit_log(changed_at) TABLESPACE fittrack_idx;
