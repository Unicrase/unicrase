"""Настройки оформления: какие есть в текущей сборке.

В 4.7.19 добавились две темы, размер подписей, плотность строк, яркость и ширина
панели папок, приглушение неактивных вкладок, позиция и цвет HUD.
Сборка 4.7.19 оказалась и первой сломанной, поэтому 4.7.20-4.7.25 её чинили, а игрок
в итоге откатился к 4.7.18 — там этих настроек нет. Чтобы история правок не превращалась
в вечно красные тесты, проверки на отсутствующие настройки пропускаются с явной причиной,
а проверки раскладки выполняются для файла всегда.
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
LINES = TEXT.split("\n")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


def since(marker, why):
    """Проверка относится к настройке, которой в 4.7.18 ещё нет."""
    return unittest.skipUnless(marker in TEXT, "%s нет: сборка откачена к 4.7.18" % why)


def rail_x(expr):
    """'Skin.RailBase + 48' -> 136 (RailBase = 88 из Skin)."""
    expr = expr.replace("Skin.RailBase", "88").replace(" ", "")
    return sum(int(part) for part in expr.split("+"))


@since("Ocean", "две новые темы Ocean и Sand")
class MoreThemes(unittest.TestCase):
    def test_seven_themes_available(self):
        order = between("GLB.THEME_ORDER = {", "}")
        for name in ("Ocean", "Sand"):
            self.assertIn('"%s"' % name, order, name)
            self.assertIn("%s = {Win = {" % name, TEXT, "у темы должна быть палитра")

    def test_theme_contrast_survives_new_palettes(self):
        """Новые палитры обязаны давать читаемый второстепенный текст на всех поверхностях."""
        def lum(rgb):
            chan = (int(n) / 255 for n in rgb.split(","))
            return sum(w * (c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4)
                       for w, c in zip((0.2126, 0.7152, 0.0722), chan))
        import re
        body = between("local THEMES = {", "GLB.THEME_ORDER")
        for name, palette in re.findall(r"(\w+) = \{(Win = [^\n]+)\},", body):
            colors = {k: lum(v) for k, v in re.findall(r"(\w+) = \{([\d, ]+)\}", palette)}
            for surface in ("Win", "Side", "Card", "Sel"):
                self.assertGreaterEqual((colors["Mut"] + 0.05) / (colors[surface] + 0.05), 4.5,
                                        f"{name}: {surface}")


@since("UICFG.RowGap", "плотность строк и размер подписей")
class TextAndDensity(unittest.TestCase):
    def test_text_tone_and_label_scale(self):
        self.assertIn('TextTone = "Auto"', TEXT)
        self.assertIn("function applyTextStyle()", TEXT, "смена тона должна красить уже созданные подписи")
        self.assertIn('trackLabel(label, "card", 14)', TEXT)
        self.assertIn('trackLabel(l, "section", 10)', TEXT)

    def test_row_density_affects_existing_rows(self):
        self.assertIn("local function rowHeight()", TEXT)
        self.assertIn("GLB.cards[f] = true", TEXT, "карточки регистрируются для пересчёта")
        self.assertIn("c.Size = U(1, 0, 0, rowHeight())", TEXT, "высота пересчитывается у готовых карточек")
        self.assertIn("lay.Padding = UDim.new(0, gap)", TEXT, "зазор списков тоже живой")

    def test_inactive_folders_can_be_dimmed(self):
        self.assertIn("MuteTabs = true", TEXT)
        self.assertIn("(UICFG.MuteTabs and not sel) and 0.45 or 0", TEXT)


class SidePanelAndHud(unittest.TestCase):
    @since("UICFG.SideW", "ширина боковой панели")
    def test_side_panel_width_and_brightness(self):
        self.assertIn("SideW", TEXT)
        self.assertIn("SideTint", TEXT)
        self.assertIn("RAIL = Skin.Rail * (UICFG.SideW or 1)", TEXT)
        self.assertIn("GLB.applyRail = function()", TEXT, "ширина применяется к уже построенной раскладке")

    @since("UICFG.HudX", "позиция и цвет HUD")
    def test_hud_position_and_color(self):
        """Настройки строки диагностики. Позиция и цвет — в Appearance, запись в таблицу."""
        for key in ("HudX", "HudY", "HudTone", "HudCustom"):
            self.assertIn(key, TEXT, key)
        self.assertIn("GLB.hud = hud", TEXT, "ссылка на HUD — в таблице, а не полем объекта")
        code = "\n".join(l for l in TEXT.split("\n") if not l.startswith("--"))
        self.assertNotIn("hud.style", code, "у инстанса Roblox не бывает своих полей")
        self.assertNotIn("GLB.hudObj", code)

    @since("UICFG.SideW", "новые поля оформления")
    def test_new_fields_are_normalised_for_old_saves(self):
        for line in ('if type(UICFG.MuteTabs) ~= "boolean"',
                     'UICFG.RowGap = math.clamp(UICFG.RowGap, 1, 4)',
                     'UICFG.LabelScale = math.clamp(UICFG.LabelScale, 0.85, 1.35)',
                     'UICFG.SideW = math.clamp(UICFG.SideW, 0.85, 1.2)',
                     'UICFG.HudY = math.clamp(UICFG.HudY, 0, 400)'):
            self.assertIn(line, TEXT, line)


class LayoutIsNotOverwritten(unittest.TestCase):
    """4.7.21: applyRail пересчитывал размеры страниц и положение поиска.

    Из-за этого страницы Aim / Targets / FOV уезжали вниз и накрывали все карточки
    (папки выглядели пустыми), а «Поиск» оказывался посреди окна поверх заголовка.
    """

    def test_title_does_not_sit_under_folder_icon(self):
        """Заголовок страницы не должен оказаться в той же точке, что значок папки.

        В 4.7.19+ X заголовка и значка совпали, и название закрашивалось крестиком.
        Проверка общая: считаем оба отступа прямо из файла, какая бы раскладка ни была.
        """
        title = between('local pTitle = new("TextLabel"', "}, panel)")
        x_title = rail_x(re.search(r"Position = U\(RAIL, ([^,]+),", title).group(1))
        icon_line = next(l for l in LINES if "headIcon.Position" in l)
        x_icon = rail_x(re.search(r"U\(RAIL, ([^,]+),", icon_line).group(1))
        self.assertGreaterEqual(x_title, x_icon + 9,
                                "заголовок страницы наезжает на пиктограмму папки")


if __name__ == "__main__":
    unittest.main()
