#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "${ROOT_DIR}"

if [[ ! -f .env ]]; then
  echo "Missing .env — copy from .env.example first."
  exit 1
fi

# shellcheck disable=SC1091
set -a
# shellcheck source=/dev/null
source .env
set +a

ENDPOINT="${SMOKE_ENDPOINT:-http://127.0.0.1:${MINIO_API_PORT:-9000}}"
BUCKET="purchasing-go-documents"
OBJECT_KEY="temporary/smoke-test.txt"
TMP_FILE="$(mktemp)"
echo "sharedminio smoke $(date -u +%Y-%m-%dT%H:%M:%SZ)" > "${TMP_FILE}"

cleanup() {
  rm -f "${TMP_FILE}"
}
trap cleanup EXIT

echo "1) MinIO live health"
curl -fsS "${ENDPOINT}/minio/health/live" >/dev/null
echo "   ok"

echo "2) Upload / HEAD / delete with purchasing-go credentials"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${PURCHASING_GO_ACCESS_KEY}' '${PURCHASING_GO_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${BUCKET}/${OBJECT_KEY}'
  "

echo "3) Upload / HEAD / delete with siperbook credentials"
SIPERBOOK_BUCKET="siperbook-documents"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${SIPERBOOK_ACCESS_KEY}' '${SIPERBOOK_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${SIPERBOOK_BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${SIPERBOOK_BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${SIPERBOOK_BUCKET}/${OBJECT_KEY}'
  "

echo "4) Upload / HEAD / delete with dpupk-skp credentials"
SKP_BUCKET="skp-documents"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${SKP_ACCESS_KEY}' '${SKP_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${SKP_BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${SKP_BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${SKP_BUCKET}/${OBJECT_KEY}'
  "

echo "5) Upload / HEAD / delete with penerbitan credentials"
PENERBITAN_BUCKET="penerbitan-documents"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${PENERBITAN_ACCESS_KEY}' '${PENERBITAN_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${PENERBITAN_BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${PENERBITAN_BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${PENERBITAN_BUCKET}/${OBJECT_KEY}'
  "

echo "6) Upload / HEAD / delete with zerolib credentials"
ZEROLIB_BUCKET="zerolib-documents"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${ZEROLIB_ACCESS_KEY}' '${ZEROLIB_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${ZEROLIB_BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${ZEROLIB_BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${ZEROLIB_BUCKET}/${OBJECT_KEY}'
  "

echo "7) Upload / HEAD / delete with boardgame credentials"
BOARDGAME_BUCKET="boardgame-documents"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${BOARDGAME_ACCESS_KEY}' '${BOARDGAME_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${BOARDGAME_BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${BOARDGAME_BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${BOARDGAME_BUCKET}/${OBJECT_KEY}'
  "

echo "8) Upload / HEAD / delete with dipocheck credentials"
DIPOCHECK_BUCKET="dipocheck-documents"
docker run --rm --network app-bridge \
  --entrypoint /bin/sh \
  -v "${TMP_FILE}:/tmp/smoke.txt:ro" \
  "${MINIO_IMAGE:-cgr.dev/chainguard/minio:latest}" \
  -c "
    mc alias set local http://minio:9000 '${DIPOCHECK_ACCESS_KEY}' '${DIPOCHECK_SECRET_KEY}' &&
    mc cp /tmp/smoke.txt 'local/${DIPOCHECK_BUCKET}/${OBJECT_KEY}' &&
    mc stat 'local/${DIPOCHECK_BUCKET}/${OBJECT_KEY}' &&
    mc rm 'local/${DIPOCHECK_BUCKET}/${OBJECT_KEY}'
  "

echo "Smoke test passed."
