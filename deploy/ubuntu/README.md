# Ubuntu deployment

This deploys NullCanvas beside the existing MiniS3 service. It uses a separate
`nullcanvas` Linux account and PostgreSQL database; it does not replace or edit
MiniS3's jar, service, database, environment file, or object directory.

## Prepare the env file

Copy `nullcanvas.env.example` to a private local path outside the repository and
fill its values. `MINIS3_API_KEY` must be an API key scoped to the
`nullcanvas-assets` MiniS3 bucket with READ and WRITE scopes. `FRONTEND_URL` and
`PUBLIC_API_URL` should use a temporary HTTPS hostname routed by Cloudflare
Tunnel to `http://127.0.0.1:8081`.

## Deploy over Tailscale SSH

```bash
deploy/ubuntu/deploy.sh anirudh@100.104.194.114 /private/path/nullcanvas.env
```

The script builds the boot jar locally, copies the jar and env file over SSH,
creates the PostgreSQL role/database if absent, and installs/restarts
`nullcanvas.service`. It does not change Cloudflare DNS or tunnel configuration.

## Deploy frontend and Nginx

After adding a temporary Cloudflare Tunnel public hostname to
`http://127.0.0.1:8081`, deploy the sibling frontend repository:

```bash
deploy/ubuntu/deploy-frontend.sh anirudh@100.104.194.114 \
  https://blog-selfhost.nullcanvas.blog \
  /Users/you/IdeaProjects/projects/nullcanvas-fe/nullcanvas-ui
```

Nginx serves the frontend and proxies auth, OAuth, blog, resource, and health
paths to Spring Boot on port 8080. This leaves MiniS3's tunnel and service
untouched.

Useful server checks:

```bash
sudo systemctl status nullcanvas
sudo journalctl -u nullcanvas -n 100 --no-pager
curl -fsS http://127.0.0.1:8080/actuator/health
```

## Copy data from Neon and R2

Export from Neon using PostgreSQL client 18.x and the direct Neon host:

```bash
pg_dump --format=custom --no-owner --no-acl --file=/tmp/nullcanvas.dump \
  "host=$NEON_DIRECT_HOST dbname=$NEON_DB user=$NEON_USERNAME sslmode=require"
scp /tmp/nullcanvas.dump anirudh@100.104.194.114:/tmp/nullcanvas.dump
ssh -t anirudh@100.104.194.114 \
  'sudo systemctl stop nullcanvas; sudo -u postgres pg_restore --clean --if-exists --no-owner --role=nullcanvas --dbname=nullcanvas /tmp/nullcanvas.dump && sudo systemctl start nullcanvas && rm /tmp/nullcanvas.dump'
```

Set `PGPASSWORD` privately before running `pg_dump`; do not put the password in
the command line or commit it. The restore command stops the app while replacing
the schema and data, then starts it again.

Copy the existing R2 objects into the MiniS3 `nullcanvas-assets` bucket:

```bash
rclone copy r2:nullcanvas-assets ./r2-export -P
```

Use an SSH tunnel for the upload so the scripted requests bypass Cloudflare's
bot checks on the public hostname. Keep this running in one terminal:

```bash
ssh -N -o ExitOnForwardFailure=yes \
  -L 127.0.0.1:12400:127.0.0.1:2399 anirudh@100.104.194.114
```

In another terminal, set `MINIS3_API_KEY` privately, then run:

```bash
export MINIS3_ENDPOINT=http://127.0.0.1:12400/storage/minis3
export MINIS3_BUCKET_NAME=nullcanvas-assets
export OBJECT_DIR=./r2-export
python3 deploy/ubuntu/import-r2-objects.py
```

The script preserves every object key. After the frontend is reachable through
the temporary hostname, update the restored database's URLs from the R2 public
base to `PUBLIC_API_URL/v1/resources/public`. The SQL file updates both
`blogs.cover_image_url` and embedded URLs in `blogs.content` JSONB:

```bash
scp deploy/ubuntu/rewire-image-urls.sql anirudh@100.104.194.114:/tmp/rewire-image-urls.sql
ssh -t anirudh@100.104.194.114 \
  "sudo -u postgres psql -d nullcanvas -v r2_base='https://pub-your-r2-id.r2.dev' -v public_base='https://blog-selfhost.nullcanvas.blog' -f /tmp/rewire-image-urls.sql && rm /tmp/rewire-image-urls.sql"
```

Run this against the server's local database after copying objects. Verify
image requests return HTTP 200 before changing production DNS.

Keep existing production records until the self-hosted endpoint, authentication,
image reads, and uploads are verified.
