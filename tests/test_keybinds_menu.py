"""Tests for the customizable clickable Keybinds floating menu and hotkeys (v4.7.32-33)."""
import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")

VALID_PALETTE_KEYS = {
    "B", "Win", "Side", "Card", "Input", "Line", "Sel", "Hi", "Mut", "W",
    "Dark", "On", "Off", "Danger", "DangerBg", "Good", "Mid", "Bad",
    "Acc", "AccTx", "AccHover", "AccDown",
}


class KeybindsMenu(unittest.TestCase):
    def test_uicfg_declares_and_normalizes_keybinds(self):
        ui_block = TEXT.split("local UICFG = {", 1)[1].split("local WIN_MIN_W", 1)[0]
        for key in ("KbShow", "KbCollapsed", "KbX", "KbY", "KbW", "KbH", "KbScale",
                    "KbItems", "KbKeys", "KbAimKey", "KbTrigKey", "KbEspKey", "KbRcsKey"):
            self.assertIn(key + " =", ui_block, key)
        self.assertIn('if type(UICFG.KbShow) ~= "boolean" then UICFG.KbShow = false end', TEXT)
        self.assertIn("UICFG.KbX = math.clamp", TEXT)
        self.assertIn("UICFG.KbY = math.clamp", TEXT)
        self.assertIn("UICFG.KbW = math.clamp", TEXT)
        self.assertIn("UICFG.KbScale = math.clamp", TEXT)
        self.assertIn('if type(UICFG.KbItems) ~= "table" then', TEXT)

    def test_keybinds_resize_grip_and_sliders(self):
        self.assertIn('Name = "KbResizeGrip"', TEXT)
        self.assertIn("KB.grip = grip", TEXT)
        self.assertIn("KB.rsMoveFn, KB.rsEndFn", TEXT)
        kb_ui = TEXT.split("function KB.buildUI(", 1)[1].split("local function startMain()", 1)[0]
        help_block = TEXT.split("helpUI.info = {", 1)[1].split("function helpUI.add", 1)[0]
        for title in ("Keybinds scale", "Keybinds width (px)", "Keybinds height (px)"):
            self.assertIn('"' + title + '"', kb_ui)
            self.assertIn('["' + title + '"]', help_block)
        self.assertIn("UICFG.KbW, UICFG.KbH, UICFG.KbScale = 176, 0, 1", kb_ui)

    def test_keybinds_uses_only_valid_palette_keys(self):
        # Check EVERY C.<key> across the whole script (prevents C.Bg / C.Bdr regressions anywhere)
        code_only = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())
        used = set(re.findall(r"(?<![A-Za-z0-9_.])C\.([A-Za-z_][A-Za-z0-9_]*)", code_only))
        invalid = used - VALID_PALETTE_KEYS
        self.assertEqual(invalid, set(), f"Script uses undefined C.* keys: {invalid}")

    def test_aim_loop_binds_before_optional_panels_and_panels_are_isolated(self):
        build_aim = TEXT.split("local function buildAim(page, api)", 1)[1].split("function buildHudSettings(", 1)[0]
        aim_bind_pos = build_aim.find('RS:BindToRenderStep("EnkaisyAimAssist"')
        rcs_bind_pos = build_aim.find('RS:BindToRenderStep("EnkaisyRCS"')
        tb_init_pos = build_aim.find("TB.init({")
        kb_init_pos = build_aim.find("KB.init(og)")
        self.assertGreater(aim_bind_pos, 0)
        self.assertGreater(rcs_bind_pos, aim_bind_pos)
        self.assertGreater(tb_init_pos, rcs_bind_pos, "TB.init must run after Aim/RCS BindToRenderStep")
        self.assertGreater(kb_init_pos, rcs_bind_pos, "KB.init must run after Aim/RCS BindToRenderStep")
        self.assertIn("pcall(function() TB.buildUI(tgt, nextOrder, refreshers) end)", build_aim)
        self.assertIn("pcall(function() KB.buildUI(tgt, nextOrder, refreshers) end)", build_aim)
        self.assertIn("pcall(function() KB.init(og) end)", build_aim)

    def test_keybinds_panel_overlay_and_reliable_tap(self):
        self.assertIn('Name = "EnkaisyKeybindsGui"', TEXT)
        self.assertIn("DisplayOrder = 101", TEXT)
        self.assertIn('Name = "EnkaisyKeybinds"', TEXT)
        self.assertIn("function KB.init(og)", TEXT)
        self.assertIn("function KB.refresh()", TEXT)
        self.assertIn("function KB.stop()", TEXT)
        self.assertIn("function KB.bindTap(", TEXT)
        tap_fn = TEXT.split("function KB.bindTap(", 1)[1].split("function KB.clearRows()", 1)[0]
        self.assertIn("InputBegan", tap_fn)
        self.assertIn("InputEnded", tap_fn)
        self.assertIn("Activated", tap_fn)
        find_btn = TEXT.split("function TB.findButtonAt(", 1)[1].split("function TB.sendGui(", 1)[0]
        self.assertIn("sg == KB.gui", find_btn, "Triggerbot must ignore Keybinds buttons")

    def test_keybinds_list_is_touch_scrollable_and_rebuild_resets_offset(self):
        kb_build = TEXT.split("function KB.init(og)", 1)[1].split("function KB.stop()", 1)[0]
        rebuild = TEXT.split("function KB.rebuildRows()", 1)[1].split("function KB.refresh()", 1)[0]
        self.assertIn('CanvasSize = O(0, 128), Active = true', kb_build)
        self.assertIn('setp(body, "CanvasPosition", V2(0, 0))', rebuild)

    def test_mobile_target_scan_rates_are_bounded(self):
        self.assertIn("TB.detectNextAt = tick + 1 / 15", TEXT)
        self.assertIn("NX.pickNextAt = now + 0.05", TEXT)
        self.assertIn("NX.pickNextAt = 0", TEXT)

    def test_catalog_and_add_remove_controls(self):
        kb_items = TEXT.split("KB.ITEMS = {", 1)[1].split("KB.BY_ID = {}", 1)[0]
        for item_id in ("Aim", "Trigger", "ESP", "RCS", "InstantAim", "TargetLock",
                        "FOV", "Hitbox", "HeadHB", "HitboxESP", "Tracers", "Skeleton"):
            self.assertIn(f'id = "{item_id}"', kb_items)
        self.assertIn("TB.release()", kb_items, "toggling Trigger off from Keybinds must release fire")
        for fn in ("function KB.has(", "function KB.add(", "function KB.remove(",
                   "function KB.toggleInMenu(", "function KB.rebuildRows()"):
            self.assertIn(fn, TEXT)
        self.assertIn("KB.editBtn = editBtn", TEXT)
        self.assertIn("KB.toggleInMenu(item.id)", TEXT)

    def test_settings_ui_bilingual_help_and_wiring(self):
        self.assertIn("function KB.buildUI(", TEXT)
        self.assertIn("KB.buildUI(tgt, nextOrder, refreshers)", TEXT)
        self.assertIn("KB.init(og)", TEXT)
        self.assertIn("KB.stop()", TEXT)
        self.assertIn("GLB.aimRefresh = function()", TEXT)
        self.assertIn("GLB.espRefresh = function()", TEXT)
        help_block = TEXT.split("helpUI.info = {", 1)[1].split("function helpUI.add", 1)[0]
        self.assertIn('["Keybinds menu"]', help_block)


if __name__ == "__main__":
    unittest.main()
