#!/usr/bin/env bash
# status.sh — print node status: peers, served bytes, balance.
set -euo pipefail
DATA=${BLOCKCAST_DATA:-/root/.blockcast}
RPC=${BLOCKCAST_RPC:-127.0.0.1:8233}
echo "peers       : $(blockcast-node rpc --rpc=$RPC getpeers 2>/dev/null || echo n/a)"
echo "served bytes: $(blockcast-node rpc --rpc=$RPC stats served_bytes 2>/dev/null || echo n/a)"
echo "balance     : $(blockcast-node rpc --rpc=$RPC getbalance 2>/dev/null || echo n/a)"
echo "node pubkey : $(cat $DATA/node.key.pub 2>/dev/null || echo n/a)"
