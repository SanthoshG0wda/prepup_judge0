# Edvolve Judge0 Service

This folder is a standalone Judge0 service for Edvolve programming-code execution.
Copy this whole folder to a VPS and run it separately from the Edvolve frontend/backend.

```text
Edvolve frontend -> Edvolve backend -> Judge0 service
```

The browser should never call Judge0 directly. Edvolve backend sends submissions to Judge0 and hides hidden test cases from students.

## Requirements

- Linux VPS
- Docker
- Docker Compose (`docker-compose` v1 or `docker compose` v2)
- `sudo` access
- Recommended: 2+ vCPU, 4GB+ RAM

Judge0 uses privileged containers for sandboxing. This service will not work on platforms that block privileged Docker containers.

## First-Time Setup

```bash
cd judge0-service
chmod +x scripts/*.sh
./scripts/generate-secrets.sh
```

The script creates:

- `judge0.conf`
- `.env`
- a Judge0 API token you must copy into the Edvolve backend

## Start

```bash
sudo ./scripts/start.sh
```

Check Judge0:

```bash
./scripts/healthcheck.sh
```

Expected output includes Judge0 version metadata.

## Docker Image

The Judge0 app container is built from `Dockerfile`, which wraps the official Judge0 image:

```bash
sudo docker build \
  --build-arg JUDGE0_VERSION=1.13.1 \
  -t edvolve-judge0:1.13.1 .
```

You normally do not need to run that command manually because `docker-compose.yml` builds the image for the `server` and `workers` services.

## Connect Edvolve Backend

On the Edvolve backend host, set:

```env
CODE_RUNNER_PROVIDER=judge0
JUDGE0_BASE_URL=http://YOUR_JUDGE0_HOST:2358
JUDGE0_API_KEY=PASTE_AUTHN_TOKEN_FROM_judge0.conf
JUDGE0_AUTH_HEADER=X-Auth-Token
JUDGE0_REQUEST_TIMEOUT_MS=30000
JUDGE0_REQUEST_RETRIES=2
JUDGE0_CONCURRENCY=2
JUDGE0_POLL_INTERVAL_MS=1000
JUDGE0_POLL_ATTEMPTS=30
```

If Edvolve backend and Judge0 run on the same VPS, keep `JUDGE0_BIND_ADDRESS=127.0.0.1` in `.env` and use:

```env
JUDGE0_BASE_URL=http://localhost:2358
```

If they run on different hosts, expose Judge0 carefully:

- set `JUDGE0_BIND_ADDRESS=0.0.0.0`
- allow port `2358` only from the Edvolve backend IP
- keep `AUTHN_TOKEN` enabled

## Verify From Edvolve

Public health:

```bash
curl http://localhost:8000/api/health
```

Admin-only deep runner check:

```bash
curl -H "Authorization: Bearer YOUR_ADMIN_TOKEN" \
  "http://localhost:8000/api/health/runner?deep=1"
```

The deep response should include:

```json
{
  "code_runner": {
    "provider": "judge0",
    "healthy": true,
    "execution_healthy": true,
    "execution_status": "Accepted"
  }
}
```

## Stop

```bash
sudo ./scripts/stop.sh
```

## Linux Cgroup Fix

If `/about` works but code execution returns an error like:

```text
No such file or directory @ rb_sysopen - /box/script.py
```

enable legacy cgroup support on the VPS:

```bash
sudo sed -i 's/GRUB_CMDLINE_LINUX="/GRUB_CMDLINE_LINUX="SYSTEMD_CGROUP_ENABLE_LEGACY_FORCE=1 systemd.unified_cgroup_hierarchy=0 /' /etc/default/grub
sudo update-grub
sudo reboot
```

After reboot:

```bash
cd judge0-service
sudo ./scripts/start.sh
```

## Files

- `docker-compose.yml`: Judge0 server, workers, Redis, Postgres
- `Dockerfile`: Edvolve-pinned Judge0 app image
- `judge0.conf.example`: sanitized Judge0 config template
- `.env.example`: Docker Compose bind-address setting
- `scripts/generate-secrets.sh`: creates secure local config files
- `scripts/start.sh`: starts Redis/Postgres first, then Judge0
- `scripts/stop.sh`: stops the service
- `scripts/healthcheck.sh`: checks the Judge0 API
# edvolve_judge0
