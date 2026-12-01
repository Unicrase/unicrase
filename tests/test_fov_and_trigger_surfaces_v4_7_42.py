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
        self.assertGreaterEqual(ver, (4, 7, 42))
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

    def test_trigger_pad_center_and_multi_surface_finder(self):
        self.assertIn("function TB.getPadCenter()", TEXT)
        pad_center = TEXT.split("function TB.getPadCenter()", 1)[1].split("local function tbHasConn", 1)[0]
        self.assertIn("AbsolutePosition", pad_center)
        self.assertIn("AbsoluteSize", pad_center)

        find_fn = TEXT.split("function TB.findButtonAt(", 1)[1].split("function TB.sendGui(", 1)[0]
        self.assertIn("r1", find_fn)
        self.assertIn("r2", find_fn)
        self.assertIn("{cx - ix, cy - iy}, {cx, cy}", find_fn)
        self.assertIn("fullScreen", find_fn)
        self.assertIn("obj.InputBegan", find_fn)
        self.assertIn("obj.Active == true", find_fn)
        self.assertIn("sg == KB.gui", find_fn)
        self.assertIn("IRTERCore.tbTopGui", find_fn)

    def test_trigger_send_gui_supports_input_began_and_clean_auto_fallback(self):
        send_gui = TEXT.split("function TB.sendGui(", 1)[1].split("function TB.sendTouch(", 1)[0]
        self.assertIn("InputBegan", send_gui)
        self.assertIn("InputEnded", send_gui)
        self.assertIn("MouseButton1Down", send_gui)
        self.assertIn("MouseButton1Up", send_gui)
        self.assertIn("heldGuiMode", send_gui)
        self.assertIn("forAuto and TB.getVim() ~= nil", send_gui)

        send_sig = TEXT.split("function TB.sendSignal(", 1)[1].split("function TB.press(", 1)[0]
        self.assertIn("TB.sendGui(true, cx, cy, true)", send_sig)
        self.assertIn("TB.findButtonAt(cx, cy)", send_sig)

        step_fn = TEXT.split("function TB.step(now, lpAliveOverride)", 1)[1].split("function TB.init(", 1)[0]
        self.assertIn("TB.getPadCenter()", step_fn)

        test_sig = TEXT.split("function TB.testSignal()", 1)[1].split("function TB.updateStatus(", 1)[0]
        self.assertIn("TB.getPadCenter()", test_sig)

    def test_trigger_detect_target_handles_surfaces_and_wallcheck(self):
        det = TEXT.split("function TB.detectTarget()", 1)[1].split("function TB.step(", 1)[0]
        self.assertRegex(det, r"for _ = 1, (?:8|1\d) do")
        self.assertIn("IRTERCore.worldPart", det)
        self.assertIn("IRTERCore.tbWorldPart", det)
        self.assertIn("not AIMCFG.WallCheck", det)
        self.assertRegex(det, r"inst\.Transparency >= 0\.(?:45|5)")

    def test_inworld3d_character_anchor_offsets_toward_camera(self):
        fov_render = TEXT.split("function IRTERCore:Render(_dt)", 1)[1].split("function IRTERCore:Init(", 1)[0]
        self.assertIn("toCam.Unit * 1.6", fov_render)
        tb_render = TEXT.split("function IRTERCore:RenderTrigger(_dt)", 1)[1].split("function IRTERCore:BindTrigger(", 1)[0]
        self.assertIn("toCam.Unit * 1.4", tb_render)


if __name__ == "__main__":
    unittest.main()
