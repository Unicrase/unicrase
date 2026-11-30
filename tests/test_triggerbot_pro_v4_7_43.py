import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class TriggerbotProV4743(unittest.TestCase):
    def test_build_version_and_loadstring_sync(self):
        self.assertRegex(TEXT, r'GLB\.BUILD = "4\.7\.(?:4[3-9]|[5-9]\d)"')
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_all_pro_config_keys_and_normalization(self):
        cfg_block = TEXT.split("local AIMCFG = {", 1)[1].split("}\n", 1)[0]
        for key in (
            "TbBurstCount", "TbBurstGap", "TbCooldown", "TbJitter",
            "TbHitbox", "TbMaxDist", "TbOnlyAim", "TbOnlyLocked", "TbOnlyAds",
            "TbLeadCheck", "TbPauseReload", "TbHoldGate", "TbHoldKey",
            "TbHoldBtnX", "TbHoldBtnY", "TbHitFlash", "TbFollowAim",
            "TbPreset", "TbSlot",
            "TbSlot1X", "TbSlot1Y", "TbSlot1S",
            "TbSlot2X", "TbSlot2Y", "TbSlot2S",
            "TbSlot3X", "TbSlot3Y", "TbSlot3S",
        ):
            self.assertIn(key, cfg_block, f"Missing AIMCFG key: {key}")

        self.assertIn('table.find({"Hold", "Tap", "Burst"}, AIMCFG.TbMode)', TEXT)
        self.assertIn('table.find({"Any", "Head", "HeadTorso"}, AIMCFG.TbHitbox)', TEXT)
        self.assertIn('table.find({"Custom", "Sniper", "Rifle", "Shotgun", "Pistol"}, AIMCFG.TbPreset)', TEXT)
        self.assertIn('table.find({"E", "Q", "F", "LeftAlt", "LeftShift", "MouseButton2"}, AIMCFG.TbHoldKey)', TEXT)

    def test_presets_slots_and_helpers_present(self):
        for fn in (
            "function TB.getSps(",
            "function TB.saveCurrentSlot()",
            "function TB.selectSlot(",
            "function TB.applyPreset(",
            "function TB.partAllowed(",
            "function TB.isReloading()",
            "function TB.isAdsActive()",
            "function TB.isHoldActive()",
            "function TB.inspectSurface(",
            "function TB.autoSnap()",
            "function TB.ensureHoldBtn()",
            "function TB.updateHoldBtn()",
        ):
            self.assertIn(fn, TEXT, f"Missing helper: {fn}")

        for preset in ("Sniper =", "Rifle =", "Shotgun =", "Pistol ="):
            self.assertIn(preset, TEXT, f"Missing preset: {preset}")

    def test_detect_target_and_step_pro_logic(self):
        detect_fn = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(", 1)[0]
        self.assertIn("TbMaxDist", detect_fn)
        self.assertIn("TbOnlyAim", detect_fn)
        self.assertIn("TbOnlyLocked", detect_fn)
        self.assertIn("TB.partAllowed", detect_fn)
        self.assertIn("TbLeadCheck", detect_fn)
        self.assertIn("getAimLead", detect_fn)

        step_fn = TEXT.split("function TB.step(", 1)[1].split("function TB.init(", 1)[0]
        self.assertIn("TB.isReloading()", step_fn)
        self.assertIn("TB.isHoldActive()", step_fn)
        self.assertIn("TB.isAdsActive()", step_fn)
        self.assertIn("TbJitter", step_fn)
        self.assertIn("TbCooldown", step_fn)
        self.assertIn('AIMCFG.TbMode == "Burst"', step_fn)
        self.assertIn("TbBurstCount", step_fn)
        self.assertIn("TbBurstGap", step_fn)

    def test_build_aim_wiring_and_stop_cleanup(self):
        init_call = TEXT.split("TB.init({", 1)[1].split("isAllowedTarget", 1)[0]
        self.assertIn("getAimTarget", init_call)
        self.assertIn("getLockedModel", init_call)
        self.assertIn("getAimLead", init_call)

        stop_fn = TEXT.split("function TB.stop()", 1)[1].split("-- ===== v4.7.32-33 Keybinds", 1)[0]
        self.assertIn("TB.holdBtn", stop_fn)
        self.assertIn("TB.burstLeft", stop_fn)
        self.assertIn("TB.holdDown", stop_fn)
        self.assertIn("table.clear(TB.shotTimes)", stop_fn)

    def test_ui_and_bilingual_help_complete(self):
        ui_fn = TEXT.split("function TB.buildUI(", 1)[1].split("function TB.buildProUI(", 1)[0]
        self.assertIn("Auto-snap Fire btn", ui_fn)
        self.assertIn('{"Hold", "Tap", "Burst"}', ui_fn)
        self.assertIn("TB.buildProUI(", ui_fn)

        pro_ui = TEXT.split("function TB.buildProUI(", 1)[1].split("function IRTERCore.buildUI", 1)[0]
        cards = (
            "Weapon preset",
            "Fire circle slot",
            "Burst shots",
            "Burst gap (ms)",
            "Post-shot cooldown (ms)",
            "Humanize jitter (±ms)",
            "Trigger hitbox",
            "Trigger max dist (st)",
            "Only while Aim locked",
            "Only on Target Lock",
            "Only while ADS",
            "Lead prediction check",
            "Pause on reload",
            "Hold-to-trigger",
            "Hold trigger key",
            "Circle follows crosshair",
            "Fire hit flash",
        )
        for title in cards:
            self.assertIn(f'"{title}"', pro_ui, f"Missing UI card in TB.buildProUI: {title}")
            self.assertIn(f'["{title}"] =', TEXT, f"Missing bilingual helpUI.info entry: {title}")


if __name__ == "__main__":
    unittest.main()
