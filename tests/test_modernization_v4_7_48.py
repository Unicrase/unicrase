import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class ModernizationV4748(unittest.TestCase):
    def test_version_and_sync(self):
        self.assertRegex(TEXT, r'GLB\.BUILD = "4\.7\.(?:4[89]|[5-9]\d)"')
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_persistent_ui_registries_and_cleanup(self):
        # UI registries must NOT use weak keys (__mode = "k") so Luau GC never drops live UI instances
        for decl in (
            "GLB.corners = {}",
            "GLB.accents = {}",
            "GLB.floatScales = {}",
            "GLB.cards = {}",
            "GLB.lists = {}",
            "GLB.grids = {}",
            "GLB.labels = {}",
            "GLB.side = {}",
            "GLB.strokes = {}",
            "GLB.fields = {}",
            "local glass, glassNow = {}, 0",
            "local gridCols, grids = 1, {}",
            "function GLB.clearUiRegistries()",
        ):
            self.assertIn(decl, TEXT)
        self.assertIn("if GLB.clearUiRegistries then GLB.clearUiRegistries() end", TEXT)

    def test_single_uiscale_pulse_and_tween_cleanup(self):
        pulse_fn = TEXT.split("pulse = function(", 1)[1].split("GLB.pulsing =", 1)[0]
        self.assertIn('o:FindFirstChild("PulseScale")', pulse_fn)
        self.assertIn('o:FindFirstChildOfClass("UIScale")', pulse_fn)
        self.assertIn("GLB.floatScales[sc]", pulse_fn)
        self.assertIn("if next(m) == nil then activeTweens[o] = nil end", TEXT)

    def test_rig_ttl_caches_and_perf_guards(self):
        self.assertIn("RIG._partCache = setmetatable({}, {__mode = \"k\"})", TEXT)
        self.assertIn("RIG._skelCache = setmetatable({}, {__mode = \"k\"})", TEXT)
        self.assertIn("if not force and not GLB.menuOpen and not TB.moving then return end", TEXT)
        self.assertIn("if not self._dirty and (now - (self._lastRenderT or 0)) < 0.003 then return end", TEXT)
        self.assertIn("if not self._tbDirty and (now - (self._lastTbRenderT or 0)) < 0.003 then return end", TEXT)
        self.assertIn("if #snap > 0 or (GLB.menuOpen and press(i)) then", TEXT)

    def test_mobile_aim_auto_and_crosshair_safety(self):
        self.assertIn(
            "if not UIS.TouchEnabled and UIS.MouseEnabled and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then",
            TEXT,
        )
        self.assertIn('local pg = LP:FindFirstChildOfClass("PlayerGui")', TEXT)
        self.assertIn("if shade.Visible and not actions.Visible and press(i) then hide(false) end", TEXT)

    def test_rounded_corners_and_smooth_animations(self):
        self.assertIn("Radius = 13", TEXT)
        self.assertIn("rr(panel, 16)", TEXT)
        self.assertIn("rr(box, 14)", TEXT)
        self.assertIn("rr(bar, 14)", TEXT)
        self.assertIn("tween(segInd, GLB.TWEEN.pop, {Position = pos})", TEXT)
        self.assertIn("tween(detail, GLB.TWEEN.smooth, {Position = O(0, 0)})", TEXT)
        self.assertIn("GLB.TWEEN.pulse(sw, 0.88, GLB.TWEEN.pop)", TEXT)


if __name__ == "__main__":
    unittest.main()
