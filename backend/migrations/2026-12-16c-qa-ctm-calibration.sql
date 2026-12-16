-- The compression testing machine (CTM) the site crushes its cubes on, and
-- its calibrations. A strength read off a machine out of calibration can be
-- set aside, so every break is checked against these (qa/ctm-calibration.ts):
-- in calibration, before the first calibration, or after one ran out.
--
--   qa_equipment      the machine: make, model, serial, capacity (kN)
--   qa_calibrations   each calibration: date, valid until, agency, certificate
--
-- Nothing is seeded: the machine's details and its certificates are entered
-- in the app.
CREATE TABLE IF NOT EXISTS qa_equipment (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id VARCHAR(64) NOT NULL,
  kind VARCHAR(20) NOT NULL DEFAULT 'ctm',
  name VARCHAR(120) NOT NULL,
  make VARCHAR(120),
  model VARCHAR(120),
  serial_no VARCHAR(80),
  capacity_kn NUMERIC(8, 1),
  location VARCHAR(160),
  active BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_qa_equipment_project ON qa_equipment (project_id, kind);

CREATE TABLE IF NOT EXISTS qa_calibrations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id VARCHAR(64) NOT NULL,
  equipment_id UUID NOT NULL REFERENCES qa_equipment(id) ON DELETE CASCADE,
  calibrated_on DATE NOT NULL,
  valid_until DATE NOT NULL,
  agency VARCHAR(160),
  certificate_no VARCHAR(80),
  certificate_url TEXT,
  remarks TEXT,
  recorded_by_name VARCHAR(120),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT chk_qa_calibrations_dates CHECK (valid_until >= calibrated_on)
);
CREATE INDEX IF NOT EXISTS idx_qa_calibrations_equipment ON qa_calibrations (equipment_id, calibrated_on);
