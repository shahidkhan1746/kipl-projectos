-- Ground improvement by vibro stone columns (VSC): the work package, every
-- column with its position and what was measured of it, the daily production
-- reports, the load tests, and the instructions and incidents around them.
-- Additive and idempotent: runs on every boot, changes nothing after the first.

CREATE TABLE IF NOT EXISTS vsc_works (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id varchar NOT NULL,
  name varchar(200) NOT NULL,
  contractor varchar(160),
  scope_columns int NOT NULL,
  scope_metres numeric(10,2),
  nominal_length_m numeric(5,2) NOT NULL DEFAULT 6.1,
  diameter_mm int,
  cut_off_level numeric(8,3),
  method varchar(80),
  bucket_m3 numeric(6,3),
  scope_group_tests int NOT NULL DEFAULT 0,
  scope_single_tests int NOT NULL DEFAULT 0,
  trials_on date,
  started_on date,
  completed_on date,
  completion_note text,
  notes text,
  created_at timestamp NOT NULL DEFAULT now(),
  updated_at timestamp NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_vsc_works_project ON vsc_works(project_id);

-- One row per column. The date is the date of the report that first names it
-- (date_source says where it came from); the measurements come from Keller's
-- signed daily sheets and stay empty until entered.
CREATE TABLE IF NOT EXISTS vsc_columns (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  work_id uuid NOT NULL REFERENCES vsc_works(id) ON DELETE CASCADE,
  project_id varchar NOT NULL,
  label varchar(16) NOT NULL,
  column_no int,
  is_trial boolean NOT NULL DEFAULT false,
  easting numeric(12,4),
  northing numeric(12,4),
  installed_on date,
  shift varchar(5),
  date_source varchar(20),
  date_note text,
  depth_egl_m numeric(6,2),
  length_m numeric(6,2),
  stone_buckets numeric(5,2),
  stone_m3 numeric(7,3),
  sheet_ref varchar(80),
  measured_by_name varchar(120),
  measured_at timestamp,
  created_at timestamp NOT NULL DEFAULT now(),
  updated_at timestamp NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_vsc_columns_label ON vsc_columns(work_id, label);
CREATE INDEX IF NOT EXISTS idx_vsc_columns_project ON vsc_columns(project_id);

-- One row per daily report (or "no VSC work" notice), as the contractor wrote
-- it. Totals are recomputed from the shifts; corrections lists every place the
-- report's own arithmetic or column numbers needed reading.
CREATE TABLE IF NOT EXISTS vsc_daily_logs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  work_id uuid NOT NULL REFERENCES vsc_works(id) ON DELETE CASCADE,
  project_id varchar NOT NULL,
  work_date date NOT NULL,
  entry_kind varchar(10) NOT NULL DEFAULT 'report',
  day_cols int NOT NULL DEFAULT 0,
  night_cols int NOT NULL DEFAULT 0,
  total_reported int,
  metres_reported numeric(9,1),
  cumulative_reported int,
  cumulative_m_reported numeric(10,1),
  columns_listed int,
  cause varchar(20),
  party varchar(10),
  remarks text,
  corrections jsonb NOT NULL DEFAULT '[]',
  source_text text,
  source_posted_at timestamptz,
  source_sender varchar(120),
  updated_by_name varchar(120),
  created_at timestamp NOT NULL DEFAULT now(),
  updated_at timestamp NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_vsc_daily_logs_date ON vsc_daily_logs(work_id, work_date);
CREATE INDEX IF NOT EXISTS idx_vsc_daily_logs_project ON vsc_daily_logs(project_id);

CREATE TABLE IF NOT EXISTS vsc_load_tests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  work_id uuid NOT NULL REFERENCES vsc_works(id) ON DELETE CASCADE,
  project_id varchar NOT NULL,
  code varchar(20) NOT NULL,
  kind varchar(10) NOT NULL,
  sequence int NOT NULL DEFAULT 1,
  location text,
  point_confirmed_on date,
  started_at timestamptz,
  completed_on date,
  design_load_t numeric(8,1),
  stages jsonb NOT NULL DEFAULT '[]',
  max_settlement_mm numeric(6,2),
  net_settlement_mm numeric(6,2),
  rebound_mm numeric(6,2),
  status varchar(14) NOT NULL DEFAULT 'not_recorded',
  result_note text,
  signatures jsonb,
  source_text text,
  updated_by_name varchar(120),
  created_at timestamp NOT NULL DEFAULT now(),
  updated_at timestamp NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS ux_vsc_load_tests_code ON vsc_load_tests(work_id, code);

CREATE TABLE IF NOT EXISTS vsc_events (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  work_id uuid NOT NULL REFERENCES vsc_works(id) ON DELETE CASCADE,
  project_id varchar NOT NULL,
  occurred_at timestamptz NOT NULL,
  kind varchar(16) NOT NULL,
  raised_by varchar(10),
  author varchar(120),
  title varchar(200) NOT NULL,
  detail text,
  party varchar(10),
  status varchar(8) NOT NULL DEFAULT 'info',
  follow_up text,
  source_text text,
  updated_by_name varchar(120),
  created_at timestamp NOT NULL DEFAULT now(),
  updated_at timestamp NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_vsc_events_work ON vsc_events(work_id, occurred_at);
