-- The concrete cube register as the site keeps it by hand: each set has the
-- book's serial number, every cube is weighed before it is crushed (the
-- density, weight / 3375 cm³, shows a badly compacted or short cube), and each
-- day's line is signed by KIPL and by UEED.
--
--   register_no             the book's S.No (one per set of six cubes)
--   weight_7d_1_g .. _3_g   cube weights at the 7-day break, grams (8240)
--   weight_28d_1_g .. _3_g  cube weights at the 28-day break, grams
--   signed_kipl_7d / _28d   KIPL's signature against that day's line
--   signed_ueed_7d / _28d   UEED's signature against that day's line
--
-- Weights and signatures say nothing about strength, so a set already crushed
-- keeps its results and verdict; they can be filled in afterwards.
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS register_no INTEGER;
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS weight_7d_1_g NUMERIC(8, 1);
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS weight_7d_2_g NUMERIC(8, 1);
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS weight_7d_3_g NUMERIC(8, 1);
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS weight_28d_1_g NUMERIC(8, 1);
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS weight_28d_2_g NUMERIC(8, 1);
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS weight_28d_3_g NUMERIC(8, 1);
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS signed_kipl_7d BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS signed_ueed_7d BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS signed_kipl_28d BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE qa_cube_tests ADD COLUMN IF NOT EXISTS signed_ueed_28d BOOLEAN NOT NULL DEFAULT false;

-- One serial number per set within a project, as in the book. Partial, so
-- the sets logged before the book's numbers were entered (NULL) are unaffected.
CREATE UNIQUE INDEX IF NOT EXISTS uq_qa_cube_tests_register_no
  ON qa_cube_tests (project_id, register_no) WHERE register_no IS NOT NULL;
