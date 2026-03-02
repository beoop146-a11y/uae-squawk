#!/bin/bash
# UAE Squawk Daemon - continuous polling for near-instant relay

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/config.env"

POLL_INTERVAL=20  # seconds between checks

echo "$(date -Iseconds) - UAE Squawk daemon starting (poll every ${POLL_INTERVAL}s)..."

while true; do
  "$SCRIPT_DIR/monitor.sh" >> "$SCRIPT_DIR/monitor.log" 2>&1 || true
  sleep $POLL_INTERVAL
done
