#!/usr/bin/env python3
"""Synchronize release payloads and all SHA-256/length pins from the source of truth."""
from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
FPS = ROOT / "FPS_Unlocker_Mobile_v2_2.lua"
LOADER = ROOT / "loader.lua"


def replace_one(text: str, pattern: str, replacement: str, label: str) -> str:
    updated, count = re.subn(pattern, replacement, text, count=1, flags=re.M)
    if count != 1:
        raise SystemExit(f"expected exactly one {label} marker, found {count}")
    return updated


def sync(version: str, note: str, branch: str) -> None:
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise SystemExit("version must be semantic numeric form, e.g. 4.9.1")
    if not re.fullmatch(r"[A-Za-z0-9._/-]+", branch) or ".." in branch:
        raise SystemExit("invalid branch name")

    source = SOURCE.read_text(encoding="utf-8")
    source = replace_one(source, r"^-- v\d+\.\d+\.\d+:.*$", f"-- v{version}: {note}", "source header")
    source = replace_one(source, r'GLB\.BUILD = "\d+\.\d+\.\d+"', f'GLB.BUILD = "{version}"', "GLB.BUILD")
    fps_bytes = FPS.read_bytes()
    source = replace_one(source, r'local FPS_UTILITY_SHA256 = "(?:[0-9a-fA-F]{64}|PENDING)"',
                         f'local FPS_UTILITY_SHA256 = "{hashlib.sha256(fps_bytes).hexdigest()}"',
                         "FPS utility SHA-256")
    source = replace_one(source, r"local FPS_UTILITY_LENGTH = \d+",
                         f"local FPS_UTILITY_LENGTH = {len(fps_bytes)}", "FPS utility length")
    source = replace_one(source, r'GLB\.FPSUtilityURL = "https://raw\.githubusercontent\.com/Unicrase/unicrase/[^\"]+/FPS_Unlocker_Mobile_v2_2\.lua"',
                         f'GLB.FPSUtilityURL = "https://raw.githubusercontent.com/Unicrase/unicrase/{branch}/FPS_Unlocker_Mobile_v2_2.lua"',
                         "FPS utility URL")
    source_bytes = source.encode("utf-8")
    SOURCE.write_bytes(source_bytes)

    release_path = ROOT / f"Enkaisy_v{version}.lua"
    release_path.write_bytes(source_bytes)
    (ROOT / "loadstring.lua").write_bytes(source_bytes)
    (ROOT / "build" / "Enkaisy_Combined_UI_v4_2.lua").write_bytes(source_bytes)

    loader = LOADER.read_text(encoding="utf-8")
    digest = hashlib.sha256(source_bytes).hexdigest()
    loader = replace_one(loader, r'^-- Enkaisy v\d+\.\d+\.\d+ —', f"-- Enkaisy v{version} —", "loader header")
    loader = replace_one(loader, r'local URL = "https://raw\.githubusercontent\.com/Unicrase/unicrase/[^\"]+/loadstring\.lua"',
                         f'local URL = "https://raw.githubusercontent.com/Unicrase/unicrase/{branch}/loadstring.lua"',
                         "loader URL")
    loader = replace_one(loader, r'local EXPECTED_SHA256 = "[0-9a-fA-F]+"',
                         f'local EXPECTED_SHA256 = "{digest}"', "loader SHA-256")
    loader = replace_one(loader, r"local EXPECTED_LENGTH = \d+.*$",
                         f"local EXPECTED_LENGTH = {len(source_bytes)} -- generated from the synchronized payload", "loader length")
    loader = re.sub(r'"Enkaisy_v\d+\.\d+\.lua"', f'"Enkaisy_v{version}.lua"', loader)
    loader = re.sub(r'verified v\d+\.\d+\.\d+ release', f'verified v{version} release', loader)
    LOADER.write_text(loader, encoding="utf-8")

    print(f"Synced v{version}: payload={len(source_bytes)} bytes sha256={digest}")
    print(f"FPS utility: {len(fps_bytes)} bytes sha256={hashlib.sha256(fps_bytes).hexdigest()}")


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: update_release.py VERSION NOTE BRANCH")
    sync(sys.argv[1], sys.argv[2], sys.argv[3])
