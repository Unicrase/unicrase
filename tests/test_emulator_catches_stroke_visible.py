"""Эмулятор обязан краснеть на Visible у UIStroke (инцидент 2026-12-15).

Повод: в иконках-картинках цикл `for obj in ink do obj.Visible = false end`
трогал и рамки, и UIStroke (ключи ink — и те, и другие). В игре это падение
`Visible is not a valid member of UIStroke` на сборке меню (папка Main);
эмулятор оставался зелёным: у него запись шла через общий ALLOWED_PROPS,
где Visible разрешён для всех классов.

Тест берёт настоящий скрипт, подмешивает в копию старое присваивание
напрямую на UIStroke и требует, чтобы эмулятор напечатал ошибку Roblox дословно.
"""
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
TOOL = ROOT / "tools" / "emulate.py"


@unittest.skipUnless(TOOL.exists(), "нет tools/emulate.py")
class EmulatorCatchesStrokeVisible(unittest.TestCase):
    @unittest.skipUnless("ink[stroke(ring" in SCRIPT.read_text(encoding="utf-8"),
                         "в сборке нет отрисовки колец — ломать нечего")
    def test_visible_on_ui_stroke_fails_the_run(self):
        try:
            import lupa  # noqa: F401
        except ImportError:
            self.skipTest("lupa не установлена (pip install lupa)")
        src = SCRIPT.read_text(encoding="utf-8")
        old = "ink[stroke(ring, color, 0, 1.4)] = \"Color\""
        new = ("local _badRingSt = stroke(ring, color, 0, 1.4)\n"
               "\t\t\t_badRingSt.Visible = false\n"
               "\t\t\tink[_badRingSt] = \"Color\"")
        self.assertEqual(src.count(old), 1, "якорь для инжекта не найден ровно один раз")
        broken = src.replace(old, new)
        with tempfile.TemporaryDirectory() as tmp:
            broken_path = Path(tmp) / "broken.lua"
            broken_path.write_text(broken, encoding="utf-8")
            out = subprocess.run([sys.executable, str(TOOL), str(broken_path)],
                                 capture_output=True, text=True, timeout=180)
        text = out.stdout + out.stderr
        self.assertIn("Visible is not a valid member of UIStroke", text, text[-2000:])
        self.assertIn("STARTMAIN ERROR", text, "падение сборки должно быть видно в логе")
        self.assertIn("drawGlyph", text, "ошибка должна указывать на отрисовку глифа")


if __name__ == "__main__":
    unittest.main()
