-- HR CONTROL PostgreSQL logical schema (production foundation)
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE TABLE organizations (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name varchar(180) NOT NULL,
 code varchar(40) UNIQUE NOT NULL, default_locale varchar(5) DEFAULT 'uz',
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE branches (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 code varchar(40) NOT NULL, name varchar(180) NOT NULL, address text, status varchar(20) NOT NULL DEFAULT 'active',
 created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(organization_id,code)
);
CREATE TABLE departments (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 branch_id uuid REFERENCES branches(id), name varchar(140) NOT NULL, parent_id uuid REFERENCES departments(id),
 created_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE positions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 title varchar(140) NOT NULL, grade varchar(40), is_active boolean NOT NULL DEFAULT true
);
CREATE TABLE roles (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 code varchar(60) NOT NULL, name varchar(120) NOT NULL, UNIQUE(organization_id,code)
);
CREATE TABLE permissions (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), code varchar(100) UNIQUE NOT NULL, description text
);
CREATE TABLE role_permissions (
 role_id uuid REFERENCES roles(id) ON DELETE CASCADE, permission_id uuid REFERENCES permissions(id) ON DELETE CASCADE,
 PRIMARY KEY(role_id,permission_id)
);
CREATE TABLE users (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_id uuid, email varchar(254) NOT NULL, password_hash text NOT NULL, is_active boolean NOT NULL DEFAULT true,
 mfa_enabled boolean NOT NULL DEFAULT false, last_login_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(organization_id,email)
);
CREATE TABLE employees (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_no varchar(40) NOT NULL, first_name varchar(100) NOT NULL, last_name varchar(100) NOT NULL,
 phone varchar(30), email varchar(254), branch_id uuid REFERENCES branches(id), department_id uuid REFERENCES departments(id),
 position_id uuid REFERENCES positions(id), employment_status varchar(24) NOT NULL DEFAULT 'active',
 hired_on date, terminated_on date, created_at timestamptz NOT NULL DEFAULT now(), updated_at timestamptz NOT NULL DEFAULT now(),
 UNIQUE(organization_id,employee_no)
);
ALTER TABLE users ADD CONSTRAINT users_employee_fk FOREIGN KEY(employee_id) REFERENCES employees(id);
CREATE TABLE employee_role_assignments (
 user_id uuid REFERENCES users(id) ON DELETE CASCADE, role_id uuid REFERENCES roles(id),
 branch_id uuid REFERENCES branches(id), granted_by uuid REFERENCES users(id), created_at timestamptz DEFAULT now(),
 PRIMARY KEY(user_id,role_id,branch_id)
);
CREATE TABLE employment_records (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), employee_id uuid NOT NULL REFERENCES employees(id),
 branch_id uuid REFERENCES branches(id), position_id uuid REFERENCES positions(id),
 valid_from date NOT NULL, valid_to date, change_reason text, approved_by uuid REFERENCES users(id)
);
CREATE TABLE shift_schedules (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_id uuid NOT NULL REFERENCES employees(id), branch_id uuid REFERENCES branches(id),
 shift_date date NOT NULL, planned_start time NOT NULL, planned_end time NOT NULL, status varchar(20) DEFAULT 'published'
);
CREATE TABLE attendance_records (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_id uuid NOT NULL REFERENCES employees(id), branch_id uuid REFERENCES branches(id),
 occurred_at timestamptz NOT NULL, event_type varchar(20) NOT NULL CHECK(event_type IN ('check_in','check_out')),
 source varchar(30) NOT NULL, verified_by uuid REFERENCES users(id), created_at timestamptz DEFAULT now()
);
CREATE TABLE leave_requests (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_id uuid NOT NULL REFERENCES employees(id), leave_type varchar(40) NOT NULL,
 starts_on date NOT NULL, ends_on date NOT NULL, reason text, status varchar(20) NOT NULL DEFAULT 'pending',
 submitted_at timestamptz DEFAULT now(), decided_by uuid REFERENCES users(id), decided_at timestamptz,
 CHECK(ends_on >= starts_on)
);
CREATE TABLE payroll_records (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_id uuid NOT NULL REFERENCES employees(id), period_start date NOT NULL, period_end date NOT NULL,
 base_amount numeric(14,2) NOT NULL, additions numeric(14,2) DEFAULT 0, deductions numeric(14,2) DEFAULT 0,
 currency char(3) NOT NULL DEFAULT 'UZS', status varchar(20) NOT NULL DEFAULT 'draft',
 approved_by uuid REFERENCES users(id), created_at timestamptz DEFAULT now()
);
CREATE TABLE performance_records (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), employee_id uuid NOT NULL REFERENCES employees(id),
 metric_code varchar(60) NOT NULL, period_start date NOT NULL, period_end date NOT NULL,
 target_value numeric(14,2), actual_value numeric(14,2), score numeric(6,2), reviewed_by uuid REFERENCES users(id)
);
CREATE TABLE documents (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 employee_id uuid REFERENCES employees(id), document_type varchar(60) NOT NULL, storage_key text NOT NULL,
 checksum varchar(128), uploaded_by uuid REFERENCES users(id), created_at timestamptz DEFAULT now()
);
CREATE TABLE workflow_instances (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 workflow_type varchar(60) NOT NULL, subject_type varchar(60) NOT NULL, subject_id uuid NOT NULL,
 status varchar(20) NOT NULL DEFAULT 'pending', created_by uuid REFERENCES users(id), created_at timestamptz DEFAULT now()
);
CREATE TABLE approval_steps (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), workflow_id uuid NOT NULL REFERENCES workflow_instances(id),
 step_no int NOT NULL, approver_role_id uuid REFERENCES roles(id), approver_user_id uuid REFERENCES users(id),
 status varchar(20) NOT NULL DEFAULT 'pending', decision_note text, decided_at timestamptz,
 UNIQUE(workflow_id,step_no)
);
CREATE TABLE audit_logs (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), organization_id uuid NOT NULL REFERENCES organizations(id),
 actor_user_id uuid REFERENCES users(id), action varchar(100) NOT NULL, entity_type varchar(80),
 entity_id text, before_data jsonb, after_data jsonb, ip_address inet, occurred_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX idx_employee_org_branch ON employees(organization_id,branch_id);
CREATE INDEX idx_attendance_employee_time ON attendance_records(employee_id,occurred_at DESC);
CREATE INDEX idx_leave_org_status ON leave_requests(organization_id,status);
CREATE INDEX idx_audit_org_time ON audit_logs(organization_id,occurred_at DESC);
