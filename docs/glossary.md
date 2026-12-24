# Developer glossary

Plain-language explanations of the commands used in [server-access.md](server-access.md).

| Term or command | Meaning |
| --- | --- |
| **Tailscale** | Private network that lets the Mac reach `ani-srv` without exposing SSH or PostgreSQL publicly. |
| `ssh user@host` | Opens a remote shell on the server. |
| `ssh -N -L local:port:remote:port user@host` | Opens SSH port forwarding without a shell. Local connections are carried through SSH to a service reachable from the server. |
| `127.0.0.1` / `localhost` | The loopback address of the machine interpreting it. In the tunnel command, the left side is the Mac; the destination side is the server. |
| `15432 → 5432` | Mac port 15432 forwards to PostgreSQL port 5432 on the server. The app on the Mac must use 15432. |
| `12400 → 2399` | Mac port 12400 forwards to MiniS3 port 2399 on the server. |
| `scp` | Securely copies files over SSH. Used by deployment scripts to transfer app artifacts. |
| `sudo` | Runs one command with administrator privileges. It may prompt for the Linux account password. |
| `systemctl start/stop/restart/status` | Starts, stops, restarts, or reports the state of a systemd service. |
| `systemctl reload nginx` | Asks Nginx to reload configuration without a full service restart. |
| `nginx -t` | Checks Nginx configuration syntax before loading it. |
| `journalctl -u SERVICE` | Reads systemd logs for a service. Add `-f` to follow new log lines or `-n 100` for the latest 100. |
| `curl -fsS URL` | Makes an HTTP request; fails on HTTP errors and prints the response. Useful for health checks. |
| `psql` | PostgreSQL command-line client. `\dt` lists tables; `\q` exits. |
| `deploy/ubuntu/deploy.sh` | Builds and installs the backend JAR and env file, then restarts the backend service. |
| `deploy/ubuntu/deploy-frontend.sh` | Builds the frontend with `VITE_API_URL`, copies static assets, and reloads Nginx. |
| `VITE_API_URL` | Frontend build-time setting for the API base URL. Local Vite uses `http://localhost:8080`; production uses `https://app.nullcanvas.blog`. |
| **systemd service** | A named process managed by Ubuntu. NullCanvas backend is `nullcanvas`; frontend/reverse proxy is `nginx`; database is `postgresql`. |
| **Nginx reverse proxy** | Serves frontend files and forwards selected paths, such as `/blog/` and `/auth/`, to Spring Boot. |
| **Environment file** | Private `KEY=value` configuration loaded by a process. The server copy is `/etc/nullcanvas/nullcanvas.env`; never commit it. |
| **Health endpoint** | `/actuator/health` reports whether the backend and its checked dependencies are available. |
