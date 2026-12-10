import { updateDoc, type UpdateRow } from './update-knowledge'

const row = (over: Partial<UpdateRow> = {}): UpdateRow => ({
  id: 'u1', project_id: 'p1', date: '2026-04-16', title: 'Consent to Establish Granted for the STP',
  description: 'The J&K Pollution Control Committee granted the Consent to Establish.', category: 'milestone',
  photos: [], is_published: true, created_by: 'Office group record', ...over,
})

describe('updateDoc', () => {
  it('writes the date in full, the title, the category and the text', () => {
    const d = updateDoc(row())
    expect(d.sourceId).toBe('update_u1')
    expect(d.sourceType).toBe('project_update')
    expect(d.sourceName).toBe('Project Update: Consent to Establish Granted for the STP (2026-04-16)')
    expect(d.text).toContain('16 Apr 2026: Consent to Establish Granted for the STP')
    expect(d.text).toContain('Category: milestone. Published on the public website. Posted by: Office group record.')
    expect(d.text).toContain('granted the Consent to Establish')
    expect(d.projectId).toBe('p1')
  })

  it('says when an entry is not on the public website', () => {
    expect(updateDoc(row({ is_published: false })).text).toContain('Not published on the public website.')
  })

  it('lists photo captions, from a JSON column or a string', () => {
    const photos = [{ url: 'x', key: 'k', caption: 'At the Ludhiana STP' }, { url: 'y', key: 'k2' }]
    expect(updateDoc(row({ photos })).text).toContain('Photos: At the Ludhiana STP.')
    expect(updateDoc(row({ photos: JSON.stringify(photos) })).text).toContain('Photos: At the Ludhiana STP.')
    expect(updateDoc(row({ photos: 'not json' })).text).not.toContain('Photos:')
  })

  it('takes the calendar date from a Date, not the UTC day before', () => {
    // a DATE column read in IST comes back as local midnight, 18:30 UTC the day before
    expect(updateDoc(row({ date: new Date(2026, 3, 16) })).sourceName).toContain('(2026-04-16)')
  })

  it('falls back to the project given for older entries saved without one', () => {
    expect(updateDoc(row({ project_id: null }), 'dal').projectId).toBe('dal')
    expect(updateDoc(row({ project_id: null })).projectId).toBeNull()
  })
})
