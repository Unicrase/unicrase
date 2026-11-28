"""Appearance: ползунки должны давать видимый эффект и не оставлять «хвостов».

4.7.5: жалоба «в Appearance некоторые функции работают некорректно».
Проверяем то, что ломалось:
1) анимации появления окна больше не перетирают прозрачность и масштаб после настройки;
2) сброс оформления гасит фоновую картинку (раньше она оставалась висеть);
3) прозрачность карточек объясняет, что эффект виден только с картинкой.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class ApplyLookStillApplies(unittest.TestCase):
    def test_menu_scale_and_transparency_from_settings(self):
        fn = between("\tlocal function applyLook()", "\tlocal function paintAccents()")
        self.assertIn("panel.GroupTransparency = UICFG.MenuAlpha", fn)
        self.assertIn("scale.Scale = fit()", fn)
        self.assertIn("applySize()", fn, "масштаб должен пересчитывать размер окна")

    def test_every_surface_follows_settings(self):
        fn = between("\tlocal function applyLook()", "\tlocal function paintAccents()")
        for key in ("UICFG.BgAlpha", "UICFG.BgImgAlpha", "UICFG.UIScale", "UICFG.MenuStroke",
                    "UICFG.BtnStroke", "UICFG.FieldStroke"):
            self.assertIn(key, fn, "настройка не применяется: " + key)


class AppearanceReset(unittest.TestCase):
    def test_reset_clears_background_image(self):
        fn = between('local appReset = button(pa, "Reset appearance"', "local fullBtn = button(pa")
        self.assertIn('applyBg(""', fn, "сброс оформления должен убирать фоновую картинку")


class CardTransparencyExplainsItself(unittest.TestCase):
    def test_hint_when_no_image(self):
        block = between('aSlider("Card Transparency (with image)"', "local _, paintFit = cycleCard")
        self.assertIn("setBgStatus", block, "без картинки ползунок должен объяснять, почему не виден")


class SliderHelperAppliesImmediately(unittest.TestCase):
    def test_aSlider_applies_look(self):
        fn = between("\tlocal function aSlider(", "\tsectionLabel(pa, \"WINDOW\"")
        self.assertIn("applyLook()", fn, "значение ползунка применяется сразу")


if __name__ == "__main__":
    unittest.main()
