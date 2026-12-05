-- Hour meters are read as hours and minutes, as the DG set's panel shows them
-- ("1094 hrs 48 min"), and stored as decimal hours. One decimal place kept
-- them only to the nearest 6 minutes; two keep every minute exactly: m/60
-- rounded to 0.01 h is never more than 0.3 min out, so it reads back as the
-- same minute. Odometer readings in km are unaffected.
--
-- Widening the scale keeps every existing value. Idempotent: only runs while
-- the column still has one decimal place.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns
             WHERE table_name = 'fuel_entries' AND column_name = 'meter_reading' AND numeric_scale = 1) THEN
    ALTER TABLE fuel_entries ALTER COLUMN meter_reading TYPE numeric(12,2);
  END IF;
END $$;
