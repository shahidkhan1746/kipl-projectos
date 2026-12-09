-- Photos on a non-conformance report: the defect when it is raised, and the
-- correction when it is closed. An NCR is a claim that something on site is
-- wrong and later that it was put right; the photos are the evidence for both.
-- Additive and idempotent; existing NCRs simply have none.
ALTER TABLE ncrs ADD COLUMN IF NOT EXISTS photos jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE ncrs ADD COLUMN IF NOT EXISTS closure_photos jsonb NOT NULL DEFAULT '[]'::jsonb;
