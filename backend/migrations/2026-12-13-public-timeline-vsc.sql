-- The vibro stone column work on the public Construction Timeline (/site/timeline),
-- from the KIPL-Keller VSC coordination record: production start, the group
-- load tests, the halfway mark, the safety programme, the last basin and
-- completion. Only what is fit to publish: no disputes, no commercial claims,
-- and no load-test readings that are not countersigned.
--
-- Photos are served from the website itself (frontend/public/site/media),
-- resized and stripped of camera and location data.
--
-- Added once, ever: the seed writes its name to seed_markers in the same
-- statement, and only adds the entries when that marker is new. So an entry a
-- manager edits, unpublishes or deletes under Project Updates stays that way
-- across restarts. An entry already on Dal Lake's timeline with the same date
-- and title is not added. Does nothing (and leaves no marker) unless the Dal
-- Lake project exists.
CREATE TABLE IF NOT EXISTS seed_markers (
  name varchar(120) PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);

WITH marker AS (
  INSERT INTO seed_markers (name)
  SELECT 'public-timeline-vsc-2026-12' FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
  ON CONFLICT (name) DO NOTHING
  RETURNING name
)
INSERT INTO project_updates (id, project_id, date, category, title, description, photos, videos, is_published, created_by, created_by_id, created_at, updated_at)
SELECT u.id, p.id::text, u.date, u.category, u.title, u.description, u.photos, '[]'::jsonb, true, 'VSC coordination record', NULL, u.at, u.at
FROM (VALUES
  ('05c00000-0000-4000-8006-000000000001'::uuid, '2026-08-19'::date, 'milestone', 'Vibro Stone Column Production Begins Under the SBR Basins', 'Production of vibro stone columns (VSC), the ground improvement beneath the sequencing batch reactor (SBR) basins of the 38.5 MLD STP at Gupt Ganga, Ishber, began today. The work is executed for KIPL by specialist subcontractor Keller Ground Engineering India Pvt. Ltd. by the wet top-feed method.

The first production column (No. 897) went into Basin 2, and work runs in day and night shifts: 38 columns were completed in the first 24 hours. The design calls for 1,818 columns of 900 mm diameter, about 6.1 m deep below the cut-off level, roughly 11,090 linear metres of stone columns to stiffen the soft ground before the basins are built.', '[{"url": "https://kiplstpsrinagar.com/site/media/vsc-2026-08-19-first-night-shift.webp", "key": "site/media/vsc-2026-08-19-first-night-shift.webp", "caption": "Night shift on the first day of production"}]'::jsonb, '2026-08-19 12:00:00+05:30'::timestamptz),
  ('05c00000-0000-4000-8006-000000000002'::uuid, '2026-09-15'::date, 'civil', 'First Routine Group Plate Load Test on the Stone Columns', 'The first routine group plate load test on completed stone columns began at noon in the presence of UEED and KIPL representatives. The test pit was excavated and its granular blanket laid and compacted on 12 September.

Load was applied in stages up to 110% of the design load, about 226 tonnes on the column group, with settlement recorded at every stage. The Department required this test''s report before work could begin on the next basin.', '[{"url": "https://kiplstpsrinagar.com/site/media/vsc-2026-09-15-group-load-test.webp", "key": "site/media/vsc-2026-09-15-group-load-test.webp", "caption": "Group plate load test under way, watched by UEED and KIPL representatives"}]'::jsonb, '2026-09-15 12:00:00+05:30'::timestamptz),
  ('05c00000-0000-4000-8006-000000000003'::uuid, '2026-09-18'::date, 'milestone', 'Halfway Mark: 908 of 1,818 Stone Columns Installed', 'With the day shift on 18 September, 908 of the 1,818 vibro stone columns were complete, passing the halfway mark a month after production began on 19 August.', '[]'::jsonb, '2026-09-18 12:00:00+05:30'::timestamptz),
  ('05c00000-0000-4000-8006-000000000004'::uuid, '2026-09-25'::date, 'safety', 'Joint KIPL–Keller Safety Motivational Programme', 'KIPL and Keller Ground Engineering held a safety motivational programme at site for the crews working on the vibro stone columns, under the theme "Think safe, work safe, go home safe". Workers were recognised for safe working, and both teams recommitted to the site''s safety standards.', '[{"url": "https://kiplstpsrinagar.com/site/media/vsc-2026-09-25-safety-programme.webp", "key": "site/media/vsc-2026-09-25-safety-programme.webp", "caption": "Safety motivational programme at the STP site"}]'::jsonb, '2026-09-25 12:00:00+05:30'::timestamptz),
  ('05c00000-0000-4000-8006-000000000005'::uuid, '2026-10-04'::date, 'milestone', 'Stone Columns Begin in Basin 1, the Last Basin Area', 'Vibro stone column work moved to Basin 1, the last of the SBR basin areas to be treated. The 1,332 columns beneath the other basins were already complete; Basin 1 needs 486 more.', '[{"url": "https://kiplstpsrinagar.com/site/media/vsc-2026-10-04-basin-1.webp", "key": "site/media/vsc-2026-10-04-basin-1.webp", "caption": "The vibroprobe at the first column in Basin 1"}]'::jsonb, '2026-10-04 12:00:00+05:30'::timestamptz),
  ('05c00000-0000-4000-8006-000000000006'::uuid, '2026-10-05'::date, 'civil', 'Second Routine Group Plate Load Test', 'The second routine group plate load test began on 5 October, at a test point confirmed by UEED on 21 September. With it, both routine group load tests for the ground improvement were complete by 8 October.', '[]'::jsonb, '2026-10-05 12:00:00+05:30'::timestamptz),
  ('05c00000-0000-4000-8006-000000000007'::uuid, '2026-10-19'::date, 'milestone', 'Ground Improvement Complete: All 1,818 Vibro Stone Columns Installed', 'Ground improvement beneath the SBR basins is complete. By 19 October, two months after production began, Keller Ground Engineering, working for KIPL, had installed all 1,818 vibro stone columns: about 11,090 linear metres of 900 mm stone columns by design.

Working day and night shifts, the crews averaged about 35 columns a working day, with the night shift producing more than half of the reported output. The KIPL and Keller teams marked the milestone together at site.', '[{"url": "https://kiplstpsrinagar.com/site/media/vsc-2026-10-19-completed.webp", "key": "site/media/vsc-2026-10-19-completed.webp", "caption": "KIPL and Keller teams mark the completion of the stone columns"}]'::jsonb, '2026-10-19 12:00:00+05:30'::timestamptz)
) AS u (id, date, category, title, description, photos, at)
CROSS JOIN (SELECT id FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96') p
CROSS JOIN marker
WHERE NOT EXISTS (
  SELECT 1 FROM project_updates x
  WHERE x.date = u.date AND lower(x.title) = lower(u.title)
    -- Dal Lake's own timeline: its project, or the older posts saved without one.
    AND (x.project_id = p.id::text OR x.project_id IS NULL)
)
ON CONFLICT (id) DO NOTHING;
