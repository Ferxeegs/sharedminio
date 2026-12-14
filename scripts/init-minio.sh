#!/bin/sh
set -eu

ENDPOINT="${MINIO_ENDPOINT:-http://minio:9000}"
ALIAS="local"
PURCHASING_PRIVATE_BUCKET="purchasing-go-documents"
PURCHASING_PUBLIC_BUCKET="purchasing-go-public-documents"
SIPERBOOK_PRIVATE_BUCKET="siperbook-documents"
SIPERBOOK_PUBLIC_BUCKET="siperbook-public-documents"
SKP_PRIVATE_BUCKET="skp-documents"
SKP_PUBLIC_BUCKET="skp-public-documents"
PENERBITAN_PRIVATE_BUCKET="penerbitan-documents"
PENERBITAN_PUBLIC_BUCKET="penerbitan-public-documents"
ZEROLIB_PRIVATE_BUCKET="zerolib-documents"
ZEROLIB_PUBLIC_BUCKET="zerolib-public-documents"
BOARDGAME_PRIVATE_BUCKET="boardgame-documents"
BOARDGAME_PUBLIC_BUCKET="boardgame-public-documents"
DIPOCHECK_PRIVATE_BUCKET="dipocheck-documents"
DIPOCHECK_PUBLIC_BUCKET="dipocheck-public-documents"

require_env() {
  var_name="$1"
  eval "var_value=\${${var_name}:-}"
  if [ -z "${var_value}" ]; then
    echo "Missing required env: ${var_name}"
    echo "Add it to .env (see .env.example) then recreate minio-init."
    exit 1
  fi
}

require_env MINIO_ROOT_USER
require_env MINIO_ROOT_PASSWORD
require_env PURCHASING_GO_ACCESS_KEY
require_env PURCHASING_GO_SECRET_KEY
require_env SIPERBOOK_ACCESS_KEY
require_env SIPERBOOK_SECRET_KEY
require_env SKP_ACCESS_KEY
require_env SKP_SECRET_KEY
require_env PENERBITAN_ACCESS_KEY
require_env PENERBITAN_SECRET_KEY
require_env ZEROLIB_ACCESS_KEY
require_env ZEROLIB_SECRET_KEY
require_env BOARDGAME_ACCESS_KEY
require_env BOARDGAME_SECRET_KEY
require_env DIPOCHECK_ACCESS_KEY
require_env DIPOCHECK_SECRET_KEY

echo "Waiting for MinIO at ${ENDPOINT} ..."
i=0
until mc alias set "${ALIAS}" "${ENDPOINT}" "${MINIO_ROOT_USER}" "${MINIO_ROOT_PASSWORD}" >/dev/null 2>&1; do
  i=$((i + 1))
  if [ "${i}" -ge 60 ]; then
    echo "MinIO did not become ready in time."
    exit 1
  fi
  sleep 2
done

ensure_policy() {
  policy_name="$1"
  policy_file="$2"
  if mc admin policy info "${ALIAS}" "${policy_name}" >/dev/null 2>&1; then
    mc admin policy remove "${ALIAS}" "${policy_name}" >/dev/null 2>&1 || true
  fi
  mc admin policy create "${ALIAS}" "${policy_name}" "${policy_file}"
}

create_app_user() {
  access_key="$1"
  secret_key="$2"
  policy_name="$3"
  policy_file="$4"

  if mc admin user info "${ALIAS}" "${access_key}" >/dev/null 2>&1; then
    mc admin user remove "${ALIAS}" "${access_key}"
  fi

  ensure_policy "${policy_name}" "${policy_file}"
  mc admin user add "${ALIAS}" "${access_key}" "${secret_key}"
  mc admin policy attach "${ALIAS}" "${policy_name}" --user "${access_key}"
}

echo "MinIO is ready. Creating purchasing-go buckets ..."
mc mb --ignore-existing "${ALIAS}/${PURCHASING_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${PURCHASING_PUBLIC_BUCKET}"

echo "Applying anonymous public-read on ${PURCHASING_PUBLIC_BUCKET} ..."
mc anonymous set download "${ALIAS}/${PURCHASING_PUBLIC_BUCKET}" || true

echo "Creating purchasing-go application user ..."
create_app_user \
  "${PURCHASING_GO_ACCESS_KEY}" \
  "${PURCHASING_GO_SECRET_KEY}" \
  "purchasing-go-rw" \
  "/policies/purchasing-go-rw.json"

echo "Creating siperbook buckets ..."
mc mb --ignore-existing "${ALIAS}/${SIPERBOOK_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${SIPERBOOK_PUBLIC_BUCKET}"

echo "Applying anonymous public-read on ${SIPERBOOK_PUBLIC_BUCKET} ..."
mc anonymous set download "${ALIAS}/${SIPERBOOK_PUBLIC_BUCKET}" || true

echo "Creating siperbook application user ..."
create_app_user \
  "${SIPERBOOK_ACCESS_KEY}" \
  "${SIPERBOOK_SECRET_KEY}" \
  "siperbook-rw" \
  "/policies/siperbook-rw.json"

echo "Creating dpupk-skp buckets ..."
mc mb --ignore-existing "${ALIAS}/${SKP_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${SKP_PUBLIC_BUCKET}"

echo "Applying anonymous public-read on ${SKP_PUBLIC_BUCKET} ..."
mc anonymous set download "${ALIAS}/${SKP_PUBLIC_BUCKET}" || true

echo "Creating dpupk-skp application user ..."
create_app_user \
  "${SKP_ACCESS_KEY}" \
  "${SKP_SECRET_KEY}" \
  "skp-rw" \
  "/policies/skp-rw.json"

echo "Creating penerbitan buckets ..."
mc mb --ignore-existing "${ALIAS}/${PENERBITAN_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${PENERBITAN_PUBLIC_BUCKET}"

echo "Applying anonymous public-read on ${PENERBITAN_PUBLIC_BUCKET} ..."
mc anonymous set download "${ALIAS}/${PENERBITAN_PUBLIC_BUCKET}" || true

echo "Creating penerbitan application user ..."
create_app_user \
  "${PENERBITAN_ACCESS_KEY}" \
  "${PENERBITAN_SECRET_KEY}" \
  "penerbitan-rw" \
  "/policies/penerbitan-rw.json"

echo "Creating zerolib buckets ..."
mc mb --ignore-existing "${ALIAS}/${ZEROLIB_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${ZEROLIB_PUBLIC_BUCKET}"

echo "Applying anonymous public-read on ${ZEROLIB_PUBLIC_BUCKET} ..."
mc anonymous set download "${ALIAS}/${ZEROLIB_PUBLIC_BUCKET}" || true

echo "Creating zerolib application user ..."
create_app_user \
  "${ZEROLIB_ACCESS_KEY}" \
  "${ZEROLIB_SECRET_KEY}" \
  "zerolib-rw" \
  "/policies/zerolib-rw.json"

echo "Creating boardgame buckets ..."
mc mb --ignore-existing "${ALIAS}/${BOARDGAME_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${BOARDGAME_PUBLIC_BUCKET}"

echo "Applying anonymous public-read on ${BOARDGAME_PUBLIC_BUCKET} ..."
mc anonymous set download "${ALIAS}/${BOARDGAME_PUBLIC_BUCKET}" || true

echo "Creating boardgame application user ..."
create_app_user \
  "${BOARDGAME_ACCESS_KEY}" \
  "${BOARDGAME_SECRET_KEY}" \
  "boardgame-rw" \
  "/policies/boardgame-rw.json"

echo "Creating dipocheck buckets ..."
mc mb --ignore-existing "${ALIAS}/${DIPOCHECK_PRIVATE_BUCKET}"
mc mb --ignore-existing "${ALIAS}/${DIPOCHECK_PUBLIC_BUCKET}"

# Both stay private (medical records). The dipocheck backend streams files itself.
mc anonymous set private "${ALIAS}/${DIPOCHECK_PRIVATE_BUCKET}"
mc anonymous set private "${ALIAS}/${DIPOCHECK_PUBLIC_BUCKET}"

echo "Creating dipocheck application user ..."
create_app_user \
  "${DIPOCHECK_ACCESS_KEY}" \
  "${DIPOCHECK_SECRET_KEY}" \
  "dipocheck-rw" \
  "/policies/dipocheck-rw.json"

echo "Init complete."
mc ls "${ALIAS}"
