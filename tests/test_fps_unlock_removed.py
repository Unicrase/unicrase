"""Ensure FPS-unlocking and FPS-cap controls are absent from the active release."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ACTIVE_PAYLOADS = (
    ROOT / "Enkaisy_Combined_UI_v4_2.lua",
    ROOT / "Enkaisy_v4.9.9.lua",
    ROOT / "build/Enkaisy_Combined_UI_v4_2.lua",
    ROOT / "loadstring.lua",
)
FORBIDDEN = (
    "FPSUtilityLauncher", "GLB.openFPSUtility", "FPS_UTILITY_SHA256", "FpsUnlock",
    "FpsCap", "setfpscap", "getfpscap", "FPS cap utility", "FPS CAP SETTINGS",
)


class FpsUnlockRemoval(unittest.TestCase):
    def test_standalone_unlocker_is_removed(self):
        self.assertFalse((ROOT / "FPS_Unlocker_Mobile_v2_2.lua").exists())

    def test_all_active_payloads_have_no_unlocker_or_cap_control(self):
        source = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
        for path in ACTIVE_PAYLOADS:
            with self.subTest(path=path.name):
                text = path.read_text(encoding="utf-8")
                self.assertEqual(text, source)
                for token in FORBIDDEN:
                    self.assertNotIn(token, text)
        # Keep passive, measured telemetry; this is not a cap setter/unlocker.
        self.assertIn('"FPS / ping"', source)
        self.assertIn('statsFps.Text = fr .. " FPS"', source)

    def test_release_tooling_no_longer_bundles_an_unlocker(self):
        for path in (ROOT / "tools/release.sh", ROOT / "tools/update_release.py", ROOT / "tools/check_all.sh"):
            text = path.read_text(encoding="utf-8")
            self.assertNotIn("FPS_Unlocker_Mobile_v2_2.lua", text)
            self.assertNotIn("FPS_UTILITY_SHA256", text)


if __name__ == "__main__":
    unittest.main()
