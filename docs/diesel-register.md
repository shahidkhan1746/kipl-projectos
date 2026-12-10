# Diesel register

Replaces the site's `Diesel_Log.xlsx`. On the web it is **Fleet & Plant Log → Diesel register** (`/fleet?view=diesel`); in the mobile app it is **More → Diesel register**, or the fuel button on the Plant & Fleet Logbook (`/diesel`).

## What it records

- **Issue:** diesel put into a machine. The machine is picked from a list, the operator is filled in from the machine and can be changed, and the hour meter (or odometer) at the fill is asked for every time. "Meter not read" is allowed only with a reason.
- **Purchase:** diesel bought, from a pump or a supplier, with the rate or the bill amount (either one works out the other), the pump or supplier, and, optionally, the bill or receipt number. The site does not enter bill numbers for now; see "Two in a day" for what that means for two same-size purchases on one day.
- **Stock check (web):** an adjustment up or down, with a reason. Used for the opening stock and for dip checks.
- Entries are never deleted. Managers void them with a reason, and voided entries stay listed under the month.

The balance is worked out by the server, not typed. Within a day, purchases count before issues.

## Machines

Each machine is owned or hired. A hired machine must name its hire firm. Diesel put into hired machines is totalled by firm each month, so it can be checked against that firm's bill. Opening list for Dal Lake:

| Machine | Ownership | Operator |
|---|---|---|
| Komatsu PC210 excavator ("Poclain") | Own (asset register) | Rinku |
| JCB 3DX backhoe loader | Own (asset register) | Yasir |
| Mahindra Powerol DG set | Own (asset register) | — |
| Sany excavator | Hired, Wani Infra | — |
| Road roller | Hired, Wani Infra | — |

Managers add or edit machines with the **Machines** button, including how each machine's meter reads (see "Meter readings"). "Names used in the Fleet logbook" lists what people type as the machine ID in the logbook (for example `PC210, Poclain`).

## The Fleet logbook

Diesel typed into a logbook entry ("Diesel issued" on mobile, "Fuel Added" on the web) becomes an issue in the register, matched to the machine by those names. It is one record, not a copy: editing the logbook entry updates the issue, and deleting it or clearing the diesel voids the issue. The logbook's hour meter start is used as the reading. Logbook entries dated before the register's first entry are ignored, because they predate the stock count.

Record each fill in one place only. If the same fill is recorded both ways, the register warns that it looks like a duplicate.

## What the numbers mean

- **Consumption:** plant (excavators, JCB, DG set, roller) is read in litres per hour, from the hour meter. Vehicles on an odometer (tippers, cars, the tanker) are read in km per litre, their mileage, the way a driver reads it. Both come from the meter at each fill: the diesel put in from the first reading up to the last fill, over the hours or km between. It takes two fills with readings in the month. Without readings, the logbook's hours or km are used instead, labelled as only right if every working day is logged. A new machine whose name or type says tipper, dumper, truck, tanker, car, jeep, pickup or Bolero starts on the odometer; tractors and plant on the hour meter. Tippers added on the hour meter before this were moved to the odometer, keeping their readings, which were the odometer all along.
- **Cost:** each issue is valued at the average rate of the priced purchases up to that date. Purchases entered without a rate are flagged. Until they have one, the month's issued cost covers only part of the litres, and the page and PDF say which part.
- **Warnings:** stock below zero, purchases with no rate, fills with no meter reading, a meter reading lower than the last one, and logbook diesel for a machine not on the list.
- **Days left (the dial):** litres issued per day over the last 14 days, or since the register began if that is sooner, and the stock now divided by that rate. The dial reads 0 to 10+ days: red under 2 days ("Buy diesel now"), amber under 4 ("Running low"), green beyond. It is always worked out to today, whatever month is open. If nothing was issued in that window there is no rate, and the dial says so instead of guessing. It shows days, not how full the tank is, because the store's capacity is not recorded. The website and the app show the same dial.

## Meter readings

Each meter is entered the way it reads:

- **The DG set** reads hours and minutes: its controller shows "Run Hrs: 1094 hrs 48 min", so the form asks for run hours (1094) and minutes (48), never a decimal. Typing the minutes after a decimal point was the easy mistake: 1094.48 is 1094 hours 29 minutes, not 48. The reading is kept as decimal hours to two places, which holds every minute exactly, and shown back as "1,094 h 48 min".
- **The excavators, the JCB and the roller** have hour meters that read decimal hours, 7644.5, so they are entered in one box as they read, to one decimal, and shown as "7,644.5 h".
- **Tippers and other vehicles** are on the odometer, entered and shown in km.

Which way an hour meter reads is set per machine under **Machines** ("Hour meter, decimal" or "Hour meter in hours and minutes (DG panel)"). A new machine whose name or type says DG, genset or generator starts on hours and minutes; other plant on decimal hours. Readings show the same way on the page, the PDF, the spreadsheet and the app.

## Two in a day

Each fill and each purchase is its own entry, as many as there are in a day; there is no "morning" or "evening" entry, and no time to enter.

- **Two fills of one machine** (the DG set, morning and evening): record the meter at each. The register puts them in meter order, whatever order they were typed in, so the meter never seems to run backwards and the burn is measured between the right readings. Two fills of the same size with different readings are two fills, not a duplicate; with no reading, or the same reading, the register asks.
- **Two purchases** (600 L twice in a day): enter each as its own purchase. With bill or receipt numbers, different numbers are two purchases, and the same number twice for one supplier is flagged. Without them (the site does not enter them for now), a second purchase of the same quantity on the same day saves with a note: if it is a second load there is nothing to do; if it is the same purchase entered twice, void one, since it would also be charged to the pump advance twice.

## Staff allowances

Diesel given from the store to a staff member for their own vehicle, such as Rinku's car for the commute (he operates the Komatsu and works late). The vehicle is listed once under Machines as "A staff member's own (allowance)", naming the person; Rinku's car is already there.

Each fill is entered by hand as an issue to that vehicle. It comes out of stock and is costed at the average rate like any issue, so the stock stays right. It is not machine work: no meter reading is asked for, it raises no meter warnings, it has no burn rate, and it is listed on its own as "Given to staff", on the page, the PDF and the app. Entering it against the Komatsu instead would inflate the machine's burn; leaving it out would make the stock come up short with nothing to show why.

## Pump account

The site buys its diesel from Hazratbal Filling Station against an advance. The pump account keeps that advance: money paid in, diesel taken, and what is left.

- **Supplier:** the pump is the project's default supplier, with its current price (Rs 96.42 a litre). A purchase that names no supplier, or names the pump, is from the pump. With no price entered, it is priced at the pump's rate and paid from the advance. A supplier typed that is not on the list is not paid from any advance.
- **Payments:** recorded by managers and accounts, on the website or in the app (NEFT, RTGS, IMPS, UPI, cheque or cash, with the bank reference). The same reference, or the same amount on the same day, is flagged as a possible duplicate. A wrong payment is voided with a reason, never deleted. Payments are saved online only; the app does not queue money to send later.
- **Receipts:** each payment can carry the bank's confirmation or the cheque: a photo or PDF on the website, a photo (camera or gallery, so a screenshot works) in the app. It is uploaded before the payment is saved, so a payment never points at a failed file. A payment recorded without one gets an "Attach receipt" button on the pump ledger; a receipt shows there as a link. Purchases show their slip photo the same way when one was attached.
- **Accounts on the website:** accounts and accountants open Fleet & Plant Log for the diesel register (the logbook stays with the site roles, and is not shown to them).
- **Diesel before the register:** deliveries from before the stock register began (19 Oct to 17 Nov 2026, 1,450 L) count against the advance but not the stock. Nobody recorded which machines used them.
- **Balance:** paid minus taken, line by line, all time. Negative means the pump was giving credit. The litres it buys at the current rate, and the days those last at the recent rate of issue, are shown with it. It is flagged when it covers under 7 days, or goes negative.
- **Receipt numbers:** the pump's purchases from 22 Nov to 8 Dec 2026 carry the receipt number from the pump's account sheet as their bill number (`2026-12-09-fuel-hfs-bill-numbers.sql`), with the pump's V.No in the remarks where they were empty, so two same-size purchases on one day can be told apart. It fills blanks only, matched by date and litres, the earlier-entered purchase taking the earlier V.No; a number already typed is kept. The 20 Nov 400 L (V.No 2109) has no receipt number on the sheet.
- **9 Dec 2026 payment:** Rs 10,00,000 by NEFT, reference 815394703, added from the bank's confirmation (`2026-12-09b-fuel-hfs-payment-10-lakh.sql`), unless the same reference or the same amount on that day is already recorded. On the pump's sheet the account stood at -25,489 after the 8 Dec loads; this leaves 9,74,511.
- **Opening import:** the pump's account sheet (HFS_Accounts.xlsx) to 25 Nov 2026: Rs 7,36,229 paid, 3,050 L taken at Rs 96.42 (Rs 2,94,081), Rs 4,42,148 left. The register's 20 and 22 Nov purchases are the sheet's V.No 2109 and 2110, priced only where nobody had entered a price. The 25 Nov 600 L (receipt 4782) is added, or linked if already entered in the app.

## Exports

**PDF:** the month on A4 landscape, with opening and closing stock, every entry with its running balance, totals by machine, diesel into hired machines, and signature lines for the store keeper and site in-charge. **Excel:** the same register as CSV.

## Monthly report

**Reports → Diesel Report** (or **Monthly report** on the register) opens one month as a report, with **Download PDF** for an A4 copy (the browser's print-to-PDF; the file is named after the month). It reads the same ledger the register does, so the two never disagree.

- **Headline:** bought (litres, rupees), the rate paid, issued and its value, stock at the end (or today, with days of cover), diesel to deduct from hire firms, and the pump advance.
- **What stands out:** the pump account if overdrawn or low, machines burning 15% or more worse than last month, diesel to recover from hire firms, spend, rate and issues against last month, and any gaps in the register.
- **Stock movement:** opening + bought − issued ± stock checks = closing, and a day-by-day chart of issues, stock and deliveries.
- **Spend and rates:** six months of spend and the average rate paid (weighted by litres), and every purchase with its bill number.
- **Machines:** litres, cost and share of the month's value, L/hr (plant) or km/L (vehicles) against last month, and the cost per hour or per km.
- **Diesel outside our machines:** hire firms (to deduct from their bills) and staff allowances, totalled apart: allowances are not recovered.
- **Pump account:** the advance at the start, payments in, diesel drawn, the advance at the end, and every line.

While a month is still running, its totals are compared with the same days of last month (1–9 November against 1–9 December), not all of it. Machines' L/hr and km/L compare with the whole of last month, since they are rates.

## Access

Record: super admin, admin, project manager, engineer, supervisor (the Fleet logbook's roles). Correct, void and manage machines: super admin, admin, project manager. Read: the above plus accounts. Pump payments and the pump's rate: super admin, admin, project manager, accounts, accountant. Every call checks the project assignment.

## Rollout

- `backend/migrations/2026-11-23a-fuel-register.sql` creates `fuel_machines` and `fuel_entries` (additive, idempotent).
- `2026-12-07-fuel-meter-minutes-dg-only.sql` adds `meter_minutes` to `fuel_machines` and sets it once per machine: on for the DG set (any DG, genset or generator on an hour meter), off for the rest.
- `2026-11-23b-fuel-register-opening.sql` adds the five machines and the spreadsheet's entries for 20–23 Nov 2026, once (fixed ids, only if absent): 20 L opening, 400 L and 600 L purchased with no rate recorded, 720 L issued, leaving 300 L. Anything after the import is entered in the app.

## Verification

- Backend: `npx jest src/fuel src/fleet`. Includes a line-by-line replay of the spreadsheet ending at 300 L.
- Web: `npx vitest run src/pages/fleet`.
- Mobile: `flutter test test/diesel_register_test.dart`. Includes a contract test that parses a real `GET /fuel` response (`test/fixtures/fuel_register_api.json`).
