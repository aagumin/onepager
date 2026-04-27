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
