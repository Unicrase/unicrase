"""v4.7.51: Aim camera continuity remains independent of removed automation."""
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAIN = os.path.join(ROOT, "Enkaisy_Combined_UI_v4_2.lua")


def read_src():
    with open(MAIN, "r", encoding="utf-8") as f:
        return f.read()


class AimContinuityAndTbStopV4751Test(unittest.TestCase):
    def setUp(self):
        self.src = read_src()

    def test_01_build_version_v480(self):
        self.assertIn('GLB.BUILD = "4.8.0"', self.src)

    def test_02_camera_continuity_engine_exists_and_wired(self):
        for sym in (
            "function NX.dirToYP(v)",
            "function NX.wrapPi(a)",
            "function NX.resetCamCont()",
            "function NX.camPreStep(cam, allowKeep, applyOffset)",
            "function NX.camPostStep(cam)",
            "camOverwrite",
            "camOffYaw",
            "camOffPitch",
        ):
            self.assertIn(sym, self.src)
        loop = self.src.split('RS:BindToRenderStep("EnkaisyAimAssist"', 1)[1].split("GLB.aimRefresh", 1)[0]
        self.assertIn("NX.camPreStep(camera, A.Enabled and not editing and localAlive, currentTarget ~= nil)", loop)
        pre = self.src.split("function NX.camPreStep(cam, allowKeep, applyOffset)", 1)[1].split("function NX.camPostStep(cam)", 1)[0]
        no_target = pre.split("if not applyOffset then", 1)[1].split("end", 1)[0]
        self.assertIn("NX.camOffYaw, NX.camOffPitch, NX.camOverwrite = 0, 0, false", no_target)
        self.assertIn("NX.camRawYaw, NX.camRawPitch = rawYaw, rawPitch", no_target)
        self.assertNotIn("cam.CFrame =", no_target, "without a target the camera must not be corrected")
        self.assertIn("NX.camPostStep(camera)", loop)
        lost_target = loop.split("if NX.camHadTarget and not currentTarget then", 1)[1].split("end", 1)[0]
        self.assertIn("NX.resetCamCont()", lost_target)
        self.assertIn("NX.turn, NX.userYaw, NX.userPitch = 0, 0, 0", lost_target)
        # The Aim camera loop remains, but contains no recoil or automated-fire integration.
        self.assertLess(loop.find("NX.camPreStep"), loop.find("pickTarget"))
        self.assertLess(loop.find("NX.stepAimTurn"), loop.find("NX.camPostStep"))
        self.assertNotIn("EnkaisyRCS", loop)
        self.assertNotIn("TB.step", loop)

    def test_03_rig_alive_checks_custom_health_and_corpse_even_with_humanoid(self):
        alive_fn = self.src.split("function RIG.alive(m)", 1)[1].split("function RIG.fromPart", 1)[0]
        self.assertIn('GetAttribute("Ragdoll")', alive_fn)
        self.assertIn("plr.Character ~= nil and plr.Character ~= m", alive_fn)
        self.assertIn('plr:GetAttribute("Dead")', alive_fn)
        self.assertIn('plr:GetAttribute("Alive")', alive_fn)
        self.assertIn('ALIVE_VALUE_KEYS = {"Health", "HP", "CurrentHealth"}', self.src)
        self.assertIn("ipairs(RIG.ALIVE_VALUE_KEYS)", alive_fn)

    def test_04_automated_input_and_trigger_runtime_are_removed(self):
        for marker in ("function TB.sendUiCombo(", "function TB.step(", "VirtualInputManager", "firesignal", "SendTouchEvent"):
            self.assertNotIn(marker, self.src)
        self.assertIn("function KB.bindTap(", self.src)

    def test_05_no_triggerbot_hold_or_target_lost_firing_logic_remains(self):
        for marker in ("GRACE_HOLD", "TbMode", "TB.detectTarget", "TB.release()"):
            self.assertNotIn(marker, self.src)
        self.assertIn("NX.stepAimTurn = function", self.src)


if __name__ == "__main__":
    unittest.main()
