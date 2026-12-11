"""Tests for ESP Friends color picker and Aim IgnoreFriends toggle (v4.7.30)."""
import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


class FriendsEspAndAim(unittest.TestCase):
    def test_aim_ignore_friends_config_and_normalization(self):
        aim_block = TEXT.split("local AIMCFG = {", 1)[1].split("local UICFG =", 1)[0]
        self.assertRegex(aim_block, r"\bIgnoreFriends\s*=\s*false\b")
        self.assertIn('if type(AIMCFG.IgnoreFriends) ~= "boolean" then AIMCFG.IgnoreFriends = false end', TEXT)

    def test_friend_lookup_works_for_aim_even_when_esp_friends_off(self):
        self.assertIn("GLB.friendPending = {}", TEXT)
        self.assertIn("function GLB.checkFriendsNow()", TEXT)
        self.assertIn("function GLB.isIgnoredFriend(plr)", TEXT)
        self.assertGreaterEqual(
            TEXT.count("if CFG.FriendMode ~= \"Off\" or AIMCFG.IgnoreFriends then checkFriend(p) end"),
            2,
            "updAll and track must check friends when IgnoreFriends is on",
        )

    def test_aim_skips_friends_in_both_target_paths(self):
        each_fn = TEXT.split("local function eachTarget(fn, feature)", 1)[1].split("NX.nearest =", 1)[0]
        self.assertIn("not GLB.isIgnoredFriend(plr)", each_fn)
        get_part = TEXT.split("local function getTargetPart(model, feature)", 1)[1].split("local function getLead()", 1)[0]
        self.assertIn("GLB.isIgnoredFriend(player)", get_part)

    def test_ignore_friends_toggle_in_targets_and_bilingual_help(self):
        targets_ui = TEXT.split('section("WHO TO TARGET")', 1)[1].split('section("ФИЛЬТР NPC ПО ИМЕНИ")', 1)[0]
        self.assertIn('{"Ignore friends (Aim)", "IgnoreFriends"', targets_ui)
        self.assertIn("GLB.checkFriendsNow()", targets_ui)
        self.assertIn("currentTarget, lockedModel = nil, nil", targets_ui)
        help_block = TEXT.split("helpUI.info = {", 1)[1].split("function helpUI.add", 1)[0]
        self.assertIn('["Ignore friends (Aim)"]', help_block)

    def test_esp_friend_color_picker_helper_and_sync(self):
        self.assertIn("function buildFriendColor(page, order, list)", TEXT)
        helper = TEXT.split("function buildFriendColor(page, order, list)", 1)[1].split("local function startMain()", 1)[0]
        self.assertIn('sectionLabel(page, "FRIEND COLORS", order)', helper)
        self.assertIn("Skin.swatch(", helper)
        self.assertIn('colorTab(elementRow, "Fill"', helper)
        self.assertIn('colorTab(elementRow, "Outline"', helper)
        self.assertIn("function() return col[colorKey] end", helper)
        self.assertIn('colorKey = "FriendOutline"', helper)
        self.assertIn("FriendOutline = {h = 0.60, s = 0.05, v = 0.79}", TEXT)
        self.assertIn("Friend = {h = 0.595, s = 0.074, v = 0.737}", TEXT)
        self.assertIn("local oldFriend = savedColors.Friend", TEXT)
        self.assertIn("local oldFriendOutline = savedColors.FriendOutline", TEXT)
        self.assertIn("or friendLine or TC.get(o.plr, \"Box\")", TEXT)
        self.assertIn('{"FriendOutline", "F. Outline"}', TEXT)
        self.assertIn("GLB.refreshFriendColor = refresh", helper)
        self.assertIn("GLB.refreshPalette", helper)
        self.assertIn("saveSoon()", helper)
        # Called right inside ESP page under Friends and synced from Color page
        esp_block = TEXT.split('cycleCard(pm, "Friends"', 1)[1].split("-- ===== Страница Color =====", 1)[0]
        self.assertIn("buildFriendColor(pm, sOrd + 6, repaints)", esp_block)
        color_block = TEXT.split("-- ===== Страница Color =====", 1)[1].split("-- ===== v4.1: TEAM COLORS", 1)[0]
        self.assertIn("GLB.refreshFriendColor", color_block)
        self.assertIn("GLB.refreshPalette = refreshPicker", color_block)

    def test_friend_color_preserved_over_rainbow_and_hp(self):
        self.assertIn('local isFr = o.plr and CFG.FriendMode == "Color" and friendCache[o.plr.UserId]', TEXT)
        self.assertIn("if want and not marked and not custom and not isFr then", TEXT)


if __name__ == "__main__":
    unittest.main()
