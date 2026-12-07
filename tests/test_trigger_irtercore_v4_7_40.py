"""IRTERCore retains the FOV overlay only; its former trigger layers are removed."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
CODE = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())


class FovOverlayOnly(unittest.TestCase):
    def test_fov_irtercore_remains_wired(self):
        for marker in ("function IRTERCore:Render(_dt)", "function IRTERCore:Init(", "function IRTERCore:SetMode(", "IRTERCore:UpdateState(showCircle, SP.circle, SP.fov, v)"):
            self.assertIn(marker, CODE)

    def test_trigger_layers_and_config_are_absent(self):
        for marker in ("RenderTrigger", "BindTrigger", "GetTriggerMode", "TbRenderMode", "tbTopGui", "tbInGameGui", "TbEnabled"):
            self.assertNotIn(marker.lower(), CODE.lower())

    def test_fov_overlay_mode_settings_remain(self):
        self.assertIn('FovRenderMode = "TopOverlay"', CODE)
        self.assertIn('"InWorld3D"', CODE)
        self.assertIn("IRTERCore:SetMode(A.FovRenderMode or \"TopOverlay\", true)", CODE)


if __name__ == "__main__":
    unittest.main()
