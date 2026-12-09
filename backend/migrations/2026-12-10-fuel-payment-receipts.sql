-- A receipt for each payment to a filling station: the bank's confirmation or
-- the cheque, as a photo or PDF, kept with the payment. Additive and
-- idempotent; existing payments simply have none until one is attached.
ALTER TABLE fuel_supplier_entries ADD COLUMN IF NOT EXISTS receipt_url text;

-- A key the website or app sends once per payment form. A retry after a lost
-- reply (common on site) carries the same key and is answered with the
-- payment already saved, instead of saving it twice.
ALTER TABLE fuel_supplier_entries ADD COLUMN IF NOT EXISTS request_key varchar(64);
CREATE UNIQUE INDEX IF NOT EXISTS fuel_supplier_entries_request_key
  ON fuel_supplier_entries (project_id, request_key) WHERE request_key IS NOT NULL;
