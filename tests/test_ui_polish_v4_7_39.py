import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class TestUIPolishV4739(unittest.TestCase):
    def test_build_version_and_uiplus_declared(self):
        self.assertRegex(SRC, r'GLB\.BUILD = "4\.7\.(?:39|[4-9]\d)"')
        self.assertIn("UIPlus = {", SRC)
        self.assertIn("function UIPlus.toast(", SRC)
        self.assertIn("function UIPlus.enhanceSearch(", SRC)
        self.assertIn("function UIPlus.enhanceHeader(", SRC)
        self.assertIn("function UIPlus.enhanceOpenBtn(", SRC)
        self.assertIn("function UIPlus.paintStatus(", SRC)
        self.assertIn("function UIPlus.stop(", SRC)

    def test_header_quick_toggle_badges_fit_min_window(self):
        # All 4 titleBar badges must fit well inside WIN_MIN_W (440 px) before chrome buttons at -96 px.
        m_esp = re.search(r'Skin\.badge\(titleBar, "ESP", (\d+), (\d+), true, function\(\)', SRC)
        m_aim = re.search(r'Skin\.badge\(titleBar, "AIM", (\d+), (\d+), true, function\(\)', SRC)
        m_tb = re.search(r'Skin\.badge\(titleBar, "TB", (\d+), (\d+), true, function\(\)', SRC)
        m_ver = re.search(r'Skin\.badge\(titleBar, "v" \.\. GLB\.BUILD, (\d+), (\d+)\)', SRC)
        self.assertIsNotNone(m_esp)
        self.assertIsNotNone(m_aim)
        self.assertIsNotNone(m_tb)
        self.assertIsNotNone(m_ver)
        spans = [(int(m.group(1)), int(m.group(1)) + int(m.group(2))) for m in (m_esp, m_aim, m_tb, m_ver)]
        for i in range(len(spans) - 1):
            self.assertLess(spans[i][1], spans[i + 1][0], f"Badges overlap: {spans}")
        self.assertLessEqual(spans[-1][1], 340, f"Version badge crowds window chrome: {spans[-1]}")

    def test_clear_search_and_sidebar_accent_bar(self):
        self.assertIn('Name = "ClearSearch"', SRC)
        self.assertIn("UIPlus.enhanceSearch(side, search)", SRC)
        self.assertIn('Name = "PageDivider"', SRC)
        self.assertIn('Name = "PageSummary"', SRC)
        self.assertIn('Name = "LiveDot"', SRC)
        self.assertRegex(
            SRC,
            r"if t\.bar then\s*put\(t\.bar, \{[\s\S]*?BackgroundTransparency = sel and 0 or 1,[\s\S]*?BackgroundColor3 = C\.Acc",
        )

    def test_slider_and_cycle_tactile_feedback(self):
        self.assertIn("local valStroke = outline(val, 0.85)", SRC)
        self.assertRegex(SRC, r"(?:put\(knob, \{Size = O\(1[67], 1[67]\)\}, true\)|tween\(knob, GLB\.TWEEN\.pop, \{Size = O\(17, 17\)\}\))")
        self.assertIn("put(valStroke, {Color = C.Acc, Transparency = 0.2}, true)", SRC)
        self.assertIn("outline(pill, OUT.Soft)", SRC)

    def test_toast_integrated_and_cleaned_on_stop(self):
        self.assertIn('UIPlus.toast("Circle: " .. norm', SRC)
        self.assertIn('UIPlus.toast("ESP "', SRC)
        self.assertIn('UIPlus.toast("Aim Assist "', SRC)
        self.assertIn('UIPlus.toast("Triggerbot "', SRC)
        self.assertIn("pcall(UIPlus.stop)", SRC)


if __name__ == "__main__":
    unittest.main()
