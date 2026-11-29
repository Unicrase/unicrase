"""Tests for the floating Keybinds quick-toggle menu and keyboard hotkeys (v4.7.32)."""
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


class KeybindsMenu(unittest.TestCase):
    def test_uicfg_declares_and_normalizes_keybinds(self):
        ui_block = TEXT.split("local UICFG = {", 1)[1].split("local WIN_MIN_W", 1)[0]
        for key in ("KbShow", "KbCollapsed", "KbX", "KbY",
                    "KbAimKey", "KbTrigKey", "KbEspKey", "KbRcsKey"):
            self.assertIn(key + " =", ui_block, key)
        self.assertIn('if type(UICFG.KbShow) ~= "boolean" then UICFG.KbShow = false end', TEXT)
        self.assertIn("UICFG.KbX = math.clamp", TEXT)
        self.assertIn("UICFG.KbY = math.clamp", TEXT)

    def test_keybinds_panel_and_items(self):
        self.assertIn('Name = "EnkaisyKeybinds"', TEXT)
        self.assertIn("function KB.init(og)", TEXT)
        self.assertIn("function KB.refresh()", TEXT)
        self.assertIn("function KB.stop()", TEXT)
        kb_items = TEXT.split("KB.ITEMS = {", 1)[1].split("function KB.refresh()", 1)[0]
        for item_id in ('id = "Aim"', 'id = "Trigger"', 'id = "ESP"', 'id = "RCS"'):
            self.assertIn(item_id, kb_items)
        self.assertIn("TB.release()", kb_items, "toggling Trigger off from Keybinds must release fire")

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
