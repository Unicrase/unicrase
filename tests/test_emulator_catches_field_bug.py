"""Эмулятор обязан краснеть на своём поле у инстанса (4.7.24).

Повод: `hud.style = function() ... end` падал в игре
(`style is not a valid member of TextLabel`), а эмулятор показывал зелёный прогон:
в его `__newindex` стояло исключение для функций. Из-за этого проверка «а поймал
бы эмулятор эту ошибку?» давала ложное «нет».

Тест берёт настоящий скрипт, возвращает в копию старое присваивание поля и требует,
чтобы эмулятор напечатал ошибку Roblox дословно.
"""
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
TOOL = ROOT / "tools" / "emulate.py"


@unittest.skipUnless(TOOL.exists(), "нет tools/emulate.py")
class EmulatorCatchesCustomField(unittest.TestCase):
    @unittest.skipUnless("GLB.hudStyle" in SCRIPT.read_text(encoding="utf-8"),
                         "в 4.7.18 поля на объектах нет — ломать нечего")
    def test_field_on_instance_fails_the_run(self):
        try:
            import lupa  # noqa: F401
        except ImportError:
            self.skipTest("lupa не установлена (pip install lupa)")
        src = SCRIPT.read_text(encoding="utf-8")
        broken = (src.replace("GLB.hudStyle = function()", "hud.style = function()")
                     .replace("if GLB.hudStyle then GLB.hudStyle() end",
                              "if hud.style then hud.style() end"))
        self.assertNotEqual(src, broken, "в скрипте больше нет мест, которые тест ломает")
        with tempfile.TemporaryDirectory() as tmp:
            broken_path = Path(tmp) / "broken.lua"
            broken_path.write_text(broken, encoding="utf-8")
            out = subprocess.run(["python3", str(TOOL), str(broken_path)],
                                 capture_output=True, text=True, timeout=180)
        text = out.stdout + out.stderr
        self.assertIn("style is not a valid member of TextLabel", text, text[-2000:])
        self.assertIn("Aim init error", text, "должна быть видна причина пустых папок")


if __name__ == "__main__":
    unittest.main()
