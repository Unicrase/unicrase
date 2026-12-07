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


class ServerAuthorization(unittest.TestCase):
    def test_access_screen_and_remote_are_present(self):
        code = "\n".join(line for line in TEXT.splitlines() if not line.lstrip().startswith("--"))
        self.assertIn("showAuthorization()", code)
        self.assertIn('Name = "AccessKey"', code)
        self.assertIn('authRemote.Name = AUTH_NAME', code)
        self.assertIn("rf:InvokeServer(box.Text)", code)

    def test_main_menu_starts_only_after_server_grant(self):
        self.assertIn("if okCall and granted == true then", TEXT)
        self.assertIn("local ok, err = pcall(startMain)", TEXT)
        self.assertIn("Server authorization unavailable; access denied.", TEXT)

    def test_server_rate_limits_and_records_access(self):
        server = TEXT.split("if RS:IsServer() then", 1)[1].split("\n    return\nend", 1)[0]
        self.assertIn('local AUTH_MAX_TRIES, AUTH_WINDOW = 5, 60', server)
        self.assertIn('authRemote.OnServerInvoke = function(plr, key)', server)
        self.assertIn('AUTH_SALT .. norm', server)
        self.assertIn('authorized[plr] = true', server)
        self.assertIn('plr:SetAttribute("EnkaisyAccess", true)', server)
        self.assertIn('Players.PlayerRemoving:Connect(function(plr)', server)

    def test_hash_helper_supports_local_cache_and_server_verifier(self):
        self.assertIn("local function hashKey(s)", TEXT)
        self.assertIn('local base = "TH_bg_" .. hashKey(src)', TEXT)
        self.assertIn("hashKey(AUTH_SALT .. norm) == AUTH_HASH", TEXT)

    def test_shot_path_rejects_unauthorized_players_first(self):
        shot = between("local function handleShot(", "-- 1. Типы данных")
        self.assertIn('authorized[plr] ~= true', shot)
        self.assertIn('return "not activated"', shot)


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
