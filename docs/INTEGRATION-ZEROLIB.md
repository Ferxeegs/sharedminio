# Integrasi zerolib ↔ Shared MinIO

## Endpoint & kredensial

| Item | Nilai |
|---|---|
| Endpoint (Docker `app-bridge`) | `http://minio:9000` |
| Endpoint (host) | `http://127.0.0.1:9000` |
| Region | `us-east-1` (dummy, wajib diisi SDK) |
| Path-style | `true` (wajib untuk MinIO) |
| Access key | `ZEROLIB_ACCESS_KEY` |
| Secret key | `ZEROLIB_SECRET_KEY` |
| Bucket privat | `zerolib-documents` |
| Bucket publik | `zerolib-public-documents` |

Jangan memakai root MinIO di aplikasi.

## Variabel env di zerolib

```env
S3_ENDPOINT_URL=http://minio:9000
S3_ACCESS_KEY=<ZEROLIB_ACCESS_KEY>
S3_SECRET_KEY=<ZEROLIB_SECRET_KEY>
S3_BUCKET=zerolib-documents
S3_PUBLIC_BUCKET=zerolib-public-documents
S3_REGION=us-east-1
S3_USE_SSL=false
S3_FORCE_PATH_STYLE=true
```

Pastikan container zerolib join network `app-bridge` (sama dengan stack sharedminio).

## URL publik

Object di `zerolib-public-documents` bisa diakses langsung:

```text
http://minio:9000/zerolib-public-documents/{object_key}
```

Untuk browser di host, ganti `minio` dengan `127.0.0.1` atau hostname server.

## Catatan

- Simpan `bucket` + `object_key` di database, bukan URL temporary.
- Jalankan `docker compose up -d` di repo `sharedminio` sebelum stack zerolib.
- Init bucket/user: container `sharedminio-minio-init` (idempotent pada setiap recreate).
- Di production, wajib menambahkan `ZEROLIB_ACCESS_KEY` / `ZEROLIB_SECRET_KEY` ke `.env` sebelum recreate `minio-init`.
