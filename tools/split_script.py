#!/usr/bin/env python3
"""Generate the v4.9 build entrypoint from the complete, server-gated source.

The old split build depended on separately generated pieces and remote-part loading,
which could leave the deployed output stale. The current source compiles as one Luau
chunk, so v4.9 ships a synchronized standalone build with one source of truth.
"""
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
OUT = ROOT / "build" / "Enkaisy_Combined_UI_v4_2.lua"


def main() -> None:
    OUT.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(SRC, OUT)
    print(f"v4.9 standalone build synchronized: {OUT.relative_to(ROOT)}")
    print("Legacy files under build/parts are not referenced by this build entrypoint.")


if __name__ == "__main__":
    main()
