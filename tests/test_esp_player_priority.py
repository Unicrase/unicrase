"""Regression tests: player ESP highlights win over NPCs under Roblox's Highlight cap."""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class EspPlayerPriority(unittest.TestCase):
    def test_player_candidates_are_ranked_before_npcs(self):
        frame = TEXT.split("local function frame()", 1)[1].split("-- ===== Перетаскивание =====", 1)[0]
        rank = frame.split("if list then", 1)[1].split("for i, o in list do o.rank = i end", 1)[0]
        self.assertIn("(a.plr ~= nil) ~= (b.plr ~= nil)", rank)
        self.assertIn("return a.plr ~= nil", rank)
        self.assertIn("return a.dist < b.dist", rank)
        self.assertIn("local limited = CFG.Limit and (o.rank or 0) > CFG.LimitN", frame)


if __name__ == "__main__":
    unittest.main()
