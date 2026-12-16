/**
 * The monthly quality report, as tender Clause 33 asks for it: the cube tests
 * of the month in the register's own columns, IS 456 acceptance by grade, the
 * CTM's calibration, NCRs and inspections, and what stands out, on one A4
 * sheet for KIPL and UEED to sign (Clause 33.1(h): two copies, signed by the
 * contractor's and UEED's representatives).
 *
 * Pure: it takes what the QA endpoints already send and works the month out,
 * so the numbers are tested without a browser.
 */
import {
  ageDays, calibrationProblem, num, registerLines, registerOrder,
  type CubeRow, type GradeAcceptance, type LabMachine, type RegisterCube, type CalibrationCheck,
} from '../qa/cubeContract'
import { siteCtm } from '../qa/qaMeters'

export interface NcrLite {
  id: string; ncrNo: string; date: string; workItem: string; location?: string | null; description?: string | null
  severity: string; status: string; closedDate?: string | null; targetDate?: string | null
}
export interface InspectionLite {
  id: string; date: string; workItem: string; location?: string | null; overallResult: string
  passCount?: number; failCount?: number; ncrRaised?: boolean
}

/** One line of the month's register: a set crushed at one age. */
export interface BreakLine {
  id: string
  registerNo: number | null
  sampleCode: string
  castDate: string
  location: string
  element: string
  grade: string
  age: '7d' | '28d'
  testDate: string
  ageDays: number | null
  cubes: RegisterCube[]
  average: number | null
  kipl: boolean
  ueed: boolean
  calibration: string | null
  verdict: string | null
}

export interface GradeSummary {
  grade: string
  fck: number
  results28d: number
  mean28d: number | null
  min28d: number | null
  acceptance: GradeAcceptance | null
}

export interface Finding { tone: 'bad' | 'warn' | 'good' | 'info'; text: string }

export interface QualityReport {
  month: string
  from: string
  to: string
  inProgress: boolean
  cast: CubeRow[]
  breaks: BreakLine[]
  grades: GradeSummary[]
  ctm: { machine: LabMachine | null; uncovered: number }
  ncrs: { raised: NcrLite[]; closed: NcrLite[]; open: NcrLite[] }
  inspections: { list: InspectionLite[]; passed: number; failed: number; other: number }
  due: { row: CubeRow; age: '7d' | '28d'; date: string; overdue: boolean }[]
  signatures: { lines: number; kipl: number; ueed: number }
  findings: Finding[]
}

const pad = (n: number) => String(n).padStart(2, '0')

export function monthBounds(month: string, today: string) {
  const [y, m] = month.split('-').map(Number)
  const last = new Date(Date.UTC(y, m, 0)).getUTCDate()
  const from = `${month}-01`
  const end = `${month}-${pad(last)}`
  return { from, to: end < today ? end : today, inProgress: end >= today }
}

const inMonth = (d: string | null | undefined, from: string, to: string) => !!d && d.slice(0, 10) >= from && d.slice(0, 10) <= to
const mean = (xs: number[]) => (xs.length ? Math.round((xs.reduce((a, b) => a + b, 0) / xs.length) * 100) / 100 : null)
const fckOf = (grade: string) => Number(String(grade).replace(/[^0-9.]/g, '')) || 0

function verdictOf(row: CubeRow, age: '7d' | '28d'): string | null {
  if (age === '7d') return row.atRisk ? 'Projects below fck at 28 days' : null
  const a = row.acceptance
  if (!a) return null
  switch (a.status) {
    case 'complies': return 'Complies (IS 456)'
    case 'group_fails': return `Group ${a.group} fails IS 456`
    case 'below_individual': return 'Below fck − 3'
    case 'pending': return `Group ${a.group}, ${a.groupFilled} of 4`
    case 'invalid': return 'Invalid sample (15% rule)'
    case 'incomplete': return 'Fewer than 3 cubes'
  }
}

export function buildQualityReport(input: {
  month: string
  today: string
  rows: CubeRow[]
  grades: GradeAcceptance[]
  machines: LabMachine[]
  ncrs: NcrLite[]
  inspections: InspectionLite[]
  /** The grades this project pours, always shown even before a result. */
  projectGrades: readonly string[]
}): QualityReport {
  const { month, today, rows } = input
  const { from, to, inProgress } = monthBounds(month, today)
  const ordered = registerOrder(rows)

  const cast = ordered.filter(r => inMonth(r.castDate, from, to))
  const breaks: BreakLine[] = []
  for (const r of ordered) {
    for (const age of ['7d', '28d'] as const) {
      const date = age === '7d' ? r.break7dDate : r.break28dDate
      if (!inMonth(date, from, to)) continue
      const check: CalibrationCheck | null | undefined = age === '7d' ? r.ctm?.break7d : r.ctm?.break28d
      breaks.push({
        id: `${r.id}-${age}`, registerNo: r.registerNo ?? null, sampleCode: r.sampleCode ?? '', castDate: r.castDate,
        location: r.pourLocation ?? '', element: r.structureElement ?? '', grade: r.grade, age,
        testDate: String(date).slice(0, 10), ageDays: ageDays(r.castDate, date), cubes: registerLines(r, age),
        average: num(age === '7d' ? r.avgStrength7dMpa : r.avgStrength28dMpa),
        kipl: !!(age === '7d' ? r.signedKipl7d : r.signedKipl28d), ueed: !!(age === '7d' ? r.signedUeed7d : r.signedUeed28d),
        calibration: calibrationProblem(check), verdict: verdictOf(r, age),
      })
    }
  }
  breaks.sort((a, b) => a.testDate.localeCompare(b.testDate) || (a.registerNo ?? 1e9) - (b.registerNo ?? 1e9))

  const gradeNames = [...new Set([...input.projectGrades, ...breaks.map(b => b.grade)])]
  const grades: GradeSummary[] = gradeNames.map(g => {
    const results = breaks.filter(b => b.grade === g && b.age === '28d' && b.average != null).map(b => b.average as number)
    return {
      grade: g, fck: input.grades.find(x => x.grade === g)?.fck ?? fckOf(g), results28d: results.length,
      mean28d: mean(results), min28d: results.length ? Math.min(...results) : null,
      acceptance: input.grades.find(x => x.grade === g) ?? null,
    }
  })

  const machine = siteCtm(input.machines)
  const uncovered = breaks.filter(b => b.calibration).length

  const raised = input.ncrs.filter(n => inMonth(n.date, from, to))
  const closed = input.ncrs.filter(n => inMonth(n.closedDate, from, to))
  const open = input.ncrs.filter(n => n.status !== 'closed' && n.date <= to)

  const insp = input.inspections.filter(i => inMonth(i.date, from, to))
  const passed = insp.filter(i => i.overallResult === 'passed').length
  const failed = insp.filter(i => i.overallResult === 'failed').length

  // Breaks still owed as of the report's last day, as things stood then: a
  // set cast later is not there yet, and a break done later was still owed.
  const due: QualityReport['due'] = []
  const doneBy = (d: string | null | undefined) => !!d && d.slice(0, 10) <= to
  for (const r of ordered) {
    if (r.castDate.slice(0, 10) > to) continue
    if (!doneBy(r.break7dDate) && r.test7dDate) due.push({ row: r, age: '7d', date: r.test7dDate, overdue: r.test7dDate < to })
    else if (doneBy(r.break7dDate) && !doneBy(r.break28dDate) && r.test28dDate) due.push({ row: r, age: '28d', date: r.test28dDate, overdue: r.test28dDate < to })
  }
  due.sort((a, b) => a.date.localeCompare(b.date))

  const signatures = { lines: breaks.length, kipl: breaks.filter(b => b.kipl).length, ueed: breaks.filter(b => b.ueed).length }

  const findings: Finding[] = []
  const unsignedUeed = signatures.lines - signatures.ueed
  if (unsignedUeed > 0) findings.push({ tone: 'bad', text: `UEED has not countersigned ${unsignedUeed} of the ${signatures.lines} test line${signatures.lines === 1 ? '' : 's'} this month. Clause 33.1(h) wants QA records signed by both sides.` })
  if (uncovered > 0) findings.push({ tone: 'bad', text: `${uncovered} break${uncovered === 1 ? ' was' : 's were'} on a CTM not in recorded calibration. Their strengths can be set aside until a valid certificate covers those dates.` })
  if (!machine) findings.push({ tone: 'warn', text: 'The compression testing machine is not in the lab register, so no break can be shown as calibrated.' })
  for (const g of grades) {
    const a = g.acceptance
    if (a?.verdict === 'fails') findings.push({ tone: 'bad', text: `${g.grade} does not comply with IS 456 over the register to date. Cl. 16.4: the members it went into have to be investigated (cores or a load test, cl. 17).` })
    else if (a?.belowIndividual) findings.push({ tone: 'bad', text: `${g.grade}: ${a.belowIndividual} result${a.belowIndividual === 1 ? '' : 's'} below fck − 3 (${a.individualMin} N/mm²).` })
  }
  const atRisk = breaks.filter(b => b.age === '7d' && b.verdict).length
  if (atRisk) findings.push({ tone: 'warn', text: `${atRisk} set${atRisk === 1 ? '' : 's'} projected below fck at 7 days; watch their 28-day breaks.` })
  const short = breaks.filter(b => b.cubes.filter(c => c.loadKn != null).length < 3).length
  if (short) findings.push({ tone: 'warn', text: `${short} break${short === 1 ? '' : 's'} with fewer than three cubes. Clause 33.1(d) and IS 456 take three per sample.` })
  const overdue = due.filter(d => d.overdue).length
  if (overdue) findings.push({ tone: 'warn', text: `${overdue} break${overdue === 1 ? ' is' : 's are'} overdue as of ${to}.` })
  const openMajor = open.filter(n => n.severity !== 'minor').length
  if (openMajor) findings.push({ tone: 'warn', text: `${openMajor} major or critical NCR${openMajor === 1 ? '' : 's'} still open.` })
  const unweighed = breaks.filter(b => b.cubes.some(c => c.loadKn != null && c.weightG == null)).length
  if (unweighed) findings.push({ tone: 'info', text: `${unweighed} break${unweighed === 1 ? '' : 's'} without cube weights, so no density for them.` })
  if (!findings.length) findings.push({ tone: 'good', text: breaks.length ? 'Every break this month is signed by both sides, on a calibrated CTM, and complies.' : 'No cubes were crushed this month.' })

  return {
    month, from, to, inProgress, cast, breaks, grades, ctm: { machine, uncovered },
    ncrs: { raised, closed, open }, inspections: { list: insp, passed, failed, other: insp.length - passed - failed },
    due, signatures, findings,
  }
}
