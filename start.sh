#!/usr/bin/env bash
set -euo pipefail
NAME=blockcast-node
DATA=${BLOCKCAST_DATA:-/root/.blockcast}
LOG=${BLOCKCAST_LOG:-/var/log/blockcast-node.log}
mkdir -p "$(dirname "$LOG")" "$DATA/cache"
if screen -ls | grep -q "\.${NAME}"; then echo "$NAME running"; exit 0; fi
echo "==> starting $NAME (log: $LOG)"
screen -dmS "$NAME" /bin/bash -c "blockcast-node gateway --config $DATA/config.toml 2>&1 | tee -a $LOG"
sleep 2
screen -ls | grep "$NAME" || { echo "failed"; exit 1; }
