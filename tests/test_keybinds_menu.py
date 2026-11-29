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
        for key in ("KbShow", "KbCollapsed", "KbX", "KbY", "KbItems", "KbKeys",
                    "KbAimKey", "KbTrigKey", "KbEspKey", "KbRcsKey"):
            self.assertIn(key + " =", ui_block, key)
        self.assertIn('if type(UICFG.KbShow) ~= "boolean" then UICFG.KbShow = false end', TEXT)
        self.assertIn("UICFG.KbX = math.clamp", TEXT)
        self.assertIn("UICFG.KbY = math.clamp", TEXT)
        self.assertIn('if type(UICFG.KbItems) ~= "table" then', TEXT)

    def test_keybinds_uses_only_valid_palette_keys(self):
        kb_block = TEXT.split("KB = {conns =", 1)[1].split("local function buildAim", 1)[0]
        ui_block = TEXT.split("function KB.buildUI(", 1)[1].split("local function startMain()", 1)[0]
        for block_name, block in (("KB runtime", kb_block), ("KB.buildUI", ui_block)):
            used = set(re.findall(r"\bC\.([A-Za-z_][A-Za-z0-9_]*)", block))
            invalid = used - VALID_PALETTE_KEYS
            self.assertEqual(invalid, set(), f"{block_name} uses undefined C.* keys: {invalid}")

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
