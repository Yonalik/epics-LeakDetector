#!/usr/bin/env bash

set -e

export BLINKA_FT232H=1

BASE="$HOME/epics/ft232h-gpio"
DB="$BASE/db/ft232h.db"
BRIDGE="$BASE/scripts/ft232h_epics_bridge.py"

CMD_PV="TURBO:RUN"
RBV_PV="TURBO:RUN_RBV"

echo "Starting TURBO softIoc..."
softIoc -d "$DB" > "$BASE/softioc.log" 2>&1 &
IOC_PID=$!

echo "softIoc PID: $IOC_PID"
echo "Waiting for IOC to start..."
sleep 2

echo "Checking PV connection..."
if ! caget "$CMD_PV" >/dev/null 2>&1; then
    echo "ERROR: $CMD_PV is not available."
    echo "Check log:"
    echo "  $BASE/softioc.log"
    kill "$IOC_PID" 2>/dev/null || true
    exit 1
fi

if ! caget "$RBV_PV" >/dev/null 2>&1; then
    echo "ERROR: $RBV_PV is not available."
    echo "Check log:"
    echo "  $BASE/softioc.log"
    kill "$IOC_PID" 2>/dev/null || true
    exit 1
fi

echo "Starting TURBO Python bridge..."
python3 "$BRIDGE" &
BRIDGE_PID=$!

echo "Bridge PID: $BRIDGE_PID"
echo
echo "TURBO IOC system is running."
echo "Use another terminal:"
echo "  caput TURBO:RUN 1"
echo "  caput TURBO:RUN 0"
echo
echo "Press Ctrl+C here to stop everything."

cleanup() {
    echo
    echo "Stopping TURBO system..."
    kill "$BRIDGE_PID" 2>/dev/null || true
    kill "$IOC_PID" 2>/dev/null || true
    echo "Stopped."
}

trap cleanup INT TERM EXIT

wait
