"""FOV в пикселях (4.7.17).

Раньше радиус круга хранился в процентах короткой стороны экрана: на телефоне и планшете
одно и то же «18 %» давало разный круг, и подобрать значение на глаз было нельзя.
Теперь радиус — в пикселях, 5…360, и это же значение задаёт область выбора цели.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class FovInPixels(unittest.TestCase):
    def test_defaults_are_pixels(self):
        self.assertIn("FovR = 120, LockR = 160", TEXT)
        self.assertIn("Rpx = true", TEXT, "маркер формата: без него не отличить «5 px» от «5 %»")

    def test_ranges_are_5_to_360(self):
        for key in ("FovR", "LockR", "DynMin", "DynMax"):
            self.assertIn("radiusPx(AIMCFG.%s, 5, 360)" % key, TEXT, key)
        self.assertIn('slider("Lock release radius, px", "LockR", 5, 360', TEXT)
        self.assertIn('slider("Min radius, px", "DynMin", 5, 360', TEXT)
        self.assertIn('slider("Max radius, px", "DynMax", 5, 360', TEXT)
        self.assertIn('"FOV Size (diameter, px)", nextOrder(), 5, 360', TEXT)

    def test_no_percent_conversion_left_in_runtime(self):
        space = between("updateSpace = function()", "\t\treturn true\n\tend")
        self.assertIn("SP.fov, SP.lock = ((A.DynFov or NX.dynBack) and NX.dynR or A.FovR), A.LockR", space,
                      "радиусы берутся как есть, без множителя на размер экрана")
        self.assertNotIn("* 0.01", space)

    def test_selection_area_uses_the_same_value(self):
        """Размер круга = область выбора цели, иначе настройка была бы только визуальной."""
        self.assertIn("local lim = radius or SP.fov", TEXT)
        picker = between("local function pickTarget()", "\t-- E / кнопка: сбросить захват")
        self.assertIn("math.min(curSd, SP.fov)", picker)

    def test_dynamic_fov_interpolates_in_pixels(self):
        dyn = between("function NX.dynTarget(dist)", "\tfunction NX.dynStep")
        self.assertIn("local lo, hi = math.min(A.DynMin, A.DynMax), math.max(A.DynMin, A.DynMax)", dyn)
        self.assertNotIn("0.01", dyn)
        step = between("function NX.dynStep", "\t-- ===== Target Animation")
        self.assertIn("NX.dynR = math.clamp(NX.dynR, 5, 360)", step)

    def test_radius_label_shows_pixels(self):
        self.assertIn("Current radius: %d px (diameter %d px)", TEXT)

    def test_old_saves_are_converted_from_percent(self):
        """Сейв без маркера (4.7.13–4.7.16) и сейв с Rpx = false (4.7.17–4.7.19) — проценты."""
        self.assertIn("local legacyRadius = false", TEXT)
        self.assertIn('if type(d.AIM) == "table" and not d.AIM.Rpx then', TEXT)
        self.assertIn("d.AIM[k] = math.clamp(v * 0.01 * shortPx, 5, 360)", TEXT)


if __name__ == "__main__":
    unittest.main()
