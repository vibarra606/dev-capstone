# ClickFix Attack (Early Prototype)

This directory contains the initial **Milestone 2** prototype for the ClickFix social engineering web server, built during the early setup phase of the `dev-capstone` project (CIS 3353).

## Contents
* **`Dockerfile`** – Builds a lightweight `nginx:alpine` web server image, copies `index.html` into `/usr/share/nginx/html/index.html`, and exposes port `80`.
* **`index.html`** – Early placeholder HTML page ("Fake Google Meet and Windows Update") used to test container builds and Git workflows before the interactive ClickFix lure was developed.

## Active Lab Implementation
For the finalized, interactive ClickFix lure, clipboard-hijacking script, and event logging (`LURE_VIEWED` and `PAYLOAD_EXECUTED`) used in the 6-container `docker-compose.yml` lab, see the **`attack-environment/`** directory.