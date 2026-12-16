import { calibrationNow, calibrationOn, calibrationText, daysBetween, defaultValidUntil, type Calibration } from './ctm-calibration'

const cal = (id: string, calibratedOn: string, validUntil = defaultValidUntil(calibratedOn)): Calibration => ({ id, calibratedOn, validUntil })

describe('CTM calibration', () => {
  it('assumes a year less a day when no expiry is given', () => {
    expect(defaultValidUntil('2026-10-15')).toBe('2027-10-14')
    expect(defaultValidUntil('2028-02-29')).toBe('2029-02-28')
  })

  it('says a break before the first calibration was on an unverified machine', () => {
    // The site's CTM: calibrated 15 Oct 2026; the Blower Room 7-day breaks were in September.
    const c = calibrationOn([cal('a', '2026-10-15')], '2026-09-22')
    expect(c.status).toBe('before_first')
    expect(calibrationText(c)).toBe("Before the CTM's first recorded calibration (2026-10-15)")
  })

  it('covers its first and last days', () => {
    const list = [cal('a', '2026-10-15')]
    expect(calibrationOn(list, '2026-10-15').status).toBe('valid')
    expect(calibrationOn(list, '2027-10-14').status).toBe('valid')
    expect(calibrationOn(list, '2027-10-15').status).toBe('expired')
  })

  it('takes the latest calibration covering the day, and finds a gap between two', () => {
    const list = [cal('b', '2027-11-01', '2028-10-31'), cal('a', '2026-10-15', '2027-10-14')]
    expect(calibrationOn(list, '2027-10-20')).toEqual({ status: 'expired', calibration: list[1] })
    expect(calibrationOn(list, '2027-12-01').calibration?.id).toBe('b')
    expect(calibrationOn([], '2027-12-01').status).toBe('none')
    expect(calibrationOn(list, null).status).toBe('none')
  })

  it('counts the days left for the dial, and warns in the last month', () => {
    const list = [cal('a', '2026-10-15')]
    expect(calibrationNow(list, '2026-12-16')).toMatchObject({ status: 'valid', daysLeft: 302, level: 'ok' })
    expect(calibrationNow(list, '2027-09-20')).toMatchObject({ daysLeft: 24, level: 'due' })
    expect(calibrationNow(list, '2027-10-20')).toMatchObject({ status: 'expired', daysLeft: -6, level: 'expired' })
    expect(calibrationNow([], '2026-12-16')).toMatchObject({ status: 'none', daysLeft: null, level: 'none' })
    expect(daysBetween('2026-12-16', '2026-12-16')).toBe(0)
  })
})
