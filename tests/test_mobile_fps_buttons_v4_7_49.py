import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class MobileFpsButtonsV4749(unittest.TestCase):
    def test_version_and_sync(self):
        self.assertRegex(TEXT, r'GLB\.BUILD = "4\.7\.(?:49|[5-9]\d)"')
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_mobile_ui_prefers_native_touch_over_fake_firesignal(self):
        send_sig = TEXT.split("function TB.sendSignal(", 1)[1].split("function TB.press(", 1)[0]
        ui_branch = send_sig.split("if onUiSurface then", 1)[1].split("else", 1)[0]
        # Native SendTouchEvent (real C++ InputObject, gameProcessedEvent=true -> camera safe!) must run BEFORE fake firesignal
        # so Bloxstrike / Strike Force / ContextActionGui fire buttons actually shoot!
        self.assertLess(
            ui_branch.index("TB.sendTouch(true, tx, ty)"),
            ui_branch.index("TB.sendGui(true, cx, cy, true)"),
        )
        # Hybrid on mobile also fires native Touch on UI buttons without being blocked by okG
        send_hyb = TEXT.split("function TB.sendHybrid(", 1)[1].split("function TB.sendChannel(", 1)[0]
        self.assertIn("if onUi then", send_hyb)
        self.assertIn("okT = TB.sendTouch(true, cx, cy)", send_hyb)

    def test_empty_tool_marker_does_not_swallow_shot_in_auto(self):
        send_tool = TEXT.split("function TB.sendTool(", 1)[1].split("function TB.sendHybrid(", 1)[0]
        self.assertIn("if down and forAuto and TB._hasConn(tool.Activated) == false then", send_tool)

    def test_inset_calibration_and_scoring_button_finder(self):
        self.assertIn("function TB.getInsetDelta(ix, iy)", TEXT)
        self.assertIn('local probeSg = pg and pg:FindFirstChild("EnkaisyProbe")', TEXT)
        to_raw = TEXT.split("function TB.toRawPoint(", 1)[1].split("function TB.findButtonAt(", 1)[0]
        self.assertIn("TB.getInsetDelta(ix, iy)", to_raw)
        # Keep exact pad point when pad center is already inside the button
        self.assertIn("cx >= left + padX and cx <= right - padX", to_raw)
        find_fn = TEXT.split("function TB.findButtonAt(", 1)[1].split("function TB.sendGui(", 1)[0]
        self.assertIn("considerBtn", find_fn)
        self.assertIn("considerPanel", find_fn)
        self.assertIn("TB._isFireLike(btn)", find_fn)
        self.assertIn("FindFirstChildWhichIsA(\"GuiButton\", true)", find_fn)
        self.assertIn("if not bestBtn and not panelObj and pg then", find_fn)

    def test_rich_input_object_proxy_and_snap_exclusions(self):
        make_inp = TEXT.split("function TB._makeInput(", 1)[1].split("function TB._isFireLike(", 1)[0]
        self.assertIn("KeyCode = Enum.KeyCode.None", make_inp)
        self.assertIn("i.KeyCode == Enum.KeyCode.None", TEXT)
        self.assertNotIn("Enum.KeyCode.Unknown", TEXT)
        self.assertIn("GetPropertyChangedSignal", make_inp)
        self.assertIn("_setState", make_inp)
        self.assertIn("SNAP_EXCLUDE =", TEXT)


if __name__ == "__main__":
    unittest.main()
