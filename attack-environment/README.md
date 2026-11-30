# Attack Environment (`attack-box`)

This directory contains the active Flask web application and ClickFix lure served by `attack-container` on `isolated_lab_net` (host port `80` mapped to container port `5000`).

## Contents
* **`Dockerfile`** – Builds from `python:3.11.4-slim`, installs dependencies from `requirements.txt`, and runs `python app.py`.
* **`app.py`** – Flask server exposing two routes and writing timestamped events to `/shared-logs/attack.log` (persisted via the `shared-logs` Docker volume):
  * **`/`** – Logs `LURE_VIEWED` and renders `templates/lure.html`.
  * **`/executed`** – Logs `PAYLOAD_EXECUTED` and returns `"ruh ro raggy"` as a harmless demonstration callback.
* **`requirements.txt`** – Python dependencies (`flask`).
* **`templates/lure.html`** – Interactive "Critical Update Required" ClickFix lure that copies `curl http://attack-box:5000/executed` to the clipboard and prompts the user to run it via `Win+R`.

## Verification
Launch the lure via `.\demonstration-controller\demo.ps1` (Option `[3]`) or inspect recorded events directly:
```powershell
docker exec attack-container cat /shared-logs/attack.log
