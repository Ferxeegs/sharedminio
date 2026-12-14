# Integrasi dipocheck ↔ Shared MinIO

## Endpoint & kredensial

| Item | Nilai |
|---|---|
| Endpoint (Docker `app-bridge`) | `http://minio:9000` |
| Region | `us-east-1` |
| Path-style | wajib |
| Access key | `DIPOCHECK_ACCESS_KEY` |
| Secret key | `DIPOCHECK_SECRET_KEY` |
| Bucket upload | `dipocheck-documents` |
| Bucket PDF ber-QR | `dipocheck-public-documents` |

Kedua bucket **privat** (berisi data rekam medis). Jangan beri anonymous download; PDF disajikan lewat
`/api/v1/medical/{id}/stamped-pdf-file`. Jangan memakai root MinIO di aplikasi.

## Variabel env di dipocheck

```env
S3_ENABLED=true
S3_ENDPOINT_URL=http://minio:9000
S3_ACCESS_KEY_ID=<DIPOCHECK_ACCESS_KEY>
S3_SECRET_ACCESS_KEY=<DIPOCHECK_SECRET_KEY>
S3_BUCKET=dipocheck-documents
S3_PUBLIC_BUCKET=dipocheck-public-documents
S3_REGION=us-east-1
```

Jalankan `docker compose up -d` di repo `sharedminio` sebelum stack dipocheck.
