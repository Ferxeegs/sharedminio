# Integrasi penerbitan ↔ Shared MinIO

## Endpoint & kredensial

| Item | Nilai |
|---|---|
| Endpoint (Docker `app-bridge`) | `http://minio:9000` |
| Endpoint (host) | `http://127.0.0.1:9000` |
| Region | `us-east-1` (dummy, wajib diisi SDK) |
| Path-style | `true` (wajib untuk MinIO) |
| Access key | `PENERBITAN_ACCESS_KEY` |
| Secret key | `PENERBITAN_SECRET_KEY` |
| Bucket privat | `penerbitan-documents` |
| Bucket publik | `penerbitan-public-documents` |

Jangan memakai root MinIO di aplikasi.

## Variabel env di penerbitan

```env
S3_ENDPOINT_URL=http://minio:9000
S3_ACCESS_KEY=<PENERBITAN_ACCESS_KEY>
S3_SECRET_KEY=<PENERBITAN_SECRET_KEY>
S3_BUCKET=penerbitan-documents
S3_PUBLIC_BUCKET=penerbitan-public-documents
S3_REGION=us-east-1
S3_USE_SSL=false
S3_FORCE_PATH_STYLE=true
```

Pastikan container penerbitan join network `app-bridge` (sama dengan stack sharedminio).

## URL publik

Object di `penerbitan-public-documents` bisa diakses langsung:

```text
http://minio:9000/penerbitan-public-documents/{object_key}
```

Untuk browser di host, ganti `minio` dengan `127.0.0.1` atau hostname server.

## Catatan

- Simpan `bucket` + `object_key` di database, bukan URL temporary.
- Jalankan `docker compose up -d` di repo `sharedminio` sebelum stack penerbitan.
- Init bucket/user: container `sharedminio-minio-init` (idempotent pada setiap recreate).
- Di production, wajib menambahkan `PENERBITAN_ACCESS_KEY` / `PENERBITAN_SECRET_KEY` ke `.env` sebelum recreate `minio-init`.
