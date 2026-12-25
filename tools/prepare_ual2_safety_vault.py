#!/usr/bin/env python3
"""Prepare a non-destructive, validated copy of the SafetyVault GLB for Godot import."""
from __future__ import annotations

import hashlib
import json
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art/animations/sources/ual2_safety_vault_cc0.glb"
OUTPUT = ROOT / "art/animations/generated/ual2_safety_vault_cc0_importfix.glb"
ACCESSOR_INDEX = 14
EXPECTED_BAD_BUFFER_VIEW = 595224
CORRECT_BUFFER_VIEW = 14
EXPECTED_BUFFER_VIEW_OFFSET = 595224
EXPECTED_BUFFER_VIEW_LENGTH = 4160


def prepare_glb(data: bytes) -> bytes:
    if len(data) < 28:
        raise ValueError("SafetyVault GLB is too small to contain a GLB header and chunks.")
    magic, version, declared_length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2 or declared_length != len(data):
        raise ValueError("SafetyVault source is not a complete glTF 2.0 binary file.")

    json_length, json_type = struct.unpack_from("<I4s", data, 12)
    if json_type != b"JSON":
        raise ValueError("SafetyVault GLB does not begin with the required JSON chunk.")
    json_start = 20
    json_end = json_start + json_length
    if json_end + 8 > len(data):
        raise ValueError("SafetyVault JSON chunk extends beyond the GLB file.")

    try:
        document = json.loads(data[json_start:json_end].decode("utf-8").rstrip(" \t\r\n\0"))
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise ValueError(f"SafetyVault JSON chunk is invalid: {error}") from error

    bin_length, bin_type = struct.unpack_from("<I4s", data, json_end)
    if bin_type != b"BIN\0" or json_end + 8 + bin_length != len(data):
        raise ValueError("SafetyVault GLB must contain one complete BIN chunk after JSON.")

    accessors = document.get("accessors", [])
    buffer_views = document.get("bufferViews", [])
    if len(accessors) <= ACCESSOR_INDEX or len(buffer_views) <= CORRECT_BUFFER_VIEW:
        raise ValueError("SafetyVault GLB does not contain the expected inverse-bind accessor and buffer view.")

    accessor = accessors[ACCESSOR_INDEX]
    buffer_view = buffer_views[CORRECT_BUFFER_VIEW]
    expected_accessor = (
        accessor.get("componentType") == 5126
        and accessor.get("count") == 65
        and accessor.get("type") == "MAT4"
    )
    expected_view = (
        buffer_view.get("buffer", 0) == 0
        and buffer_view.get("byteOffset", 0) == EXPECTED_BUFFER_VIEW_OFFSET
        and buffer_view.get("byteLength") == EXPECTED_BUFFER_VIEW_LENGTH
        and EXPECTED_BUFFER_VIEW_OFFSET + EXPECTED_BUFFER_VIEW_LENGTH <= bin_length
    )
    if not expected_accessor or not expected_view:
        raise ValueError("SafetyVault inverse-bind accessor/buffer-view metadata differs from the reviewed source.")

    current_view = accessor.get("bufferView")
    if current_view == EXPECTED_BAD_BUFFER_VIEW:
        accessor["bufferView"] = CORRECT_BUFFER_VIEW
    elif current_view != CORRECT_BUFFER_VIEW:
        raise ValueError(f"Unexpected SafetyVault accessor 14 bufferView value: {current_view!r}.")

    for index, item in enumerate(accessors):
        view_index = item.get("bufferView")
        if view_index is not None and (not isinstance(view_index, int) or not 0 <= view_index < len(buffer_views)):
            raise ValueError(f"Accessor {index} still references out-of-range bufferView {view_index!r}.")

    encoded_json = json.dumps(document, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    encoded_json += b" " * (-len(encoded_json) % 4)
    json_chunk = struct.pack("<I4s", len(encoded_json), b"JSON") + encoded_json
    remaining_chunks = data[json_end:]
    output_length = 12 + len(json_chunk) + len(remaining_chunks)
    return struct.pack("<4sII", b"glTF", 2, output_length) + json_chunk + remaining_chunks


def main() -> None:
    if not SOURCE.is_file():
        raise SystemExit(f"SafetyVault source file is missing: {SOURCE}")
    try:
        corrected = prepare_glb(SOURCE.read_bytes())
    except (OSError, ValueError, struct.error) as error:
        raise SystemExit(f"SafetyVault preparation failed: {error}") from error

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    temporary = OUTPUT.with_suffix(OUTPUT.suffix + ".tmp")
    temporary.write_bytes(corrected)
    temporary.replace(OUTPUT)
    digest = hashlib.sha256(corrected).hexdigest()
    print(f"Prepared {OUTPUT.relative_to(ROOT)} (sha256 {digest})")


if __name__ == "__main__":
    main()
