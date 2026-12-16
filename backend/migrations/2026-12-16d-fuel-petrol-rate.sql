-- The petrol register. Petrol already shares the fuel tables with diesel
-- (fuel_type on machines and entries); what it lacked is a price at the pump.
-- An unpriced petrol purchase from the pump was valued at the pump's diesel
-- price. petrol_rate is the pump's petrol price, set beside the diesel one.
ALTER TABLE fuel_suppliers ADD COLUMN IF NOT EXISTS petrol_rate NUMERIC(10, 2);
