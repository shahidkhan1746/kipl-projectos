import { monthlyReport, type ReportEntry } from './fuel-report'
import { pumpAccount } from './pump-math'
import { renderFuelReportPdf, type PdfReport } from './fuel-report-pdf'
import { findings, litres, pumpParticulars, rupees } from './fuel-report-words'
import type { MachineInput } from './fuel-math'

const machines: MachineInput[] = [
  { id: 'ex', name: 'Komatsu PC210 excavator', ownership: 'owned', fuelType: 'diesel', meterUnit: 'hours' },
  { id: 'tip', name: 'Tipper JK01-1234', ownership: 'hired', ownerName: 'Bhat Transport', fuelType: 'diesel', meterUnit: 'km' },
  { id: 'car', name: 'Swift', ownership: 'staff', ownerName: 'Bilal Ahmad', fuelType: 'diesel', meterUnit: 'km' },
  { id: 'cut', name: 'Honda concrete cutter', ownership: 'owned', fuelType: 'petrol', meterUnit: 'hours' },
]
let seq = 0
const receipt = (date: string, litres: number, rate: number | null, billNo: string, fuelType: 'diesel' | 'petrol' = 'diesel'): ReportEntry => ({
  id: `r${++seq}`, entryType: 'receipt', fuelType, date, litres, rate, amount: rate == null ? null : rate * litres, billNo,
  supplierId: fuelType === 'diesel' ? 'hfs' : null, supplier: fuelType === 'petrol' ? 'IOCL Nishat' : null, createdAt: `${date}T08:00:00Z`,
})
const issue = (date: string, machineId: string, litres: number, meterReading?: number, fuelType: 'diesel' | 'petrol' = 'diesel'): ReportEntry => ({
  id: `i${++seq}`, entryType: 'issue', fuelType, date, litres, machineId, meterReading: meterReading ?? null, createdAt: `${date}T10:00:00Z`,
})

// A full November: enough issues to run the day-by-day table onto a second page.
const entries: ReportEntry[] = [receipt('2026-10-01', 1000, 92, '4901'), issue('2026-10-02', 'ex', 100, 1000), issue('2026-10-20', 'ex', 100, 1010)]
entries.push(receipt('2026-11-01', 4000, 95.33, '5101'), receipt('2026-11-24', 600, null, '5437'))
let hours = 1010, km = 52000
for (let d = 2; d <= 30; d++) {
  const day = `2026-11-${String(d).padStart(2, '0')}`
  entries.push(issue(day, 'ex', 60, hours += 5))
  if (d % 5 === 0) entries.push(issue(day, 'tip', 40, km += 160))
  if (d === 10) entries.push(issue(day, 'car', 20))
}
entries.push(receipt('2026-11-03', 40, 101.5, 'P-11', 'petrol'), issue('2026-11-04', 'cut', 15, 200, 'petrol'))

const pump = pumpAccount(
  { id: 'hfs', name: 'Hazratbal Filling Station', rate: 96.42 },
  [{ id: 'p1', entryType: 'payment', date: '2026-11-09', createdAt: '2026-11-09T07:00:00Z', amount: 1000000, litres: null, rate: null, mode: 'RTGS', reference: 'HDFC 4471', remarks: null, recordedByName: null }],
  entries.filter(e => e.entryType === 'receipt' && e.fuelType === 'diesel').map(e => ({
    id: e.id, date: e.date, createdAt: e.createdAt!, litres: Number(e.litres), rate: e.rate == null ? null : Number(e.rate),
    amount: e.amount == null ? null : Number(e.amount), billNo: e.billNo ?? null, remarks: null,
  })),
  300,
)
const report = (over: Partial<Parameters<typeof monthlyReport>[0]> = {}): PdfReport => ({
  ...monthlyReport({
    month: '2026-11', today: '2026-12-09', entries, machines, logbookUse: new Map(), previousLogbookUse: new Map(), pump,
    supplierNames: new Map([['hfs', 'Hazratbal Filling Station']]), ...over,
  }),
  signOff: { preparedBy: { name: 'Zubair Ahmad Shah', title: 'Site Engineer' }, projectManager: { name: 'Gowhar Shah', title: 'Project Manager' } },
})

/**
 * The words on the pages. pdfkit writes each run of text as hex in the
 * built-in fonts' encoding; kerning splits a run into pieces, joined back here.
 */
/** The built-in fonts' code points that are not Latin-1: dashes, quotes, the ellipsis. */
const WIN_ANSI: Record<number, string> = { 0x85: '…', 0x91: '‘', 0x92: '’', 0x93: '“', 0x94: '”', 0x95: '•', 0x96: '–', 0x97: '—' }
const decode = (hex: string) => [...Buffer.from(hex, 'hex')].map(b => WIN_ANSI[b] ?? String.fromCharCode(b)).join('')

async function pagesOf(r: PdfReport) {
  const pdf = (await renderFuelReportPdf(r, { projectName: '38.5 MLD STP, Dal Lake', compress: false })).toString('latin1')
  const runs = [...pdf.matchAll(/\[([^\]]*)\]\s*TJ/g)].map(m => [...m[1].matchAll(/<([0-9a-f]*)>/gi)].map(h => decode(h[1])).join(''))
  return { pdf, text: runs.join('\n'), pages: (pdf.match(/\/Type \/Page\b/g) ?? []).length }
}

describe('the monthly report as a PDF', () => {
  it('carries the masthead, the figures, every section and both signatures', async () => {
    const r = report()
    const { pdf, text, pages } = await pagesOf(r)
    expect(pdf.startsWith('%PDF-')).toBe(true)
    expect(pdf.trimEnd().endsWith('%%EOF')).toBe(true)
    expect(pages).toBeGreaterThanOrEqual(2)
    for (const s of [
      'Diesel report, November 2026', '38.5 MLD STP, Dal Lake', '1–30 November 2026',
      'What stands out', 'Stock movement', 'Spend and rates', 'Machines', 'Diesel outside our machines',
      'Pump account: Hazratbal Filling Station', 'Gaps in the register',
      'Komatsu PC210 excavator', 'Bhat Transport', 'Bilal Ahmad', 'RTGS · ref HDFC 4471',
      'Zubair Ahmad Shah', 'Gowhar Shah', `Page 1 of ${pages}`, `Page ${pages} of ${pages}`,
      rupees(r.summary.totals.diesel.receivedAmount), litres(r.summary.stock.diesel.closing),
    ]) expect(text).toContain(s)
    // The website's findings, word for word.
    for (const f of findings(r)) expect(text.replace(/\n/g, ' ')).toContain(f.text.slice(0, 40))
  })

  it('repeats a table header on the page a long table runs onto', async () => {
    const { text } = await pagesOf(report())
    expect(text.match(/Stock that night/g)!.length).toBeGreaterThanOrEqual(2)
  })

  it('reports petrol alone, with no pump account', async () => {
    const { text } = await pagesOf(report({ fuel: 'petrol', pump: null }))
    expect(text).toContain('Petrol report, November 2026')
    expect(text).toContain('Honda concrete cutter')
    expect(text).not.toContain('Pump account')
    expect(text).not.toContain('Komatsu PC210 excavator')
    expect(text).toContain('STAFF VEHICLES')
  })

  it('says plainly when a month is still running or had nothing in it', async () => {
    const { text } = await pagesOf(report({ month: '2026-12', today: '2026-12-09' }))
    expect(text).toContain('Month to date: figures will move until the month closes.')
    expect(text).toContain('1–9 December 2026 (month to date)')
    expect(text).toContain('No diesel bought or issued in December 2026.')
    expect(text).toContain('No diesel issued to machines in December 2026.')
  })
})

describe('the report in words', () => {
  it('writes money the Indian way, with Rs for the rupee sign the fonts lack', () => {
    expect(rupees(247852)).toBe('Rs 2,47,852')
    expect(rupees(95.333, 2)).toBe('Rs 95.33')
    expect(rupees(-0)).toBe('Rs 0')
    expect(rupees(null)).toBe('—')
    expect(litres(1234.56)).toBe('1,234.6 L')
  })

  it('describes a pump line as the statement does', () => {
    expect(pumpParticulars({ kind: 'purchase', mode: null, reference: '5101', litres: 4000, rate: 95.33, estimated: false }))
      .toBe('Purchase, bill 5101 · 4,000 L @ Rs 95.33/L')
    expect(pumpParticulars({ kind: 'lift', mode: null, reference: null, litres: 200, rate: 96.42, estimated: true }))
      .toBe('Lifted outside the register · 200 L @ Rs 96.42/L (at list rate)')
  })
})
