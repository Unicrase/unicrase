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

    def test_single_smoothing_function(self):
        fn = between("\tlocal function smoothAlpha(angle, dt)", "\t-- ===== RCS")
        self.assertIn("A.Smoothness", fn)
        self.assertIn("return math.clamp", fn)
        # никаких ветвлений по удалённым кривым
        self.assertNotIn("SmoothMode", fn)
        self.assertNotIn("math.noise", fn, "шум относился к удалённому Shake")

    def test_slider_and_setting_exist(self):
        self.assertIn('slider("Smoothness (higher = faster)", "Smoothness"', TEXT)
        self.assertIn('slider("Sticky (lower = stickier)", "Sticky"', TEXT)
        self.assertIn("Smoothness = 0.16", TEXT)

    def test_aim_uses_it(self):
        step = TEXT[TEXT.index("local step = angle * smoothAlpha(angle, dt)"):]
        self.assertIn("CFrame.fromAxisAngle", step[:1200], "поворот камеры должен применяться сразу")

    def test_turn_is_world_axis(self):
        """Ось поворота даёт Cross направлений в мире — вращать её надо тоже в мире.

        camera.CFrame * CFrame.fromAxisAngle(axis, step) считает мировую ось локальной и
        уводит картинку в сторону (наводка дёргается). Поворот идёт вокруг позиции камеры.
        """
        step = TEXT[TEXT.index("local step = angle * smoothAlpha(angle, dt)"):]
        turn = step[:step.index("end)")]
        self.assertIn("CFrame.new(cf.Position) * CFrame.fromAxisAngle(axis.Unit, step) * (cf - cf.Position)", turn)
        self.assertNotIn("camera.CFrame * CFrame.fromAxisAngle", turn)

    def test_no_shake_near_target(self):
        """Мёртвая зона и предел скорости: нет дрожи у цели и рывка на далёкую цель."""
        block = TEXT[TEXT.index("local dirWant = AIM.dirS"):]
        block = block[:block.index("end)")]
        self.assertIn("math.rad(0.05)", block, "нужна мёртвая зона у цели")
        self.assertIn("math.rad(720)", block, "нужен предел скорости поворота")
        self.assertIn("AIM_DIR_TAU", TEXT, "нужно сглаживание направления на цель")


class NoOvershoot(unittest.TestCase):
    """4.7.6: «прицел улетает за пределы FOV».

    Упреждение уводило точку наводки на десятки градусов (скорость 30 студ/с × 250 мс
    на 10 студах = 45°, а круг FOV ~12°), и камера честно доворачивалась мимо цели.
    Теперь смещение ограничено долей дистанции до цели.
    """

    def test_lead_is_limited_by_distance(self):
        fn = between("local AIM_LEAD_MAX", "local function basicPoint(")
        self.assertIn("AIM_LEAD_MAX", fn)
        self.assertIn("Magnitude * AIM_LEAD_MAX", fn, "предел смещения — доля дистанции")
        callers = TEXT.count("pos + leadOffset(part, pos, d)")
        self.assertEqual(callers, 2, "ограничение нужно и Basic, и Advanced predict")

    def test_turn_budget_resets_on_target_change(self):
        block = between("-- Новая цель: сбрасываем накопленный поворот", "if aimPt then")
        self.assertIn("AIM.dirS = nil", block)
        self.assertIn("AIM.turn = nil", block)

    def test_turn_budget_is_cumulative(self):
        """Предел скорости копится по времени: иначе на 120 Гц камера крутится вдвое быстрее."""
        block = between("AIM.turn = math.min(", "if step < 1e-5 then return end")
        self.assertIn("AIM.turn or 0", block)
        self.assertIn("math.rad(720) * 0.12", block)


if __name__ == "__main__":
    unittest.main()
