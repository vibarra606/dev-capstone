#!/bin/sh

# Stop the script if a command fails.
set -eu

# This is the shared log file written by the Flask attack-box.
LOG_FILE="/shared-logs/attack.log"

echo "Log forwarder starting..."
echo "Waiting for the attack log: $LOG_FILE"

# Wait until the Flask application creates its log file.
while [ ! -f "$LOG_FILE" ]; do
    sleep 1
done

echo "Attack log found. Monitoring for new entries..."

# Follow new lines as they are added to the log file.
# -n 0 means we only forward new entries, not old ones.
# -F allows tail to keep following the file if it is recreated.
tail -n 0 -F "$LOG_FILE" |
while IFS= read -r line; do

    # Send each new log entry to the Wazuh Manager.
    # wazuh.manager is the Manager's Docker network alias.
    # UDP 514 is the syslog listener we just configured.
    logger -n wazuh.manager -P 514 -d -t attack-container -- "$line"

    echo "Forwarded log entry to Wazuh."
done