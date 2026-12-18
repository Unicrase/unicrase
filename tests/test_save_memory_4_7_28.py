"""Память настроек (4.7.28).

Жалоба: «у этой версии памяти нету» — после перезахода значения возвращались к
заводским. Файл при этом писался и читался: виноват был разбор сейва в памяти.

Две ошибки в одной строке:

1. `aimed` заполнялся через `for k in DEF.AIM do aimed[k] = true end`, то есть
   хранил `true`, а условие сравнивало `type(v)` с `type(aimed[k])` —
   `number` против `boolean`. Условие не выполнялось НИКОГДА, поэтому из сейва
   не применялась ни одна настройка наводки.
2. Даже с исправленным типом проверка `if aimed[k]` отбрасывала всё, что по
   умолчанию `false` (Enabled, Hitbox, Rcs…): значение по умолчанию false —
   ложь, значит ключ считался неизвестным.

Дополнительно: `saveNow()` молча выходил, если `serialize()` вернул не строку
(сравнение с `lastSaved`), а `lastSaved` инициализировался тем же `serialize()`.

Здесь проверяется и текст сборки, и поведение: разбор сейва моделируется в
Python ровно теми же правилами, что в скрипте.
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEXT = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
LINES = TEXT.split("\n")

# Шаблон и разбор сейва — части одного блока; берём по устойчивым маркерам.
LOAD_BLOCK = TEXT.split("local aimed = {}", 1)[1].split("-- Раньше здесь жёстко включался ESP", 1)[0]

DEFAULTS = {
    "Enabled": False, "HoldToAim": False, "ShowButton": True, "AutoPredict": True,
    "FovR": 120, "LockR": 160, "DynMin": 60, "DynMax": 240,
    "Hitbox": False, "Rcs": False, "Priority": "Crosshair", "Rpx": True,
}


def load_aim(save, screen=720):
    """Повторяет разбор AIM из скрипта после 4.7.28: значения + миграция радиуса."""
    aim = dict(DEFAULTS)
    for k, v in save.items():
        if k in aim and type(v) is type(aim[k]):
            aim[k] = v
    legacy = "Rpx" in save and not save["Rpx"]
    if "Rpx" not in save:
        legacy = True
    if legacy:
        for k in ("FovR", "LockR", "DynMin", "DynMax"):
            if k in save:
                aim[k] = min(360, max(5, save[k] * 0.01 * screen))
    aim["Rpx"] = True
    return aim


def code_only(text):
    """Убирает комментарии: пояснения в коде упоминают старые имена, это не код."""
    out = []
    for line in text.split("\n"):
        buf, quoted = [], False
        i = 0
        while i < len(line):
            ch = line[i]
            if ch == '"':
                quoted = not quoted
            elif not quoted and line[i:i + 2] == "--":
                break
            buf.append(ch)
            i += 1
        out.append("".join(buf))
    return "\n".join(out)


CODE = code_only(TEXT)


def line_of(pattern):
    return next(n for n, l in enumerate(LINES, 1) if re.search(pattern, l))


class DefaultsKeepTheirType(unittest.TestCase):
    def test_aimed_holds_values_not_booleans(self):
        self.assertNotIn("for k in DEF.AIM do aimed[k] = true end", TEXT,
                         "с true проверка type(v) == type(aimed[k]) не проходит никогда")
        self.assertIn("for k, v in DEF.AIM do aimed[k] = v end", TEXT)

    def test_false_by_default_settings_are_loaded(self):
        """Наличие ключа, а не его истинность: Enabled/Hitbox/Rcs по умолчанию false."""
        self.assertIn("local dflt = aimed[k]", LOAD_BLOCK)
        self.assertIn("if dflt ~= nil and type(v) == type(dflt) then AIMCFG[k] = v end", LOAD_BLOCK)
        self.assertNotIn("if aimed[k] and type(v)", LOAD_BLOCK)

    def test_disabled_defaults_survive_roundtrip(self):
        save = {"Enabled": True, "Hitbox": True, "Rcs": True, "Rpx": True}
        loaded = load_aim(save)
        for key in ("Enabled", "Hitbox", "Rcs"):
            self.assertTrue(loaded[key], "%s выключен по умолчанию, но включён в сейве" % key)

    def test_wrong_type_is_still_rejected(self):
        loaded = load_aim({"Enabled": "да", "FovR": "25", "Rpx": True})
        self.assertFalse(loaded["Enabled"], "строка не должна затирать boolean")
        self.assertEqual(loaded["FovR"], 120, "строка не должна затирать число")


class RadiusMigrationRunsOnce(unittest.TestCase):
    def test_percent_save_without_marker(self):
        loaded = load_aim({"FovR": 25, "LockR": 40, "DynMax": 80})  # сейв 4.7.13–4.7.16
        self.assertEqual(loaded["FovR"], 180)  # 25 % от 720
        self.assertEqual(loaded["DynMax"], 360)

    def test_percent_save_with_false_marker(self):
        """4.7.17–4.7.19: пиксели включили, но флаг Rpx не сохранялся."""
        loaded = load_aim({"FovR": 25, "LockR": 40, "Rpx": False})
        self.assertEqual(loaded["FovR"], 180)

    def test_pixel_save_is_untouched(self):
        for _ in range(3):
            self.assertEqual(load_aim({"FovR": 25, "Rpx": True})["FovR"], 25)

    def test_conversion_before_type_check(self):
        self.assertIn("legacyRadius = true", LOAD_BLOCK)
        self.assertLess(line_of(r"^local shortPx = 1080"), line_of(r"if canFile then"),
                        "перевод процентов требует размера экрана — он должен быть известен заранее")


class SaveWritesEveryTime(unittest.TestCase):
    def test_no_zero_marker_from_serialize(self):
        self.assertNotIn("lastSaved = serialize()", CODE,
                         "если serialize() вернёт nil, сравнение отбросит каждую запись")

    def test_empty_serialization_is_reported(self):
        self.assertIn('if type(s) ~= "string" or s == "" then GLB.SaveError = "сериализация вернула пустоту"',
                      CODE)

    def test_frame_loop_does_not_write_files(self):
        """saveNow() в кадре = запись на диск каждый кадр (и перезапись дефолтами)."""
        lines = CODE.split("\n")
        start = next(n for n, l in enumerate(lines) if l.startswith("local function frame()"))
        stop = next(n for n, l in enumerate(lines[start:], start) if l == "end")
        frame = "\n".join(lines[start:stop])
        long_enough = stop - start > 50
        self.assertTrue(long_enough, "кадровый цикл не найден: границы функции определились неверно")
        self.assertNotIn("saveNow()", frame)

    def test_explicit_save_points_exist(self):
        for pattern in (r"on\(chrome\.min\.Activated, function\(\) setOpen\(false\); saveNow\(\) end\)",
                        r"if not s then saveNow\(\) end"):
            self.assertTrue(re.search(pattern, TEXT), pattern)


class SaveOnEveryTouch(unittest.TestCase):
    """Запись должна происходить по действию, а не только при сворачивании окна."""

    def test_single_touch_hook(self):
        self.assertIn("if GLB.saveSoon then GLB.saveSoon() end", TEXT,
                      "одна общая точка: любое отпускание пальца в меню")

    def test_save_soon_declared_after_save_now(self):
        self.assertGreater(CODE.index("GLB.saveSoon = function()"), CODE.index("local function saveNow()"),
                           "saveSoon пишет через saveNow, значит объявляется позже")

    def test_save_soon_lives_in_glb(self):
        self.assertIn("GLB.saveSoon = function()", CODE)
        self.assertIn("GLB.saveAt, GLB.savePending", CODE,
                      "состояние в GLB: в главной функции уже выбраны все 200 локалей")

    def test_first_touch_writes_immediately(self):
        self.assertIn("GLB.saveAt, GLB.savePending = -10, false", CODE)

    def test_slider_end_saves(self):
        self.assertIn("function() saveSoon() end", TEXT, "конец перетаскивания ползунка/палитры")
        self.assertIn("saveSoon() -- конец перетаскивания", TEXT)

    def test_delayed_write_is_single(self):
        self.assertIn("if not GLB.savePending then", CODE,
                      "серия быстрых правок не должна порождать поток записи")


class AppearanceSettingsAreSaved(unittest.TestCase):
    """Новые настройки 4.7.19+ появились в UICFG и должны быть в сейве."""

    def test_new_appearance_keys_are_in_settings_table(self):
        for key in ("LabelScale", "RowDensity", "SideBright", "DimTabs", "HudX", "HudY", "HudTone"):
            self.assertIn(key, TEXT, key)

    def test_ui_is_serialized(self):
        self.assertIn("UI = UICFG", TEXT.split("local function serialize()", 1)[1][:200])


if __name__ == "__main__":
    unittest.main()
