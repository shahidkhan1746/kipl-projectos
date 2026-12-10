# VSC register (ground improvement)

The record of Keller's vibro stone column work under the SBR basins. On the web it is **Site → Ground Improvement (VSC)** (`/vsc`); the printable completion record is **Reports → VSC Completion Record** (`/reports/vsc`). There is no mobile screen: the work is finished, and what is left is checking and completing the record.

## Where the data came from

Loaded once by `backend/migrations/2026-12-12b-vsc-keller-chat.sql` from:

- the **KIPL – KELLER / VSC COORDINATION** WhatsApp group (3 Aug – 5 Dec 2026): Keller's morning report for the day before, the evening day-shift counts, and KIPL's instructions;
- **Coordinates for VSC_SBR Basin area_J&K.xlsx**, which Keller shared on 6 Aug: probe numbers 1–1,818 with easting and northing;
- Keller's trial-column daily report (No. 1.1, 10 Jul 2026, trial area): columns T1–T7, measured.

The seed is idempotent (fixed ids, added only if absent), so corrections made in the app survive restarts. It does nothing unless the Dal Lake project exists.

## How the chat was read

- A **column's date** is the date of the daily report that first names it. Reports are posted the next morning; the date is the report's own "Date-" line, not the posting date. Shifts are not recorded per column in the chat.
- **Typos are read, not guessed**, and each one is written on that day's row under *corrections*. Examples: `788789` read as 788 and 789; `1328 1364` (missing comma); `4766` read as 1766, which no report names otherwise. Columns 1–486 are Basin 1, started 4 Oct, so a number in that range in an August report (`68`, `115`) is taken as cut short and not used for a date.
- A column named in **two reports** keeps the first date; the column's note says so. Eleven columns are flagged this way.
- **Totals come from the shifts** (day + night). Where the report's own arithmetic disagrees (29 Aug's crane line, 7 Sep's metres, 7 Oct's running metres) the row says what it said and what it should be.
- **Days with no report** are not invented. The register works them out from the running totals: 42 columns on 24 Sep, 99 between 29 Sep and 3 Oct, and the last 21 after the 17 Oct report (completion was announced on 19 Oct). Days with no report and no jump in the total are "silent": no columns.
- **Metres are nominal**: columns × 6.1 m, as Keller's reports computed them. Nothing in the chat is a measurement.

## What it holds

- **Columns**: 1,818 plus the 7 trials, with position, date, where the date came from, and (once entered) depth from EGL, length below cut-off, stone buckets, stone volume and the sheet reference.
- **Daily log**: one row per report or "no VSC work" notice, with the cause of a low day (stone supply, plant breakdown, load test, platform, set-up, weather, site issue, other) and who it is **put down to** (KIPL, Keller, neither, disputed, or not decided). The seed sets these from what the reports and KIPL's messages say; managers change them. Who a day is put down to decides who can claim for it, so set it only where the record or the contract supports it.
- **Load tests**: the 2 group and 2 single tests in the scope. Group test 1's loading stages and single test 1's result are in; group test 2 was done but its readings were never posted; single test 2 is not in the record at all.
- **Instructions and incidents**: KIPL's letters in the group (waterlogging, discharge into the nallah, jumbo bags), Keller's notices, visits, approvals and milestones, each with the original message.

## Entering the signed sheets

**Enter signed sheets** takes rows copied from Excel (with or without headings) or a CSV file. With headings, the columns are found by name ("Stone Column No.", "Column depth from EGL", "Column depth from COL", "Nos of Bucket Stone", "Quantity Cum", "Date", "Shift"); without, the order is:

```
Column,Date,Shift,Depth from EGL (m),Length from COL (m),Buckets,Stone (m3),Sheet ref
```

**Check** runs every row past the server first and lists what is wrong by line; nothing is saved until every row is right. Blank cells keep what is already recorded. A date from a signed sheet replaces the WhatsApp date, and the old date is kept in the column's note.

## The AI vault

The work, each daily report, each load test and each incident is a document in the vault. They are indexed by **Settings → AI → Sync all**, re-indexed one by one whenever they are edited, and all together by **Update AI vault** on the register.

## Access

Read: super admin, admin, project manager, engineer, QA engineer, supervisor, accounts, accountant, liaison officer. Edit (signed sheets, causes, test readings, incident status): super admin, admin, project manager, engineer, QA engineer.
