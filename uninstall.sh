#!/usr/bin/env bash
set -euo pipefail
if command -v systemctl >/dev/null && systemctl list-unit-files | grep -q blockcast.service; then
  systemctl disable --now blockcast || true
  rm -f /etc/systemd/system/blockcast.service
  systemctl daemon-reload
fi
screen -S blockcast-node -X quit 2>/dev/null || true
rm -rf /root/.blockcast
rm -f /usr/local/bin/blockcast-node
echo "blockcast-node removed"
