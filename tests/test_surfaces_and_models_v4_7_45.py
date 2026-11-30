import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class SurfacesAndModelsV4745(unittest.TestCase):
    def test_build_version_and_loadstring_sync(self):
        self.assertRegex(TEXT, r'GLB\.BUILD = "4\.7\.(?:4[5-9]|[5-9]\d)"')
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_triggerbot_universal_surfaces_and_hybrid_signal(self):
        # Raw coordinate conversion with IgnoreGuiInset awareness
        self.assertIn("function TB.toRawPoint(obj, cx, cy, ix, iy)", TEXT)
        self.assertIn("sg and not sg.IgnoreGuiInset", TEXT)
        # 13-point scan across PlayerGui and CoreGui with 3-tier priority (btn -> panel -> zone)
        find_fn = TEXT.split("function TB.findButtonAt(cx, cy)", 1)[1].split("function TB.sendGui(", 1)[0]
        self.assertIn("CoreGui", find_fn)
        self.assertIn("FindFirstChildWhichIsA(\"GuiButton\")", find_fn)
        self.assertIn('return btn, rx, ry, "btn"', find_fn)
        self.assertIn('if panelObj then return panelObj, panelX, panelY, "panel" end', find_fn)
        self.assertIn('if zoneObj then return zoneObj, zoneX, zoneY, "zone" end', find_fn)
        # Isolated TOUCH_ID = 9 (never collides with finger 0/1 camera rotation on phones!)
        # + SendMouseMoveEvent guarded by `not UIS.TouchEnabled` so mobile camera swipe never breaks!
        self.assertIn("TOUCH_ID = 9", TEXT)
        send_mouse = TEXT.split("function TB.sendMouse(", 1)[1].split("function TB.sendTool(", 1)[0]
        self.assertIn("if not UIS.TouchEnabled then", send_mouse)
        self.assertIn("SendMouseMoveEvent(cx, cy, game)", send_mouse)
        self.assertIn("SendMouseButtonEvent(cx, cy, 0, down, game, 0)", send_mouse)
        # Hybrid mobile-safe (no mouse calls on TouchEnabled) + touchOnWorld camera protection
        self.assertIn("function TB.sendHybrid(down, cx, cy, surfKind)", TEXT)
        self.assertIn("TB.touchOnWorld = true", TEXT)
        self.assertIn("if TB.touchOnWorld and UIS.TouchEnabled and (now - TB.pressedAt) >= 0.025 then", TEXT)
        self.assertIn("function TB.findWorldSurfaceAt(cx, cy)", TEXT)
        self.assertIn("for _ = 1, 12 do", TEXT)
        self.assertIn("inst.Transparency >= 0.92", TEXT)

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
        # Integrated into Aim, ESP, Hitbox, Skeleton, Triggerbot
        self.assertIn("local hpNow, hpMax = RIG.health(char)", TEXT)
        self.assertIn("local hpNow, hpMax = RIG.health(model)", TEXT)
        self.assertIn("local player = RIG.playerOf(model)", TEXT)
        self.assertIn("local customPlr = RIG.playerOf(m)", TEXT)
        self.assertIn("rig.skeletonPairs(char)", TEXT)
        self.assertIn("RIG.buildModelUI(tgt, nextOrder, refreshers, scanModels, pruneModels, updAll)", TEXT)


if __name__ == "__main__":
    unittest.main()
