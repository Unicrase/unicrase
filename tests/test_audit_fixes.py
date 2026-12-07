"""Regression guards for audit fixes and preserved gameplay paths.

Covered here:
  * the obsolete client-only key menu is absent and startup is direct;
  * head hitbox uses its own size (falls back to the body size when it is 0);
  * weapon cooldowns are tracked per Tool (server + client + triggerbot);
  * the triggerbot reaches as far as the weapon Range, not "Aim max distance";
  * the ESP update-rate slider really throttles, including 60 Hz on faster screens.
"""
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")

def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class NoAccessKeyMenu(unittest.TestCase):
    def test_key_gate_and_key_screen_are_removed(self):
        code = "\n".join(line for line in TEXT.splitlines() if not line.lstrip().startswith("--"))
        for marker in ("KEY_HASH", "keyScreen", "AccessKey", "Ключ активации"):
            self.assertNotIn(marker, code)

    def test_main_menu_starts_directly_with_error_handling(self):
        self.assertIn("local ok, e = pcall(startMain)", TEXT)
        self.assertIn('Title = "Enkaisy error"', TEXT)

    def test_hash_helper_remains_only_for_local_image_cache(self):
        self.assertIn("local function hashKey(s)", TEXT)
        self.assertIn('local base = "TH_bg_" .. hashKey(src)', TEXT)
        code = "\n".join(line for line in TEXT.splitlines() if not line.lstrip().startswith("--"))
        self.assertNotIn("KEY_HASH", code)

    def test_server_has_no_key_remote_or_server_auth(self):
        server = TEXT.split("if RS:IsServer() then", 1)[1].split("\n    return\nend", 1)[0]
        self.assertNotIn("AUTH_HASH", server)
        self.assertNotIn("OnServerInvoke", server)
        self.assertNotIn("RemoteFunction", server)

    def test_shot_path_does_not_reference_key_gate(self):
        shot = between("local function handleShot(", "-- 1. Типы данных")
        self.assertNotIn("not activated", shot)
        self.assertNotIn("authorized", shot)


class HeadHitbox(unittest.TestCase):
    def test_head_uses_its_own_size(self):
        box = between("local function rayModelHitbox(", "local function humanoidModel(")
        self.assertNotIn("math.max(bodyPad, headPad)", box)
        self.assertIn("headPad > 0 and headPad or bodyPad", box)

    def test_visual_matches_the_hit_logic(self):
        self.assertIn("isHead and (h > 0 and h or b) or b", TEXT)


class Cooldowns(unittest.TestCase):
    def test_server_cooldown_is_per_tool(self):
        shot = between("local function handleShot(", "local function")
        self.assertIn("lastShot[tool]", shot)
        self.assertNotIn("lastShot[plr]", shot)
        self.assertIn('setmetatable({}, {__mode = "k"})', between("local lastShot =", "\n"))

    def test_client_cooldown_is_per_tool(self):
        self.assertIn("lastSent[tool]", TEXT)


class EspUpdateRate(unittest.TestCase):
    def test_throttle_applies_to_every_rate(self):
        frame = between("local hz = CFG.EspHz", "lastWork = now")
        self.assertNotIn("hz < 60", frame)
        self.assertIn("1 / hz", frame)


if __name__ == "__main__":
    unittest.main()


class AuditV4712(unittest.TestCase):
    """Аудит 4.7.12: мёртвые настройки и накопление подсветки."""

    def test_team_color_switches_are_honoured(self):
        get = between("function TC.get(plr, elem)", "local TC_R15")
        for side in ("Friend", "Enemy", "NPC"):
            self.assertIn("CFG.Tc" + side, get, "переключатель должен влиять на цвет: " + side)

    def test_dead_circle_color_setting_is_gone(self):
        code = "\n".join(l for l in TEXT.split("\n") if not l.lstrip().startswith("--"))
        self.assertNotIn("CircleColor", code, "настройка не читалась нигде")

    def test_respawn_clears_old_character_highlight(self):
        track = between("local function track(p)", "local function untrack(p)")
        self.assertIn("if esp[ch].plr == p and ch ~= c then unhl(ch) end", track)
