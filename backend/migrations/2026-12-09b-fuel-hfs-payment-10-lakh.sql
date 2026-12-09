-- The 9 Dec 2026 payment to Hazratbal Filling Station: Rs 10,00,000 by NEFT,
-- bank reference 815394703, "vendor payment", as the bank's confirmation shows.
--
-- On the pump's sheet the account stood at -25,489 after the 8 Dec loads (the
-- pump giving credit); this payment clears that and leaves 9,74,511 in
-- advance.
--
-- Added once. If it has already been recorded in the app (same reference, or
-- 10,00,000 to the pump on 9 Dec), nothing is added, so it is never counted
-- twice. Does nothing unless the pump account exists.
INSERT INTO fuel_supplier_entries (id, project_id, supplier_id, entry_type, date, amount, litres, rate, mode, reference, remarks, recorded_by_name, created_at, updated_at)
SELECT 'f0e17000-0000-4000-8000-000000000313'::uuid, s.project_id, s.id, 'payment', '2026-12-09'::date, 1000000.00, NULL, NULL,
       'NEFT', '815394703', 'Vendor payment (advance), from the bank''s NEFT confirmation',
       'Imported from the bank confirmation', '2026-12-09 06:00:00'::timestamp, '2026-12-09 06:00:00'::timestamp
FROM fuel_suppliers s
WHERE s.id = 'f0e17000-0000-4000-8000-000000000201'::uuid
  AND NOT EXISTS (
    SELECT 1 FROM fuel_supplier_entries e
    WHERE e.supplier_id = s.id AND e.entry_type = 'payment' AND e.voided_at IS NULL
      AND (regexp_replace(COALESCE(e.reference, ''), '[^0-9]', '', 'g') = '815394703'
           OR (e.date = '2026-12-09' AND e.amount = 1000000)))
ON CONFLICT (id) DO NOTHING;
