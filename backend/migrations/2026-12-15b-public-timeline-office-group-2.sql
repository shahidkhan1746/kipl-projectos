-- More of the public Construction Timeline (/site/timeline) from the second
-- office group ("KIPL 38.5 MLD STP Srinagar"), August - October 2026: the
-- plantation drive, the access road for the stone columns, pile setting-out,
-- the Managing Director's review and the routine single column load tests.
-- 6 entries, 8 photos (frontend/public/site/media/og-*). Events already on the
-- timeline are not repeated; nothing commercial, no machine logs.
--
-- Added once, ever (seed_markers); an entry already on Dal Lake's timeline with
-- the same date and title is not added. Does nothing unless the Dal Lake
-- project exists.
CREATE TABLE IF NOT EXISTS seed_markers (
  name varchar(120) PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);

WITH marker AS (
  INSERT INTO seed_markers (name)
  SELECT 'public-timeline-office-group-2-2026-12' FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
  ON CONFLICT (name) DO NOTHING
  RETURNING name
)
INSERT INTO project_updates (id, project_id, date, category, title, description, photos, videos, is_published, created_by, created_by_id, created_at, updated_at)
SELECT u.id, p.id::text, u.date, u.category, u.title, u.description, u.photos, '[]'::jsonb, true, 'Office group record', NULL, u.at, u.at
FROM (VALUES
  ('0ff1ce00-0000-4000-8002-000000000101'::uuid, '2026-08-10'::date, 'general', 'Plantation Drive at the STP Site with the Commissioner Secretary, H&UDD', 'A plantation drive was held at the 38.5 MLD STP, Gupt Ganga, Ishber, under the leadership of the Commissioner Secretary, Housing and Urban Development Department, J&K, and organised by Khilari Infrastructure Pvt. Ltd. as part of the project''s commitment to a greener site.

The drive was led by the Chief Engineer, UEED, with Executive Engineers, Assistant Executive Engineers, Assistant Engineers, Junior Engineers and supervisory staff, alongside the project team. Saplings were planted at designated places within the project premises.', '[{"url": "https://kiplstpsrinagar.com/site/media/og-2026-08-10-plantation.webp", "key": "site/media/og-2026-08-10-plantation.webp", "caption": "Planting a sapling at the STP site"}, {"url": "https://kiplstpsrinagar.com/site/media/og-2026-08-10-plantation-officials.webp", "key": "site/media/og-2026-08-10-plantation-officials.webp", "caption": "Officials at the plantation drive"}]'::jsonb, '2026-08-10 12:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8002-000000000102'::uuid, '2026-08-11'::date, 'civil', 'Access Road Upgraded and Aggregate Stocked for the Stone Column Works', 'To get the vibro stone column work started, the access road was rebuilt for heavy vehicles and equipment: khak-bajri (coarse granular material) was laid from 3 August, then graded metal for load-bearing capacity, with stone dust spread over the surface and graded and compacted with a vibratory roller.

By 11 August the approach road was ready and aggregate for the stone columns was being brought in and stockpiled at the designated area.', '[{"url": "https://kiplstpsrinagar.com/site/media/og-2026-08-11-access-road.webp", "key": "site/media/og-2026-08-11-access-road.webp", "caption": "Grading the upgraded access road"}]'::jsonb, '2026-08-11 12:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8002-000000000103'::uuid, '2026-08-11'::date, 'general', 'Refreshments for Students on the Eve of Independence Day', 'As asked by UEED, KIPL arranged refreshments for the students taking part in the Independence Day programme at both venues, under the supervision of KIPL''s Project Manager.', '[{"url": "https://kiplstpsrinagar.com/site/media/og-2026-08-11-independence-day.webp", "key": "site/media/og-2026-08-11-independence-day.webp", "caption": "Refreshments for the participating students"}]'::jsonb, '2026-08-11 12:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8002-000000000104'::uuid, '2026-08-20'::date, 'civil', 'Pile Locations Set Out for the Administration Building, Blower Room and Staff Quarters', 'Pile points for the allied structures, the Administration Building, Blower Room and Staff Quarters, were marked and set out on the ground as per the approved drawings and coordinates, ahead of the cast-in-situ piling.', '[{"url": "https://kiplstpsrinagar.com/site/media/og-2026-08-20-pile-setting-out.webp", "key": "site/media/og-2026-08-20-pile-setting-out.webp", "caption": "Setting out pile points with the total station"}]'::jsonb, '2026-08-20 12:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8002-000000000105'::uuid, '2026-08-26'::date, 'general', 'Managing Director Reviews the Stone Column and Pile Works', 'KIPL''s Managing Director visited the site and reviewed Keller''s vibro stone column work, including the approval to proceed and the finalisation of the cut-off level, and the cast-in-situ pile works being carried out by LF Construction. He also reviewed the overall site layout and orientation with the Project Manager for further planning.', '[{"url": "https://kiplstpsrinagar.com/site/media/og-2026-08-26-md-visit.webp", "key": "site/media/og-2026-08-26-md-visit.webp", "caption": "The Managing Director reviewing the works"}]'::jsonb, '2026-08-26 12:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8002-000000000106'::uuid, '2026-10-24'::date, 'civil', 'Routine Single Column Load Tests on the Stone Columns', 'A routine single column plate load test on the stone columns began on 24 October in the presence of the Junior Engineer, UEED. Another began on 30 October in the presence of the Executive Engineer, Assistant Executive Engineer and Junior Engineer, UEED, with Dr. Majid of NIT Srinagar.', '[{"url": "https://kiplstpsrinagar.com/site/media/og-2026-10-24-single-load-test.webp", "key": "site/media/og-2026-10-24-single-load-test.webp", "caption": "Routine single column load test with UEED and NIT Srinagar"}, {"url": "https://kiplstpsrinagar.com/site/media/og-2026-10-24-single-load-test-start.webp", "key": "site/media/og-2026-10-24-single-load-test-start.webp", "caption": "Start of the routine single column load test"}]'::jsonb, '2026-10-24 12:00:00+05:30'::timestamptz)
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
