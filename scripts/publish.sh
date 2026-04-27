#!/usr/bin/env sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT_DIR"

SITE_FILE="${SITE_FILE:-index.html}"
REMOTE_USER="${REMOTE_USER:-root}"
REMOTE_PATH="${REMOTE_PATH:-/var/www/onepager/index.html}"
DOMAIN_NAME="${DOMAIN_NAME:-gumin.tech}"

sh tests/verify.sh

if [ -z "${SERVER_HOST:-}" ]; then
  if command -v terraform >/dev/null 2>&1 && [ -d terraform ]; then
    SERVER_HOST="$(cd terraform && terraform output -raw server_ipv4 2>/dev/null || true)"
  fi
fi

if [ -z "${SERVER_HOST:-}" ]; then
  echo "SERVER_HOST is required, for example: SERVER_HOST=91.222.238.121 scripts/publish.sh" >&2
  exit 1
fi

tmp_remote="/tmp/onepager-index.html.$$"

scp "$SITE_FILE" "${REMOTE_USER}@${SERVER_HOST}:${tmp_remote}"
ssh "${REMOTE_USER}@${SERVER_HOST}" "set -eu
install -o www-data -g www-data -m 0644 '${tmp_remote}' '${REMOTE_PATH}'
rm -f '${tmp_remote}'
gzip -9 -kf /var/www/onepager/index.html
nginx -t
systemctl reload nginx
"

curl -fsSI "https://${DOMAIN_NAME}" >/dev/null
curl -fsS -H "Accept-Encoding: gzip" -D /tmp/onepager-publish-headers "https://${DOMAIN_NAME}" -o /tmp/onepager-publish-body.gz >/dev/null
grep -qi "content-encoding: gzip" /tmp/onepager-publish-headers
gzip -t /tmp/onepager-publish-body.gz

echo "published ${SITE_FILE} to ${DOMAIN_NAME} via ${SERVER_HOST}"
