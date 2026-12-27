#!/usr/bin/env bash
set -euo pipefail

JAR_PATH="${1:?usage: setup.sh /path/to/nullcanvas.jar /path/to/nullcanvas.env}"
ENV_SOURCE="${2:?usage: setup.sh /path/to/nullcanvas.jar /path/to/nullcanvas.env}"
[[ $EUID -eq 0 ]] || { echo 'run with sudo' >&2; exit 1; }
[[ -f "$JAR_PATH" && -f "$ENV_SOURCE" ]] || { echo 'jar or env file is missing' >&2; exit 1; }

DB_PASSWORD="$(sed -n 's/^DB_PASSWORD=//p' "$ENV_SOURCE" | head -1)"
[[ -n "$DB_PASSWORD" && "$DB_PASSWORD" != REPLACE_* ]] || { echo 'DB_PASSWORD must be set in the env file' >&2; exit 1; }

if ! command -v java >/dev/null || ! java -version 2>&1 | grep -q '21'; then
    apt-get update -qq
    apt-get install -y -qq openjdk-21-jre-headless
fi
command -v psql >/dev/null || { echo 'PostgreSQL is required; install it or use the existing MiniS3 PostgreSQL service' >&2; exit 1; }
systemctl enable --now postgresql

id nullcanvas >/dev/null 2>&1 || useradd --system --home-dir /var/lib/nullcanvas --shell /usr/sbin/nologin nullcanvas
install -d -o root -g root -m 755 /opt/nullcanvas
install -d -o root -g nullcanvas -m 750 /etc/nullcanvas
install -d -o nullcanvas -g nullcanvas -m 750 /var/lib/nullcanvas
install -d -o nullcanvas -g nullcanvas -m 750 /var/lib/nullcanvas/logs
install -o root -g nullcanvas -m 640 "$ENV_SOURCE" /etc/nullcanvas/nullcanvas.env
install -o root -g root -m 644 "$JAR_PATH" /opt/nullcanvas/nullcanvas-blogapp.jar

sudo -u postgres psql -q -v ON_ERROR_STOP=1 -v role_password="$DB_PASSWORD" <<'SQL'
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'nullcanvas') THEN
        CREATE ROLE nullcanvas LOGIN;
    END IF;
END
$$;
ALTER ROLE nullcanvas WITH LOGIN PASSWORD :'role_password';
SQL
if ! sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname = 'nullcanvas'" | grep -q 1; then
    sudo -u postgres createdb -O nullcanvas nullcanvas
fi

install -o root -g root -m 644 "$(dirname "$0")/nullcanvas.service" /etc/systemd/system/nullcanvas.service
systemctl daemon-reload
systemctl enable --now nullcanvas
systemctl restart nullcanvas

for _ in $(seq 1 45); do
    if curl -fsS http://127.0.0.1:8080/actuator/health >/dev/null; then
        echo 'NullCanvas is healthy at http://127.0.0.1:8080'
        exit 0
    fi
    sleep 2
done
echo 'NullCanvas did not become healthy; inspect: journalctl -u nullcanvas -n 100' >&2
exit 1
