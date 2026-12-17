"""Read one secret from uBixVault over its HTTP API, with only the standard library.

Usage: UBIXVAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=<scoped token> python3 read.py
"""
import json
import os
import sys
import urllib.error
import urllib.request

addr = os.environ.get("UBIXVAULT_ADDR", "http://127.0.0.1:8200").rstrip("/")
token = os.environ.get("VAULT_TOKEN") or sys.exit("set VAULT_TOKEN")

# KV v2: the API path has /data/ after the mount, here secret/data/app.
req = urllib.request.Request(f"{addr}/v1/secret/data/app", headers={"X-Vault-Token": token})
try:
    with urllib.request.urlopen(req, timeout=10) as resp:
        secret = json.load(resp)["data"]
except urllib.error.HTTPError as e:
    # 403: the token's policies do not grant read on this path.
    sys.exit(f"uBixVault returned {e.code}")

# The secret sits under data.data; data.metadata holds its version.
print(f"api_key from version {secret['metadata']['version']}: {secret['data']['api_key']}")
