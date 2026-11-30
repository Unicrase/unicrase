import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class TestTriggerIRTERCoreV4740(unittest.TestCase):
    def test_build_and_aimcfg_keys(self):
        m = re.search(r'GLB\.BUILD\s*=\s*"(\d+)\.(\d+)\.(\d+)"', SRC)
        self.assertIsNotNone(m)
        self.assertGreaterEqual(tuple(int(x) for x in m.groups()), (4, 7, 40))
        for key in ("TbRenderMode", "TbUiOrder", "TbWorldAnchor", "TbWorldDist", "TbWorldScale"):
            self.assertIn(f"{key} =", SRC)
            self.assertIn(f"AIMCFG.{key}", SRC)

    def test_irtercore_trigger_methods_and_layers(self):
        for fn in (
            "function IRTERCore:GetTriggerMode()",
            "function IRTERCore:OnTriggerModeChanged(fn)",
            "function IRTERCore:UpdateTriggerStatus()",
            "function IRTERCore:EnsureTriggerWorld3D()",
            "function IRTERCore:HideTriggerAll()",
            "function IRTERCore:SetTriggerMode(mode, silent)",
            "function IRTERCore:CycleTriggerMode()",
            "function IRTERCore:SetAllModes(mode, silent)",
            "function IRTERCore:SetTriggerDisplayOrder(order)",
            "function IRTERCore:SetTriggerWorldAnchor(anchor)",
            "function IRTERCore:SetTriggerWorldPoint(pos)",
            "function IRTERCore:UpdateTriggerState(",
            "function IRTERCore:RenderTrigger(_dt)",
            "function IRTERCore:BindTrigger(pad, padStroke, padLbl, playerGui)",
            "function IRTERCore:UnbindTrigger()",
        ):
            self.assertIn(fn, SRC)
        self.assertIn('Name = "IRTERCore_TriggerTopOverlay"', SRC)
        self.assertIn('Name = "IRTERCore_TriggerInGameUI"', SRC)
        self.assertIn('Name = "IRTERCore_WorldTriggerCircle"', SRC)
        self.assertIn("pcall(function() self:RenderTrigger(dt) end)", SRC)

    def test_triggerbot_ui_controls_and_help(self):
        for label in (
            "Trigger display mode",
            "Trigger UI order",
            "Trigger 3D anchor",
            "Trigger 3D dist (st)",
            "Trigger 3D scale",
        ):
            self.assertIn(f'"{label}"', SRC)
            self.assertIn(f'["{label}"] = {{', SRC)
        self.assertIn("Pin trigger 3D circle", SRC)
        self.assertIn('id = "TbCircleMode"', SRC)

    def test_init_order_and_cleanup(self):
        idx_irter = SRC.index("IRTERCore:Init({")
        idx_tb = SRC.index("TB.init({")
        self.assertLess(idx_irter, idx_tb, "IRTERCore:Init must run before TB.init so BindTrigger persists")
        self.assertIn("self:UnbindTrigger()", SRC)


if __name__ == "__main__":
    unittest.main()
