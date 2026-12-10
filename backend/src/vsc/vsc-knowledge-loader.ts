import { DataSource } from 'typeorm'
import { VscColumn, VscDailyLog, VscEvent, VscLoadTest, VscWork } from './vsc.entity'
import { vscSummary } from './vsc-summary'
import { KnowledgeDoc, dailyDoc, eventDoc, testDoc, workDoc } from './vsc-knowledge'

/** vsc_register stands for every document of one work, indexed one after another. */
export const VSC_KNOWLEDGE_TYPES = ['vsc_register', 'vsc_work', 'vsc_daily', 'vsc_test', 'vsc_event'] as const

/** Column labels first named on each date, for the daily documents. */
function labelsByDate(cols: VscColumn[]) {
  const m = new Map<string, string[]>()
  for (const c of cols) {
    if (c.isTrial || !c.installedOn) continue
    const list = m.get(c.installedOn) ?? []
    list.push(c.label)
    m.set(c.installedOn, list)
  }
  for (const list of m.values()) list.sort((a, b) => Number(a) - Number(b))
  return m
}

async function workDocFor(ds: DataSource, work: VscWork) {
  const [logs, cols, tests] = await Promise.all([
    ds.getRepository(VscDailyLog).find({ where: { workId: work.id } }),
    ds.getRepository(VscColumn).find({ where: { workId: work.id } }),
    ds.getRepository(VscLoadTest).find({ where: { workId: work.id } }),
  ])
  return { doc: workDoc(work, vscSummary(work, logs, cols, tests)), logs, cols, tests }
}

/**
 * The VSC documents for the AI vault: everything (optionally for one project),
 * or the one record a save just changed.
 */
export async function loadVscDocs(ds: DataSource, opts: { projectId?: string; type?: string; id?: string } = {}): Promise<KnowledgeDoc[]> {
  const works = ds.getRepository(VscWork)
  if (opts.type && opts.id && opts.type !== 'vsc_register') {
    switch (opts.type) {
      case 'vsc_work': {
        const w = await works.findOne({ where: { id: opts.id } })
        return w ? [(await workDocFor(ds, w)).doc] : []
      }
      case 'vsc_daily': {
        const log = await ds.getRepository(VscDailyLog).findOne({ where: { id: opts.id } })
        const w = log && await works.findOne({ where: { id: log.workId } })
        if (!log || !w) return []
        const cols = await ds.getRepository(VscColumn).find({ where: { workId: w.id, installedOn: log.workDate } })
        return [dailyDoc(log, w.scopeColumns, w.nominalLengthM, labelsByDate(cols).get(log.workDate) ?? [])]
      }
      case 'vsc_test': {
        const t = await ds.getRepository(VscLoadTest).findOne({ where: { id: opts.id } })
        return t ? [testDoc(t)] : []
      }
      case 'vsc_event': {
        const e = await ds.getRepository(VscEvent).findOne({ where: { id: opts.id } })
        return e ? [eventDoc(e)] : []
      }
      default: return []
    }
  }
  const docs: KnowledgeDoc[] = []
  const where = opts.type === 'vsc_register' && opts.id ? { id: opts.id } : opts.projectId ? { projectId: opts.projectId } : {}
  for (const w of await works.find({ where })) {
    const { doc, logs, cols, tests } = await workDocFor(ds, w)
    docs.push(doc)
    const labels = labelsByDate(cols)
    for (const l of logs) docs.push(dailyDoc(l, w.scopeColumns, w.nominalLengthM, labels.get(l.workDate) ?? []))
    for (const t of tests) docs.push(testDoc(t))
    for (const e of await ds.getRepository(VscEvent).find({ where: { workId: w.id } })) docs.push(eventDoc(e))
  }
  return docs
}
