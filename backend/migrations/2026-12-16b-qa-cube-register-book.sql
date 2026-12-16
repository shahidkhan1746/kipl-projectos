-- The handwritten concrete cube register, page with S.No 24 to 27: the
-- Blower Room piles, M30, cast 15 to 23 Sep 2026, as the book has them.
--
--   S.No  Cast    Piles        7-day (kN)    avg    28-day (kN)   avg
--   24    15 Sep  P-01, P-02   510 530 500   22.82  790 810 760   34.96
--   25    16 Sep  P-03, P-04   550 540 490   23.41  810 760 800   35.11
--   26    22 Sep  P-05, P-06   520 560 510   23.56  780 820 750   34.81
--   27    23 Sep  P-07, P-08   500 490 480   21.78  800 820 760   35.26
--
-- Weights are grams as the book writes them (8240 = 8.24 kg); density is
-- weight / 3375 cm³ and strength is load / 22.5, and every density, strength
-- and average the book shows comes out of these figures to the last digit.
-- S.No 27's third 28-day load can be read as 766; it is 760, which is what
-- the book's 33.78 N/mm² and its average of 35.26 were worked from.
--
-- The 7-day prediction and status are what the app's own predictor gives for
-- these loads (S.No 27 projected 29.29 against fck 30, so AT_RISK at 7 days;
-- it then passed at 35.26). Every line on the page is signed by KIPL and none
-- by UEED, so the UEED signatures go in as not signed.
--
-- Added once, ever (seed_markers), so a deleted set stays deleted. A set is
-- skipped if its S.No is already taken in the project, or if a Blower Room
-- set of the same grade cast the same day was entered by hand.
CREATE TABLE IF NOT EXISTS seed_markers (
  name varchar(120) PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);

WITH marker AS (
  INSERT INTO seed_markers (name)
  SELECT 'qa-cube-register-book-sno-24-27' FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
  ON CONFLICT (name) DO NOTHING
  RETURNING name
)
INSERT INTO qa_cube_tests (
  id, project_id, register_no, sample_code, pour_location, structure_element, grade, cement_type,
  cast_date, curing_method, curing_temp_celsius, fck_required_mpa, cube_count, mix_type,
  test_7d_date, break_7d_date, load_7d_1_kn, load_7d_2_kn, load_7d_3_kn,
  weight_7d_1_g, weight_7d_2_g, weight_7d_3_g, avg_strength_7d_mpa, predicted_28d_mpa, status_7d,
  signed_kipl_7d, signed_ueed_7d,
  test_28d_date, break_28d_date, load_28d_1_kn, load_28d_2_kn, load_28d_3_kn,
  weight_28d_1_g, weight_28d_2_g, weight_28d_3_g, avg_strength_28d_mpa, status_28d,
  signed_kipl_28d, signed_ueed_28d,
  overall_status, remarks
)
SELECT v.id, p.id::text, v.register_no, v.sample_code, v.pour_location, 'Pile', 'M30', 'OPC_53',
  v.cast_date, 'Water Curing', 20, 30, 6, 'design',
  v.cast_date + 7, v.break_7d, v.l7_1, v.l7_2, v.l7_3,
  v.w7_1, v.w7_2, v.w7_3, v.avg7, v.pred28, v.status7,
  true, false,
  v.cast_date + 28, v.break_28d, v.l28_1, v.l28_2, v.l28_3,
  v.w28_1, v.w28_2, v.w28_3, v.avg28, 'PASSED',
  true, false,
  'COMPLETED_PASSED', v.remarks
FROM (VALUES
  ('c0be0000-0000-4000-8000-000000000024'::uuid, 24, 'REG-024', 'Blower Room P-01, P-02', DATE '2026-09-15',
   DATE '2026-09-22', 510.0, 530.0, 500.0, 8240.0, 8192.0, 8224.0, 22.82, 30.69, 'ON_TRACK',
   DATE '2026-10-13', 790.0, 810.0, 760.0, 8321.0, 8290.0, 8271.0, 34.96,
   'From the handwritten cube register, S.No 24. Signed by KIPL; UEED has not countersigned.'),
  ('c0be0000-0000-4000-8000-000000000025'::uuid, 25, 'REG-025', 'Blower Room P-03, P-04', DATE '2026-09-16',
   DATE '2026-09-23', 550.0, 540.0, 490.0, 8129.0, 8221.0, 8344.0, 23.41, 31.48, 'ON_TRACK',
   DATE '2026-10-14', 810.0, 760.0, 800.0, 8262.0, 8250.0, 8310.0, 35.11,
   'From the handwritten cube register, S.No 25. Signed by KIPL; UEED has not countersigned.'),
  ('c0be0000-0000-4000-8000-000000000026'::uuid, 26, 'REG-026', 'Blower Room P-05, P-06', DATE '2026-09-22',
   DATE '2026-09-29', 520.0, 560.0, 510.0, 8219.0, 8341.0, 8330.0, 23.56, 31.68, 'ON_TRACK',
   DATE '2026-10-20', 780.0, 820.0, 750.0, 8210.0, 8192.0, 8159.0, 34.81,
   'From the handwritten cube register, S.No 26. Signed by KIPL; UEED has not countersigned.'),
  ('c0be0000-0000-4000-8000-000000000027'::uuid, 27, 'REG-027', 'Blower Room P-07, P-08', DATE '2026-09-23',
   DATE '2026-09-30', 500.0, 490.0, 480.0, 8310.0, 8421.0, 8217.0, 21.78, 29.29, 'AT_RISK',
   DATE '2026-10-21', 800.0, 820.0, 760.0, 8297.0, 8203.0, 8222.0, 35.26,
   'From the handwritten cube register, S.No 27. Signed by KIPL; UEED has not countersigned. The third 28-day load can be read as 766 in the book; 760 is what its 33.78 N/mm² and average of 35.26 were worked from.')
) AS v (id, register_no, sample_code, pour_location, cast_date,
        break_7d, l7_1, l7_2, l7_3, w7_1, w7_2, w7_3, avg7, pred28, status7,
        break_28d, l28_1, l28_2, l28_3, w28_1, w28_2, w28_3, avg28,
        remarks)
CROSS JOIN (SELECT id FROM projects WHERE id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96') p
CROSS JOIN marker
WHERE NOT EXISTS (
  SELECT 1 FROM qa_cube_tests q
  WHERE q.project_id = p.id::text
    AND (q.register_no = v.register_no
         OR (q.cast_date = v.cast_date AND q.grade = 'M30' AND q.pour_location ILIKE '%blower%'))
)
ON CONFLICT (id) DO NOTHING;
