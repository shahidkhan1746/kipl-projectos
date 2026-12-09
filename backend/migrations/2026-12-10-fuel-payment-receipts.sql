-- A receipt for each payment to a filling station: the bank's confirmation or
-- the cheque, as a photo or PDF, kept with the payment. Additive and
-- idempotent; existing payments simply have none until one is attached.
ALTER TABLE fuel_supplier_entries ADD COLUMN IF NOT EXISTS receipt_url text;
