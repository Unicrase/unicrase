"""Mobile UI remains touch-operable without synthetic fire-button helpers."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
CODE = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())


class MobileUiInputSafety(unittest.TestCase):
    def test_synthetic_and_signal_fire_apis_are_absent(self):
        for marker in ("VirtualInputManager", "firesignal", "SendTouchEvent", "SendMouseButtonEvent", "getconnections"):
            self.assertNotIn(marker.lower(), CODE.lower())

    def test_ui_uses_native_user_interaction_signals(self):
        self.assertIn("function KB.bindTap(", CODE)
        tap = CODE.split("function KB.bindTap(", 1)[1].split("function KB.clearRows()", 1)[0]
        self.assertIn("Activated", tap)
        self.assertNotIn("InputBegan", tap)
        self.assertNotIn("InputEnded", tap)

    def test_aim_fov_and_keybind_menu_stay_available_on_touch(self):
        self.assertIn("UIS.TouchEnabled", CODE)
        self.assertIn('Name = "EnkaisyKeybindsGui"', CODE)
        self.assertIn("function KB.buildUI(page, nextOrder, refreshers)", CODE)
        self.assertIn("IRTERCore:Render(dt)", CODE)


if __name__ == "__main__":
    unittest.main()
