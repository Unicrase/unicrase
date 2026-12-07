"""Mobile controls and FPS controls must not depend on automated firing input."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = MAIN.read_text(encoding="utf-8")
CODE = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())


class MobileControlsAfterAutomationRemoval(unittest.TestCase):
    def test_synthetic_fire_input_apis_are_absent(self):
        for marker in ("VirtualInputManager", "firesignal", "SendTouchEvent", "SendMouseButtonEvent", "fireTool"):
            self.assertNotIn(marker.lower(), CODE.lower())

    def test_mobile_ui_controls_still_use_native_activation(self):
        self.assertIn("function KB.bindTap(", CODE)
        self.assertIn("InputBegan", CODE)
        self.assertIn("Activated", CODE)
        self.assertIn("UIS.TouchEnabled", CODE)

    def test_fps_cap_choices_are_bounded_and_do_not_advertise_unlimited_values(self):
        self.assertIn("local FPS_STEPS = {30, 45, 60}", CODE)
        self.assertNotIn("FpsCap = 360", CODE)
        self.assertNotIn("9999", CODE)

    def test_build_version_is_present(self):
        self.assertRegex(TEXT, r'GLB\.BUILD\s*=\s*"4\.9\.1"')


if __name__ == "__main__":
    unittest.main()
