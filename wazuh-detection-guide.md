# Wazuh Detection Guide

## 1. What this project is

This project is an isolated cybersecurity lab where we can demonstrate how suspicious activity can be recorded, sent to a defensive monitoring system, and detected.

The goal is to show both sides of a security scenario:

- The attack environment hosts a demonstration webpage and records activity.
- The business environment represents an employee's workstation.
- The DNS environment handles our local domain and email authentication records.
- The mailbox environment gives us a place to demonstrate email authentication.
- The defense environment runs Wazuh Manager.
- The log-forwarder connects the attack environment's application logs to Wazuh.

The demonstration uses a harmless local endpoint. It does not require running an actual malicious payload.

## 2. What we are trying to prove

The main part of this Story is the event-to-alert process.

We want to show that:

1. An event happens in the demonstration application.
2. The application writes that event to its log file.
3. The log-forwarder notices the new log entry.
4. The log-forwarder sends the entry to Wazuh Manager.
5. Wazuh checks the entry against our custom detection rule.
6. Wazuh creates an alert when the rule matches.
7. We can view that alert using the demonstration controller or Docker commands.

This is an example of centralized logging and SIEM (Security Information and Event Management).

A SIEM collects security events from different sources and helps defenders identify activity that may need investigation.

## 3. How the containers fit together

Our Docker Compose environment currently uses six containers on the `isolated_lab_net` network.

| Container | What it does |
|---|---|
| `attack-container` | Runs the Flask demonstration website and records application events. |
| `business-container` | Represents an employee workstation. It uses a restricted `employee` account. |
| `dns-container` | Provides local DNS and the email authentication records used in the project. |
| `mailbox-container` | Runs the project's custom email demonstration service. |
| `defense-container` | Runs Wazuh Manager and processes the events sent to it. |
| `log-forwarder-container` | Watches the attack application's log file and forwards new entries to Wazuh. |

All six containers are connected to the same Docker network so they can communicate using their service names or configured network aliases.

### How the log travels

The attack application writes events to:

`/shared-logs/attack.log`

That file is stored in a Docker named volume called `shared-logs`.

The attack container can write to the volume. The log-forwarder mounts the same volume as read-only, so it can read the entries without changing the original log.

The forwarder sends new entries to the Wazuh Manager using syslog over UDP port `514`.

The Manager is given the network alias `wazuh.manager`. This is the name the forwarder uses to find it on the Docker network.

## 4. The demonstration application

The Flask application is located at:

`attack-environment/app.py`

It writes application events to:

`/shared-logs/attack.log`

There are two important routes:

| Route | Purpose |
|---|---|
| `/` | Displays the demonstration webpage and records that the page was viewed. |
| `/executed` | Records a harmless test event containing the text `PAYLOAD_EXECUTED`. |

The `/executed` route is used to test our detection system. It only writes a log entry and returns a response. It does not run a payload.

A log entry will look similar to this:

```text
2026-11-30T04:21:44 PAYLOAD_EXECUTED source=172.18.0.1