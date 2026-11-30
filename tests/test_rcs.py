"""Guards for the RCS (Recoil Control System) setting in the Aim folder.

Behaviour covered:
  * the feature is off by default and is a plain boolean flag (so the full reset turns it off);
  * it lives in the Aim page, right after the aim settings, with its own section;
  * its three sub-settings (strength / smoothness / suppress) exist and 0% strength means "off";
  * recoil is cancelled in its own render step (after aim assist) and the shot uses the pre-recoil aim;
  * unloading the menu unbinds that step.
"""
import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua"
TEXT = SOURCE.read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class RcsConfig(unittest.TestCase):
    def test_defaults_are_off(self):
        config = between("local AIMCFG = {", "local col = {")
        self.assertIn("Rcs = false", config)
        self.assertIn("RcsSuppress = false", config)
        self.assertIn("RcsStrength = 1", config)
        self.assertRegex(config, r"RcsSmooth = 0\.\d+")

    def test_values_are_sanitised_on_load(self):
        self.assertIn("AIMCFG.RcsStrength = math.clamp(", TEXT)
        self.assertIn("AIMCFG.RcsSmooth = math.clamp(", TEXT)

    def test_full_reset_turns_it_off(self):
        reset = TEXT.split("local function fullReset()", 1)[1].split("\n\tend\n", 1)[0]
        self.assertIn('type(v) == "boolean" then', reset, "флаги, включая Rcs, должны выключаться сбросом")


class RcsLogic(unittest.TestCase):
    def test_core_is_defined_once(self):
        self.assertEqual(TEXT.count("local function rcsStep("), 1)
        self.assertEqual(TEXT.count("local function rcsPulse("), 1)
        self.assertEqual(TEXT.count("local function rcsReset("), 1)
        self.assertEqual(TEXT.count("rcsAimRay("), 0, "луч прошлого выстрела убран: стрельба шла по старому прицелу")

    def test_recoil_pulses_expire(self):
        pulse = between("local function rcsPulse(", "\tlocal function rcsStep(")
        self.assertIn("RCS_PULSE_LIFE", pulse, "импульсы отдачи должны истекать, иначе подавление копится")
        self.assertIn("t = now", pulse)

    def test_suppress_is_recomputed_when_the_game_overwrites_the_camera(self):
        step = between("local function rcsStep(", "\treturn changed\n\tend")
        self.assertIn("rcsLast", step, "поправка считается заново, если камеру переписал движок")

    def test_strength_zero_means_off(self):
        step = between("local function rcsStep(", "\t\tlocal cf = camera.CFrame\n\t\tlocal changed = false")
        self.assertIn("if not A.Rcs or A.RcsStrength <= 0 then", step)
        self.assertIn("rcsReset()", step)

    def test_recoil_step_runs_after_aim_assist(self):
        self.assertIn('BindToRenderStep("EnkaisyAimAssist", Enum.RenderPriority.Camera.Value + 1', TEXT)
        self.assertIn('BindToRenderStep("EnkaisyRCS", Enum.RenderPriority.Camera.Value + 2', TEXT)
        self.assertEqual(TEXT.count('UnbindFromRenderStep("EnkaisyRCS")'), 3, "шаг снимается при старте, выгрузке и создании")

    def test_shot_uses_pre_recoil_aim(self):
        shot = between("local function shoot(tool, forcePart)", "local pickMs, pickWarned")
        # прицел и луч берутся ДО отдачи этого выстрела (отдача приходит уже после FireServer),
        # а не из предыдущего выстрела: иначе с включённым RCS пуля летела в прошлую точку
        self.assertIn("local preCf = camera.CFrame", shot)
        self.assertIn("local ray = camera:ViewportPointToRay(SP.aim.X, SP.aim.Y)", shot)
        self.assertNotIn("rcsAimRay", shot)
        self.assertIn("rcsRef = {cf = preCf, t = t}", shot, "прицел запоминается при выстреле")
        self.assertIn("rcsPulse(tool)", shot)


class RcsUi(unittest.TestCase):
    def setUp(self):
        self.aim_ui = between("-- ===== UI папок Aim / Targets / Hitbox / FOV =====", "-- ===== Координаты и точка наведения")

    def test_section_is_in_the_aim_folder_after_aim_settings(self):
        self.assertIn('section("RCS — RECOIL CONTROL")', self.aim_ui)
        self.assertGreater(self.aim_ui.index('section("RCS — RECOIL CONTROL")'),
                           self.aim_ui.index('slider("Aim max distance"'))
        self.assertLess(self.aim_ui.index('section("RCS — RECOIL CONTROL")'),
                        self.aim_ui.index('section("TARGET LOCK")'))

    def test_cards_exist_with_values(self):
        self.assertIn('toggleCard(tgt, "RCS (recoil control)"', self.aim_ui)
        self.assertIn('toggleCard(tgt, "RCS suppress (no kick)"', self.aim_ui)
        self.assertIn('sliderCard(tgt, "RCS strength"', self.aim_ui)
        self.assertIn('sliderCard(tgt, "RCS smoothness"', self.aim_ui)
        self.assertIn('"instant"', self.aim_ui, "плавность 0 показывает instant")

    def test_sub_settings_grey_out_while_master_is_off(self):
        self.assertIn("local function paintRcs()", self.aim_ui)
        self.assertIn("local dim = A.Rcs and 0 or 0.55", self.aim_ui)
        self.assertIn("table.insert(rcsSlaves, suppressCard)", self.aim_ui)

    def test_cards_never_go_into_refreshers(self):
        """В refreshers только функции: карточка (таблица) роняла рендер-шаг.

        Реальный баг 4.7.7: `table.insert(refreshers, strengthCard)` вызывал
        refreshAll -> fn(anim) -> «attempt to call a table value», и меню падало
        при открытии вкладки Aim. Разрешены только *_paint* функции и обёртки.
        """
        for line in self.aim_ui.split("\n"):
            if "table.insert(refreshers," in line:
                arg = line.split("table.insert(refreshers,", 1)[1].rstrip(" )").strip()
                self.assertNotIn("Card", arg, "в refreshers попала карточка: " + line.strip())

    def test_cards_have_bilingual_help(self):
        self.assertIn('["RCS (recoil control)"] = {', TEXT)
        self.assertIn('["RCS strength"] = {', TEXT)
        self.assertIn('["RCS smoothness"] = {', TEXT)
        self.assertIn('["RCS suppress (no kick)"] = {', TEXT)


if __name__ == "__main__":
    unittest.main()
