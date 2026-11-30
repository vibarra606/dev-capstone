# Defense Environment (`defense-box`)

This directory contains the SIEM configuration and custom detection rules for `defense-container` (`wazuh/wazuh-manager:4.9.0`, network alias `wazuh.manager`).

## Contents
* **`wazuh/config/wazuh_cluster/wazuh_manager.conf`** – Custom Wazuh Manager configuration mounted to `/wazuh-config-mount/etc/ossec.conf`. Enables the UDP port `514` syslog listener (`172.18.0.0/16`) to ingest forwarded logs from `log-forwarder-container`, alongside the standard TCP port `1514` listener.
* **`wazuh-rules.xml`** – Custom detection ruleset mounted to `/var/ossec/etc/rules/local_rules.xml`. Defines the `local,clickfix,` rule group and **Rule ID `100100` (Level 10)**, which alerts whenever `PAYLOAD_EXECUTED` is detected in forwarded application logs.

## Verification
Trigger the harmless detection test using the Demonstration Controller (`.\demonstration-controller\demo.ps1`, Option `[4]`) or inspect alerts directly inside the container:
```powershell
docker exec defense-container grep -A 5 "Rule: 100100" /var/ossec/logs/alerts/alerts.log
