"""Regression coverage for excluding map/interior models from target and ESP scans."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class RigMapFilter(unittest.TestCase):
    def test_map_ancestor_filter_precedes_generic_npc_recognition(self):
        block = TEXT.split("function RIG.isMapLike(m)", 1)[1].split("function RIG.characterLike(m)", 1)[0]
        self.assertIn("local ancestor = m", block)
        self.assertIn("RIG.MAP_BLACKLIST[string.lower(ancestor.Name)]", block)
        self.assertIn("RIG.ENTITY_FOLDERS[string.lower(ancestor.Name)]", block)
        char_like = TEXT.split("function RIG.characterLike(m)", 1)[1].split("function RIG.alive(m)", 1)[0]
        self.assertLess(char_like.index("if RIG.isMapLike(m) then return false end"), char_like.index("if m:FindFirstChildOfClass(\"Humanoid\") then return true end"))

    def test_generic_tags_need_a_rig_shape_and_target_paths_recheck_candidates(self):
        char_like = TEXT.split("function RIG.characterLike(m)", 1)[1].split("function RIG.alive(m)", 1)[0]
        self.assertIn("ipairs(RIG.EXPLICIT_ENTITY_TAGS)", char_like)
        self.assertIn('EXPLICIT_ENTITY_TAGS = {"AimTarget", "Enemy", "NPC", "Bot"', TEXT)
        self.assertIn("RIG.head(m) and (RIG.body(m) or RIG.root(m))", char_like)
        self.assertIn("not RIG.characterLike(model)", TEXT)
        self.assertIn("and RIG.characterLike(m) and RIG.matches(m)", TEXT)


if __name__ == "__main__":
    unittest.main()
