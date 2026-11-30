# Business Box (`business-container`)

This directory contains the simulated corporate employee workstation (`business-container`) for the `dev-capstone` lab (CIS 3353). It demonstrates the principle of **least privilege** by running as a restricted, non-root user account (`employee`).

## Contents

* **`Dockerfile`** – Builds a lightweight `alpine:latest` container, creates a dedicated non-root user (`adduser -D employee`), switches execution context to `USER employee`, and keeps the container running (`tail -f /dev/null`) for interactive testing.

## Security Role & Verification

* **Least-Privilege Enforcement:** Running as `employee` (`uid=1000`, `gid=1000`) blocks unauthorized access to protected system paths such as `/root` and `/etc/shadow`, while still allowing normal user operations inside `/home/employee`.
* **ClickFix Demonstration Context:** Demonstrates both the **benefits** of least privilege (containing blast radius by preventing root-level system modifications) and its **limitations** (standard user-initiated callbacks to `attack-box:5000` still succeed without additional network or SIEM controls).
* **Automated Verification:** Checked via option `[5]` in `demonstration-controller/demo.ps1` (`id`, `/root` access, and `/etc/shadow` write permissions).