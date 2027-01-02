#!/usr/bin/env python3
"""Validate the generated IONFALL GDExtension manifest before project import."""
from __future__ import annotations

import argparse
import configparser
import re
import sys
from pathlib import Path


class ManifestError(ValueError):
    """Raised when the generated native manifest is unsafe or incomplete."""


ALLOWED_SELECTORS = {
    "linux.x86_64",
    "windows.x86_64",
    "android.arm64",
    "android.x86_64",
}
PLATFORM_SELECTORS = {
    "linux": {"linux.x86_64"},
    "windows": {"windows.x86_64"},
    "android": {"android.arm64", "android.x86_64"},
}


def _version_tuple(value: str) -> tuple[int, ...]:
    if not re.fullmatch(r"\d+(?:\.\d+){1,2}", value):
        raise ManifestError(f"Invalid Godot version value: {value!r}")
    return tuple(int(part) for part in value.split("."))


def validate_manifest(project_root: Path, expected_platforms: list[str]) -> list[str]:
    manifest_path = project_root / "native" / "bin" / "daki_native.gdextension"
    project_path = project_root / "project.godot"
    if not manifest_path.is_file():
        raise ManifestError(f"Missing generated manifest: {manifest_path}")
    if not project_path.is_file():
        raise ManifestError(f"Missing project configuration: {project_path}")

    project_text = project_path.read_text(encoding="utf-8")
    feature_match = re.search(
        r'^config/features\s*=\s*PackedStringArray\(([^)]*)\)',
        project_text,
        re.MULTILINE,
    )
    if not feature_match:
        raise ManifestError("Could not determine the project's Godot feature version")
    engine_match = re.search(r'"(\d+\.\d+(?:\.\d+)?)"', feature_match.group(1))
    if not engine_match:
        raise ManifestError("Godot version is missing from config/features")
    engine_version = _version_tuple(engine_match.group(1))

    ini = configparser.ConfigParser(interpolation=None, strict=True)
    ini.optionxform = str
    try:
        ini.read_string(manifest_path.read_text(encoding="utf-8"))
    except (configparser.Error, OSError) as exc:
        raise ManifestError(f"Cannot parse {manifest_path}: {exc}") from exc

    if not ini.has_section("configuration") or not ini.has_section("libraries"):
        raise ManifestError("Manifest must contain [configuration] and [libraries]")
    configuration = ini["configuration"]
    if not configuration.get("entry_symbol", "").strip().strip('"'):
        raise ManifestError("Manifest entry_symbol is empty")
    minimum = configuration.get("compatibility_minimum", "").strip().strip('"')
    if not minimum:
        raise ManifestError("Manifest compatibility_minimum is missing")
    if _version_tuple(minimum) > engine_version:
        raise ManifestError(
            f"Extension minimum Godot {minimum} is newer than project version {engine_version}"
        )

    libraries = ini["libraries"]
    if not libraries:
        raise ManifestError("Manifest contains no native libraries")

    seen_paths: set[str] = set()
    available: set[str] = set()
    for selector, raw_resource_path in libraries.items():
        resource_path = raw_resource_path.strip().strip('"')
        if selector not in ALLOWED_SELECTORS:
            raise ManifestError(f"Unsupported or unexpected platform selector: {selector}")
        if resource_path in seen_paths:
            raise ManifestError(f"One native library is mapped more than once: {resource_path}")
        seen_paths.add(resource_path)

        prefix = "res://native/bin/"
        if not resource_path.startswith(prefix):
            raise ManifestError(f"Library must be inside {prefix}: {resource_path}")
        relative = resource_path[len("res://"):]
        if ".." in Path(relative).parts:
            raise ManifestError(f"Path traversal is not allowed: {resource_path}")
        if not (project_root / relative).is_file():
            raise ManifestError(f"Manifest references a missing library: {resource_path}")
        available.add(selector)

    requested = set(expected_platforms)
    unknown = requested - set(PLATFORM_SELECTORS)
    if unknown:
        raise ManifestError(f"Unknown requested platform(s): {', '.join(sorted(unknown))}")
    required = (
        set().union(*(PLATFORM_SELECTORS[name] for name in requested))
        if requested else set()
    )
    missing = required - available
    if missing:
        raise ManifestError(
            f"Manifest is missing required selector(s): {', '.join(sorted(missing))}"
        )

    return sorted(available)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("platforms", nargs="+", choices=sorted(PLATFORM_SELECTORS))
    parser.add_argument(
        "--project-root",
        type=Path,
        default=Path(__file__).resolve().parents[1],
    )
    args = parser.parse_args()
    try:
        selectors = validate_manifest(args.project_root.resolve(), args.platforms)
    except (ManifestError, OSError) as exc:
        print(f"NATIVE_MANIFEST_ERROR: {exc}", file=sys.stderr)
        return 1
    print("NATIVE_MANIFEST_OK: " + ", ".join(selectors))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
