#!/usr/bin/env python3
"""Generate and Ed25519-sign freefall-update.json (schema 1) for in-app updates."""
from __future__ import annotations

import argparse
import base64
import datetime as dt
import hashlib
import json
import os
from pathlib import Path

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--version", required=True, help="MAJOR.MINOR.PATCH (no leading v)")
    ap.add_argument("--repo", default="0X6C7879/freefall")
    ap.add_argument("--dmg", required=True, type=Path)
    ap.add_argument("--out-dir", required=True, type=Path)
    ap.add_argument("--team-id", default=None)
    args = ap.parse_args()

    key_b64 = os.environ.get("FREEFALL_UPDATE_SIGNING_KEY", "").strip()
    if not key_b64:
        raise SystemExit("FREEFALL_UPDATE_SIGNING_KEY env var is required")
    priv_raw = base64.b64decode(key_b64, validate=True)
    if len(priv_raw) != 32:
        raise SystemExit(f"Expected 32-byte raw Ed25519 private key, got {len(priv_raw)}")
    priv = Ed25519PrivateKey.from_private_bytes(priv_raw)

    tag = f"v{args.version}"
    manifest = {
        "schema": 1,
        "version": args.version,
        "tag": tag,
        "published": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "notes_url": f"https://github.com/{args.repo}/releases/tag/{tag}",
        "assets": {
            "macos-arm64": {
                "name": args.dmg.name,
                "sha256": sha256_file(args.dmg),
                "size": args.dmg.stat().st_size,
                "team_id": args.team_id or None,
            }
        },
    }
    raw = (json.dumps(manifest, indent=2, sort_keys=True) + "\n").encode("utf-8")
    sig = base64.b64encode(priv.sign(raw)).decode("ascii") + "\n"

    args.out_dir.mkdir(parents=True, exist_ok=True)
    (args.out_dir / "freefall-update.json").write_bytes(raw)
    (args.out_dir / "freefall-update.json.sig").write_text(sig, encoding="utf-8")
    print(f"Signed freefall-update.json for {tag} ({args.dmg.name}, {args.dmg.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
