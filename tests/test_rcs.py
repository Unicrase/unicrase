"""Regression coverage for removing the obsolete recoil-control subsystem."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
CODE = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())


class RemovedRcs(unittest.TestCase):
    def test_recoil_control_state_and_runtime_are_absent(self):
        for marker in ("RcsStrength", "RcsSmooth", "rcsStep", "rcsPulses", "EnkaisyRCS", "RCS_ACTIVE"):
            self.assertNotIn(marker.lower(), CODE.lower())

    def test_recoil_control_ui_and_keybinds_are_absent(self):
        self.assertNotIn('section("RCS")', CODE)
        self.assertNotIn('id = "RCS"', CODE)
        self.assertNotIn("KbRcsKey", CODE)

    def test_aim_camera_continuity_remains_without_recoil_coupling(self):
        for marker in ("function NX.camPreStep", "function NX.camPostStep", "NX.stepAimTurn(dt, now, aimPt)"):
            self.assertIn(marker, CODE)
        self.assertNotIn("rcsRef", CODE)
        self.assertNotIn("rcsCorr", CODE)


if __name__ == "__main__":
    unittest.main()
