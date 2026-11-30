
# Sanitation Company
## ClickFix and Defensive Security Demonstration

**Presentation Guide**

This document is a presentation reference for demonstrating the Sanitation Company cybersecurity lab. It explains the demonstration sequence, the purpose of each component, expected results, and the evidence collected.

---

## 1. Project Overview

This project demonstrates a simulated ClickFix-style security scenario in an isolated Docker environment and shows how defensive monitoring can identify a suspicious event.

The demonstration follows this sequence:

1. A user visits the local demonstration website.
2. The attack-box server records the website visit.
3. A harmless simulated event is requested.
4. The event is written to the attack log.
5. The log-forwarder sends the event to Wazuh.
6. Wazuh identifies the event using a custom detection rule.
7. Additional security checks demonstrate email authentication records and employee permissions.

**Important:** This is a controlled educational simulation. The `/executed` endpoint records a harmless event marker. It does not execute a real malicious payload.

---

## 2. Lab Components

| Component | Purpose |
|---|---|
| Attack Box | Hosts the local demonstration website and records events. |
| Business Box | Represents an employee workstation. |
| DNS Box | Provides the lab's DNS records, including email authentication records. |
| Mailbox Box | Provides the demonstration email environment. |
| Defense Box | Runs Wazuh Manager and processes security events. |
| Log Forwarder | Monitors attack logs and forwards new entries to Wazuh. |

The environment contains six Docker containers connected through an isolated lab network.

---

## 3. Starting the Demonstration

### Before presenting

1. Start Docker Desktop.
2. Wait until the Docker engine is running.
3. Open PowerShell.
4. Navigate to the project directory:

```powershell
cd C:\Users\emmaf\dev-capstone
```

5. Allow the controller script to run in the current PowerShell session:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

6. Launch the demonstration controller:

```powershell
.\demonstration-controller\demo.ps1
```

The controller presents the demonstration menu.

### Important

If the containers are already running, do not select option 1 unnecessarily.

Do not select option 7 until the demonstration is finished. Option 7 stops the environment.

---

## 4. Demonstration Menu

| Option | Function |
|---|---|
| 1 | Start the demonstration environment |
| 2 | Check container status and health |
| 3 | Open the ClickFix demonstration website |
| 4 | Generate a harmless event and show Wazuh detection |
| 5 | Verify email authentication and employee permissions |
| 6 | Collect demonstration evidence |
| 7 | Stop the demonstration environment |
| 0 | Exit the controller |

---

## 5. Recommended Presentation Sequence

### Step 1: Check Container Status

Select option **2**.

Expected result:

All six containers should show an `Up` status:

- attack-container
- business-container
- dns-container
- mailbox-container
- defense-container
- log-forwarder-container

This confirms that the demonstration environment is running.

### Step 2: Open the Demonstration Website

Select option **3**.

The local website should open in a browser.

The attack-box Flask application records a `LURE_VIEWED` event when the page is accessed.

This demonstrates the attack-side logging stage.

### Step 3: Generate the Harmless Demonstration Event

Select option **4**.

The controller sends a request to the local `/executed` endpoint.

The endpoint records the event:

`PAYLOAD_EXECUTED`

The event is forwarded to Wazuh for analysis.

### Step 4: Show Wazuh Detection

The controller checks whether Wazuh generated a new alert.

Expected successful output:

- Rule ID: `100100`
- Severity: Level 10
- Event: `PAYLOAD_EXECUTED`
- Result: SUCCESS

The custom Wazuh rule description is:

`ClickFix lab demonstration: /executed endpoint was requested`

This demonstrates that the defensive monitoring system received and identified the simulated event.

### Step 5: Verify Additional Security Controls

Select option **5**.

The controller checks two areas.

**Email Authentication**

- SPF
- DKIM
- DMARC

These checks confirm that the expected DNS authentication records are present.

**Employee Permissions**

The employee account is checked to verify:

- The account is not running as root.
- Access to the root home directory is restricted.
- The employee cannot write to `/etc/shadow`.

Expected results are displayed as `[FOUND]` and `[PASS]`.

### Step 6: Collect Demonstration Evidence

Select option **6**.

The controller collects demonstration information, including relevant container status and logs.

The evidence is saved in a timestamped folder under:

`demonstration-controller/`

For example:

`demonstration-controller/evidence-20261130-014447/`

The timestamped folder name will differ each time evidence is collected.

### Step 7: Exit

Select option **0** to exit the controller.

When the demonstration is completely finished, option **7** can be used to stop the environment.

---

## 6. Important Evidence for the Presentation

The following screenshots are recommended for the PowerPoint presentation.

| Evidence | What It Demonstrates |
|---|---|
| Attack-box server log | Website visits and harmless simulated event requests. |
| Wazuh detection output | Successful detection through custom Rule 100100. |
| Container status | All six lab containers running. |
| Email authentication results | SPF, DKIM, and DMARC records found. |
| Employee permission results | Restricted employee privileges. |
| Evidence collection output | Successful creation of the evidence folder. |

### Attack-Box Log

The attack log is located inside the attack container at:

`/shared-logs/attack.log`

To display relevant entries:

```powershell
docker exec attack-container sh -c "grep -E 'LURE_VIEWED|PAYLOAD_EXECUTED' /shared-logs/attack.log | tail -n 12"
```

### Wazuh Alert

To display matching alerts:

```powershell
docker exec defense-container sh -c "grep -n -B 5 -A 8 '100100' /var/ossec/logs/alerts/alerts.log | tail -n 30"
```

Look for Rule `100100` and Level `10`.

---

## 7. Known Configuration Notes

The current demonstration uses Wazuh Manager without a separately deployed Wazuh Indexer or Dashboard.

As a result, Filebeat may display connection warnings involving:

`wazuh.indexer`

These warnings relate to the unavailable Indexer service. They do not mean that the Wazuh Manager's detection engine has failed.

The custom detection rule has been verified to generate Level 10 alerts.

The email authentication checks verify that the expected DNS TXT records exist. They do not independently prove that every email passes SPF, DKIM, and DMARC validation.

---

## 8. Troubleshooting Reference

### Controller script will not run

Run:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Then launch the controller again.

### Containers are not running

Check:

```powershell
docker compose ps
```

If the environment needs to be started, use controller option 1.

### Wazuh detection does not appear

1. Confirm that the defense container is running.
2. Confirm that the log-forwarder container is running.
3. Check the attack log.
4. Run controller option 4 again.
5. Check whether a new Rule 100100 alert appears.

Do not repeatedly rebuild containers during the presentation.

### Website does not open

Check that the attack container is running and that the local website is available at:

`http://localhost`

---

## 9. Presentation Summary

The Sanitation Company lab demonstrates how multiple defensive security controls work together in a simulated business environment.

The main demonstration highlights:

- Simulated ClickFix activity.
- Attack-side event logging.
- Centralized log forwarding.
- Wazuh security monitoring.
- Custom rule-based event detection.
- Email authentication records.
- Employee permission restrictions.
- Evidence collection.

**Primary demonstration result:**

Wazuh successfully detected the harmless `PAYLOAD_EXECUTED` event using custom Rule `100100` at Level 10.

---

**Project:** Sanitation Company  
**Demonstration:** ClickFix and Defensive Security  
**Purpose:** Educational cybersecurity demonstration
