# Mailbox Environment (`mailbox-box`)

This directory contains the simulated corporate SMTP mail server (`mailbox-container`) on `isolated_lab_net`. It receives internal email messages and demonstrates end-to-end DKIM signing for `sanitationcompany.local`.

## Contents
* **`Dockerfile`** – Builds from `python:3.11-slim`, sets `/app` as the working directory, installs Python dependencies from `requirements.txt`, copies the application files, and runs `python mailserver.py`.
* **`mailserver.py`** – Asynchronous SMTP server built with `aiosmtpd` listening on `0.0.0.0:25`. Appends every received message and its headers to `/mailbox-data/inbox.eml` (persisted via the `mailbox-data` Docker volume).
* **`send_test_email.py`** – Sends a DKIM-signed test email from `employee@sanitationcompany.local` to `boss@sanitationcompany.local` over `localhost:25`, signing the message with `dkimpy` using selector `mail` and `dkim-private.pem`.
* **`dkim-private.pem`** – RSA private key used to generate the `DKIM-Signature` header (`rsa-sha256`), paired with the public key published in `dns-environment/zones/db.sanitationcompany.local`. *(Lab use only.)*
* **`requirements.txt`** – Python dependencies (`aiosmtpd`, `dkimpy`, `cryptography`).

## Verification
Send a DKIM-signed test email and inspect the stored message in `/mailbox-data/inbox.eml`:
```powershell
docker exec mailbox-container python send_test_email.py
docker exec mailbox-container cat /mailbox-data/inbox.eml
