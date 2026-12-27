-- RestoFlow foundation schema. Apply with a migration role that owns these objects.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TABLE users (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  email text NOT NULL UNIQUE,
  password_hash text NOT NULL,
  display_name text NOT NULL,
  preferred_locale text NOT NULL DEFAULT 'en' CHECK (preferred_locale IN ('en','ne')),
  email_verified_at timestamptz,
  disabled_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE organizations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  slug text NOT NULL UNIQUE,
  business_type text NOT NULL CHECK (business_type IN ('restaurant','cafe','tea_shop','bakery','fast_food','hotel_dining','other')),
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','suspended','archived')),
  locale text NOT NULL DEFAULT 'en' CHECK (locale IN ('en','ne')),
  currency char(3) NOT NULL DEFAULT 'NPR',
  timezone text NOT NULL DEFAULT 'Asia/Kathmandu',
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE branches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  name text NOT NULL,
  code text NOT NULL,
  address text,
  phone text,
  is_default boolean NOT NULL DEFAULT false,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('active','inactive')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organization_id, id),
  UNIQUE (organization_id, code)
);
CREATE UNIQUE INDEX branches_one_default_per_org ON branches(organization_id) WHERE is_default;

CREATE TABLE memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  status text NOT NULL DEFAULT 'active' CHECK (status IN ('invited','active','suspended')),
  joined_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organization_id, user_id),
  UNIQUE (organization_id, id)
);

CREATE TABLE roles (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  name text NOT NULL,
  key text NOT NULL,
  description text,
  is_system boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (organization_id, id),
  UNIQUE (organization_id, key)
);

CREATE TABLE permissions (
  key text PRIMARY KEY,
  description text NOT NULL
);
CREATE TABLE role_permissions (
  organization_id uuid NOT NULL,
  role_id uuid NOT NULL,
  permission_key text NOT NULL REFERENCES permissions(key) ON DELETE RESTRICT,
  PRIMARY KEY (organization_id, role_id, permission_key),
  FOREIGN KEY (organization_id, role_id) REFERENCES roles(organization_id, id) ON DELETE CASCADE
);
CREATE TABLE membership_roles (
  organization_id uuid NOT NULL,
  membership_id uuid NOT NULL,
  role_id uuid NOT NULL,
  PRIMARY KEY (organization_id, membership_id, role_id),
  FOREIGN KEY (organization_id, membership_id) REFERENCES memberships(organization_id, id) ON DELETE CASCADE,
  FOREIGN KEY (organization_id, role_id) REFERENCES roles(organization_id, id) ON DELETE CASCADE
);

CREATE TABLE modules (
  key text PRIMARY KEY,
  name text NOT NULL,
  description text NOT NULL,
  is_core boolean NOT NULL DEFAULT false
);
CREATE TABLE organization_modules (
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  module_key text NOT NULL REFERENCES modules(key) ON DELETE RESTRICT,
  enabled boolean NOT NULL DEFAULT false,
  configuration jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (organization_id, module_key)
);

CREATE TABLE organization_settings (
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  setting_key text NOT NULL,
  setting_value jsonb NOT NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (organization_id, setting_key)
);

CREATE TABLE audit_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  organization_id uuid NOT NULL REFERENCES organizations(id) ON DELETE RESTRICT,
  branch_id uuid,
  actor_user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  action text NOT NULL,
  entity_type text NOT NULL,
  entity_id uuid,
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz NOT NULL DEFAULT now(),
  FOREIGN KEY (organization_id, branch_id) REFERENCES branches(organization_id, id) ON DELETE RESTRICT
);
CREATE INDEX audit_logs_org_created_idx ON audit_logs(organization_id, created_at DESC);

CREATE TABLE user_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  token_hash text NOT NULL UNIQUE,
  expires_at timestamptz NOT NULL,
  last_seen_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX user_sessions_user_idx ON user_sessions(user_id);

-- Minimal permission catalogue; seed can expand as modules are implemented.
INSERT INTO permissions(key, description) VALUES
 ('organization.manage','Manage organization profile and settings'),
 ('branches.manage','Create and manage branches'),
 ('members.manage','Invite and manage staff'),
 ('roles.manage','Manage roles and permissions'),
 ('modules.manage','Enable and configure modules'),
 ('audit.read','View audit history');
INSERT INTO modules(key,name,description,is_core) VALUES
 ('pos','Point of sale','Create orders, take payments and issue receipts',true),
 ('catalog','Menu and catalog','Manage categories, products and modifiers',true),
 ('orders','Order management','Manage order lifecycle and service channels',true),
 ('reports','Sales reports','Review sales and operational summaries',true),
 ('kitchen','Kitchen display','Route and track kitchen tickets',false),
 ('inventory','Inventory','Track stock, purchasing and adjustments',false),
 ('expenses','Expenses','Track operating expenses and cashbook',false),
 ('customers','Customer management','Maintain customer profiles and history',false),
 ('reservations','Reservations','Manage bookings and seating',false),
 ('delivery','Delivery','Manage delivery orders and dispatch',false);

-- Tenant RLS convention: API must set app.organization_id transaction-locally
-- only after authenticating the user. Set app.user_id and the requested app.organization_id
-- transaction-locally; the memberships/organizations policies verify membership.
-- No app route is production-ready
-- until the complete policy set and integration tests are in place.
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE role_permissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE membership_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE organization_modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE organization_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY users_self_policy ON users
  USING (id = nullif(current_setting('app.user_id', true), '')::uuid)
  WITH CHECK (id = nullif(current_setting('app.user_id', true), '')::uuid);
CREATE POLICY user_sessions_self_policy ON user_sessions
  USING (user_id = nullif(current_setting('app.user_id', true), '')::uuid)
  WITH CHECK (user_id = nullif(current_setting('app.user_id', true), '')::uuid);
CREATE POLICY organizations_member_policy ON organizations
  USING (id = nullif(current_setting('app.organization_id', true), '')::uuid
    AND EXISTS (SELECT 1 FROM memberships m WHERE m.organization_id = organizations.id
      AND m.user_id = nullif(current_setting('app.user_id', true), '')::uuid AND m.status = 'active'))
  WITH CHECK (id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY branches_tenant_policy ON branches
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY memberships_tenant_policy ON memberships
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid
    AND user_id = nullif(current_setting('app.user_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY roles_tenant_policy ON roles
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY role_permissions_tenant_policy ON role_permissions
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY membership_roles_tenant_policy ON membership_roles
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY organization_modules_tenant_policy ON organization_modules
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY organization_settings_tenant_policy ON organization_settings
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
CREATE POLICY audit_logs_tenant_policy ON audit_logs
  USING (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid)
  WITH CHECK (organization_id = nullif(current_setting('app.organization_id', true), '')::uuid);
