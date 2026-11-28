"""Наводка после удаления раздела SMOOTHNESS (4.7.0).

Пользователь попросил убрать Smooth curve, Max turn speed, Dead zone, Camera follow
и Shake. Осталась одна настройка плавности — Smoothness (и Sticky рядом с ней).

Эти тесты стерегут две вещи:
1) удалённые настройки не вернулись ни в интерфейс, ни в движок;
2) оставшаяся плавность работает и не превращает наводку в телепорт.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class RemovedSmoothingSettings(unittest.TestCase):
    """Удалённые настройки не должны остаться нигде."""

    REMOVED = [
        ("SmoothMode", "выбор кривой (Linear/Ease/Human)"),
        ("SmoothMaxSpeed", "предел скорости поворота"),
        ("SmoothDeadPx", "мёртвая зона"),
        ("SmoothCamFollow", "догон камеры"),
        ("A.Shake", "тряска прицела"),
        ("SMOOTHNESS — ПЛАВНОСТЬ", "раздел целиком"),
    ]

    def test_settings_are_gone(self):
        for key, what in self.REMOVED:
            self.assertNotIn(key, TEXT, "%s (%s) всё ещё в коде" % (key, what))

    def test_help_lines_are_gone(self):
        for title in ("Smooth curve", "Max turn speed, deg/s", "Dead zone, px", "Camera follow, %", "Shake (soft aim), deg"):
            self.assertNotIn('["%s"]' % title, TEXT, "справка описывает удалённую настройку: " + title)


class SmoothnessStillWorks(unittest.TestCase):
    """Оставшаяся плавность: одна формула и одна настройка."""

    def test_single_smoothing_formula(self):
        """Формула 4.2: доля поворота за кадр считается прямо в шаге наводки."""
        fn = between("\t\tlocal smooth = math.clamp(A.Smoothness, 0.01, 1)", "\tend)")
        self.assertIn("local alpha = 1 - (1 - smooth) ^ (math.clamp(dt, 0, 0.1) * 60)", fn)
        self.assertIn("local step = angle * alpha", fn)
        # никаких ветвлений по удалённым кривым
        self.assertNotIn("SmoothMode", fn)
        self.assertNotIn("math.noise", fn, "шум относился к удалённому Shake")

    def test_slider_and_setting_exist(self):
        self.assertIn('slider("Smoothness (higher = faster)", "Smoothness"', TEXT)
        self.assertIn('slider("Sticky (lower = stickier)", "Sticky"', TEXT)
        self.assertIn("Smoothness = 0.16", TEXT)

    def test_aim_uses_it(self):
        step = TEXT[TEXT.index("local step = angle * alpha"):]
        self.assertIn("CFrame.fromAxisAngle", step[:900], "поворот камеры должен применяться сразу")

    def test_turn_is_world_axis(self):
        """Ось поворота даёт Cross направлений в мире — вращать её надо тоже в мире.

        camera.CFrame * CFrame.fromAxisAngle(axis, step) считает мировую ось локальной и
        уводит картинку в сторону (наводка дёргается). Поворот идёт вокруг позиции камеры.
        """
        step = TEXT[TEXT.index("local step = angle * alpha"):]
        turn = step[:step.index("end)")]
        self.assertIn("CFrame.new(cf.Position) * CFrame.fromAxisAngle(axis.Unit, step) * (cf - cf.Position)", turn)
        self.assertNotIn("camera.CFrame * CFrame.fromAxisAngle", turn)

    def test_no_jerk_on_far_target(self):
        """Предел скорости поворота: далёкая цель не разворачивает камеру за один кадр."""
        block = TEXT[TEXT.index("\t\tif smooth < 1 then"):]
        block = block[:block.index("end)")]
        self.assertIn("math.rad(0.08)", block, "нужна мёртвая зона у цели")
        self.assertIn("math.rad(900)", block, "нужен предел скорости поворота")


class RestoredFormula42(unittest.TestCase):
    """4.7.7: по просьбе пользователя формула наводки возвращена к 4.2.

    Упреждение — снова честный `pos + d` (v * задержка, до 50 студов) без ограничения
    долей дистанции и без множителя LeadMul, доворот — `angle * alpha` с пределом
    скорости 900°/с и мёртвой зоной 0.08°. Современные надстройки (сглаживание
    направления, накопленный предел доворота) убраны вместе с настройками.
    """

    def test_lead_is_plain_extrapolation(self):
        basic = between("local function basicPoint(part, pos)", "\t-- ===== Advanced prediction")
        self.assertIn("local d = v * lead", basic)
        self.assertIn("if d.Magnitude > 50 then d = d.Unit * 50 end", basic, "предел смещения — 50 студов, как в 4.2")
        self.assertIn("return pos + d", basic)
        self.assertNotIn("LeadMul", basic)
        adv = between("local function advancedPoint(part, pos)", "local function getAimPoint")
        self.assertIn("target = pos + d", adv, "advanced predict тоже без ограничения долей дистанции")

    def test_lead_multiplier_option_is_gone(self):
        for key in ("LeadMul", "AIM_LEAD_MAX", "leadOffset", "AIM_DIR_TAU", "smoothAlpha"):
            self.assertNotIn(key, TEXT, key + " остался, хотя формула 4.2 его не использует")
        self.assertNotIn('slider("Predict multiplier, %"', TEXT)
        self.assertNotIn('["Predict multiplier, %"]', TEXT, "справка не должна описывать удалённый ползунок")

    def test_turn_is_capped_per_frame(self):
        block = TEXT[TEXT.index("\t\tif smooth < 1 then"):]
        block = block[:block.index("end)")]
        self.assertIn("step = math.min(step, math.rad(900) * math.clamp(dt, 0, 0.1))", block)


if __name__ == "__main__":
    unittest.main()
