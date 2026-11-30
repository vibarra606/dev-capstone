# Uses a small Debian image as the base for our log-forwarder.
FROM debian:bookworm-slim

# This install logger for sending messages to the Wazuh Manager
# and tail for continuously reading the shared log file.
RUN apt-get update && apt-get install -y --no-install-recommends \
    util-linux \
    coreutils \
    && rm -rf /var/lib/apt/lists/*

# Copys our forwarding script into the container.
COPY forward.sh /forward.sh

# Makes the script executable.
RUN chmod +x /forward.sh

# Starts the log-forwarding process when the container starts.
CMD ["/forward.sh"]
