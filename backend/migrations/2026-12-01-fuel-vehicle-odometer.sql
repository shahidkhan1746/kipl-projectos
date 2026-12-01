-- Road vehicles run on an odometer, not an hour meter.
--
-- A machine added under Machines starts on "Hour meter", so a tipper added
-- that way had its burn worked out in litres per hour, which means nothing
-- for a truck. Its readings were the odometer all along (a tipper has no
-- hour meter), so the unit is corrected and the same numbers now give its
-- mileage in km per litre.
--
-- Only clear road vehicles, by whole word in the name or type: tipper,
-- dumper, truck, tanker, car, jeep, pickup, Bolero. Tractors and plant keep
-- their hour meters. Idempotent: once on km, nothing matches again.
UPDATE fuel_machines
SET meter_unit = 'km', updated_at = now()
WHERE meter_unit = 'hours'
  AND (name ~* '\m(tippers?|dumpers?|trucks?|tankers?|cars?|jeeps?|pick-?ups?|bolero)\M'
       OR COALESCE(kind, '') ~* '\m(tippers?|dumpers?|trucks?|tankers?|cars?|jeeps?|pick-?ups?|bolero)\M');
