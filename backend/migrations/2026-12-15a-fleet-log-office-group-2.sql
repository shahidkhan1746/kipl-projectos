-- The Fleet logbook from the second office group ("KIPL 38.5 MLD STP
-- Srinagar"), 3 August to 10 December 2026: the Komatsu PC210's daily start
-- and stop readings as the operator posted them, during the stone column and
-- pile works. Continues 2026-12-14a, which ends at 7215.8 h on 1 August.
--
--   107 days, 7215.8 to 7892.4 h (640.9 h logged), and 200 L of diesel filled
--   on 11 Nov while the operator was on leave.
--
-- Typos are corrected from the meter photos (19 Oct 7586.4, 2 Dec 7821.0) and
-- the operator's own correction on 28 Nov is used. Three stretches were never
-- posted and are not invented: 30 Sep - 1 Oct (8.0 h), 20 - 22 Oct (7.8 h) and
-- 5 - 12 Nov (19.9 h, Diwali leave); each next entry says so.
--
-- Diesel: as logbook diesel only before the site fuel register's first entry
-- (20 Nov 2026), the same rule the app uses when it posts logbook diesel to the
-- register. From then on the register already holds it, so the entry carries
-- the litres in its remarks only, never twice.
--
-- Added once, ever (seed_markers). A day the logbook already has for the PC210
-- (by any of its site names, with no reading or one in its range), or an entry
-- with the same closing reading, is not added. Does nothing unless the Dal Lake
-- project exists.
CREATE TABLE IF NOT EXISTS seed_markers (
  name varchar(120) PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);

WITH marker AS (
  INSERT INTO seed_markers (name)
  SELECT 'fleet-log-office-group-2-2026-12' FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
  ON CONFLICT (name) DO NOTHING
  RETURNING name
),
register AS (
  SELECT min(e.date) AS first_date FROM fuel_entries e
  WHERE e.project_id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96' AND e.voided_at IS NULL
)
INSERT INTO fleet_logs (id, project_id, log_type, date, machine_id, machine_type, operator, hour_start, hour_close, hours_worked,
                        fuel_litres, remarks, reported_by, reported_via, breakdown, created_at, updated_at)
SELECT v.id, p.id::text, 'plant', v.date, 'PC210', 'Excavator', v.operator, v.hour_start::numeric, v.hour_close::numeric, v.hours::numeric,
       CASE WHEN r.first_date IS NULL OR v.date < r.first_date THEN v.fuel::numeric END,
       CASE WHEN v.fuel IS NOT NULL AND r.first_date IS NOT NULL AND v.date >= r.first_date
            THEN v.remarks || ' Not entered as logbook diesel: the site fuel register holds the diesel from ' || to_char(r.first_date, 'FMDD Mon YYYY') || '.'
            ELSE v.remarks END,
       v.reported_by, 'whatsapp', false, v.at, v.at
FROM (VALUES
  ('0ff1ce00-0000-4000-8001-202608030101'::uuid, '2026-08-03'::date, 'Rinku', 7215.8, 7219.2, 3.4, NULL, 'First reading in the new group (KIPL 38.5 MLD STP Srinagar), continuing from 7215.8 on 1 Aug. Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-03 19:20:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608050101'::uuid, '2026-08-05'::date, 'Rinku', 7219.2, 7221.0, 1.8, 180.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 180 L.', 'Rinku Thakur', '2026-08-05 18:51:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608060101'::uuid, '2026-08-06'::date, 'Rinku', 7221.0, 7227.3, 6.3, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-06 20:53:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608070101'::uuid, '2026-08-07'::date, 'Rinku', 7227.3, 7232.5, 5.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-07 19:27:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608080101'::uuid, '2026-08-08'::date, 'Rinku', 7232.5, 7234.0, 1.5, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-08-08 18:40:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608100101'::uuid, '2026-08-10'::date, 'Rinku', 7234.0, 7236.6, 2.6, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-10 18:59:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608110101'::uuid, '2026-08-11'::date, 'Rinku', 7236.6, 7239.4, 2.8, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-11 21:23:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608120101'::uuid, '2026-08-12'::date, 'Rinku', 7239.4, 7242.3, 2.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-12 19:38:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608130101'::uuid, '2026-08-13'::date, 'Rinku', 7242.3, 7248.3, 6.0, 180.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 180 L.', 'Rinku Thakur', '2026-08-13 20:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608140101'::uuid, '2026-08-14'::date, 'Rinku', 7248.3, 7253.3, 5.0, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-14 19:31:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608160101'::uuid, '2026-08-16'::date, 'Rinku', 7253.3, 7255.7, 2.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-16 18:51:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608190101'::uuid, '2026-08-19'::date, 'Rinku', 7255.7, 7265.6, 9.9, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-08-19 19:41:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608200101'::uuid, '2026-08-20'::date, 'Rinku', 7265.6, 7271.5, 5.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-20 20:29:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608210101'::uuid, '2026-08-21'::date, 'Rinku', 7271.5, 7278.1, 6.6, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-21 20:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608220101'::uuid, '2026-08-22'::date, 'Rinku', 7278.1, 7279.4, 1.3, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-08-22 20:12:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608230101'::uuid, '2026-08-23'::date, 'Rinku', 7279.4, 7281.3, 1.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-23 19:49:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608240101'::uuid, '2026-08-24'::date, 'Rinku', 7281.3, 7285.0, 3.7, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-24 20:08:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608250101'::uuid, '2026-08-25'::date, 'Rinku', 7285.0, 7290.4, 5.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-25 21:33:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608260101'::uuid, '2026-08-26'::date, 'Rinku', 7290.4, 7293.8, 3.4, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-08-26 20:30:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608270101'::uuid, '2026-08-27'::date, 'Rinku', 7293.8, 7296.3, 2.5, NULL, 'The operator asked the Project Manager for urgent maintenance spares that morning: 4 track carrier rollers, a bucket bush, an arm bush, a stick bush and 8 grease nipples. Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-27 20:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608280101'::uuid, '2026-08-28'::date, 'Rinku', 7296.3, 7302.4, 6.1, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-28 20:11:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608290101'::uuid, '2026-08-29'::date, 'Rinku', 7302.4, 7308.8, 6.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-29 23:25:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608300101'::uuid, '2026-08-30'::date, 'Rinku', 7308.8, 7312.9, 4.1, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-08-30 19:54:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202608310101'::uuid, '2026-08-31'::date, 'Rinku', 7312.9, 7319.3, 6.4, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-08-31 20:48:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609010101'::uuid, '2026-09-01'::date, 'Rinku', 7319.3, 7326.3, 7.0, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-01 20:36:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609020101'::uuid, '2026-09-02'::date, 'Rinku', 7326.3, 7334.5, 8.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-02 20:29:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609030101'::uuid, '2026-09-03'::date, 'Rinku', 7334.5, 7337.2, 2.7, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-03 19:48:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609040101'::uuid, '2026-09-04'::date, 'Rinku', 7337.2, 7343.1, 5.9, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-04 20:14:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609050101'::uuid, '2026-09-05'::date, 'Rinku', 7343.1, 7349.8, 6.7, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-05 20:58:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609060101'::uuid, '2026-09-06'::date, 'Rinku', 7349.8, 7354.6, 4.8, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-06 19:03:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609070101'::uuid, '2026-09-07'::date, 'Rinku', 7354.6, 7361.0, 6.4, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-07 20:21:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609080101'::uuid, '2026-09-08'::date, 'Rinku', 7361.0, 7368.2, 7.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-08 21:49:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609090101'::uuid, '2026-09-09'::date, 'Rinku', 7368.2, 7373.3, 5.1, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-09 21:32:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609100101'::uuid, '2026-09-10'::date, 'Rinku', 7373.3, 7381.2, 7.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-10 20:37:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609110101'::uuid, '2026-09-11'::date, 'Rinku', 7381.2, 7390.4, 9.2, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-11 20:48:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609120101'::uuid, '2026-09-12'::date, 'Rinku', 7390.4, 7398.4, 8.0, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-12 20:51:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609130101'::uuid, '2026-09-13'::date, 'Rinku', 7398.4, 7404.6, 6.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-13 20:28:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609140101'::uuid, '2026-09-14'::date, 'Rinku', 7404.6, 7411.7, 7.1, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-14 21:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609150101'::uuid, '2026-09-15'::date, 'Rinku', 7411.7, 7419.3, 7.6, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-15 21:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609160101'::uuid, '2026-09-16'::date, 'Rinku', 7419.3, 7422.2, 2.9, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-16 20:17:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609180101'::uuid, '2026-09-18'::date, 'Rinku', 7422.2, 7427.3, 5.1, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-18 19:12:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609190101'::uuid, '2026-09-19'::date, 'Rinku', 7427.3, 7435.0, 7.7, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-19 20:24:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609200101'::uuid, '2026-09-20'::date, 'Rinku', 7435.0, 7444.3, 9.3, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-20 20:35:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609210101'::uuid, '2026-09-21'::date, 'Rinku', 7444.3, 7454.5, 10.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-21 20:17:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609250101'::uuid, '2026-09-25'::date, 'Rinku', 7454.5, 7460.5, 6.0, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-25 20:08:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609260101'::uuid, '2026-09-26'::date, 'Rinku', 7460.5, 7470.7, 10.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-26 23:04:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609270101'::uuid, '2026-09-27'::date, 'Rinku', 7470.7, 7478.6, 7.9, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-09-27 19:59:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609280101'::uuid, '2026-09-28'::date, 'Rinku', 7478.6, 7488.3, 9.7, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-09-28 21:37:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202609290101'::uuid, '2026-09-29'::date, 'Rinku', 7488.3, 7493.3, 5.0, 166.4, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 166.4 L.', 'Rinku Thakur', '2026-09-29 21:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610020101'::uuid, '2026-10-02'::date, 'Rinku', 7501.3, 7508.3, 7.0, NULL, 'No readings were posted on 30 Sep or 1 Oct: 8.0 hours (7493.3 to 7501.3) were not logged. Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-02 22:36:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610030101'::uuid, '2026-10-03'::date, 'Rinku', 7508.3, 7516.3, 8.0, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-10-03 21:32:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610040101'::uuid, '2026-10-04'::date, 'Rinku', 7516.3, 7520.6, 4.3, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-04 20:26:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610050101'::uuid, '2026-10-05'::date, 'Rinku', 7520.6, 7526.0, 5.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-05 20:04:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610060101'::uuid, '2026-10-06'::date, 'Rinku', 7526.0, 7531.3, 5.3, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-06 20:58:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610070101'::uuid, '2026-10-07'::date, 'Rinku', 7531.3, 7538.6, 7.3, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-10-07 20:57:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610080101'::uuid, '2026-10-08'::date, 'Rinku', 7538.6, 7542.5, 3.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-08 20:05:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610090101'::uuid, '2026-10-09'::date, 'Rinku', 7542.5, 7548.0, 5.5, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-09 20:35:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610100101'::uuid, '2026-10-10'::date, 'Rinku', 7548.0, 7551.8, 3.8, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-10 20:52:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610110101'::uuid, '2026-10-11'::date, 'Rinku', 7551.8, 7556.0, 4.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-11 20:15:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610120101'::uuid, '2026-10-12'::date, 'Rinku', 7556.0, 7561.5, 5.5, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-10-12 20:32:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610130101'::uuid, '2026-10-13'::date, 'Rinku', 7561.5, 7568.6, 7.1, NULL, 'Posted on 14 Oct with the next day''s reading; taken to be this day''s close (night photo, no post that day). Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-14 19:51:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610140101'::uuid, '2026-10-14'::date, 'Rinku', 7568.6, 7572.1, 3.5, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-14 19:52:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610150101'::uuid, '2026-10-15'::date, 'Rinku', 7572.1, 7575.6, 3.5, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-15 19:22:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610160101'::uuid, '2026-10-16'::date, 'Rinku', 7575.6, 7577.5, 1.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-16 19:50:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610170101'::uuid, '2026-10-17'::date, 'Rinku', 7577.5, 7584.3, 6.8, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-17 21:37:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610190101'::uuid, '2026-10-19'::date, 'Rinku', 7584.3, 7586.4, 2.1, 200.0, 'Posted as "75864"; the meter photo reads 7586.4. Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-10-19 19:46:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610230101'::uuid, '2026-10-23'::date, 'Rinku', 7594.2, 7598.2, 4.0, 200.0, 'No readings were posted from 20 to 22 Oct: 7.8 hours (7586.4 to 7594.2) were not logged. Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-10-23 19:42:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610240101'::uuid, '2026-10-24'::date, 'Rinku', 7598.2, 7601.2, 3.0, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-24 20:30:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610250101'::uuid, '2026-10-25'::date, 'Rinku', 7601.2, 7602.4, 1.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-25 20:13:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610260101'::uuid, '2026-10-26'::date, 'Rinku', 7602.4, 7608.8, 6.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-26 19:59:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610270101'::uuid, '2026-10-27'::date, 'Rinku', 7608.8, 7613.6, 4.8, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-27 20:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610280101'::uuid, '2026-10-28'::date, 'Rinku', 7613.6, 7621.4, 7.8, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-28 21:58:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610290101'::uuid, '2026-10-29'::date, 'Rinku', 7621.4, 7629.7, 8.3, 200.0, 'Diesel posted separately at 09:10. Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-10-29 21:41:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610300101'::uuid, '2026-10-30'::date, 'Rinku', 7629.7, 7636.2, 6.5, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-10-30 19:37:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202610310101'::uuid, '2026-10-31'::date, 'Rinku', 7636.2, 7638.9, 2.7, 200.0, 'Posted on 1 Nov with the next day''s reading; taken to be this day''s close (night photo, no post that day). Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-01 21:53:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611010101'::uuid, '2026-11-01'::date, 'Rinku', 7638.9, 7645.2, 6.3, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-01 21:54:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611020101'::uuid, '2026-11-02'::date, 'Rinku', 7645.2, 7652.7, 7.5, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-02 18:38:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611030101'::uuid, '2026-11-03'::date, 'Rinku', 7652.7, 7660.1, 7.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-03 19:26:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611040101'::uuid, '2026-11-04'::date, 'Rinku', 7660.1, 7666.2, 6.1, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-04 21:05:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611110501'::uuid, '2026-11-11'::date, NULL, NULL, NULL, NULL, 200.0, 'Diesel filled while the operator was on Diwali leave, as the site in-charge reported on 13 Nov ("procured and filled day before yesterday"). No meter reading was posted.', 'Zubair', '2026-11-13 18:22:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611130101'::uuid, '2026-11-13'::date, 'Rinku', 7686.1, 7688.2, 2.1, NULL, 'The operator was on Diwali leave from 5 to 12 Nov; the 19.9 hours run in that time (7666.2 to 7686.1) were not posted. Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-13 18:13:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611140101'::uuid, '2026-11-14'::date, 'Rinku', 7688.2, 7691.2, 3.0, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-14 19:35:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611150101'::uuid, '2026-11-15'::date, 'Rinku', 7691.2, 7694.4, 3.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-15 18:49:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611160101'::uuid, '2026-11-16'::date, 'Rinku', 7694.4, 7698.8, 4.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-16 18:36:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611170101'::uuid, '2026-11-17'::date, 'Rinku', 7698.8, 7699.6, 0.8, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-17 19:12:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611180101'::uuid, '2026-11-18'::date, 'Rinku', 7699.6, 7706.0, 6.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-18 19:18:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611190101'::uuid, '2026-11-19'::date, 'Rinku', 7706.0, 7712.9, 6.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-19 19:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611200101'::uuid, '2026-11-20'::date, 'Rinku', 7712.9, 7719.6, 6.7, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-20 19:42:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611210101'::uuid, '2026-11-21'::date, 'Rinku', 7719.6, 7727.0, 7.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-21 19:16:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611220101'::uuid, '2026-11-22'::date, 'Rinku', 7727.0, 7735.2, 8.2, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-22 19:53:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611230101'::uuid, '2026-11-23'::date, 'Rinku', 7735.2, 7743.1, 7.9, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-23 20:37:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611240101'::uuid, '2026-11-24'::date, 'Rinku', 7743.1, 7752.7, 9.6, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-24 20:14:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611250101'::uuid, '2026-11-25'::date, 'Rinku', 7752.7, 7761.1, 8.4, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-25 19:23:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611260101'::uuid, '2026-11-26'::date, 'Rinku', 7761.1, 7768.6, 7.5, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-26 19:16:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611270101'::uuid, '2026-11-27'::date, 'Rinku', 7768.6, 7777.3, 8.7, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-27 19:59:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611280101'::uuid, '2026-11-28'::date, 'Rinku', 7777.3, 7784.5, 7.2, 140.0, 'Stop first posted as 7784.3, corrected to 7784.5 a minute later. Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 140 L.', 'Rinku Thakur', '2026-11-28 19:57:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611290101'::uuid, '2026-11-29'::date, 'Rinku', 7784.5, 7792.8, 8.3, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-11-29 21:42:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202611300101'::uuid, '2026-11-30'::date, 'Rinku', 7792.8, 7800.8, 8.0, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-11-30 19:51:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612010101'::uuid, '2026-12-01'::date, 'Rinku', 7800.8, 7809.6, 8.8, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-12-01 20:20:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612020101'::uuid, '2026-12-02'::date, 'Rinku', 7809.6, 7821.0, 11.4, 100.0, 'Posted as 7721.0; the meter photo reads 7821.0. Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 100 L.', 'Rinku Thakur', '2026-12-02 21:00:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612030101'::uuid, '2026-12-03'::date, 'Rinku', 7821.0, 7831.5, 10.5, 200.0, 'Start posted as 7721.0, the previous evening''s 7821.0 mistyped. Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-12-03 20:29:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612040101'::uuid, '2026-12-04'::date, 'Rinku', 7831.5, 7839.3, 7.8, 100.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 100 L.', 'Rinku Thakur', '2026-12-04 19:59:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612050101'::uuid, '2026-12-05'::date, 'Rinku', 7839.3, 7848.9, 9.6, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-12-05 20:25:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612060101'::uuid, '2026-12-06'::date, 'Rinku', 7848.9, 7857.1, 8.2, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-12-06 20:31:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612070101'::uuid, '2026-12-07'::date, 'Rinku', 7857.1, 7865.4, 8.3, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-12-07 21:03:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612080101'::uuid, '2026-12-08'::date, 'Rinku', 7865.4, 7875.4, 10.0, 150.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 150 L.', 'Rinku Thakur', '2026-12-08 19:58:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612090101'::uuid, '2026-12-09'::date, 'Rinku', 7875.4, 7883.4, 8.0, 200.0, 'Start and stop readings posted by the operator in the office group, with a meter photo. Diesel filled: 200 L.', 'Rinku Thakur', '2026-12-09 20:10:00+05:30'::timestamptz),
  ('0ff1ce00-0000-4000-8001-202612100101'::uuid, '2026-12-10'::date, 'Rinku', 7883.4, 7892.4, 9.0, NULL, 'Start and stop readings posted by the operator in the office group, with a meter photo.', 'Rinku Thakur', '2026-12-10 20:01:00+05:30'::timestamptz)
) AS v (id, date, operator, hour_start, hour_close, hours, fuel, remarks, reported_by, at)
CROSS JOIN (SELECT id FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96') p
CROSS JOIN marker
CROSS JOIN register r
WHERE NOT EXISTS (
  SELECT 1 FROM fleet_logs f
  WHERE f.project_id = p.id::text
    AND f.log_type = 'plant'
    AND (f.date = v.date OR f.hour_close = v.hour_close::numeric)
    -- KIPL's PC210 by any of its site names, but "Poclain" is any excavator and a
    -- "Sany Poclain" is the hired one, so another machine's meter (outside the
    -- PC210's 7,200-7,950 h over this period) does not count as the PC210
    AND regexp_replace(lower(coalesce(f.machine_id, '') || coalesce(f.machine_type, '')), '[^a-z0-9]', '', 'g') ~ '(pc210|poclain|poklain|poklen|pocklin|komatsu)'
    AND regexp_replace(lower(coalesce(f.machine_id, '')), '[^a-z0-9]', '', 'g') !~ 'sany'
    AND (f.hour_close IS NULL OR f.hour_close BETWEEN 7200 AND 7950)
)
ON CONFLICT (id) DO NOTHING;
