# NullCanvas server access

Operational notes for the Ubuntu host `ani-srv`. Keep credentials in private
environment files; never add them to this repository.

## Connect from a Mac

Connect the Mac to Tailscale, then SSH to the host:

```bash
ssh anirudh@100.104.194.114
```

Run the commands below after logging in. Commands using `sudo` prompt for the
Linux account's sudo password. Exit the SSH session with `exit` or `Ctrl+D`.

## Deploy the backend

From the blogapp repository on the Mac, build and deploy the JAR and private env
file:

```bash
deploy/ubuntu/deploy.sh \
  anirudh@100.104.194.114 \
   ~/.config/nullcanvas/nullcanvas.env
```

The env file must contain the current production settings and stay outside Git.
The script builds the JAR locally, copies files over SSH, configures the
`nullcanvas` PostgreSQL role/database, installs the service unit, and restarts
the backend.

## Deploy the frontend

From the blogapp repository on the Mac:

```bash
deploy/ubuntu/deploy-frontend.sh \
  anirudh@100.104.194.114 \
  https://app.nullcanvas.blog \
  /Users/shanmukhaanirudhtalluri/IdeaProjects/projects/nullcanvas-fe/nullcanvas-ui
```

The script installs frontend dependencies, builds with `VITE_API_URL` set to
the API URL, copies the build to `/var/www/nullcanvas`, validates Nginx config,
and reloads Nginx. Nginx serves the frontend on `127.0.0.1:8081` and proxies API
paths to the backend on `127.0.0.1:8080`.

## Start, stop, and restart services

Run on the server. The backend and frontend can be controlled independently:

| Service | Start | Stop | Restart | Status |
| --- | --- | --- | --- | --- |
| Backend API | `sudo systemctl start nullcanvas` | `sudo systemctl stop nullcanvas` | `sudo systemctl restart nullcanvas` | `sudo systemctl status nullcanvas --no-pager` |
| Frontend / reverse proxy | `sudo systemctl start nginx` | `sudo systemctl stop nginx` | `sudo systemctl restart nginx` | `sudo systemctl status nginx --no-pager` |
| PostgreSQL | `sudo systemctl start postgresql` | `sudo systemctl stop postgresql` | `sudo systemctl restart postgresql` | `sudo systemctl status postgresql --no-pager` |

Stopping `nullcanvas` makes API-backed frontend features unavailable. Stopping
Nginx takes the website and same-host API proxy offline. Stopping PostgreSQL
disconnects database-backed services, including NullCanvas and possibly
MiniS3; avoid doing this during use. MiniS3 has its own `minis3` service and
`s3.nullcanvas.blog` tunnel route; these commands do not manage its deployment.

Before reloading Nginx after a config change, validate it:

```bash
sudo nginx -t
sudo systemctl reload nginx
```

## Check health and logs

Backend health, from the server:

```bash
curl -fsS http://127.0.0.1:8080/actuator/health
```

Public checks:

```bash
curl -fsS https://app.nullcanvas.blog/actuator/health
curl -I https://nullcanvas.blog/
```

Recent and live systemd logs:

```bash
sudo journalctl -u nullcanvas -n 100 --no-pager
sudo journalctl -u nullcanvas -f
sudo journalctl -u nginx -n 100 --no-pager
sudo journalctl -u postgresql -n 100 --no-pager
```

Nginx request/error logs are also available at:

```text
/var/log/nginx/access.log
/var/log/nginx/error.log
```

## PostgreSQL access

Open a local admin session on the server:

```bash
sudo -u postgres psql -d nullcanvas
```

Useful read-only psql commands:

```text
\dt
\conninfo
\q
```

## Local development through SSH

Keep this tunnel open in one Mac terminal while developing locally:

```bash
ssh -N \
  -L 127.0.0.1:15432:127.0.0.1:5432 \
  -L 127.0.0.1:12400:127.0.0.1:2399 \
  anirudh@100.104.194.114
```

The local backend uses `127.0.0.1:15432` for PostgreSQL and
`127.0.0.1:12400` for MiniS3. The actual server services remain on ports 5432
and 2399. Stop the tunnel with `Ctrl+C`.

Run the frontend locally from its repository with:

```bash
VITE_API_URL=http://localhost:8080 npm run dev
```

See [glossary.md](glossary.md) for explanations of these commands and terms.
