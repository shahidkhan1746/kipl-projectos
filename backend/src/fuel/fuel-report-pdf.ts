/**
 * The monthly fuel report as an A4 PDF, for the app to download and the site
 * to file, send on WhatsApp or print.
 *
 * The same sections, figures and sentences as the website's report page
 * (frontend/src/pages/reports/DieselReportPage.tsx), drawn from the same
 * MonthlyReport the page reads, so the two cannot disagree. The website's
 * charts become tables here, apart from one bar strip of the litres issued
 * each day: a table is what gets checked against the book.
 */
import PDFDocument = require('pdfkit')
import type { FuelKind } from './fuel-math'
import type { MonthlyReport } from './fuel-report'
import {
  comparedWith, dayMonth, efficiency, findings, gapText, litres, monthName, monthShort, pct, perLitre, pumpParticulars,
  rupees, spanText, type Tone,
} from './fuel-report-words'

export interface PdfSignOff {
  preparedBy: { name: string | null; title: string | null }
  projectManager: { name: string | null; title: string }
}

export type PdfReport = MonthlyReport & { signOff?: PdfSignOff }

const NAVY = '#0a1e28', INK = '#0f172a', BODY = '#334155', MUTED = '#64748b', RULE = '#e2e8f0', FILL = '#f8fafc'
const TEAL = '#0f766e', AMBER = '#b45309'
const TONE: Record<Tone, string> = { bad: '#b91c1c', warn: AMBER, good: '#047857', info: BODY }

const W = 595.28, H = 841.89, M = 40
const RIGHT = W - M, WIDTH = W - 2 * M
/** Below this the page footer sits. */
const BOTTOM = H - 56

const cap = (fuel: FuelKind) => (fuel === 'petrol' ? 'Petrol' : 'Diesel')

interface Col { label: string; width: number; align?: 'left' | 'right' }
interface Row { cells: string[]; color?: string; bold?: boolean }

/** `compress: false` leaves the page text readable in the file, for tests. */
export function renderFuelReportPdf(r: PdfReport, opts: { projectName?: string | null; compress?: boolean } = {}): Promise<Buffer> {
  const fuel: FuelKind = r.fuel ?? 'diesel'
  const fuelCap = cap(fuel)
  const doc = new PDFDocument({
    size: 'A4', margin: M, bufferPages: true, compress: opts.compress ?? true,
    info: { Title: `${fuelCap} report, ${monthName(r.month)}`, Author: 'KIPL ProjectOS', Subject: opts.projectName ?? '' },
  })
  const chunks: Buffer[] = []
  const done = new Promise<Buffer>((resolve, reject) => {
    doc.on('data', c => chunks.push(c))
    doc.on('end', () => resolve(Buffer.concat(chunks)))
    doc.on('error', reject)
  })

  let y = M
  const newPage = () => { doc.addPage(); y = M }
  /** Room for `h` more points on this page, or a new one. */
  const ensure = (h: number) => { if (y + h > BOTTOM) newPage() }

  const text = (s: string, x: number, at: number, o: { size?: number; bold?: boolean; color?: string; width?: number; align?: 'left' | 'right' | 'center' } = {}) => {
    doc.font(o.bold ? 'Helvetica-Bold' : 'Helvetica').fontSize(o.size ?? 9).fillColor(o.color ?? BODY)
    doc.text(s, x, at, { width: o.width ?? RIGHT - x, align: o.align ?? 'left' })
    return doc.y
  }
  const heightOf = (s: string, width: number, size = 9, bold = false) => {
    doc.font(bold ? 'Helvetica-Bold' : 'Helvetica').fontSize(size)
    return doc.heightOfString(s, { width })
  }
  const note = (s: string) => {
    const h = heightOf(s, WIDTH, 8)
    ensure(h + 6)
    y = text(s, M, y, { size: 8, color: MUTED }) + 8
  }

  const section = (n: string, title: string, aside?: string) => {
    ensure(70)
    y += 10
    text(n, M, y, { size: 9, bold: true, color: TEAL })
    text(title, M + 22, y - 1, { size: 12, bold: true, color: INK })
    if (aside) text(aside, M + 230, y + 1, { size: 8, color: MUTED, width: WIDTH - 230, align: 'right' })
    y += 17
    doc.moveTo(M, y).lineTo(RIGHT, y).lineWidth(0.6).strokeColor(RULE).stroke()
    y += 8
  }

  /** A table that carries its header onto each page it runs to. */
  const table = (cols: Col[], rows: Row[], o: { empty?: string; foot?: Row } = {}) => {
    const xs: number[] = []
    let x = M
    for (const c of cols) { xs.push(x); x += c.width }
    const head = () => {
      doc.rect(M, y, WIDTH, 16).fill(FILL)
      cols.forEach((c, i) => text(c.label, xs[i] + 4, y + 4, { size: 7.5, bold: true, color: MUTED, width: c.width - 8, align: c.align ?? 'left' }))
      y += 18
    }
    const line = (row: Row) => {
      const h = Math.max(...row.cells.map((s, i) => heightOf(s, cols[i].width - 8, 8.5, !!row.bold))) + 6
      if (y + h > BOTTOM) { newPage(); head() }
      row.cells.forEach((s, i) => text(s, xs[i] + 4, y + 3, { size: 8.5, bold: row.bold, color: row.color ?? BODY, width: cols[i].width - 8, align: cols[i].align ?? 'left' }))
      y += h
      doc.moveTo(M, y).lineTo(RIGHT, y).lineWidth(0.4).strokeColor(RULE).stroke()
    }
    ensure(40)
    head()
    if (!rows.length && o.empty) {
      // Across the whole table, not squeezed into its first column.
      y = text(o.empty, M + 4, y + 3, { size: 8.5, color: MUTED, width: WIDTH - 8 }) + 3
      doc.moveTo(M, y).lineTo(RIGHT, y).lineWidth(0.4).strokeColor(RULE).stroke()
    }
    rows.forEach(line)
    if (o.foot) line({ ...o.foot, bold: true })
    y += 8
  }

  // ─── Masthead ─────────────────────────────────────────────────────────────
  const stock = r.summary.stock[fuel]
  const t = r.summary.totals[fuel]
  const pump = fuel === 'diesel' ? r.pump : null
  const span = spanText(r)
  const vs = comparedWith(r)
  const prepared = `${dayMonth(r.generatedOn)} ${r.generatedOn.slice(0, 4)}`

  doc.rect(0, 0, W, 92).fill(NAVY)
  text(`Khilari Infrastructure Pvt. Ltd. · ${fuelCap} register`, M, 22, { size: 8.5, color: '#9fb3c8' })
  text(`${fuelCap} report, ${monthName(r.month)}`, M, 36, { size: 20, bold: true, color: '#ffffff' })
  text([opts.projectName, span, `Prepared ${prepared}`].filter(Boolean).join('  ·  '), M, 66, { size: 8.5, color: '#d9e2ec' })
  y = 106
  if (r.inProgress) {
    y = text('Month to date: figures will move until the month closes.', M, y, { size: 8.5, bold: true, color: AMBER }) + 6
  }

  // ─── The six figures ──────────────────────────────────────────────────────
  const kpis: [string, string, string][] = [
    ['Bought', litres(t.received), rupees(t.receivedAmount)],
    ['Rate paid', r.rates ? perLitre(r.rates.average) : '—', r.rates ? (r.rates.min !== r.rates.max ? `${perLitre(r.rates.min)} to ${perLitre(r.rates.max)}` : 'one rate all month') : 'nothing bought'],
    ['Issued', litres(t.issued), `worth ${rupees(t.issuedCost)}`],
    [r.inProgress ? 'Stock today' : 'Closing stock', litres(stock.closing),
      r.inProgress && r.summary.cover[fuel].daysOfCover != null ? `about ${Math.round(r.summary.cover[fuel].daysOfCover!)} days at the recent rate` : `from ${litres(stock.opening)} at the start`],
    ['From hire firms', rupees(r.recoverable.firmsTotal), r.recoverable.firms.length ? 'to deduct from their hire bills' : `no hired machine took ${fuel}`],
    fuel === 'diesel'
      ? ['Pump advance', pump ? rupees(pump.closing) : '—', pump ? (pump.closing < 0 ? 'overdrawn: the pump is giving credit' : `with ${pump.supplier}`) : 'no default supplier']
      : ['Staff vehicles', rupees(r.recoverable.staffTotal), r.recoverable.staff.length ? `${litres(r.recoverable.staff.reduce((s, p) => s + p.litres, 0))} allowance this month` : 'none issued'],
  ]
  const boxW = (WIDTH - 2 * 8) / 3, boxH = 50
  kpis.forEach(([label, value, sub], i) => {
    const bx = M + (i % 3) * (boxW + 8), by = y + Math.floor(i / 3) * (boxH + 8)
    doc.roundedRect(bx, by, boxW, boxH, 4).lineWidth(0.6).strokeColor(RULE).stroke()
    text(label.toUpperCase(), bx + 8, by + 7, { size: 7, bold: true, color: MUTED, width: boxW - 16 })
    const bad = label === 'Pump advance' && !!pump && pump.closing < 0
    text(value, bx + 8, by + 18, { size: 13, bold: true, color: bad ? TONE.bad : INK, width: boxW - 16 })
    text(sub, bx + 8, by + 36, { size: 7.5, color: MUTED, width: boxW - 16 })
  })
  y += 2 * boxH + 8 + 6

  // ─── 01 What stands out ───────────────────────────────────────────────────
  section('01', 'What stands out')
  for (const f of findings(r)) {
    const h = heightOf(f.text, WIDTH - 14, 9)
    ensure(h + 4)
    doc.circle(M + 3, y + 4.5, 2.4).fill(TONE[f.tone])
    y = text(f.text, M + 12, y, { size: 9, color: f.tone === 'info' ? BODY : TONE[f.tone] }) + 4
  }

  // ─── 02 Stock movement ────────────────────────────────────────────────────
  section('02', 'Stock movement', `${fuelCap}, litres`)
  const eq = [
    `Opening ${litres(stock.opening)}`, `+ bought ${litres(t.received)}`, `- issued ${litres(t.issued)}`,
    ...(t.adjusted !== 0 ? [`${t.adjusted > 0 ? '+' : '-'} stock checks ${litres(Math.abs(t.adjusted))}`] : []),
    `= ${r.inProgress ? 'today' : 'closing'} ${litres(stock.closing)}`,
  ].join('   ')
  y = text(eq, M, y, { size: 10, bold: true, color: INK }) + 10

  const moved = r.daily.filter(d => d.received > 0 || d.issued > 0)
  const peak = Math.max(0, ...r.daily.map(d => d.issued))
  if (peak > 0) {
    ensure(96)
    text('Litres issued each day', M, y, { size: 8, bold: true, color: MUTED })
    text(`highest ${litres(peak)}`, M, y, { size: 8, color: MUTED, align: 'right' })
    y += 14
    const chartH = 56, gap = 1.5
    const barW = WIDTH / r.daily.length
    doc.moveTo(M, y + chartH).lineTo(RIGHT, y + chartH).lineWidth(0.5).strokeColor(RULE).stroke()
    r.daily.forEach((d, i) => {
      const bx = M + i * barW
      if (d.issued > 0) {
        const bh = Math.max(1, (d.issued / peak) * chartH)
        doc.rect(bx + gap / 2, y + chartH - bh, Math.max(1, barW - gap), bh).fill('#0ea5e9')
      }
      if (d.received > 0) doc.circle(bx + barW / 2, y + chartH + 5, 2).fill('#f59e0b')
      const day = Number(d.date.slice(8, 10))
      if (day === 1 || day % 5 === 0) text(String(day), bx - 4, y + chartH + 9, { size: 6.5, color: MUTED, width: barW + 8, align: 'center' })
    })
    y += chartH + 20
    note('Bars: litres issued that day. Dots under the line: a delivery that day.')
  }
  table(
    [{ label: 'Date', width: 115 }, { label: 'Bought', width: 125, align: 'right' }, { label: 'Issued', width: 125, align: 'right' }, { label: 'Stock that night', width: WIDTH - 365, align: 'right' }],
    moved.map(d => ({ cells: [dayMonth(d.date), d.received ? litres(d.received) : '', d.issued ? litres(d.issued) : '', litres(d.balance)] })),
    { empty: `No ${fuel} bought or issued in ${monthName(r.month)}.` },
  )
  if (moved.length) note('Only the days with a purchase or an issue are listed.')
  const other: FuelKind = fuel === 'petrol' ? 'diesel' : 'petrol'
  const ot = r.summary.totals[other]
  if (ot.received > 0 || ot.issued > 0) {
    note(`${cap(other)}: ${litres(ot.received)} bought for ${rupees(ot.receivedAmount)}, ${litres(ot.issued)} issued, ${litres(r.summary.stock[other].closing)} left.`)
  }

  // ─── 03 Spend and rates ───────────────────────────────────────────────────
  const last = monthName(r.previousMonth).split(' ')[0]
  section('03', 'Spend and rates', r.inProgress ? `So far, against ${vs}` : `Against ${last} and the months before`)
  const trend = r.trend.filter(m => m.received > 0 || m.issued > 0)
  if (trend.length) {
    table(
      [{ label: 'Month', width: 115 }, { label: 'Bought', width: 95, align: 'right' }, { label: 'Spent', width: 110, align: 'right' }, { label: 'Average rate', width: 95, align: 'right' }, { label: 'Issued', width: WIDTH - 415, align: 'right' }],
      trend.map(m => ({
        cells: [monthName(m.month), litres(m.received), rupees(m.receivedAmount), perLitre(m.averageRate), litres(m.issued)],
        bold: m.month === r.month,
        color: m.month === r.month ? INK : undefined,
      })),
    )
  }
  table(
    [{ label: 'Date', width: 60 }, { label: 'Bill', width: 70 }, { label: 'Supplier', width: 145 }, { label: 'Litres', width: 70, align: 'right' }, { label: 'Rate', width: 80, align: 'right' }, { label: 'Amount', width: WIDTH - 425, align: 'right' }],
    r.purchases.map(p => ({ cells: [dayMonth(p.date), p.billNo ?? '—', p.supplier ?? '—', litres(p.litres), perLitre(p.rate), rupees(p.amount, 2)] })),
    {
      empty: `No ${fuel} bought in ${monthName(r.month)}.`,
      foot: r.purchases.length > 1
        ? { cells: [`${r.purchases.length} purchases`, '', '', litres(t.received), r.rates ? perLitre(r.rates.average) : '—', rupees(t.receivedAmount, 2)] }
        : undefined,
    },
  )
  note('The average rate is weighted by litres. A purchase billed only as an amount is shown at the rate that amount works out to.')

  // ─── 04 Machines ──────────────────────────────────────────────────────────
  section('04', 'Machines', `${fuelCap} issued, cost and how hard each worked`)
  const issuedValue = r.machines.some(m => m.cost == null) ? null : r.machines.reduce((s, m) => s + (m.cost ?? 0), 0)
  table(
    [
      { label: 'Machine', width: 150 }, { label: 'Litres', width: 58, align: 'right' }, { label: 'Cost', width: 68, align: 'right' },
      { label: 'Share', width: 38, align: 'right' }, { label: 'This month', width: 72, align: 'right' },
      { label: monthShort(r.previousMonth), width: 56, align: 'right' }, { label: 'Cost per hr / km', width: WIDTH - 442, align: 'right' },
    ],
    r.machines.map(m => {
      const worse = m.worseBy != null && m.worseBy > 0.005
      const better = m.worseBy != null && m.worseBy < -0.005
      const tags = [m.ownership === 'hired' ? `Hired${m.ownerName ? `: ${m.ownerName}` : ''}` : null, m.flag ? 'Burning worse' : null].filter(Boolean).join(' · ')
      return {
        cells: [
          tags ? `${m.name}\n${tags}` : m.name,
          litres(m.litres), rupees(m.cost), m.share != null ? `${Math.round(m.share * 100)}%` : '—',
          `${efficiency(m)}${m.worseBy != null && Math.abs(m.worseBy) >= 0.005 ? `\n${pct(m.worseBy)} ${worse ? 'worse' : 'better'}` : ''}`,
          m.previousRate != null ? efficiency({ rate: m.previousRate, unit: m.unit }) : '—',
          m.costPerUnit != null ? `${rupees(m.costPerUnit)}/${m.unit === 'km/L' ? 'km' : 'hr'}` : '—',
        ],
        color: m.flag ? TONE.bad : worse ? AMBER : better ? TONE.good : undefined,
      }
    }),
    {
      empty: `No ${fuel} issued to machines in ${monthName(r.month)}.`,
      foot: r.machines.length > 1
        ? { cells: [`${r.machines.length} machines`, litres(r.machines.reduce((s, m) => s + m.litres, 0)), rupees(issuedValue), '', '', '', ''] }
        : undefined,
    },
  )
  note(`Issues are valued at the average cost of the ${fuel} in stock when each was made. Plant is measured in litres an hour, vehicles in km a litre, from the meter at each fill or else the logbook's hours and km. A machine using 15% or more worse than in ${last} is flagged.`)

  // ─── 05 Outside our machines ──────────────────────────────────────────────
  section('05', `${fuelCap} outside our machines`, "Out of our stock, into someone else's")
  // A heading is kept with the start of its table.
  ensure(70)
  y = text('Hire firms', M, y, { size: 9.5, bold: true, color: INK }) + 4
  table(
    [{ label: 'Firm and machines', width: 300 }, { label: 'Litres', width: 90, align: 'right' }, { label: 'Value', width: WIDTH - 390, align: 'right' }],
    r.recoverable.firms.map(f => ({ cells: [`${f.ownerName}\n${f.machines.join(', ')}`, litres(f.litres), rupees(f.cost)] })),
    { empty: `No ${fuel} went into hired machines.` },
  )
  if (r.recoverable.firms.length) note(`${rupees(r.recoverable.firmsTotal)} to deduct from the firms' hire bills for the month.`)
  ensure(70)
  y = text(`Staff allowances${r.recoverable.staffTotal ? `: ${rupees(r.recoverable.staffTotal)}` : ''}`, M, y, { size: 9.5, bold: true, color: INK }) + 4
  table(
    [{ label: 'Person and vehicles', width: 300 }, { label: 'Litres', width: 90, align: 'right' }, { label: 'Value', width: WIDTH - 390, align: 'right' }],
    r.recoverable.staff.map(s => ({ cells: [`${s.person}\n${s.vehicles.join(', ')} · ${s.fills} fill${s.fills === 1 ? '' : 's'}`, litres(s.litres), rupees(s.cost)] })),
    { empty: `No ${fuel} given for staff vehicles.` },
  )

  // ─── 06 Pump account ──────────────────────────────────────────────────────
  if (pump) {
    section('06', `Pump account: ${pump.supplier}`, 'The advance paid to the pump, and what was drawn on it')
    const statement: [string, string, boolean][] = [
      ['Advance at the start', rupees(pump.opening, 2), pump.opening < 0],
      [`Paid in (${pump.payments} payment${pump.payments === 1 ? '' : 's'})`, `+ ${rupees(pump.paid, 2)}`, false],
      [`Diesel drawn (${litres(pump.litresTaken)})`, `- ${rupees(pump.taken, 2)}`, false],
      [r.inProgress ? 'Advance today' : 'Advance at the end', rupees(pump.closing, 2), pump.closing < 0],
    ]
    ensure(statement.length * 15 + 30)
    statement.forEach(([label, value, bad], i) => {
      const last_ = i === statement.length - 1
      if (last_) { doc.moveTo(M, y - 2).lineTo(M + 300, y - 2).lineWidth(0.6).strokeColor(RULE).stroke() }
      text(label, M, y, { size: 9, bold: last_, color: last_ ? INK : BODY, width: 190 })
      text(value, M + 190, y, { size: 9, bold: last_, color: bad ? TONE.bad : INK, width: 110, align: 'right' })
      y += 15
    })
    y += 4
    note(pump.closing < 0
      ? `The pump is carrying ${rupees(-pump.closing)} of credit. The next payment should clear it before it buys anything.`
      : pump.balanceLitres != null && pump.daysCovered != null
        ? `The advance buys about ${litres(pump.balanceLitres)}, roughly ${Math.round(pump.daysCovered)} days at the recent rate of issue.`
        : `${rupees(pump.closing)} of advance carried into the next month.`)
    table(
      [{ label: 'Date', width: 60 }, { label: 'Particulars', width: 215 }, { label: 'Drawn', width: 80, align: 'right' }, { label: 'Paid in', width: 80, align: 'right' }, { label: 'Advance', width: WIDTH - 435, align: 'right' }],
      pump.lines.map(l => ({
        cells: [dayMonth(l.date), pumpParticulars(l), l.kind === 'payment' ? '' : rupees(l.amount, 2), l.kind === 'payment' ? rupees(l.amount, 2) : '', rupees(l.balance, 2)],
        color: l.balance < 0 ? TONE.bad : undefined,
      })),
      { empty: 'No payments or purchases this month.' },
    )
  }

  // ─── Gaps in the register ─────────────────────────────────────────────────
  if (r.summary.warnings.length) {
    section(pump ? '07' : '06', 'Gaps in the register', 'Each affects the figures above')
    for (const w of r.summary.warnings) {
      const s = gapText(w)
      ensure(heightOf(s, WIDTH - 14) + 4)
      doc.circle(M + 3, y + 4.5, 2.4).fill(TONE.warn)
      y = text(s, M + 12, y, { size: 9, color: TONE.warn }) + 4
    }
  }

  // ─── Sign-off ─────────────────────────────────────────────────────────────
  ensure(110)
  y += 30
  const half = (WIDTH - 40) / 2
  const sig = (x: number, eyebrow: string, name: string, meta: string) => {
    text(eyebrow.toUpperCase(), x, y, { size: 7, bold: true, color: MUTED, width: half })
    doc.moveTo(x, y + 44).lineTo(x + half, y + 44).lineWidth(0.8).strokeColor(BODY).stroke()
    text(name, x, y + 50, { size: 10, bold: true, color: INK, width: half })
    text(meta, x, y + 64, { size: 8, color: MUTED, width: half })
  }
  const so = r.signOff
  sig(M, 'Prepared by', so?.preparedBy.name ?? 'Site Engineer / Staff', [so?.preparedBy.title, `Prepared ${prepared}`].filter(Boolean).join(' · '))
  sig(M + half + 40, 'Verified & approved by', so?.projectManager.name ?? 'Project Manager',
    `${so?.projectManager.name ? so.projectManager.title : 'Project Manager'} · Signature & date`)

  // ─── Footer on every page ─────────────────────────────────────────────────
  const range = doc.bufferedPageRange()
  for (let i = range.start; i < range.start + range.count; i++) {
    doc.switchToPage(i)
    const fy = H - 38
    doc.moveTo(M, fy - 6).lineTo(RIGHT, fy - 6).lineWidth(0.4).strokeColor(RULE).stroke()
    // Drawn inside the bottom margin: lift it for the footer, so pdfkit does
    // not start a page for each line.
    const margin = doc.page.margins.bottom
    doc.page.margins.bottom = 0
    text(`Prepared in KIPL ProjectOS · ${fuelCap} register, ${span}. Rupees and litres; issues at average stock cost.`, M, fy, { size: 7, color: MUTED, width: WIDTH - 70 })
    text(`Page ${i - range.start + 1} of ${range.count}`, RIGHT - 70, fy, { size: 7, color: MUTED, width: 70, align: 'right' })
    doc.page.margins.bottom = margin
  }

  doc.end()
  return done
}
