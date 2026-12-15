"""Сохранение настроек (4.7.18).

Жалоба «включил, а после перезахода снова выключено» имела две причины:
  1) при КАЖДОМ запуске код жёстко ставил CFG.On = true и AIMCFG.Enabled = false —
     сохранённые значения затирались ещё до чтения файла;
  2) сама запись жила только в кадровом цикле ESP, поэтому при выключенном ESP
     последнее изменение могло не попасть в файл.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class NoForcedOverride(unittest.TestCase):
    def test_startup_does_not_reset_esp_and_aim(self):
        code = "\n".join(l for l in TEXT.split("\n") if not l.lstrip().startswith("--"))
        self.assertNotIn("CFG.On = true", code, "ESP нельзя включать принудительно при каждом запуске")
        self.assertNotIn("AIMCFG.Enabled = false", code, "Aim нельзя выключать принудительно при каждом запуске")

    def test_first_run_defaults_still_apply(self):
        cfg = between("local CFG = {", "-- ===== v4.1 TEAM COLORS =====")
        self.assertIn("On = true", cfg, "при первом запуске ESP включён по умолчанию")
        aim = between("local AIMCFG = {", "local col = {")
        self.assertIn("Enabled = false", aim, "при первом запуске Aim выключен по умолчанию")


class SaveIsReliable(unittest.TestCase):
    def test_write_errors_are_reported(self):
        save = between("local function saveNow()", "local function deepCopy")
        self.assertIn('GLB.SaveError = "writefile не сработал"', save)
        self.assertIn("нет writefile/readfile", save)
        self.assertIn("savedPath", save, "запоминаем путь, который реально сработал")
        self.assertIn("pcall(getworkspace)", save, "ошибка API пути не должна прерывать сохранение")

    def test_loader_checks_the_full_path_used_by_executor_fallback(self):
        load = between("if canFile then\n\tpcall(function()", "local function deepCopy")
        self.assertIn("local paths = {FILE}", load)
        self.assertIn("pcall(getworkspace)", load)
        self.assertIn("pcall(isfile, path)", load)
        self.assertIn("pcall(readfile, path)", load)
        self.assertIn("d, savedPath = decoded, path", load)

    def test_unchanged_state_is_not_rewritten(self):
        save = between("local function saveNow()", "local function deepCopy")
        self.assertIn("if s == lastSaved then return end", save)

    def test_menu_close_saves(self):
        self.assertIn("if not s then saveNow() end", TEXT, "сворачивание окна сохраняет настройки")

    def test_hud_shows_save_status(self):
        self.assertIn('" | save: ok"', TEXT)
        self.assertIn("нет доступа к файлам", TEXT)

    def test_load_happens_before_normalisation(self):
        """Чтение сейва должно идти до нормализации, иначе значения затираются дефолтами."""
        load = TEXT.index("local paths = {FILE}")
        clamp = TEXT.index("AIMCFG.FovR = radiusPx(")
        self.assertLess(load, clamp)


if __name__ == "__main__":
    unittest.main()
