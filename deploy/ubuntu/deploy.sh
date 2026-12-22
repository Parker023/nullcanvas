#!/usr/bin/env bash
set -euo pipefail

HOST="${1:?usage: deploy.sh user@tailscale-host /path/to/nullcanvas.env}"
ENV_FILE="${2:?usage: deploy.sh user@tailscale-host /path/to/nullcanvas.env}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
[[ -f "$ENV_FILE" ]] || { echo "env file not found: $ENV_FILE" >&2; exit 1; }

"$ROOT/gradlew" -p "$ROOT" bootJar -q
JAR_PATH="$(find "$ROOT/build/libs" -maxdepth 1 -type f -name '*.jar' ! -name '*-plain.jar' | head -1)"
[[ -n "$JAR_PATH" ]] || { echo 'bootJar artifact not found' >&2; exit 1; }

ssh "$HOST" 'mkdir -p /tmp/nullcanvas-deploy'
scp -q "$JAR_PATH" "$ENV_FILE" "$ROOT/deploy/ubuntu/setup.sh" "$ROOT/deploy/ubuntu/nullcanvas.service" "$HOST:/tmp/nullcanvas-deploy/"
ssh -t "$HOST" 'sudo bash /tmp/nullcanvas-deploy/setup.sh /tmp/nullcanvas-deploy/'"$(basename "$JAR_PATH")"' /tmp/nullcanvas-deploy/'"$(basename "$ENV_FILE")"' && rm -rf /tmp/nullcanvas-deploy'
