"""Outdated runnable release copies that included removed automation are retired."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"


class RetiredReleaseArtifacts(unittest.TestCase):
    def test_old_runnable_release_and_backup_copies_are_removed(self):
        for path in (
            ROOT / "Enkaisy_v4.8.lua",
            ROOT / "Enkaisy_v4.9.lua",
            ROOT / "backups/loadstring.pre_v4_8.lua",
            ROOT / "backups/FPS_Unlocker_Mobile_v2_2.pre_v4_8.lua",
            ROOT / "build/parts/main.lua",
        ):
            with self.subTest(path=path.relative_to(ROOT)):
                self.assertFalse(path.exists())

    def test_current_source_still_excludes_removed_automation(self):
        source = MAIN.read_text(encoding="utf-8")
        code = re.sub(r"Brand\.(?:pixels|bands) = \[=\[.*?\]=\]", "", source, flags=re.S)
        code = "\n".join(line.split("--", 1)[0] for line in code.splitlines())
        for token in (
            "TB.", "A.Tb", "A.Rcs", "RCS", "Triggerbot", "VirtualInputManager",
            "SendTouchEvent", "SendMouseButtonEvent", "firesignal", "getconnections",
        ):
            self.assertNotIn(token, code)
        self.assertIn("function KB.bindTap(", code)
        self.assertIn("connect(inst.Activated", code)


if __name__ == "__main__":
    unittest.main()
