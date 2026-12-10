-- The VSC register (2026-12-12b) has RSLT-2, the second routine single column
-- load test, as "not recorded": Keller's group never mentions it. The office
-- group ("KIPL 38.5 MLD STP Srinagar") records two routine single load tests
-- starting after RSLT-1's sheet of 22 Oct:
--
--   24 Oct 2026  started in the presence of the JE, UEED
--   30 Oct 2026  started in the presence of the Executive Engineer, AEE and JE,
--                UEED, with Dr. Majid of NIT Srinagar
--
-- Neither message says which test it is, and no readings were posted, so they
-- go in as dated events (kind "inspection") and RSLT-2's note points to them;
-- its status stays "not recorded" until the signed sheet is entered.
--
-- Events are added once, ever (seed_markers), so a deleted one stays deleted.
-- The note changes only while RSLT-2 is exactly as seeded, so anything entered
-- for it in the app is kept. Does nothing unless the VSC work exists.
CREATE TABLE IF NOT EXISTS seed_markers (
  name varchar(120) PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);

WITH marker AS (
  INSERT INTO seed_markers (name)
  SELECT 'vsc-single-load-tests-office-group-2026-12' FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid
  ON CONFLICT (name) DO NOTHING
  RETURNING name
)
INSERT INTO vsc_events (id, work_id, project_id, occurred_at, kind, raised_by, author, title, detail, party, status, follow_up, source_text)
SELECT e.id, w.id, w.project_id, e.occurred_at, 'inspection', 'kipl', 'Suhaib Ubaid (KIPL)', e.title, e.detail, NULL, 'info', e.follow_up, e.source_text
FROM (VALUES
  ('05c00000-0000-4000-8005-000000000101'::uuid, '2026-10-24 14:36:00+05:30'::timestamptz,
   'Routine single column load test started, JE UEED present',
   'A routine single column plate load test began in the presence of the Junior Engineer, UEED. The office group does not say which single test this is, and no readings were posted.',
   'Enter the signed test sheet against RSLT-1 or RSLT-2.',
   '24/10/2026, 14:36 - Suhaib Ubaid: IMG-20261024-WA0035.jpg (file attached)
Routine single load test started in presence of JE UEED.'),
  ('05c00000-0000-4000-8005-000000000102'::uuid, '2026-10-30 16:41:00+05:30'::timestamptz,
   'Routine single column load test started with UEED and NIT Srinagar',
   'A routine single column plate load test began in the presence of the Executive Engineer, Assistant Executive Engineer and Junior Engineer, UEED, with Dr. Majid of NIT Srinagar. The office group does not say which single test this is, and no readings were posted.',
   'Enter the signed test sheet against RSLT-1 or RSLT-2.',
   '30/10/2026, 16:41 - Suhaib Ubaid: IMG-20261030-WA0027.jpg (file attached)
Routine single load test ( PLT)  started in presence of Exen , AEE,JE UEED along with Dr Majid NIT .')
) AS e (id, occurred_at, title, detail, follow_up, source_text)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
CROSS JOIN marker
ON CONFLICT (id) DO NOTHING;

UPDATE vsc_load_tests
SET result_note = 'In the scope (2 single tests) but nowhere in Keller''s group. The office group records routine single load tests starting on 24 Oct (JE UEED present) and on 30 Oct (Executive Engineer, AEE and JE UEED, with Dr. Majid of NIT Srinagar), both after RSLT-1''s sheet of 22 Oct; it does not say which is this test, and no readings were posted.',
    updated_at = now()
WHERE id = '05c00000-0000-4000-8004-000000000004'::uuid
  AND status = 'not_recorded' AND started_at IS NULL AND completed_on IS NULL
  AND result_note = 'In the scope (2 single tests) but nowhere in the group: no date, no readings.';
