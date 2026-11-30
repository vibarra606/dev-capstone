# Fake_Website (Fake Update Lure Prototype)

This directory contains the standalone fake system update webpage and container configuration developed for the `dev-capstone` project (CIS 3353), resolving Issue #65.

## Contents

* **`Dockerfile`** – Containerizes the static fake update webpage for standalone testing and deployment.
* **`Index.html`** – The fake system update HTML lure designed to simulate a social engineering prompt.

## Active Lab Implementation

For the finalized Flask-based ClickFix lure (`templates/lure.html`), clipboard-hijacking script, and automated event logging (`LURE_VIEWED` and `PAYLOAD_EXECUTED`) integrated into the 6-container `docker-compose.yml` environment, see the **`attack-environment/`** directory.