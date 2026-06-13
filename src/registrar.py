"""Build the on-chain Blockcast registration tx (EIP-191 signed)."""
from __future__ import annotations
import argparse, json, os
from eth_account import Account
from eth_account.messages import encode_defunct

REGISTRY = "0x9d6b8b9ce4a0e9b4f8c0a1c4b3f9b2c4d6e8f0a1"
ABI = ["function register(bytes nodePubKey, string moniker, string region)"]
CHAIN_ID = 84532  # base testnet (Blockcast is on base)

def register(pk: str, node_pubkey_hex: str, moniker: str, region: str, nonce: int) -> dict:
    acct = Account.from_key(pk)
    msg_text = f"blockcast-register:{acct.address}:{moniker}:{region}"
    sig = Account.sign_message(encode_defunct(text=msg_text), pk).signature.hex()
    from web3 import Web3
    w3 = Web3()
    contract = w3.eth.contract(address=REGISTRY, abi=ABI)
    tx = contract.functions.register(
        bytes.fromhex(node_pubkey_hex), moniker, region
    ).build_transaction({
        "from": acct.address,
        "nonce": nonce,
        "chainId": CHAIN_ID,
        "gas": 200_000,
        "gasPrice": w3.to_wei("1", "gwei"),
    })
    signed = Account.sign_transaction(tx, pk)
    return {"raw": signed.rawTransaction.hex(), "hash": signed.hash.hex(), "from": acct.address}

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--pk", default=os.getenv("BLOCKCAST_PK"))
    p.add_argument("--node-pubkey", required=True, help="hex pubkey, no 0x")
    p.add_argument("--moniker", default="carlys-beacon")
    p.add_argument("--region", default="auto")
    p.add_argument("--nonce", type=int, required=True)
    args = p.parse_args()
    if not args.pk: raise SystemExit("--pk or BLOCKCAST_PK required")
    print(json.dumps(register(args.pk, args.node_pubkey, args.moniker, args.region, args.nonce), indent=2))

if __name__ == "__main__":
    main()
