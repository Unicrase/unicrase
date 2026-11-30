"""v4.7.50: Multi-channel mobile UI press engine (Bloxstrike / Strike Force / Android & iOS executors)."""
import os
import re
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MAIN = os.path.join(ROOT, "Enkaisy_Combined_UI_v4_2.lua")


def read_src():
    with open(MAIN, "r", encoding="utf-8") as f:
        return f.read()


class MobileUiComboV4750Test(unittest.TestCase):
    def setUp(self):
        self.src = read_src()

    def test_01_build_version_v4750(self):
        m = re.search(r'GLB\.BUILD\s*=\s*"4\.7\.(\d+)"', self.src)
        self.assertIsNotNone(m, "GLB.BUILD must be 4.7.x")
        self.assertGreaterEqual(int(m.group(1)), 50)

    def test_02_fire_sig_supports_getconnections_and_firesignal(self):
        m = re.search(r"function TB\._fireSig\(.*?\nend\n", self.src, re.S)
        self.assertIsNotNone(m, "TB._fireSig must exist")
        body = m.group(0)
        self.assertIn("getconnections", body)
        self.assertIn("conn.Fire", body)
        self.assertIn("conn.Function", body)
        self.assertIn("firesignal", body)

    def test_03_fire_tap_once_only_fires_on_down_helper(self):
        m = re.search(r"function TB\._fireTapOnce\(.*?\nend\n", self.src, re.S)
        self.assertIsNotNone(m, "TB._fireTapOnce must exist")
        body = m.group(0)
        self.assertIn("TouchTap", body)
        self.assertIn("Activated", body)
        self.assertIn("MouseButton1Click", body)
        self.assertIn("TB._hasConn", body)

    def test_04_send_ui_combo_multi_channel_and_camera_safe(self):
        m = re.search(r"function TB\.sendUiCombo\(.*?function TB\.sendChannel\(", self.src, re.S)
        self.assertIsNotNone(m, "TB.sendUiCombo must exist before TB.sendChannel")
        body = m.group(0)
        self.assertIn("TB._fireSig", body)
        self.assertIn("TB._fireTapOnce", body)
        self.assertIn("TB.sendTouch(true, tx, ty)", body)
        self.assertIn("SendMouseButtonEvent(tx, ty, 0, true, game, 0)", body)
        self.assertNotIn(":SendMouseMoveEvent(", body, "Mobile UI combo must NEVER call SendMouseMoveEvent")
        self.assertIn("TB.uiComboSub", body)
        self.assertIn('"ui:" .. table.concat(parts, "+")', body)
        self.assertIn("TB.sendTouch(false, sub.tx, sub.ty)", body)
        self.assertIn("SendMouseButtonEvent(sub.tx, sub.ty, 0, false, game, 0)", body)

    def test_05_auto_on_ui_surface_uses_uicombo_first(self):
        m = re.search(r"function TB\.sendSignal\(.*?function TB\.press\(", self.src, re.S)
        self.assertIsNotNone(m)
        body = m.group(0)
        idx_ui = body.find("if onUiSurface then")
        self.assertGreater(idx_ui, 0)
        ui_branch = body[idx_ui:idx_ui + 520]
        self.assertIn("TB.sendUiCombo(true, tx, ty, foundObj, surfKind)", ui_branch)
        self.assertLess(
            ui_branch.find("TB.sendUiCombo"),
            ui_branch.find("TB.sendTouch"),
            "onUiSurface must dispatch TB.sendUiCombo before single-channel fallbacks",
        )

    def test_06_unnamed_compact_hud_button_and_safe_inset_guard(self):
        m_raw = re.search(r"function TB\.toRawPoint\(.*?function TB\.findButtonAt\(", self.src, re.S)
        self.assertIsNotNone(m_raw)
        self.assertIn("maxShift", m_raw.group(0), "toRawPoint must guard against DeviceSafeInsets side-notch shift")

        m_find = re.search(r"function TB\.findButtonAt\(.*?function TB\.sendGui\(", self.src, re.S)
        self.assertIsNotNone(m_find)
        self.assertIn("TB._isVisibleGraphic(obj)", m_find.group(0), "findButtonAt must detect compact unnamed visible HUD buttons")


if __name__ == "__main__":
    unittest.main()
