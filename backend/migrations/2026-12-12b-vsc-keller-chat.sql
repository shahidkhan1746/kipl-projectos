-- The Keller vibro stone column (VSC) work at the Dal Lake STP, loaded once from
-- the "KIPL - KELLER / VSC COORDINATION" WhatsApp group (3 Aug - 5 Dec 2026),
-- the column coordinate sheet Keller shared on 6 Aug, and the trial-column
-- daily report (No. 1.1, 10 Jul 2026).
--
-- What is here, and how sure it is:
--   * All 1,818 columns with their coordinates. A column's date is the date of
--     the daily report that first names it; 263 are never named, so they have
--     no date. Typos in the reports are read as noted on each day's row.
--   * The 7 trial columns, measured (depth, length, stone) from Keller's sheet.
--   * One row per daily report (47) and per "no VSC work" notice (2), with
--     the report's own words kept as the source. Days with no report are not
--     invented: the register works them out from the running totals.
--   * The four load tests in the scope, with what the group recorded of each.
--   * KIPL's instructions to Keller, Keller's notices, visits and milestones.
--
-- Metres in the daily reports are columns x 6.1 m, not measurements; each
-- column's measured length comes from Keller's signed daily sheets, entered
-- later on the register.
--
-- Runs on every boot and is a no-op after the first: every row has a fixed id
-- and is only added if absent, so what is corrected in the app stays. Does
-- nothing unless the Dal Lake project exists.

INSERT INTO vsc_works (id, project_id, name, contractor, scope_columns, scope_metres, nominal_length_m, diameter_mm, cut_off_level,
  method, bucket_m3, scope_group_tests, scope_single_tests, trials_on, started_on, completed_on, completion_note, notes)
SELECT '05c00000-0000-4000-8000-000000000001'::uuid, p.id::text, 'Ground improvement by vibro stone columns, SBR basin area', 'Keller Ground Engineering India Pvt. Ltd.',
  1818, 11090.00, 6.10, 900, 1583.100, 'Wet top feed', 1.393, 2, 2, '2026-07-10', '2026-08-19', '2026-10-19',
  'Announced complete by Keller on 19 Oct 2026. The last daily report (17 Oct) stood at 1,797 columns; the last 21 were never reported.',
  'Loaded from the KIPL–Keller VSC coordination WhatsApp group and the coordinate sheet Keller shared on 6 Aug 2026.'
FROM (SELECT id FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96') p
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_columns (id, work_id, project_id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
SELECT c.id, w.id, w.project_id, c.label, c.column_no, c.is_trial, c.easting, c.northing, c.installed_on, c.date_source, c.date_note, c.depth_egl_m, c.length_m, c.stone_buckets, c.stone_m3, c.sheet_ref
FROM (VALUES
  ('05c00000-0000-4000-8001-000000000001'::uuid, '1', 1, false, 488274.1903, 3777478.7196, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000002'::uuid, '2', 2, false, 488278.4350, 3777479.9403, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000003'::uuid, '3', 3, false, 488282.6797, 3777481.1610, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000004'::uuid, '4', 4, false, 488286.9244, 3777482.3817, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000005'::uuid, '5', 5, false, 488291.1691, 3777483.6023, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000006'::uuid, '6', 6, false, 488295.4138, 3777484.8230, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000007'::uuid, '7', 7, false, 488299.6585, 3777486.0437, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000008'::uuid, '8', 8, false, 488303.9032, 3777487.2643, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000009'::uuid, '9', 9, false, 488308.1479, 3777488.4850, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000010'::uuid, '10', 10, false, 488312.3926, 3777489.7057, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000011'::uuid, '11', 11, false, 488316.6373, 3777490.9263, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000012'::uuid, '12', 12, false, 488320.8820, 3777492.1470, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000013'::uuid, '13', 13, false, 488325.1267, 3777493.3677, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000014'::uuid, '14', 14, false, 488329.3714, 3777494.5883, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000015'::uuid, '15', 15, false, 488333.6161, 3777495.8090, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000016'::uuid, '16', 16, false, 488337.8608, 3777497.0297, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000017'::uuid, '17', 17, false, 488342.1055, 3777498.2503, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000018'::uuid, '18', 18, false, 488346.3502, 3777499.4710, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000019'::uuid, '19', 19, false, 488276.6651, 3777478.1046, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000020'::uuid, '20', 20, false, 488280.9098, 3777479.3253, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000021'::uuid, '21', 21, false, 488285.1544, 3777480.5460, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000022'::uuid, '22', 22, false, 488289.3991, 3777481.7666, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000023'::uuid, '23', 23, false, 488293.6438, 3777482.9873, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000024'::uuid, '24', 24, false, 488297.8885, 3777484.2080, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000025'::uuid, '25', 25, false, 488302.1332, 3777485.4287, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000026'::uuid, '26', 26, false, 488306.3779, 3777486.6493, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000027'::uuid, '27', 27, false, 488310.6226, 3777487.8700, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000028'::uuid, '28', 28, false, 488314.8673, 3777489.0907, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000029'::uuid, '29', 29, false, 488319.1120, 3777490.3113, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000030'::uuid, '30', 30, false, 488323.3567, 3777491.5320, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000031'::uuid, '31', 31, false, 488327.6014, 3777492.7527, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000032'::uuid, '32', 32, false, 488331.8461, 3777493.9733, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000033'::uuid, '33', 33, false, 488336.0908, 3777495.1940, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000034'::uuid, '34', 34, false, 488340.3355, 3777496.4147, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000035'::uuid, '35', 35, false, 488344.5802, 3777497.6353, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000036'::uuid, '36', 36, false, 488348.8249, 3777498.8560, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000037'::uuid, '37', 37, false, 488274.8951, 3777476.2690, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000038'::uuid, '38', 38, false, 488279.1398, 3777477.4896, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000039'::uuid, '39', 39, false, 488283.3845, 3777478.7103, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000040'::uuid, '40', 40, false, 488287.6292, 3777479.9310, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000041'::uuid, '41', 41, false, 488291.8739, 3777481.1516, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000042'::uuid, '42', 42, false, 488296.1186, 3777482.3723, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000043'::uuid, '43', 43, false, 488300.3633, 3777483.5930, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000044'::uuid, '44', 44, false, 488304.6080, 3777484.8136, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000045'::uuid, '45', 45, false, 488308.8527, 3777486.0343, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000046'::uuid, '46', 46, false, 488313.0974, 3777487.2550, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000047'::uuid, '47', 47, false, 488317.3421, 3777488.4757, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000048'::uuid, '48', 48, false, 488321.5868, 3777489.6963, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000049'::uuid, '49', 49, false, 488325.8315, 3777490.9170, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000050'::uuid, '50', 50, false, 488330.0762, 3777492.1377, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000051'::uuid, '51', 51, false, 488334.3209, 3777493.3583, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000052'::uuid, '52', 52, false, 488338.5656, 3777494.5790, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000053'::uuid, '53', 53, false, 488342.8103, 3777495.7997, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000054'::uuid, '54', 54, false, 488347.0550, 3777497.0203, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000055'::uuid, '55', 55, false, 488277.3698, 3777475.6540, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000056'::uuid, '56', 56, false, 488281.6145, 3777476.8746, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000057'::uuid, '57', 57, false, 488285.8592, 3777478.0953, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000058'::uuid, '58', 58, false, 488290.1039, 3777479.3160, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000059'::uuid, '59', 59, false, 488294.3486, 3777480.5366, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000060'::uuid, '60', 60, false, 488298.5933, 3777481.7573, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000061'::uuid, '61', 61, false, 488302.8380, 3777482.9780, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000062'::uuid, '62', 62, false, 488307.0827, 3777484.1986, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000063'::uuid, '63', 63, false, 488311.3274, 3777485.4193, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000064'::uuid, '64', 64, false, 488315.5721, 3777486.6400, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000065'::uuid, '65', 65, false, 488319.8168, 3777487.8607, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000066'::uuid, '66', 66, false, 488324.0615, 3777489.0813, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000067'::uuid, '67', 67, false, 488328.3062, 3777490.3020, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000068'::uuid, '68', 68, false, 488332.5509, 3777491.5227, '2026-10-07'::date, 'daily_report', 'Also named on 2026-08-20, before Basin 1 was started; that entry is taken as a typo.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000069'::uuid, '69', 69, false, 488336.7956, 3777492.7433, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000070'::uuid, '70', 70, false, 488341.0403, 3777493.9640, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000071'::uuid, '71', 71, false, 488345.2850, 3777495.1847, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000072'::uuid, '72', 72, false, 488349.5297, 3777496.4053, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000073'::uuid, '73', 73, false, 488275.5998, 3777473.8183, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000074'::uuid, '74', 74, false, 488279.8445, 3777475.0390, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000075'::uuid, '75', 75, false, 488284.0892, 3777476.2596, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000076'::uuid, '76', 76, false, 488288.3339, 3777477.4803, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000077'::uuid, '77', 77, false, 488292.5786, 3777478.7010, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000078'::uuid, '78', 78, false, 488296.8233, 3777479.9216, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000079'::uuid, '79', 79, false, 488301.0680, 3777481.1423, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000080'::uuid, '80', 80, false, 488305.3127, 3777482.3630, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000081'::uuid, '81', 81, false, 488309.5574, 3777483.5836, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000082'::uuid, '82', 82, false, 488313.8021, 3777484.8043, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000083'::uuid, '83', 83, false, 488318.0468, 3777486.0250, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000084'::uuid, '84', 84, false, 488322.2915, 3777487.2456, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000085'::uuid, '85', 85, false, 488326.5362, 3777488.4663, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000086'::uuid, '86', 86, false, 488330.7809, 3777489.6870, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000087'::uuid, '87', 87, false, 488335.0256, 3777490.9077, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000088'::uuid, '88', 88, false, 488339.2703, 3777492.1283, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000089'::uuid, '89', 89, false, 488343.5150, 3777493.3490, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000090'::uuid, '90', 90, false, 488347.7597, 3777494.5697, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000091'::uuid, '91', 91, false, 488278.0746, 3777473.2033, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000092'::uuid, '92', 92, false, 488282.3193, 3777474.4240, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000093'::uuid, '93', 93, false, 488286.5640, 3777475.6446, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000094'::uuid, '94', 94, false, 488290.8087, 3777476.8653, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000095'::uuid, '95', 95, false, 488295.0534, 3777478.0860, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000096'::uuid, '96', 96, false, 488299.2981, 3777479.3066, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000097'::uuid, '97', 97, false, 488303.5428, 3777480.5273, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000098'::uuid, '98', 98, false, 488307.7874, 3777481.7480, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000099'::uuid, '99', 99, false, 488312.0321, 3777482.9686, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000100'::uuid, '100', 100, false, 488316.2768, 3777484.1893, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000101'::uuid, '101', 101, false, 488320.5215, 3777485.4100, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000102'::uuid, '102', 102, false, 488324.7662, 3777486.6306, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000103'::uuid, '103', 103, false, 488329.0109, 3777487.8513, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000104'::uuid, '104', 104, false, 488333.2556, 3777489.0720, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000105'::uuid, '105', 105, false, 488337.5003, 3777490.2926, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000106'::uuid, '106', 106, false, 488341.7450, 3777491.5133, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000107'::uuid, '107', 107, false, 488345.9897, 3777492.7340, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000108'::uuid, '108', 108, false, 488350.2344, 3777493.9547, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000109'::uuid, '109', 109, false, 488276.3046, 3777471.3676, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000110'::uuid, '110', 110, false, 488280.5493, 3777472.5883, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000111'::uuid, '111', 111, false, 488284.7940, 3777473.8089, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000112'::uuid, '112', 112, false, 488289.0387, 3777475.0296, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000113'::uuid, '113', 113, false, 488293.2834, 3777476.2503, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000114'::uuid, '114', 114, false, 488297.5281, 3777477.4710, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000115'::uuid, '115', 115, false, 488301.7728, 3777478.6916, '2026-10-12'::date, 'daily_report', 'Also named on 2026-08-29, before Basin 1 was started; that entry is taken as a typo.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000116'::uuid, '116', 116, false, 488306.0175, 3777479.9123, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000117'::uuid, '117', 117, false, 488310.2622, 3777481.1330, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000118'::uuid, '118', 118, false, 488314.5069, 3777482.3536, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000119'::uuid, '119', 119, false, 488318.7516, 3777483.5743, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000120'::uuid, '120', 120, false, 488322.9963, 3777484.7950, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000121'::uuid, '121', 121, false, 488327.2410, 3777486.0156, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000122'::uuid, '122', 122, false, 488331.4857, 3777487.2363, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000123'::uuid, '123', 123, false, 488335.7304, 3777488.4570, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000124'::uuid, '124', 124, false, 488339.9751, 3777489.6776, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000125'::uuid, '125', 125, false, 488344.2198, 3777490.8983, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000126'::uuid, '126', 126, false, 488348.4645, 3777492.1190, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000127'::uuid, '127', 127, false, 488278.7793, 3777470.7526, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000128'::uuid, '128', 128, false, 488283.0240, 3777471.9733, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000129'::uuid, '129', 129, false, 488287.2687, 3777473.1939, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000130'::uuid, '130', 130, false, 488291.5134, 3777474.4146, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000131'::uuid, '131', 131, false, 488295.7581, 3777475.6353, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000132'::uuid, '132', 132, false, 488300.0028, 3777476.8560, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000133'::uuid, '133', 133, false, 488304.2475, 3777478.0766, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000134'::uuid, '134', 134, false, 488308.4922, 3777479.2973, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000135'::uuid, '135', 135, false, 488312.7369, 3777480.5180, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000136'::uuid, '136', 136, false, 488316.9816, 3777481.7386, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000137'::uuid, '137', 137, false, 488321.2263, 3777482.9593, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000138'::uuid, '138', 138, false, 488325.4710, 3777484.1800, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000139'::uuid, '139', 139, false, 488329.7157, 3777485.4006, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000140'::uuid, '140', 140, false, 488333.9604, 3777486.6213, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000141'::uuid, '141', 141, false, 488338.2051, 3777487.8420, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000142'::uuid, '142', 142, false, 488342.4498, 3777489.0626, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000143'::uuid, '143', 143, false, 488346.6945, 3777490.2833, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000144'::uuid, '144', 144, false, 488350.9392, 3777491.5040, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000145'::uuid, '145', 145, false, 488277.0093, 3777468.9169, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000146'::uuid, '146', 146, false, 488281.2540, 3777470.1376, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000147'::uuid, '147', 147, false, 488285.4987, 3777471.3583, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000148'::uuid, '148', 148, false, 488289.7434, 3777472.5789, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000149'::uuid, '149', 149, false, 488293.9881, 3777473.7996, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000150'::uuid, '150', 150, false, 488298.2328, 3777475.0203, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000151'::uuid, '151', 151, false, 488302.4775, 3777476.2409, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000152'::uuid, '152', 152, false, 488306.7222, 3777477.4616, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000153'::uuid, '153', 153, false, 488310.9669, 3777478.6823, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000154'::uuid, '154', 154, false, 488315.2116, 3777479.9030, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000155'::uuid, '155', 155, false, 488319.4563, 3777481.1236, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000156'::uuid, '156', 156, false, 488323.7010, 3777482.3443, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000157'::uuid, '157', 157, false, 488327.9457, 3777483.5650, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000158'::uuid, '158', 158, false, 488332.1904, 3777484.7856, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000159'::uuid, '159', 159, false, 488336.4351, 3777486.0063, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000160'::uuid, '160', 160, false, 488340.6798, 3777487.2270, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000161'::uuid, '161', 161, false, 488344.9245, 3777488.4476, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000162'::uuid, '162', 162, false, 488349.1692, 3777489.6683, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000163'::uuid, '163', 163, false, 488279.4841, 3777468.3019, '2026-10-14'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000164'::uuid, '164', 164, false, 488283.7288, 3777469.5226, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000165'::uuid, '165', 165, false, 488287.9735, 3777470.7433, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000166'::uuid, '166', 166, false, 488292.2182, 3777471.9639, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000167'::uuid, '167', 167, false, 488296.4629, 3777473.1846, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000168'::uuid, '168', 168, false, 488300.7076, 3777474.4053, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000169'::uuid, '169', 169, false, 488304.9523, 3777475.6259, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000170'::uuid, '170', 170, false, 488309.1970, 3777476.8466, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000171'::uuid, '171', 171, false, 488313.4417, 3777478.0673, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000172'::uuid, '172', 172, false, 488317.6864, 3777479.2879, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000173'::uuid, '173', 173, false, 488321.9311, 3777480.5086, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000174'::uuid, '174', 174, false, 488326.1758, 3777481.7293, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000175'::uuid, '175', 175, false, 488330.4205, 3777482.9500, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000176'::uuid, '176', 176, false, 488334.6651, 3777484.1706, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000177'::uuid, '177', 177, false, 488338.9098, 3777485.3913, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000178'::uuid, '178', 178, false, 488343.1545, 3777486.6120, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000179'::uuid, '179', 179, false, 488347.3992, 3777487.8326, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000180'::uuid, '180', 180, false, 488351.6439, 3777489.0533, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000181'::uuid, '181', 181, false, 488277.7141, 3777466.4663, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000182'::uuid, '182', 182, false, 488281.9588, 3777467.6869, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000183'::uuid, '183', 183, false, 488286.2035, 3777468.9076, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000184'::uuid, '184', 184, false, 488290.4482, 3777470.1283, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000185'::uuid, '185', 185, false, 488294.6929, 3777471.3489, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000186'::uuid, '186', 186, false, 488298.9376, 3777472.5696, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000187'::uuid, '187', 187, false, 488303.1823, 3777473.7903, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000188'::uuid, '188', 188, false, 488307.4270, 3777475.0109, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000189'::uuid, '189', 189, false, 488311.6717, 3777476.2316, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000190'::uuid, '190', 190, false, 488315.9164, 3777477.4523, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000191'::uuid, '191', 191, false, 488320.1611, 3777478.6729, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000192'::uuid, '192', 192, false, 488324.4058, 3777479.8936, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000193'::uuid, '193', 193, false, 488328.6505, 3777481.1143, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000194'::uuid, '194', 194, false, 488332.8952, 3777482.3350, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000195'::uuid, '195', 195, false, 488337.1399, 3777483.5556, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000196'::uuid, '196', 196, false, 488341.3846, 3777484.7763, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000197'::uuid, '197', 197, false, 488345.6293, 3777485.9970, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000198'::uuid, '198', 198, false, 488349.8740, 3777487.2176, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000199'::uuid, '199', 199, false, 488280.1888, 3777465.8512, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000200'::uuid, '200', 200, false, 488284.4335, 3777467.0719, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000201'::uuid, '201', 201, false, 488288.6782, 3777468.2926, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000202'::uuid, '202', 202, false, 488292.9229, 3777469.5133, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000203'::uuid, '203', 203, false, 488297.1676, 3777470.7339, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000204'::uuid, '204', 204, false, 488301.4123, 3777471.9546, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000205'::uuid, '205', 205, false, 488305.6570, 3777473.1753, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000206'::uuid, '206', 206, false, 488309.9017, 3777474.3959, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000207'::uuid, '207', 207, false, 488314.1464, 3777475.6166, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000208'::uuid, '208', 208, false, 488318.3911, 3777476.8373, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000209'::uuid, '209', 209, false, 488322.6358, 3777478.0579, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000210'::uuid, '210', 210, false, 488326.8805, 3777479.2786, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000211'::uuid, '211', 211, false, 488331.1252, 3777480.4993, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000212'::uuid, '212', 212, false, 488335.3699, 3777481.7199, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000213'::uuid, '213', 213, false, 488339.6146, 3777482.9406, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000214'::uuid, '214', 214, false, 488343.8593, 3777484.1613, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000215'::uuid, '215', 215, false, 488348.1040, 3777485.3820, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000216'::uuid, '216', 216, false, 488352.3487, 3777486.6026, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000217'::uuid, '217', 217, false, 488278.4188, 3777464.0156, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000218'::uuid, '218', 218, false, 488282.6635, 3777465.2362, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000219'::uuid, '219', 219, false, 488286.9082, 3777466.4569, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000220'::uuid, '220', 220, false, 488291.1529, 3777467.6776, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000221'::uuid, '221', 221, false, 488295.3976, 3777468.8983, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000222'::uuid, '222', 222, false, 488299.6423, 3777470.1189, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000223'::uuid, '223', 223, false, 488303.8870, 3777471.3396, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000224'::uuid, '224', 224, false, 488308.1317, 3777472.5603, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000225'::uuid, '225', 225, false, 488312.3764, 3777473.7809, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000226'::uuid, '226', 226, false, 488316.6211, 3777475.0016, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000227'::uuid, '227', 227, false, 488320.8658, 3777476.2223, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000228'::uuid, '228', 228, false, 488325.1105, 3777477.4429, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000229'::uuid, '229', 229, false, 488329.3552, 3777478.6636, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000230'::uuid, '230', 230, false, 488333.5999, 3777479.8843, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000231'::uuid, '231', 231, false, 488337.8446, 3777481.1049, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000232'::uuid, '232', 232, false, 488342.0893, 3777482.3256, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000233'::uuid, '233', 233, false, 488346.3340, 3777483.5463, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000234'::uuid, '234', 234, false, 488350.5787, 3777484.7669, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000235'::uuid, '235', 235, false, 488280.8936, 3777463.4006, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000236'::uuid, '236', 236, false, 488285.1383, 3777464.6212, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000237'::uuid, '237', 237, false, 488289.3830, 3777465.8419, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000238'::uuid, '238', 238, false, 488293.6277, 3777467.0626, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000239'::uuid, '239', 239, false, 488297.8724, 3777468.2832, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000240'::uuid, '240', 240, false, 488302.1171, 3777469.5039, '2026-10-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000241'::uuid, '241', 241, false, 488306.3618, 3777470.7246, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000242'::uuid, '242', 242, false, 488310.6065, 3777471.9453, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000243'::uuid, '243', 243, false, 488314.8512, 3777473.1659, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000244'::uuid, '244', 244, false, 488319.0959, 3777474.3866, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000245'::uuid, '245', 245, false, 488323.3406, 3777475.6073, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000246'::uuid, '246', 246, false, 488327.5853, 3777476.8279, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000247'::uuid, '247', 247, false, 488331.8300, 3777478.0486, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000248'::uuid, '248', 248, false, 488336.0747, 3777479.2693, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000249'::uuid, '249', 249, false, 488340.3194, 3777480.4899, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000250'::uuid, '250', 250, false, 488344.5641, 3777481.7106, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000251'::uuid, '251', 251, false, 488348.8088, 3777482.9313, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000252'::uuid, '252', 252, false, 488353.0535, 3777484.1519, '2026-10-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000253'::uuid, '253', 253, false, 488279.1236, 3777461.5649, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000254'::uuid, '254', 254, false, 488283.3683, 3777462.7856, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000255'::uuid, '255', 255, false, 488287.6130, 3777464.0062, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000256'::uuid, '256', 256, false, 488291.8577, 3777465.2269, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000257'::uuid, '257', 257, false, 488296.1024, 3777466.4476, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000258'::uuid, '258', 258, false, 488300.3471, 3777467.6682, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000259'::uuid, '259', 259, false, 488304.5918, 3777468.8889, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000260'::uuid, '260', 260, false, 488308.8365, 3777470.1096, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000261'::uuid, '261', 261, false, 488313.0812, 3777471.3303, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000262'::uuid, '262', 262, false, 488317.3259, 3777472.5509, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000263'::uuid, '263', 263, false, 488321.5706, 3777473.7716, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000264'::uuid, '264', 264, false, 488325.8153, 3777474.9923, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000265'::uuid, '265', 265, false, 488330.0600, 3777476.2129, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000266'::uuid, '266', 266, false, 488334.3047, 3777477.4336, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000267'::uuid, '267', 267, false, 488338.5494, 3777478.6543, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000268'::uuid, '268', 268, false, 488342.7941, 3777479.8749, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000269'::uuid, '269', 269, false, 488347.0388, 3777481.0956, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000270'::uuid, '270', 270, false, 488351.2835, 3777482.3163, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000271'::uuid, '271', 271, false, 488281.5983, 3777460.9499, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000272'::uuid, '272', 272, false, 488285.8430, 3777462.1706, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000273'::uuid, '273', 273, false, 488290.0877, 3777463.3912, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000274'::uuid, '274', 274, false, 488294.3324, 3777464.6119, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000275'::uuid, '275', 275, false, 488298.5771, 3777465.8326, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000276'::uuid, '276', 276, false, 488302.8218, 3777467.0532, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000277'::uuid, '277', 277, false, 488307.0665, 3777468.2739, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000278'::uuid, '278', 278, false, 488311.3112, 3777469.4946, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000279'::uuid, '279', 279, false, 488315.5559, 3777470.7152, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000280'::uuid, '280', 280, false, 488319.8006, 3777471.9359, '2026-10-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000281'::uuid, '281', 281, false, 488324.0453, 3777473.1566, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000282'::uuid, '282', 282, false, 488328.2900, 3777474.3773, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000283'::uuid, '283', 283, false, 488332.5347, 3777475.5979, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000284'::uuid, '284', 284, false, 488336.7794, 3777476.8186, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000285'::uuid, '285', 285, false, 488341.0241, 3777478.0393, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000286'::uuid, '286', 286, false, 488345.2688, 3777479.2599, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000287'::uuid, '287', 287, false, 488349.5135, 3777480.4806, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000288'::uuid, '288', 288, false, 488353.7582, 3777481.7013, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000289'::uuid, '289', 289, false, 488279.8284, 3777459.1142, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000290'::uuid, '290', 290, false, 488284.0731, 3777460.3349, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000291'::uuid, '291', 291, false, 488288.3178, 3777461.5556, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000292'::uuid, '292', 292, false, 488292.5625, 3777462.7762, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000293'::uuid, '293', 293, false, 488296.8071, 3777463.9969, '2026-10-13'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000294'::uuid, '294', 294, false, 488301.0518, 3777465.2176, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000295'::uuid, '295', 295, false, 488305.2965, 3777466.4382, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000296'::uuid, '296', 296, false, 488309.5412, 3777467.6589, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000297'::uuid, '297', 297, false, 488313.7859, 3777468.8796, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000298'::uuid, '298', 298, false, 488318.0306, 3777470.1002, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000299'::uuid, '299', 299, false, 488322.2753, 3777471.3209, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000300'::uuid, '300', 300, false, 488326.5200, 3777472.5416, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000301'::uuid, '301', 301, false, 488330.7647, 3777473.7622, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000302'::uuid, '302', 302, false, 488335.0094, 3777474.9829, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000303'::uuid, '303', 303, false, 488339.2541, 3777476.2036, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000304'::uuid, '304', 304, false, 488343.4988, 3777477.4243, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000305'::uuid, '305', 305, false, 488347.7435, 3777478.6449, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000306'::uuid, '306', 306, false, 488351.9882, 3777479.8656, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000307'::uuid, '307', 307, false, 488282.3031, 3777458.4992, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000308'::uuid, '308', 308, false, 488286.5478, 3777459.7199, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000309'::uuid, '309', 309, false, 488290.7925, 3777460.9406, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000310'::uuid, '310', 310, false, 488295.0372, 3777462.1612, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000311'::uuid, '311', 311, false, 488299.2819, 3777463.3819, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000312'::uuid, '312', 312, false, 488303.5266, 3777464.6026, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000313'::uuid, '313', 313, false, 488307.7713, 3777465.8232, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000314'::uuid, '314', 314, false, 488312.0160, 3777467.0439, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000315'::uuid, '315', 315, false, 488316.2607, 3777468.2646, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000316'::uuid, '316', 316, false, 488320.5054, 3777469.4852, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000317'::uuid, '317', 317, false, 488324.7501, 3777470.7059, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000318'::uuid, '318', 318, false, 488328.9948, 3777471.9266, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000319'::uuid, '319', 319, false, 488333.2395, 3777473.1472, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000320'::uuid, '320', 320, false, 488337.4842, 3777474.3679, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000321'::uuid, '321', 321, false, 488341.7289, 3777475.5886, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000322'::uuid, '322', 322, false, 488345.9736, 3777476.8093, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000323'::uuid, '323', 323, false, 488350.2183, 3777478.0299, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000324'::uuid, '324', 324, false, 488354.4630, 3777479.2506, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000325'::uuid, '325', 325, false, 488280.5331, 3777456.6635, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000326'::uuid, '326', 326, false, 488284.7778, 3777457.8842, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000327'::uuid, '327', 327, false, 488289.0225, 3777459.1049, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000328'::uuid, '328', 328, false, 488293.2672, 3777460.3255, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000329'::uuid, '329', 329, false, 488297.5119, 3777461.5462, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000330'::uuid, '330', 330, false, 488301.7566, 3777462.7669, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000331'::uuid, '331', 331, false, 488306.0013, 3777463.9876, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000332'::uuid, '332', 332, false, 488310.2460, 3777465.2082, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000333'::uuid, '333', 333, false, 488314.4907, 3777466.4289, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000334'::uuid, '334', 334, false, 488318.7354, 3777467.6496, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000335'::uuid, '335', 335, false, 488322.9801, 3777468.8702, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000336'::uuid, '336', 336, false, 488327.2248, 3777470.0909, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000337'::uuid, '337', 337, false, 488331.4695, 3777471.3116, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000338'::uuid, '338', 338, false, 488335.7142, 3777472.5322, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000339'::uuid, '339', 339, false, 488339.9589, 3777473.7529, '2026-10-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000340'::uuid, '340', 340, false, 488344.2036, 3777474.9736, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000341'::uuid, '341', 341, false, 488348.4483, 3777476.1942, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000342'::uuid, '342', 342, false, 488352.6930, 3777477.4149, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000343'::uuid, '343', 343, false, 488283.0078, 3777456.0485, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000344'::uuid, '344', 344, false, 488287.2525, 3777457.2692, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000345'::uuid, '345', 345, false, 488291.4972, 3777458.4899, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000346'::uuid, '346', 346, false, 488295.7419, 3777459.7105, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000347'::uuid, '347', 347, false, 488299.9866, 3777460.9312, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000348'::uuid, '348', 348, false, 488304.2313, 3777462.1519, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000349'::uuid, '349', 349, false, 488308.4760, 3777463.3726, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000350'::uuid, '350', 350, false, 488312.7207, 3777464.5932, '2026-10-08'::date, 'daily_report', 'Named again on 2026-10-10; the first report (2026-10-08) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000351'::uuid, '351', 351, false, 488316.9654, 3777465.8139, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000352'::uuid, '352', 352, false, 488321.2101, 3777467.0346, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000353'::uuid, '353', 353, false, 488325.4548, 3777468.2552, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000354'::uuid, '354', 354, false, 488329.6995, 3777469.4759, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000355'::uuid, '355', 355, false, 488333.9442, 3777470.6966, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000356'::uuid, '356', 356, false, 488338.1889, 3777471.9172, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000357'::uuid, '357', 357, false, 488342.4336, 3777473.1379, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000358'::uuid, '358', 358, false, 488346.6783, 3777474.3586, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000359'::uuid, '359', 359, false, 488350.9230, 3777475.5792, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000360'::uuid, '360', 360, false, 488355.1677, 3777476.7999, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000361'::uuid, '361', 361, false, 488281.2379, 3777454.2129, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000362'::uuid, '362', 362, false, 488285.4826, 3777455.4335, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000363'::uuid, '363', 363, false, 488289.7273, 3777456.6542, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000364'::uuid, '364', 364, false, 488293.9720, 3777457.8749, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000365'::uuid, '365', 365, false, 488298.2167, 3777459.0955, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000366'::uuid, '366', 366, false, 488302.4614, 3777460.3162, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000367'::uuid, '367', 367, false, 488306.7061, 3777461.5369, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000368'::uuid, '368', 368, false, 488310.9508, 3777462.7575, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000369'::uuid, '369', 369, false, 488315.1955, 3777463.9782, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000370'::uuid, '370', 370, false, 488319.4401, 3777465.1989, '2026-10-10'::date, 'daily_report', 'Named again on 2026-10-13; the first report (2026-10-10) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000371'::uuid, '371', 371, false, 488323.6848, 3777466.4196, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000372'::uuid, '372', 372, false, 488327.9295, 3777467.6402, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000373'::uuid, '373', 373, false, 488332.1742, 3777468.8609, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000374'::uuid, '374', 374, false, 488336.4189, 3777470.0816, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000375'::uuid, '375', 375, false, 488340.6636, 3777471.3022, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000376'::uuid, '376', 376, false, 488344.9083, 3777472.5229, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000377'::uuid, '377', 377, false, 488349.1530, 3777473.7436, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000378'::uuid, '378', 378, false, 488353.3977, 3777474.9642, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000379'::uuid, '379', 379, false, 488283.7126, 3777453.5979, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000380'::uuid, '380', 380, false, 488287.9573, 3777454.8185, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000381'::uuid, '381', 381, false, 488292.2020, 3777456.0392, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000382'::uuid, '382', 382, false, 488296.4467, 3777457.2599, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000383'::uuid, '383', 383, false, 488300.6914, 3777458.4805, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000384'::uuid, '384', 384, false, 488304.9361, 3777459.7012, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000385'::uuid, '385', 385, false, 488309.1808, 3777460.9219, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000386'::uuid, '386', 386, false, 488313.4255, 3777462.1425, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000387'::uuid, '387', 387, false, 488317.6702, 3777463.3632, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000388'::uuid, '388', 388, false, 488321.9149, 3777464.5839, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000389'::uuid, '389', 389, false, 488326.1596, 3777465.8046, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000390'::uuid, '390', 390, false, 488330.4043, 3777467.0252, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000391'::uuid, '391', 391, false, 488334.6490, 3777468.2459, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000392'::uuid, '392', 392, false, 488338.8937, 3777469.4666, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000393'::uuid, '393', 393, false, 488343.1384, 3777470.6872, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000394'::uuid, '394', 394, false, 488347.3831, 3777471.9079, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000395'::uuid, '395', 395, false, 488351.6278, 3777473.1286, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000396'::uuid, '396', 396, false, 488355.8725, 3777474.3492, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000397'::uuid, '397', 397, false, 488281.9426, 3777451.7622, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000398'::uuid, '398', 398, false, 488286.1873, 3777452.9829, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000399'::uuid, '399', 399, false, 488290.4320, 3777454.2035, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000400'::uuid, '400', 400, false, 488294.6767, 3777455.4242, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL)
) AS c (id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_columns (id, work_id, project_id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
SELECT c.id, w.id, w.project_id, c.label, c.column_no, c.is_trial, c.easting, c.northing, c.installed_on, c.date_source, c.date_note, c.depth_egl_m, c.length_m, c.stone_buckets, c.stone_m3, c.sheet_ref
FROM (VALUES
  ('05c00000-0000-4000-8001-000000000401'::uuid, '401', 401, false, 488298.9214, 3777456.6449, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000402'::uuid, '402', 402, false, 488303.1661, 3777457.8655, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000403'::uuid, '403', 403, false, 488307.4108, 3777459.0862, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000404'::uuid, '404', 404, false, 488311.6555, 3777460.3069, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000405'::uuid, '405', 405, false, 488315.9002, 3777461.5275, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000406'::uuid, '406', 406, false, 488320.1449, 3777462.7482, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000407'::uuid, '407', 407, false, 488324.3896, 3777463.9689, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000408'::uuid, '408', 408, false, 488328.6343, 3777465.1895, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000409'::uuid, '409', 409, false, 488332.8790, 3777466.4102, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000410'::uuid, '410', 410, false, 488337.1237, 3777467.6309, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000411'::uuid, '411', 411, false, 488341.3684, 3777468.8516, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000412'::uuid, '412', 412, false, 488345.6131, 3777470.0722, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000413'::uuid, '413', 413, false, 488349.8578, 3777471.2929, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000414'::uuid, '414', 414, false, 488354.1025, 3777472.5136, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000415'::uuid, '415', 415, false, 488284.4173, 3777451.1472, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000416'::uuid, '416', 416, false, 488288.6620, 3777452.3679, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000417'::uuid, '417', 417, false, 488292.9067, 3777453.5885, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000418'::uuid, '418', 418, false, 488297.1514, 3777454.8092, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000419'::uuid, '419', 419, false, 488301.3961, 3777456.0299, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000420'::uuid, '420', 420, false, 488305.6408, 3777457.2505, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000421'::uuid, '421', 421, false, 488309.8855, 3777458.4712, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000422'::uuid, '422', 422, false, 488314.1302, 3777459.6919, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000423'::uuid, '423', 423, false, 488318.3749, 3777460.9125, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000424'::uuid, '424', 424, false, 488322.6196, 3777462.1332, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000425'::uuid, '425', 425, false, 488326.8643, 3777463.3539, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000426'::uuid, '426', 426, false, 488331.1090, 3777464.5745, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000427'::uuid, '427', 427, false, 488335.3537, 3777465.7952, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000428'::uuid, '428', 428, false, 488339.5984, 3777467.0159, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000429'::uuid, '429', 429, false, 488343.8431, 3777468.2365, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000430'::uuid, '430', 430, false, 488348.0878, 3777469.4572, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000431'::uuid, '431', 431, false, 488352.3325, 3777470.6779, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000432'::uuid, '432', 432, false, 488356.5772, 3777471.8986, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000433'::uuid, '433', 433, false, 488282.6474, 3777449.3115, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000434'::uuid, '434', 434, false, 488286.8921, 3777450.5322, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000435'::uuid, '435', 435, false, 488291.1368, 3777451.7528, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000436'::uuid, '436', 436, false, 488295.3815, 3777452.9735, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000437'::uuid, '437', 437, false, 488299.6262, 3777454.1942, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000438'::uuid, '438', 438, false, 488303.8709, 3777455.4149, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000439'::uuid, '439', 439, false, 488308.1156, 3777456.6355, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000440'::uuid, '440', 440, false, 488312.3603, 3777457.8562, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000441'::uuid, '441', 441, false, 488316.6050, 3777459.0769, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000442'::uuid, '442', 442, false, 488320.8497, 3777460.2975, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000443'::uuid, '443', 443, false, 488325.0944, 3777461.5182, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000444'::uuid, '444', 444, false, 488329.3391, 3777462.7389, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000445'::uuid, '445', 445, false, 488333.5838, 3777463.9595, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000446'::uuid, '446', 446, false, 488337.8285, 3777465.1802, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000447'::uuid, '447', 447, false, 488342.0732, 3777466.4009, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000448'::uuid, '448', 448, false, 488346.3178, 3777467.6215, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000449'::uuid, '449', 449, false, 488350.5625, 3777468.8422, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000450'::uuid, '450', 450, false, 488354.8072, 3777470.0629, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000451'::uuid, '451', 451, false, 488285.1221, 3777448.6965, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000452'::uuid, '452', 452, false, 488289.3668, 3777449.9172, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000453'::uuid, '453', 453, false, 488293.6115, 3777451.1378, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000454'::uuid, '454', 454, false, 488297.8562, 3777452.3585, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000455'::uuid, '455', 455, false, 488302.1009, 3777453.5792, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000456'::uuid, '456', 456, false, 488306.3456, 3777454.7998, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000457'::uuid, '457', 457, false, 488310.5903, 3777456.0205, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000458'::uuid, '458', 458, false, 488314.8350, 3777457.2412, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000459'::uuid, '459', 459, false, 488319.0797, 3777458.4619, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000460'::uuid, '460', 460, false, 488323.3244, 3777459.6825, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000461'::uuid, '461', 461, false, 488327.5691, 3777460.9032, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000462'::uuid, '462', 462, false, 488331.8138, 3777462.1239, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000463'::uuid, '463', 463, false, 488336.0585, 3777463.3445, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000464'::uuid, '464', 464, false, 488340.3032, 3777464.5652, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000465'::uuid, '465', 465, false, 488344.5479, 3777465.7859, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000466'::uuid, '466', 466, false, 488348.7926, 3777467.0065, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000467'::uuid, '467', 467, false, 488353.0373, 3777468.2272, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000468'::uuid, '468', 468, false, 488357.2820, 3777469.4479, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000469'::uuid, '469', 469, false, 488283.3521, 3777446.8608, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000470'::uuid, '470', 470, false, 488287.5968, 3777448.0815, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000471'::uuid, '471', 471, false, 488291.8415, 3777449.3022, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000472'::uuid, '472', 472, false, 488296.0862, 3777450.5228, '2026-10-17'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000473'::uuid, '473', 473, false, 488300.3309, 3777451.7435, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000474'::uuid, '474', 474, false, 488304.5756, 3777452.9642, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000475'::uuid, '475', 475, false, 488308.8203, 3777454.1848, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000476'::uuid, '476', 476, false, 488313.0650, 3777455.4055, '2026-10-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000477'::uuid, '477', 477, false, 488317.3097, 3777456.6262, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000478'::uuid, '478', 478, false, 488321.5544, 3777457.8469, '2026-10-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000479'::uuid, '479', 479, false, 488325.7991, 3777459.0675, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000480'::uuid, '480', 480, false, 488330.0438, 3777460.2882, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000481'::uuid, '481', 481, false, 488334.2885, 3777461.5089, '2026-10-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000482'::uuid, '482', 482, false, 488338.5332, 3777462.7295, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000483'::uuid, '483', 483, false, 488342.7779, 3777463.9502, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000484'::uuid, '484', 484, false, 488347.0226, 3777465.1709, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000485'::uuid, '485', 485, false, 488351.2673, 3777466.3915, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000486'::uuid, '486', 486, false, 488355.5120, 3777467.6122, '2026-10-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000487'::uuid, '487', 487, false, 488285.8268, 3777446.2458, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000488'::uuid, '488', 488, false, 488290.0715, 3777447.4665, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000489'::uuid, '489', 489, false, 488294.3162, 3777448.6872, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000490'::uuid, '490', 490, false, 488298.5609, 3777449.9078, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000491'::uuid, '491', 491, false, 488302.8056, 3777451.1285, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000492'::uuid, '492', 492, false, 488307.0503, 3777452.3492, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000493'::uuid, '493', 493, false, 488311.2950, 3777453.5698, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000494'::uuid, '494', 494, false, 488315.5397, 3777454.7905, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000495'::uuid, '495', 495, false, 488319.7844, 3777456.0112, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000496'::uuid, '496', 496, false, 488324.0291, 3777457.2318, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000497'::uuid, '497', 497, false, 488328.2738, 3777458.4525, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000498'::uuid, '498', 498, false, 488332.5185, 3777459.6732, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000499'::uuid, '499', 499, false, 488336.7632, 3777460.8939, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000500'::uuid, '500', 500, false, 488341.0079, 3777462.1145, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000501'::uuid, '501', 501, false, 488345.2526, 3777463.3352, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000502'::uuid, '502', 502, false, 488349.4973, 3777464.5559, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000503'::uuid, '503', 503, false, 488353.7420, 3777465.7765, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000504'::uuid, '504', 504, false, 488357.9867, 3777466.9972, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000505'::uuid, '505', 505, false, 488284.0569, 3777444.4102, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000506'::uuid, '506', 506, false, 488288.3016, 3777445.6308, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000507'::uuid, '507', 507, false, 488292.5463, 3777446.8515, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000508'::uuid, '508', 508, false, 488296.7910, 3777448.0722, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000509'::uuid, '509', 509, false, 488301.0357, 3777449.2928, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000510'::uuid, '510', 510, false, 488305.2804, 3777450.5135, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000511'::uuid, '511', 511, false, 488309.5251, 3777451.7342, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000512'::uuid, '512', 512, false, 488313.7698, 3777452.9548, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000513'::uuid, '513', 513, false, 488318.0145, 3777454.1755, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000514'::uuid, '514', 514, false, 488322.2592, 3777455.3962, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000515'::uuid, '515', 515, false, 488326.5039, 3777456.6168, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000516'::uuid, '516', 516, false, 488330.7486, 3777457.8375, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000517'::uuid, '517', 517, false, 488334.9933, 3777459.0582, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000518'::uuid, '518', 518, false, 488339.2380, 3777460.2788, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000519'::uuid, '519', 519, false, 488343.4827, 3777461.4995, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000520'::uuid, '520', 520, false, 488347.7274, 3777462.7202, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000521'::uuid, '521', 521, false, 488351.9721, 3777463.9409, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000522'::uuid, '522', 522, false, 488356.2168, 3777465.1615, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000523'::uuid, '523', 523, false, 488286.5316, 3777443.7951, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000524'::uuid, '524', 524, false, 488290.7763, 3777445.0158, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000525'::uuid, '525', 525, false, 488295.0210, 3777446.2365, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000526'::uuid, '526', 526, false, 488299.2657, 3777447.4572, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000527'::uuid, '527', 527, false, 488303.5104, 3777448.6778, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000528'::uuid, '528', 528, false, 488307.7551, 3777449.8985, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000529'::uuid, '529', 529, false, 488311.9998, 3777451.1192, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000530'::uuid, '530', 530, false, 488316.2445, 3777452.3398, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000531'::uuid, '531', 531, false, 488320.4892, 3777453.5605, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000532'::uuid, '532', 532, false, 488324.7339, 3777454.7812, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000533'::uuid, '533', 533, false, 488328.9786, 3777456.0018, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000534'::uuid, '534', 534, false, 488333.2233, 3777457.2225, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000535'::uuid, '535', 535, false, 488337.4680, 3777458.4432, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000536'::uuid, '536', 536, false, 488341.7127, 3777459.6638, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000537'::uuid, '537', 537, false, 488345.9574, 3777460.8845, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000538'::uuid, '538', 538, false, 488350.2021, 3777462.1052, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000539'::uuid, '539', 539, false, 488354.4468, 3777463.3259, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000540'::uuid, '540', 540, false, 488358.6915, 3777464.5465, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000541'::uuid, '541', 541, false, 488284.7616, 3777441.9595, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000542'::uuid, '542', 542, false, 488289.0063, 3777443.1801, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000543'::uuid, '543', 543, false, 488293.2510, 3777444.4008, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000544'::uuid, '544', 544, false, 488297.4957, 3777445.6215, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000545'::uuid, '545', 545, false, 488301.7404, 3777446.8422, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000546'::uuid, '546', 546, false, 488305.9851, 3777448.0628, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000547'::uuid, '547', 547, false, 488310.2298, 3777449.2835, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000548'::uuid, '548', 548, false, 488314.4745, 3777450.5042, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000549'::uuid, '549', 549, false, 488318.7192, 3777451.7248, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000550'::uuid, '550', 550, false, 488322.9639, 3777452.9455, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000551'::uuid, '551', 551, false, 488327.2086, 3777454.1662, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000552'::uuid, '552', 552, false, 488331.4533, 3777455.3868, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000553'::uuid, '553', 553, false, 488335.6980, 3777456.6075, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000554'::uuid, '554', 554, false, 488339.9427, 3777457.8282, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000555'::uuid, '555', 555, false, 488344.1874, 3777459.0488, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000556'::uuid, '556', 556, false, 488348.4321, 3777460.2695, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000557'::uuid, '557', 557, false, 488352.6768, 3777461.4902, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000558'::uuid, '558', 558, false, 488356.9215, 3777462.7108, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000559'::uuid, '559', 559, false, 488287.2364, 3777441.3445, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000560'::uuid, '560', 560, false, 488291.4811, 3777442.5651, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000561'::uuid, '561', 561, false, 488295.7258, 3777443.7858, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000562'::uuid, '562', 562, false, 488299.9705, 3777445.0065, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000563'::uuid, '563', 563, false, 488304.2152, 3777446.2271, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000564'::uuid, '564', 564, false, 488308.4598, 3777447.4478, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000565'::uuid, '565', 565, false, 488312.7045, 3777448.6685, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000566'::uuid, '566', 566, false, 488316.9492, 3777449.8892, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000567'::uuid, '567', 567, false, 488321.1939, 3777451.1098, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000568'::uuid, '568', 568, false, 488325.4386, 3777452.3305, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000569'::uuid, '569', 569, false, 488329.6833, 3777453.5512, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000570'::uuid, '570', 570, false, 488333.9280, 3777454.7718, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000571'::uuid, '571', 571, false, 488338.1727, 3777455.9925, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000572'::uuid, '572', 572, false, 488342.4174, 3777457.2132, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000573'::uuid, '573', 573, false, 488346.6621, 3777458.4338, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000574'::uuid, '574', 574, false, 488350.9068, 3777459.6545, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000575'::uuid, '575', 575, false, 488355.1515, 3777460.8752, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000576'::uuid, '576', 576, false, 488359.3962, 3777462.0958, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000577'::uuid, '577', 577, false, 488285.4664, 3777439.5088, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000578'::uuid, '578', 578, false, 488289.7111, 3777440.7295, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000579'::uuid, '579', 579, false, 488293.9558, 3777441.9501, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000580'::uuid, '580', 580, false, 488298.2005, 3777443.1708, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000581'::uuid, '581', 581, false, 488302.4452, 3777444.3915, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000582'::uuid, '582', 582, false, 488306.6899, 3777445.6121, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000583'::uuid, '583', 583, false, 488310.9346, 3777446.8328, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000584'::uuid, '584', 584, false, 488315.1793, 3777448.0535, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000585'::uuid, '585', 585, false, 488319.4240, 3777449.2741, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000586'::uuid, '586', 586, false, 488323.6687, 3777450.4948, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000587'::uuid, '587', 587, false, 488327.9134, 3777451.7155, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000588'::uuid, '588', 588, false, 488332.1581, 3777452.9362, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000589'::uuid, '589', 589, false, 488336.4028, 3777454.1568, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000590'::uuid, '590', 590, false, 488340.6475, 3777455.3775, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000591'::uuid, '591', 591, false, 488344.8922, 3777456.5982, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000592'::uuid, '592', 592, false, 488349.1369, 3777457.8188, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000593'::uuid, '593', 593, false, 488353.3816, 3777459.0395, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000594'::uuid, '594', 594, false, 488357.6263, 3777460.2602, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000595'::uuid, '595', 595, false, 488287.9411, 3777438.8938, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000596'::uuid, '596', 596, false, 488292.1858, 3777440.1145, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000597'::uuid, '597', 597, false, 488296.4305, 3777441.3351, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000598'::uuid, '598', 598, false, 488300.6752, 3777442.5558, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000599'::uuid, '599', 599, false, 488304.9199, 3777443.7765, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000600'::uuid, '600', 600, false, 488309.1646, 3777444.9971, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000601'::uuid, '601', 601, false, 488313.4093, 3777446.2178, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000602'::uuid, '602', 602, false, 488317.6540, 3777447.4385, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000603'::uuid, '603', 603, false, 488321.8987, 3777448.6591, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000604'::uuid, '604', 604, false, 488326.1434, 3777449.8798, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000605'::uuid, '605', 605, false, 488330.3881, 3777451.1005, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000606'::uuid, '606', 606, false, 488334.6328, 3777452.3212, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000607'::uuid, '607', 607, false, 488338.8775, 3777453.5418, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000608'::uuid, '608', 608, false, 488343.1222, 3777454.7625, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000609'::uuid, '609', 609, false, 488347.3669, 3777455.9832, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000610'::uuid, '610', 610, false, 488351.6116, 3777457.2038, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000611'::uuid, '611', 611, false, 488355.8563, 3777458.4245, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000612'::uuid, '612', 612, false, 488360.1010, 3777459.6452, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000613'::uuid, '613', 613, false, 488286.1711, 3777437.0581, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000614'::uuid, '614', 614, false, 488290.4158, 3777438.2788, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000615'::uuid, '615', 615, false, 488294.6605, 3777439.4995, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000616'::uuid, '616', 616, false, 488298.9052, 3777440.7201, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000617'::uuid, '617', 617, false, 488303.1499, 3777441.9408, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000618'::uuid, '618', 618, false, 488307.3946, 3777443.1615, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000619'::uuid, '619', 619, false, 488311.6393, 3777444.3821, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000620'::uuid, '620', 620, false, 488315.8840, 3777445.6028, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000621'::uuid, '621', 621, false, 488320.1287, 3777446.8235, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000622'::uuid, '622', 622, false, 488324.3734, 3777448.0441, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000623'::uuid, '623', 623, false, 488328.6181, 3777449.2648, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000624'::uuid, '624', 624, false, 488332.8628, 3777450.4855, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000625'::uuid, '625', 625, false, 488337.1075, 3777451.7061, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000626'::uuid, '626', 626, false, 488341.3522, 3777452.9268, '2026-08-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000627'::uuid, '627', 627, false, 488345.5969, 3777454.1475, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000628'::uuid, '628', 628, false, 488349.8416, 3777455.3682, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000629'::uuid, '629', 629, false, 488354.0863, 3777456.5888, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000630'::uuid, '630', 630, false, 488358.3310, 3777457.8095, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000631'::uuid, '631', 631, false, 488288.6459, 3777436.4431, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000632'::uuid, '632', 632, false, 488292.8906, 3777437.6638, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000633'::uuid, '633', 633, false, 488297.1353, 3777438.8845, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000634'::uuid, '634', 634, false, 488301.3800, 3777440.1051, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000635'::uuid, '635', 635, false, 488305.6247, 3777441.3258, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000636'::uuid, '636', 636, false, 488309.8694, 3777442.5465, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000637'::uuid, '637', 637, false, 488314.1141, 3777443.7671, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000638'::uuid, '638', 638, false, 488318.3588, 3777444.9878, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000639'::uuid, '639', 639, false, 488322.6035, 3777446.2085, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000640'::uuid, '640', 640, false, 488326.8482, 3777447.4291, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000641'::uuid, '641', 641, false, 488331.0928, 3777448.6498, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000642'::uuid, '642', 642, false, 488335.3375, 3777449.8705, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000643'::uuid, '643', 643, false, 488339.5822, 3777451.0911, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000644'::uuid, '644', 644, false, 488343.8269, 3777452.3118, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000645'::uuid, '645', 645, false, 488348.0716, 3777453.5325, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000646'::uuid, '646', 646, false, 488352.3163, 3777454.7531, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000647'::uuid, '647', 647, false, 488356.5610, 3777455.9738, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000648'::uuid, '648', 648, false, 488360.8057, 3777457.1945, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000649'::uuid, '649', 649, false, 488286.8759, 3777434.6074, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000650'::uuid, '650', 650, false, 488291.1206, 3777435.8281, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000651'::uuid, '651', 651, false, 488295.3653, 3777437.0488, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000652'::uuid, '652', 652, false, 488299.6100, 3777438.2694, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000653'::uuid, '653', 653, false, 488303.8547, 3777439.4901, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000654'::uuid, '654', 654, false, 488308.0994, 3777440.7108, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000655'::uuid, '655', 655, false, 488312.3441, 3777441.9315, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000656'::uuid, '656', 656, false, 488316.5888, 3777443.1521, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000657'::uuid, '657', 657, false, 488320.8335, 3777444.3728, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000658'::uuid, '658', 658, false, 488325.0782, 3777445.5935, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000659'::uuid, '659', 659, false, 488329.3229, 3777446.8141, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000660'::uuid, '660', 660, false, 488333.5676, 3777448.0348, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000661'::uuid, '661', 661, false, 488337.8123, 3777449.2555, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000662'::uuid, '662', 662, false, 488342.0570, 3777450.4761, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000663'::uuid, '663', 663, false, 488346.3017, 3777451.6968, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000664'::uuid, '664', 664, false, 488350.5464, 3777452.9175, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000665'::uuid, '665', 665, false, 488354.7911, 3777454.1381, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000666'::uuid, '666', 666, false, 488359.0358, 3777455.3588, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000667'::uuid, '667', 667, false, 488289.3506, 3777433.9924, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000668'::uuid, '668', 668, false, 488293.5953, 3777435.2131, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000669'::uuid, '669', 669, false, 488297.8400, 3777436.4338, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000670'::uuid, '670', 670, false, 488302.0847, 3777437.6544, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000671'::uuid, '671', 671, false, 488306.3294, 3777438.8751, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000672'::uuid, '672', 672, false, 488310.5741, 3777440.0958, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000673'::uuid, '673', 673, false, 488314.8188, 3777441.3165, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000674'::uuid, '674', 674, false, 488319.0635, 3777442.5371, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000675'::uuid, '675', 675, false, 488323.3082, 3777443.7578, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000676'::uuid, '676', 676, false, 488327.5529, 3777444.9785, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000677'::uuid, '677', 677, false, 488331.7976, 3777446.1991, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000678'::uuid, '678', 678, false, 488336.0423, 3777447.4198, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000679'::uuid, '679', 679, false, 488340.2870, 3777448.6405, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000680'::uuid, '680', 680, false, 488344.5317, 3777449.8611, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000681'::uuid, '681', 681, false, 488348.7764, 3777451.0818, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000682'::uuid, '682', 682, false, 488353.0211, 3777452.3025, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000683'::uuid, '683', 683, false, 488357.2658, 3777453.5231, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000684'::uuid, '684', 684, false, 488361.5105, 3777454.7438, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000685'::uuid, '685', 685, false, 488287.5806, 3777432.1568, '2026-09-03'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000686'::uuid, '686', 686, false, 488291.8253, 3777433.3774, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000687'::uuid, '687', 687, false, 488296.0700, 3777434.5981, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000688'::uuid, '688', 688, false, 488300.3147, 3777435.8188, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000689'::uuid, '689', 689, false, 488304.5594, 3777437.0394, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000690'::uuid, '690', 690, false, 488308.8041, 3777438.2601, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000691'::uuid, '691', 691, false, 488313.0488, 3777439.4808, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000692'::uuid, '692', 692, false, 488317.2935, 3777440.7014, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000693'::uuid, '693', 693, false, 488321.5382, 3777441.9221, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000694'::uuid, '694', 694, false, 488325.7829, 3777443.1428, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000695'::uuid, '695', 695, false, 488330.0276, 3777444.3635, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000696'::uuid, '696', 696, false, 488334.2723, 3777445.5841, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000697'::uuid, '697', 697, false, 488338.5170, 3777446.8048, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000698'::uuid, '698', 698, false, 488342.7617, 3777448.0255, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000699'::uuid, '699', 699, false, 488347.0064, 3777449.2461, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000700'::uuid, '700', 700, false, 488351.2511, 3777450.4668, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000701'::uuid, '701', 701, false, 488355.4958, 3777451.6875, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000702'::uuid, '702', 702, false, 488359.7405, 3777452.9081, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000703'::uuid, '703', 703, false, 488290.0554, 3777431.5418, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000704'::uuid, '704', 704, false, 488294.3001, 3777432.7624, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000705'::uuid, '705', 705, false, 488298.5448, 3777433.9831, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000706'::uuid, '706', 706, false, 488302.7895, 3777435.2038, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000707'::uuid, '707', 707, false, 488307.0342, 3777436.4244, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000708'::uuid, '708', 708, false, 488311.2789, 3777437.6451, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000709'::uuid, '709', 709, false, 488315.5236, 3777438.8658, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000710'::uuid, '710', 710, false, 488319.7683, 3777440.0864, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000711'::uuid, '711', 711, false, 488324.0130, 3777441.3071, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000712'::uuid, '712', 712, false, 488328.2577, 3777442.5278, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000713'::uuid, '713', 713, false, 488332.5024, 3777443.7484, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000714'::uuid, '714', 714, false, 488336.7471, 3777444.9691, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000715'::uuid, '715', 715, false, 488340.9918, 3777446.1898, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000716'::uuid, '716', 716, false, 488345.2365, 3777447.4105, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000717'::uuid, '717', 717, false, 488349.4812, 3777448.6311, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000718'::uuid, '718', 718, false, 488353.7259, 3777449.8518, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000719'::uuid, '719', 719, false, 488357.9705, 3777451.0725, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000720'::uuid, '720', 720, false, 488362.2152, 3777452.2931, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000721'::uuid, '721', 721, false, 488288.2854, 3777429.7061, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000722'::uuid, '722', 722, false, 488292.5301, 3777430.9268, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000723'::uuid, '723', 723, false, 488296.7748, 3777432.1474, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000724'::uuid, '724', 724, false, 488301.0195, 3777433.3681, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000725'::uuid, '725', 725, false, 488305.2642, 3777434.5888, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000726'::uuid, '726', 726, false, 488309.5089, 3777435.8094, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000727'::uuid, '727', 727, false, 488313.7536, 3777437.0301, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000728'::uuid, '728', 728, false, 488317.9983, 3777438.2508, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000729'::uuid, '729', 729, false, 488322.2430, 3777439.4714, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000730'::uuid, '730', 730, false, 488326.4877, 3777440.6921, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000731'::uuid, '731', 731, false, 488330.7324, 3777441.9128, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000732'::uuid, '732', 732, false, 488334.9771, 3777443.1334, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000733'::uuid, '733', 733, false, 488339.2218, 3777444.3541, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000734'::uuid, '734', 734, false, 488343.4665, 3777445.5748, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000735'::uuid, '735', 735, false, 488347.7112, 3777446.7955, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000736'::uuid, '736', 736, false, 488351.9559, 3777448.0161, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000737'::uuid, '737', 737, false, 488356.2006, 3777449.2368, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000738'::uuid, '738', 738, false, 488360.4453, 3777450.4575, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000739'::uuid, '739', 739, false, 488290.7601, 3777429.0911, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000740'::uuid, '740', 740, false, 488295.0048, 3777430.3117, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000741'::uuid, '741', 741, false, 488299.2495, 3777431.5324, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000742'::uuid, '742', 742, false, 488303.4942, 3777432.7531, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000743'::uuid, '743', 743, false, 488307.7389, 3777433.9738, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000744'::uuid, '744', 744, false, 488311.9836, 3777435.1944, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000745'::uuid, '745', 745, false, 488316.2283, 3777436.4151, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000746'::uuid, '746', 746, false, 488320.4730, 3777437.6358, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000747'::uuid, '747', 747, false, 488324.7177, 3777438.8564, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000748'::uuid, '748', 748, false, 488328.9624, 3777440.0771, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000749'::uuid, '749', 749, false, 488333.2071, 3777441.2978, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000750'::uuid, '750', 750, false, 488337.4518, 3777442.5184, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000751'::uuid, '751', 751, false, 488341.6965, 3777443.7391, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000752'::uuid, '752', 752, false, 488345.9412, 3777444.9598, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000753'::uuid, '753', 753, false, 488350.1859, 3777446.1804, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000754'::uuid, '754', 754, false, 488354.4306, 3777447.4011, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000755'::uuid, '755', 755, false, 488358.6753, 3777448.6218, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000756'::uuid, '756', 756, false, 488362.9200, 3777449.8425, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000757'::uuid, '757', 757, false, 488288.9902, 3777427.2554, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000758'::uuid, '758', 758, false, 488293.2348, 3777428.4761, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000759'::uuid, '759', 759, false, 488297.4795, 3777429.6967, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000760'::uuid, '760', 760, false, 488301.7242, 3777430.9174, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000761'::uuid, '761', 761, false, 488305.9689, 3777432.1381, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000762'::uuid, '762', 762, false, 488310.2136, 3777433.3588, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000763'::uuid, '763', 763, false, 488314.4583, 3777434.5794, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000764'::uuid, '764', 764, false, 488318.7030, 3777435.8001, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000765'::uuid, '765', 765, false, 488322.9477, 3777437.0208, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000766'::uuid, '766', 766, false, 488327.1924, 3777438.2414, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000767'::uuid, '767', 767, false, 488331.4371, 3777439.4621, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000768'::uuid, '768', 768, false, 488335.6818, 3777440.6828, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000769'::uuid, '769', 769, false, 488339.9265, 3777441.9034, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000770'::uuid, '770', 770, false, 488344.1712, 3777443.1241, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000771'::uuid, '771', 771, false, 488348.4159, 3777444.3448, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000772'::uuid, '772', 772, false, 488352.6606, 3777445.5654, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000773'::uuid, '773', 773, false, 488356.9053, 3777446.7861, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000774'::uuid, '774', 774, false, 488361.1500, 3777448.0068, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000775'::uuid, '775', 775, false, 488291.4649, 3777426.6404, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000776'::uuid, '776', 776, false, 488295.7096, 3777427.8611, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000777'::uuid, '777', 777, false, 488299.9543, 3777429.0817, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000778'::uuid, '778', 778, false, 488304.1990, 3777430.3024, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000779'::uuid, '779', 779, false, 488308.4437, 3777431.5231, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000780'::uuid, '780', 780, false, 488312.6884, 3777432.7437, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000781'::uuid, '781', 781, false, 488316.9331, 3777433.9644, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000782'::uuid, '782', 782, false, 488321.1778, 3777435.1851, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000783'::uuid, '783', 783, false, 488325.4225, 3777436.4058, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000784'::uuid, '784', 784, false, 488329.6672, 3777437.6264, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000785'::uuid, '785', 785, false, 488333.9119, 3777438.8471, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000786'::uuid, '786', 786, false, 488338.1566, 3777440.0678, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000787'::uuid, '787', 787, false, 488342.4013, 3777441.2884, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000788'::uuid, '788', 788, false, 488346.6460, 3777442.5091, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000789'::uuid, '789', 789, false, 488350.8907, 3777443.7298, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000790'::uuid, '790', 790, false, 488355.1354, 3777444.9504, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000791'::uuid, '791', 791, false, 488359.3801, 3777446.1711, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000792'::uuid, '792', 792, false, 488363.6248, 3777447.3918, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000793'::uuid, '793', 793, false, 488289.6949, 3777424.8047, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000794'::uuid, '794', 794, false, 488293.9396, 3777426.0254, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000795'::uuid, '795', 795, false, 488298.1843, 3777427.2461, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000796'::uuid, '796', 796, false, 488302.4290, 3777428.4667, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000797'::uuid, '797', 797, false, 488306.6737, 3777429.6874, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000798'::uuid, '798', 798, false, 488310.9184, 3777430.9081, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000799'::uuid, '799', 799, false, 488315.1631, 3777432.1287, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000800'::uuid, '800', 800, false, 488319.4078, 3777433.3494, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL)
) AS c (id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_columns (id, work_id, project_id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
SELECT c.id, w.id, w.project_id, c.label, c.column_no, c.is_trial, c.easting, c.northing, c.installed_on, c.date_source, c.date_note, c.depth_egl_m, c.length_m, c.stone_buckets, c.stone_m3, c.sheet_ref
FROM (VALUES
  ('05c00000-0000-4000-8001-000000000801'::uuid, '801', 801, false, 488323.6525, 3777434.5701, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000802'::uuid, '802', 802, false, 488327.8972, 3777435.7908, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000803'::uuid, '803', 803, false, 488332.1419, 3777437.0114, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000804'::uuid, '804', 804, false, 488336.3866, 3777438.2321, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000805'::uuid, '805', 805, false, 488340.6313, 3777439.4528, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000806'::uuid, '806', 806, false, 488344.8760, 3777440.6734, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000807'::uuid, '807', 807, false, 488349.1207, 3777441.8941, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000808'::uuid, '808', 808, false, 488353.3654, 3777443.1148, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000809'::uuid, '809', 809, false, 488357.6101, 3777444.3354, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000810'::uuid, '810', 810, false, 488361.8548, 3777445.5561, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000811'::uuid, '811', 811, false, 488292.1696, 3777424.1897, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000812'::uuid, '812', 812, false, 488296.4143, 3777425.4104, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000813'::uuid, '813', 813, false, 488300.6590, 3777426.6311, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000814'::uuid, '814', 814, false, 488304.9037, 3777427.8517, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000815'::uuid, '815', 815, false, 488309.1484, 3777429.0724, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000816'::uuid, '816', 816, false, 488313.3931, 3777430.2931, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000817'::uuid, '817', 817, false, 488317.6378, 3777431.5137, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000818'::uuid, '818', 818, false, 488321.8825, 3777432.7344, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000819'::uuid, '819', 819, false, 488326.1272, 3777433.9551, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000820'::uuid, '820', 820, false, 488330.3719, 3777435.1757, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000821'::uuid, '821', 821, false, 488334.6166, 3777436.3964, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000822'::uuid, '822', 822, false, 488338.8613, 3777437.6171, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000823'::uuid, '823', 823, false, 488343.1060, 3777438.8378, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000824'::uuid, '824', 824, false, 488347.3507, 3777440.0584, '2026-08-20'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000825'::uuid, '825', 825, false, 488351.5954, 3777441.2791, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000826'::uuid, '826', 826, false, 488355.8401, 3777442.4998, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000827'::uuid, '827', 827, false, 488360.0848, 3777443.7204, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000828'::uuid, '828', 828, false, 488364.3295, 3777444.9411, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000829'::uuid, '829', 829, false, 488290.3997, 3777422.3541, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000830'::uuid, '830', 830, false, 488294.6444, 3777423.5747, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000831'::uuid, '831', 831, false, 488298.8891, 3777424.7954, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000832'::uuid, '832', 832, false, 488303.1338, 3777426.0161, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000833'::uuid, '833', 833, false, 488307.3785, 3777427.2367, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000834'::uuid, '834', 834, false, 488311.6232, 3777428.4574, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000835'::uuid, '835', 835, false, 488315.8678, 3777429.6781, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000836'::uuid, '836', 836, false, 488320.1125, 3777430.8987, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000837'::uuid, '837', 837, false, 488324.3572, 3777432.1194, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000838'::uuid, '838', 838, false, 488328.6019, 3777433.3401, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000839'::uuid, '839', 839, false, 488332.8466, 3777434.5607, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000840'::uuid, '840', 840, false, 488337.0913, 3777435.7814, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000841'::uuid, '841', 841, false, 488341.3360, 3777437.0021, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000842'::uuid, '842', 842, false, 488345.5807, 3777438.2227, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000843'::uuid, '843', 843, false, 488349.8254, 3777439.4434, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000844'::uuid, '844', 844, false, 488354.0701, 3777440.6641, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000845'::uuid, '845', 845, false, 488358.3148, 3777441.8848, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000846'::uuid, '846', 846, false, 488362.5595, 3777443.1054, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000847'::uuid, '847', 847, false, 488292.8744, 3777421.7390, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000848'::uuid, '848', 848, false, 488297.1191, 3777422.9597, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000849'::uuid, '849', 849, false, 488301.3638, 3777424.1804, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000850'::uuid, '850', 850, false, 488305.6085, 3777425.4011, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000851'::uuid, '851', 851, false, 488309.8532, 3777426.6217, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000852'::uuid, '852', 852, false, 488314.0979, 3777427.8424, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000853'::uuid, '853', 853, false, 488318.3426, 3777429.0631, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000854'::uuid, '854', 854, false, 488322.5873, 3777430.2837, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000855'::uuid, '855', 855, false, 488326.8320, 3777431.5044, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000856'::uuid, '856', 856, false, 488331.0767, 3777432.7251, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000857'::uuid, '857', 857, false, 488335.3214, 3777433.9457, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000858'::uuid, '858', 858, false, 488339.5661, 3777435.1664, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000859'::uuid, '859', 859, false, 488343.8108, 3777436.3871, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000860'::uuid, '860', 860, false, 488348.0555, 3777437.6077, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000861'::uuid, '861', 861, false, 488352.3002, 3777438.8284, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000862'::uuid, '862', 862, false, 488356.5449, 3777440.0491, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000863'::uuid, '863', 863, false, 488360.7896, 3777441.2698, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000864'::uuid, '864', 864, false, 488365.0343, 3777442.4904, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000865'::uuid, '865', 865, false, 488291.1044, 3777419.9034, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000866'::uuid, '866', 866, false, 488295.3491, 3777421.1240, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000867'::uuid, '867', 867, false, 488299.5938, 3777422.3447, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000868'::uuid, '868', 868, false, 488303.8385, 3777423.5654, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000869'::uuid, '869', 869, false, 488308.0832, 3777424.7860, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000870'::uuid, '870', 870, false, 488312.3279, 3777426.0067, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000871'::uuid, '871', 871, false, 488316.5726, 3777427.2274, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000872'::uuid, '872', 872, false, 488320.8173, 3777428.4481, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000873'::uuid, '873', 873, false, 488325.0620, 3777429.6687, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000874'::uuid, '874', 874, false, 488329.3067, 3777430.8894, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000875'::uuid, '875', 875, false, 488333.5514, 3777432.1101, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000876'::uuid, '876', 876, false, 488337.7961, 3777433.3307, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000877'::uuid, '877', 877, false, 488342.0408, 3777434.5514, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000878'::uuid, '878', 878, false, 488346.2855, 3777435.7721, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000879'::uuid, '879', 879, false, 488350.5302, 3777436.9927, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000880'::uuid, '880', 880, false, 488354.7749, 3777438.2134, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000881'::uuid, '881', 881, false, 488359.0196, 3777439.4341, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000882'::uuid, '882', 882, false, 488363.2643, 3777440.6547, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000883'::uuid, '883', 883, false, 488293.5791, 3777419.2884, '2026-08-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000884'::uuid, '884', 884, false, 488297.8238, 3777420.5090, '2026-08-26'::date, 'daily_report', 'Named again on 2026-09-04; the first report (2026-08-26) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000885'::uuid, '885', 885, false, 488302.0685, 3777421.7297, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000886'::uuid, '886', 886, false, 488306.3132, 3777422.9504, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000887'::uuid, '887', 887, false, 488310.5579, 3777424.1710, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000888'::uuid, '888', 888, false, 488314.8026, 3777425.3917, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000889'::uuid, '889', 889, false, 488319.0473, 3777426.6124, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000890'::uuid, '890', 890, false, 488323.2920, 3777427.8331, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000891'::uuid, '891', 891, false, 488327.5367, 3777429.0537, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000892'::uuid, '892', 892, false, 488331.7814, 3777430.2744, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000893'::uuid, '893', 893, false, 488336.0261, 3777431.4951, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000894'::uuid, '894', 894, false, 488340.2708, 3777432.7157, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000895'::uuid, '895', 895, false, 488344.5155, 3777433.9364, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000896'::uuid, '896', 896, false, 488348.7602, 3777435.1571, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000897'::uuid, '897', 897, false, 488353.0049, 3777436.3777, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000898'::uuid, '898', 898, false, 488357.2496, 3777437.5984, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000899'::uuid, '899', 899, false, 488361.4943, 3777438.8191, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000900'::uuid, '900', 900, false, 488365.7390, 3777440.0397, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000901'::uuid, '901', 901, false, 488291.8092, 3777417.4527, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000902'::uuid, '902', 902, false, 488296.0539, 3777418.6734, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000903'::uuid, '903', 903, false, 488300.2986, 3777419.8940, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000904'::uuid, '904', 904, false, 488304.5433, 3777421.1147, '2026-08-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000905'::uuid, '905', 905, false, 488308.7880, 3777422.3354, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000906'::uuid, '906', 906, false, 488313.0327, 3777423.5560, '2026-08-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000907'::uuid, '907', 907, false, 488317.2774, 3777424.7767, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000908'::uuid, '908', 908, false, 488321.5221, 3777425.9974, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000909'::uuid, '909', 909, false, 488325.7668, 3777427.2180, '2026-08-24'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000910'::uuid, '910', 910, false, 488330.0115, 3777428.4387, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000911'::uuid, '911', 911, false, 488334.2562, 3777429.6594, '2026-08-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000912'::uuid, '912', 912, false, 488338.5009, 3777430.8801, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000913'::uuid, '913', 913, false, 488342.7455, 3777432.1007, '2026-08-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000914'::uuid, '914', 914, false, 488346.9902, 3777433.3214, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000915'::uuid, '915', 915, false, 488351.2349, 3777434.5421, '2026-08-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000916'::uuid, '916', 916, false, 488355.4796, 3777435.7627, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000917'::uuid, '917', 917, false, 488359.7243, 3777436.9834, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000918'::uuid, '918', 918, false, 488363.9690, 3777438.2041, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000919'::uuid, '919', 919, false, 488294.2839, 3777416.8377, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000920'::uuid, '920', 920, false, 488298.5286, 3777418.0584, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000921'::uuid, '921', 921, false, 488302.7733, 3777419.2790, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000922'::uuid, '922', 922, false, 488307.0180, 3777420.4997, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000923'::uuid, '923', 923, false, 488311.2627, 3777421.7204, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000924'::uuid, '924', 924, false, 488315.5074, 3777422.9410, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000925'::uuid, '925', 925, false, 488319.7521, 3777424.1617, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000926'::uuid, '926', 926, false, 488323.9968, 3777425.3824, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000927'::uuid, '927', 927, false, 488328.2415, 3777426.6030, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000928'::uuid, '928', 928, false, 488332.4862, 3777427.8237, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000929'::uuid, '929', 929, false, 488336.7309, 3777429.0444, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000930'::uuid, '930', 930, false, 488340.9756, 3777430.2650, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000931'::uuid, '931', 931, false, 488345.2203, 3777431.4857, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000932'::uuid, '932', 932, false, 488349.4650, 3777432.7064, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000933'::uuid, '933', 933, false, 488353.7097, 3777433.9271, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000934'::uuid, '934', 934, false, 488357.9544, 3777435.1477, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000935'::uuid, '935', 935, false, 488362.1991, 3777436.3684, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000936'::uuid, '936', 936, false, 488366.4438, 3777437.5891, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000937'::uuid, '937', 937, false, 488292.5139, 3777415.0020, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000938'::uuid, '938', 938, false, 488296.7586, 3777416.2227, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000939'::uuid, '939', 939, false, 488301.0033, 3777417.4434, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000940'::uuid, '940', 940, false, 488305.2480, 3777418.6640, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000941'::uuid, '941', 941, false, 488309.4927, 3777419.8847, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000942'::uuid, '942', 942, false, 488313.7374, 3777421.1054, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000943'::uuid, '943', 943, false, 488317.9821, 3777422.3260, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000944'::uuid, '944', 944, false, 488322.2268, 3777423.5467, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000945'::uuid, '945', 945, false, 488326.4715, 3777424.7674, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000946'::uuid, '946', 946, false, 488330.7162, 3777425.9880, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000947'::uuid, '947', 947, false, 488334.9609, 3777427.2087, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000948'::uuid, '948', 948, false, 488339.2056, 3777428.4294, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000949'::uuid, '949', 949, false, 488343.4503, 3777429.6500, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000950'::uuid, '950', 950, false, 488347.6950, 3777430.8707, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000951'::uuid, '951', 951, false, 488351.9397, 3777432.0914, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000952'::uuid, '952', 952, false, 488356.1844, 3777433.3121, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000953'::uuid, '953', 953, false, 488360.4291, 3777434.5327, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000954'::uuid, '954', 954, false, 488364.6738, 3777435.7534, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000955'::uuid, '955', 955, false, 488294.9886, 3777414.3870, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000956'::uuid, '956', 956, false, 488299.2333, 3777415.6077, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000957'::uuid, '957', 957, false, 488303.4780, 3777416.8284, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000958'::uuid, '958', 958, false, 488307.7227, 3777418.0490, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000959'::uuid, '959', 959, false, 488311.9674, 3777419.2697, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000960'::uuid, '960', 960, false, 488316.2121, 3777420.4904, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000961'::uuid, '961', 961, false, 488320.4568, 3777421.7110, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000962'::uuid, '962', 962, false, 488324.7015, 3777422.9317, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000963'::uuid, '963', 963, false, 488328.9462, 3777424.1524, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000964'::uuid, '964', 964, false, 488333.1909, 3777425.3730, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000965'::uuid, '965', 965, false, 488337.4356, 3777426.5937, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000966'::uuid, '966', 966, false, 488341.6803, 3777427.8144, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000967'::uuid, '967', 967, false, 488345.9250, 3777429.0350, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000968'::uuid, '968', 968, false, 488350.1697, 3777430.2557, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000969'::uuid, '969', 969, false, 488354.4144, 3777431.4764, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000970'::uuid, '970', 970, false, 488358.6591, 3777432.6970, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000971'::uuid, '971', 971, false, 488362.9038, 3777433.9177, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000972'::uuid, '972', 972, false, 488367.1485, 3777435.1384, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000973'::uuid, '973', 973, false, 488293.2187, 3777412.5513, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000974'::uuid, '974', 974, false, 488297.4634, 3777413.7720, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000975'::uuid, '975', 975, false, 488301.7081, 3777414.9927, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000976'::uuid, '976', 976, false, 488305.9528, 3777416.2133, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000977'::uuid, '977', 977, false, 488310.1975, 3777417.4340, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000978'::uuid, '978', 978, false, 488314.4422, 3777418.6547, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000979'::uuid, '979', 979, false, 488318.6869, 3777419.8754, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000980'::uuid, '980', 980, false, 488322.9316, 3777421.0960, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000981'::uuid, '981', 981, false, 488327.1763, 3777422.3167, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000982'::uuid, '982', 982, false, 488331.4210, 3777423.5374, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000983'::uuid, '983', 983, false, 488335.6657, 3777424.7580, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000984'::uuid, '984', 984, false, 488339.9104, 3777425.9787, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000985'::uuid, '985', 985, false, 488344.1551, 3777427.1994, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000986'::uuid, '986', 986, false, 488348.3998, 3777428.4200, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000987'::uuid, '987', 987, false, 488352.6445, 3777429.6407, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000988'::uuid, '988', 988, false, 488356.8892, 3777430.8614, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000989'::uuid, '989', 989, false, 488361.1339, 3777432.0820, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000990'::uuid, '990', 990, false, 488365.3786, 3777433.3027, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000991'::uuid, '991', 991, false, 488295.6934, 3777411.9363, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000992'::uuid, '992', 992, false, 488299.9381, 3777413.1570, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000993'::uuid, '993', 993, false, 488304.1828, 3777414.3777, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000994'::uuid, '994', 994, false, 488308.4275, 3777415.5983, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000995'::uuid, '995', 995, false, 488312.6722, 3777416.8190, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000996'::uuid, '996', 996, false, 488316.9169, 3777418.0397, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000997'::uuid, '997', 997, false, 488321.1616, 3777419.2603, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000998'::uuid, '998', 998, false, 488325.4063, 3777420.4810, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000000999'::uuid, '999', 999, false, 488329.6510, 3777421.7017, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001000'::uuid, '1000', 1000, false, 488333.8957, 3777422.9224, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001001'::uuid, '1001', 1001, false, 488338.1404, 3777424.1430, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001002'::uuid, '1002', 1002, false, 488342.3851, 3777425.3637, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001003'::uuid, '1003', 1003, false, 488346.6298, 3777426.5844, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001004'::uuid, '1004', 1004, false, 488350.8745, 3777427.8050, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001005'::uuid, '1005', 1005, false, 488355.1192, 3777429.0257, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001006'::uuid, '1006', 1006, false, 488359.3639, 3777430.2464, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001007'::uuid, '1007', 1007, false, 488363.6086, 3777431.4670, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001008'::uuid, '1008', 1008, false, 488367.8533, 3777432.6877, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001009'::uuid, '1009', 1009, false, 488293.9234, 3777410.1007, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001010'::uuid, '1010', 1010, false, 488298.1681, 3777411.3213, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001011'::uuid, '1011', 1011, false, 488302.4128, 3777412.5420, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001012'::uuid, '1012', 1012, false, 488306.6575, 3777413.7627, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001013'::uuid, '1013', 1013, false, 488310.9022, 3777414.9833, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001014'::uuid, '1014', 1014, false, 488315.1469, 3777416.2040, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001015'::uuid, '1015', 1015, false, 488319.3916, 3777417.4247, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001016'::uuid, '1016', 1016, false, 488323.6363, 3777418.6453, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001017'::uuid, '1017', 1017, false, 488327.8810, 3777419.8660, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001018'::uuid, '1018', 1018, false, 488332.1257, 3777421.0867, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001019'::uuid, '1019', 1019, false, 488336.3704, 3777422.3074, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001020'::uuid, '1020', 1020, false, 488340.6151, 3777423.5280, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001021'::uuid, '1021', 1021, false, 488344.8598, 3777424.7487, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001022'::uuid, '1022', 1022, false, 488349.1045, 3777425.9694, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001023'::uuid, '1023', 1023, false, 488353.3492, 3777427.1900, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001024'::uuid, '1024', 1024, false, 488357.5939, 3777428.4107, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001025'::uuid, '1025', 1025, false, 488361.8386, 3777429.6314, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001026'::uuid, '1026', 1026, false, 488366.0833, 3777430.8520, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001027'::uuid, '1027', 1027, false, 488296.3982, 3777409.4857, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001028'::uuid, '1028', 1028, false, 488300.6429, 3777410.7063, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001029'::uuid, '1029', 1029, false, 488304.8875, 3777411.9270, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001030'::uuid, '1030', 1030, false, 488309.1322, 3777413.1477, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001031'::uuid, '1031', 1031, false, 488313.3769, 3777414.3683, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001032'::uuid, '1032', 1032, false, 488317.6216, 3777415.5890, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001033'::uuid, '1033', 1033, false, 488321.8663, 3777416.8097, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001034'::uuid, '1034', 1034, false, 488326.1110, 3777418.0303, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001035'::uuid, '1035', 1035, false, 488330.3557, 3777419.2510, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001036'::uuid, '1036', 1036, false, 488334.6004, 3777420.4717, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001037'::uuid, '1037', 1037, false, 488338.8451, 3777421.6923, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001038'::uuid, '1038', 1038, false, 488343.0898, 3777422.9130, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001039'::uuid, '1039', 1039, false, 488347.3345, 3777424.1337, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001040'::uuid, '1040', 1040, false, 488351.5792, 3777425.3544, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001041'::uuid, '1041', 1041, false, 488355.8239, 3777426.5750, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001042'::uuid, '1042', 1042, false, 488360.0686, 3777427.7957, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001043'::uuid, '1043', 1043, false, 488364.3133, 3777429.0164, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001044'::uuid, '1044', 1044, false, 488368.5580, 3777430.2370, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001045'::uuid, '1045', 1045, false, 488294.6282, 3777407.6500, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001046'::uuid, '1046', 1046, false, 488298.8729, 3777408.8707, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001047'::uuid, '1047', 1047, false, 488303.1176, 3777410.0913, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001048'::uuid, '1048', 1048, false, 488307.3623, 3777411.3120, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001049'::uuid, '1049', 1049, false, 488311.6070, 3777412.5327, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001050'::uuid, '1050', 1050, false, 488315.8517, 3777413.7533, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001051'::uuid, '1051', 1051, false, 488320.0964, 3777414.9740, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001052'::uuid, '1052', 1052, false, 488324.3411, 3777416.1947, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001053'::uuid, '1053', 1053, false, 488328.5858, 3777417.4153, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001054'::uuid, '1054', 1054, false, 488332.8305, 3777418.6360, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001055'::uuid, '1055', 1055, false, 488337.0752, 3777419.8567, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001056'::uuid, '1056', 1056, false, 488341.3199, 3777421.0773, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001057'::uuid, '1057', 1057, false, 488345.5646, 3777422.2980, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001058'::uuid, '1058', 1058, false, 488349.8093, 3777423.5187, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001059'::uuid, '1059', 1059, false, 488354.0540, 3777424.7393, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001060'::uuid, '1060', 1060, false, 488358.2987, 3777425.9600, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001061'::uuid, '1061', 1061, false, 488362.5434, 3777427.1807, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001062'::uuid, '1062', 1062, false, 488366.7881, 3777428.4014, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001063'::uuid, '1063', 1063, false, 488297.1029, 3777407.0350, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001064'::uuid, '1064', 1064, false, 488301.3476, 3777408.2556, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001065'::uuid, '1065', 1065, false, 488305.5923, 3777409.4763, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001066'::uuid, '1066', 1066, false, 488309.8370, 3777410.6970, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001067'::uuid, '1067', 1067, false, 488314.0817, 3777411.9177, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001068'::uuid, '1068', 1068, false, 488318.3264, 3777413.1383, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001069'::uuid, '1069', 1069, false, 488322.5711, 3777414.3590, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001070'::uuid, '1070', 1070, false, 488326.8158, 3777415.5797, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001071'::uuid, '1071', 1071, false, 488331.0605, 3777416.8003, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001072'::uuid, '1072', 1072, false, 488335.3052, 3777418.0210, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001073'::uuid, '1073', 1073, false, 488339.5499, 3777419.2417, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001074'::uuid, '1074', 1074, false, 488343.7946, 3777420.4623, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001075'::uuid, '1075', 1075, false, 488348.0393, 3777421.6830, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001076'::uuid, '1076', 1076, false, 488352.2840, 3777422.9037, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001077'::uuid, '1077', 1077, false, 488356.5287, 3777424.1243, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001078'::uuid, '1078', 1078, false, 488360.7734, 3777425.3450, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001079'::uuid, '1079', 1079, false, 488365.0181, 3777426.5657, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001080'::uuid, '1080', 1080, false, 488369.2628, 3777427.7864, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001081'::uuid, '1081', 1081, false, 488295.3329, 3777405.1993, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001082'::uuid, '1082', 1082, false, 488299.5776, 3777406.4200, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001083'::uuid, '1083', 1083, false, 488303.8223, 3777407.6406, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001084'::uuid, '1084', 1084, false, 488308.0670, 3777408.8613, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001085'::uuid, '1085', 1085, false, 488312.3117, 3777410.0820, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001086'::uuid, '1086', 1086, false, 488316.5564, 3777411.3027, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001087'::uuid, '1087', 1087, false, 488320.8011, 3777412.5233, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001088'::uuid, '1088', 1088, false, 488325.0458, 3777413.7440, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001089'::uuid, '1089', 1089, false, 488329.2905, 3777414.9647, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001090'::uuid, '1090', 1090, false, 488333.5352, 3777416.1853, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001091'::uuid, '1091', 1091, false, 488337.7799, 3777417.4060, '2026-09-04'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001092'::uuid, '1092', 1092, false, 488342.0246, 3777418.6267, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001093'::uuid, '1093', 1093, false, 488346.2693, 3777419.8473, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001094'::uuid, '1094', 1094, false, 488350.5140, 3777421.0680, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001095'::uuid, '1095', 1095, false, 488354.7587, 3777422.2887, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001096'::uuid, '1096', 1096, false, 488359.0034, 3777423.5093, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001097'::uuid, '1097', 1097, false, 488363.2481, 3777424.7300, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001098'::uuid, '1098', 1098, false, 488367.4928, 3777425.9507, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001099'::uuid, '1099', 1099, false, 488297.8077, 3777404.5843, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001100'::uuid, '1100', 1100, false, 488302.0524, 3777405.8050, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001101'::uuid, '1101', 1101, false, 488306.2971, 3777407.0256, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001102'::uuid, '1102', 1102, false, 488310.5418, 3777408.2463, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001103'::uuid, '1103', 1103, false, 488314.7865, 3777409.4670, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001104'::uuid, '1104', 1104, false, 488319.0312, 3777410.6876, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001105'::uuid, '1105', 1105, false, 488323.2759, 3777411.9083, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001106'::uuid, '1106', 1106, false, 488327.5205, 3777413.1290, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001107'::uuid, '1107', 1107, false, 488331.7652, 3777414.3497, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001108'::uuid, '1108', 1108, false, 488336.0099, 3777415.5703, '2026-09-05'::date, 'daily_report', 'Named again on 2026-09-11; the first report (2026-09-05) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001109'::uuid, '1109', 1109, false, 488340.2546, 3777416.7910, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001110'::uuid, '1110', 1110, false, 488344.4993, 3777418.0117, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001111'::uuid, '1111', 1111, false, 488348.7440, 3777419.2323, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001112'::uuid, '1112', 1112, false, 488352.9887, 3777420.4530, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001113'::uuid, '1113', 1113, false, 488357.2334, 3777421.6737, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001114'::uuid, '1114', 1114, false, 488361.4781, 3777422.8943, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001115'::uuid, '1115', 1115, false, 488365.7228, 3777424.1150, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001116'::uuid, '1116', 1116, false, 488369.9675, 3777425.3357, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001117'::uuid, '1117', 1117, false, 488296.0377, 3777402.7486, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001118'::uuid, '1118', 1118, false, 488300.2824, 3777403.9693, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001119'::uuid, '1119', 1119, false, 488304.5271, 3777405.1900, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001120'::uuid, '1120', 1120, false, 488308.7718, 3777406.4106, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001121'::uuid, '1121', 1121, false, 488313.0165, 3777407.6313, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001122'::uuid, '1122', 1122, false, 488317.2612, 3777408.8520, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001123'::uuid, '1123', 1123, false, 488321.5059, 3777410.0726, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001124'::uuid, '1124', 1124, false, 488325.7506, 3777411.2933, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001125'::uuid, '1125', 1125, false, 488329.9953, 3777412.5140, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001126'::uuid, '1126', 1126, false, 488334.2400, 3777413.7346, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001127'::uuid, '1127', 1127, false, 488338.4847, 3777414.9553, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001128'::uuid, '1128', 1128, false, 488342.7294, 3777416.1760, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001129'::uuid, '1129', 1129, false, 488346.9741, 3777417.3967, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001130'::uuid, '1130', 1130, false, 488351.2188, 3777418.6173, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001131'::uuid, '1131', 1131, false, 488355.4635, 3777419.8380, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001132'::uuid, '1132', 1132, false, 488359.7082, 3777421.0587, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001133'::uuid, '1133', 1133, false, 488363.9529, 3777422.2793, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001134'::uuid, '1134', 1134, false, 488368.1976, 3777423.5000, '2026-08-29'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001135'::uuid, '1135', 1135, false, 488298.5124, 3777402.1336, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001136'::uuid, '1136', 1136, false, 488302.7571, 3777403.3543, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001137'::uuid, '1137', 1137, false, 488307.0018, 3777404.5750, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001138'::uuid, '1138', 1138, false, 488311.2465, 3777405.7956, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001139'::uuid, '1139', 1139, false, 488315.4912, 3777407.0163, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001140'::uuid, '1140', 1140, false, 488319.7359, 3777408.2370, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001141'::uuid, '1141', 1141, false, 488323.9806, 3777409.4576, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001142'::uuid, '1142', 1142, false, 488328.2253, 3777410.6783, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001143'::uuid, '1143', 1143, false, 488332.4700, 3777411.8990, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001144'::uuid, '1144', 1144, false, 488336.7147, 3777413.1196, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001145'::uuid, '1145', 1145, false, 488340.9594, 3777414.3403, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001146'::uuid, '1146', 1146, false, 488345.2041, 3777415.5610, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001147'::uuid, '1147', 1147, false, 488349.4488, 3777416.7817, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001148'::uuid, '1148', 1148, false, 488353.6935, 3777418.0023, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001149'::uuid, '1149', 1149, false, 488357.9382, 3777419.2230, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001150'::uuid, '1150', 1150, false, 488362.1829, 3777420.4437, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001151'::uuid, '1151', 1151, false, 488366.4276, 3777421.6643, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001152'::uuid, '1152', 1152, false, 488370.6723, 3777422.8850, '2026-09-19'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001153'::uuid, '1153', 1153, false, 488296.7424, 3777400.2979, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001154'::uuid, '1154', 1154, false, 488300.9871, 3777401.5186, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001155'::uuid, '1155', 1155, false, 488305.2318, 3777402.7393, '2026-09-11'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001156'::uuid, '1156', 1156, false, 488309.4765, 3777403.9600, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001157'::uuid, '1157', 1157, false, 488313.7212, 3777405.1806, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001158'::uuid, '1158', 1158, false, 488317.9659, 3777406.4013, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001159'::uuid, '1159', 1159, false, 488322.2106, 3777407.6220, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001160'::uuid, '1160', 1160, false, 488326.4553, 3777408.8426, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001161'::uuid, '1161', 1161, false, 488330.7000, 3777410.0633, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001162'::uuid, '1162', 1162, false, 488334.9447, 3777411.2840, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001163'::uuid, '1163', 1163, false, 488339.1894, 3777412.5046, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001164'::uuid, '1164', 1164, false, 488343.4341, 3777413.7253, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001165'::uuid, '1165', 1165, false, 488347.6788, 3777414.9460, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001166'::uuid, '1166', 1166, false, 488351.9235, 3777416.1666, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001167'::uuid, '1167', 1167, false, 488356.1682, 3777417.3873, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001168'::uuid, '1168', 1168, false, 488360.4129, 3777418.6080, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001169'::uuid, '1169', 1169, false, 488364.6576, 3777419.8287, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001170'::uuid, '1170', 1170, false, 488368.9023, 3777421.0493, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001171'::uuid, '1171', 1171, false, 488299.2172, 3777399.6829, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001172'::uuid, '1172', 1172, false, 488303.4619, 3777400.9036, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001173'::uuid, '1173', 1173, false, 488307.7066, 3777402.1243, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001174'::uuid, '1174', 1174, false, 488311.9513, 3777403.3450, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001175'::uuid, '1175', 1175, false, 488316.1960, 3777404.5656, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001176'::uuid, '1176', 1176, false, 488320.4407, 3777405.7863, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001177'::uuid, '1177', 1177, false, 488324.6854, 3777407.0070, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001178'::uuid, '1178', 1178, false, 488328.9301, 3777408.2276, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001179'::uuid, '1179', 1179, false, 488333.1748, 3777409.4483, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001180'::uuid, '1180', 1180, false, 488337.4195, 3777410.6690, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001181'::uuid, '1181', 1181, false, 488341.6642, 3777411.8896, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001182'::uuid, '1182', 1182, false, 488345.9089, 3777413.1103, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001183'::uuid, '1183', 1183, false, 488350.1536, 3777414.3310, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001184'::uuid, '1184', 1184, false, 488354.3982, 3777415.5516, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001185'::uuid, '1185', 1185, false, 488358.6429, 3777416.7723, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001186'::uuid, '1186', 1186, false, 488362.8876, 3777417.9930, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001187'::uuid, '1187', 1187, false, 488367.1323, 3777419.2136, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001188'::uuid, '1188', 1188, false, 488371.3770, 3777420.4343, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001189'::uuid, '1189', 1189, false, 488297.4472, 3777397.8473, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001190'::uuid, '1190', 1190, false, 488301.6919, 3777399.0679, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001191'::uuid, '1191', 1191, false, 488305.9366, 3777400.2886, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001192'::uuid, '1192', 1192, false, 488310.1813, 3777401.5093, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001193'::uuid, '1193', 1193, false, 488314.4260, 3777402.7299, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001194'::uuid, '1194', 1194, false, 488318.6707, 3777403.9506, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001195'::uuid, '1195', 1195, false, 488322.9154, 3777405.1713, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001196'::uuid, '1196', 1196, false, 488327.1601, 3777406.3920, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001197'::uuid, '1197', 1197, false, 488331.4048, 3777407.6126, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001198'::uuid, '1198', 1198, false, 488335.6495, 3777408.8333, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001199'::uuid, '1199', 1199, false, 488339.8942, 3777410.0540, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001200'::uuid, '1200', 1200, false, 488344.1389, 3777411.2746, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL)
) AS c (id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_columns (id, work_id, project_id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
SELECT c.id, w.id, w.project_id, c.label, c.column_no, c.is_trial, c.easting, c.northing, c.installed_on, c.date_source, c.date_note, c.depth_egl_m, c.length_m, c.stone_buckets, c.stone_m3, c.sheet_ref
FROM (VALUES
  ('05c00000-0000-4000-8001-000000001201'::uuid, '1201', 1201, false, 488348.3836, 3777412.4953, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001202'::uuid, '1202', 1202, false, 488352.6283, 3777413.7160, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001203'::uuid, '1203', 1203, false, 488356.8730, 3777414.9366, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001204'::uuid, '1204', 1204, false, 488361.1177, 3777416.1573, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001205'::uuid, '1205', 1205, false, 488365.3624, 3777417.3780, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001206'::uuid, '1206', 1206, false, 488369.6071, 3777418.5986, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001207'::uuid, '1207', 1207, false, 488299.9219, 3777397.2323, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001208'::uuid, '1208', 1208, false, 488304.1666, 3777398.4529, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001209'::uuid, '1209', 1209, false, 488308.4113, 3777399.6736, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001210'::uuid, '1210', 1210, false, 488312.6560, 3777400.8943, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001211'::uuid, '1211', 1211, false, 488316.9007, 3777402.1149, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001212'::uuid, '1212', 1212, false, 488321.1454, 3777403.3356, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001213'::uuid, '1213', 1213, false, 488325.3901, 3777404.5563, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001214'::uuid, '1214', 1214, false, 488329.6348, 3777405.7770, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001215'::uuid, '1215', 1215, false, 488333.8795, 3777406.9976, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001216'::uuid, '1216', 1216, false, 488338.1242, 3777408.2183, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001217'::uuid, '1217', 1217, false, 488342.3689, 3777409.4390, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001218'::uuid, '1218', 1218, false, 488346.6136, 3777410.6596, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001219'::uuid, '1219', 1219, false, 488350.8583, 3777411.8803, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001220'::uuid, '1220', 1220, false, 488355.1030, 3777413.1010, '2026-09-01'::date, 'daily_report', 'Named again on 2026-09-12; the first report (2026-09-01) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001221'::uuid, '1221', 1221, false, 488359.3477, 3777414.3216, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001222'::uuid, '1222', 1222, false, 488363.5924, 3777415.5423, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001223'::uuid, '1223', 1223, false, 488367.8371, 3777416.7630, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001224'::uuid, '1224', 1224, false, 488372.0818, 3777417.9836, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001225'::uuid, '1225', 1225, false, 488298.1519, 3777395.3966, '2026-09-12'::date, 'daily_report', 'Named again on 2026-09-18; the first report (2026-09-12) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001226'::uuid, '1226', 1226, false, 488302.3966, 3777396.6173, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001227'::uuid, '1227', 1227, false, 488306.6413, 3777397.8379, '2026-09-12'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001228'::uuid, '1228', 1228, false, 488310.8860, 3777399.0586, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001229'::uuid, '1229', 1229, false, 488315.1307, 3777400.2793, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001230'::uuid, '1230', 1230, false, 488319.3754, 3777401.4999, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001231'::uuid, '1231', 1231, false, 488323.6201, 3777402.7206, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001232'::uuid, '1232', 1232, false, 488327.8648, 3777403.9413, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001233'::uuid, '1233', 1233, false, 488332.1095, 3777405.1619, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001234'::uuid, '1234', 1234, false, 488336.3542, 3777406.3826, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001235'::uuid, '1235', 1235, false, 488340.5989, 3777407.6033, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001236'::uuid, '1236', 1236, false, 488344.8436, 3777408.8240, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001237'::uuid, '1237', 1237, false, 488349.0883, 3777410.0446, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001238'::uuid, '1238', 1238, false, 488353.3330, 3777411.2653, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001239'::uuid, '1239', 1239, false, 488357.5777, 3777412.4860, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001240'::uuid, '1240', 1240, false, 488361.8224, 3777413.7066, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001241'::uuid, '1241', 1241, false, 488366.0671, 3777414.9273, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001242'::uuid, '1242', 1242, false, 488370.3118, 3777416.1480, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001243'::uuid, '1243', 1243, false, 488300.6267, 3777394.7816, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001244'::uuid, '1244', 1244, false, 488304.8714, 3777396.0023, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001245'::uuid, '1245', 1245, false, 488309.1161, 3777397.2229, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001246'::uuid, '1246', 1246, false, 488313.3608, 3777398.4436, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001247'::uuid, '1247', 1247, false, 488317.6055, 3777399.6643, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001248'::uuid, '1248', 1248, false, 488321.8502, 3777400.8849, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001249'::uuid, '1249', 1249, false, 488326.0949, 3777402.1056, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001250'::uuid, '1250', 1250, false, 488330.3396, 3777403.3263, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001251'::uuid, '1251', 1251, false, 488334.5843, 3777404.5469, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001252'::uuid, '1252', 1252, false, 488338.8290, 3777405.7676, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001253'::uuid, '1253', 1253, false, 488343.0737, 3777406.9883, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001254'::uuid, '1254', 1254, false, 488347.3184, 3777408.2089, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001255'::uuid, '1255', 1255, false, 488351.5631, 3777409.4296, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001256'::uuid, '1256', 1256, false, 488355.8078, 3777410.6503, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001257'::uuid, '1257', 1257, false, 488360.0525, 3777411.8710, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001258'::uuid, '1258', 1258, false, 488364.2972, 3777413.0916, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001259'::uuid, '1259', 1259, false, 488368.5419, 3777414.3123, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001260'::uuid, '1260', 1260, false, 488372.7866, 3777415.5330, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001261'::uuid, '1261', 1261, false, 488298.8567, 3777392.9459, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001262'::uuid, '1262', 1262, false, 488303.1014, 3777394.1666, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001263'::uuid, '1263', 1263, false, 488307.3461, 3777395.3873, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001264'::uuid, '1264', 1264, false, 488311.5908, 3777396.6079, '2026-09-10'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001265'::uuid, '1265', 1265, false, 488315.8355, 3777397.8286, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001266'::uuid, '1266', 1266, false, 488320.0802, 3777399.0493, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001267'::uuid, '1267', 1267, false, 488324.3249, 3777400.2699, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001268'::uuid, '1268', 1268, false, 488328.5696, 3777401.4906, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001269'::uuid, '1269', 1269, false, 488332.8143, 3777402.7113, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001270'::uuid, '1270', 1270, false, 488337.0590, 3777403.9319, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001271'::uuid, '1271', 1271, false, 488341.3037, 3777405.1526, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001272'::uuid, '1272', 1272, false, 488345.5484, 3777406.3733, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001273'::uuid, '1273', 1273, false, 488349.7931, 3777407.5939, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001274'::uuid, '1274', 1274, false, 488354.0378, 3777408.8146, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001275'::uuid, '1275', 1275, false, 488358.2825, 3777410.0353, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001276'::uuid, '1276', 1276, false, 488362.5272, 3777411.2560, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001277'::uuid, '1277', 1277, false, 488366.7719, 3777412.4766, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001278'::uuid, '1278', 1278, false, 488371.0166, 3777413.6973, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001279'::uuid, '1279', 1279, false, 488301.3314, 3777392.3309, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001280'::uuid, '1280', 1280, false, 488305.5761, 3777393.5516, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001281'::uuid, '1281', 1281, false, 488309.8208, 3777394.7722, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001282'::uuid, '1282', 1282, false, 488314.0655, 3777395.9929, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001283'::uuid, '1283', 1283, false, 488318.3102, 3777397.2136, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001284'::uuid, '1284', 1284, false, 488322.5549, 3777398.4343, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001285'::uuid, '1285', 1285, false, 488326.7996, 3777399.6549, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001286'::uuid, '1286', 1286, false, 488331.0443, 3777400.8756, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001287'::uuid, '1287', 1287, false, 488335.2890, 3777402.0963, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001288'::uuid, '1288', 1288, false, 488339.5337, 3777403.3169, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001289'::uuid, '1289', 1289, false, 488343.7784, 3777404.5376, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001290'::uuid, '1290', 1290, false, 488348.0231, 3777405.7583, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001291'::uuid, '1291', 1291, false, 488352.2678, 3777406.9789, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001292'::uuid, '1292', 1292, false, 488356.5125, 3777408.1996, '2026-09-01'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001293'::uuid, '1293', 1293, false, 488360.7572, 3777409.4203, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001294'::uuid, '1294', 1294, false, 488365.0019, 3777410.6409, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001295'::uuid, '1295', 1295, false, 488369.2466, 3777411.8616, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001296'::uuid, '1296', 1296, false, 488373.4913, 3777413.0823, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001297'::uuid, '1297', 1297, false, 488299.5615, 3777390.4952, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001298'::uuid, '1298', 1298, false, 488303.8062, 3777391.7159, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001299'::uuid, '1299', 1299, false, 488308.0509, 3777392.9366, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001300'::uuid, '1300', 1300, false, 488312.2956, 3777394.1572, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001301'::uuid, '1301', 1301, false, 488316.5402, 3777395.3779, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001302'::uuid, '1302', 1302, false, 488320.7849, 3777396.5986, '2026-09-16'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001303'::uuid, '1303', 1303, false, 488325.0296, 3777397.8193, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001304'::uuid, '1304', 1304, false, 488329.2743, 3777399.0399, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001305'::uuid, '1305', 1305, false, 488333.5190, 3777400.2606, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001306'::uuid, '1306', 1306, false, 488337.7637, 3777401.4813, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001307'::uuid, '1307', 1307, false, 488342.0084, 3777402.7019, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001308'::uuid, '1308', 1308, false, 488346.2531, 3777403.9226, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001309'::uuid, '1309', 1309, false, 488350.4978, 3777405.1433, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001310'::uuid, '1310', 1310, false, 488354.7425, 3777406.3639, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001311'::uuid, '1311', 1311, false, 488358.9872, 3777407.5846, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001312'::uuid, '1312', 1312, false, 488363.2319, 3777408.8053, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001313'::uuid, '1313', 1313, false, 488367.4766, 3777410.0259, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001314'::uuid, '1314', 1314, false, 488371.7213, 3777411.2466, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001315'::uuid, '1315', 1315, false, 488302.0362, 3777389.8802, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001316'::uuid, '1316', 1316, false, 488306.2809, 3777391.1009, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001317'::uuid, '1317', 1317, false, 488310.5256, 3777392.3216, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001318'::uuid, '1318', 1318, false, 488314.7703, 3777393.5422, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001319'::uuid, '1319', 1319, false, 488319.0150, 3777394.7629, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001320'::uuid, '1320', 1320, false, 488323.2597, 3777395.9836, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001321'::uuid, '1321', 1321, false, 488327.5044, 3777397.2042, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001322'::uuid, '1322', 1322, false, 488331.7491, 3777398.4249, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001323'::uuid, '1323', 1323, false, 488335.9938, 3777399.6456, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001324'::uuid, '1324', 1324, false, 488340.2385, 3777400.8663, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001325'::uuid, '1325', 1325, false, 488344.4832, 3777402.0869, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001326'::uuid, '1326', 1326, false, 488348.7279, 3777403.3076, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001327'::uuid, '1327', 1327, false, 488352.9726, 3777404.5283, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001328'::uuid, '1328', 1328, false, 488357.2173, 3777405.7489, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001329'::uuid, '1329', 1329, false, 488361.4620, 3777406.9696, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001330'::uuid, '1330', 1330, false, 488365.7067, 3777408.1903, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001331'::uuid, '1331', 1331, false, 488369.9514, 3777409.4109, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001332'::uuid, '1332', 1332, false, 488374.1961, 3777410.6316, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001333'::uuid, '1333', 1333, false, 488300.2662, 3777388.0446, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001334'::uuid, '1334', 1334, false, 488304.5109, 3777389.2652, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001335'::uuid, '1335', 1335, false, 488308.7556, 3777390.4859, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001336'::uuid, '1336', 1336, false, 488313.0003, 3777391.7066, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001337'::uuid, '1337', 1337, false, 488317.2450, 3777392.9272, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001338'::uuid, '1338', 1338, false, 488321.4897, 3777394.1479, '2026-09-16'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001339'::uuid, '1339', 1339, false, 488325.7344, 3777395.3686, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001340'::uuid, '1340', 1340, false, 488329.9791, 3777396.5892, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001341'::uuid, '1341', 1341, false, 488334.2238, 3777397.8099, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001342'::uuid, '1342', 1342, false, 488338.4685, 3777399.0306, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001343'::uuid, '1343', 1343, false, 488342.7132, 3777400.2513, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001344'::uuid, '1344', 1344, false, 488346.9579, 3777401.4719, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001345'::uuid, '1345', 1345, false, 488351.2026, 3777402.6926, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001346'::uuid, '1346', 1346, false, 488355.4473, 3777403.9133, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001347'::uuid, '1347', 1347, false, 488359.6920, 3777405.1339, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001348'::uuid, '1348', 1348, false, 488363.9367, 3777406.3546, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001349'::uuid, '1349', 1349, false, 488368.1814, 3777407.5753, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001350'::uuid, '1350', 1350, false, 488372.4261, 3777408.7959, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001351'::uuid, '1351', 1351, false, 488302.7409, 3777387.4296, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001352'::uuid, '1352', 1352, false, 488306.9856, 3777388.6502, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001353'::uuid, '1353', 1353, false, 488311.2303, 3777389.8709, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001354'::uuid, '1354', 1354, false, 488315.4750, 3777391.0916, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001355'::uuid, '1355', 1355, false, 488319.7197, 3777392.3122, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001356'::uuid, '1356', 1356, false, 488323.9644, 3777393.5329, '2026-09-16'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001357'::uuid, '1357', 1357, false, 488328.2091, 3777394.7536, '2026-09-08'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001358'::uuid, '1358', 1358, false, 488332.4538, 3777395.9742, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001359'::uuid, '1359', 1359, false, 488336.6985, 3777397.1949, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001360'::uuid, '1360', 1360, false, 488340.9432, 3777398.4156, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001361'::uuid, '1361', 1361, false, 488345.1879, 3777399.6362, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001362'::uuid, '1362', 1362, false, 488349.4326, 3777400.8569, '2026-09-05'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001363'::uuid, '1363', 1363, false, 488353.6773, 3777402.0776, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001364'::uuid, '1364', 1364, false, 488357.9220, 3777403.2983, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001365'::uuid, '1365', 1365, false, 488362.1667, 3777404.5189, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001366'::uuid, '1366', 1366, false, 488366.4114, 3777405.7396, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001367'::uuid, '1367', 1367, false, 488370.6561, 3777406.9603, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001368'::uuid, '1368', 1368, false, 488374.9008, 3777408.1809, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001369'::uuid, '1369', 1369, false, 488300.9710, 3777385.5939, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001370'::uuid, '1370', 1370, false, 488305.2157, 3777386.8146, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001371'::uuid, '1371', 1371, false, 488309.4604, 3777388.0352, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001372'::uuid, '1372', 1372, false, 488313.7051, 3777389.2559, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001373'::uuid, '1373', 1373, false, 488317.9498, 3777390.4766, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001374'::uuid, '1374', 1374, false, 488322.1945, 3777391.6972, '2026-09-16'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001375'::uuid, '1375', 1375, false, 488326.4392, 3777392.9179, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001376'::uuid, '1376', 1376, false, 488330.6839, 3777394.1386, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001377'::uuid, '1377', 1377, false, 488334.9286, 3777395.3592, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001378'::uuid, '1378', 1378, false, 488339.1732, 3777396.5799, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001379'::uuid, '1379', 1379, false, 488343.4179, 3777397.8006, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001380'::uuid, '1380', 1380, false, 488347.6626, 3777399.0212, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001381'::uuid, '1381', 1381, false, 488351.9073, 3777400.2419, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001382'::uuid, '1382', 1382, false, 488356.1520, 3777401.4626, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001383'::uuid, '1383', 1383, false, 488360.3967, 3777402.6832, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001384'::uuid, '1384', 1384, false, 488364.6414, 3777403.9039, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001385'::uuid, '1385', 1385, false, 488368.8861, 3777405.1246, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001386'::uuid, '1386', 1386, false, 488373.1308, 3777406.3453, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001387'::uuid, '1387', 1387, false, 488303.4457, 3777384.9789, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001388'::uuid, '1388', 1388, false, 488307.6904, 3777386.1995, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001389'::uuid, '1389', 1389, false, 488311.9351, 3777387.4202, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001390'::uuid, '1390', 1390, false, 488316.1798, 3777388.6409, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001391'::uuid, '1391', 1391, false, 488320.4245, 3777389.8616, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001392'::uuid, '1392', 1392, false, 488324.6692, 3777391.0822, '2026-09-16'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001393'::uuid, '1393', 1393, false, 488328.9139, 3777392.3029, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001394'::uuid, '1394', 1394, false, 488333.1586, 3777393.5236, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001395'::uuid, '1395', 1395, false, 488337.4033, 3777394.7442, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001396'::uuid, '1396', 1396, false, 488341.6480, 3777395.9649, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001397'::uuid, '1397', 1397, false, 488345.8927, 3777397.1856, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001398'::uuid, '1398', 1398, false, 488350.1374, 3777398.4062, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001399'::uuid, '1399', 1399, false, 488354.3821, 3777399.6269, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001400'::uuid, '1400', 1400, false, 488358.6268, 3777400.8476, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001401'::uuid, '1401', 1401, false, 488362.8715, 3777402.0682, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001402'::uuid, '1402', 1402, false, 488367.1162, 3777403.2889, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001403'::uuid, '1403', 1403, false, 488371.3609, 3777404.5096, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001404'::uuid, '1404', 1404, false, 488375.6056, 3777405.7303, '2026-08-30'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001405'::uuid, '1405', 1405, false, 488301.6757, 3777383.1432, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001406'::uuid, '1406', 1406, false, 488305.9204, 3777384.3639, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001407'::uuid, '1407', 1407, false, 488310.1651, 3777385.5845, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001408'::uuid, '1408', 1408, false, 488314.4098, 3777386.8052, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001409'::uuid, '1409', 1409, false, 488318.6545, 3777388.0259, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001410'::uuid, '1410', 1410, false, 488322.8992, 3777389.2465, '2026-09-18'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001411'::uuid, '1411', 1411, false, 488327.1439, 3777390.4672, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001412'::uuid, '1412', 1412, false, 488331.3886, 3777391.6879, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001413'::uuid, '1413', 1413, false, 488335.6333, 3777392.9086, '2026-09-09'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001414'::uuid, '1414', 1414, false, 488339.8780, 3777394.1292, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001415'::uuid, '1415', 1415, false, 488344.1227, 3777395.3499, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001416'::uuid, '1416', 1416, false, 488348.3674, 3777396.5706, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001417'::uuid, '1417', 1417, false, 488352.6121, 3777397.7912, '2026-09-07'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001418'::uuid, '1418', 1418, false, 488356.8568, 3777399.0119, '2026-09-02'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001419'::uuid, '1419', 1419, false, 488361.1015, 3777400.2326, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001420'::uuid, '1420', 1420, false, 488365.3462, 3777401.4532, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001421'::uuid, '1421', 1421, false, 488369.5909, 3777402.6739, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001422'::uuid, '1422', 1422, false, 488373.8356, 3777403.8946, '2026-08-31'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001423'::uuid, '1423', 1423, false, 488304.1504, 3777382.5282, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001424'::uuid, '1424', 1424, false, 488308.3951, 3777383.7489, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001425'::uuid, '1425', 1425, false, 488312.6398, 3777384.9695, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001426'::uuid, '1426', 1426, false, 488316.8845, 3777386.1902, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001427'::uuid, '1427', 1427, false, 488321.1292, 3777387.4109, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001428'::uuid, '1428', 1428, false, 488325.3739, 3777388.6315, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001429'::uuid, '1429', 1429, false, 488329.6186, 3777389.8522, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001430'::uuid, '1430', 1430, false, 488333.8633, 3777391.0729, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001431'::uuid, '1431', 1431, false, 488338.1080, 3777392.2936, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001432'::uuid, '1432', 1432, false, 488342.3527, 3777393.5142, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001433'::uuid, '1433', 1433, false, 488346.5974, 3777394.7349, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001434'::uuid, '1434', 1434, false, 488350.8421, 3777395.9556, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001435'::uuid, '1435', 1435, false, 488355.0868, 3777397.1762, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001436'::uuid, '1436', 1436, false, 488359.3315, 3777398.3969, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001437'::uuid, '1437', 1437, false, 488363.5762, 3777399.6176, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001438'::uuid, '1438', 1438, false, 488367.8209, 3777400.8382, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001439'::uuid, '1439', 1439, false, 488372.0656, 3777402.0589, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001440'::uuid, '1440', 1440, false, 488376.3103, 3777403.2796, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001441'::uuid, '1441', 1441, false, 488302.3805, 3777380.6925, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001442'::uuid, '1442', 1442, false, 488306.6252, 3777381.9132, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001443'::uuid, '1443', 1443, false, 488310.8699, 3777383.1339, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001444'::uuid, '1444', 1444, false, 488315.1146, 3777384.3545, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001445'::uuid, '1445', 1445, false, 488319.3593, 3777385.5752, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001446'::uuid, '1446', 1446, false, 488323.6040, 3777386.7959, '2026-09-25'::date, 'daily_report', 'Named again on 2026-09-26; the first report (2026-09-25) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001447'::uuid, '1447', 1447, false, 488327.8487, 3777388.0165, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001448'::uuid, '1448', 1448, false, 488332.0934, 3777389.2372, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001449'::uuid, '1449', 1449, false, 488336.3381, 3777390.4579, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001450'::uuid, '1450', 1450, false, 488340.5828, 3777391.6785, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001451'::uuid, '1451', 1451, false, 488344.8275, 3777392.8992, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001452'::uuid, '1452', 1452, false, 488349.0722, 3777394.1199, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001453'::uuid, '1453', 1453, false, 488353.3169, 3777395.3406, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001454'::uuid, '1454', 1454, false, 488357.5616, 3777396.5612, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001455'::uuid, '1455', 1455, false, 488361.8063, 3777397.7819, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001456'::uuid, '1456', 1456, false, 488366.0509, 3777399.0026, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001457'::uuid, '1457', 1457, false, 488370.2956, 3777400.2232, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001458'::uuid, '1458', 1458, false, 488374.5403, 3777401.4439, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001459'::uuid, '1459', 1459, false, 488304.8552, 3777380.0775, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001460'::uuid, '1460', 1460, false, 488309.0999, 3777381.2982, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001461'::uuid, '1461', 1461, false, 488313.3446, 3777382.5189, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001462'::uuid, '1462', 1462, false, 488317.5893, 3777383.7395, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001463'::uuid, '1463', 1463, false, 488321.8340, 3777384.9602, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001464'::uuid, '1464', 1464, false, 488326.0787, 3777386.1809, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001465'::uuid, '1465', 1465, false, 488330.3234, 3777387.4015, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001466'::uuid, '1466', 1466, false, 488334.5681, 3777388.6222, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001467'::uuid, '1467', 1467, false, 488338.8128, 3777389.8429, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001468'::uuid, '1468', 1468, false, 488343.0575, 3777391.0635, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001469'::uuid, '1469', 1469, false, 488347.3022, 3777392.2842, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001470'::uuid, '1470', 1470, false, 488351.5469, 3777393.5049, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001471'::uuid, '1471', 1471, false, 488355.7916, 3777394.7255, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001472'::uuid, '1472', 1472, false, 488360.0363, 3777395.9462, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001473'::uuid, '1473', 1473, false, 488364.2810, 3777397.1669, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001474'::uuid, '1474', 1474, false, 488368.5257, 3777398.3876, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001475'::uuid, '1475', 1475, false, 488372.7704, 3777399.6082, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001476'::uuid, '1476', 1476, false, 488377.0151, 3777400.8289, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001477'::uuid, '1477', 1477, false, 488303.0852, 3777378.2418, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001478'::uuid, '1478', 1478, false, 488307.3299, 3777379.4625, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001479'::uuid, '1479', 1479, false, 488311.5746, 3777380.6832, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001480'::uuid, '1480', 1480, false, 488315.8193, 3777381.9039, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001481'::uuid, '1481', 1481, false, 488320.0640, 3777383.1245, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001482'::uuid, '1482', 1482, false, 488324.3087, 3777384.3452, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001483'::uuid, '1483', 1483, false, 488328.5534, 3777385.5659, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001484'::uuid, '1484', 1484, false, 488332.7981, 3777386.7865, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001485'::uuid, '1485', 1485, false, 488337.0428, 3777388.0072, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001486'::uuid, '1486', 1486, false, 488341.2875, 3777389.2279, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001487'::uuid, '1487', 1487, false, 488345.5322, 3777390.4485, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001488'::uuid, '1488', 1488, false, 488349.7769, 3777391.6692, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001489'::uuid, '1489', 1489, false, 488354.0216, 3777392.8899, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001490'::uuid, '1490', 1490, false, 488358.2663, 3777394.1105, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001491'::uuid, '1491', 1491, false, 488362.5110, 3777395.3312, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001492'::uuid, '1492', 1492, false, 488366.7557, 3777396.5519, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001493'::uuid, '1493', 1493, false, 488371.0004, 3777397.7726, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001494'::uuid, '1494', 1494, false, 488375.2451, 3777398.9932, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001495'::uuid, '1495', 1495, false, 488305.5599, 3777377.6268, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001496'::uuid, '1496', 1496, false, 488309.8046, 3777378.8475, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001497'::uuid, '1497', 1497, false, 488314.0493, 3777380.0682, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001498'::uuid, '1498', 1498, false, 488318.2940, 3777381.2889, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001499'::uuid, '1499', 1499, false, 488322.5387, 3777382.5095, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001500'::uuid, '1500', 1500, false, 488326.7834, 3777383.7302, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001501'::uuid, '1501', 1501, false, 488331.0281, 3777384.9509, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001502'::uuid, '1502', 1502, false, 488335.2728, 3777386.1715, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001503'::uuid, '1503', 1503, false, 488339.5175, 3777387.3922, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001504'::uuid, '1504', 1504, false, 488343.7622, 3777388.6129, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001505'::uuid, '1505', 1505, false, 488348.0069, 3777389.8335, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001506'::uuid, '1506', 1506, false, 488352.2516, 3777391.0542, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001507'::uuid, '1507', 1507, false, 488356.4963, 3777392.2749, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001508'::uuid, '1508', 1508, false, 488360.7410, 3777393.4955, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001509'::uuid, '1509', 1509, false, 488364.9857, 3777394.7162, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001510'::uuid, '1510', 1510, false, 488369.2304, 3777395.9369, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001511'::uuid, '1511', 1511, false, 488373.4751, 3777397.1575, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001512'::uuid, '1512', 1512, false, 488377.7198, 3777398.3782, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001513'::uuid, '1513', 1513, false, 488303.7900, 3777375.7912, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001514'::uuid, '1514', 1514, false, 488308.0347, 3777377.0118, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001515'::uuid, '1515', 1515, false, 488312.2794, 3777378.2325, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001516'::uuid, '1516', 1516, false, 488316.5241, 3777379.4532, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001517'::uuid, '1517', 1517, false, 488320.7688, 3777380.6738, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001518'::uuid, '1518', 1518, false, 488325.0135, 3777381.8945, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001519'::uuid, '1519', 1519, false, 488329.2582, 3777383.1152, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001520'::uuid, '1520', 1520, false, 488333.5029, 3777384.3359, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001521'::uuid, '1521', 1521, false, 488337.7476, 3777385.5565, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001522'::uuid, '1522', 1522, false, 488341.9923, 3777386.7772, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001523'::uuid, '1523', 1523, false, 488346.2370, 3777387.9979, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001524'::uuid, '1524', 1524, false, 488350.4817, 3777389.2185, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001525'::uuid, '1525', 1525, false, 488354.7264, 3777390.4392, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001526'::uuid, '1526', 1526, false, 488358.9711, 3777391.6599, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001527'::uuid, '1527', 1527, false, 488363.2158, 3777392.8805, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001528'::uuid, '1528', 1528, false, 488367.4605, 3777394.1012, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001529'::uuid, '1529', 1529, false, 488371.7052, 3777395.3219, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001530'::uuid, '1530', 1530, false, 488375.9499, 3777396.5425, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001531'::uuid, '1531', 1531, false, 488306.2647, 3777375.1762, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001532'::uuid, '1532', 1532, false, 488310.5094, 3777376.3968, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001533'::uuid, '1533', 1533, false, 488314.7541, 3777377.6175, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001534'::uuid, '1534', 1534, false, 488318.9988, 3777378.8382, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001535'::uuid, '1535', 1535, false, 488323.2435, 3777380.0588, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001536'::uuid, '1536', 1536, false, 488327.4882, 3777381.2795, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001537'::uuid, '1537', 1537, false, 488331.7329, 3777382.5002, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001538'::uuid, '1538', 1538, false, 488335.9776, 3777383.7208, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001539'::uuid, '1539', 1539, false, 488340.2223, 3777384.9415, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001540'::uuid, '1540', 1540, false, 488344.4670, 3777386.1622, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001541'::uuid, '1541', 1541, false, 488348.7117, 3777387.3829, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001542'::uuid, '1542', 1542, false, 488352.9564, 3777388.6035, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001543'::uuid, '1543', 1543, false, 488357.2011, 3777389.8242, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001544'::uuid, '1544', 1544, false, 488361.4458, 3777391.0449, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001545'::uuid, '1545', 1545, false, 488365.6905, 3777392.2655, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001546'::uuid, '1546', 1546, false, 488369.9352, 3777393.4862, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001547'::uuid, '1547', 1547, false, 488374.1799, 3777394.7069, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001548'::uuid, '1548', 1548, false, 488378.4246, 3777395.9275, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001549'::uuid, '1549', 1549, false, 488304.4947, 3777373.3405, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001550'::uuid, '1550', 1550, false, 488308.7394, 3777374.5612, '2026-09-23'::date, 'daily_report', 'Named again on 2026-09-27; the first report (2026-09-23) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001551'::uuid, '1551', 1551, false, 488312.9841, 3777375.7818, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001552'::uuid, '1552', 1552, false, 488317.2288, 3777377.0025, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001553'::uuid, '1553', 1553, false, 488321.4735, 3777378.2232, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001554'::uuid, '1554', 1554, false, 488325.7182, 3777379.4438, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001555'::uuid, '1555', 1555, false, 488329.9629, 3777380.6645, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001556'::uuid, '1556', 1556, false, 488334.2076, 3777381.8852, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001557'::uuid, '1557', 1557, false, 488338.4523, 3777383.1058, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001558'::uuid, '1558', 1558, false, 488342.6970, 3777384.3265, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001559'::uuid, '1559', 1559, false, 488346.9417, 3777385.5472, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001560'::uuid, '1560', 1560, false, 488351.1864, 3777386.7679, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001561'::uuid, '1561', 1561, false, 488355.4311, 3777387.9885, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001562'::uuid, '1562', 1562, false, 488359.6758, 3777389.2092, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001563'::uuid, '1563', 1563, false, 488363.9205, 3777390.4299, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001564'::uuid, '1564', 1564, false, 488368.1652, 3777391.6505, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001565'::uuid, '1565', 1565, false, 488372.4099, 3777392.8712, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001566'::uuid, '1566', 1566, false, 488376.6546, 3777394.0919, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001567'::uuid, '1567', 1567, false, 488306.9695, 3777372.7255, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001568'::uuid, '1568', 1568, false, 488311.2142, 3777373.9462, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001569'::uuid, '1569', 1569, false, 488315.4589, 3777375.1668, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001570'::uuid, '1570', 1570, false, 488319.7036, 3777376.3875, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001571'::uuid, '1571', 1571, false, 488323.9483, 3777377.6082, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001572'::uuid, '1572', 1572, false, 488328.1929, 3777378.8288, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001573'::uuid, '1573', 1573, false, 488332.4376, 3777380.0495, '2026-09-23'::date, 'daily_report', 'Named again on 2026-09-25; the first report (2026-09-23) is used.', NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001574'::uuid, '1574', 1574, false, 488336.6823, 3777381.2702, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001575'::uuid, '1575', 1575, false, 488340.9270, 3777382.4908, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001576'::uuid, '1576', 1576, false, 488345.1717, 3777383.7115, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001577'::uuid, '1577', 1577, false, 488349.4164, 3777384.9322, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001578'::uuid, '1578', 1578, false, 488353.6611, 3777386.1528, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001579'::uuid, '1579', 1579, false, 488357.9058, 3777387.3735, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001580'::uuid, '1580', 1580, false, 488362.1505, 3777388.5942, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001581'::uuid, '1581', 1581, false, 488366.3952, 3777389.8149, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001582'::uuid, '1582', 1582, false, 488370.6399, 3777391.0355, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001583'::uuid, '1583', 1583, false, 488374.8846, 3777392.2562, '2026-09-21'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001584'::uuid, '1584', 1584, false, 488379.1293, 3777393.4769, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001585'::uuid, '1585', 1585, false, 488305.1995, 3777370.8898, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001586'::uuid, '1586', 1586, false, 488309.4442, 3777372.1105, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001587'::uuid, '1587', 1587, false, 488313.6889, 3777373.3312, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001588'::uuid, '1588', 1588, false, 488317.9336, 3777374.5518, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001589'::uuid, '1589', 1589, false, 488322.1783, 3777375.7725, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001590'::uuid, '1590', 1590, false, 488326.4230, 3777376.9932, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001591'::uuid, '1591', 1591, false, 488330.6677, 3777378.2138, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001592'::uuid, '1592', 1592, false, 488334.9124, 3777379.4345, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001593'::uuid, '1593', 1593, false, 488339.1571, 3777380.6552, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001594'::uuid, '1594', 1594, false, 488343.4018, 3777381.8758, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001595'::uuid, '1595', 1595, false, 488347.6465, 3777383.0965, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001596'::uuid, '1596', 1596, false, 488351.8912, 3777384.3172, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001597'::uuid, '1597', 1597, false, 488356.1359, 3777385.5378, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001598'::uuid, '1598', 1598, false, 488360.3806, 3777386.7585, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001599'::uuid, '1599', 1599, false, 488364.6253, 3777387.9792, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001600'::uuid, '1600', 1600, false, 488368.8700, 3777389.1998, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL)
) AS c (id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_columns (id, work_id, project_id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
SELECT c.id, w.id, w.project_id, c.label, c.column_no, c.is_trial, c.easting, c.northing, c.installed_on, c.date_source, c.date_note, c.depth_egl_m, c.length_m, c.stone_buckets, c.stone_m3, c.sheet_ref
FROM (VALUES
  ('05c00000-0000-4000-8001-000000001601'::uuid, '1601', 1601, false, 488373.1147, 3777390.4205, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001602'::uuid, '1602', 1602, false, 488377.3594, 3777391.6412, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001603'::uuid, '1603', 1603, false, 488307.6742, 3777370.2748, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001604'::uuid, '1604', 1604, false, 488311.9189, 3777371.4955, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001605'::uuid, '1605', 1605, false, 488316.1636, 3777372.7161, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001606'::uuid, '1606', 1606, false, 488320.4083, 3777373.9368, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001607'::uuid, '1607', 1607, false, 488324.6530, 3777375.1575, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001608'::uuid, '1608', 1608, false, 488328.8977, 3777376.3782, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001609'::uuid, '1609', 1609, false, 488333.1424, 3777377.5988, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001610'::uuid, '1610', 1610, false, 488337.3871, 3777378.8195, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001611'::uuid, '1611', 1611, false, 488341.6318, 3777380.0402, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001612'::uuid, '1612', 1612, false, 488345.8765, 3777381.2608, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001613'::uuid, '1613', 1613, false, 488350.1212, 3777382.4815, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001614'::uuid, '1614', 1614, false, 488354.3659, 3777383.7022, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001615'::uuid, '1615', 1615, false, 488358.6106, 3777384.9228, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001616'::uuid, '1616', 1616, false, 488362.8553, 3777386.1435, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001617'::uuid, '1617', 1617, false, 488367.1000, 3777387.3642, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001618'::uuid, '1618', 1618, false, 488371.3447, 3777388.5848, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001619'::uuid, '1619', 1619, false, 488375.5894, 3777389.8055, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001620'::uuid, '1620', 1620, false, 488379.8341, 3777391.0262, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001621'::uuid, '1621', 1621, false, 488305.9042, 3777368.4391, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001622'::uuid, '1622', 1622, false, 488310.1489, 3777369.6598, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001623'::uuid, '1623', 1623, false, 488314.3936, 3777370.8805, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001624'::uuid, '1624', 1624, false, 488318.6383, 3777372.1011, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001625'::uuid, '1625', 1625, false, 488322.8830, 3777373.3218, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001626'::uuid, '1626', 1626, false, 488327.1277, 3777374.5425, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001627'::uuid, '1627', 1627, false, 488331.3724, 3777375.7632, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001628'::uuid, '1628', 1628, false, 488335.6171, 3777376.9838, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001629'::uuid, '1629', 1629, false, 488339.8618, 3777378.2045, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001630'::uuid, '1630', 1630, false, 488344.1065, 3777379.4252, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001631'::uuid, '1631', 1631, false, 488348.3512, 3777380.6458, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001632'::uuid, '1632', 1632, false, 488352.5959, 3777381.8665, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001633'::uuid, '1633', 1633, false, 488356.8406, 3777383.0872, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001634'::uuid, '1634', 1634, false, 488361.0853, 3777384.3078, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001635'::uuid, '1635', 1635, false, 488365.3300, 3777385.5285, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001636'::uuid, '1636', 1636, false, 488369.5747, 3777386.7492, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001637'::uuid, '1637', 1637, false, 488373.8194, 3777387.9698, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001638'::uuid, '1638', 1638, false, 488378.0641, 3777389.1905, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001639'::uuid, '1639', 1639, false, 488308.3790, 3777367.8241, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001640'::uuid, '1640', 1640, false, 488312.6237, 3777369.0448, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001641'::uuid, '1641', 1641, false, 488316.8684, 3777370.2655, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001642'::uuid, '1642', 1642, false, 488321.1131, 3777371.4861, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001643'::uuid, '1643', 1643, false, 488325.3578, 3777372.7068, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001644'::uuid, '1644', 1644, false, 488329.6025, 3777373.9275, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001645'::uuid, '1645', 1645, false, 488333.8472, 3777375.1481, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001646'::uuid, '1646', 1646, false, 488338.0919, 3777376.3688, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001647'::uuid, '1647', 1647, false, 488342.3366, 3777377.5895, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001648'::uuid, '1648', 1648, false, 488346.5813, 3777378.8102, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001649'::uuid, '1649', 1649, false, 488350.8259, 3777380.0308, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001650'::uuid, '1650', 1650, false, 488355.0706, 3777381.2515, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001651'::uuid, '1651', 1651, false, 488359.3153, 3777382.4722, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001652'::uuid, '1652', 1652, false, 488363.5600, 3777383.6928, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001653'::uuid, '1653', 1653, false, 488367.8047, 3777384.9135, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001654'::uuid, '1654', 1654, false, 488372.0494, 3777386.1342, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001655'::uuid, '1655', 1655, false, 488376.2941, 3777387.3548, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001656'::uuid, '1656', 1656, false, 488380.5388, 3777388.5755, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001657'::uuid, '1657', 1657, false, 488306.6090, 3777365.9885, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001658'::uuid, '1658', 1658, false, 488310.8537, 3777367.2091, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001659'::uuid, '1659', 1659, false, 488315.0984, 3777368.4298, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001660'::uuid, '1660', 1660, false, 488319.3431, 3777369.6505, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001661'::uuid, '1661', 1661, false, 488323.5878, 3777370.8711, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001662'::uuid, '1662', 1662, false, 488327.8325, 3777372.0918, '2026-09-26'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001663'::uuid, '1663', 1663, false, 488332.0772, 3777373.3125, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001664'::uuid, '1664', 1664, false, 488336.3219, 3777374.5331, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001665'::uuid, '1665', 1665, false, 488340.5666, 3777375.7538, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001666'::uuid, '1666', 1666, false, 488344.8113, 3777376.9745, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001667'::uuid, '1667', 1667, false, 488349.0560, 3777378.1951, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001668'::uuid, '1668', 1668, false, 488353.3007, 3777379.4158, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001669'::uuid, '1669', 1669, false, 488357.5454, 3777380.6365, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001670'::uuid, '1670', 1670, false, 488361.7901, 3777381.8572, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001671'::uuid, '1671', 1671, false, 488366.0348, 3777383.0778, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001672'::uuid, '1672', 1672, false, 488370.2795, 3777384.2985, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001673'::uuid, '1673', 1673, false, 488374.5242, 3777385.5192, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001674'::uuid, '1674', 1674, false, 488378.7689, 3777386.7398, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001675'::uuid, '1675', 1675, false, 488309.0837, 3777365.3735, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001676'::uuid, '1676', 1676, false, 488313.3284, 3777366.5941, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001677'::uuid, '1677', 1677, false, 488317.5731, 3777367.8148, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001678'::uuid, '1678', 1678, false, 488321.8178, 3777369.0355, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001679'::uuid, '1679', 1679, false, 488326.0625, 3777370.2561, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001680'::uuid, '1680', 1680, false, 488330.3072, 3777371.4768, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001681'::uuid, '1681', 1681, false, 488334.5519, 3777372.6975, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001682'::uuid, '1682', 1682, false, 488338.7966, 3777373.9181, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001683'::uuid, '1683', 1683, false, 488343.0413, 3777375.1388, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001684'::uuid, '1684', 1684, false, 488347.2860, 3777376.3595, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001685'::uuid, '1685', 1685, false, 488351.5307, 3777377.5801, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001686'::uuid, '1686', 1686, false, 488355.7754, 3777378.8008, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001687'::uuid, '1687', 1687, false, 488360.0201, 3777380.0215, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001688'::uuid, '1688', 1688, false, 488364.2648, 3777381.2422, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001689'::uuid, '1689', 1689, false, 488368.5095, 3777382.4628, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001690'::uuid, '1690', 1690, false, 488372.7542, 3777383.6835, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001691'::uuid, '1691', 1691, false, 488376.9989, 3777384.9042, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001692'::uuid, '1692', 1692, false, 488381.2436, 3777386.1248, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001693'::uuid, '1693', 1693, false, 488307.3137, 3777363.5378, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001694'::uuid, '1694', 1694, false, 488311.5584, 3777364.7584, '2026-09-27'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001695'::uuid, '1695', 1695, false, 488315.8031, 3777365.9791, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001696'::uuid, '1696', 1696, false, 488320.0478, 3777367.1998, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001697'::uuid, '1697', 1697, false, 488324.2925, 3777368.4205, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001698'::uuid, '1698', 1698, false, 488328.5372, 3777369.6411, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001699'::uuid, '1699', 1699, false, 488332.7819, 3777370.8618, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001700'::uuid, '1700', 1700, false, 488337.0266, 3777372.0825, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001701'::uuid, '1701', 1701, false, 488341.2713, 3777373.3031, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001702'::uuid, '1702', 1702, false, 488345.5160, 3777374.5238, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001703'::uuid, '1703', 1703, false, 488349.7607, 3777375.7445, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001704'::uuid, '1704', 1704, false, 488354.0054, 3777376.9651, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001705'::uuid, '1705', 1705, false, 488358.2501, 3777378.1858, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001706'::uuid, '1706', 1706, false, 488362.4948, 3777379.4065, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001707'::uuid, '1707', 1707, false, 488366.7395, 3777380.6271, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001708'::uuid, '1708', 1708, false, 488370.9842, 3777381.8478, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001709'::uuid, '1709', 1709, false, 488375.2289, 3777383.0685, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001710'::uuid, '1710', 1710, false, 488379.4736, 3777384.2892, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001711'::uuid, '1711', 1711, false, 488309.7885, 3777362.9228, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001712'::uuid, '1712', 1712, false, 488314.0332, 3777364.1434, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001713'::uuid, '1713', 1713, false, 488318.2779, 3777365.3641, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001714'::uuid, '1714', 1714, false, 488322.5226, 3777366.5848, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001715'::uuid, '1715', 1715, false, 488326.7673, 3777367.8055, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001716'::uuid, '1716', 1716, false, 488331.0120, 3777369.0261, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001717'::uuid, '1717', 1717, false, 488335.2567, 3777370.2468, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001718'::uuid, '1718', 1718, false, 488339.5014, 3777371.4675, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001719'::uuid, '1719', 1719, false, 488343.7461, 3777372.6881, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001720'::uuid, '1720', 1720, false, 488347.9908, 3777373.9088, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001721'::uuid, '1721', 1721, false, 488352.2355, 3777375.1295, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001722'::uuid, '1722', 1722, false, 488356.4802, 3777376.3501, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001723'::uuid, '1723', 1723, false, 488360.7249, 3777377.5708, '2026-09-23'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001724'::uuid, '1724', 1724, false, 488364.9696, 3777378.7915, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001725'::uuid, '1725', 1725, false, 488369.2143, 3777380.0121, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001726'::uuid, '1726', 1726, false, 488373.4590, 3777381.2328, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001727'::uuid, '1727', 1727, false, 488377.7036, 3777382.4535, '2026-09-22'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001728'::uuid, '1728', 1728, false, 488381.9483, 3777383.6741, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001729'::uuid, '1729', 1729, false, 488308.0185, 3777361.0871, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001730'::uuid, '1730', 1730, false, 488312.2632, 3777362.3078, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001731'::uuid, '1731', 1731, false, 488316.5079, 3777363.5284, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001732'::uuid, '1732', 1732, false, 488320.7526, 3777364.7491, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001733'::uuid, '1733', 1733, false, 488324.9973, 3777365.9698, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001734'::uuid, '1734', 1734, false, 488329.2420, 3777367.1904, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001735'::uuid, '1735', 1735, false, 488333.4867, 3777368.4111, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001736'::uuid, '1736', 1736, false, 488337.7314, 3777369.6318, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001737'::uuid, '1737', 1737, false, 488341.9761, 3777370.8525, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001738'::uuid, '1738', 1738, false, 488346.2208, 3777372.0731, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001739'::uuid, '1739', 1739, false, 488350.4655, 3777373.2938, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001740'::uuid, '1740', 1740, false, 488354.7102, 3777374.5145, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001741'::uuid, '1741', 1741, false, 488358.9549, 3777375.7351, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001742'::uuid, '1742', 1742, false, 488363.1996, 3777376.9558, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001743'::uuid, '1743', 1743, false, 488367.4443, 3777378.1765, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001744'::uuid, '1744', 1744, false, 488371.6890, 3777379.3971, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001745'::uuid, '1745', 1745, false, 488375.9337, 3777380.6178, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001746'::uuid, '1746', 1746, false, 488380.1784, 3777381.8385, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001747'::uuid, '1747', 1747, false, 488310.4932, 3777360.4721, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001748'::uuid, '1748', 1748, false, 488314.7379, 3777361.6928, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001749'::uuid, '1749', 1749, false, 488318.9826, 3777362.9134, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001750'::uuid, '1750', 1750, false, 488323.2273, 3777364.1341, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001751'::uuid, '1751', 1751, false, 488327.4720, 3777365.3548, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001752'::uuid, '1752', 1752, false, 488331.7167, 3777366.5754, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001753'::uuid, '1753', 1753, false, 488335.9614, 3777367.7961, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001754'::uuid, '1754', 1754, false, 488340.2061, 3777369.0168, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001755'::uuid, '1755', 1755, false, 488344.4508, 3777370.2375, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001756'::uuid, '1756', 1756, false, 488348.6955, 3777371.4581, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001757'::uuid, '1757', 1757, false, 488352.9402, 3777372.6788, '2026-09-25'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001758'::uuid, '1758', 1758, false, 488357.1849, 3777373.8995, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001759'::uuid, '1759', 1759, false, 488361.4296, 3777375.1201, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001760'::uuid, '1760', 1760, false, 488365.6743, 3777376.3408, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001761'::uuid, '1761', 1761, false, 488369.9190, 3777377.5615, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001762'::uuid, '1762', 1762, false, 488374.1637, 3777378.7821, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001763'::uuid, '1763', 1763, false, 488378.4084, 3777380.0028, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001764'::uuid, '1764', 1764, false, 488382.6531, 3777381.2235, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001765'::uuid, '1765', 1765, false, 488308.7233, 3777358.6364, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001766'::uuid, '1766', 1766, false, 488312.9679, 3777359.8571, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001767'::uuid, '1767', 1767, false, 488317.2126, 3777361.0778, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001768'::uuid, '1768', 1768, false, 488321.4573, 3777362.2984, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001769'::uuid, '1769', 1769, false, 488325.7020, 3777363.5191, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001770'::uuid, '1770', 1770, false, 488329.9467, 3777364.7398, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001771'::uuid, '1771', 1771, false, 488334.1914, 3777365.9604, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001772'::uuid, '1772', 1772, false, 488338.4361, 3777367.1811, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001773'::uuid, '1773', 1773, false, 488342.6808, 3777368.4018, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001774'::uuid, '1774', 1774, false, 488346.9255, 3777369.6224, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001775'::uuid, '1775', 1775, false, 488351.1702, 3777370.8431, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001776'::uuid, '1776', 1776, false, 488355.4149, 3777372.0638, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001777'::uuid, '1777', 1777, false, 488359.6596, 3777373.2845, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001778'::uuid, '1778', 1778, false, 488363.9043, 3777374.5051, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001779'::uuid, '1779', 1779, false, 488368.1490, 3777375.7258, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001780'::uuid, '1780', 1780, false, 488372.3937, 3777376.9465, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001781'::uuid, '1781', 1781, false, 488376.6384, 3777378.1671, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001782'::uuid, '1782', 1782, false, 488380.8831, 3777379.3878, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001783'::uuid, '1783', 1783, false, 488311.1980, 3777358.0214, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001784'::uuid, '1784', 1784, false, 488315.4427, 3777359.2421, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001785'::uuid, '1785', 1785, false, 488319.6874, 3777360.4628, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001786'::uuid, '1786', 1786, false, 488323.9321, 3777361.6834, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001787'::uuid, '1787', 1787, false, 488328.1768, 3777362.9041, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001788'::uuid, '1788', 1788, false, 488332.4215, 3777364.1248, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001789'::uuid, '1789', 1789, false, 488336.6662, 3777365.3454, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001790'::uuid, '1790', 1790, false, 488340.9109, 3777366.5661, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001791'::uuid, '1791', 1791, false, 488345.1556, 3777367.7868, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001792'::uuid, '1792', 1792, false, 488349.4003, 3777369.0074, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001793'::uuid, '1793', 1793, false, 488353.6450, 3777370.2281, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001794'::uuid, '1794', 1794, false, 488357.8897, 3777371.4488, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001795'::uuid, '1795', 1795, false, 488362.1344, 3777372.6694, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001796'::uuid, '1796', 1796, false, 488366.3791, 3777373.8901, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001797'::uuid, '1797', 1797, false, 488370.6238, 3777375.1108, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001798'::uuid, '1798', 1798, false, 488374.8685, 3777376.3315, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001799'::uuid, '1799', 1799, false, 488379.1132, 3777377.5521, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001800'::uuid, '1800', 1800, false, 488383.3579, 3777378.7728, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001801'::uuid, '1801', 1801, false, 488309.4280, 3777356.1857, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001802'::uuid, '1802', 1802, false, 488313.6727, 3777357.4064, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001803'::uuid, '1803', 1803, false, 488317.9174, 3777358.6271, '2026-09-28'::date, 'daily_report', NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001804'::uuid, '1804', 1804, false, 488322.1621, 3777359.8478, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001805'::uuid, '1805', 1805, false, 488326.4068, 3777361.0684, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001806'::uuid, '1806', 1806, false, 488330.6515, 3777362.2891, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001807'::uuid, '1807', 1807, false, 488334.8962, 3777363.5098, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001808'::uuid, '1808', 1808, false, 488339.1409, 3777364.7304, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001809'::uuid, '1809', 1809, false, 488343.3856, 3777365.9511, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001810'::uuid, '1810', 1810, false, 488347.6303, 3777367.1718, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001811'::uuid, '1811', 1811, false, 488351.8750, 3777368.3924, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001812'::uuid, '1812', 1812, false, 488356.1197, 3777369.6131, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001813'::uuid, '1813', 1813, false, 488360.3644, 3777370.8338, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001814'::uuid, '1814', 1814, false, 488364.6091, 3777372.0544, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001815'::uuid, '1815', 1815, false, 488368.8538, 3777373.2751, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001816'::uuid, '1816', 1816, false, 488373.0985, 3777374.4958, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001817'::uuid, '1817', 1817, false, 488377.3432, 3777375.7165, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8001-000000001818'::uuid, '1818', 1818, false, 488381.5879, 3777376.9371, NULL::date, NULL, NULL, NULL::numeric, NULL::numeric, NULL::numeric, NULL::numeric, NULL),
  ('05c00000-0000-4000-8002-000000000001'::uuid, 'T1', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.75, 6.18, 4.0, 5.57, 'Keller DPR 1.1 (trial area)'),
  ('05c00000-0000-4000-8002-000000000002'::uuid, 'T2', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.59, 6.02, 4.0, 5.57, 'Keller DPR 1.1 (trial area)'),
  ('05c00000-0000-4000-8002-000000000003'::uuid, 'T3', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.64, 6.07, 4.0, 5.57, 'Keller DPR 1.1 (trial area)'),
  ('05c00000-0000-4000-8002-000000000004'::uuid, 'T4', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.58, 6.01, 4.0, 5.57, 'Keller DPR 1.1 (trial area)'),
  ('05c00000-0000-4000-8002-000000000005'::uuid, 'T5', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.87, 6.3, 4.0, 5.57, 'Keller DPR 1.1 (trial area)'),
  ('05c00000-0000-4000-8002-000000000006'::uuid, 'T6', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.63, 6.06, 4.0, 5.57, 'Keller DPR 1.1 (trial area)'),
  ('05c00000-0000-4000-8002-000000000007'::uuid, 'T7', NULL::int, true, NULL::numeric, NULL::numeric, '2026-07-10'::date, 'trial_sheet', 'Trial area. Keller daily progress report 1.1, signed by Saket Kumar on 11 Jul 2026.', 8.66, 6.09, 4.0, 5.57, 'Keller DPR 1.1 (trial area)')
) AS c (id, label, column_no, is_trial, easting, northing, installed_on, date_source, date_note, depth_egl_m, length_m, stone_buckets, stone_m3, sheet_ref)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_daily_logs (id, work_id, project_id, work_date, entry_kind, day_cols, night_cols, total_reported, metres_reported, cumulative_reported, cumulative_m_reported, columns_listed, cause, party, remarks, corrections, source_text, source_posted_at, source_sender)
SELECT d.id, w.id, w.project_id, d.work_date, d.entry_kind, d.day_cols, d.night_cols, d.total_reported, d.metres_reported, d.cumulative_reported, d.cumulative_m_reported, d.columns_listed, d.cause, d.party, d.remarks, d.corrections, d.source_text, d.source_posted_at, d.source_sender
FROM (VALUES
  ('05c00000-0000-4000-8003-202608190000'::uuid, '2026-08-19'::date, 'report', 17, 21, 38::int, 231.8::numeric, 38::int, 231.8::numeric, NULL::int, 'keller_plant', 'keller', 'Late start and pump breakdown on the night shift.', '["No column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 19/08/26

Site:- 38.5 MLD STP, srinagar
Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01 :-38 Nos
Day:- 17 Nos
Night:- 21 Nos



*Today:- 38 nos column*
*Today:- 231.8 linear mtr*
*Weekly:- 231.8 linear mtr*
*Monthly :- 231.8 linear mtr* 

*Commulative* :-

*Total column - 38 nos* 
**Total linear mtr- 231.8* 



Remarks:- Less production due to late start and pump breakdown at night shift


Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-20 11:26:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608200000'::uuid, '2026-08-20'::date, 'report', 13, 22, 35::int, 213.5::numeric, 73::int, 445.3::numeric, 34::int, 'keller_plant', 'keller', 'Pump breakdown.', '["Column numbers \"788789\" ran together; read as 788 and 789.", "Column numbers \"753772\" ran together; read as 753 and 772.", "Column \"68\" cannot be right: columns 1–486 (Basin 1) were only started on 4 Oct. Probably a number cut short.", "35 columns done but 34 column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 20/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 35 Nos(213.5 lin mtr)

Day:- 13 Nos(79.3 lin mtr)

Night:- 22 Nos(134.2 lin mtr)



*Today:- 35 nos column*
*Today:- 213.5 linear mtr*
*Weekly:- (73columns)445.3 linear mtr*
*Monthly :-(73columns) 445.3 linear mtr* 

*Project Commulative* :-

*Total column - 73 nos* 
**Total linear mtr- 445.3* 



Remarks:- Less production due to pump breakdown. 

Today completed column id are as follows:-(648,630,629,612,594,611,593,558,576,575,539,540,522,557,521,503,504,824,807,788789,771,770,752,734,735,753772,716,698,662,680,699,717,68)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-21 09:25:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608210000'::uuid, '2026-08-21'::date, 'report', 22, 23, 45::int, 274.5::numeric, 118::int, 719.8::numeric, 45::int, NULL, NULL, NULL, '["Column numbers \"895842\" ran together; read as 895 and 842."]'::jsonb, 'Dear all,
Good morning,

Date- 21/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 45 Nos(274.5 lin mtr)

Day:- 22 Nos(134.2 lin mtr)

Night:- 23 Nos(140.3 lin mtr)



*Today:- 45 nos column*
*Today:- 274.5 linear mtr*
*Weekly:- (118columns)719.8 linear mtr*
*Monthly :-(118columns) 719.8 linear mtr* 

*Project Commulative* :-

*Total column - 118 nos* 
**Total linear mtr- 719.8* 



Remarks:- 

Today completed column id are as follows:- 736,754,700,718,664,682,628,646,610,592,574,556,,627,645,644,663,609,608,591,573,537,520,502,538,915,879,843,896,860,914,878,895842,859,877,841,823,806,787,805,751,769,786,750,733)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-22 09:21:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608220000'::uuid, '2026-08-22'::date, 'report', 19, 24, 43::int, 262.3::numeric, 161::int, 982.1::numeric, 43::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 22/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 43 Nos(262.3 lin mtr)

Day:- 19 Nos(115.9 lin mtr)

Night:- 24 Nos(146.4 lin mtr)



*Today:- 43 nos column*
*Today:- 262.3 linear mtr*
*Weekly:- (161columns)982.1 linear mtr*
*Monthly :-(161columns) 982.1 linear mtr* 

*Project Commulative* :-

*Total column - 161 nos* 
*Total linear mtr- 982.1* 



Remarks:- 

Today completed column id are as :- 715,679,697,714,732,696,678,661,643,607,625,589,642,606,624,588,660,641,605,587,551,623,659,677,713,695,731,913,894,858,876,840,912,893,822,804,768,749,785,821,767,803,839)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-23 09:41:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608230000'::uuid, '2026-08-23'::date, 'report', 21, 25, 46::int, 280.6::numeric, 207::int, 1262.7::numeric, 46::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 23/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 46 Nos(280.6 lin mtr)

Day:- 21 Nos(128.1 lin mtr)

Night:- 25 Nos(152.5 lin mtr)



*Today:- 46 nos column*
*Today:- 280.6 linear mtr*
*Weekly:- (207columns)1262.7 linear mtr*
*Monthly :-(207columns) 1262.7 linear mtr* 

*Project Commulative* :-

*Total column - 207 nos* 
*Total linear mtr- 1262.7* 



Remarks:- 

Today completed column id are as :- 857,875,911,892,856,880,874,910,838,784,748,802,766,891,855,819,783,837,801,765,747,712,730,694,676,658,640,622,604,568,586,711,675,729,693,657,639,621,603,585,567,710,746,674,728,692,)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-24 09:21:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608240000'::uuid, '2026-08-24'::date, 'report', 24, 27, 51::int, 311.1::numeric, 258::int, 1573.8::numeric, 51::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 24/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 51 Nos(311.1 lin mtr)

Day:- 24 Nos(146.4 lin mtr)

Night:- 27 Nos(164.7 lin mtr)



*Today:- 51 nos column*
*Today:- 311.1 linear mtr*
*Weekly:- (51columns)311.1 linear mtr*
*Monthly :-(258columns) 1573.8 linear mtr* 

*Project Commulative* :-

*Total column - 258 nos* 
*Total linear mtr- 1573.8* 



Remarks:- 

Today completed column id are as :- 782,764,745,818,781,854,709,673,656,638,691,655,637,620,602,566,584,601,565,583,619,600,636,672,654,727,708,690,763,744,726,873,909,890,834,800,836,872,908,889,853,817,799,780,835,871,907,888,852,816,798)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-25 09:52:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608250000'::uuid, '2026-08-25'::date, 'report', 18, 21, 39::int, 237.9::numeric, 297::int, 1811.7::numeric, 39::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 25/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 39 Nos(237.9 lin mtr)

Day:- 18 Nos(109.8 lin mtr)

Night:- 21 Nos(128.1 lin mtr)



*Today:- 39 nos column*
*Today:- 237.9 linear mtr*
*Weekly:- (90columns)549 linear mtr*
*Monthly :-(297columns) 1811.7 linear mtr* 

*Project Commulative* :-

*Total column - 297 nos* 
*Total linear mtr- 1811.7* 



Remarks:- 

Today completed column id are as :-762,779,743,815,851,870,887,906,869,905,886,833,797,814,832,850,778,761,707,725,742,689,706,671,653,670,724,688,652,634,635,617,599,796,760,741,777,813,705)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-26 09:26:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608260000'::uuid, '2026-08-26'::date, 'report', 18, 22, 40::int, 244.0::numeric, 337::int, 2055.7::numeric, 39::int, NULL, NULL, NULL, '["Column numbers \"580561\" ran together; read as 580 and 561.", "40 columns done but 39 column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 26/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 40 Nos(244 lin mtr)

Day:- 18 Nos(109.8 lin mtr)

Night:- 22 Nos(134.2 lin mtr)



*Today:- 40 nos column*
*Today:- 244 linear mtr*
*Weekly:- (130columns)793 linear mtr*
*Monthly :-(337columns) 2055.7 linear mtr* 

*Project Commulative* :-

*Total column - 337 nos* 
*Total linear mtr- 2055.7* 



Remarks:- 

Today completed column id are as :- 669,687,723,759,651,633,615,597,616,598,581,562,580561,579,632,668,868,904,849,885,795,831,867,903,884,848,812,776,794,830,866,902,740,704,758,722,686,739)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-27 09:55:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608270000'::uuid, '2026-08-27'::date, 'report', 12, 0, 12::int, 73.2::numeric, 349::int, 2128.9::numeric, 12::int, 'keller_plant', 'keller', 'Loader breakdown; no night shift.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 27/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 12 Nos(73.2 lin mtr)

Day:- 12 Nos(73.2 lin mtr)

Night:- 0 Nos(0 lin mtr)



*Today:- 12 nos column*
*Today:- 73.2 linear mtr*
*Weekly:- (142columns)866.2 linear mtr*
*Monthly :-(349columns) 2128.9 linear mtr* 

*Project Commulative* :-

*Total column - 349 nos* 
*Total linear mtr- 2128.9* 



Remarks:- less production due to loadee breakdown. 

Today completed column id are as follows:-811,847,883,775,865,829,793,757,721,703,667,650)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-28 09:13:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608280000'::uuid, '2026-08-28'::date, 'report', 10, 31, 41::int, 250.1::numeric, 390::int, 2379.0::numeric, 41::int, 'setup', 'keller', 'Water tank and DG set being shifted.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 28/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 41 Nos(250.1 lin mtr)

Day:- 10 Nos(61 lin mtr)

Night:- 31 Nos(189.1 lin mtr)



*Today:- 41 nos column*
*Today:- 250.1 linear mtr*
*Weekly:- (183columns)1116.3 linear mtr*
*Monthly :-(390columns) 2379 linear mtr* 

*Project Commulative* :-

*Total column - 390 nos* 
*Total linear mtr- 2379* 



Remarks:- less production due to tank and dg setup shifting 

Today completed column id are as follows:- 626,590,572,555,501,519,536,500,554,518,571,535,499,517,553,498,534,570,552,516,533,569,515,497,496,532,514,550,531,495,513,549,494,530,548,512,529,493,547,511,528)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-29 09:14:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608290000'::uuid, '2026-08-29'::date, 'report', 11, 23, 34::int, 207.4::numeric, 424::int, 2586.4::numeric, 33::int, 'keller_plant', 'keller', 'Loader breakdown. Night shift fed stone with an excavator.', '["The crane line says 41; the shifts add up to 34.", "Column \"115\" cannot be right: columns 1–486 (Basin 1) were only started on 4 Oct. Probably a number cut short.", "34 columns done but 33 column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 29/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 41 Nos(250.1 lin mtr)

Day:- 11 Nos(67.1 lin mtr)

Night:- 23 Nos(140.3 lin mtr)



*Today:- 34 nos column*
*Today:- 207.4 linear mtr*
*Weekly:- (217columns)1323.7 linear mtr*
*Monthly :-(424columns) 2486.4 linear mtr* 

*Project Commulative* :-

*Total column - 424 nos* 
*Total linear mtr- 2586.4* 



Remarks:- less production due to loader B/D 

Today completed column id are as follows:- 564,510,546,492,582,618,563,527,491,545,509,918,954,935,917,990,971,1026,1007,953,989,970,934,916,952,988,1006,1025,1043,1062,1079,1098,1134,115)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-30 09:14:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608300000'::uuid, '2026-08-30'::date, 'report', 21, 27, 48::int, 292.8::numeric, 472::int, 2879.2::numeric, 48::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 30/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 48 Nos(292.8 lin mtr)

Day:- 21 Nos(128.1 lin mtr)

Night:- 27 Nos(164.7 lin mtr)



*Today:- 48 nos column*
*Today:- 292.8 linear mtr*
*Weekly:- (265columns)1616.5 linear mtr*
*Monthly :-(472columns) 2879.2 linear mtr* 

*Project Commulative* :-

*Total column - 472 nos* 
*Total linear mtr- 2879.2* 



Remarks:- 

Today completed column id are as follows:- 1224,1188,1206,1170,1223,1187,1151,1205,1222,1204,1169,1186,1168,1150,1132,1133,1114,1060,1097,1078,1096,1368,1332,1350,1314,1296,1260,1278,1242,1259,1295,1241,1277,1258,1240,1294,1276,1313,1331,1349,1330,1312,1367,1404,1386,1403,1385,1366)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-08-31 09:01:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202608310000'::uuid, '2026-08-31'::date, 'report', 17, 24, 41::int, 250.1::numeric, 513::int, 3129.3::numeric, 41::int, NULL, NULL, NULL, '["Column numbers \"1328 1364\" were written without a comma; read as 1328 and 1364."]'::jsonb, 'Dear all,
Good morning,

Date- 31/08/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 41 Nos(250.1 lin mtr)

Day:- 17 Nos(103.7 lin mtr)

Night:- 24 Nos(146.4 lin mtr)



*Today:- 41 nos column*
*Today:- 250.1 linear mtr*
*Weekly:- (41columns)250.1 linear mtr*
*Monthly :-(513columns) 3129 linear mtr* 

*Project Commulative* :-

*Total column - 513 nos* 
*Total linear mtr- 3129.3* 



Remarks:- 

Today completed column id are as follows:- 1422,1421,1402,1420,1384,1348,1329,1401,1419,1365,1347,1383,1328 1364,1311,1293,1275,1061,1042,1024,1113,1077,1095,1041,1059,1005,1023,987,969,933,951,932,968,950,1004,986,1040,1022,1112,1076,1058)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-01 09:30:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609010000'::uuid, '2026-09-01'::date, 'report', 17, 23, 40::int, 244.0::numeric, 553::int, 3373.3::numeric, 40::int, NULL, NULL, NULL, '["Column numbers \"1239 1203\" were written without a comma; read as 1239 and 1203."]'::jsonb, 'Dear all,
Good morning,

Date- 01/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 40 Nos(244 lin mtr)

Day:- 17 Nos(103.7 lin mtr)

Night:- 23 Nos(140.3 lin mtr)



*Today:- 40 nos column*
*Today:- 244 linear mtr*
*Weekly:- (81columns)494.1 linear mtr*
*Monthly :-(40columns) 244 linear mtr* 

*Project Commulative* :-

*Total column - 553 nos* 
*Total linear mtr- 3373.3* 



Remarks:- 

Today completed column id are as follows:- 1149,1131,1185,1148,1167,1257,1221,1239 1203,1292,1274,1256,1238,1220,1202,1184,1166,1094,1130,1075,1111,1147,1093,1165,1129,1183,1219,1201,1182,1146,1110,1074,1092,1128,1164,1255,1237,1273,1218,1254)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-02 09:13:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609020000'::uuid, '2026-09-02'::date, 'report', 7, 0, 7::int, 42.7::numeric, 560::int, 3416.0::numeric, 7::int, 'other', NULL, 'No reason given in the report. That afternoon KIPL had Keller start dilution after an LCMA complaint about discharge water reaching the nallah.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 02/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 07 Nos(42.7 lin mtr)

Day:- 07 Nos(42.7 lin mtr)

Night:- 0 Nos(0 lin mtr)



*Today:- 07 nos column*
*Today:- 42.7 linear mtr*
*Weekly:- (88columns)536.8 linear mtr*
*Monthly :-(47columns) 286.7 linear mtr* 

*Project Commulative* :-

*Total column - 560 nos* 
*Total linear mtr- 3416* 



Remarks:- 

Today completed column id are as follows:- 1310,1291,1309,1290,1400,1418,1382)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-03 07:36:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609030000'::uuid, '2026-09-03'::date, 'report', 9, 17, 26::int, 158.6::numeric, 586::int, 3574.6::numeric, 26::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 03/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 26 Nos(158.6 lin mtr)

Day:- 09 Nos(54.9 lin mtr)

Night:- 17 Nos(103.7 lin mtr)



*Today:- 26 nos column*
*Today:- 158.6 linear mtr*
*Weekly:- (114columns)695.4 linear mtr*
*Monthly :-(73columns) 445.3 linear mtr* 

*Project Commulative* :-

*Total column - 586 nos* 
*Total linear mtr- 3574.6* 



Remarks:- 

Today completed column id are as follows:- 526,490,544,508,525,489,543,507,560,488,524,506,542,578,614,559,595,631,685,649,613,577,541,523,487,505)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-04 09:02:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609040000'::uuid, '2026-09-04'::date, 'report', 22, 26, 48::int, 292.8::numeric, 634::int, 3867.4::numeric, 48::int, NULL, NULL, NULL, '["Column 884 was already reported on 2026-08-26."]'::jsonb, 'Dear all,
Good morning,

Date- 04/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 48 Nos(292.8 lin mtr)

Day:- 22 Nos(134.2 lin mtr)

Night:- 26 Nos(158.6 lin mtr)



*Today:- 48 nos column*
*Today:- 292.8 linear mtr*
*Weekly:- (162columns)988.2 linear mtr*
*Monthly :-(121columns) 738.1 linear mtr* 

*Project Commulative* :-

*Total column - 634 nos* 
*Total linear mtr- 3867.4* 



Remarks:- 

Today completed column id are as follows:- 931,967,949,985,930,948,929,947,928,966,884,965,983,1001,1003,1039,1021,1057,1002,1038,1020,1056,964,946,1000,982,963,927,1019,1036,1018,1037,1055,1072,1054,1035,999,1073,1091,1090,1071,1053,1017,981,945,962,998,1034)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-05 09:12:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609050000'::uuid, '2026-09-05'::date, 'report', 22, 20, 42::int, 256.2::numeric, 676::int, 4123.6::numeric, 42::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 05/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 42 Nos(256.2 lin mtr)

Day:- 22 Nos(134.2 lin mtr)

Night:- 20 Nos(122 lin mtr)



*Today:- 42 nos column*
*Today:- 256.2 linear mtr*
*Weekly:- (204columns)1244.4 linear mtr*
*Monthly :-(163columns) 994.3 linear mtr* 

*Project Commulative* :-

*Total column - 676 nos* 
*Total linear mtr- 4123.6* 



Remarks:- 

Today completed column id are as follows:- 1109,1127,1145,1108,1126,1144,1180,1163,1181,1200,1217,1199,1216,1162,1198,1143,1107,1089,1125,1142,1106,1070,1236,1272,1253,1289,1235,1271,1307,1252,1288,1325,1308,1324,1306,1270,1234,1215,1326,1344,1345,1362)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-07 08:27:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609060000'::uuid, '2026-09-06'::date, 'notice', 0, 0, 0::int, NULL::numeric, NULL::int, NULL::numeric, NULL::int, 'load_test', 'neutral', 'No VSC work: plate welding for the group load test, and drain cleaning.', '[]'::jsonb, 'Dear sir. 
FYI tomorrow we will do only plate welding for group load test and drain cleaning. 
VSC work will not be carried out tomorrow.', '2026-09-05 22:26:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609070000'::uuid, '2026-09-07'::date, 'report', 26, 23, 49::int, 289.9::numeric, 725::int, 4422.5::numeric, 49::int, NULL, NULL, NULL, '["Metres for the day written as 289.9; 49 × 6.1 m = 298.9 m."]'::jsonb, 'Dear all,
Good morning,

Date- 07/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 49 Nos(289.9 lin mtr)

Day:- 26 Nos(158.6 lin mtr)

Night:- 23 Nos(140.3 lin mtr)



*Today:- 49 nos column*
*Today:- 289.9 linear mtr*
*Weekly:- (49columns)289.9 linear mtr*
*Monthly :-(212columns) 1293.2 linear mtr* 

*Project Commulative* :-

*Total column - 725 nos* 
*Total linear mtr- 4422.5* 



Remarks:- 

Today completed column id are as follows:- 1346,1327,1363,1399,1381,1417,1398,1380,1416,1361,1397,1415,1343,1379,1360,1396,1414,1378,1342,1323,1359,1395,1341,1305,1287,1269,1179,1161,1124,1178,1088,1105,1141,1160,1052,1069,1033,1016,1087,1123,1177,1051,1015,997,980,961,944,926,925)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-08 09:16:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609080000'::uuid, '2026-09-08'::date, 'report', 22, 23, 45::int, 274.5::numeric, 770::int, 4697.0::numeric, 45::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 08/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 45 Nos(274.5 lin mtr)

Day:- 22 Nos(134.2 lin mtr)

Night:- 23 Nos(140.3 lin mtr)



*Today:- 45 nos column*
*Today:- 274.5 linear mtr*
*Weekly:- (94columns)573.4 linear mtr*
*Monthly :-(257columns) 1567.7 linear mtr* 

*Project Commulative* :-

*Total column - 770 nos* 
*Total linear mtr- 4697* 



Remarks:- 

Today completed column id are as follows:- (979,943,960,924,996,978,942,1014,1032,1050,1068,1104,1086,1159,1140,1195,1213,1196,1176,1122,1158,1194,1233,1197,1251,1214,1250,1232,1268,1286,1304,1249,1285,1231,1267,1303,1321,1248,1212,1230,1266,1284,1320,1339,1357)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-09 09:11:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609090000'::uuid, '2026-09-09'::date, 'report', 11, 15, 26::int, 158.6::numeric, 796::int, 4855.6::numeric, 26::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 09/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 26 Nos(158.6 lin mtr)

Day:- 11 Nos(67.1 lin mtr)

Night:- 15 Nos(91.5 lin mtr)



*Today:- 26 nos column*
*Today:- 158.6 linear mtr*
*Weekly:- (120columns)732 linear mtr*
*Monthly :-(283columns) 1726.3 linear mtr* 

*Project Commulative* :-

*Total column - 796 nos* 
*Total linear mtr- 4855.6* 



Remarks:- 

Today completed column id are as follows:- (1377,1322,1358,1340,1413,1376,1394,1412,1393,1411,1375,1247,1283,1319,1301,1265,1229,1246,1282,1211,1175,1193,1210,1174,1157,1139)

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-10 09:09:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609100000'::uuid, '2026-09-10'::date, 'report', 18, 16, 34::int, 207.4::numeric, 830::int, 5063.0::numeric, 34::int, 'stone_supply', 'kipl', 'Stone not available at site.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 10/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 34 Nos(207.4 lin mtr)

Day:- 18 Nos(109.8 lin mtr)

Night:- 16 Nos(97.6 lin mtr)



*Today:- 34 nos column*
*Today:- 207.4 linear mtr*
*Weekly:- (154columns)939.4 linear mtr*
*Monthly :-(317columns) 1933.7 linear mtr* 

*Project Commulative* :-

*Total column - 830 nos* 
*Total linear mtr- 5063* 



Remarks:- 

Today completed column id are as follows:- (1228,1264,1245,1209,1192,1173,1156,1137,1120,1138,1101,1121,1102,1084,1103,1085,1066,1067,1049,1031,1013,1030,1048,1012,994,977,995,959,941,923,958,922,976,940)

Remarks:- *less production due to unavailablity of stone at site.*

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-11 08:19:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609110000'::uuid, '2026-09-11'::date, 'report', 4, 19, 23::int, 140.3::numeric, 853::int, 5203.3::numeric, 23::int, 'stone_supply', 'disputed', 'Keller reported stone short. KIPL''s PM disputed it in writing at 08:58: material had arrived during the night and morning.', '["Column 1108 was already reported on 2026-09-05."]'::jsonb, 'Dear all,
Good morning,

Date- 11/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 23 Nos(140.3 lin mtr)

Day:- 4 Nos(24.4 lin mtr)

Night:- 19 Nos(115.9 lin mtr)



*Today:- 23 column*
*Today:- 140.3 linear mtr*
*Weekly:- (177columns)1079.7 linear mtr*
*Monthly :-(340columns) 2074 linear mtr* 

*Project Commulative* :-

*Total column - 853 nos* 
*Total linear mtr- 5203.3* 



Remarks:- 

Today completed column id are as follows:- (1029,1065,1047,993,1155,1119,1083,1108,1064,1028,1011,975,957,939,992,921,956,920,938,974,1010,1046,1082)

Remarks:- *less production due to stone not sufficient at site.*

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-12 09:11:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609120000'::uuid, '2026-09-12'::date, 'report', 6, 21, 27::int, 164.7::numeric, 880::int, 5368.0::numeric, 27::int, 'stone_supply', 'kipl', 'Stone short on the day shift. Excavation and blanket for group load test 1 the same day.', '["Column 1220 was already reported on 2026-09-01."]'::jsonb, 'Dear all,
Good morning,

Date- 12/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single:- 2 nos
Group-2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 27 Nos(164.7 lin mtr)

Day:- 6 Nos(36.6 lin mtr)

Night:- 21 Nos(128.1 lin mtr)



*Today:- 27 column*
*Today:- 164.7 linear mtr*
*Weekly:- (204columns)1244.4 linear mtr*
*Monthly :-(367columns) 2238.7 linear mtr* 

*Project Commulative* :-

*Total column - 880 nos* 
*Total linear mtr- 5368* 



Remarks:- 

Today completed column id are as follows:-919,955,991,1027,1063,1081,937,973,1009,1045,1117,1191,1136,1172,1208,1227,1118,1154,1190,1220,1099,1135,1171,1207,1153,1189,1225 )

Remarks:- *less production due to stone not sufficient at site in day shift*

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-14 08:21:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609160000'::uuid, '2026-09-16'::date, 'report', 0, 5, 5::int, 30.5::numeric, 885::int, 5398.5::numeric, 5::int, 'load_test', 'neutral', 'Group load test 1 on the day shift.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 16/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 05 Nos(30.5 lin mtr)

Day:- 0 Nos(0 lin mtr)

Night:- 05 Nos(30.5 lin mtr)



*Today:- 5 column*
*Today:- 30.5 linear mtr*
*Weekly:- (5columns)30.5 linear mtr*
*Monthly :-(372columns) 2269.2 linear mtr* 

*Project Commulative* :-

*Total column - 885 nos* 
*Total linear mtr- 5398.5* 



Remarks:- 

Today completed column id are as follows:-1356,1392,1338,1302,1374 )

Remarks:- *less production due to load test work is going on in day shift*

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-18 14:34:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609180000'::uuid, '2026-09-18'::date, 'report', 23, 20, 43::int, 262.3::numeric, 928::int, 5660.8::numeric, 43::int, NULL, NULL, NULL, '["Column 1225 was already reported on 2026-09-12."]'::jsonb, 'Dear all,
Good morning,

Date- 18/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 43 Nos(262.3 lin mtr)

Day:- 23 Nos(140.3 lin mtr)

Night:- 20 Nos(122 lin mtr)



*Today:- 43 column*
*Today:- 262.3 linear mtr*
*Weekly:- (48columns)292.8 linear mtr*
*Monthly :-(415columns) 2531.5 linear mtr* 

*Project Commulative* :-

*Total column - 928 nos* 
*Total linear mtr- 5660.8* 



Remarks:- 

Today completed column id are as follows:- 1355,1410,1391,1337,1373,1409,1390,1354,1318,1300,1336,1372,1408,1389,1353,1317,1281,1407,1371,1335,1299,1263,1244,1352,1388,1316,1280,1406,1370,1387,1334,1405,1369,1298,1351,1315,1333,1297,1279,1262,1243,1261,1225

Remarks:- **

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-19 10:03:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609190000'::uuid, '2026-09-19'::date, 'report', 0, 8, 8::int, 48.8::numeric, 936::int, 5709.6::numeric, 8::int, 'other', NULL, 'No reason given; no day shift.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 19/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 08 Nos(48.8 lin mtr)

Day:- 0 Nos(0 lin mtr)

Night:- 08 Nos(48.8 lin mtr)



*Today:- 08 column*
*Today:- 48.8 linear mtr*
*Weekly:- (56columns)341.6 linear mtr*
*Monthly :-(423columns) 2580.3 linear mtr* 

*Project Commulative* :-

*Total column - 936 nos* 
*Total linear mtr- 5709.6* 



Remarks:- 

Today completed column id are as follows:- 1152,1116,1080,1044,1008,972,936,900

Remarks:- **

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-20 10:16:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609200000'::uuid, '2026-09-20'::date, 'notice', 0, 0, 0::int, NULL::numeric, NULL::int, NULL::numeric, NULL::int, 'platform', NULL, 'No VSC work: platform preparation only.', '[]'::jsonb, 'Today no vsc work will carried out only platform prepration will happen.', '2026-09-20 10:10:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609210000'::uuid, '2026-09-21'::date, 'report', 4, 24, 28::int, 170.8::numeric, 964::int, 5880.4::numeric, 28::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 21/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 28 Nos(170.8 lin mtr)

Day:- 4 Nos(24.4 lin mtr)

Night:- 24 Nos(146.4 lin mtr)



*Today:- 28 column*
*Today:- 170.8 linear mtr*
*Weekly:- (84columns)512.4 linear mtr*
*Monthly :-(45qcolumns) 2751.1 linear mtr* 

*Project Commulative* :-

*Total column - 964 nos* 
*Total linear mtr- 5880.4* 



Remarks:- 

Today completed column id are as follows:- 1440,1458,1476,1494,1439,1475,1457,1493,1438,1474,1456,1492,1512,1548,1530,1566,1511,1547,1583,1529,1565,1510,1546,1528,1564,1437,1473,1509

Remarks:- **

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-22 09:30:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609220000'::uuid, '2026-09-22'::date, 'report', 22, 25, 47::int, 286.7::numeric, 1011::int, 6167.1::numeric, 47::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 22/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 47 Nos(286.7 lin mtr)

Day:- 22 Nos(134.2 lin mtr)

Night:- 25 Nos(152.5 lin mtr)



*Today:- 47 column*
*Today:- 286.7 linear mtr*
*Weekly:- (75columns)457.5 linear mtr*
*Monthly :-(498columns) 3037.8 linear mtr* 

*Project Commulative* :-

*Total column - 1011 nos* 
*Total linear mtr- 6167.1* 



Remarks:- 

Today completed column id are as follows:- 1584,1602,1620,1638,1619,1601,1582,1656,1692,1674,1710,1655,1637,1618,1654,1673,1691,1727,1709,1690,1726,1672,1455,1491,1527,1472,1436,1563,1600,1545,1508,1581,1544,1580,1562,1617,1599,1616,1598,1636,1653,1635,1652,1671,1689,1634,1615

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-23 09:26:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609230000'::uuid, '2026-09-23'::date, 'report', 22, 20, 42::int, 256.2::numeric, 1053::int, 6423.3::numeric, 42::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 23/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 42 Nos(256.2 lin mtr)

Day:- 22 Nos(134.2 lin mtr)

Night:- 20 Nos(122 lin mtr)



*Today:- 42 column*
*Today:- 256.2 linear mtr*
*Weekly:- (117columns)713.7 linear mtr*
*Monthly :-(540columns) 3294 linear mtr* 

*Project Commulative* :-

*Total column - 1053 nos* 
*Total linear mtr- 6423.3* 



Remarks:- 

Today completed column id are as follows:- 1526,1579,1543,1490,1507,1471,1454,1597,1561,1573,1525,1542,1506,1489,1435,1453,1470,1434,1488,1524,1560,1633,1614,1651,1669,1550,1596,1632,1668,1686,1670,1687,1706,1723,1705,1722,1613,1577,1649,1685,1631,1595

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR
25/09/2026, 22:29 - Saket Keller changed this group''s icon.', '2026-09-24 09:01:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609250000'::uuid, '2026-09-25'::date, 'report', 8, 26, 34::int, 207.4::numeric, 1129::int, 6886.9::numeric, 33::int, NULL, NULL, NULL, '["Column 1573 was already reported on 2026-09-23.", "34 columns done but 33 column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 25/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 34 Nos(207.4 lin mtr)

Day:- 08 Nos( 48.8 lin mtr)

Night:- 26 Nos(158.6 lin mtr)



*Today:- 34 column*
*Today:- 207.4 linear mtr*
*Weekly:- (193columns)1177.3 linear mtr*
*Monthly :-(616columns) 3757.6 linear mtr* 

*Project Commulative* :-

*Total column - 1129 nos* 
*Total linear mtr- 6886.9* 



Remarks:- 

Today completed column id are as follows:- 1721,1703,1667,1648,1684,1739,1720,1757,1664,1628,1592,1556,1520,1484,1448,1645,1446,1573,1537,1501,1465,1429,1699,1663,1627,1591,1555,1483,1447,1644,1608,1572,1536

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-26 08:46:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609260000'::uuid, '2026-09-26'::date, 'report', 26, 27, 53::int, 323.3::numeric, 1182::int, 7210.2::numeric, 53::int, NULL, NULL, NULL, '["Column 1446 was already reported on 2026-09-25."]'::jsonb, 'Dear all,
Good morning,

Date- 26/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 53 Nos(323.3 lin mtr)

Day:- 26 Nos( 158.6 lin mtr)

Night:- 27 Nos(164.7 lin mtr)



*Today:- 53 column*
*Today:- 323.3 linear mtr*
*Weekly:- (246 columns)1500.6 linear mtr*
*Monthly :-(669columns) 4080.9 linear mtr* 

*Project Commulative* :-

*Total column - 1182 nos* 
*Total linear mtr- 7210.2* 



Remarks:- 

Today completed column id are as follows:-  1500,1464,1428,1518,1554,1482,1446,1590,1626,1662,1643,1607,1571,1535,1499,1463,1427,1445,1481,1517,1553,1589,1625,1606,1661,1642,1570,1534,1498,1462,1426,1660,1624,1588,1552,1516,1480,1444,1641,1605,1569,1533,1497,1461,1425,1659,1623,1587,1551,1515,1479,1443,1424,

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-27 14:27:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609270000'::uuid, '2026-09-27'::date, 'report', 10, 20, 30::int, 183.0::numeric, 1212::int, 7393.2::numeric, 30::int, 'stone_supply', 'kipl', 'Stone short on the day shift (Geology & Mining restriction: 27 trips against 40–45 planned, per KIPL''s notice).', '["Column 1550 was already reported on 2026-09-23."]'::jsonb, 'Dear all,
Good morning,

Date- 27/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 30 Nos(183 lin mtr)

Day:- 10 Nos( 61 lin mtr)

Night:- 20 Nos(122 lin mtr)



*Today:- 30 column*
*Today:- 183 linear mtr*
*Weekly:- (276 columns)1683.6 linear mtr*
*Monthly :-(699columns) 4263.9 linear mtr* 

*Project Commulative* :-

*Total column - 1212 nos* 
*Total linear mtr- 7393.2* 



Today completed column id are as follows:-  1460,1496,1532,1442,1478,1514,1550,1568,1604,1640,1676,1658,1622,1586,1694,1675,1639,1603,1567,1531,1495,1459,1423,1657,1621,1585,1549,1513,1477,1441

Remarks:- less production due to stone not sufficient in day shift

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-28 11:32:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202609280000'::uuid, '2026-09-28'::date, 'report', 11, 10, 21::int, 128.1::numeric, 1233::int, 7521.3::numeric, 21::int, 'platform', NULL, 'Bad platform condition; 12 hours of platform preparation.', '["Column \"4766\" does not exist; read as 1766, which no report names otherwise."]'::jsonb, 'Dear all,
Good morning,

Date- 28/09/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 21 Nos(128.1 lin mtr)

Day:- 11 Nos( 67.1 lin mtr)

Night:- 10 Nos(61 lin mtr)



*Today:- 21 column*
*Today:- 128.1 linear mtr*
*Weekly:- (21 columns)128.1 linear mtr*
*Monthly :-(720columns) 4392 linear mtr* 

*Project Commulative* :-

*Total column - 1233 nos* 
*Total linear mtr- 7521.3* 



Today completed column id are as :- 1677,1695,1713,1712,1731,1730,1748,1749,1767,1711,1693,1785,1803,1784,4766,1801,1783,1802,1729,1765,1747

Remarks:- less production due to bad platform condition and platform prepration 12hrs. 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-09-29 09:03:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610040000'::uuid, '2026-10-04'::date, 'report', 19, 27, 46::int, 280.6::numeric, 1378::int, 8405.8::numeric, 46::int, NULL, NULL, NULL, '["Column numbers \"449 430\" were written without a comma; read as 449 and 430."]'::jsonb, 'Dear all,
Good morning,

Date- 04/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 46 Nos(280.6 lin mtr)

Day:- 19 Nos( 115.9 lin mtr)

Night:- 27 Nos(164.7 lin mtr)



*Today:- 46 column*
*Today:- 280.6 linear mtr*
*Weekly:- (166 columns)1012.6 linear mtr*
*Monthly :-(71 columns) 433.1 linear mtr* 

*Project Commulative* :-

*Total column - 1378 nos* 
*Total linear mtr- 8405.8* 



Today completed column id are as:- 482,464,446,483,447,428,410,392,411,429,465,484,448,412,393,375,356,374,338,466,485,449 430,467, 431,413,394,376,357,340,358,377,395,414,450,486,468,432,396,378,360,359,341,322,305,286

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-05 18:58:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610050000'::uuid, '2026-10-05'::date, 'report', 7, 0, 7::int, 42.7::numeric, 1385::int, 8448.5::numeric, 7::int, 'load_test', 'neutral', 'Group load test 2 started at 11:45.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 05/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 07 Nos(42.7 lin mtr)

Day:- 7 Nos( 42.7 lin mtr)

Night:- 0 Nos(0 lin mtr)



*Today:- 7 column*
*Today:- 42.7 linear mtr*
*Weekly:- (7 columns)42.7 linear mtr*
*Monthly :-(78 columns) 475. 8 linear mtr* 

*Project Commulative* :-

*Total column - 1385 nos* 
*Total linear mtr- 8448.5* 



Today completed column id are as:- 304,321,285,339,320,303,267

Remarks:- less production due t9 RGLT started at 11:45am

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-06 10:41:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610060000'::uuid, '2026-10-06'::date, 'report', 0, 27, 27::int, 164.7::numeric, 1412::int, 8613.2::numeric, NULL::int, 'load_test', 'neutral', 'Load test on the day shift.', '["No column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 06/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 27 Nos(164.7 lin mtr)

Day:- 0 Nos( 0 lin mtr)

Night:- 27 Nos(164.7 lin mtr)



*Today:- 27 column*
*Today:- 164.7 linear mtr*
*Weekly:- (34 columns)207.4 linear mtr*
*Monthly :-(105 columns) 640.5 linear mtr* 

*Project Commulative* :-

*Total column - 1412 nos* 
*Total linear mtr- 8613.2* 


Remarks:- less production due to load test in day shift

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-08 08:54:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610070000'::uuid, '2026-10-07'::date, 'report', 22, 29, 51::int, 311.1::numeric, 1463::int, 8294.3::numeric, 51::int, NULL, NULL, NULL, '["Total metres written as 8294.3; 1463 × 6.1 m = 8924.3 m."]'::jsonb, 'Dear all,
Good morning,

Date- 07/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-1/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 51 Nos(311.1 lin mtr)

Day:- 22 Nos( 134.2 lin mtr)

Night:- 29 Nos(176.9 lin mtr)



*Today:- 51 column*
*Today:- 311.1 linear mtr*
*Weekly:- (85 columns)518.5 linear mtr*
*Monthly :-(156 columns) 951.6 linear mtr* 

*Project Commulative* :-

*Total column - 1463 nos* 
*Total linear mtr- 8294.3* 



Today completed column id are as:- 252,234,216,215,198,180,197,178,161,160,141,124,142,179,162,143,125,106,89,126,107,90,105,88,69,52,70,53,71,54,35,17,34,16,33,51,15,32,87,68,104,123,159,140,176,211,175,158,122,86,103

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-08 09:00:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610080000'::uuid, '2026-10-08'::date, 'report', 18, 25, 43::int, 262.3::numeric, 1506::int, 9186.6::numeric, 43::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 08/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 43 Nos(262.3 lin mtr)

Day:- 18 Nos( 109.8 lin mtr)

Night:- 25 Nos(152.5 lin mtr)



*Today:- 43 column*
*Today:- 262.3 linear mtr*
*Weekly:- (128 columns)780.8 linear mtr*
*Monthly :-(199 columns) 1213.9 linear mtr* 

*Project Commulative* :-

*Total column - 1506 nos* 
*Total linear mtr- 9186.6* 



Today completed column id are :-337,301,354,318,372,336,389,353,407,371,460,424,388,352,319,265,283,282,350,264,281,317,335,299,316,463,481,426,445,462,480,391,355,409,390,373,427,444,408,461,425,479,443

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-09 09:26:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610090000'::uuid, '2026-10-09'::date, 'report', 23, 27, 50::int, 305.0::numeric, 1556::int, 9491.6::numeric, 50::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 09/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 50 Nos(305 lin mtr)

Day:- 23 Nos( 140.3 lin mtr)

Night:- 27 Nos(164.7 lin mtr)



*Today:- 50 column*
*Today:- 305 linear mtr*
*Weekly:- (178 columns)1085.8 linear mtr*
*Monthly :-(249 columns) 1518.9 linear mtr* 

*Project Commulative* :-

*Total column - 1556 nos* 
*Total linear mtr- 9491.6* 



Today completed column id are:-247,229,246,210,228,192,245,209,227,263,280,244,173,191,208,172,155,193,174,156,137,120,138,139,157,121,102,84,101,119,67,50,31,14,85,66,49,30,13,48,12,65,29,83,47,11,100,64,28,136

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-10 10:20:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610100000'::uuid, '2026-10-10'::date, 'report', 20, 21, 41::int, 250.1::numeric, 1597::int, 9741.7::numeric, 41::int, NULL, NULL, NULL, '["Column 350 was already reported on 2026-10-08."]'::jsonb, 'Dear all,
Good morning,

Date- 10/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 41 Nos(250.1 lin mtr)

Day:- 20 Nos( 122 lin mtr)

Night:- 21 Nos(128.1 lin mtr)



*Today:- 41 column*
*Today:- 250.1 linear mtr*
*Weekly:- (219 columns)1335.9 linear mtr*
*Monthly :-(290 columns) 1769 linear mtr* 

*Project Commulative* :-

*Total column - 1597 nos* 
*Total linear mtr- 9741.7* 



Today completed column id are:- 298,262,279,243,226,190,207,225,154,171,189,118,135,153,170,206,261,242,297,315,334,370,351,387,406,423,442,478,459,333,369,405,441,477,278,314,350,386,422,458,368

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-11 11:26:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610110000'::uuid, '2026-10-11'::date, 'report', 11, 26, 37::int, 225.7::numeric, 1634::int, 9967.4::numeric, 37::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 11/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 37 Nos(225.7 lin mtr)

Day:- 11 Nos( 67.1 lin mtr)

Night:- 26 Nos(158.6 lin mtr)



*Today:- 37 column*
*Today:- 225.7 linear mtr*
*Weekly:- (256 columns)1561.6 linear mtr*
*Monthly :-(327 columns) 1994.7 linear mtr* 

*Project Commulative* :-

*Total column - 1634 nos* 
*Total linear mtr- 9967.4* 



Today completed column id are:- 224,260,241,296,277,332,313,349,385,404,421,440,476,457,331,367,403,439,475,456,420,384,348,295,259,312,276,258,294,330,366,402,438,474,455,419,383

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-12 09:04:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610120000'::uuid, '2026-10-12'::date, 'report', 21, 25, 46::int, 280.6::numeric, 1680::int, 10248.0::numeric, 46::int, NULL, NULL, NULL, '[]'::jsonb, 'Dear all,
Good morning,

Date- 12/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 46 Nos(280.6 lin mtr)

Day:- 21 Nos( 128.1 lin mtr)

Night:- 25 Nos(152.5 lin mtr)



*Today:- 46 column*
*Today:- 280.6 linear mtr*
*Weekly:- (46 columns)280.6 linear mtr*
*Monthly :-(373 columns) 2275.3 linear mtr* 

*Project Commulative* :-

*Total column - 1680 nos* 
*Total linear mtr- 10248* 



Today completed column id are:- 188,152,134,117,205,169,133,116,98,223,187,204,240,222,151,186,168,150,132,115,97,82,99,63,81,45,62,80,46,10,27,9,44,26,8,61,25,79,43,7,96,60,24,114,78,42

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-13 09:42:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610130000'::uuid, '2026-10-13'::date, 'report', 23, 24, 47::int, 286.7::numeric, 1727::int, 10534.7::numeric, 47::int, NULL, NULL, NULL, '["Column 370 was already reported on 2026-10-10."]'::jsonb, 'Dear all,
Good morning,

Date- 13/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 47 Nos(286.7 lin mtr)

Day:- 23 Nos( 140.3 lin mtr)

Night:- 24 Nos(146.4 lin mtr)



*Today:- 47 column*
*Today:- 286.7 linear mtr*
*Weekly:- (93 columns)567.3 linear mtr*
*Monthly :-(420 columns) 2562 linear mtr* 

*Project Commulative* :-

*Total column - 1727 nos* 
*Total linear mtr- 10534.7* 



Today completed column id are:- 167,203,185,289,221,202,166,131,149,95,113,130,77,94,59,23,6,5,41,58,22,76,112,148,184,220,238,257,275,274,293,256,292,370,201,237,273,219,255,165,129,93,111,147,183,200,164

Remarks:- 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-14 09:37:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610140000'::uuid, '2026-10-14'::date, 'report', 17, 8, 25::int, 152.5::numeric, 1752::int, 10687.2::numeric, 25::int, 'stone_supply', 'kipl', 'Stone short, and rain.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 14/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 25 Nos(152.5 lin mtr)

Day:- 17 Nos( 103.7 lin mtr)

Night:- 8 Nos(48.8 lin mtr)



*Today:- 25 column*
*Today:- 152.5 linear mtr*
*Weekly:- (118 columns)719.8 linear mtr*
*Monthly :-(445 columns) 2714.5 linear mtr* 

*Project Commulative* :-

*Total column - 1752 nos* 
*Total linear mtr- 10687.2* 



Today completed column id are:- 40,4,21,57,75,92,56,39,3,20,38,2,19,74,55,1,37,128,110,146,91,127,163,73,109

Remarks:- less production due to stone not sufficient and rainfall

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-15 09:25:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610150000'::uuid, '2026-10-15'::date, 'report', 16, 6, 22::int, 134.2::numeric, 1774::int, 10821.4::numeric, NULL::int, 'stone_supply', 'kipl', 'Stone short. At 23:44 Keller wrote that manpower and machines were idle waiting for stone.', '["No column numbers listed."]'::jsonb, 'Dear all,
Good morning,

Date- 15/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 22 Nos(134.2 lin mtr)

Day:- 16 Nos( 97.6 lin mtr)

Night:- 6 Nos(36.6 lin mtr)



*Today:- 22 column*
*Today:- 134.2 linear mtr*
*Weekly:- (140 columns)854 linear mtr*
*Monthly :-(467 columns) 2848.7 linear mtr* 

*Project Commulative* :-

*Total column - 1774 nos* 
*Total linear mtr- 10821.4* 


Remarks:- less production due to stone not sufficient 

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-16 11:16:00+05:30'::timestamptz, 'Saket Kumar (Keller)'),
  ('05c00000-0000-4000-8003-202610170000'::uuid, '2026-10-17'::date, 'report', 0, 23, 23::int, 140.3::numeric, 1797::int, 10961.7::numeric, 23::int, 'stone_supply', 'kipl', 'Stone not available on the day shift.', '[]'::jsonb, 'Dear all,
Good morning,

Date- 17/10/26

Site:- 38.5 MLD STP, srinagar

Project Scope :- 

Nos of column- 1818 nos
Total Linear meter- 11090 linear mtr

Load test -
Single completed :-0/ 2 nos
Group completed :-2/2 nos


Progress update:-

Initial:- 7 nos (42.45 linear mtr)

Today :-
Crane 01(60ton) :- 23 Nos(140.3 lin mtr)

Day:- 0 Nos( 0 lin mtr)

Night:- 23 Nos(140.3 lin mtr)



*Today:- 23 column*
*Today:- 140.3 linear mtr*
*Weekly:- (163 columns)994.3 linear mtr*
*Monthly :-(490 columns) 2989 linear mtr* 

*Project Commulative* :-

*Total column - 1797 nos* 
*Total linear mtr- 10961.7* 



Today completed column id are:- 309,345,381,400,417,436,472,453,435,399,363,327,291,272,308,344,380,416,452,471,470,434,398

Remarks:- less production due to stone not availabke in day shift

Thanks & Regards
KELLER TEAM SRINAGAR', '2026-10-18 09:37:00+05:30'::timestamptz, 'Saket Kumar (Keller)')
) AS d (id, work_date, entry_kind, day_cols, night_cols, total_reported, metres_reported, cumulative_reported, cumulative_m_reported, columns_listed, cause, party, remarks, corrections, source_text, source_posted_at, source_sender)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_load_tests (id, work_id, project_id, code, kind, sequence, location, point_confirmed_on, started_at, completed_on, design_load_t, stages, max_settlement_mm, net_settlement_mm, rebound_mm, status, result_note, signatures, source_text)
SELECT t.id, w.id, w.project_id, t.code, t.kind, t.sequence, t.location, t.point_confirmed_on, t.started_at, t.completed_on, t.design_load_t, t.stages, t.max_settlement_mm, t.net_settlement_mm, t.rebound_mm, t.status, t.result_note, t.signatures, t.source_text
FROM (VALUES
  ('05c00000-0000-4000-8004-000000000001'::uuid, 'RGLT-1', 'group', 1, NULL, NULL::date, '2026-09-15 12:00:00+05:30'::timestamptz, '2026-09-16'::date, 202.7::numeric, '[{"label": "20%", "pct": 20, "theoreticalT": 40.5, "actualT": 42.4, "holdMin": 90, "settlementMm": 0.5}, {"label": "40%", "pct": 40, "theoreticalT": 81.1, "actualT": 84.8, "holdMin": 90, "settlementMm": 1.38}, {"label": "60%", "pct": 60, "theoreticalT": 121.6, "actualT": 127.2, "holdMin": 60, "settlementMm": 2.93}, {"label": "80%", "pct": 80, "theoreticalT": 162.2, "actualT": 162.6, "holdMin": 60, "settlementMm": 5.49}, {"label": "100%", "pct": 100, "theoreticalT": 202.7, "actualT": 205.0, "holdMin": 60, "settlementMm": 8.34}, {"label": "100%, 12-hour hold", "pct": 100, "theoreticalT": 202.7, "actualT": 205.0, "holdMin": 720, "settlementMm": 8.58}, {"label": "110%", "pct": 110, "theoreticalT": 223.0, "actualT": 226.2, "holdMin": 60, "settlementMm": 10.44}, {"label": "110%, 4-hour hold", "pct": 110, "theoreticalT": 223.0, "actualT": 226.2, "holdMin": 240, "settlementMm": 10.58}]'::jsonb, 10.58::numeric, NULL::numeric, NULL::numeric, 'results', 'Loading stages as Keller posted them on 16 Sep. Unloading, net settlement and the acceptance limit are not in the record. Started in front of UEED and KIPL representatives; the pit was excavated and the blanket laid on 12 Sep.', NULL::jsonb, 'IMG-20260915-WA0008.jpg (file attached)
RGLT-1 Started infront of UEED and KIPL represntative.

*Load test update*
              *(Routine 1st Group load test)* 


 *20%  load theoratical load-40.5MT Actual load-42.4 MT* 
90 minutes settlement- 0.50mm

 *40% load theoratical load-81.1MT Actual load-84.8 MT* 
90 minutes settlement-1. 38mm

 *60% load theoratical load-121.6MT Actual load-127.2 MT* 
60 minutes settlement- 2.93mm

 *80%load theoratical load-162.2MT Actual load-162.6 MT* 
60 minutes settlement- 5.49mm

 *100%load theoratical load-202.7MT Actual load-205.0 MT* 
60 minutes settlement- 8.34mm 

         *Observetion* 

12hours settlement - 8.58mm

 *110% load theoratical load-223.0MT Actual load-226.2 MT*
60 minutes settlement- 10.44mm

*4hr observation*
Settlement- 10.58 mm'),
  ('05c00000-0000-4000-8004-000000000002'::uuid, 'RGLT-2', 'group', 2, NULL, '2026-09-21'::date, '2026-10-05 11:45:00+05:30'::timestamptz, '2026-10-08'::date, NULL::numeric, '[]'::jsonb, NULL::numeric, NULL::numeric, NULL::numeric, 'no_results', 'UEED confirmed the test point on 21 Sep (site visit at 2 pm). Started 5 Oct at 11:45; the 8 Oct report counts both group tests done. The readings were never posted in the group.', NULL::jsonb, 'This is to inform you that the UEED representative will be visiting the site at 2:00 PM today for confirmation of the RGLT-2 test point.
Accordingly, Keller is requested to make all necessary arrangements and ensure that the site is fully prepared for the test/inspection at the scheduled time.

Dear sir. Tomorrow we will start load test at 10 am aprx fyi'),
  ('05c00000-0000-4000-8004-000000000003'::uuid, 'RSLT-1', 'single', 1, NULL, NULL::date, NULL::timestamptz, '2026-10-22'::date, 67.5::numeric, '[{"label": "20% (unloading)", "pct": 20, "theoreticalT": 13.5, "actualT": 14.1, "holdMin": 30, "settlementMm": 3.27}, {"label": "0% (unloaded)", "pct": 0, "theoreticalT": 0, "actualT": 0, "holdMin": 30, "settlementMm": 2.86}]'::jsonb, 4.12::numeric, 2.86::numeric, 1.26::numeric, 'results', 'From the photographed sheet: gross 4.12 mm, rebound 1.26 mm, net 2.86 mm. Only the last unloading stages are on the page photographed. Design load taken as 67.5 t from "20% = 13.5 t". The sheet is printed "Routine Group column Plate Load Test" and is signed for Keller only; the KIPL and UEED boxes are blank.', '{"keller": true, "kipl": false, "ueed": false}'::jsonb, 'IMG-20261022-WA0060.jpg (file attached)
1st RSLT completed. 
Gross settlement- 4.12mm
Rebound- 1.26mm
Net settlement-2.86mm'),
  ('05c00000-0000-4000-8004-000000000004'::uuid, 'RSLT-2', 'single', 2, NULL, NULL::date, NULL::timestamptz, NULL::date, NULL::numeric, '[]'::jsonb, NULL::numeric, NULL::numeric, NULL::numeric, 'not_recorded', 'In the scope (2 single tests) but nowhere in the group: no date, no readings.', NULL::jsonb, NULL)
) AS t (id, code, kind, sequence, location, point_confirmed_on, started_at, completed_on, design_load_t, stages, max_settlement_mm, net_settlement_mm, rebound_mm, status, result_note, signatures, source_text)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;

INSERT INTO vsc_events (id, work_id, project_id, occurred_at, kind, raised_by, author, title, detail, party, status, follow_up, source_text)
SELECT e.id, w.id, w.project_id, e.occurred_at, e.kind, e.raised_by, e.author, e.title, e.detail, e.party, e.status, e.follow_up, e.source_text
FROM (VALUES
  ('05c00000-0000-4000-8005-000000000001'::uuid, '2026-08-03 14:45:00+05:30'::timestamptz, 'instruction', 'kipl', 'Suhaib Ubaid (KIPL)', 'What the daily report must show', 'KIPL marked up Keller''s daily report format: the coordinates of every column, the cut-off length, and the cut-off level (1583.100). Keller sent the revised format on 4 Aug and KIPL accepted it.', NULL, 'closed', 'Format accepted 4 Aug.', 'IMG-20260803-WA0032.jpg (file attached)
@Saket as discussed, incorporate the Points as mentioned in the DPR

[04/08/2026 11:27] Suhaib Ubaid (KIPL): Yes it is ok'),
  ('05c00000-0000-4000-8005-000000000002'::uuid, '2026-08-04 12:52:00+05:30'::timestamptz, 'inspection', 'kipl', 'Rashid (KIPL office)', 'Column positions checked in the field', 'KIPL verified the stone column coordinate positions on the ground.', NULL, 'info', NULL, 'IMG-20260804-WA0037.jpg (file attached)
Field Verification of Stone Column coordinate Positions.'),
  ('05c00000-0000-4000-8005-000000000003'::uuid, '2026-08-06 11:59:00+05:30'::timestamptz, 'commercial', 'kipl', 'Shah Zubair (KIPL site)', 'Keller loader used for KIPL work: 1.5 hours', 'Keller''s loader shifted metal for KIPL''s road upgrade. KIPL asked Keller to keep 1 hour 30 minutes on record. Meter photo at 10:29 shows 10,350.4 hours.', 'kipl', 'open', 'Expect it on Keller''s bill.', 'It’s 1.30hrs @Saket keep it on record

[06/08/2026 11:57] Er Wajih (KIPL): IMG-20260806-WA0012.jpg (file attached)
Loader stop meter reading for kipl work (Metal shifting for road upgradation)'),
  ('05c00000-0000-4000-8005-000000000004'::uuid, '2026-08-06 22:10:00+05:30'::timestamptz, 'document', 'keller', 'Saket Kumar (Keller)', 'Coordinates of all 1,818 columns shared', 'Keller shared the Excel sheet of column coordinates (probe numbers 1–1,818, easting and northing).', NULL, 'info', NULL, '@Gowhar Shah @Suhaib Ubaid sir as we discuused to share cordinates in group. please find the excel sheet of column cordinates of all columns
12/08/2026, 10:53 - Saket Keller added Keller site team.'),
  ('05c00000-0000-4000-8005-000000000005'::uuid, '2026-08-13 13:15:00+05:30'::timestamptz, 'visit', 'irma', 'Shah Zubair (KIPL site)', 'IRMA, AMRUT 2.0 and UEED review visit', 'The Independent Review and Monitoring Agency, AMRUT 2.0 representatives and the JE UEED reviewed the VSC works, the sewer network with IPSs, and the RMC plant.', NULL, 'info', NULL, '<Media omitted>
Today, the Independent Review and Monitoring Agency (IRMA), along with representatives from AMRUT 2.0 and JE UEED, visited the project site for an overall review of the ongoing works.

The visit covered a comprehensive review of the Vibro Stone Column (VSC) works, Sewer Network including IPS’s, and the RMC Plant installed by M/s Wani Infra. The progress and ongoing activities at the respective work fronts were reviewed and discussed during the visit.'),
  ('05c00000-0000-4000-8005-000000000006'::uuid, '2026-08-19 10:49:00+05:30'::timestamptz, 'milestone', 'keller', 'Rao (Keller)', 'First production column: No. 897 (Basin 2)', 'VSC production began with column 897.', NULL, 'info', NULL, '<Media omitted>
1st column started 
Column ID 897'),
  ('05c00000-0000-4000-8005-000000000007'::uuid, '2026-08-19 23:31:00+05:30'::timestamptz, 'instruction', 'kipl', 'Gowhar Shah (KIPL, Project Manager)', 'No senior supervision; Basin 2 waterlogged', 'KIPL''s PM wrote that Keller had no senior site management at site and asked for one to be deployed. Water tank overflow had submerged the north-western side of Basin 2; Keller to assess, address it and prevent a repeat. KIPL''s site team added that the approach road built for material dumping had affected the area, as they had warned during the 16th bore.', 'keller', 'info', NULL, 'IMG-20260819-WA0048.jpg (file attached)
Dear Keller Team,
There is a noticeable lack of senior-level supervision at the site. Kindly deploy a senior site management representative on a regular basis to ensure proper supervision, coordination, and smooth execution of the VSC works.
Further, due to water logging caused by overflow from the water tanks, Basin No. 2 has become submerged on the north-western side. You are requested to assess and address the situation as per the technical requirements and site conditions.
Kindly keep your team vigilant and take necessary preventive measures to ensure that such an issue does not occur again in the future.
Regards,
Gowhar Shah

[19/08/2026 23:39] Shah Zubair (KIPL site): IMG-20260819-WA0066.jpg (file attached)
Sir The approach road developed for material dumping has also affected the surrounding area. I had already raised this concern with them in the evening when they were carrying out the  16th bore and advised them to look for an alternative. Had a solution been worked out at that time, the situation could have been avoided'),
  ('05c00000-0000-4000-8005-000000000008'::uuid, '2026-08-20 21:01:00+05:30'::timestamptz, 'instruction', 'kipl', 'Shah Zubair (KIPL site)', 'Reporting rules for Keller', 'Keep the daily report format, with the running total updated shift by shift. Completed-column printouts weekly; Keller''s other formats daily, countersigned by KIPL''s representative.', NULL, 'info', NULL, 'Mr. Rao Ji, the format Saket is submitting is fine. You may continue with the same format, but please ensure that the cumulative number of completed columns is updated shift-wise.

As far as submission is concerned, please keep the submissions on a weekly basis. The remaining formats maintained by your team will be provided on a daily basis, duly counter-signed by the KIPL representative.

[20/08/2026 20:56] Rao (Keller): Sir tomorrow onwards  I will be submitted completed columns number printout, plz keep it and file for ur knowledge'),
  ('05c00000-0000-4000-8005-000000000009'::uuid, '2026-08-21 10:19:00+05:30'::timestamptz, 'meeting', 'kipl', 'Shah Zubair (KIPL site)', 'Keller called to a site meeting', 'All executing members of the Keller team called to the conference hall (portacabin 2) at 10:30, as directed by KIPL''s PM.', NULL, 'info', NULL, 'All executing members of  Keller team  are requested to assemble in the Conference Hall (portacabin 2) The meeting will start sharply at 10:30 AM.'),
  ('05c00000-0000-4000-8005-000000000010'::uuid, '2026-08-27 12:42:00+05:30'::timestamptz, 'approval', 'kipl', 'Shah Zubair (KIPL site)', 'One more basin permitted, after the group load test report', 'Permission had covered Basin 2 only. After follow-up the department allowed one more basin, but the third basin can start only once the group plate load test report is submitted and received.', NULL, 'closed', 'Group load test 1 ran 15–16 Sep.', 'Good afternoon Team 
Basin No. 2 is now almost nearing completion. As you are aware, initially permission from the Department was available for only one basin, i.e., Basin No. 2. However, after continuous coordination and follow-up, we have successfully obtained permission for one additional basin.

It is important to note that the permission to commence the third basin is subject to submission and receipt of the Group PLT report. The Department has specifically stipulated that the PLT report must be received before approval/consent for starting the third basin can be granted.

Accordingly, the commencement of the third basin is directly dependent on the timely receipt and submission of the Group PLT report. All concerned are requested to accord priority to the same to avoid any delay in further basin activities.
Regards 
Shah Zubair'),
  ('05c00000-0000-4000-8005-000000000011'::uuid, '2026-08-29 16:19:00+05:30'::timestamptz, 'incident', 'kipl', 'Gowhar Shah (KIPL, Project Manager)', 'Work stopped: Keller''s loader broke down', 'Keller stopped VSC work when its loader broke down. KIPL''s PM asked for a loader urgently: the UEED Chief Engineer and Executive Engineer were visiting the next day. Keller arranged a loader and mechanic; the night shift fed stone with an excavator.', 'keller', 'closed', 'Night shift restarted the same evening.', 'Dear Team,
Due to a breakdown of the loader, Keller has temporarily stopped the VSC works at site.
I attended the review meeting with the Chief Engineer, UEED, wherein he informed me that he will be visiting the site tomorrow along with the Executive Engineer.
In view of the above, you are requested to kindly arrange a suitable loader on an urgent basis so that the VSC works can be resumed before the site visit and the visit becomes fruitful with visible progress at site.
Your immediate support in arranging the loader is highly appreciated.

Regards,
Gowhar Shah
Project Manager
Khilari Infrastructure Pvt. Ltd.

[29/08/2026 16:31] Saket Kumar (Keller): Ok sir. We are arranging wheel loader and mechanich as well.

[29/08/2026 21:46] Saket Kumar (Keller): Dear sir. FYI 
Night shift started with the help of excavator instead of loader stone feeding.'),
  ('05c00000-0000-4000-8005-000000000012'::uuid, '2026-09-02 13:30:00+05:30'::timestamptz, 'incident', 'lcma', 'Shah Zubair (KIPL site)', 'LCMA complaint: discharge water polluting the nallah', 'An LCMA supervisor complained that water discharged from site was entering the nallah and polluting it downstream, and called his AEE to inspect. KIPL told Keller to start the inlet motor and dilute at once. Keller started dilution at 15:04 and asked KIPL for a designated discharge area.', 'keller', 'info', 'Dilution started 15:04; mud clearance in progress.', 'IMMEDIATE ATTENTION 

An LCMA supervisor has visited the site and raised a concern that the water being discharged from our site is allegedly entering the Nallah and causing pollution of the downstream water body. I clarified that we are carrying out dilution simultaneously as part of the ongoing process; however, he has now also called his AEE for a site inspection.

Accordingly, I have already instructed Mr. Saket to immediately start the inlet motor and initiate the dilution process. Mr. Saket will be starting the dilution shortly, hopefully, without any further delay.

Please treat this matter as immediate and critical and ensure that the dilution process is made operational at the earliest, so that the situation is properly managed before further officers visit the site. Any subsequent observations from the concerned officers should be addressed accordingly at site.

[02/09/2026 15:04] Saket Kumar (Keller): Sir, at temporary basis we have started dilution. Please provide a designated area for water discharge.'),
  ('05c00000-0000-4000-8005-000000000013'::uuid, '2026-09-04 18:21:00+05:30'::timestamptz, 'instruction', 'kipl', 'Gowhar Shah (KIPL, Project Manager)', 'Whole area submerged by VSC reject water', 'KIPL''s PM wrote that Keller had gone ahead at its own discretion and the whole area was submerged by VSC reject water, citing negligence, inadequate supervision and non-compliance; work to follow the approved method. Keller started a pump, added a second pump set-up and bought a net to keep debris out of it.', 'keller', 'info', NULL, 'IMG-20260904-WA0026.jpg (file attached)
Dear Keller Team:
Despite the protracted correspondence and deliberations regarding the matter, Keller has proceeded with the works at its own discretion. Today, it has been observed that the entire area has been submerged due to reject water from the VSC, which appears to be a result of negligence, inadequate supervision, and non-compliance with the instructions issued.
This situation clearly indicates that the necessary instructions are not being followed properly. You are therefore once again requested to strictly execute the works as per the approved methodology and instructions, and ensure proper supervision at site to prevent water logging and avoid any further damage or disruption due to such negligence.
Kindly treat the matter as urgent and take immediate corrective measures.

[04/09/2026 18:40] Keller site team: Already hp pump is started  and we are doing another pump set up for water though out. From tomorrow.

[04/09/2026 19:12] Saket Kumar (Keller): IMG-20260904-WA0032.jpg (file attached)
Sir,sorry for late, we are taking instruction seriously so we went to purchase a net for the same pump because small pieces of wood and debris were getting stuck when operating the pump from that location. The net has now been purchased and brought to site, and the pump has also been started.'),
  ('05c00000-0000-4000-8005-000000000014'::uuid, '2026-09-11 08:58:00+05:30'::timestamptz, 'dispute', 'kipl', 'Gowhar Shah (KIPL, Project Manager)', '"No stone" disputed by KIPL', 'Keller announced VSC work suspended for lack of stone. KIPL''s PM replied that this was not correct: material had arrived during the night and that morning. KIPL''s site team posted photos of VSC work in progress at 10:03.', 'disputed', 'info', NULL, 'It is clarified that the statement regarding suspension of work due to non-availability of material is not correct. Material has already arrived at site during the night as well as this morning. Therefore, the reason cited for suspension of work is misleading and does not reflect the actual site situation.
You are requested to verify the facts at site before communicating such information in the WhatsApp group and ensure that the actual status is conveyed correctly.

[11/09/2026 08:21] Saket Kumar (Keller): @Gowhar Shah @Zubair
FYI-  sir today, VSC work will remain suspended as there is no stone available at the site.

[11/09/2026 10:03] Shah Zubair (KIPL site): <Media omitted>
VSC works currently in progress'),
  ('05c00000-0000-4000-8005-000000000015'::uuid, '2026-09-21 11:21:00+05:30'::timestamptz, 'visit', 'ueed', 'Gowhar Shah (KIPL, Project Manager)', 'UEED to confirm the second group test point', 'UEED''s representative visited at 2 pm to confirm the point for group load test 2.', NULL, 'closed', NULL, 'This is to inform you that the UEED representative will be visiting the site at 2:00 PM today for confirmation of the RGLT-2 test point.
Accordingly, Keller is requested to make all necessary arrangements and ensure that the site is fully prepared for the test/inspection at the scheduled time.'),
  ('05c00000-0000-4000-8005-000000000016'::uuid, '2026-09-25 23:05:00+05:30'::timestamptz, 'safety', 'keller', 'Saket Kumar (Keller)', 'Safety motivational programme', 'Keller held a safety motivational programme with KIPL taking part.', NULL, 'info', NULL, 'IMG-20260925-WA0024.jpg (file attached)
Dear KIPL Team,
On behalf of the Keller team, we would like to express our sincere gratitude to the entire KIPL team for your valuable support and active participation in today''s Safety Motivational Programme.
Your presence, encouragement, and commitment towards promoting a strong safety culture made the programme meaningful and successful.
We truly appreciate your continued cooperation and support in ensuring a safe working environment for everyone.
Thank you for being a valuable part of this initiative. 🤝
Regards,
Keller Ground Engineering India Pvt. Ltd.'),
  ('05c00000-0000-4000-8005-000000000017'::uuid, '2026-09-27 10:32:00+05:30'::timestamptz, 'notice', 'kipl', 'Shah Zubair (KIPL site)', 'Stone supply cut by a Geology & Mining restriction', 'Because of Geology & Mining Department restrictions overnight, only 27 trips of material reached site against 40–45 planned. KIPL expected supply to normalise once the restriction lifted.', 'kipl', 'info', NULL, 'Due to certain restrictions imposed by the Geology & Mining Department for yesterday night till morning , only 27 trips of material could be received at site yesterday against the planned target of 40–45 trips.
The limited availability of material has affected the ongoing site activities. However, we are expecting the supply to be streamlined from tonight, subject to the lifting of the prevailing restrictions, and efforts are being made to ensure the required material flow at site.
We appreciate everyone’s understanding and cooperation in this regard.
Regards,
KIPL Team'),
  ('05c00000-0000-4000-8005-000000000018'::uuid, '2026-10-04 12:23:00+05:30'::timestamptz, 'milestone', 'keller', 'Saket Kumar (Keller)', 'Basin 1 started', 'First column in Basin 1 (columns 1–486).', NULL, 'info', NULL, 'Basin 1.

[04/10/2026 12:22] Saket Kumar (Keller): IMG-20261004-WA0020.jpg (file attached)
First column STARTED'),
  ('05c00000-0000-4000-8005-000000000019'::uuid, '2026-10-15 23:44:00+05:30'::timestamptz, 'commercial', 'keller', 'Saket Kumar (Keller)', 'Keller: manpower and machines idle waiting for stone', 'Keller wrote that its manpower and machines were idle waiting for stone. With the reports blaming stone on 10–12 Sep, 27 Sep and 14–17 Oct, this is the basis of an idle-time claim against KIPL.', 'kipl', 'open', 'Watch for an idle-time claim from Keller.', 'Sir waiting for stone. Manpower & machines got idle.'),
  ('05c00000-0000-4000-8005-000000000020'::uuid, '2026-10-19 12:16:00+05:30'::timestamptz, 'milestone', 'keller', 'Saket Kumar (Keller)', 'VSC work completed', 'Keller announced the VSC work complete; the last daily report (17 Oct) stood at 1,797 columns. Keller thanked KIPL''s PM and site team.', NULL, 'info', NULL, 'IMG-20261019-WA0023.jpg (file attached)
🎉 VSC Work Successfully Completed! 🎉

We are pleased to announce the successful completion of VSC work at our site. To celebrate this achievement, a cake-cutting ceremony was organized today with the team.

This milestone was possible through the dedication, hard work, and teamwork of everyone involved. Thank you all for your valuable contributions and support.

Congratulations to the entire team on this achievement! 👏🎂

[19/10/2026 14:01] Kaushak Pathania (Keller): Dear KIPL team.


Thank u for your support throughout the project 
Special thanks To Gowhar Shah sir and ZUBAIR sir for your continuous support'),
  ('05c00000-0000-4000-8005-000000000021'::uuid, '2026-10-29 11:57:00+05:30'::timestamptz, 'instruction', 'kipl', 'Shah Zubair (KIPL site)', 'Site not levelled: jumbo bags dumped in Basin 1', 'KIPL directed Keller to remove the soil-filled jumbo bags dumped in Basin 1 and to level and dress the whole area before handover, as the contract requires, after repeated instructions from the PM. Keller cleared the bags by 13:18 and started levelling, and asked where to dispose of the torn bags.', 'keller', 'open', 'Bags cleared and levelling started 29 Oct; handover of a level site not confirmed in the group.', 'Attention: Keller Team

As per the contractual obligations, the entire work area must be properly levelled and handed over upon completion of VSC works. However, the present site condition remains unacceptable, particularly in Basin No. 1, where soil-filled jumbo bags have been dumped in an unplanned and non-technical manner.

Despite repeated instructions from our respected Project Manager, no satisfactory rectification has been carried out to date.

Keller is hereby directed to immediately arrange the proper disposal/removal of all jumbo bags and ensure proper levelling and dressing of the entire affected area in accordance with contractual requirements. This matter must be treated as a priority and rectified without any further delay.

[29/10/2026 12:41] Saket Kumar (Keller): VID-20261029-WA0021.mp4 (file attached)
Jumbo bag removing in progress

[29/10/2026 12:42] Saket Kumar (Keller): Sir plz share the location to dispose the rugged jumbo bag

[29/10/2026 13:18] Saket Kumar (Keller): VID-20261029-WA0023.mp4 (file attached)
All jumbo bag cleared.  Area leveling started
05/12/2026, 17:03 - Er Wajih changed their phone number to a new number. Message or add the new number')
) AS e (id, occurred_at, kind, raised_by, author, title, detail, party, status, follow_up, source_text)
CROSS JOIN (SELECT id, project_id FROM vsc_works WHERE id = '05c00000-0000-4000-8000-000000000001'::uuid) w
ON CONFLICT (id) DO NOTHING;
