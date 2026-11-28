#!/usr/bin/env python3
"""Сколько локальных переменных ещё влезает в функцию до лимита Lua/Luau (200).

Зачем: каждый `local` в функции занимает регистр на всё время жизни области. При
~192 локалях функция ещё компилируется, при 201 — нет, и скрипт не загружается
целиком. Считать на глаз бесполезно (вложенные области, `local a, b`, замыкания),
поэтому спрашиваем живой компилятор через tools/emulate.py: вставляем в конец тела
функции пустые локали и смотрим, когда он ответит «too many local variables».

    python3 tools/locals_left.py                    # startMain и buildAim
    python3 tools/locals_left.py startMain frame    # только указанные
"""
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCE = ROOT / "Enkaisy_Combined_UI_v4_2.lua"
LIMIT = 200


def function_end(lines, start):
    """Конец функции верхнего уровня: первая строка `end` без отступа после начала."""
    for i in range(start + 1, len(lines)):
        if lines[i].rstrip() == "end":
            return i
    return len(lines) - 1


def compiles(text):
    with tempfile.NamedTemporaryFile("w", suffix=".lua", delete=False, encoding="utf-8") as f:
        f.write(text)
        path = f.name
    r = subprocess.run([sys.executable, str(ROOT / "tools" / "emulate.py"), path],
                       capture_output=True, text=True)
    pathlib.Path(path).unlink()
    out = r.stdout + r.stderr
    return "COMPILE OK" in out, out


def main():
    lines = SOURCE.read_text(encoding="utf-8").split("\n")
    for name in sys.argv[1:] or ["startMain", "buildAim"]:
        try:
            start = next(i for i, l in enumerate(lines) if l.startswith("local function %s(" % name))
        except StopIteration:
            print("%-10s функции нет в файле" % name)
            continue
        end = function_end(lines, start)

        def fits(n):
            inject = ["\tlocal zz%03d = %d" % (k, k) for k in range(n)]
            return compiles("\n".join(lines[:end] + inject + lines[end:]))[0]

        if not fits(0):
            print("%-10s вставка ломает разбор (не верхнего уровня или файл с ошибкой) — пропуск" % name)
            continue
        lo, hi = 0, 8
        while fits(hi) and hi < 400:
            lo, hi = hi, hi * 2
        while lo + 1 < hi:
            mid = (lo + hi) // 2
            if fits(mid):
                lo = mid
            else:
                hi = mid
        print("%-10s занято ~%3d из %d → влезает ещё %2d новых local (строка функции %d)"
              % (name, LIMIT - lo, LIMIT, lo, start + 1))


if __name__ == "__main__":
    main()
