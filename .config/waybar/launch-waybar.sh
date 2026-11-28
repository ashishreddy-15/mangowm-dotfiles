#!/usr/bin/env bash
# Restart Waybar cleanly by terminating existing instances before relaunching.

set -euo pipefail

pkill -x waybar 2>/dev/null || true

# Wait until existing Waybar processes exit to avoid duplicate bars
while pgrep -x waybar >/dev/null 2>&1; do
    sleep 0.1
done

setsid -f waybar >/dev/null 2>&1
