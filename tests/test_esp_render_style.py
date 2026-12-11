"""Visual-regression guards for the ESP nameplates, health bars and far markers."""
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class EspRenderStyle(unittest.TestCase):
    def test_nameplates_are_compact_padded_and_color_coded(self):
        setup = between("o.nl = new(\"TextLabel\"", "if hum then hum.Died")
        self.assertIn('Name = "Nameplate"', setup)
        self.assertIn("BackgroundTransparency = 0.28", setup)
        self.assertIn("TextStrokeTransparency = 0.78", setup)
        self.assertIn('Name = "NameAccent"', setup)
        self.assertIn("o.nlStroke = stroke(o.nl", setup)
        frame = between("if showName and doLbl then", "local hpOn =")
        self.assertIn("TextBounds.X", frame)
        self.assertIn("utf8.len(txt)", frame)
        self.assertIn('setp(o.nlAccent, "BackgroundColor3", nameColor)', frame)

    def test_health_indicators_have_soft_edges_and_layering(self):
        setup = between('o.bg = new("Frame"', "if hum then hum.Died")
        self.assertIn("round(o.bg, 5)", setup)
        self.assertIn("round(o.bar, 5)", setup)
        self.assertIn("BackgroundTransparency = 0.24", setup)
        self.assertIn("round(o.pct, 6)", setup)

    def test_far_markers_use_a_subtle_tint_and_rounded_stroke(self):
        marker = between("local function markPaint(", "function TC.line(")
        self.assertIn("BackgroundTransparency = 0.96", marker)
        self.assertIn("round(m, 6)", marker)
        self.assertIn("Transparency = 0.16", marker)
        self.assertIn("LineJoinMode = Enum.LineJoinMode.Round", marker)

    def test_outline_width_controls_screen_space_esp_strokes(self):
        config = between("local CFG = {", "local col = {")
        marker = between("local function markPaint(", "function TC.line(")
        line = between("function TC.line(", "function TC.draw(")
        labels = between("if showName and doLbl then", "local hpOn =")
        ui = between('slider("Fill strength"', "-- фильтры целей: рядом с размерами")
        self.assertIn("OutlineWidth = 1.5", config)
        self.assertIn("CFG.OutlineWidth = math.clamp", TEXT)
        self.assertIn('slider("Outline width", "OutlineWidth", 0.5, 4', ui)
        self.assertIn("CFG.OutlineWidth", marker)
        self.assertIn("CFG.OutlineWidth", line)
        self.assertIn('setp(o.nlStroke, "Thickness", CFG.OutlineWidth)', labels)
        self.assertIn("does not expose", TEXT)

    def test_main_esp_layout_orders_follow_all_sliders(self):
        main = between('sectionLabel(pm, "РАЗМЕР И ПРОЗРАЧНОСТЬ"', "-- ===== Страница Color =====")
        self.assertIn('sectionLabel(pm, "ФИЛЬТРЫ", sOrd + 1)', main)
        self.assertIn('toggleCard(pm, "Far marker", sOrd + 2', main)
        self.assertIn('chipGrid(pm, sOrd + 3)', main)
        self.assertIn('cycleCard(pm, "Friends", sOrd + 4', main)
        self.assertIn('LayoutOrder = sOrd + 5', main)
        self.assertIn('buildFriendColor(pm, sOrd + 6', main)

    def test_default_fill_is_less_opaque_without_forcing_overrides(self):
        config = between("local CFG = {", "local col = {")
        self.assertIn("Fill = 0.32, Outline = 0.92", config)
        self.assertIn('return math.max(base, minOn)', TEXT)


if __name__ == "__main__":
    unittest.main()
