"""Regression guard for removal of the legacy Triggerbot Pro implementation."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
CODE = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())


class TriggerbotProRemoved(unittest.TestCase):
    def test_pro_presets_and_slot_configuration_are_absent(self):
        for marker in ("TbPreset", "TbSlot", "TbBurstCount", "TbBurstGap", "TbJitter", "TbCooldown"):
            self.assertNotIn(marker, CODE)

    def test_no_target_scan_or_trigger_signal_dispatch_remains(self):
        for marker in ("function TB.getSps", "function TB.detectTarget", "function TB.sendSignal", "function TB.sendUiCombo"):
            self.assertNotIn(marker, CODE)
        for marker in ("VirtualInputManager", "firesignal", "getconnections"):
            self.assertNotIn(marker, CODE)


if __name__ == "__main__":
    unittest.main()
