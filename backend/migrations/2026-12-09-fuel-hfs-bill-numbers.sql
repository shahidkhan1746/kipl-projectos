-- Receipt numbers for the pump's purchases, from Hazratbal Filling Station's
-- account sheet (HFS_Accounts.xlsx, as of 8 Dec 2026).
--
-- The site has not been entering bill numbers, so two purchases of the same
-- size on one day (3 Dec, 8 Dec: 600 L each, morning and evening) could not
-- be told apart. Each purchase from the pump now gets the receipt number on
-- the sheet (its "Receipt no" column, as in the November import), with the
-- pump's V.No added to the remarks if they are empty.
--
-- Matching: a purchase from the pump with no bill number, on the sheet's
-- date, of the sheet's litres. Where a day has two of the same size, the
-- earlier-entered purchase takes the earlier V.No. Nothing else changes: no
-- litres, rates or amounts are touched, and a receipt number someone has
-- already typed is left alone (and not given to a second purchase).
--
-- The 20 Nov 400 L (V.No 2109) has no receipt number on the sheet and stays
-- without one. Idempotent: once a purchase has a number, it is skipped.

WITH sheet (vno, date, litres, receipt) AS (VALUES
  (2110, '2026-11-22'::date, 600::numeric, '4649'),
  (2111, '2026-11-25'::date, 600::numeric, '4782'),
  (2112, '2026-11-28'::date, 600::numeric, '5401'),
  (2113, '2026-12-01'::date, 600::numeric, '5437'),
  (2114, '2026-12-03'::date, 600::numeric, '5629'),
  (2115, '2026-12-03'::date, 600::numeric, '5407'),
  (2116, '2026-12-04'::date, 650::numeric, '5408'),
  (2117, '2026-12-07'::date, 600::numeric, '5411'),
  (2118, '2026-12-08'::date, 600::numeric, '5413'),
  (2119, '2026-12-08'::date, 600::numeric, '5417')
),
pump AS (
  SELECT id, project_id FROM fuel_suppliers
  WHERE id = 'f0e17000-0000-4000-8000-000000000201'::uuid
    AND project_id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
),
-- The pump's own purchases only: another supplier's bill that happens to carry
-- the same number must not use up a pump receipt.
purchases AS (
  SELECT f.* FROM fuel_entries f JOIN pump p ON f.project_id = p.project_id AND f.supplier_id = p.id
  WHERE f.entry_type = 'receipt' AND f.fuel_type = 'diesel' AND f.voided_at IS NULL
),
-- Sheet lines whose receipt number is not already on a purchase (typed by
-- hand, perhaps as "Bill 5407"), numbered within their day and size.
unused AS (
  SELECT s.*, row_number() OVER (PARTITION BY s.date, s.litres ORDER BY s.vno) AS k
  FROM sheet s
  WHERE NOT EXISTS (
    SELECT 1 FROM purchases f
    WHERE f.date = s.date AND f.bill_no ~ ('(^|[^0-9])' || s.receipt || '([^0-9]|$)'))
),
-- The pump's purchases still without a number, in the order they were entered.
open AS (
  SELECT f.id, f.date, f.litres, row_number() OVER (PARTITION BY f.date, f.litres ORDER BY f.created_at, f.id) AS k
  FROM purchases f
  WHERE NULLIF(trim(f.bill_no), '') IS NULL
)
UPDATE fuel_entries f
SET bill_no = u.receipt,
    remarks = COALESCE(NULLIF(trim(f.remarks), ''), 'HFS V.No ' || u.vno),
    updated_at = now()
FROM open o JOIN unused u ON u.date = o.date AND u.litres = o.litres AND u.k = o.k
-- Still blank as it is written: a number typed meanwhile is never replaced.
WHERE f.id = o.id AND NULLIF(trim(f.bill_no), '') IS NULL;

-- A pump purchase someone had already numbered with its sheet receipt gets
-- the V.No in its remarks too, if they are empty.
WITH sheet (vno, date, receipt) AS (VALUES
  (2110, '2026-11-22'::date, '4649'), (2111, '2026-11-25'::date, '4782'), (2112, '2026-11-28'::date, '5401'),
  (2113, '2026-12-01'::date, '5437'), (2114, '2026-12-03'::date, '5629'), (2115, '2026-12-03'::date, '5407'),
  (2116, '2026-12-04'::date, '5408'), (2117, '2026-12-07'::date, '5411'), (2118, '2026-12-08'::date, '5413'),
  (2119, '2026-12-08'::date, '5417')
)
UPDATE fuel_entries f
SET remarks = 'HFS V.No ' || s.vno, updated_at = now()
FROM sheet s
WHERE f.project_id = '4a5176c7-0f53-42cc-bbd8-1a7259648a96'
  AND f.supplier_id = 'f0e17000-0000-4000-8000-000000000201'::uuid
  AND f.entry_type = 'receipt' AND f.voided_at IS NULL
  AND f.date = s.date AND f.bill_no ~ ('(^|[^0-9])' || s.receipt || '([^0-9]|$)')
  AND NULLIF(trim(f.remarks), '') IS NULL;
