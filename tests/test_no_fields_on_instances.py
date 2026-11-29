"""На объектах Roblox нельзя заводить свои поля (4.7.24).

Повод: `hud.style = function() ... end` — Roblox падает с
`style is not a valid member of TextLabel`, и вместе с ним умирает весь модуль
наводки: папки Aim / Targets / FOV остаются пустыми, а причина видна только в
консоли. Такое же падение даёт `obj.customFlag = true`.

Проверка статическая: для переменных, созданных через new("Класс", ...), любое
присваивание `var.Поле =` должно быть настоящим свойством Roblox-инстанса.
"""
import re
import unittest
from pathlib import Path

TEXT = (Path(__file__).resolve().parents[1] / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
LINES = TEXT.split("\n")

# свойства, которые реально есть у GUI-инстансов Roblox (используемые в проекте)
ROBLOX_PROPS = set("""
Parent Name ClassName Archivable Visible Text Size Position AnchorPoint BackgroundColor3 BackgroundTransparency
BackgroundImageTransparency TextColor3 TextSize TextTransparency TextStrokeTransparency TextStrokeColor3 FontFace
TextXAlignment TextYAlignment TextWrapped TextScaled TextTruncate RichText LineHeight MaxVisibleGraphemes ZIndex
Active AutoButtonColor Selectable Image ImageTransparency ImageColor3 ScaleType ImageRectSize ImageRectOffset
TileSize SliceCenter Rotation ClipsDescendants BorderSizePixel BorderColor3 LayoutOrder AutomaticSize
PlaceholderText PlaceholderColor3 ClearTextOnFocus Focused CursorPosition SelectionStart CanvasSize CanvasPosition
ScrollingDirection ScrollBarThickness ScrollingEnabled ScrollBarImageColor3 ScrollBarImageTransparency
ElasticBehavior Adornee StudsOffset StudsOffsetWorldSpace AlwaysOnTop Enabled Brightness Distance FogEnd FogStart
GroupTransparency DisplayOrder IgnoreGuiInset ResetOnSpawn ScreenInsets Scale Thickness Color ApplyStrokeMode
LineJoinMode CornerRadius CellSize CellPadding SortOrder Padding FillDirection HorizontalAlignment VerticalAlignment
SizeConstraint Transparency Value ClockTime ItemLineAlignment MaxDistance NearPlaneZ FieldOfView CameraType
CFrame RunContext Disabled Speed Pitch
""".split())

INT = re.compile(r'\s*(?:local\s+)?(\w+)\s*=\s*new\(\s*"')
NESTED = re.compile(r'\b(\w+)\.(\w+)\s*=\s*new\(\s*"')


class NoCustomFieldsOnInstances(unittest.TestCase):
    def instance_vars(self):
        names = set()
        for line in LINES:
            m = INT.match(line)
            if m:
                names.add(m.group(1))
        return names

    # имена, которые в этом же файле переиспользованы для обычных таблиц
    TABLES = {"f"}

    def test_no_assignments_of_unknown_properties(self):
        inst = self.instance_vars() - self.TABLES
        bad = []
        for n, line in enumerate(LINES, 1):
            code = line.split("--", 1)[0]
            for name in inst:
                m = re.match(r"\s*" + re.escape(name) + r"\.(\w+)\s*=(?!=)", code)
                if m and m.group(1) not in ROBLOX_PROPS:
                    bad.append("%d: %s" % (n, line.strip()[:90]))
        self.assertEqual(bad, [], "своё поле на объекте Roblox → 'not a valid member' и падение модуля")

    @unittest.skipUnless("GLB.hudStyle" in TEXT or "hud.style" in TEXT,
                         "в 4.7.18 HUD-стиля нет: падение hud.style появилось в 4.7.19")
    def test_hud_style_lives_in_globals(self):
        self.assertIn("GLB.hudStyle = function()", TEXT)
        # в шапке версии допустимо упоминание в тексте заметки — проверяем код
        code = "\n".join(l for l in LINES if not l.startswith("--"))
        self.assertNotIn("hud.style", code)


if __name__ == "__main__":
    unittest.main()
