-- Hours and minutes for the DG set only.
--
-- The DG set's controller reads "Run Hrs: 1094 hrs 48 min", so its reading is
-- entered as hours and minutes. The excavators' and the JCB's hour meters read
-- decimal hours, 7644.5, and are entered as they read; tippers stay on the
-- odometer. Each machine says which way its hour meter reads.
--
-- Additive and idempotent. The flag is set once per machine, while it is still
-- empty: a DG set, genset or generator (by whole word in the name or type) on
-- an hour meter reads hours and minutes, anything else does not. A machine
-- changed by hand afterwards keeps its setting, and machines added in the app
-- are always given one.
ALTER TABLE fuel_machines ADD COLUMN IF NOT EXISTS meter_minutes boolean;

UPDATE fuel_machines
SET meter_minutes = (meter_unit = 'hours'
  AND (name ~* '\m(dg|d\.g|gen-?sets?|generators?)\M'
       OR COALESCE(kind, '') ~* '\m(dg|d\.g|gen-?sets?|generators?)\M'))
WHERE meter_minutes IS NULL;
