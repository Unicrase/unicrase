"""Static guards for the folder layout and the full settings reset.

The menu groups settings by task: every folder holds one job, and settings that
influence each other sit next to each other (Aim smoothness next to sticky,
triggerbot next to its delay/tolerance, hitbox next to its sizes and visual).
"""
import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"


def between(start, end):
    text = SOURCE.read_text(encoding="utf-8")
    return text.split(start, 1)[1].split(end, 1)[0]


class MenuLayout(unittest.TestCase):
    def test_folders_follow_player_flow(self):
        folders = re.findall(r'\{id = "(\w+)"', between("local folders = {", "local repaints = {}"))
        self.assertEqual(
            folders,
            ["Main", "Targets", "Aim", "FOV", "Hitbox", "Color", "Players", "Servers", "Visual", "Appearance"],
        )

    def test_retired_folders_are_gone(self):
        text = SOURCE.read_text(encoding="utf-8")
        self.assertNotIn("pages.Sizes", text)
        self.assertNotIn("pages.Extra", text)
        self.assertNotIn("pages.Trigger", text)
        self.assertNotIn("triggerPage", text)

    def test_removed_features_have_no_settings_left(self):
        text = SOURCE.read_text(encoding="utf-8")
        # шапка-история версий упоминает удалённое — проверяем сам код без строк-комментариев
        code = "\n".join(line for line in text.split("\n") if not line.lstrip().startswith("--"))
        for key in ("SilentR", "TriggerDelay", "TriggerR", "CheckInvuln", "CheckFlash", "CheckSmoke"):
            self.assertNotIn("A." + key, code, key)
            self.assertNotIn('"' + key + '"', code, key)
        # атрибут Tool SilentAim остаётся серверной политикой — в меню его быть не должно
        self.assertNotIn('{"Silent aim", "SilentAim"', code)
        self.assertNotIn("A.SilentAim", code)
        # Старый серверный триггербот и проверки удалены (в 4.7.31 добавлен новый Triggerbot — круг выстрела)
        for title in ("Silent aim", "Trigger delay (sec)", "Trigger tolerance (% of screen)",
                      "Invuln check", "Flash check", "Smoke check", "Select radius (silent), %"):
            self.assertNotIn(title, code, title)

    def test_similar_settings_stay_together(self):
        aim_ui = between("-- ===== UI папок Aim / Targets / Hitbox / FOV =====", "-- ===== Координаты и точка наведения")
        # три параметра наводки — одна группа: скорость, плавность, удержание
        speed = aim_ui.index('"Aim speed"')
        smooth = aim_ui.index('"Aim smoothness"')
        sticker = aim_ui.index('"Sticker (hold on target)"')
        self.assertEqual(aim_ui.count("\n", speed, smooth), 1, "Speed и Smoothness должны идти подряд")
        self.assertEqual(aim_ui.count("\n", smooth, sticker), 1, "Smoothness и Sticker должны идти подряд")
        multipoint = aim_ui.index('"Multipoint"')
        mp_head = aim_ui.index('{"Head", "MPHead"}')
        self.assertLess(mp_head - multipoint, 900, "Multipoint и его части тела — в одной папке Aim")
        hitbox = aim_ui.index('"Hitbox size (studs)"')
        head_hitbox = aim_ui.index('"Head hitbox size (studs)"')
        self.assertEqual(aim_ui.count("\n", hitbox, head_hitbox), 1, "Обычный и головной хитбокс — подряд")

    def test_full_reset_asks_for_confirmation_and_switches_everything_off(self):
        text = SOURCE.read_text(encoding="utf-8")
        self.assertIn('dialog.confirm("Сбросить все настройки?"', text)
        self.assertIn('api.confirm = function', text)
        self.assertIn('danger.Visible = actions.Visible and isDanger and true or false', text)
        reset = text.split("local function fullReset()", 1)[1].split("\n\tend\n", 1)[0]
        for table in ("DEF.CFG", "DEF.AIM"):
            self.assertIn(f"for k, v in {table} do", reset)
        self.assertEqual(reset.count('type(v) == "boolean" then'), 2, "все флаги должны выключаться")


if __name__ == "__main__":
    unittest.main()
