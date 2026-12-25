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
EXPECTED_ACCESSOR_COUNT = 211
EXPECTED_BUFFER_VIEW_COUNT = 211


def _read_glb_document(data: bytes) -> tuple[dict, int, int]:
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
        document = json.loads(data[json_start:json_end].decode("utf-8").rstrip(" \\t\\r\\n\\0"))
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise ValueError(f"SafetyVault JSON chunk is invalid: {error}") from error

    bin_length, bin_type = struct.unpack_from("<I4s", data, json_end)
    if bin_type != b"BIN\\0" or json_end + 8 + bin_length != len(data):
        raise ValueError("SafetyVault GLB must contain one complete BIN chunk after JSON.")

    buffers = document.get("buffers", [])
    if len(buffers) != 1 or "uri" in buffers[0] or buffers[0].get("byteLength") != bin_length:
        raise ValueError("SafetyVault GLB must use one embedded buffer matching its BIN chunk.")
    return document, json_end, bin_length


def _remap_buffer_view_offsets(document: dict, bin_length: int) -> None:
    accessors = document.get("accessors", [])
    buffer_views = document.get("bufferViews", [])
    if len(accessors) != EXPECTED_ACCESSOR_COUNT:
        raise ValueError(
            f"Unexpected SafetyVault accessor count: {len(accessors)}; "
            f"expected {EXPECTED_ACCESSOR_COUNT}."
        )
    if len(buffer_views) != EXPECTED_BUFFER_VIEW_COUNT:
        raise ValueError(
            f"Unexpected SafetyVault bufferView count: {len(buffer_views)}; "
            f"expected {EXPECTED_BUFFER_VIEW_COUNT}."
        )

    offsets: dict[int, list[int]] = {}
    for index, view in enumerate(buffer_views):
        buffer_index = view.get("buffer", 0)
        byte_offset = view.get("byteOffset", 0)
        byte_length = view.get("byteLength")
        if buffer_index != 0:
            raise ValueError(f"SafetyVault bufferView {index} references unsupported buffer {buffer_index!r}.")
        if not isinstance(byte_offset, int) or not isinstance(byte_length, int):
            raise ValueError(f"SafetyVault bufferView {index} has non-integer byte bounds.")
        if byte_offset < 0 or byte_length < 0 or byte_offset + byte_length > bin_length:
            raise ValueError(f"SafetyVault bufferView {index} exceeds the embedded BIN buffer.")
        offsets.setdefault(byte_offset, []).append(index)

    duplicate_offsets = {offset: indices for offset, indices in offsets.items() if len(indices) != 1}
    if duplicate_offsets:
        raise ValueError(f"SafetyVault bufferView byte offsets are not unique: {duplicate_offsets!r}.")

    remapped = 0
    for accessor_index, accessor in enumerate(accessors):
        source_reference = accessor.get("bufferView")
        if source_reference is None:
            continue
        if not isinstance(source_reference, int):
            raise ValueError(
                f"Accessor {accessor_index} has a non-integer bufferView reference: {source_reference!r}."
            )
        matching_indices = offsets.get(source_reference, [])
        if len(matching_indices) != 1:
            raise ValueError(
                f"Accessor {accessor_index} bufferView value {source_reference!r} "
                "does not match exactly one bufferView byteOffset."
            )
        accessor["bufferView"] = matching_indices[0]
        remapped += 1

    if remapped != EXPECTED_ACCESSOR_COUNT:
        raise ValueError(
            f"Expected {EXPECTED_ACCESSOR_COUNT} accessor bufferView references; remapped {remapped}."
        )

    for accessor_index, accessor in enumerate(accessors):
        view_index = accessor.get("bufferView")
        if view_index is not None and (
            not isinstance(view_index, int) or not 0 <= view_index < len(buffer_views)
        ):
            raise ValueError(
                f"Accessor {accessor_index} still references out-of-range bufferView {view_index!r}."
            )


def prepare_glb(data: bytes) -> bytes:
    document, json_end, bin_length = _read_glb_document(data)
    _remap_buffer_view_offsets(document, bin_length)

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
        source_bytes = SOURCE.read_bytes()
        corrected = prepare_glb(source_bytes)
    except (OSError, ValueError, struct.error) as error:
        raise SystemExit(f"SafetyVault preparation failed: {error}") from error

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    temporary = OUTPUT.with_suffix(OUTPUT.suffix + ".tmp")
    temporary.write_bytes(corrected)
    temporary.replace(OUTPUT)
    digest = hashlib.sha256(corrected).hexdigest()
    print(
        f"Prepared {OUTPUT.relative_to(ROOT)} "
        f"({EXPECTED_ACCESSOR_COUNT} bufferView references remapped; sha256 {digest})"
    )


if __name__ == "__main__":
    main()
