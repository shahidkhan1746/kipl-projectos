/**
 * A Project Update (the dated record behind the public Construction Timeline)
 * as text for the AI vault, so "when did the CTE come through?" or "who
 * visited in June?" finds the entry and its date. Unpublished entries are
 * indexed too: the vault is internal, and says which ones the public cannot see.
 */
import { longDate } from '../vsc/vsc-summary'

/** A project_updates row as SELECT * returns it. */
export interface UpdateRow {
  id: string
  project_id: string | null
  date: string | Date
  title: string
  description: string | null
  category: string | null
  photos: unknown
  is_published: boolean | null
  created_by: string | null
}

export interface UpdateDoc { sourceId: string; sourceType: 'project_update'; sourceName: string; text: string; projectId: string | null }

/** A date column comes back as a Date at local midnight; take the calendar date, not the UTC one. */
function isoDate(d: string | Date): string {
  if (typeof d === 'string') return d.slice(0, 10)
  const p = (n: number) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`
}

function captions(photos: unknown): string[] {
  let list = photos
  if (typeof list === 'string') { try { list = JSON.parse(list) } catch { return [] } }
  if (!Array.isArray(list)) return []
  return list.map(p => (p && typeof p === 'object' ? String((p as { caption?: unknown }).caption ?? '').trim() : '')).filter(Boolean)
}

/**
 * An update saved without a project stays unassigned (visible to every project's
 * assistant, as the public timeline is to everyone); it is never attributed to
 * whichever project a sync happens to be run for.
 */
export function updateDoc(u: UpdateRow): UpdateDoc {
  const date = isoDate(u.date)
  const pics = captions(u.photos)
  const lines = [
    `Project update (Construction Timeline), ${longDate(date)}: ${u.title}`,
    `Category: ${u.category || 'general'}. ${u.is_published === false ? 'Not published on the public website.' : 'Published on the public website.'}${u.created_by ? ` Posted by: ${u.created_by}.` : ''}`,
    '',
    (u.description || '').trim(),
  ]
  if (pics.length) lines.push('', `Photos: ${pics.join('; ')}.`)
  return {
    sourceId: `update_${u.id}`,
    sourceType: 'project_update',
    sourceName: `Project Update: ${u.title} (${date})`,
    text: lines.join('\n').trim(),
    projectId: u.project_id || null,
  }
}
