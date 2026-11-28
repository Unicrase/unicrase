"""Мобильный ввод: отпускание касания — это Touch, а не MouseButton1.

4.7.5: пользователь играет с телефона. На телефоне InputEnded приходит как
UserInputType.Touch, а старые условия ждали именно MouseButton1. Из-за этого
ползунки Appearance «залипали» (палец убран, а ползунок продолжал тянуться
следующим касанием), а тап по кнопке-логотипу не открывал меню.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class TouchReleaseIsHandled(unittest.TestCase):
    def test_slider_releases_on_touch(self):
        fn = between("local function drag(f, cb, onStart, onEnd)", "\t\tpaint()\n\t\treturn f, paint")
        self.assertIn("GLB.UT.Touch", fn, "ползунок должен отпускаться касанием")

    def test_slider_ignores_touch_end_while_moving(self):
        fn = between("local function drag(f, cb, onStart, onEnd)", "\t\tpaint()\n\t\treturn f, paint")
        self.assertIn("Enum.UserInputState.End", fn, "движение с State = End не должно тянуть ползунок")

    def test_menu_button_taps_on_touch(self):
        fn = between("local function movable(handle, target, onTap, onEnd, canDrag)", "\nend\n")
        self.assertIn("GLB.UT.Touch", fn, "тап по кнопке меню на телефоне должен открывать меню")

    def test_window_grip_releases_on_touch(self):
        fn = between("local function rsEnd(i)", "\t\tlocal moved = rs.moved")
        self.assertIn("GLB.UT.Touch", fn, "ручка размера окна должна отпускаться касанием")

    def test_aim_point_drag_releases_on_touch(self):
        fn = between("connect(UIS.InputEnded, function(i)", "local refreshers = {}")
        self.assertIn("Enum.UserInputType.Touch", fn, "точка наведения должна отпускаться касанием")


class SliderRegistryForEmulator(unittest.TestCase):
    def test_drag_registers_callback(self):
        """Эмулятор двигает ползунки через DRAGCB — тем же путём, что палец."""
        fn = between("local function drag(f, cb, onStart, onEnd)", "\t\tpaint()\n\t\treturn f, paint")
        self.assertIn("DRAGCB[f] = cb", fn)


class RefreshListsHoldFunctions(unittest.TestCase):
    def test_rcs_cards_insert_paint_functions(self):
        """В refreshers должны попадать функции обновления, а не карточки (таблицы).

        Раньше туда клались sliderCard (они возвращают карточку и paint), и любое
        обновление панели Aim падало с «attempt to call a table value».
        """
        block = between('section("RCS — RECOIL CONTROL")', 'section("TARGET LOCK")')
        self.assertNotIn("table.insert(refreshers, AIM.", block)
        self.assertIn("table.insert(refreshers, paintStrength)", block)
        self.assertIn("table.insert(refreshers, paintSmooth)", block)


if __name__ == "__main__":
    unittest.main()
