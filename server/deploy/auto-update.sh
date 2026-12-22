#!/usr/bin/env bash
# Запускается на хосте. Контейнеру не нужен доступ к Docker.
set -euo pipefail
cd "$(dirname "$0")"
if [[ ${1:-} == --enable ]]; then
  [[ $PWD =~ ^/[a-zA-Z0-9._/-]+$ && -d /run/systemd/system ]] || exit 1
  cat >/etc/systemd/system/coda-update.service <<EOF
[Unit]
Description=Apply the server version requested by Coda
After=docker.service
[Service]
Type=oneshot
WorkingDirectory=$PWD
ExecStart=/bin/bash $PWD/auto-update.sh
TimeoutStartSec=15min
EOF
  cat >/etc/systemd/system/coda-update.timer <<'EOF'
[Unit]
Description=Check for a pending Coda update
[Timer]
OnBootSec=45s
OnUnitInactiveSec=60s
AccuracySec=5s
[Install]
WantedBy=timers.target
EOF
  systemctl daemon-reload
  systemctl enable --now coda-update.timer
  exit 0
fi

exec 9>.update.lock
flock -n 9 || exit 0
info() {
  docker compose exec -T api python -c '
import json, os, urllib.request as u
req = u.Request("http://127.0.0.1:8081/api/info", headers={"Authorization": "Bearer " + os.environ["HUB_TOKEN"]})
with u.urlopen(req, timeout=5) as r:
    d = json.load(r)
print(d["version"], d.get("update_ready") or "-")'
}
read -r running target < <(info)
[[ $target != - ]] || exit 0
valid='^(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})$'
[[ $running =~ $valid && $target =~ $valid && $target != "$running" ]] || exit 1
[[ $(printf '%s\n' "$running" "$target" | sort -V | tail -1) == "$target" ]] || exit 1

image="ghcr.io/aut0iq/music-hub-api:$target"
old=$(docker inspect --format '{{.Image}}' "$(docker compose ps -q api)")
docker pull "$image"
# За время скачивания могли появиться новые задания.
[[ $(info) == "$running $target" ]] || exit 0
docker tag "$old" coda-api:rollback
switch_api() {
  HUB_API_IMAGE="$1" docker compose up -d --no-deps --no-build --pull never --wait --wait-timeout 120 api
}
if switch_api "$image" && [[ $(info) == "$target "* ]]; then
  sed -i "s|^HUB_API_IMAGE=.*|HUB_API_IMAGE=$image|" .env
  printf '%s\n' "$target" > VERSION
else
  echo "Coda $target failed health/version checks, restoring $running" >&2
  switch_api coda-api:rollback
  exit 1
fi
