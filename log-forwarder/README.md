# Log Forwarder (`log-forwarder`)

This directory contains the lightweight syslog sidecar container (`log-forwarder-container`) on `isolated_lab_net`. It bridges the attack environment and the SIEM by streaming new entries from `attack-box` to Wazuh Manager (`wazuh.manager`) without modifying the attack application.

## Contents
* **`Dockerfile`** – Builds from `debian:bookworm-slim`, installs `util-linux` (for `logger`) and `coreutils` (for `tail`), copies `forward.sh` to `/forward.sh`, marks it executable, and runs it on startup.
* **`forward.sh`** – Waits for `/shared-logs/attack.log` to be created, continuously follows new lines using `tail -n 0 -F`, and forwards each entry to `wazuh.manager` over UDP port `514` (`logger -n wazuh.manager -P 514 -d -t attack-container`).

## Architecture Role
* **Read-Only Volume Mount:** Mounts the `shared-logs` Docker volume as read-only (`shared-logs:/shared-logs:ro`) so the forwarder can stream logs without altering the original file.
* **Resilience:** Configured with `restart: unless-stopped` and `depends_on` (`attack-box`, `defense-box`) in `docker-compose.yml`.

## Verification
Check the forwarder's live output to confirm entries are being shipped to Wazuh:
```powershell
docker logs log-forwarder-container
