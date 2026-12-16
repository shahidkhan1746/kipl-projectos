import { describe, it, expect } from 'vitest'
import type { MonthlyReport } from '@/api/fuel.api'
import { findings, gapText, litres, monthName, perLitre, resolveDieselSignOff, rupees, dayMonth, change } from './dieselReportInsights'

const totals = (received: number, receivedAmount: number, issued: number, issuedCost: number) =>
  ({ received, receivedAmount, issued, issuedCost, issuedPricedLitres: issued, adjusted: 0 })

function report(over: Partial<MonthlyReport> = {}): MonthlyReport {
  return {
    month: '2026-11', from: '2026-11-01', to: '2026-11-30', previousMonth: '2026-10', previousTo: '2026-10-31', inProgress: false, generatedOn: '2026-12-09',
    summary: {
      stock: { diesel: { opening: 800, closing: 3020, now: 3020 }, petrol: { opening: 0, closing: 0, now: 0 } },
      totals: { diesel: totals(2600, 247852, 380, 36154), petrol: totals(0, 0, 0, 0) },
      machines: [], hiredOwners: [], staff: [], warnings: [],
      cover: { diesel: { dailyAverage: 12, daysOfCover: 250, windowDays: 14 }, petrol: { dailyAverage: null, daysOfCover: null, windowDays: 14 } },
    },
    previous: { month: '2026-10', received: 1000, receivedAmount: 92000, issued: 200, issuedCost: 18400, averageRate: 92 },
    trend: [],
    daily: [],
    purchases: [],
    rates: { average: 95.33, min: 95, max: 96.42, first: 95, last: 96.42 },
    machines: [],
    recoverable: { firms: [], staff: [], firmsTotal: 0, staffTotal: 0 },
    pump: null,
    ...over,
  }
}

describe('formats', () => {
  it('writes money, litres and months the Indian way', () => {
    expect(rupees(247852)).toBe('₹2,47,852')
    expect(rupees(-0)).toBe('₹0')
    expect(perLitre(95.333)).toBe('₹95.33/L')
    expect(litres(1234.56)).toBe('1,234.6 L')
    expect(litres(-0)).toBe('0 L')
    expect(monthName('2026-11')).toBe('November 2026')
    expect(dayMonth('2026-12-09')).toBe('9 Dec')
    expect(change(150, 100)).toBe(0.5)
    expect(change(150, 0)).toBeNull()
  })
})

describe('findings', () => {
  it('compares spend, rate and issues with last month', () => {
    const f = findings(report()).map(x => x.text)
    expect(f).toContain('₹2,47,852 spent on 2,600 L, 169% more than October\'s ₹92,000.')
    expect(f).toContain('Paid ₹95.33/L on average, between ₹95.00/L and ₹96.42/L, ₹3.33 more a litre than October.')
    expect(f).toContain('380 L issued, worth ₹36,154 at average cost, 90% more than October.')
  })

  it('leads with an overdrawn pump account, then machines burning worse', () => {
    const f = findings(report({
      pump: { supplier: 'Hazratbal Filling Station', opening: 8000, paid: 200000, payments: 1, taken: 247852, litresTaken: 2600, closing: -39852, lines: [], daysCovered: null, balanceLitres: null },
      machines: [
        { machineId: 'ex', name: 'EX-01', ownership: 'owned', ownerName: null, meterUnit: 'hours', litres: 360, cost: 34000, share: 0.9, rate: 12, unit: 'L/hr', previousRate: 10, worseBy: 0.2, costPerUnit: 1133, use: null, flag: 'worse_than_usual' },
        { machineId: 'tip', name: 'TIP-1', ownership: 'hired', ownerName: 'Bhat Transport', meterUnit: 'km', litres: 100, cost: 9500, share: 0.1, rate: 3, unit: 'km/L', previousRate: 4, worseBy: 0.25, costPerUnit: 31.7, use: null, flag: 'worse_than_usual' },
      ],
    }))
    expect(f[0]).toEqual({ tone: 'bad', text: 'The Hazratbal Filling Station account is overdrawn by ₹39,852: the pump is giving credit.' })
    // The worse of the two first, each the right way round for its unit.
    expect(f[1].text).toBe('TIP-1 gave 3.00 km/L, 25% worse than October\'s 4.00 km/L.')
    expect(f[2].text).toBe('EX-01 burnt 12.0 L/hr, 20% more than October\'s 10.0 L/hr.')
  })

  it('names the hire firms to deduct diesel from', () => {
    const f = findings(report({
      recoverable: { firms: [{ ownerName: 'Bhat Transport', litres: 100, cost: 9533, machines: ['TIP-1'] }], staff: [], firmsTotal: 9533, staffTotal: 0 },
    }))
    expect(f.map(x => x.text)).toContain('100 L (₹9,533) went into hired machines from Bhat Transport. Deduct it from their bills.')
  })

  it('says when nothing was bought last month instead of a percentage', () => {
    const f = findings(report({ previous: { month: '2026-10', received: 0, receivedAmount: 0, issued: 0, issuedCost: 0, averageRate: null } }))
    expect(f.map(x => x.text)).toContain('₹2,47,852 spent on 2,600 L. Nothing was bought in October.')
    expect(f.map(x => x.text)).toContain('Paid ₹95.33/L on average, between ₹95.00/L and ₹96.42/L.')
  })

  it('points at the gaps, and words each one', () => {
    const f = findings(report({ summary: { ...report().summary, warnings: [{ kind: 'unpriced_receipts', fuelType: 'diesel', count: 1, litres: 600 }] } }))
    expect(f.at(-1)).toEqual({ tone: 'warn', text: 'One gap in the register affects these figures; it is listed at the end.' })
    expect(gapText({ kind: 'unpriced_receipts', fuelType: 'diesel', count: 1, litres: 600 }))
      .toBe('One purchase (600 L) carries no rate or amount, so issues after it are not fully valued.')
    expect(gapText({ kind: 'unpriced_receipts', fuelType: 'diesel', count: 2, litres: 900 }))
      .toBe('2 purchases (900 L) carry no rate or amount, so issues after them are not fully valued.')
  })

  it('sets a month in progress against the same days of last month', () => {
    const f = findings(report({ month: '2026-12', inProgress: true, previousMonth: '2026-11', previousTo: '2026-11-09', to: '2026-12-09' })).map(x => x.text)
    expect(f).toContain('₹2,47,852 spent on 2,600 L, 169% more than 1–9 November\'s ₹92,000.')
  })

  it('says "the same as" rather than "0% more"', () => {
    const f = findings(report({ previous: { month: '2026-10', received: 2600, receivedAmount: 247852, issued: 380, issuedCost: 36000, averageRate: 95.33 } })).map(x => x.text)
    expect(f).toContain('₹2,47,852 spent on 2,600 L, the same as October\'s ₹2,47,852.')
    expect(f).toContain('380 L issued, worth ₹36,154 at average cost, the same as October.')
  })

  it('does not total a deduction it cannot value', () => {
    const f = findings(report({
      recoverable: { firms: [{ ownerName: 'Bhat Transport', litres: 100, cost: null, machines: ['TIP-1'] }], staff: [], firmsTotal: null, staffTotal: 0 },
    }))
    expect(f.map(x => x.text)).toContain('100 L (value not known until every purchase has a price) went into hired machines from Bhat Transport. Deduct it from their bills.')
  })

  it('builds petrol findings using petrol totals cleanly', () => {
    const f = findings(report({
      fuel: 'petrol',
      summary: {
        ...report().summary,
        totals: { diesel: totals(2600, 247852, 380, 36154), petrol: totals(40, 4200, 15, 1575) },
      },
      previous: { month: '2026-10', received: 20, receivedAmount: 2040, issued: 10, issuedCost: 1020, averageRate: 102 },
      rates: { average: 105, min: 105, max: 105, first: 105, last: 105 },
    })).map(x => x.text)
    expect(f).toContain('₹4,200 spent on 40 L, 106% more than October\'s ₹2,040.')
    expect(f).toContain('15 L issued, worth ₹1,575 at average cost, 50% more than October.')
  })
})

describe('sign-off resolution', () => {
  it('prefers explicit user overrides, then backend signOff, then auth & project context', () => {
    const r = report({ signOff: { preparedBy: { name: 'Zubair Ahmad Shah', title: 'Site In-Charge' }, projectManager: { name: 'Gowhar Shah', title: 'Project Manager' } } })
    expect(resolveDieselSignOff(r, { name: 'Other', role: 'engineer' }, null)).toEqual({
      preparedByName: 'Zubair Ahmad Shah',
      preparedByTitle: 'Site In-Charge',
      projectManagerName: 'Gowhar Shah',
      projectManagerTitle: 'Project Manager',
    })
    expect(resolveDieselSignOff(r, null, null, { preparedBy: 'Imran', projectManager: 'Gowhar' })).toEqual({
      preparedByName: 'Imran',
      preparedByTitle: 'Site In-Charge',
      projectManagerName: 'Gowhar',
      projectManagerTitle: 'Project Manager',
    })
  })
})
