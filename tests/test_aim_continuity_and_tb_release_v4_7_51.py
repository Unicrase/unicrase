"""v4.7.51: Aim camera continuity (anti-snapback) + instant 0ms Triggerbot Auto stop."""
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

    def test_01_build_version_v4751(self):
        m = re.search(r'GLB\.BUILD\s*=\s*"4\.7\.(\d+)"', self.src)
        self.assertIsNotNone(m)
        self.assertGreaterEqual(int(m.group(1)), 51)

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
        loop = self.src.split('RS:BindToRenderStep("EnkaisyAimAssist"', 1)[1].split('RS:BindToRenderStep("EnkaisyRCS"', 1)[0]
        self.assertIn("NX.camPreStep(camera, A.Enabled and not editing and localAlive, currentTarget ~= nil)", loop)
        pre = self.src.split("function NX.camPreStep(cam, allowKeep, applyOffset)", 1)[1].split("function NX.camPostStep(cam)", 1)[0]
        no_target = pre.split("if not applyOffset then", 1)[1].split("end", 1)[0]
        self.assertIn("NX.camOffYaw, NX.camOffPitch, NX.camOverwrite = 0, 0, false", no_target)
        self.assertIn("NX.camRawYaw, NX.camRawPitch = rawYaw, rawPitch", no_target)
        self.assertNotIn("cam.CFrame =", no_target, "without a target the camera must not be corrected")
        self.assertIn("NX.camPostStep(camera)", loop)
        self.assertIn("rcsRef = nil", loop)
        lost_target = loop.split("if NX.camHadTarget and not currentTarget then", 1)[1].split("end", 1)[0]
        self.assertIn("NX.resetCamCont()", lost_target)
        self.assertIn("NX.turn, NX.userYaw, NX.userPitch = 0, 0, 0", lost_target)
        # TB.step must run AFTER pickTarget & NX.stepAimTurn & NX.camPostStep
        self.assertLess(loop.find("NX.camPreStep"), loop.find("pickTarget"))
        self.assertLess(loop.find("NX.stepAimTurn"), loop.find("NX.camPostStep"))
        self.assertLess(loop.find("NX.camPostStep"), loop.find("pcall(TB.step, now, localChar ~= nil and localAlive)"))

    def test_03_rig_alive_checks_custom_health_and_corpse_even_with_humanoid(self):
        alive_fn = self.src.split("function RIG.alive(m)", 1)[1].split("function RIG.fromPart", 1)[0]
        self.assertIn('GetAttribute("Ragdoll")', alive_fn)
        self.assertIn("plr.Character ~= nil and plr.Character ~= m", alive_fn)
        self.assertIn('plr:GetAttribute("Dead")', alive_fn)
        self.assertIn('plr:GetAttribute("Alive")', alive_fn)
        self.assertIn('ALIVE_VALUE_KEYS = {"Health", "HP", "CurrentHealth"}', self.src)
        self.assertIn("ipairs(RIG.ALIVE_VALUE_KEYS)", alive_fn)

    def test_04_uicombo_lifo_release_and_global_uis_end_notification(self):
        self.assertIn("function TB._notifyGlobalEnd(inp, fireTouch)", self.src)
        combo = self.src.split("function TB.sendUiCombo(", 1)[1].split("function TB.sendChannel(", 1)[0]
        self.assertIn("TB._notifyGlobalEnd(", combo)
        self.assertIn("not firedM1 and not firedInp", combo, "Must not send conflicting 3rd MouseButton1 when live GUI signal fired")
        # LIFO release order: sub.m before sub.t before sub.guiEntries
        rel_block = combo.split("if not down then", 1)[1].split("return okAny", 1)[0]
        self.assertLess(rel_block.find("if sub.m then"), rel_block.find("if sub.t then"))
        self.assertLess(rel_block.find("if sub.t then"), rel_block.find("if sub.guiEntries then"))

    def test_05_triggerbot_zero_hold_grace_and_instant_release_on_target_lost(self):
        self.assertIn("GRACE_HOLD = 0,", self.src)
        step = self.src.split("function TB.step(now, lpAliveOverride)", 1)[1].split("function TB.init(", 1)[0]
        self.assertIn('if targetGone or AIMCFG.TbMode == "Hold" or target == nil then', step)
        det = self.src.split("function TB.detectTarget()", 1)[1].split("function TB.step(now, lpAliveOverride)", 1)[0]
        self.assertNotIn("fovCap", det, "Trigger radius must remain independent from the visual FOV circle")
        self.assertIn("local onlyAim = AIMCFG.Enabled and AIMCFG.TbOnlyAim", det)
        self.assertIn("local onlyLocked = AIMCFG.Enabled and AIMCFG.TbOnlyLocked", det)
        self.assertIn("onlyAim and mdl ~= aimMdl", det, "Only Aim must filter to the actual aimed target when Aim is on")


if __name__ == "__main__":
    unittest.main()
