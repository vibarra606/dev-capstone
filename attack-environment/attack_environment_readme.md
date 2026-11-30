# Attack Environment (`attack-box`)

This directory contains the active **ClickFix** social engineering web server (`attack-container`) for the `dev-capstone` lab (CIS 3353). It serves the interactive fake update lure and logs victim interactions to the `shared-logs` Docker volume for SIEM ingestion.

## Contents

* **`Dockerfile`** – Builds a `python:3.11.4-slim` container, installs Python dependencies from `requirements.txt`, and launches `app.py` on port `5000` (mapped to host port `80:5000` in `docker-compose.yml`).
* **`app.py`** – Lightweight Flask web server exposing two routes and writing timestamped events to `/shared-logs/attack.log`:
  * `GET /` – Logs `LURE_VIEWED: <remote_addr>` and renders `templates/lure.html`.
  * `GET /executed` – Logs `PAYLOAD_EXECUTED source=<remote_addr>` and returns a harmless confirmation response (`"ruh ro raggy"`).
* **`templates/lure.html`** – The interactive ClickFix webpage featuring a 3-second loading screen, a fake *"Critical Update Required"* modal, and client-side JavaScript that copies `curl http://attack-box:5000/executed` to the clipboard with `Win + R` execution instructions.
* **`requirements.txt`** – Specifies the `flask` dependency.

## Integration with the Lab

* **Network:** Runs on `isolated_lab_net` and is reachable from the host at `http://localhost:80` and from internal containers at `http://attack-box:5000`.
* **SIEM Logging:** Events written to `/shared-logs/attack.log` are tailed by `log-forwarder-container` (read-only) and forwarded via UDP syslog (port `514`) to `defense-container` (Wazuh Manager), where `PAYLOAD_EXECUTED` triggers custom **Rule `100100` (Level 10)**.