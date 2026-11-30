"""Regression tests for per-player target filters and multi-select controls."""
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


class PlayerTargetOverrides(unittest.TestCase):
    def test_target_overrides_are_saved_and_loaded(self):
        keys = TEXT.split("local PKEYS = {", 1)[1].split("}", 1)[0]
        for key in ("TargetAim", "TargetTrigger", "TargetWH"):
            self.assertIn(f'"{key}"', keys)
        self.assertIn("pset = pset", TEXT)
        self.assertIn('if t[k] == "On" or t[k] == "Off" then e[k] = t[k] end', TEXT)

    def test_aim_trigger_and_wh_use_separate_player_flags(self):
        each = TEXT.split("local function eachTarget(fn, feature)", 1)[1].split("NX.nearest =", 1)[0]
        self.assertIn('feature = feature or "TargetAim"', each)
        self.assertIn("pv(plr, feature, A.TargetPlayers)", each)
        self.assertIn("pv(cp, feature, A.TargetPlayers)", each)
        self.assertIn('pv(plr, "TargetWH", CFG.Mode ~= "NPC")', TEXT)
        self.assertIn('eachTarget(fn, "TargetTrigger")', TEXT)
        self.assertIn('eachTarget(function(m)', TEXT)
        self.assertIn('end, "TargetWH")', TEXT)

    def test_individual_player_detail_and_multi_select_are_wired(self):
        self.assertIn("function GLB.buildPlayerTargetDetail", TEXT)
        self.assertIn('"WH / ESP", "TargetWH"', TEXT)
        self.assertIn("function GLB.buildPlayerBulkToolbar", TEXT)
        self.assertIn('GLB.buildPlayerBulkToolbar(listView, rowsUI, refreshRows', TEXT)
        self.assertIn('Name = "SelectPlayer"', TEXT)
        self.assertIn("GLB.PlayerSelection[p.UserId]", TEXT)
        self.assertIn('allBtn.Activated', TEXT)
        self.assertIn('noneBtn.Activated', TEXT)
        self.assertIn('local nextValue = "On"', TEXT)
        self.assertIn('entry[spec[2]] = nextValue ~= "Auto" and nextValue or nil', TEXT)

    def test_target_wh_is_per_player_and_still_obeys_global_esp_master(self):
        allowed = TEXT.split("local function allowed(plr, char)", 1)[1].split("-- приоритет цвета", 1)[0]
        self.assertIn("if not CFG.On then return false end", allowed)
        self.assertIn('pv(plr, "TargetWH", CFG.Mode ~= "NPC")', allowed)


if __name__ == "__main__":
    unittest.main()
