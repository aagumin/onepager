#!/usr/bin/env sh
set -eu

pages="index.html"
removed_pages="index-ml-node.html index-pipeline.html index-cluster.html index-model.html index-data-flow.html index-rack.html index-terminal-map.html index-mini-monitor.html"

for page in $removed_pages; do
  if [ -e "$page" ]; then
    echo "${page} should be removed" >&2
    exit 1
  fi
done

for page in $pages; do
  test -f "$page"

  grep -q "<title>Arsen Gumin" "$page"
  grep -q "Arsen Gumin" "$page"
  grep -q "A Player" "$page"
  grep -q "I build cloud-native platforms for ML/AI, data engineering, and business intelligence." "$page"

  grep -q ">GitHub<" "$page"
  grep -q ">Telegram<" "$page"
  grep -q ">Email<" "$page"
  grep -q ">Blog<" "$page"

  if grep -qi "<script" "$page"; then
    echo "JavaScript is not allowed in ${page}" >&2
    exit 1
  fi

  gzip_size="$(gzip -c "$page" | wc -c | tr -d ' ')"
  if [ "$gzip_size" -gt 14336 ]; then
    echo "${page} gzip size is ${gzip_size} bytes, expected <= 14336" >&2
    exit 1
  fi

  echo "ok: ${page} is no-js and ${gzip_size} bytes gzip"
done

grep -q "CLUSTER" index.html
grep -q ">OK<" index.html
grep -q "class=\"cluster\"" index.html
if grep -q "topology" index.html; then
  echo "topology icon should be removed" >&2
  exit 1
fi

test -f terraform/main.tf
test -f terraform/backend.tf
test -f terraform/backend.hcl.example
test -f terraform/locals.tf
test -f terraform/variables.tf
test -f terraform/outputs.tf
test -f terraform/cloud-init.yaml.tftpl
test -f terraform/README.md
test -f scripts/publish.sh

grep -q "source  = \"tf.timeweb.cloud/timeweb-cloud/timeweb-cloud\"" terraform/main.tf
grep -q "version = \"26.04\"" terraform/main.tf
grep -q "backend \"s3\"" terraform/backend.tf
grep -q "endpoints" terraform/backend.hcl.example
grep -q "https://s3.twcstorage.ru" terraform/backend.hcl.example
grep -q "skip_credentials_validation" terraform/backend.hcl.example
grep -q "skip_requesting_account_id" terraform/backend.hcl.example
grep -q "terraform.tfstate" .gitignore
grep -q "backend.hcl" .gitignore
grep -q "cloud_init = templatefile" terraform/main.tf
grep -q "site_html_b64" terraform/main.tf
grep -q "certbot_email = var.certbot_email" terraform/main.tf
grep -q "expected_ipv4 = twc_floating_ip.public_ipv4.ip" terraform/main.tf
grep -q "file(pathexpand(var.ssh_public_key_path))" terraform/main.tf
grep -q "twc_server" terraform/main.tf
grep -q "resource \"twc_floating_ip\" \"public_ipv4\"" terraform/main.tf
grep -q "availability_zone = var.availability_zone" terraform/main.tf
grep -q "floating_ip_id    = twc_floating_ip.public_ipv4.id" terraform/main.tf
grep -q "twc_floating_ip.public_ipv4.ip" terraform/locals.tf
grep -q "local.public_ipv4" terraform/outputs.tf
grep -q "public_ipv4 =" terraform/locals.tf
grep -q "try(twc_server.this.main_ipv4, null)" terraform/locals.tf
grep -q "IP address is not available yet" terraform/outputs.tf
grep -q "default     = 15360" terraform/variables.tf
grep -q "default     = \"msk-1\"" terraform/variables.tf
grep -q "var.disk_mb >= 15360" terraform/variables.tf
grep -q "var.disk_mb <= 2048000" terraform/variables.tf
grep -q "var.disk_mb % 5120 == 0" terraform/variables.tf
grep -q "packages:" terraform/cloud-init.yaml.tftpl
grep -q "  - nginx" terraform/cloud-init.yaml.tftpl
grep -q "  - certbot" terraform/cloud-init.yaml.tftpl
grep -q "  - python3-certbot-nginx" terraform/cloud-init.yaml.tftpl
grep -q "certbot --nginx" terraform/cloud-init.yaml.tftpl
grep -q "certbot_exit=0" terraform/cloud-init.yaml.tftpl
grep -q "expected_ipv4" terraform/cloud-init.yaml.tftpl
grep -q "getent ahostsv4" terraform/cloud-init.yaml.tftpl
grep -q "seq 1 30" terraform/cloud-init.yaml.tftpl
grep -q "sleep 10" terraform/cloud-init.yaml.tftpl
grep -q "onepager.conf" terraform/cloud-init.yaml.tftpl
if grep -q "onepager-http.conf" terraform/cloud-init.yaml.tftpl; then
  echo "cloud-init should use one nginx site config, not onepager-http.conf" >&2
  exit 1
fi
if grep -q "onepager-https.conf" terraform/cloud-init.yaml.tftpl; then
  echo "cloud-init should use one nginx site config, not onepager-https.conf" >&2
  exit 1
fi
grep -q -- "--redirect" terraform/cloud-init.yaml.tftpl
grep -q "gzip_types text/css text/plain application/javascript application/json image/svg+xml;" terraform/cloud-init.yaml.tftpl
grep -q "gzip_static on;" terraform/cloud-init.yaml.tftpl
grep -q "gzip -9 -kf /var/www/onepager/index.html" terraform/cloud-init.yaml.tftpl
grep -q "/etc/nginx/conf.d/onepager-gzip.conf" terraform/cloud-init.yaml.tftpl
grep -q "Strict-Transport-Security" terraform/cloud-init.yaml.tftpl
grep -q "X-Content-Type-Options" terraform/cloud-init.yaml.tftpl
grep -q "Referrer-Policy" terraform/cloud-init.yaml.tftpl
grep -q "public, max-age=3600" terraform/cloud-init.yaml.tftpl
grep -q "/var/www/onepager/index.html" terraform/cloud-init.yaml.tftpl
grep -q "certbot_email" terraform/variables.tf
grep -q "TWC_TOKEN" terraform/README.md
grep -q "sh tests/verify.sh" scripts/publish.sh
grep -q "scp" scripts/publish.sh
grep -q "gzip -9 -kf /var/www/onepager/index.html" scripts/publish.sh
grep -q "curl -fsSI" scripts/publish.sh
grep -q "SERVER_HOST" scripts/publish.sh
grep -q "scripts/publish.sh" terraform/README.md

if grep -R "token =" terraform; then
  echo "do not hardcode Timeweb token in terraform files" >&2
  exit 1
fi
