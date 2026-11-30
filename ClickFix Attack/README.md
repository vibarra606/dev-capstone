# ClickFix Attack (Early Prototype)

This directory contains an early Milestone 2 prototype of the fake Google Meet / Windows Update lure page served over Nginx.

## Contents
* **`Dockerfile`** – Lightweight `nginx:alpine` image that copies `index.html` into `/usr/share/nginx/html/index.html` and exposes port `80`.
* **`index.html`** – Initial placeholder HTML page used to test repository commits and basic container web hosting.

## Note
This folder is preserved as an early development prototype. The active ClickFix lure service used by `docker-compose.yml` (`attack-box`) lives in **`attack-environment/`**.
