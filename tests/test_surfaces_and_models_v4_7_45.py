import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class SurfacesAndModelsV4745(unittest.TestCase):
    def test_build_version_and_loadstring_sync(self):
        self.assertRegex(TEXT, r'GLB\.BUILD = "4\.9\.7"')
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_triggerbot_apis_are_removed_without_losing_rig_support(self):
        for token in ("TB.detectTarget", "VirtualInputManager", "firesignal", "SendTouchEvent"):
            self.assertNotIn(token, TEXT)
        self.assertIn("function RIG.characterLike(m)", TEXT)

    def test_all_model_rig_engine_for_aim_and_esp(self):
        # Config flags + bilingual help entries
        self.assertIn("AllModels = true, CustomPlayers = true", TEXT)
        help_block = TEXT.split("helpUI.info = {", 1)[1].split("function helpUI.add", 1)[0]
        self.assertIn('["All model types (R6/R15/Custom/NPC)"]', help_block)
        self.assertIn('["Custom player rigs"]', help_block)
        # Extended RIG detectors
        for token in (
            "HEAD_NAMES = {",
            "BODY_NAMES = {",
            "ROOT_NAMES = {",
            "SUB_CONTAINERS = {",
            "ENTITY_TAGS = {",
            "ENTITY_FOLDERS = {",
            "MAP_BLACKLIST = {",
            "function RIG.head(m)",
            "function RIG.body(m)",
            "function RIG.health(m)",
            "function RIG.playerOf(m)",
            "function RIG.isMapLike(m)",
            "function RIG.skeletonPairs(m)",
            "function RIG.kind(m)",
            "function RIG.buildModelUI(",
        ):
            self.assertIn(token, TEXT)
        # Integrated into Aim, ESP, Hitbox, Skeleton
        self.assertIn("local hpNow, hpMax = RIG.health(char)", TEXT)
        self.assertIn("local hpNow, hpMax = RIG.health(model)", TEXT)
        self.assertIn("local player = RIG.playerOf(model)", TEXT)
        self.assertIn("local customPlr = RIG.playerOf(m)", TEXT)
        self.assertIn("rig.skeletonPairs(char)", TEXT)
        self.assertIn("RIG.buildModelUI(tgt, nextOrder, refreshers, scanModels, pruneModels, updAll)", TEXT)


if __name__ == "__main__":
    unittest.main()
