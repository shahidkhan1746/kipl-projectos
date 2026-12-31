import { Injectable, Logger, BadRequestException, ForbiddenException } from '@nestjs/common'
import { InjectRepository } from '@nestjs/typeorm'
import { ConfigService } from '@nestjs/config'
import { Repository } from 'typeorm'
import { createReadStream } from 'fs'
import { randomBytes } from 'crypto'
import { signDownloadToken, signFileToken, verifyDownloadToken, verifyFileToken } from '../common/secret-box'
import { promises as fs } from 'fs'
import { join, extname } from 'path'
import type { S3Client } from '@aws-sdk/client-s3'

// Upload SDKs load on first use, not at boot. Together they cost ~4 s of CPU on
// every free-tier wake, and only an upload, download or storage test needs one.
const cloudinaryLib = (): typeof import('cloudinary').v2 => require('cloudinary').v2
const s3Lib = (): typeof import('@aws-sdk/client-s3') => require('@aws-sdk/client-s3')
const sharpLib = (): typeof import('sharp') => require('sharp')
// uuid ships as ESM only. Loaded when an upload is named, like the libraries
// above, so a service that imports this one for its link signing does not pull
// it into places that cannot load ESM (the Jest runtime).
const uuid = (): string => (require('uuid') as typeof import('uuid')).v4()
import { StorageConfig } from './storage-config.entity'

export interface UploadedPhoto { url: string; key: string }
type MulterFile = { originalname: string; buffer: Buffer; mimetype: string; size: number }

const LOCAL_DIR = join(process.cwd(), 'uploads')
const PUBLIC_URL = process.env.PUBLIC_URL ?? process.env.API_URL ?? 'http://localhost:3000'
const MAX_BYTES = 100 * 1024 * 1024 // 100 MB

// Allows Images, Videos (MP4, WebM, MOV, MKV, AVI, M4V), PDFs, Office Docs, Excel, CSV, Text/MD
const OK_MIME = /^image\/(jpe?g|png|webp|gif|avif|bmp|svg\+xml|tiff)$|^video\/(mp4|webm|quicktime|x-matroska|ogg|mpeg|avi|m4v|x-msvideo)$|^application\/pdf$|^application\/(msword|vnd\.openxmlformats-officedocument\.(wordprocessingml\.document|spreadsheetml\.sheet|presentationml\.presentation)|vnd\.ms-excel|vnd\.ms-powerpoint|json|octet-stream)$|^text\/(plain|csv|markdown|tab-separated-values)$/i
const OK_EXT = /\.(jpe?g|png|webp|gif|avif|bmp|svg|tiff|mp4|webm|mov|mkv|avi|m4v|ogv|pdf|docx?|xlsx?|csv|tsv|txt|md|json|pptx?)$/i

@Injectable()
export class StorageService {
  private readonly logger = new Logger(StorageService.name)

  constructor(
    @InjectRepository(StorageConfig) private repo: Repository<StorageConfig>,
    private readonly config: ConfigService,
  ) {}

  /**
   * The secret every file link is signed with.
   *
   * There is deliberately no literal fallback. A hardcoded default sits in the
   * repository, so anyone who can read the source can mint a link to any
   * uploaded object — every site photo, liaison document and QA record — and
   * nothing in the logs would ever show it. In production a missing secret is
   * a boot failure. In development it becomes a value that lasts as long as
   * the process, so links work while the server is up and mean nothing after.
   */
  private signingSecret() {
    const configured = this.config.get<string>('JWT_SECRET')
    if (configured) return configured
    if (this.config.get('NODE_ENV') === 'production') {
      throw new Error('JWT_SECRET must be set: it signs file links, and there is no safe default.')
    }
    if (!StorageService.devSecret) {
      StorageService.devSecret = randomBytes(32).toString('hex')
      this.logger.warn('JWT_SECRET is unset — signing file links with a throwaway key for this process only.')
    }
    return StorageService.devSecret
  }

  private static devSecret = ''

  /**
   * A link to one stored object.
   *
   * Non-expiring by default, because this URL is written into the record and
   * the record is all there is: QA inspections store the bare URL string with
   * no object key beside it, so an expired link there is an unrecoverable one.
   * The signature is what authorises the read. Pass `ttlSeconds` for a link
   * that is meant to lapse — a share link, not a stored one.
   */
  signedLocalUrl(key: string, ttlSeconds = 0) {
    const exp = ttlSeconds > 0 ? Math.floor(Date.now() / 1000) + ttlSeconds : 0
    const sig = signFileToken(key, exp, this.signingSecret())
    const base = (this.config.get('PUBLIC_URL') ?? this.config.get('API_URL') ?? PUBLIC_URL).replace(/\/$/, '')
    return `${base}/api/v1/files?key=${encodeURIComponent(key)}&exp=${exp}&sig=${sig}`
  }

  /**
   * A short-lived link to an API route, authorised by its signature instead
   * of a session: the phone opens it in its browser, which is not signed in,
   * and the browser saves what comes back. `key` is what the route will
   * rebuild from the link's own parameters and check the signature against.
   */
  signedDownloadUrl(route: string, params: Record<string, string>, key: string, ttlSeconds: number) {
    const exp = Math.floor(Date.now() / 1000) + Math.max(1, Math.floor(ttlSeconds))
    const sig = signDownloadToken(key, exp, this.signingSecret())
    const base = (this.config.get('PUBLIC_URL') ?? this.config.get('API_URL') ?? PUBLIC_URL).replace(/\/$/, '')
    const query = new URLSearchParams({ ...params, exp: String(exp), sig }).toString()
    // The path as well as the full address: the app joins the path to the API
    // address it already reaches, whatever this server believes its own to be.
    const path = `${route.replace(/^\//, '')}?${query}`
    return { url: `${base}/api/v1/${path}`, path, expiresAt: new Date(exp * 1000).toISOString() }
  }

  /** Whether a download link's signature holds for `key` and has not lapsed. */
  verifyDownloadUrl(key: string, exp: number, sig: string) {
    return verifyDownloadToken(key, exp, String(sig || ''), this.signingSecret())
  }

  async readLocal(key: string, exp?: number, sig?: string) {
    if (!key || key.includes('..') || key.startsWith('/') || key.includes('\\')) {
      throw new ForbiddenException('Invalid file key')
    }
    if (!verifyFileToken(key, Number(exp), String(sig || ''), this.signingSecret())) {
      throw new ForbiddenException('File link is invalid or expired')
    }
    const dest = join(LOCAL_DIR, key)
    await fs.access(dest)
    return { stream: createReadStream(dest), filename: key.split('/').pop() || key }
  }

  async getConfig(): Promise<StorageConfig | null> {
    return this.repo.findOne({ where: { isActive: true }, order: { updatedAt: 'DESC' } })
  }

  // Never leak secrets to the client — only whether each provider looks configured.
  async getMaskedConfig() {
    const c = await this.getConfig()
    if (!c) return { provider: 'local', isVerified: false, lastTestedAt: null }
    return {
      provider: c.provider,
      cloudName: c.cloudName ?? '',
      cloudApiKey: c.cloudApiKey ?? '',
      cloudApiSecretSet: !!c.cloudApiSecret,
      s3Endpoint: c.s3Endpoint ?? '',
      s3Region: c.s3Region ?? 'auto',
      s3Bucket: c.s3Bucket ?? '',
      s3AccessKey: c.s3AccessKey ? `${c.s3AccessKey.slice(0, 4)}••••` : '',
      s3AccessKeySet: !!c.s3AccessKey,
      s3SecretKeySet: !!c.s3SecretKey,
      s3PublicBase: c.s3PublicBase ?? '',
      isVerified: c.isVerified,
      lastTestedAt: c.lastTestedAt,
    }
  }

  private hasMask(s?: string) { return !!s && s.includes('•') }

  // Merge-save: blank or masked secret fields keep the previously stored secret so the
  // admin doesn't have to re-enter keys on every edit.
  async saveConfig(body: any): Promise<{ ok: boolean }> {
    const prev = await this.getConfig()
    // Deactivate any currently-active config (targeted criteria — TypeORM 0.3 rejects `update({}, …)`)
    await this.repo.update({ isActive: true }, { isActive: false })

    const cloudApiSecret = body.cloudApiSecret && !this.hasMask(body.cloudApiSecret)
      ? body.cloudApiSecret.trim()
      : prev?.cloudApiSecret || null

    const s3SecretKey = body.s3SecretKey && !this.hasMask(body.s3SecretKey)
      ? body.s3SecretKey.trim()
      : prev?.s3SecretKey || null

    const next = this.repo.create({
      provider: body.provider ?? 'local',
      cloudName: body.cloudName ?? prev?.cloudName ?? null,
      cloudApiKey: body.cloudApiKey ?? prev?.cloudApiKey ?? null,
      cloudApiSecret,
      s3Endpoint: body.s3Endpoint ?? prev?.s3Endpoint ?? null,
      s3Region: body.s3Region ?? prev?.s3Region ?? 'auto',
      s3Bucket: body.s3Bucket ?? prev?.s3Bucket ?? null,
      s3AccessKey: body.s3AccessKey && !this.hasMask(body.s3AccessKey)
        ? body.s3AccessKey.trim()
        : prev?.s3AccessKey ?? null,
      s3SecretKey,
      s3PublicBase: body.s3PublicBase ?? prev?.s3PublicBase ?? null,
      isActive: true,
      isVerified: false,
      lastTestedAt: null,
    })
    await this.repo.save(next)
    return { ok: true }
  }

  async testConnection(): Promise<{ success: boolean; message: string }> {
    const c = await this.getConfig()
    if (!c) return { success: false, message: 'No storage configuration saved yet.' }
    try {
      if (c.provider === 'cloudinary') {
        this.applyCloudinary(c)
        await cloudinaryLib().api.ping()
      } else if (c.provider === 's3') {
        const s3 = this.buildS3(c)
        if (!c.s3Bucket) throw new Error('Bucket name is required.')
        await s3.send(new (s3Lib().HeadBucketCommand)({ Bucket: c.s3Bucket }))
      } else {
        await fs.mkdir(LOCAL_DIR, { recursive: true })
      }
      c.isVerified = true
      c.lastTestedAt = new Date()
      await this.repo.save(c)
      return { success: true, message: `Connected to ${c.provider} successfully.` }
    } catch (e: any) {
      c.isVerified = false
      await this.repo.save(c)
      this.logger.warn(`Storage test failed: ${e?.message}`)
      return { success: false, message: e?.message ?? 'Connection failed.' }
    }
  }

  async uploadBase64(data: string, filename = 'photo.jpg', mime = 'image/jpeg', folder = 'updates'): Promise<UploadedPhoto> {
    const raw = String(data || '').replace(/^data:[^;]+;base64,/, '')
    const buffer = Buffer.from(raw, 'base64')
    if (!buffer.length) throw new BadRequestException('Photo data is empty')
    return this.upload({
      originalname: filename,
      buffer,
      mimetype: mime || 'image/jpeg',
      size: buffer.length,
    }, folder)
  }

  async ingestPendingPhotos(pending: any[] | undefined, folder: string): Promise<string[]> {
    if (!Array.isArray(pending) || !pending.length) return []
    const urls: string[] = []
    for (const item of pending.slice(0, 8)) {
      const data = item?.data ?? item?.base64
      if (!data) continue
      const uploaded = await this.uploadBase64(
        String(data),
        String(item?.filename || `${folder}-${Date.now()}.jpg`),
        String(item?.mime || item?.mimetype || 'image/jpeg'),
        folder,
      )
      urls.push(uploaded.url)
    }
    return urls
  }

  async upload(file: MulterFile, folder = 'updates'): Promise<UploadedPhoto> {
    if (!file) throw new BadRequestException('No file provided.')
    if (!OK_MIME.test(file.mimetype) && !OK_EXT.test(file.originalname)) {
      throw new BadRequestException('Allowed file formats: Photos, Videos (MP4, WebM, MOV), PDFs, Word, Excel, and Text.')
    }
    if (file.size > MAX_BYTES) throw new BadRequestException('File exceeds 100 MB limit.')

    let uploadBuffer = file.buffer
    let mimeType = file.mimetype
    let fileExt = extname(file.originalname) || '.bin'

    const isRasterImage =
      /^image\/(jpe?g|png|webp|gif|avif|bmp|tiff)$/i.test(file.mimetype) ||
      /\.(jpe?g|png|webp|gif|avif|bmp|tiff)$/i.test(file.originalname)

    const isVideo =
      /^video\//i.test(file.mimetype) ||
      /\.(mp4|webm|mov|mkv|avi|m4v|ogv)$/i.test(file.originalname)

    if (isRasterImage) {
      try {
        uploadBuffer = await sharpLib()(file.buffer)
          .rotate() // Auto-orient images based on EXIF orientation
          .webp({ quality: 85, effort: 4 })
          .toBuffer()
        mimeType = 'image/webp'
        fileExt = '.webp'
      } catch (err: any) {
        this.logger.warn(`WebP conversion failed (${err?.message}); using original image format.`)
      }
    }

    const c = await this.getConfig()
    const provider = c?.provider ?? 'local'
    const key = `${folder}/${uuid()}${fileExt}`

    if (provider === 'cloudinary' && c && c.cloudName && c.cloudApiKey && c.cloudApiSecret) {
      try {
        this.applyCloudinary(c)
        const isImage = mimeType.startsWith('image/')
        const res = await new Promise<any>((resolve, reject) => {
          cloudinaryLib().uploader.upload_stream(
            {
              public_id: key.replace(/\.[^.]+$/, ''),
              resource_type: isImage ? 'image' : isVideo ? 'video' : 'auto',
              format: isImage ? 'webp' : undefined,
              overwrite: true,
            },
            (err, result) => (err ? reject(err) : resolve(result)),
          ).end(uploadBuffer)
        })
        return { url: res.secure_url || res.url, key: res.public_id }
      } catch (err: any) {
        this.logger.error(`Cloudinary upload failed: ${err?.message}. Falling back to local storage.`)
      }
    }

    if (provider === 's3' && c && c.s3Bucket && c.s3AccessKey && c.s3SecretKey) {
      try {
        const s3 = this.buildS3(c)
        await s3.send(new (s3Lib().PutObjectCommand)({
          Bucket: c.s3Bucket, Key: key, Body: uploadBuffer,
          ContentType: mimeType, CacheControl: 'public, max-age=31536000',
        }))
        const base = (c.s3PublicBase || '').replace(/\/$/, '')
        return { url: `${base}/${key}`, key }
      } catch (err: any) {
        this.logger.error(`S3 upload failed: ${err?.message}. Falling back to local storage.`)
      }
    }

    // local storage (fallback)
    const dest = join(LOCAL_DIR, key)
    await fs.mkdir(join(dest, '..'), { recursive: true })
    await fs.writeFile(dest, uploadBuffer)
    return { url: this.signedLocalUrl(key), key }
  }

  private applyCloudinary(c: StorageConfig) {
    cloudinaryLib().config({
      cloud_name: c.cloudName, api_key: c.cloudApiKey, api_secret: c.cloudApiSecret, secure: true,
    })
  }

  private buildS3(c: StorageConfig): S3Client {
    return new (s3Lib().S3Client)({
      region: c.s3Region || 'auto',
      endpoint: c.s3Endpoint || undefined,
      forcePathStyle: !!c.s3Endpoint, // R2 / Supabase / MinIO need path-style
      credentials: { accessKeyId: c.s3AccessKey, secretAccessKey: c.s3SecretKey },
    })
  }

  async download(url: string): Promise<Buffer> {
    if (!url) throw new BadRequestException('No URL provided to download.');
    
    // 1. Local fallback bypass (fixes 401s if API is behind basic auth/proxy)
    if (url.startsWith(PUBLIC_URL)) {
      const relativePath = url.replace(PUBLIC_URL, '');
      const localPath = join(process.cwd(), relativePath.startsWith('/') ? relativePath.slice(1) : relativePath);
      return await fs.readFile(localPath);
    }

    const c = await this.getConfig();
    const provider = c?.provider ?? 'local';

    // 2. S3 Native Download (bypasses private bucket restrictions)
    if (provider === 's3' && c && c.s3Bucket) {
      const base = (c.s3PublicBase || '').replace(/\/$/, '');
      const key = url.replace(base + '/', '');
      const s3 = this.buildS3(c);
      
      const { GetObjectCommand } = await import('@aws-sdk/client-s3');
      const res = await s3.send(new GetObjectCommand({ Bucket: c.s3Bucket, Key: key }));
      
      const streamToBuffer = (stream: any): Promise<Buffer> =>
        new Promise((resolve, reject) => {
          const chunks: any[] = [];
          stream.on('data', (chunk: any) => chunks.push(chunk));
          stream.on('error', reject);
          stream.on('end', () => resolve(Buffer.concat(chunks)));
        });
        
      if (res.Body) {
        return await streamToBuffer(res.Body);
      }
    }

    // 3. Cloudinary Authenticated Signed URL (bypasses Strict Delivery 401s)
    if (provider === 'cloudinary' && c) {
      this.applyCloudinary(c);
      const match = url.match(/\/(image|raw|video)\/upload\/(?:v\d+\/)?(.+?)\.([^.]+)$/);
      if (match) {
        const resourceType = match[1];
        const publicId = match[2];
        const ext = match[3];
        
        const signedUrl = cloudinaryLib().utils.url(`${publicId}.${ext}`, {
          sign_url: true,
          secure: true,
          resource_type: resourceType
        });
        
        const res = await fetch(signedUrl);
        if (res.ok) {
          return Buffer.from(await res.arrayBuffer());
        }
      }
    }

    // 4. Fallback Generic Fetch
    const res = await fetch(url);
    if (!res.ok) {
      throw new Error(`Failed to download file from URL (HTTP ${res.status})`);
    }
    return Buffer.from(await res.arrayBuffer());
  }
}

