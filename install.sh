#!/usr/bin/env bash
# install.sh — install Blockcast BEACON node and register it.
set -euo pipefail
REPO="${BLOCKCAST_REPO:-blockcast-official/beacon-node}"
VERSION=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | grep -m1 '"tag_name"' | cut -d'"' -f4)
VERSION="${VERSION#v}"
ARCH=$(uname -m); case "$ARCH" in x86_64) BIN=amd64 ;; aarch64) BIN=arm64 ;; *) echo "bad arch"; exit 1 ;; esac
URL="https://github.com/${REPO}/releases/download/v${VERSION}/blockcast-node-${VERSION}-linux-${BIN}.tar.gz"
echo "==> installing blockcast-node v${VERSION}"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$URL" -o "$TMP/bc.tgz"
tar -xzf "$TMP/bc.tgz" -C "$TMP"
install -m 0755 "$TMP/blockcast-node" /usr/local/bin/blockcast-node

mkdir -p /root/.blockcast/cache
[[ -f /root/.blockcast/config.toml ]] || cp config.toml.example /root/.blockcast/config.toml

if [[ ! -f /root/.blockcast/node.key ]]; then
  echo "==> generating node key"
  /usr/local/bin/blockcast-node key gen --out /root/.blockcast/node.key
fi

echo "==> registering node on registry (one-time)"
/usr/local/bin/blockcast-node register --config /root/.blockcast/config.toml || true

if command -v systemctl >/dev/null && systemctl --no-pager status >/dev/null 2>&1; then
  cp blockcast.service /etc/systemd/system/blockcast.service
  systemctl daemon-reload
  systemctl enable --now blockcast
  echo "==> service installed: blockcast (systemd)"
else
  echo "==> no systemd; use ./start.sh"
fi
blockcast-node --version
