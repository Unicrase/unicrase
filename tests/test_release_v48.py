"""Release artifact and automation-removal checks for Enkaisy v4.8.0."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
RELEASE = ROOT / "Enkaisy_v4.8.lua"


def strip_asset_payload(text: str) -> str:
    # The branded image is stored as packed pixel/gradient data; it is not Lua logic.
    return re.sub(r"Brand\.pixels = \[=\[.*?\]=\]", "", text, flags=re.S).replace(
        re.search(r"Brand\.bands = \[=\[.*?\]=\]", text, flags=re.S).group(0), ""
    )


class ReleaseV48(unittest.TestCase):
    def test_full_release_file_exists_and_matches_current_source(self):
        self.assertTrue(RELEASE.is_file())
        release = RELEASE.read_text(encoding="utf-8")
        source = MAIN.read_text(encoding="utf-8")
        self.assertIn("Enkaisy v4.8.0", release.splitlines()[0])
        self.assertNotEqual(release, source)  # keep the prior release intact as a historical artifact
        self.assertIn('GLB.BUILD = "4.8.0"', release)

    def test_trigger_and_rcs_runtime_code_and_synthetic_input_are_absent(self):
        code = "\n".join(line.split("--", 1)[0] for line in strip_asset_payload(
            RELEASE.read_text(encoding="utf-8")
        ).splitlines())
        for token in (
            "TB.", "A.Tb", "A.Rcs", "RCS", "Triggerbot", "VirtualInputManager",
            "SendTouchEvent", "SendMouseButtonEvent", "firesignal", "getconnections",
        ):
            self.assertNotIn(token, code)
        self.assertIn("function KB.bindTap(", code)
        self.assertIn("connect(inst.Activated", code)

    def test_backup_is_clean_release_baseline_not_pre_cleanup_automation(self):
        self.assertFalse((ROOT / "backups/Enkaisy_Combined_UI_v4_2.pre_triggerbot_rcs_cleanup.lua").exists())
        backup = (ROOT / "backups/loadstring.pre_v4_8.lua").read_text(encoding="utf-8")
        code = "\n".join(line.split("--", 1)[0] for line in strip_asset_payload(backup).splitlines())
        for token in ("TB.", "A.Tb", "A.Rcs", "RCS", "Triggerbot", "VirtualInputManager", "firesignal"):
            self.assertNotIn(token, code)


if __name__ == "__main__":
    unittest.main()
