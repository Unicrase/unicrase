import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class TestUIAuditV4741(unittest.TestCase):
    def test_build_is_at_least_4_7_41(self):
        m = re.search(r'GLB\.BUILD\s*=\s*"(\d+)\.(\d+)\.(\d+)"', SRC)
        self.assertIsNotNone(m)
        self.assertGreaterEqual(tuple(int(x) for x in m.groups()), (4, 7, 41))

    def test_hoverable_respects_user_btn_stroke_alpha(self):
        m = re.search(r"local function hoverable\(.*?\nend", SRC, re.S)
        self.assertIsNotNone(m)
        body = m.group(0)
        self.assertIn("btnStrokeT(t)", body)

    def test_button_variants_and_primary_gradient(self):
        m = re.search(r"local function button\(.*?\nend", SRC, re.S)
        self.assertIsNotNone(m)
        body = m.group(0)
        self.assertIn("bgHover = \"Sel\"", body)
        self.assertIn("bgDown = \"Hi\"", body)
        self.assertIn("C.DangerBg", body)
        self.assertIn("UIGradient", body)

    def test_field_focus_and_switch_stroke(self):
        m_field = re.search(r"function Skin\.field\(box\).*?\nend", SRC, re.S)
        self.assertIsNotNone(m_field)
        self.assertIn("Color = C.Acc", m_field.group(0))
        self.assertIn("btnStrokeT(OUT.Idle)", m_field.group(0))

        m_sw = re.search(r"local function makeSwitch\(.*?\nend", SRC, re.S)
        self.assertIsNotNone(m_sw)
        self.assertIn("trStroke", m_sw.group(0))
        self.assertIn("O(36, 20)", m_sw.group(0))
        self.assertIn("O(14, 14)", m_sw.group(0))

    def test_header_accent_icon_button_and_toggle_strip(self):
        self.assertIn('Name = "HeaderAccent"', SRC)
        m_icon = re.search(r"function Skin\.iconButton\(.*?\nend", SRC, re.S)
        self.assertIsNotNone(m_icon)
        self.assertIn("C.DangerBg", m_icon.group(0))
        self.assertIn("PulseScale", m_icon.group(0))
        m_tc = re.search(r"local function toggleCard\(.*?\nend", SRC, re.S)
        self.assertIsNotNone(m_tc)
        self.assertIn('Name = "ActiveStrip"', m_tc.group(0))
        self.assertIn('accent(strip, "BackgroundColor3")', m_tc.group(0))

    def test_keybinds_mode_badges(self):
        self.assertIn('return m == "InWorld3D" and "3D" or m == "InGameUI" and "UI" or "TOP"', SRC)
        self.assertIn("local stateTxt = item.badge and item.badge()", SRC)

    def test_removed_automation_has_no_runtime_code(self):
        code = "\n".join(line.split("--", 1)[0] for line in SRC.splitlines())
        for token in ("TB.", "EnkaisyRCS", "VirtualInputManager", "firesignal", "SendTouchEvent"):
            self.assertNotIn(token, code)

    def test_full_reset_preserves_rpx_and_syncs_all_subsystems(self):
        m = re.search(r"local function fullReset\(\).*?\n\tend", SRC, re.S)
        self.assertIsNotNone(m)
        body = m.group(0)
        self.assertIn("AIMCFG.Rpx = true", body)
        self.assertIn('IRTERCore:SetMode("TopOverlay", true)', body)
        self.assertIn("KB.rebuildRows()", body)
        self.assertIn("KB.refresh()", body)
        self.assertIn("UIPlus.paintStatus()", body)
        self.assertIn('UIPlus.toast("Сброс выполнен"', body)

    def test_button_spring_helpers_defined_no_bare_globals(self):
        self.assertIn("GLB.TWEEN = {", SRC)
        self.assertIn("function GLB.spring(", SRC)
        self.assertIn("function GLB.isPulsing(", SRC)
        code_lines = [l for l in SRC.splitlines() if not l.lstrip().startswith("--")]
        code = "\n".join(code_lines)
        self.assertIsNone(re.search(r"(?<![.\w])TWEEN\.", code))
        self.assertIsNone(re.search(r"(?<![.\w])spring\(", code))
        self.assertIsNone(re.search(r"(?<![.\w])isPulsing\(", code))

    def test_loadstring_and_generated_build_match_stable_source(self):
        ls = (ROOT / "loadstring.lua").read_text(encoding="utf-8")
        self.assertEqual(SRC, ls)
        build = (ROOT / "build/Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
        self.assertIn('GLB.BUILD = "4.9.7"', build)
        self.assertEqual(build, (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8"))


if __name__ == "__main__":
    unittest.main()
