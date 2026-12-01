"""Team discovery and per-feature team exclusion regression tests."""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


class TeamExclusions(unittest.TestCase):
    def test_team_exclusions_are_persisted_and_sanitized(self):
        cfg = TEXT.split("local CFG = {", 1)[1].split("\n}", 1)[0]
        self.assertIn("TeamExclusions = {}", cfg)
        normalizer = TEXT.split("-- Нормализуем список исключений команд из сейва", 1)[1].split("-- Раньше здесь", 1)[0]
        for feature in ('"Aim"', '"Trigger"', '"WH"'):
            self.assertIn(feature, normalizer)
        self.assertIn("function GLB.teamExcluded(plr, feature)", TEXT)

    def test_each_module_checks_its_own_team_flag(self):
        self.assertIn('GLB.teamExcluded(plr, "WH")', TEXT)
        aim = TEXT.split("local function isTeammate(plr, feature)", 1)[1].split("-- единый обход целей", 1)[0]
        self.assertIn('GLB.teamExcluded(plr, feature or "Aim")', aim)
        targets = TEXT.split("local function eachTarget(fn, feature)", 1)[1].split("-- ближайшая к прицелу цель", 1)[0]
        self.assertIn('feature == "TargetTrigger" and "Trigger"', targets)
        self.assertIn('feature == "TargetWH" and "WH"', targets)
        self.assertIn('getTargetPart = function(model) return getTargetPart(model, "Trigger") end', TEXT)
        self.assertIn('not isTeammate(plr, "Trigger")', TEXT)

    def test_team_picker_scans_searches_and_saves_individual_feature_choices(self):
        ui = TEXT.split("function GLB.buildTeamExclusionUI", 1)[1].split("local function startMain()", 1)[0]
        self.assertIn('game:GetService("Teams")', ui)
        self.assertIn("teamService:GetTeams()", ui)
        self.assertIn('search:GetPropertyChangedSignal("Text"), filterRows', ui)
        self.assertIn('teamService.ChildAdded', ui)
        self.assertIn('teamService.ChildRemoved', ui)
        for label in ('"AIM"', '"TRIG"', '"WH"'):
            self.assertIn(label, ui)
        self.assertIn("CFG.TeamExclusions[teamName]", ui)
        self.assertIn("if entry[feature] == true then entry[feature] = nil else entry[feature] = true end", ui)
        self.assertIn("saveSoon()", ui)
        self.assertIn("updAll()", TEXT.split('GLB.buildTeamExclusionUI(tgt, nextOrder, function()', 1)[1].split("end)", 1)[0])


if __name__ == "__main__":
    unittest.main()
