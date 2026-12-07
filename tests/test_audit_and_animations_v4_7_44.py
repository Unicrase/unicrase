import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MAIN = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LOADSTRING = ROOT / "loadstring.lua"
TEXT = MAIN.read_text(encoding="utf-8")


class AuditAndAnimationsV4744(unittest.TestCase):
    def test_build_version_and_loadstring_sync(self):
        self.assertRegex(TEXT, r'GLB\.BUILD = "4\.7\.(?:4[4-9]|[5-9]\d)"')
        self.assertEqual(MAIN.read_bytes(), LOADSTRING.read_bytes())

    def test_tween_engine_cancels_conflicts_and_respects_anim_flag(self):
        self.assertIn("local activeTweens = setmetatable({}, {__mode = \"k\"})", TEXT)
        self.assertIn("local function cancelTweenProps(o, props)", TEXT)
        self.assertIn("cancelTweenProps(o, g)", TEXT)
        self.assertIn("if not CFG.Anim or not o.Parent then", TEXT)
        for curve in ("snap", "ui", "smooth", "pop", "spring", "exit", "cancel", "cancelAll", "stopAll", "pulse"):
            self.assertRegex(TEXT, rf"\b{curve}\s*=")

    def test_stability_fixes_present(self):
        # drag() zero-size NaN guard
        self.assertIn("if s.X <= 1e-3 or s.Y <= 1e-3 then return end", TEXT)
        # getPing() protected via pcall + NaN check
        ping_block = TEXT.split("local function getPing()", 1)[1].split("\nend\n", 1)[0]
        self.assertIn("LP:GetNetworkPing()", ping_block)
        self.assertIn("v2 == v2", ping_block)
        # addNpc() alive check inside task.defer
        npc_block = TEXT.split("local function addNpc(inst)", 1)[1].split("\nend\n", 1)[0]
        self.assertIn("if not alive then return end", npc_block)
        # dragMoves / dragEnds protected via pcall and snapshot
        self.assertIn("for fn in dragMoves do pcall(fn, i) end", TEXT)
        self.assertIn("for fn in dragEnds do table.insert(snap, fn) end", TEXT)
        # TB badge & aim.refresh & fullReset & updateSpace sync
        self.assertIn("if TB.pressing then pcall(TB.release, now) end", TEXT)
        self.assertIn("IRTERCore:SetTriggerMode(A.TbRenderMode or \"TopOverlay\", true)", TEXT)
        self.assertIn("IRTERCore:SetTriggerDisplayOrder(A.TbUiOrder or 0)", TEXT)
        # idempotent stop() with tween/drag/TB/KB cleanup
        stop_block = TEXT.split("local stopped = false\nstop = function()", 1)[1].split("\nend\n", 1)[0]
        for token in (
            "if stopped then return end",
            "pcall(GLB.TWEEN.stopAll)",
            "pcall(unlockSF)",
            "table.clear(dragMoves)",
            "table.clear(dragEnds)",
            "pcall(function() TB.stop() end)",
            "pcall(function() KB.stop() end)",
            "table.clear(conns)",
        ):
            self.assertIn(token, stop_block)

    def test_new_and_upgraded_ui_animations(self):
        # makeSwitch stretch morph
        self.assertIn("Size = O(20, 14)", TEXT)
        self.assertIn("GLB.TWEEN.pulse(track, 0.94, GLB.TWEEN.pop)", TEXT)
        # cycleCard pill pop & highlight
        self.assertIn("GLB.TWEEN.pulse(pill, 0.90, GLB.TWEEN.pop)", TEXT)
        # sliderCard track + thumb bounce
        self.assertIn("tween(knob, GLB.TWEEN.pop, {Size = O(17, 17)})", TEXT)
        self.assertIn("tween(track, GLB.TWEEN.ui, {Size = U(1, 0, 0, 7)})", TEXT)
        # UIPlus.toast progress bar + scale exit
        self.assertIn('Name = "Progress"', TEXT)
        self.assertIn("tween(sc, GLB.TWEEN.exit, {Scale = 0.93})", TEXT)
        # helpUI.mount modal open/close transitions
        self.assertIn("local boxScale = new(\"UIScale\", {Scale = 1}, box)", TEXT)
        self.assertIn("tween(boxScale, GLB.TWEEN.spring, {Scale = 1})", TEXT)
        # chrome.maximize smooth resize + setOpen spring + openBtn pop
        self.assertIn("function chrome.maximize(state, anim)", TEXT)
        self.assertIn("tween(scale, GLB.TWEEN.spring, {Scale = k})", TEXT)
        self.assertIn("GLB.TWEEN.pulse(openBtn, 0.80, GLB.TWEEN.spring)", TEXT)
        # tab bar height morph + page title entrance
        self.assertIn("Size = sel and O(3, 18) or O(3, 4)", TEXT)
        self.assertIn("GLB.TWEEN.pulse(t.tile, 0.86, GLB.TWEEN.pop)", TEXT)
        # KB smooth collapse/expand + ClipsDescendants
        self.assertIn("ClipsDescendants = true", TEXT)
        self.assertIn("tween(box, GLB.TWEEN.smooth, {Size = targetSz})", TEXT)
        # the obsolete key screen is gone; the menu starts directly after script setup
        code = "\n".join(line for line in TEXT.splitlines() if not line.lstrip().startswith("--"))
        self.assertNotIn("local function keyScreen", code)
        self.assertIn("local ok, e = pcall(startMain)", code)


if __name__ == "__main__":
    unittest.main()
