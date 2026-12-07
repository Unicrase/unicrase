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

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
MODULE = (ROOT / "FPS_Unlocker_Mobile_v2_2.lua").read_text(encoding="utf-8")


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

    def test_full_utility_is_integrated_as_a_lazy_loaded_menu(self):
        self.assertIn('button(pv2, "Открыть полное FPS-меню"', TEXT)
        self.assertIn('Name = "FPSUtilityLauncher"', TEXT)
        self.assertIn('GLB.FPSUtilityURL = "https://raw.githubusercontent.com/Unicrase/unicrase/arena/28748f86-unicrase/FPS_Unlocker_Mobile_v2_2.lua"', TEXT)
        self.assertIn("local okRun, runErr = pcall(chunk)", TEXT)
        self.assertIn("local function setReplLag(val)", MODULE)

    def test_reference_module_contains_all_requested_tabs(self):
        for fn in ("buildFpsTab", "buildNetTab", "buildBoostTab", "buildHudTab"):
            self.assertIn("local function " + fn, MODULE)
        for feature in ("A/B БЕНЧМАРК", "ServerMinPlayers", "AdaptiveBoost", "afkMode", "Executor API",
                        "SmoothPacing", "AntiFreezeFlags", "Unlocker.effectiveTarget()"):
            self.assertIn(feature, MODULE)
        self.assertIn("v2.2.1 Mobile Audited", MODULE)

    def test_floating_fps_menu_can_be_hidden_without_stopping_features(self):
        set_menu = MODULE.split("setMenuOpen = function(open, silent)", 1)[1].split("UI.externalSetMenuOpen", 1)[0]
        self.assertIn("if UI.mainWin then UI.mainWin.Visible = isOpen end", set_menu)
        self.assertIn("if not silent then saveConfig() end", set_menu)
        self.assertNotIn("State.alive = false", set_menu)
        external_control = MODULE.split("UI.externalSetMenuOpen = function(open)", 1)[1].split("UI.externalIsMenuOpen", 1)[0]
        self.assertIn("UI.gui.Enabled = false", external_control)
        self.assertIn("UI.gui.Enabled = true", external_control)
        self.assertIn("setMenuOpen(false, true)", external_control)
        self.assertIn("setMenuOpen(true, true)", external_control)
        self.assertIn("return true", external_control)
        self.assertNotIn("State.alive = false", external_control)
        self.assertIn("while State.alive do", MODULE)
        self.assertIn("elseif setMenuOpen then setMenuOpen(not State.menuOpen)", MODULE)

    def test_floating_button_exposes_fps_launcher_and_restores_main_menu(self):
        self.assertIn("if GLB.FPSLaunchBtn then GLB.FPSLaunchBtn.Visible = not s end", TEXT)
        self.assertIn("movable(openBtn, openBtn, function() show(\"Visual\"); setOpen(true) end", TEXT)
        self.assertIn("movable(GLB.FPSLaunchBtn, GLB.FPSLaunchBtn, function() GLB.openFPSUtility() end", TEXT)

    def test_appearance_can_hide_all_fps_ui_without_stopping_features(self):
        appearance_fps = TEXT.split('sectionLabel(pa, "FPS UNLOCKER MENU"', 1)[1].split('sectionLabel(pa, "WINDOW"', 1)[0]
        self.assertIn('button(pa, "Открыть меню FPS Unlocker"', appearance_fps)
        self.assertIn('button(pa, "Скрыть всё меню FPS"', appearance_fps)
        self.assertIn("hideMenu(false)", appearance_fps)
        self.assertNotIn("UnicraseFPS_Stop", appearance_fps)
        exported_control = MODULE.split("UI.externalSetMenuOpen = function(open)", 1)[1].split("UI.externalIsMenuOpen", 1)[0]
        self.assertIn("UI.gui.Enabled = false", exported_control)
        self.assertIn("UI.gui.Enabled = true", exported_control)
        self.assertIn("setMenuOpen(true, true)", exported_control)
        self.assertIn("setMenuOpen(false, true)", exported_control)
        self.assertNotIn("State.alive = false", exported_control)
        self.assertIn("while State.alive do", MODULE)

    def test_open_button_restores_hidden_fps_ui_without_reloading_module(self):
        open_utility = TEXT.split("function GLB.openFPSUtility()", 1)[1].split("-- Плоский список папок", 1)[0]
        self.assertIn("_G.UnicraseFPS_SetMenuOpen", open_utility)
        self.assertIn("pcall(currentMenuController, true)", open_utility)
        self.assertLess(open_utility.index("pcall(currentMenuController, true)"), open_utility.index("local okSource, source"))

    def test_fps_menu_inherits_main_menu_palette(self):
        self.assertIn("_G.UnicraseFPS_MainTheme = {", TEXT)
        self.assertIn("Применение переданной палитры основного меню Enkaisy", MODULE)
        self.assertIn('DisplayOrder = C.HasMainTheme and 102 or 999', MODULE)
        self.assertIn("registerExports(_G)", MODULE)
        self.assertIn("registerExports(Env.memRoot)", MODULE)

    def test_audited_upstream_defaults_and_new_fps_controls(self):
        self.assertIn("v2.2.1 Mobile Audited", MODULE)
        self.assertIn("VsyncHeadroom = false", MODULE)
        self.assertIn("NoMsaa = false", MODULE)
        self.assertIn("function Unlocker.scheduledCap()", MODULE)
        self.assertIn("target == 120", MODULE)
        self.assertIn('addBoostToggle("NoMsaa"', MODULE)
        self.assertIn('FFlagMgr.set("FIntDebugForceMSAASamples", "1")', MODULE)
        self.assertIn('FFlagMgr.reset("FIntDebugForceMSAASamples")', MODULE)
        self.assertIn("UnicraseFPS_OrigFlags", MODULE)
        self.assertIn("UnicraseFPS_OrigGfx", MODULE)

    def test_hop_reload_points_to_the_current_repository_utility(self):
        self.assertIn('local SCRIPT_URL = "https://raw.githubusercontent.com/Unicrase/unicrase/arena/28748f86-unicrase/FPS_Unlocker_Mobile_v2_2.lua"', MODULE)
        self.assertNotIn("Unicrasen/", MODULE)
        self.assertIn("AutoExecOnHop = true", MODULE)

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
