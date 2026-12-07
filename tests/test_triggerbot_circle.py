"""Regression coverage for removing Triggerbot and all automatic input paths."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
CODE = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())


class RemovedTriggerbot(unittest.TestCase):
    def test_trigger_runtime_configuration_and_ui_are_absent(self):
        for marker in ("TbEnabled", "TbRadius", "TbMode", "TbSignal", "TbDelay", "TbHold", "TbBurst", "TB.detectTarget", "TB.step(", "TB.buildUI"):
            self.assertNotIn(marker.lower(), CODE.lower())
        self.assertNotIn('id = "Trigger"', CODE)

    def test_synthetic_input_apis_are_absent(self):
        for marker in ("VirtualInputManager", "firesignal", "SendTouchEvent", "SendMouseButtonEvent", "SendMouseMoveEvent", "fireTool"):
            self.assertNotIn(marker.lower(), CODE.lower())

    def test_only_user_activated_tool_path_can_send_manual_shots(self):
        self.assertIn("connect(inst.Activated, function()", CODE)
        self.assertIn("shoot(inst)", CODE)
        self.assertIn("fireRemote:FireServer", CODE)
        self.assertNotIn("TB.step", CODE)
        self.assertNotIn("fireTool =", CODE)

    def test_no_automation_config_survives_in_saved_keys(self):
        for marker in ("TargetTrigger", "KbTrigKey", "TbOnlyAim", "TbBurstCount"):
            self.assertNotIn(marker, CODE)


if __name__ == "__main__":
    unittest.main()
