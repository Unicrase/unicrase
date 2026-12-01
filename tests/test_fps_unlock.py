"""FPS unlocker: должен снимать лимит клиента, а не просто звать одну функцию.

Roblox ограничивает кадры тремя способами (сеттер частоты, FFlag TaskScheduler, настройки игры),
и снятие только одного из них ничего не даёт. Эти тесты стерегут, что:
  * пробуются все доступные механизмы, а не один setfpscap;
  * «Max» передаётся как большое число, а не 0 (часть клиентов трактует 0 как «считать нечего»);
  * статус честный: если доступа нет — в меню написано «нет доступа», а не «включено»;
  * при выгрузке лимит возвращается, чтобы игра не оставалась разогнанной.
"""
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(start, end):
    return TEXT.split(start, 1)[1].split(end, 1)[0]


class UnlockerCore(unittest.TestCase):
    def setUp(self):
        self.core = between("-- ===== FPS unlocker =====", "local fast = TweenInfo")

    def test_all_known_setters_are_tried(self):
        for name in ("executesetfpscap", "setfpscap", "set_fps_cap", "setfpcap"):
            self.assertIn('"' + name + '"', self.core, "не пробуется сеттер " + name)

    def test_fflags_are_written_too(self):
        self.assertIn("DFIntTaskSchedulerTargetFps", self.core)
        self.assertIn("setfflag", self.core)
        self.assertIn("settings()[name] = value", self.core, "нужен и путь через settings()")

    def test_max_means_a_big_number_not_zero(self):
        apply = between("local function applyFps()", "local fast = TweenInfo")
        self.assertIn("local value = want == 0 and 9999 or want", apply,
                      "«без лимита» = большое число: 0 часть клиентов понимает как «не считать»")

    def test_status_is_honest(self):
        apply = between("local function applyFps()", "local fast = TweenInfo")
        self.assertIn('GLB.FpsMethod = want, (CFG.FpsUnlock and ((okSet or okFlag) and (fpsSetterName or "FFlag") or "none") or "off")',
                      apply, "статус показывает способ или none")

    def test_menu_says_when_there_is_no_access(self):
        perf = between("local perfChips = {", "makeChips(chipGrid(pv2, 1), perfChips)")
        self.assertIn("нет доступа к сеттеру FPS", perf, "без доступа надо писать об этом прямо")
        self.assertIn('{"FPS unlock", "FpsUnlock"', perf, "переключатель доступен всегда, но честно")

    def test_cap_card_shows_what_really_applied(self):
        self.assertIn('shown .. " · нет доступа"', TEXT)
        self.assertIn('shown .. " · сейчас "', TEXT, "видно фактическую частоту через fpsGetter")

    def test_floating_fps_launcher_opens_full_performance_page(self):
        self.assertIn('Name = "FPSBadge"', TEXT)
        self.assertIn('movable(openBtn, openBtn, function() show("Visual"); setOpen(true) end', TEXT)

    def test_hiding_fps_menu_saves_settings_without_resetting_cap(self):
        self.assertIn('on(chrome.min.Activated, function() setOpen(false); saveNow() end)', TEXT)
        self.assertNotIn('setOpen(false); applyFps()', TEXT)

    def test_unload_returns_the_60fps_limit(self):
        stop = TEXT[TEXT.index("\nstop = function()"):TEXT.index("_G.TH_Stop = stop")]
        self.assertIn("pcall(fpsSetter, 60)", stop)
        self.assertIn("fpsFflagSet(60)", stop, "FFlag тоже надо отпустить")


class DeadCodeRemoved(unittest.TestCase):
    def test_circle_colors_are_gone(self):
        # шапка-история версий упоминает удалённое — проверяем сам код
        code = "\n".join(l for l in TEXT.split("\n") if not l.lstrip().startswith("--"))
        self.assertNotIn("CIRCLE_COLORS", code, "остаток удалённой настройки цвета круга")

    def test_hold_to_aim_is_documented_instead_of_pretending_to_be_a_setting(self):
        self.assertIn("HoldToAim оставлен только как внутренний флаг", TEXT)
        self.assertNotIn('{"Hold to aim"', TEXT, "настройки, которая ничего не делает, быть не должно")


if __name__ == "__main__":
    unittest.main()
