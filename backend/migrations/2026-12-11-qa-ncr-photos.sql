-- Photos on a non-conformance report: the defect when it is raised, and the
-- correction when it is closed. An NCR is a claim that something on site is
-- wrong and later that it was put right; the photos are the evidence for both.
-- Additive and idempotent; existing NCRs simply have none.
ALTER TABLE ncrs ADD COLUMN IF NOT EXISTS photos jsonb NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE ncrs ADD COLUMN IF NOT EXISTS closure_photos jsonb NOT NULL DEFAULT '[]'::jsonb;

-- A key the app sends once per NCR form. An NCR saved offline is replayed
-- when the phone reconnects, and a reply lost on site gets the form sent
-- again; both carry the same key and are answered with the NCR already saved
-- instead of raising a second one under the next number.
ALTER TABLE ncrs ADD COLUMN IF NOT EXISTS request_key varchar(64);
CREATE UNIQUE INDEX IF NOT EXISTS ncrs_request_key
  ON ncrs (project_id, request_key) WHERE request_key IS NOT NULL;
