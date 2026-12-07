import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class FovVisibilityAndTriggerSurfacesV4742(unittest.TestCase):
    def test_build_version_and_loadstring_sync(self):
        m = re.search(r'GLB\.BUILD\s*=\s*"(\d+)\.(\d+)\.(\d+)"', TEXT)
        self.assertIsNotNone(m)
        ver = tuple(int(x) for x in m.groups())
        self.assertGreaterEqual(ver, (4, 8, 0))
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_fov_draw_overlay_updates_irtercore_state(self):
        draw_fn = TEXT.split("local function drawOverlay(now)", 1)[1].split("runSelfTest = function()", 1)[0]
        self.assertIn("IRTERCore.inited", draw_fn)
        self.assertIn("IRTERCore:UpdateState(showCircle, SP.circle, SP.fov, v)", draw_fn)

    def test_fov_renderstep_syncs_and_hides_on_empty_viewport(self):
        not_upd = TEXT.split("if not updateSpace() then", 1)[1].split("local okD", 1)[0]
        self.assertIn("IRTERCore:UpdateState(false)", not_upd)
        col_sync = TEXT.split("IRTERCore:UpdateState(nil, nil, nil, nil, circleCol)", 1)[1][:120]
        self.assertIn("IRTERCore:Render(dt)", col_sync)

    def test_trigger_automation_is_removed_but_fov_overlay_is_retained(self):
        self.assertNotIn("TB.detectTarget", TEXT)
        code = "\n".join(line.split("--", 1)[0] for line in TEXT.splitlines())
        self.assertNotIn("Triggerbot", code)
        self.assertNotIn("VirtualInputManager", TEXT)
        fov_render = TEXT.split("function IRTERCore:Render(_dt)", 1)[1].split("function IRTERCore:Init(", 1)[0]
        self.assertIn("toCam.Unit * 1.6", fov_render)


if __name__ == "__main__":
    unittest.main()
