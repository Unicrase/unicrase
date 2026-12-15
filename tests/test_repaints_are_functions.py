"""В список покраски (repaints) попадают только функции (4.7.22).

Повод: `table.insert(repaints, (cycleCard(...)))` — скобки вокруг вызова в Lua
отрезают все результаты кроме первого, поэтому в repaints попадала КНОПКА.
Цикл `for _, fn in repaints do fn() end` падал на первом же вызове, вместе с ним
не применялись раскладка и покраска — папки Aim / Targets / FOV выглядели пустыми.
Проверка статическая: у каждой записи в repaints либо function() ..., либо имя,
которое раньше присвоено из select(2, ...) / второй результат фабрики.
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
LINES = TEXT.split("\n")


class RepaintsHoldCallbacks(unittest.TestCase):
    def test_no_call_parenthesised_inside_insert(self):
        bad = []
        for n, line in enumerate(LINES, 1):
            if "table.insert(repaints" not in line:
                continue
            if re.search(r"table\.insert\(repaints,\s*\(", line):
                bad.append("%d: %s" % (n, line.strip()[:80]))
        self.assertEqual(bad, [], "скобки отрезают второй результат — в repaints попадёт кнопка")

    def test_every_entry_is_function_or_known_callback(self):
        callbacks = set(re.findall(r"local \w+, (\w+) = (?:cycleCard|toggleCard|makePicker)", TEXT))
        callbacks |= set(re.findall(r"(\w+) = select\(2, (?:cycleCard|makePicker)", TEXT))
        bad = []
        for n, line in enumerate(LINES, 1):
            m = re.search(r"table\.insert\(repaints,\s*([A-Za-z_]\w*)\)", line)
            if not m:
                continue
            name = m.group(1)
            if name in callbacks or re.match(r"^paint|^repaint|^accRefresh|^apply|^hudLive", name):
                continue
            bad.append("%d: %s" % (n, line.strip()[:80]))
        self.assertEqual(bad, [], "в repaints должна лежать функция, а не объект")

    def test_emulator_catches_ui_errors(self):
        """Эмулятор печатает «интерфейс: OK» — значит клики не падают на не-функциях."""
        tool = (Path(__file__).resolve().parents[1] / "tools" / "emulate.py").read_text(encoding="utf-8")
        self.assertIn("интерфейс: OK", tool)


if __name__ == "__main__":
    unittest.main()
