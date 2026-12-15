"""Компактные кнопки в папках (4.7.29).

Карточка-строка в папках была 56 px: подпись стояла на 8 px, пояснение — на 29 px, то есть
текст занимал 45 px, а 11 px были воздухом. На телефоне из-за этого в экран помещалось
меньше настроек, и до нужной приходилось долго листать.

Теперь: высота 46 px, подпись на 5 px (кегль 12), пояснение на 23 px (кегль 11),
зазор между карточками 4 px, «пилюля» значения 24→22, переключатель 40×22 → 36×20.
Страница Aim стала короче на 16 % (1296 → 1086 px при замере в эмуляторе), при этом
ни одна строка не выходит за карточку.

Здесь проверяется арифметика геометрии — она и была причиной, почему нельзя было просто
уменьшить высоту: текст бы обрезался.
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")

ROW = 46          # базовая высота карточки (Skin.Row)
TITLE_TOP = 5     # подпись
TITLE_H = 17
CAPTION_TOP = 23  # пояснение
CAPTION_H = 14


class CardIsCompact(unittest.TestCase):
    def test_base_row_height(self):
        self.assertIn("Row = %d," % ROW, TEXT)

    def test_title_and_caption_fit(self):
        """Текст обязан кончаться выше низа карточки при минимальной плотности."""
        bottom = max(TITLE_TOP + TITLE_H, CAPTION_TOP + CAPTION_H)
        self.assertLessEqual(bottom, ROW, "текст вылезает за карточку")

    def test_offsets_in_source(self):
        self.assertIn('Name = "Title", Size = U(1, -reserve - 28, 0, %d), Position = O(Skin.Inset, %d)'
                      % (TITLE_H, TITLE_TOP), TEXT)
        self.assertIn('Name = "Caption", Size = U(1, -reserve, 0, %d), Position = O(Skin.Inset, %d)'
                      % (CAPTION_H, CAPTION_TOP), TEXT)

    def test_text_kegli_are_compact(self):
        self.assertIn("TextSize = labelSize(12)", TEXT, "подпись карточки")
        self.assertIn("TextSize = labelSize(11)", TEXT, "пояснение карточки")

    def test_gap_is_small(self):
        self.assertIn("local function rowGap() return math.floor(4 + (UICFG.RowDensity - 1) * 9 + 0.5) end", TEXT)

    def test_switch_is_smaller_but_touchable(self):
        self.assertIn('Name = "Switch", Size = O(36, 20)', TEXT)
        self.assertIn('Name = "Thumb", Size = O(14, 14)', TEXT)

    def test_slider_zone_fits(self):
        """Зона касания ползунка должна уместиться в карточку: 20 + 24 ≤ высота."""
        m = re.search(r'Name = "SliderHit", Size = U\(1, -2 \* Skin\.Inset, 0, (\d+)\), Position = O\(Skin\.Inset, (\d+)\)', TEXT)
        self.assertIsNotNone(m, "зона касания ползунка не найдена")
        height, top = int(m.group(1)), int(m.group(2))
        self.assertLessEqual(top + height, ROW, "ползунок не влезает в компактную карточку")
        self.assertGreaterEqual(height, 24, "зона касания меньше 24 px — по ней трудно попасть пальцем")

    def test_section_label_has_compact_shared_hierarchy(self):
        self.assertIn('Name = "SectionHeading"', TEXT)
        self.assertIn("Size = U(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y", TEXT)
        self.assertIn('Name = "HeadingAccent"', TEXT)
        self.assertIn('Name = "HeadingRule"', TEXT)

    def test_density_still_scales(self):
        """Плотность из Appearance продолжает работать: Compact/Normal/Airy."""
        self.assertIn("local function rowH() return math.floor(Skin.Row + (UICFG.RowDensity - 1) * 14 + 0.5) end", TEXT)
        for name in ("Compact", "Normal", "Airy"):
            self.assertIn('"%s"' % name, TEXT)

    def test_no_hardcoded_old_height(self):
        self.assertNotIn("Row = 56", TEXT)
        self.assertNotIn("Position = O(Skin.Inset, 29)", TEXT, "старое смещение пояснения вернулось")


if __name__ == "__main__":
    unittest.main()
