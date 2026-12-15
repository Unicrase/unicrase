"""IRTERCore display-mode controller for the FOV circle (v4.7.37)."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class IRTERCoreModesTests(unittest.TestCase):
    def test_module_and_public_api_exist(self):
        for marker in (
            "IRTERCore = {",
            "_G.IRTERCore = IRTERCore",
            'MODES = {"TopOverlay", "InGameUI", "InWorld3D"}',
            "TOP_DISPLAY_ORDER = 2147483647",
            "function IRTERCore:SetMode(",
            "function IRTERCore:GetMode(",
            "function IRTERCore:CycleMode(",
            "function IRTERCore:SetDisplayOrder(",
            "function IRTERCore:SetWorldAnchor(",
            "function IRTERCore:SetWorldPoint(",
            "function IRTERCore:OnModeChanged(",
            "function IRTERCore:Render(",
            "function IRTERCore:Init(",
            "function IRTERCore:Stop(",
            "function IRTERCore.buildUI(",
        ):
            self.assertIn(marker, TEXT)

    def test_three_modes_and_clean_switching(self):
        start = TEXT.index("function IRTERCore:SetMode(")
        end = TEXT.index("function IRTERCore:CycleMode(", start)
        body = TEXT[start:end]
        self.assertIn("self:HideAll()", body)
        self.assertIn('"TopOverlay"', body)
        self.assertIn('"InGameUI"', body)
        self.assertIn('"InWorld3D"', body)
        self.assertIn("self.TOP_DISPLAY_ORDER", body)
        self.assertIn("AIMCFG.FovUiOrder", body)
        self.assertIn("self:EnsureWorld3D()", body)

    def test_world_3d_occluded_by_geometry_and_uses_renderstepped(self):
        self.assertIn('Name = "IRTERCore_WorldCircle"', TEXT)
        self.assertIn("AlwaysOnTop = false", TEXT)
        self.assertIn("CanCollide = false", TEXT)
        self.assertIn("CanQuery = false", TEXT)
        self.assertIn("RS.RenderStepped:Connect(", TEXT)

    def test_config_keys_ui_cards_and_pcall_isolation(self):
        for key in (
            "FovRenderMode =",
            "FovUiOrder =",
            "FovWorldAnchor =",
            "FovWorldDist =",
            "FovWorldScale =",
        ):
            self.assertIn(key, TEXT)
        for label in (
            '"Circle render mode"',
            '"In-Game UI DisplayOrder"',
            '"3D world anchor"',
            '"3D circle distance (studs)"',
            '"3D circle scale"',
            '"Pin 3D circle here"',
        ):
            self.assertIn(label, TEXT)
        self.assertIn("IRTERCore:Init({", TEXT)
        self.assertIn("pcall(function() IRTERCore:Stop() end)", TEXT)
        self.assertIn("pcall(function() IRTERCore.buildUI(tgt, nextOrder, refreshers) end)", TEXT)


if __name__ == "__main__":
    unittest.main()
