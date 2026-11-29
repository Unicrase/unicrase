# Что важно помнить в работе над Enkaisy

## Главное правило ответа

**В КАЖДОМ ответе в конце — готовая ссылка на актуальную сборку.** Не «смотри коммит», а полностью:

```
https://raw.githubusercontent.com/Unicrase/unicrase/<commit>/Enkaisy_Combined_UI_v4_2.lua
```

Ссылка должна вести на последний запушенный commit (после `tools/release.sh` он печатает её сам).

## Правила работы (от пользователя)

- Весь скрипт базируется на 4.2, поверх — RCS, поиск, палитра HEX+RGB; потеря 4.3–4.7 принята.
- Новые PR не создавать — писать только `gh pr comment 7`.
- Ошибки присылаются скриншотами из Roblox в формате `[string "<asset id>"]:<строка>: <текст>`; номер строки = номер строки файла.
- Наводка не должна дрожать — правки не должны возвращать дрожание.
- Тесты: только `python3 -m unittest discover -s tests`.
- При удалении функций убирать строго перечисленное; ESP, Aim, FOV, Hitbox, Color, Players, Performance, Appearance, RCS — без изменений; без мёртвых ссылок.
- ESP-поведение — эталон исправности. Про лимит 31 Highlight не упоминать (тиммейты выключены, запуск через loadstring).
- Имена параметров наводки: `speed`, `smoothness`, `sticker`; переключатель `Instant aim`.
- FOV-радиусы — в пикселях, диапазон 5…360.
- Не перевыпускать 4.7.5 / 4.7.6 и не переписывать их комментарии в PR 7.

## Конвейер

1. `python3 tools/luau_check.py Enkaisy_Combined_UI_v4_2.lua`
2. `python3 -m unittest discover -s tests`
3. `./tools/check_all.sh` (7 шагов)
4. `./tools/release.sh <ver> "<note>"` — сам правит шапку, `GLB.BUILD`, копирует в `loadstring.lua`, коммитит и пушит, пишет комментарий в PR 7 и печатает ссылку.
5. Если после `release.sh` правилась шапка: `SKIP_HEAD_VER=1 ./tools/check_all.sh`, затем `cp Enkaisy_Combined_UI_v4_2.lua loadstring.lua` и коммит **поимённо** (release сам не коммитит `loadstring.lua` и `tests/`).

## Грабли (проверено)

- `release.sh` трогает `docs/UPSTREAM.md` → `git checkout docs/UPSTREAM.md`.
- Эмулятор: `__newindex` ругается на не-Roblox поле только у GUI-классов (`STRICT_CLASS`).
  Исключение для функций убрано в 4.7.24 — иначе `obj.style = function()` проходил молча.
  `tools/emulate.py` печатает `[pcall error]` (уникальные), `[warn]` и хвост повторов.
- Лимит Luau: 200 локальных переменных в функции. Замер на 4.7.19 (`python3 tools/locals_left.py`):
  `buildAim` — **200/200, свободных нет**, `startMain` — ~192/200 (2–8 свободных).
  Значит: ни одного нового `local` в этих двух функциях. Новое состояние
  — **только в `GLB.*`**: у инстансов Roblox своих полей не бывает (`hud.style = function() ... end`
  даёт `style is not a valid member of TextLabel` и роняет весь модуль, оставляя Aim/Targets/FOV
  пустыми). Новые хелперы — файловыми `function name()` (глобальные, не считаются).
- `local` в Lua не поднимается: использовать переменную до объявления — `nil` (в эмуляторе видно как «attempt to index a nil value»).
- Вставка текста в файл может обрезать строку и оставить обрывок — после каждой правки смотреть `luau_check`.
- Тесты на отсутствие кода должны фильтровать строки-комментарии (шапка упоминает удалённое).
