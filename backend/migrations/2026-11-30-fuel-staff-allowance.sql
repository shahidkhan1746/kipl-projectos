-- Staff vehicles in the diesel register: a staff member's own car or bike,
-- given diesel from the site store as an allowance. The first is Rinku's
-- car: he operates the Komatsu and works late, so the company gives him diesel
-- for the commute, 10 L at a time, entered by hand each time.
--
-- It comes out of stock and is costed like any issue, but it is not plant:
-- no meter reading is asked for, it has no burn rate, and the register lists
-- it apart from the machines as "given to staff". Entered against the
-- Komatsu, it would have inflated the machine's burn; left out, the stock
-- would come up 10 L short each time with nothing to show why.
--
-- Additive and idempotent: runs on every boot, changes nothing after the first.

-- The ownership rule gains 'staff'; a staff vehicle names its person in owner_name.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fuel_machines_values_check'
             AND pg_get_constraintdef(oid) NOT LIKE '%staff%') THEN
    ALTER TABLE fuel_machines DROP CONSTRAINT fuel_machines_values_check;
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fuel_machines_values_check') THEN
    ALTER TABLE fuel_machines ADD CONSTRAINT fuel_machines_values_check CHECK (
      ownership IN ('owned', 'hired', 'staff') AND fuel_type IN ('diesel', 'petrol') AND meter_unit IN ('hours', 'km')
      AND (ownership = 'owned' OR NULLIF(TRIM(owner_name), '') IS NOT NULL));
  END IF;
END $$;

-- Rinku's car, unless someone has already added a vehicle for him.
INSERT INTO fuel_machines (id, project_id, name, kind, ownership, owner_name, asset_id, operator, fuel_type, meter_unit, logbook_names)
SELECT 'f0e17000-0000-4000-8000-000000000006'::uuid, p.id::text, 'Rinku''s car', 'Car', 'staff', 'Rinku', NULL, 'Rinku', 'diesel', 'km', NULL
FROM projects p
WHERE p.id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
  AND NOT EXISTS (
    SELECT 1 FROM fuel_machines m
    WHERE m.project_id = p.id::text AND m.ownership = 'staff' AND lower(trim(m.owner_name)) = 'rinku')
ON CONFLICT (id) DO NOTHING;
