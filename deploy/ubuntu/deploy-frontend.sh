#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?usage: deploy-frontend.sh user@tailscale-host https://temporary-host /path/to/frontend-repo}"
PUBLIC_URL="${2:?usage: deploy-frontend.sh user@tailscale-host https://temporary-host /path/to/frontend-repo}"
FRONTEND_DIR="${3:?usage: deploy-frontend.sh user@tailscale-host https://temporary-host /path/to/frontend-repo}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

[[ -f "$FRONTEND_DIR/package.json" ]] || { echo "frontend package.json not found: $FRONTEND_DIR" >&2; exit 1; }
[[ "$PUBLIC_URL" == https://* ]] || { echo 'PUBLIC_URL must start with https://' >&2; exit 1; }

cd "$FRONTEND_DIR"
npm ci
VITE_API_URL="$PUBLIC_URL" npm run build

ssh "$HOST" 'mkdir -p /tmp/nullcanvas-frontend'
scp -q -r "$FRONTEND_DIR/dist/." "$HOST:/tmp/nullcanvas-frontend/"
scp -q "$ROOT/deploy/ubuntu/nginx-nullcanvas.conf" "$HOST:/tmp/nullcanvas-frontend/nginx-nullcanvas.conf"
ssh -t "$HOST" 'sudo apt-get update -qq && sudo apt-get install -y -qq nginx && sudo install -d -o root -g root -m 755 /var/www/nullcanvas && sudo find /var/www/nullcanvas -mindepth 1 -delete && sudo cp -a /tmp/nullcanvas-frontend/. /var/www/nullcanvas/ && sudo install -o root -g root -m 644 /tmp/nullcanvas-frontend/nginx-nullcanvas.conf /etc/nginx/sites-available/nullcanvas && sudo ln -sfn /etc/nginx/sites-available/nullcanvas /etc/nginx/sites-enabled/nullcanvas && sudo nginx -t && sudo systemctl enable --now nginx && sudo systemctl reload nginx && rm -rf /tmp/nullcanvas-frontend'
