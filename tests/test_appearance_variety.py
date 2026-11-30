"""Разнообразие настроек Appearance (4.7.27).

Добавлены: размер подписей, плотность списков, яркость панели папок, приглушение
неактивных папок и позиция/цвет строки диагностики.

Главное требование игрока — «только не сломай ничего». Поэтому тесты проверяют не
только наличие настроек, но и то, что они применяются к УЖЕ созданным элементам
(реестры + одна перерисовка), и что ни одно значение не пишется полем на объекте
Roblox: именно так в 4.7.19 умерли папки Aim / Targets / FOV.
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
LINES = TEXT.split("\n")
CODE = "\n".join(l for l in LINES if not l.lstrip().startswith("--"))


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class NewSettingsExist(unittest.TestCase):
    def test_defaults_are_in_ui_config(self):
        ui = between("local UICFG = {", "\n}\n")
        for key in ("LabelScale", "RowDensity", "SideBright", "DimTabs", "HudX", "HudY", "HudTone", "HudCustom"):
            self.assertIn(key, ui, key)

    def test_old_saves_are_clamped(self):
        """Битый или старый сейв не должен ронять раскладку: каждое поле зажимается."""
        for line in ('UICFG.LabelScale = math.clamp(',
                     'UICFG.RowDensity = math.clamp(',
                     'UICFG.SideBright = math.clamp(',
                     'UICFG.HudY = math.clamp('):
            self.assertIn(line, TEXT, line)
        self.assertIn('if not table.find({"Auto", "Accent", "Custom"}, UICFG.HudTone)', TEXT)
        self.assertIn('if type(UICFG.DimTabs) ~= "boolean"', TEXT)

    def test_cards_are_in_appearance_page(self):
        for title in ("Text size (labels)", "Row spacing (list density)", "Side panel brightness", "Dim inactive folders"):
            self.assertIn('"%s"' % title, TEXT, title)

    def test_hud_settings_are_built(self):
        self.assertIn("function buildHudSettings(", TEXT)
        self.assertIn('"HUD horizontal position"', TEXT)
        self.assertIn('"HUD top offset (px)"', TEXT)
        self.assertIn('"HUD text color"', TEXT)
        self.assertIn("buildHudSettings(pa, nextA, aSlider, pct, liveLook, repaints)", TEXT)

    def test_every_new_card_has_bilingual_help(self):
        help_block = between("helpUI.info = {", "\n}\n")
        for title in ("Text size (labels)", "Row spacing (list density)",
                      "Side panel brightness", "Dim inactive folders",
                      "HUD horizontal position", "HUD top offset (px)", "HUD text color"):
            line = next((l for l in help_block.split("\n") if '"%s"' % title in l), "")
            self.assertIn('{"', line, title)
            self.assertGreaterEqual(len(re.findall(r'"[^"]{8,}"', line)), 2,
                                    "%s: нужны русское и английское описания" % title)


class SettingsApplyToExistingElements(unittest.TestCase):
    def test_one_live_repaint_function(self):
        self.assertIn("function applyLook2()", TEXT)
        for reg in ("GLB.labels", "GLB.cards", "GLB.lists", "GLB.grids", "GLB.side"):
            self.assertIn(reg, TEXT, reg)

    def test_registries_are_weak_tables(self):
        """Реестры UI хранятся постоянно (чтобы Luau GC не терял живые инстансы при Appearance)
        и полностью очищаются при «Выгрузить» через GLB.clearUiRegistries()."""
        for name in ("cards", "lists", "grids", "labels", "side"):
            self.assertIn(f"GLB.{name} = {{}}", TEXT, name)
            self.assertIn(f"table.clear(GLB.{name})", TEXT, name)
        self.assertIn("if GLB.clearUiRegistries then GLB.clearUiRegistries() end", TEXT)

    def test_sliders_that_change_sizes_trigger_live_repaint(self):
        self.assertIn("local LIVE_SLIDERS = {LabelScale = true, RowDensity = true, SideBright = true}", TEXT)
        self.assertIn("if LIVE_SLIDERS[key] then liveLook() end", TEXT)

    def test_live_wiring_is_inside_start_main(self):
        """liveLook обязан быть локалью startMain: снаружи он рвёт функцию на две части
        (ловили «bad argument #1 to 'insert'» на старте)."""
        start = next(n for n, l in enumerate(LINES) if l.startswith("local function startMain()"))
        end = next(n for n in range(start, len(LINES)) if LINES[n] == "end")
        body = "\n".join(LINES[start:end])
        self.assertIn("local function liveLook()", body)
        self.assertIn("buildHudSettings(pa, nextA, aSlider, pct, liveLook, repaints)", body)

    def test_hud_lives_in_table_not_on_instance(self):
        self.assertIn("GLB.hud = hud", TEXT)
        self.assertIn("function GLB.hudStyle()", TEXT)
        self.assertNotIn("hud.style =", CODE, "у инстанса Roblox не бывает своих полей")

    def test_repaints_hold_functions_only(self):
        for m in re.finditer(r"table\.insert\(repaints,\s*(.+?)\)\s*(?:--.*)?$", CODE, re.M):
            arg = m.group(1).strip()
            self.assertTrue(arg.startswith("function") or re.fullmatch(r"[\w.]+", arg),
                            "в repaints попал не колбэк: " + arg[:60])


if __name__ == "__main__":
    unittest.main()
