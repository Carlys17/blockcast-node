#!/usr/bin/env bash
set -euo pipefail
if screen -ls | grep -q '\.blockcast-node'; then
  screen -S blockcast-node -X quit
  echo "stopped"
else
  echo "not running"
fi
