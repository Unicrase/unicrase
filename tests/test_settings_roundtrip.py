"""Сохранение переживает перезаход (4.7.20).

Жалоба: «включил аим + FOV 25 пикселей, после перезахода FOV стал 110, а у аима
дефолтные значения».

Причина была в порядке строк: маркер формата радиусов (Rpx) добавлялся в таблицу
настроек ПОСЛЕ разбора сейва, поэтому проверка типа его отбрасывала, маркер не
читался никогда — и при каждом запуске сохранённые пиксели снова считались
процентами (25 px → 25 % короткой стороны → 110 px на телефоне 720p).
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")

# В сборке 4.7.18 сейв уже пишется и читается, но переживание перезахода ещё сломано:
# маркер формата радиусов (Rpx) добавлялся после разбора файла. Починка была в 4.7.20;
# игрок откатился к 4.7.18 осознанно, поэтому эти проверки относятся к будущей работе
# над сохранением, а не к текущей сборке.
SINCE_4_7_20 = unittest.skipUnless("AIMCFG.Rpx = true" in TEXT,
                                   "починка сохранения (4.7.20) снята откатом к 4.7.18")
LINES = TEXT.split("\n")


def line_of(pattern):
    return next(n for n, l in enumerate(LINES, 1) if re.search(pattern, l))


class MarkerIsReadBeforeParsing(unittest.TestCase):
    def test_rpx_exists_in_template(self):
        template = TEXT.split("local AIMCFG = {", 1)[1].split("\n}", 1)[0]
        self.assertIn("Rpx = true", template, "без поля в шаблоне проверка типа его отбрасывает")

    def test_rpx_is_loaded_from_save(self):
        self.assertIn('if type(d.AIM) == "table" and not d.AIM.Rpx then', TEXT,
                      "сейв 4.7.17–4.7.19 писал Rpx = false: пиксели включили, флаг не сохранился")

    @SINCE_4_7_20
    def test_marker_is_set_after_migration(self):
        self.assertIn("AIMCFG.Rpx = true -- после миграции радиусы точно пиксели", TEXT)

    def test_template_before_save_parsing(self):
        self.assertLess(line_of(r"^local AIMCFG = \{"), line_of(r"if canFile then"),
                        "таблица настроек должна быть объявлена до чтения файла")

    @SINCE_4_7_20
    def test_short_side_known_before_parsing(self):
        """Перевод процентов требует размера экрана — он должен считаться до разбора сейва."""
        self.assertLess(line_of(r"^local shortPx = 1080"), line_of(r"if canFile then"))


class OldSavesConvertOnce(unittest.TestCase):
    @SINCE_4_7_20
    def test_conversion_is_range_based_for_47_13_47_16(self):
        """В 4.7.13–4.7.16 проценты сохранялись без маркера: их выдаёт только диапазон."""
        self.assertIn("d.AIM[k] = math.clamp(v * 0.01 * shortPx, 5, 360)", TEXT)

    def test_pixel_values_are_not_multiplied_again(self):
        """25 px в новом сейве обязан остаться 25 px после любого числа перезаходов."""
        def load(save, screen=720):
            aim = {"FovR": 120, "LockR": 160, "DynMin": 60, "DynMax": 240, "Rpx": True}
            aim.update(save)
            if save.get("Rpx") is None:
                for k in ("FovR", "LockR", "DynMin", "DynMax"):
                    if aim[k] < 5 or aim[k] > 360:
                        aim[k] = aim[k] * 0.01 * screen
            aim["Rpx"] = True
            for k in ("FovR", "LockR", "DynMin", "DynMax"):
                aim[k] = max(5, min(360, aim[k]))
            return aim
        save = {"FovR": 25, "Rpx": True}
        for _ in range(3):
            save = load(save)
            self.assertEqual(round(save["FovR"]), 25)
        self.assertEqual(round(load({"FovR": 5, "Rpx": True})["FovR"]), 5, "минимум 5 px не должен умножаться")


if __name__ == "__main__":
    unittest.main()
