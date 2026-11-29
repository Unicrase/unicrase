"""Новые настройки оформления (4.7.19).

Пользователь просил больше разнообразия в меню. Добавлены: две темы, цвета и размер
подписей, плотность строк, яркость и ширина панели папок, приглушение неактивных
вкладок, позиция и цвет HUD. Тесты стерегут, что настройки читаются, попадают в сейв
и применяются к уже созданным элементам, а не только к новым.
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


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
    def test_side_panel_width_and_brightness(self):
        self.assertIn("SideW", TEXT)
        self.assertIn("SideTint", TEXT)
        self.assertIn("RAIL = Skin.Rail * (UICFG.SideW or 1)", TEXT)
        self.assertIn("GLB.applyRail = function()", TEXT, "ширина применяется к уже построенной раскладке")

    def test_hud_position_and_color(self):
        for key in ("HudX", "HudY", "HudScale", "HudTone", "HudCol"):
            self.assertIn(key, TEXT, key)
        self.assertIn("GLB.hudStyle = function()", TEXT,
                      "своё поле на объекте Roblox — ошибка \"not a valid member\"")
        code = "\n".join(l for l in TEXT.split("\n") if not l.startswith("--"))
        self.assertNotIn("hud.style", code)

    def test_new_fields_are_normalised_for_old_saves(self):
        for line in ('if type(UICFG.MuteTabs) ~= "boolean"',
                     'UICFG.RowGap = math.clamp(UICFG.RowGap, 1, 4)',
                     'UICFG.LabelScale = math.clamp(UICFG.LabelScale, 0.85, 1.35)',
                     'UICFG.SideW = math.clamp(UICFG.SideW, 0.85, 1.2)',
                     'UICFG.HudY = math.clamp(UICFG.HudY, 0, 400)'):
            self.assertIn(line, TEXT, line)


if __name__ == "__main__":
    unittest.main()


class LayoutIsNotOverwritten(unittest.TestCase):
    """4.7.21: applyRail пересчитывал размеры страниц и положение поиска.

    Из-за этого страницы Aim / Targets / FOV уезжали вниз и накрывали все карточки
    (папки выглядели пустыми), а «Поиск» оказывался посреди окна поверх заголовка.
    """

    def test_rail_only_touches_horizontal(self):
        rail = between("GLB.applyRail = function()", "for _, it in ptabs do it.headIcon.Position")
        self.assertIn("pg.Position = pagePos()", rail)
        self.assertNotIn("-Skin.RailBase - 26 - (on_ and NAV_GUTTER", rail,
                         "высота страниц — собственность setNavOpen, не applyRail")
        self.assertNotIn('search.Position', rail, "поиск живёт внутри боковой панели")

    def test_page_size_has_one_owner(self):
        self.assertIn('pg:SetAttribute("PageW"', TEXT)
        self.assertIn('local w, h = pg:GetAttribute("PageW"), pg:GetAttribute("PageH")', TEXT)

    def test_title_sits_above_pages(self):
        title = between("local pTitle = new(\"TextLabel\"", "}, panel)")
        self.assertIn("Position = U(RAIL, Skin.RailBase + 48, 0, HDR + 9)", title)
        self.assertIn("Size = U(1 - RAIL, -Skin.RailBase - 48, 0, 24)", title)

    def test_title_does_not_sit_under_folder_icon(self):
        """4.7.25: пиктограмма папки (18 px, центр RailBase + 24) не должна накрывать
        название страницы. Тот же X у заголовка и у значка = знак поверх первых букв."""
        title = between("local pTitle = new(\"TextLabel\"", "}, panel)")
        title_x = int(re.search(r"Position = U\(RAIL, Skin\.RailBase \+ (\d+)", title).group(1))
        icon_x = int(re.search(r"headIcon\.Position, headIcon\.Visible = U\(RAIL, Skin\.RailBase \+ (\d+)",
                               TEXT).group(1))
        icon_half = 9  # icon(..., 18) — 18 px, AnchorPoint 0.5
        self.assertGreaterEqual(title_x, icon_x + icon_half,
                                "заголовок страницы наезжает на пиктограмму папки")
        rail = between("GLB.applyRail = function()", "for _, it in ptabs")
        self.assertIn("Skin.RailBase + %d" % title_x, rail,
                      "applyRail обязан держать тот же отступ после смены ширины панели")
