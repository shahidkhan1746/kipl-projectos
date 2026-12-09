import { ServiceUnavailableException } from '@nestjs/common'

// The real storage service loads ESM-only packages Jest cannot parse; the tests pass their own.
jest.mock('../storage/storage.service', () => ({ StorageService: class StorageService {} }))

import { FuelController } from './fuel.controller'

/** The receipt upload refuses to hand back a link that will not last. */
describe('FuelController receipt upload', () => {
  const file = { originalname: 'neft.png', mimetype: 'image/png', size: 1000, buffer: Buffer.from('x') }
  const controller = (url: string) => new FuelController({} as any, { upload: jest.fn(async () => ({ url, key: 'fuel-payments/a.webp' })) } as any)
  const env = process.env.NODE_ENV
  afterEach(() => { process.env.NODE_ENV = env })

  it('returns a durable (Cloudinary or S3) address', async () => {
    process.env.NODE_ENV = 'production'
    await expect(controller('https://res.cloudinary.com/kipl/image/upload/fuel-payments/a.webp').uploadReceipt(file))
      .resolves.toMatchObject({ url: expect.stringContaining('cloudinary') })
  })

  it("refuses the server's own disk in production: it is wiped on every deploy", async () => {
    process.env.NODE_ENV = 'production'
    await expect(controller('https://kipl-projectos.onrender.com/api/v1/files?key=fuel-payments%2Fa.webp&exp=0&sig=x').uploadReceipt(file))
      .rejects.toThrow(ServiceUnavailableException)
  })

  it('refuses an address that is not absolute (S3 with no public base)', async () => {
    process.env.NODE_ENV = 'development'
    await expect(controller('/fuel-payments/a.webp').uploadReceipt(file)).rejects.toThrow(ServiceUnavailableException)
  })
})
