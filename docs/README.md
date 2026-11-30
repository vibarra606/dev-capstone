# Documentation & Evidence Assets (`docs`)

This directory stores the project's technical documentation and screenshot evidence embedded across the **dev-capstone** GitHub Wiki (`Setup & Runbook`, `Docker Setup Evidence`, `Undefended Attack Narrative`, and `Final Report`).

## Documentation
* **`least-privilege.md`** – Explains the non-root `employee` account implementation on `business-box`, permission test results, and the security benefits and limitations of least privilege against ClickFix-style compromises.

## Screenshot Evidence

### Environment Setup & Connectivity
* **`docker-installed.png`** – Host Docker Engine and Docker Compose version verification.
* **`startup-health.png`** – `demo.ps1` starting the isolated lab network and verifying container health via `docker compose ps`.
* **`connectivity.png` / `connectivity-proof.png`** – TCP connectivity test confirming `business-container` can reach `attack-box:5000`.

### Undefended ClickFix Attack Chain (Milestone 2)
* **`Critical-Update.png`** – Fake *"Critical Update Required"* ClickFix lure page hosted by `attack-box`.
* **`undefended-copy.png`** – Clipboard payload (`curl http://attack-box:5000/executed`) copied by clicking **Update Now**.
* **`undefended-executed.png`** – Successful callback response (`ruh ro raggy`) from `http://localhost/executed`.
* **`undefended-logs.png`** – Recorded `LURE_VIEWED` and `PAYLOAD_EXECUTED` entries in `/shared-logs/attack.log`.

### Defensive Controls & Verification (Milestone 4)
* **`non-root-user.png`** – `whoami` and `id` output confirming `business-container` runs as `employee` (`uid=1000`).
* **`standard-user-restriction.png`** – `Permission denied` when `employee` attempts to read `/etc/shadow`.
* **`blocked-action.png`** – `Permission denied` when `employee` attempts to write to `/root`.
* **`allowed-action.png`** – Confirmed normal file creation inside `/home/employee`.
* **`dns-spf-dmarc-proof.png`** – Live `dig` query verifying DMARC/SPF TXT records on `dns-container`.
* **`dkim-dns-proof.png`** – Live `dig` query verifying the `mail._domainkey.sanitationcompany.local` DKIM public key record.
* **`mailbox-test-email-proof.png`** – Proof of `mailbox-container` receiving a test email in `/mailbox-data/inbox.eml`.
* **`dkim-before-after-proof.png`** – Comparison of unsigned vs. DKIM-signed (`rsa-sha256`) email headers in `/mailbox-data/inbox.eml`.
* **`demo-defense-check.png`** – Automated `demo.ps1` verification output for SPF, DKIM, DMARC, and non-root `business-box` execution.
```[cite: 60]
