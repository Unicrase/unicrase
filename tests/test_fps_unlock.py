"""Regression checks for the bounded, non-unlocking FPS cap utility."""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
MODULE = (ROOT / "FPS_Unlocker_Mobile_v2_2.lua").read_text(encoding="utf-8")


class FpsCapUtility(unittest.TestCase):
    def test_caps_do_not_request_more_than_standard_60(self):
        self.assertIn("local FPS_STEPS = {30, 45, 60}", MAIN)
        self.assertIn("local FPS_CAPS = {30, 45, 60}", MODULE)
        self.assertIn("local PACING_TIERS = {30, 45, 60}", MODULE)
        self.assertNotRegex(MAIN, r"FPS_STEPS\s*=\s*\{[^}]*\b(?:90|120|144|240)\b")
        self.assertNotRegex(MODULE, r"FPS_CAPS\s*=\s*\{[^}]*\b(?:90|120|144|240)\b")

    def test_legacy_saved_target_is_normalized_and_default_is_safe(self):
        self.assertIn("TargetFps = 60,", MODULE)
        self.assertIn("CFG.TargetFps = normalizeFpsCap(CFG.TargetFps)", MODULE)
        self.assertIn("local function normalizeFpsCap(value)", MODULE)

    def test_fps_cap_does_not_write_scheduler_or_packet_fflags(self):
        for token in ("TaskSchedulerTargetFps", "FFlagTaskSchedulerLimitTargetFpsTo2402",
                      "DFIntMaxProcessPacketsStepsPerCyclic", "NetPacketDrain"):
            self.assertNotIn(token, MODULE)
        cap_code = MODULE.split("function Unlocker.apply()", 1)[1].split("function Unlocker.restore()", 1)[0]
        self.assertIn("CapController.write(target)", cap_code)
        self.assertNotIn("setfflag", MODULE)
        self.assertNotIn("getfflag", MODULE)
        self.assertNotIn("sethiddenproperty", MODULE)
        self.assertNotIn("gethiddenproperty", MODULE)
        self.assertNotIn("gethui", MODULE)
        self.assertNotIn("FFlagMgr", MODULE)

    def test_restore_uses_captured_limit_or_safe_standard_cap(self):
        restore = MODULE.split("function Unlocker.restore()", 1)[1].split("-- ============", 1)[0]
        self.assertIn("CapController.restore()", restore)
        self.assertIn("local target = originalCap or 60", MODULE)
        self.assertIn("local exact = originalCap ~= nil", MODULE)

    def test_config_profiles_and_ui_use_only_valid_targets(self):
        self.assertIn("CFG.TargetFps = normalizeFpsCap(CFG.TargetFps)", MODULE)
        self.assertIn("local FPS_OPTIONS = FPS_CAPS", MODULE)
        self.assertIn("normalizeFpsCap(snap.TargetFps or 120)", MODULE)
        self.assertIn("targetTitle = \"CHOOSE FPS CAP (UP TO 60)\"", MODULE)

    def test_status_does_not_claim_actual_fps_cap_is_confirmed(self):
        self.assertIn("Setter called for target %s · measured %d FPS · %s", MODULE)
        self.assertIn("Without a cap getter, the actual cap cannot be verified.", MODULE)
        self.assertNotIn("Confirmed: %d FPS", MODULE)
        self.assertIn("local expected = sched", MODULE)

    def test_small_viewports_get_constrained_window_dimensions(self):
        self.assertIn("math.clamp(math.floor(vp.X * 0.94), 200, 430)", MODULE)
        self.assertIn("math.clamp(math.floor(vp.Y * 0.90), 180, 520)", MODULE)
        self.assertIn("cam:GetPropertyChangedSignal(\"ViewportSize\"):Connect(updateWindowSize)", MODULE)

    def test_no_automatic_reexecution_after_teleport(self):
        self.assertNotIn("queue_on_teleport", MODULE)
        self.assertNotIn("queueOnTeleport", MODULE)
        self.assertNotIn("AutoExecOnHop", MODULE)

    def test_module_version_and_main_launcher_remain_integrated(self):
        self.assertIn("v2.3.0", MODULE)
        self.assertIn("GLB.FPSUtilityURL", MAIN)
        self.assertIn("function GLB.openFPSUtility()", MAIN)
        self.assertEqual((ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_bytes(),
                         (ROOT / "loadstring.lua").read_bytes())


if __name__ == "__main__":
    unittest.main()
