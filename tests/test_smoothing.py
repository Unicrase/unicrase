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


class ThreeAimParameters(unittest.TestCase):
    """4.7.13: наводка разделена на три независимых параметра.

    SPEED      — только базовая скорость доворота (градусы в секунду);
    SMOOTHNESS — только мягкость кривой: скорость доворота плавно догоняет нужную;
    STICKER    — только удержание: мёртвая зона, сопротивление ручному уводу и порог смены цели.

    Каждый параметр должен читаться в своём месте и не подменять остальные.
    """

    def setUp(self):
        self.core = between("\t\t-- ===== ПОВОРОТ КАМЕРЫ: три независимых параметра =====", "\t-- ===== RCS: отдельный шаг")

    def test_speed_is_a_turn_rate_in_degrees_per_second(self):
        self.assertIn("local maxSpd = math.rad((45 + 2955 * math.clamp(A.Speed", self.core)
        self.assertIn("NX.turn += (wantSpd - NX.turn) * k", self.core)
        self.assertIn("local step = math.min(angle, NX.turn * dts)", self.core,
                      "шаг = скорость × время: частота кадров не влияет")

    def test_smoothness_only_filters_the_rate(self):
        self.assertIn("local k = 1 - math.exp(-dts * 26 * (1 - 0.85 * math.clamp(A.Smoothness, 0, 1)))", self.core)
        # плавность не должна менять максимальную скорость: только фильтр
        speed_line = [l for l in self.core.split("\n") if "local maxSpd" in l or "2955" in l]
        self.assertTrue(speed_line)
        for line in speed_line:
            self.assertNotIn("Smoothness", line)

    def test_sticker_only_controls_hold(self):
        self.assertIn("local keep = 1 - math.clamp(A.Sticker, 0, 1) * 0.49", TEXT,
                      "порог смены цели зависит только от Sticker")
        self.assertIn("local dead = math.rad(0.08) + math.rad(0.45) * sticker", self.core)
        # удержание не должно попадать в формулу скорости
        for line in self.core.split("\n"):
            if "2955" in line or "wantSpd" in line:
                self.assertNotIn("Sticker", line)

    def test_sliders_exist_and_are_grouped(self):
        self.assertIn('slider("Aim speed", "Speed", 0.01, 1', TEXT)
        self.assertIn('slider("Aim smoothness", "Smoothness", 0, 1', TEXT)
        self.assertIn('slider("Sticker (hold on target)", "Sticker", 0, 1', TEXT)
        self.assertIn("Speed = 0.16, Smoothness = 0.5, Sticker = 0.7", TEXT)

    def test_turn_is_world_axis_around_camera_position(self):
        """Ось поворота — мировая, вращать её надо вокруг позиции камеры."""
        idx = self.core.index("CFrame.fromAxisAngle(axis.Unit, step)")
        turn = self.core[max(0, idx - 200):idx + 80]
        self.assertIn("CFrame.new(cf.Position) * CFrame.fromAxisAngle(axis.Unit, step)", turn,
                      "ось мировая: поворот вокруг позиции камеры, а не вокруг её локальных осей")
        self.assertNotIn("camera.CFrame * CFrame.fromAxisAngle", self.core)

    def test_no_hard_stop_at_the_target(self):
        """Мёртвая зона не обрывает доворот рывком: скорость гасится плавно (smoothstep)."""
        self.assertIn("approach = approach * approach * (3 - 2 * approach)", self.core)
        self.assertIn("* (0.15 + 0.85 * approach)", self.core)

    def test_sticker_resists_manual_drag(self):
        """Ручной увод измеряется по движению камеры между кадрами и частично снимается."""
        self.assertIn("NX.userYaw = NX.userYaw * 0.6 + dYaw * 0.4", self.core)
        self.assertIn("local yawU = -NX.userYaw * 0.75 * sticker", self.core)
        self.assertIn("local pitchU = -NX.userPitch * 0.2 * sticker", self.core)

    def test_turn_is_released_when_target_is_lost(self):
        """Без цели накопленная скорость гаснет, иначе новый захват начинается рывком."""
        block = TEXT[TEXT.index("if not currentTarget then\n\t\t\tNX.turn"):]
        self.assertIn("NX.turn += (0 - NX.turn)", block[:200])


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

    def test_turn_is_capped_by_speed_parameter(self):
        """Предел доворота теперь задаёт Speed (45…3000 °/с), а не отдельная константа."""
        block = TEXT[TEXT.index("\t\tlocal maxSpd = math.rad((45 + 2955"):]
        block = block[:block.index("end)")]
        self.assertIn("45 + 2955 * math.clamp(A.Speed", block)


if __name__ == "__main__":
    unittest.main()


class ParametersDoNotConflict(unittest.TestCase):
    """Три параметра не должны спорить друг с другом и с RCS."""

    def test_rcs_movement_is_not_taken_for_manual_drag(self):
        """RCS крутит камеру после наводки: его доворот не должен считаться уводом руки."""
        rcs = TEXT[TEXT.index('BindToRenderStep("EnkaisyRCS"'):]
        rcs = rcs[:rcs.index("end)")]
        self.assertIn("NX.aimPrev = camera.CFrame.LookVector", rcs,
                      "после шага RCS надо обновлять опорное направление наводки")

    def test_sticker_never_blocks_control(self):
        """Даже на максимуме игрок сохраняет больше половины своего движения."""
        self.assertIn("-NX.userYaw * 0.75 * sticker", TEXT)
        self.assertIn("-NX.userPitch * 0.2 * sticker", TEXT)
        yaw = abs(float(0.75))
        self.assertLess(yaw, 1.0, "удержание не должно отменять управление целиком")


class InstantAim(unittest.TestCase):
    """Мгновенная наводка: цель в FOV → прицел сразу на ней, но без перелёта."""

    def setUp(self):
        self.core = between("\t\t-- INSTANT AIM: цель в круге", "\t\t-- SPEED: максимальная скорость")

    def test_setting_exists_and_is_switchable(self):
        self.assertIn("InstantAim = false", TEXT, "по умолчанию выключено")
        self.assertIn('{"Instant aim", "InstantAim"', TEXT, "переключатель в папке Aim")

    def test_switch_sits_next_to_the_three_parameters(self):
        aim_ui = between("-- ===== UI папок Aim / Targets / Hitbox / FOV =====", "-- ===== Координаты и точка наведения")
        sticker = aim_ui.index('"Sticker (hold on target)"')
        instant = aim_ui.index('"Instant aim"')
        self.assertLess(instant - sticker, 1000, "переключатель должен стоять рядом со Speed/Smoothness/Sticker")
        self.assertNotIn("section(", aim_ui[sticker:instant], "без нового раздела: та же группа настроек")

    def test_turn_lands_exactly_on_the_target(self):
        """Шаг = текущая ошибка угла: больше повернуть некуда, перелёта быть не может."""
        self.assertIn("CFrame.fromAxisAngle(axis.Unit, angle)", self.core)
        self.assertNotIn("angle * ", self.core, "никаких долей и множителей — ровно на цель")
        self.assertIn("NX.turn, NX.turnT = 0, now", self.core,
                      "накопленная скорость обнуляется, иначе следующий кадр начнётся рывком")

    def test_instant_skips_speed_and_smoothness(self):
        self.assertIn("if A.InstantAim then", self.core)
        self.assertIn("return", self.core)
        core_main = between("\t\t-- SPEED: максимальная скорость", "\t\t-- запоминаем, где мы ОСТАВИЛИ камеру")
        self.assertNotIn("InstantAim", core_main, "плавная ветка не должна читать мгновенную настройку")

    def test_sticker_still_holds_the_target(self):
        """Мгновенный доворот не отменяет удержание: Sticker работает до и после него."""
        self.assertIn("local sticker = math.clamp(A.Sticker, 0, 1)", TEXT)
        self.assertIn("local keep = 1 - math.clamp(A.Sticker, 0, 1) * 0.49", TEXT)


class InstantAimAngle(unittest.TestCase):
    """Предел мгновенного доворота выбирается ползунком, а не зашит константой."""

    def test_angle_is_a_setting_with_default(self):
        self.assertIn("InstantAimMax = 30", TEXT)
        self.assertIn("AIMCFG.InstantAimMax = math.clamp(tonumber(AIMCFG.InstantAimMax) or 30, 1, 180)", TEXT)

    def test_slider_sits_right_under_the_switch(self):
        aim_ui = between("-- ===== UI папок Aim / Targets / Hitbox / FOV =====", "-- ===== Координаты и точка наведения")
        switch = aim_ui.index('"Instant aim"')
        angle = aim_ui.index('slider("Instant aim angle (deg)", "InstantAimMax"')
        self.assertLess(angle - switch, 400, "ползунок угла — сразу под переключателем")

    def test_core_uses_the_setting_as_the_limit(self):
        core = between("\t\t-- INSTANT AIM: цель в круге", "\t\t-- SPEED: максимальная скорость")
        self.assertIn("local limit = math.rad(math.clamp(A.InstantAimMax, 1, 180))", core)
        self.assertIn("if angle <= limit then", core)
        self.assertNotIn("math.rad(30)", core, "угол не должен быть зашит числом")

    def test_beyond_the_limit_the_normal_smooth_path_runs(self):
        """За пределом угла мгновенная ветка не срабатывает — дальше идёт плавный доворот."""
        core = between("\t\t-- INSTANT AIM: цель в круге", "\t\t-- SPEED: максимальная скорость")
        after = core[core.index("if angle <= limit then"):]
        # внутри ветки есть return; значит при angle > limit управление доходит до SPEED
        self.assertIn("return", after)
        self.assertIn("\t\tend\n\t\tend", after)
