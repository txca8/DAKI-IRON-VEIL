#!/usr/bin/env python3
"""Create the ignored Supabase client config for CI client exports.

Only the publishable key is accepted. Never print or persist it outside the
ignored config file that Godot embeds in client exports.
"""
from __future__ import annotations

import json
import os
import sys
from pathlib import Path

PROJECT_URL = "https://vfihcububjccjuqlkoci.supabase.co"
KEY_PREFIX = "sb_publishable_"
ROOT = Path(__file__).resolve().parents[1]
CREDENTIALS_PATH = ROOT / "supabase_credentials.cfg"


def render_config(publishable_key: str) -> str:
    key = publishable_key.strip()
    if not key.startswith(KEY_PREFIX) or len(key) <= len(KEY_PREFIX):
        raise ValueError("SUPABASE_PUBLISHABLE_KEY is missing or has an invalid prefix.")
    if not key.isprintable() or any(character.isspace() for character in key):
        raise ValueError("SUPABASE_PUBLISHABLE_KEY contains invalid whitespace or control characters.")
    return (
        "[supabase]\n"
        f"url={json.dumps(PROJECT_URL)}\n"
        f"publishable_key={json.dumps(key)}\n"
    )


def write_config(publishable_key: str, destination: Path = CREDENTIALS_PATH) -> None:
    content = render_config(publishable_key)
    destination = Path(destination)
    destination.write_text(content, encoding="utf-8")
    destination.chmod(0o600)


def main() -> int:
    try:
        write_config(os.environ.get("SUPABASE_PUBLISHABLE_KEY", ""))
    except (OSError, ValueError) as error:
        print(f"::error::{error}", file=sys.stderr)
        return 1
    print("SUPABASE_CLIENT_CREDENTIALS_READY")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
