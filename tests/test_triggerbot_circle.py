"""Tests for the on-screen Fire Circle Triggerbot (v4.7.31)."""
import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


class FireCircleTriggerbot(unittest.TestCase):
    def test_config_fields_and_normalization(self):
        aim_block = TEXT.split("local AIMCFG = {", 1)[1].split("local UICFG =", 1)[0]
        for key in ("TbEnabled", "TbShowPad", "TbPadX", "TbPadY", "TbPadSize",
                    "TbDelay", "TbHold", "TbRadius", "TbMode", "TbSignal"):
            self.assertRegex(aim_block, r"\b" + key + r"\s*=", key)
        self.assertIn('if not table.find({"Hold", "Tap", "Burst"}, AIMCFG.TbMode) then AIMCFG.TbMode = "Hold" end', TEXT)
        self.assertIn('if not table.find({"Auto", "Hybrid", "Touch", "Mouse", "Gui", "Tool"}, AIMCFG.TbSignal)', TEXT)

    def test_circle_overlay_and_move_resize_controls(self):
        self.assertIn('Name = "EnkaisyTriggerPad"', TEXT)
        self.assertIn('Name = "EnkaisyTriggerBar"', TEXT)
        self.assertIn('setp(pad, "Active", TB.moving)', TEXT, "вне режима перемещения круг не должен перехватывать нажатия")
        self.assertIn('Move / resize fire circle', TEXT)
        self.assertIn('Fire circle size (px)', TEXT)
        self.assertIn('Reset fire circle', TEXT)
        self.assertIn('− размер', TEXT)
        self.assertIn('+ размер', TEXT)

    def test_signal_dispatch_supports_gui_touch_mouse_and_tool(self):
        self.assertIn("function TB.findButtonAt(cx, cy)", TEXT)
        self.assertIn("GetGuiObjectsAtPosition", TEXT)
        self.assertIn("SendTouchEvent", TEXT)
        self.assertIn("SendMouseButtonEvent", TEXT)
        self.assertIn("tool:Activate()", TEXT)
        self.assertIn("function TB.sendSignal(down, cx, cy)", TEXT)

    def test_detection_respects_aim_filters_and_releases_on_stop(self):
        det = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(now, lpAliveOverride)", 1)[0]
        self.assertIn("ViewportPointToRay", det)
        self.assertIn("ctx.resolveTargetPart or ctx.getTargetPart", det)
        self.assertIn("ctx.eachTarget", det)
        self.assertIn("ctx.isVisible(scanModel, scanPart)", det)
        stop_fn = TEXT.split("function TB.stop()", 1)[1].split("-- ===== Aim assist", 1)[0]
        self.assertIn("TB.release()", stop_fn)
        self.assertIn("TB.pad:Destroy()", stop_fn)
        self.assertIn("TB.bar:Destroy()", stop_fn)

    def test_trigger_radius_is_not_accidentally_capped_by_fov_and_scans_are_throttled(self):
        det = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(now, lpAliveOverride)", 1)[0]
        self.assertNotIn("fovCap", det)
        self.assertNotIn("ctx.SP.circle", det)
        self.assertIn("local onlyAim = AIMCFG.Enabled and AIMCFG.TbOnlyAim", det)
        self.assertIn("onlyAim and mdl ~= aimMdl", det)
        self.assertIn("TB.detectNextAt = tick + 1 / 25", det)
        step = TEXT.split("function TB.step(now, lpAliveOverride)", 1)[1].split("function TB.init(", 1)[0]
        self.assertNotIn("AIMCFG.Enabled", step, "Triggerbot must not depend on Aim being enabled")
        self.assertIn("TB.detectCached = mdl", det)

    def test_ui_cards_exist_and_have_bilingual_help(self):
        ui = TEXT.split("function TB.buildUI(", 1)[1].split("local function startMain()", 1)[0]
        help_block = TEXT.split("helpUI.info = {", 1)[1].split("function helpUI.add", 1)[0]
        for title in (
            "Triggerbot", "Show fire circle", "Fire circle size (px)",
            "Trigger delay (ms)", "Fire hold time (ms)", "Trigger radius (px)",
            "Trigger mode", "Signal method",
        ):
            self.assertIn('"' + title + '"', ui)
            self.assertIn('["' + title + '"]', help_block)

    def test_wired_into_aim_loop_and_cleanup(self):
        self.assertIn("TB.buildUI(tgt, nextOrder, refreshers)", TEXT)
        self.assertIn("TB.init({", TEXT)
        self.assertIn("pcall(TB.step, now, localChar ~= nil and localAlive)", TEXT)
        self.assertIn("TB.setMoving(false)", TEXT)
        self.assertIn("TB.stop()", TEXT)

    def test_dead_or_gone_target_stops_firing_immediately(self):
        alive_fn = TEXT.split("function RIG.alive(m)", 1)[1].split("function RIG.fromPart", 1)[0]
        self.assertIn("IsDescendantOf(Workspace)", alive_fn)
        self.assertIn("HumanoidStateType.Dead", alive_fn)
        self.assertIn('GetAttribute("Dead")', alive_fn)
        send_gui = TEXT.split("function TB.sendGui(", 1)[1].split("function TB.sendTouch(", 1)[0]
        self.assertNotIn("MouseButton1Click", send_gui, "release must not fire Click after target dies")
        self.assertNotIn("btn.Activated", send_gui, "release must not fire Activated after target dies")
        send_sig = TEXT.split("function TB.sendSignal(", 1)[1].split("function TB.press(", 1)[0]
        self.assertIn("TB.activeChannel", send_sig, "release must match the exact pressed channel")
        step_fn = TEXT.split("function TB.step(now, lpAliveOverride)", 1)[1].split("function TB.init(", 1)[0]
        self.assertIn("lpAlive", step_fn)
        self.assertIn("targetGone", step_fn)
        self.assertIn('targetGone or AIMCFG.TbMode == "Hold"', step_fn)

    def test_stability_upgrades_pierce_visibility_failsafes_and_diagnostics(self):
        aim_block = TEXT.split("local AIMCFG = {", 1)[1].split("local UICFG =", 1)[0]
        for key in ("TbNeedTool", "TbSkipShield"):
            self.assertRegex(aim_block, r"\b" + key + r"\s*=", key)
        self.assertIn("function TB.isGuiVisible(obj)", TEXT)
        find_fn = TEXT.split("function TB.findButtonAt(", 1)[1].split("function TB.sendGui(", 1)[0]
        self.assertIn('FindFirstAncestorWhichIsA("GuiButton")', find_fn)
        self.assertIn("TB.isGuiVisible(btn)", find_fn)
        send_gui = TEXT.split("function TB.sendGui(", 1)[1].split("function TB.sendTouch(", 1)[0]
        self.assertIn("getconnections", send_gui)
        send_mouse = TEXT.split("function TB.sendMouse(", 1)[1].split("function TB.sendTool(", 1)[0]
        self.assertIn("mouse1press", send_mouse)
        self.assertIn("mouse1release", send_mouse)
        det = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(now, lpAliveOverride)", 1)[0]
        self.assertIn("TB.BODY_PARTS", det)
        self.assertIn("IgnoreWater = true", det)
        step_fn = TEXT.split("function TB.step(now, lpAliveOverride)", 1)[1].split("function TB.init(", 1)[0]
        self.assertIn("GetFocusedTextBox", step_fn)
        self.assertIn("TB.GRACE_HOLD", step_fn)
        self.assertIn("hasTool", step_fn)
        init_fn = TEXT.split("function TB.init(", 1)[1].split("function TB.stop()", 1)[0]
        self.assertIn("CharacterRemoving", init_fn)
        self.assertIn("WindowFocusReleased", init_fn)
        ui = TEXT.split("function TB.buildUI(", 1)[1].split("local function startMain()", 1)[0]
        help_block = TEXT.split("helpUI.info = {", 1)[1].split("function helpUI.add", 1)[0]
        for title in ("Require weapon (Tool)", "Skip ForceField"):
            self.assertIn('"' + title + '"', ui)
            self.assertIn('["' + title + '"]', help_block)
        self.assertIn("Test fire signal", ui)
        self.assertIn("TB.testSignal()", ui)


if __name__ == "__main__":
    unittest.main()
