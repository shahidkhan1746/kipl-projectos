jest.mock('../storage/storage.service', () => ({
  StorageService: class StorageService {},
}))

import { BadRequestException, ConflictException, ServiceUnavailableException } from '@nestjs/common'
import { FindOperator } from 'typeorm'
import { QaService } from './qa.service'
import { QaController } from './qa.controller'
import { NcrSeverity, NcrStatus } from './ncr.entity'

/** Matches a row against a TypeORM where, with the operators the service uses. */
function matches(row: any, where: Record<string, any>): boolean {
  return Object.entries(where).every(([k, v]) => {
    if (v instanceof FindOperator) {
      const op = v as FindOperator<any>
      if (op.type === 'isNull') return row[k] == null
      if (op.type === 'in') return (op.value as any[]).includes(row[k])
      if (op.type === 'not') {
        const inner = op.value as any
        return inner instanceof FindOperator && inner.type === 'isNull' ? row[k] != null : row[k] !== inner
      }
      throw new Error('operator not modelled: ' + op.type)
    }
    return row[k] === v
  })
}

/** An in-memory ncrs table, enough for the NCR lifecycle. */
function ncrRepo() {
  const rows: any[] = []
  return {
    rows,
    count: jest.fn(async ({ where }: any) => rows.filter(r => r.projectId === where.projectId).length),
    create: jest.fn((dto: any) => ({ ...dto })),
    save: jest.fn(async (row: any) => {
      if (row.requestKey && rows.some(r => r.projectId === row.projectId && r.requestKey === row.requestKey)) {
        throw Object.assign(new Error('duplicate key value violates unique constraint'), { code: '23505' })
      }
      const saved = { id: row.id ?? `ncr-${rows.length + 1}`, status: NcrStatus.OPEN, photos: [], closurePhotos: [], ...row }
      rows.push(saved)
      return saved
    }),
    findOne: jest.fn(async ({ where }: any) => {
      const r = rows.find(x => matches(x, where))
      return r ? { ...r } : null
    }),
    update: jest.fn(async (criteria: any, patch: any) => {
      const hit = rows.filter(x => matches(x, typeof criteria === 'string' ? { id: criteria } : criteria))
      hit.forEach(r => Object.assign(r, patch))
      return { affected: hit.length }
    }),
  }
}

describe('NCR follow-through', () => {
  let repo: ReturnType<typeof ncrRepo>
  let svc: QaService
  const storage = { ingestPendingPhotos: jest.fn(async () => [] as string[]) }

  beforeEach(() => {
    repo = ncrRepo()
    storage.ingestPendingPhotos.mockClear()
    svc = new QaService({} as any, {} as any, repo as any, {} as any, undefined, undefined, storage as any)
  })

  const raise = (extra: any = {}) => svc.createNcr({
    projectId: 'p1', workItem: 'Honeycombing, Aeration Tank wall 3', description: 'Poor vibration', raisedBy: 'Site QA', ...extra,
  })

  it('keeps only what the person raising it may set', async () => {
    const ncr: any = await raise({
      severity: NcrSeverity.MAJOR,
      status: NcrStatus.CLOSED,
      verifiedBy: 'someone',
      closedBy: 'someone',
      ncrNo: 'NCR-9999',
      targetDate: '',
    })
    expect(ncr.ncrNo).toBe('NCR-0001')
    expect(ncr.status).toBe(NcrStatus.OPEN)
    expect(ncr.verifiedBy).toBeUndefined()
    expect(ncr.closedBy).toBeUndefined()
    // A blank date from the website's form is no target, not a bad date.
    expect(ncr.targetDate).toBeNull()
  })

  it('keeps web photo links and drops anything else', async () => {
    const ncr: any = await raise({
      photos: ['https://res.cloudinary.com/x/qa/1.jpg', 'javascript:alert(1)', 'data:image/png;base64,AAAA', 42],
    })
    expect(ncr.photos).toEqual(['https://res.cloudinary.com/x/qa/1.jpg'])
  })

  it('adds photos taken offline to the ones uploaded', async () => {
    storage.ingestPendingPhotos.mockResolvedValueOnce(['https://cdn.example/qa/offline.jpg'])
    const ncr: any = await raise({ photos: ['https://cdn.example/qa/online.jpg'], pendingPhotos: [{ data: 'AAAA' }] })
    expect(ncr.photos).toEqual(['https://cdn.example/qa/online.jpg', 'https://cdn.example/qa/offline.jpg'])
  })

  it('will not close a major NCR before it is verified', async () => {
    const ncr: any = await raise({ severity: NcrSeverity.MAJOR })
    await expect(svc.closeNcr(ncr.id, { correctiveAction: 'Chipped and re-poured', closedBy: 'u2' }))
      .rejects.toBeInstanceOf(BadRequestException)
  })

  it('verifies, then closes with the correction photographed, by someone else', async () => {
    const ncr: any = await raise({ severity: NcrSeverity.CRITICAL })
    const verified = await svc.verifyNcr(ncr.id, 'u1')
    expect(verified.status).toBe(NcrStatus.UNDER_REVIEW)
    await expect(svc.closeNcr(ncr.id, { correctiveAction: 'Re-poured', closedBy: 'u1' }))
      .rejects.toThrow('The verifier cannot also close this NCR')
    const closed = await svc.closeNcr(ncr.id, {
      correctiveAction: ' Chipped out and re-poured with M25 ',
      closedBy: 'u2',
      closurePhotos: ['https://cdn.example/qa/after.jpg', 'file:///sdcard/x.jpg'],
      ...({ severity: 'minor', ncrNo: 'NCR-0000' } as any),
    })
    expect(closed.status).toBe(NcrStatus.CLOSED)
    expect(closed.correctiveAction).toBe('Chipped out and re-poured with M25')
    expect(closed.closurePhotos).toEqual(['https://cdn.example/qa/after.jpg'])
    // The close could rewrite neither of these.
    expect(closed.severity).toBe(NcrSeverity.CRITICAL)
    expect(closed.ncrNo).toBe('NCR-0001')
  })

  it('does not reopen a closed NCR by verifying it', async () => {
    const ncr: any = await raise()
    await svc.closeNcr(ncr.id, { correctiveAction: 'Patched', closedBy: 'u2' })
    await expect(svc.verifyNcr(ncr.id, 'u1')).rejects.toBeInstanceOf(BadRequestException)
    expect(repo.rows[0].status).toBe(NcrStatus.CLOSED)
  })

  it('keeps the first verifier when a second verifies', async () => {
    const ncr: any = await raise({ severity: NcrSeverity.MAJOR })
    await svc.verifyNcr(ncr.id, 'u1')
    const again = await svc.verifyNcr(ncr.id, 'u3')
    expect(again.verifiedBy).toBe('u1')
  })

  it('answers a replayed close with the NCR as closed', async () => {
    const ncr: any = await raise()
    await svc.closeNcr(ncr.id, { correctiveAction: 'Patched', closedBy: 'u2' })
    const replay = await svc.closeNcr(ncr.id, { correctiveAction: 'Patched', closedBy: 'u2' })
    expect(replay.status).toBe(NcrStatus.CLOSED)
    expect(repo.update).toHaveBeenCalledTimes(1)
  })

  it('tells a second person their close was not recorded', async () => {
    const ncr: any = await raise()
    await svc.closeNcr(ncr.id, { correctiveAction: 'Patched', closedBy: 'u2' })
    await expect(svc.closeNcr(ncr.id, { correctiveAction: 'Re-poured', closedBy: 'u3' }))
      .rejects.toBeInstanceOf(ConflictException)
    expect(repo.rows[0].correctiveAction).toBe('Patched')
  })

  it('a close that loses a race writes nothing and emits nothing', async () => {
    const events = { emit: jest.fn() }
    svc = new QaService({} as any, {} as any, repo as any, {} as any, undefined, events as any, storage as any)
    const ncr: any = await raise()
    // Read open, then closed by u2 before this close's write lands.
    const stale = { ...repo.rows[0] }
    repo.findOne.mockImplementationOnce(async () => stale)
    repo.rows[0].status = NcrStatus.CLOSED
    repo.rows[0].closedBy = 'u2'
    repo.rows[0].correctiveAction = 'Patched'
    await expect(svc.closeNcr(ncr.id, { correctiveAction: 'Re-poured', closedBy: 'u3' }))
      .rejects.toBeInstanceOf(ConflictException)
    expect(repo.rows[0].correctiveAction).toBe('Patched')
    expect(events.emit).not.toHaveBeenCalledWith(expect.stringContaining('closed'), expect.anything())
  })

  it('a verify that lands on an NCR closed in between does not reopen it', async () => {
    const ncr: any = await raise({ severity: NcrSeverity.MAJOR })
    repo.rows[0].status = NcrStatus.CLOSED
    await expect(svc.verifyNcr(ncr.id, 'u1')).rejects.toBeInstanceOf(BadRequestException)
    expect(repo.rows[0].status).toBe(NcrStatus.CLOSED)
    expect(repo.rows[0].verifiedBy).toBeUndefined()
  })

  it('raises once for a form sent twice', async () => {
    const first: any = await raise({ requestKey: 'ncr-1765290000000-abc123' })
    const again: any = await raise({ requestKey: 'ncr-1765290000000-abc123' })
    expect(again.id).toBe(first.id)
    expect(repo.rows).toHaveLength(1)
  })

  it('answers the copy that loses a race with the one that won', async () => {
    const key = 'ncr-1765290000000-def456'
    // Both copies looked before either saved.
    repo.findOne.mockImplementationOnce(async () => null)
    await raise({ requestKey: key })
    const won = repo.rows[0]
    repo.findOne.mockImplementationOnce(async () => null)
    const lost: any = await raise({ requestKey: key })
    expect(lost.id).toBe(won.id)
    expect(repo.rows).toHaveLength(1)
  })

  it('ignores a malformed request key', async () => {
    const ncr: any = await raise({ requestKey: "x'; drop table ncrs" })
    expect(ncr.requestKey).toBeNull()
  })
})

describe('QA photo upload', () => {
  const env = process.env.NODE_ENV
  afterEach(() => { process.env.NODE_ENV = env })
  const controller = (url: string) => new QaController({} as any, {} as any, { upload: jest.fn(async () => ({ url, key: 'k' })) } as any, {} as any)
  const file = { mimetype: 'image/jpeg', originalname: 'qa.jpg', buffer: Buffer.from('x') }

  it('returns a durable link', async () => {
    await expect(controller('https://res.cloudinary.com/x/qa/1.jpg').uploadPhoto(file))
      .resolves.toEqual({ url: 'https://res.cloudinary.com/x/qa/1.jpg', key: 'k' })
  })

  it('refuses the server disk in production', async () => {
    process.env.NODE_ENV = 'production'
    await expect(controller('https://api.example/api/v1/files?key=qa/1.jpg&exp=1&sig=s').uploadPhoto(file))
      .rejects.toBeInstanceOf(ServiceUnavailableException)
  })

  it('asks for a file when none came', async () => {
    await expect(controller('https://x/1.jpg').uploadPhoto(undefined)).rejects.toBeInstanceOf(BadRequestException)
  })
})
