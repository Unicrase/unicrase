"""Roblox держит максимум 31 Highlight на клиенте, и выключенный тоже занимает слот.

Раньше подсветка создавалась на каждого отслеживаемого персонажа и только гасилась
(Enabled = false), поэтому после ~31 цели подсветка молча пропадала у остальных.
Эти тесты фиксируют, что экземпляр живёт только у видимой цели.
"""
import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class HighlightLimit(unittest.TestCase):
    def test_highlight_is_created_only_for_visible_targets(self):
        frame = between("local function frame()", "-- ===== Перетаскивание =====")
        self.assertIn("hlSet(char, o, want)", frame)
        self.assertNotIn('setp(o.h, "Enabled"', frame)

    def test_hl_set_destroys_instance_instead_of_disabling(self):
        body = between("local function hlSet(char, o, on)", "local function paintHL(")
        self.assertIn('o.h = new("Highlight"', body)
        self.assertIn("o.h:Destroy()", body)
        self.assertNotIn("Enabled = false", body)

    def test_adornments_do_not_require_the_highlight(self):
        for name in ("TC.draw", "refreshHL", "unhl"):
            body = between("function %s(" % name if name == "TC.draw" else "local function %s(" % name, "\nend")
            self.assertNotIn("o.h.FillColor", body, name)
        self.assertNotIn("o.h.FillColor", TEXT.split("function TC.draw", 1)[1].split("\nend", 1)[0])

    def test_highlight_is_never_left_disabled(self):
        self.assertNotIn('FillTransparency = 1, OutlineTransparency = 1,\n\t\t}, char)\n\trefreshHL()', TEXT)
        self.assertNotIn('"Enabled", false', TEXT)


if __name__ == "__main__":
    unittest.main()
