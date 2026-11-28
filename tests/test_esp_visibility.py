"""ESP: почему цель не подсвечена — видно прямо в меню.

4.7.6: жалоба «ESP не подсвечивает всех врагов». Подсветка не появляется по четырём
причинам: цель дальше ESP max distance, ближе Min distance, выше лимита целей (Limit count)
или мертва (Hide dead). Раньше счётчик показывал только «Players / NPC», и было непонятно,
кого именно скрывает фильтр. Теперь счётчик пишет причину.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class CounterExplainsHiddenTargets(unittest.TestCase):
    def test_hidden_targets_are_counted(self):
        block = between("local hidden = {far = 0", "if counterLbl then")
        self.assertIn("hidden.far", block)
        self.assertIn("hidden.lim", block)
        self.assertIn("hidden.dead", block)

    def test_counter_shows_reason(self):
        block = between("if counterLbl then", "counterLbl.Text = txt")
        for word in ("далеко", "лимит", "мертвы"):
            self.assertIn(word, block, "счётчик не объясняет скрытие: " + word)

    def test_visibility_still_respects_all_filters(self):
        fn = between("local far = (CFG.MaxDist", "if not vis then")
        self.assertIn("CFG.MaxDist", fn)
        self.assertIn("CFG.MinDist", fn)
        self.assertIn("CFG.Limit", fn)
        self.assertIn("CFG.HideDead", fn)


class HighlightFollowsAliveState(unittest.TestCase):
    def test_highlight_enabled_only_for_visible(self):
        block = between("setp(o.h, \"Enabled\"", "local hum = o.hum")
        self.assertIn("vis", block)


if __name__ == "__main__":
    unittest.main()
