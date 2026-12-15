"""Эмуляция Roblox API: довести скрипт до меню и прогнать кадровый цикл без запуска игры.

Зачем: статические проверки (компиляция, тесты) видят только текст. Реальные падения
вида «удалили поле — осталась строка math.clamp(AIMCFG.SilentR)» ловятся только
исполнением. Скрипт запускается напрямую, собирается меню, включаются тестовые функции
и прокручивается кадровый цикл (наводка, триггер, ESP, FOV, хитбоксы).

Запуск:  python3 tools/emulate.py [файл]      (нужен пакет lupa: pip install lupa)
Успех:   STARTMAIN OK + «кадровый цикл ... OK» и отсутствие STARTMAIN ERROR.
"""

import sys
import traceback
import json as _json
import os


def lua_to_py(v, depth=0):
    """Lua-таблица -> dict/list. lupa отдаёт Lua-таблицы непрозрачными объектами,
    поэтому json.dumps сам по себе падает, и JSONEncode возвращал nil."""
    if depth > 24:
        return None
    if isinstance(v, (str, int, float, bool)) or v is None:
        return v
    try:
        items = list(v.items())
    except Exception:  # noqa: BLE001
        return str(v)
    if not items:
        return {}
    cls = None
    try:
        cls = v["ClassName"]
    except Exception:  # noqa: BLE001
        cls = None
    if isinstance(cls, str) and cls == "Color3":
        return {"R": v["R"], "G": v["G"], "B": v["B"]}
    keys = [k for k, _ in items]
    if all(isinstance(k, (int, float)) for k in keys) and sorted(keys) == list(range(1, len(keys) + 1)):
        return [lua_to_py(v[i], depth + 1) for i in range(1, len(keys) + 1)]
    out = {}
    for k, val in items:
        out[str(k)] = lua_to_py(val, depth + 1)
    return out


FS_DIR = os.environ.get("EMU_FS", "/tmp/enkaisy_emulate_fs")


def _fs_path(name):
    os.makedirs(FS_DIR, exist_ok=True)
    return os.path.join(FS_DIR, name.replace("/", "_"))


def fs_write(name, data):
    with open(_fs_path(name), "w", encoding="utf-8") as f:
        f.write(data)
    return True


def fs_read(name):
    path = _fs_path(name)
    if not os.path.exists(path):
        return None
    with open(path, encoding="utf-8") as f:
        return f.read()


def fs_delete(name):
    path = _fs_path(name)
    if os.path.exists(path):
        os.remove(path)
        return True
    return False


def fs_list():
    os.makedirs(FS_DIR, exist_ok=True)
    return os.listdir(FS_DIR)


def json_encode(v):
    try:
        return _json.dumps(lua_to_py(v), ensure_ascii=False)
    except Exception as exc:  # noqa: BLE001
        print("[json_encode error]", exc)
        return None


def json_decode(text):
    try:
        return _json.loads(text)
    except Exception:  # noqa: BLE001
        return None


def py_to_lua_table(L, v):
    """dict/list -> Lua-таблица (для JSONDecode)."""
    if isinstance(v, dict):
        t = L.table()
        for k, val in v.items():
            t[k] = py_to_lua_table(L, val)
        return t
    if isinstance(v, list):
        t = L.table()
        for i, val in enumerate(v, 1):
            t[i] = py_to_lua_table(L, val)
        return t
    return v

from lupa import LuaRuntime

SOURCE = sys.argv[1] if len(sys.argv) > 1 else "/home/user/unicrase/Enkaisy_Combined_UI_v4_2.lua"
KEYTEXT = sys.argv[2] if len(sys.argv) > 2 else None

LUA_PRELUDE = r"""
-- ============================ перечисления ============================
local function enumItems(list)
    local t = {}
    for _, v in ipairs(list) do t[v] = v end
    return t
end
local __E = {
    Material = enumItems({"Plastic","SmoothPlastic","Neon","Glass","ForceField","CrackedLava","Ice",
        "Foil","Metal","Water","Wood","Slate","Concrete","Granite","Marble","Sand","Fabric","Grass"}),
    ScaleType = enumItems({"Crop","Fit","Stretch"}),
    TextXAlignment = enumItems({"Left","Center","Right"}),
    TextYAlignment = enumItems({"Top","Center","Bottom"}),
    ScrollingDirection = enumItems({"X","Y"}),
    AutomaticSize = enumItems({"X","Y","XY","None"}),
    SortOrder = enumItems({"LayoutOrder","Name","Custom"}),
    FillDirection = enumItems({"Horizontal","Vertical"}),
    ApplyStrokeMode = enumItems({"Contextual","Border"}),
    LineJoinMode = enumItems({"Round","Miter","Bevel"}),
    ZIndexBehavior = enumItems({"Global","Sibling"}),
    ScreenInsets = enumItems({"None","DeviceSafeInsets","CoreUISafeInsets","TopbarSafeInsets"}),
    HighlightDepthMode = enumItems({"AlwaysOnTop","Occluded"}),
    UserInputType = enumItems({"Touch","MouseButton1","MouseButton2","MouseMovement"}),
    KeyCode = setmetatable({}, {__index = function(t, k) rawset(t, k, k) return k end}),
    RaycastFilterType = enumItems({"Exclude","Include"}),
    EasingStyle = enumItems({"Linear","Quad","Cubic","Sine"}),
    EasingDirection = enumItems({"In","Out","InOut"}),
    PlaybackState = enumItems({"Playing","Completed"}),
    Font = enumItems({"Gotham","GothamBold","GothamMedium","GothamBlack","Code","Arial"}),
    FontWeight = enumItems({"Thin","ExtraLight","Light","Regular","Medium","SemiBold","Bold","ExtraBold","Heavy"}),
    FontStyle = enumItems({"Normal","Italic"}),
    TextTruncate = enumItems({"None","AtEnd","SplitWord"}),
    AutomaticCanvasSize = enumItems({"X","Y","XY","None"}),
    ScrollingDirection2 = enumItems({"X","Y","XY"}),
    SizeConstraint = enumItems({"RelativeXY","RelativeXX","RelativeYY"}),
    HorizontalAlignment = enumItems({"Left","Center","Right"}),
    VerticalAlignment = enumItems({"Top","Center","Bottom"}),
    ActuatorRelativeTo = enumItems({"Attachment0","Attachment1","World"}),
    TextDirection = enumItems({"LeftToRight","RightToLeft"}),
    NameOcclusion = enumItems({"None","Enemy","All"}),
    QualityLevel = enumItems({"Automatic","Level01","Level02","Level03","Level04","Level05"}),
    Technology = enumItems({"Legacy","Voxel","ShadowMap","Future","Compatibility"}),
    VideoSampleSize = enumItems({"1x1"}),
    HttpContentType = enumItems({"ApplicationJson"}),
    SaveMethod = enumItems({"DataStore"}),
    AvatarContextMenuOption = enumItems({"Friend","Chat"}),
    SafeAreaCompatibility = enumItems({"None","FullscreenExtension"}),
    ScreenInsetsType = enumItems({"None","DeviceSafeInsets","CoreUISafeInsets","TopbarSafeInsets"}),
    HumanoidStateType = enumItems({"Running","Jumping","Falling"}),
    CameraType = enumItems({"Custom","Scriptable","Fixed"}),
    CoreGuiType = enumItems({"All","PlayerList","Health"}),
    RunContext = enumItems({"Legacy","Server","Client"}),
    ThumbnailType = enumItems({"Avatar","HeadShot"}),
}
-- любое неизвестное перечисление эмуляции отдаёт себя как значение: в игре это настоящий Enum
__E.RenderPriority = enumItems({"First", "Input", "Camera", "Character", "Last"})
for i, n in ipairs({"First", "Input", "Camera", "Character", "Last"}) do
    __E.RenderPriority[n] = {Name = n, Value = i * 100}
end
Enum = setmetatable(__E, {__index = function(t, k)
    local sub = setmetatable({}, {__index = function(_, key) return key end})
    rawset(t, k, sub)
    return sub
end})

-- ============================ типы значений ============================
local c3mt -- метатип Color3: объявляем заранее, он нужен withC3 (ниже присваивается)
local mk  -- объявляем заранее: mk для Color3 и withC3 ссылаются друг на друга
local function withC3(t)
    if type(t) ~= "table" then return t end
    local cls = t.ClassName
    if cls == "Color3" then return setmetatable(t, c3mt) end
    if cls == "Color3Value" then
        setmetatable(t, {__index = function(o, key)
            if key == "Value" then return withC3(rawget(o, "Value")) end
        end})
    end
    return t
end
mk = function(cls, fields)
    local t = {}
    t.ClassName = cls
    for k, v in pairs(fields or {}) do t[k] = v end
    return withC3(t) -- Color3 всегда с методами Lerp/ToHSV/ToHex
end
UDim = { new = function(s, o) return mk("UDim", {Scale = s or 0, Offset = o or 0}) end }
UDim2 = { new = function(sx, ox, sy, oy) return mk("UDim2", {X = {Scale = sx or 0, Offset = ox or 0},
    Y = {Scale = sy or 0, Offset = oy or 0}}) end }
UDim2.fromScale = function(x, y) return UDim2.new(x or 0, 0, y or 0, 0) end
UDim2.fromOffset = function(x, y) return UDim2.new(0, x or 0, 0, y or 0) end
TweenInfo_ = { new = function(t, st, ed) return mk("TweenInfo", {Time = t or 1}) end }
TweenInfo = TweenInfo_
Color3 = {
    new = function(r, g, b) return mk("Color3", {R = r or 0, G = g or 0, B = b or 0}) end,
    fromRGB = function(r, g, b) return mk("Color3", {R = (r or 0) / 255, G = (g or 0) / 255, B = (b or 0) / 255}) end,
    fromHSV = function(h, s, v) return mk("Color3", {R = h or 0, G = s or 0, B = v or 0}) end,
}
c3mt = {
    __index = function(t, k)
        if k == "Lerp" then
            -- Настоящая линейная интерполяция: раньше здесь возвращался первый цвет,
            -- и любая настройка «сдвинуть оттенок» выглядела в эмуляторе неработающей.
            return function(a, b, t2)
                t2 = t2 or 0
                local function mix(x, y) return (x or 0) + ((y or 0) - (x or 0)) * t2 end
                return setmetatable(mk("Color3", {R = mix(a.R, b and b.R), G = mix(a.G, b and b.G),
                    B = mix(a.B, b and b.B)}), c3mt)
            end
        elseif k == "ToHSV" then
            return function(a) return a.R or 0, a.G or 0, a.B or 0 end
        elseif k == "ToHex" then
            return function(a) return "AABBCC" end
        end
        return nil
    end,
}
-- make Color3 instances carry methods
local function color(r, g, b)
    local c = Color3.new(r, g, b)
    return setmetatable(c, c3mt)
end
-- Color3, созданный через mk() или полученный из свойства, тоже обязан уметь Lerp/ToHSV:
-- раньше метатип был только у color(), и «attempt to call a nil value (method 'Lerp')»
-- валил кадровый цикл на любом интерполируемом цвете.
local function withC3(t)
    if type(t) ~= "table" then return t end
    local cls = t.ClassName
    if cls == "Color3" then return setmetatable(t, c3mt) end
    -- C.Color3Value формы: держим метатип на обёртке, чтобы t.Value:Lerp() тоже работал
    if cls == "Color3Value" then
        setmetatable(t, {__index = function(o, key)
            if key == "Value" then return withC3(rawget(o, "Value")) end
        end})
    end
    return t
end
Color3.new = function(r, g, b) return withC3(mk("Color3", {R = r or 0, G = g or 0, B = b or 0})) end
Color3.fromRGB = function(r, g, b)
    return withC3(mk("Color3", {R = (r or 0) / 255, G = (g or 0) / 255, B = (b or 0) / 255}))
end
Color3.fromHSV = function(h, s, v)
    -- Та же формула, что в Roblox: без неё «акцент» и «цвет круга» в эмуляторе всегда 0,0,0,
    -- и любые проверки цвета выглядят сломанными.
    h, s, v = h or 0, s or 0, v or 0
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p2, q, t2 = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    local r, g, b
    local m = i % 6
    if m == 0 then r, g, b = v, t2, p2
    elseif m == 1 then r, g, b = q, v, p2
    elseif m == 2 then r, g, b = p2, v, t2
    elseif m == 3 then r, g, b = p2, q, v
    elseif m == 4 then r, g, b = t2, p2, v
    else r, g, b = v, p2, q end
    return withC3(mk("Color3", {R = r, G = g, B = b}))
end
Color3.fromHex = function(hex)
    local h = tostring(hex):gsub("#", "")
    if #h ~= 6 then error("invalid hex") end
    local r = tonumber(h:sub(1, 2), 16) or 0
    local g = tonumber(h:sub(3, 4), 16) or 0
    local b = tonumber(h:sub(5, 6), 16) or 0
    return setmetatable(mk("Color3", {R = r / 255, G = g / 255, B = b / 255}), c3mt)
end
local v2mt
v2mt = {
    __index = function(t, k)
        if k == "Magnitude" then return math.sqrt((t.X or 0) ^ 2 + (t.Y or 0) ^ 2) end
        if k == "Unit" then
            local m = math.sqrt((t.X or 0) ^ 2 + (t.Y or 0) ^ 2)
            if m == 0 then return setmetatable(mk("Vector2", {X = 0, Y = 0}), v2mt) end
            return setmetatable(mk("Vector2", {X = t.X / m, Y = t.Y / m}), v2mt)
        end
        return nil
    end,
    __add = function(a, b) return setmetatable(mk("Vector2", {X = (a.X or 0) + (b.X or 0), Y = (a.Y or 0) + (b.Y or 0)}), v2mt) end,
    __sub = function(a, b) return setmetatable(mk("Vector2", {X = (a.X or 0) - (b.X or 0), Y = (a.Y or 0) - (b.Y or 0)}), v2mt) end,
    __mul = function(a, s) return setmetatable(mk("Vector2", {X = (a.X or 0) * (s or 0), Y = (a.Y or 0) * (s or 0)}), v2mt) end,
    __div = function(a, s)
        if type(s) == "table" then return setmetatable(mk("Vector2", {X = (a.X or 0) / (s.X or 1), Y = (a.Y or 0) / (s.Y or 1)}), v2mt) end
        return setmetatable(mk("Vector2", {X = (a.X or 0) / (s or 1), Y = (a.Y or 0) / (s or 1)}), v2mt)
    end,
}
Vector2 = { new = function(x, y) return setmetatable(mk("Vector2", {X = x or 0, Y = y or 0}), v2mt) end }
local v3mt
v3mt = {
    __add = function(a, b) return setmetatable(mk("Vector3", {X = (a.X or 0) + (b.X or 0), Y = (a.Y or 0) + (b.Y or 0), Z = (a.Z or 0) + (b.Z or 0)}), v3mt) end,
    __sub = function(a, b) return setmetatable(mk("Vector3", {X = (a.X or 0) - (b.X or 0), Y = (a.Y or 0) - (b.Y or 0), Z = (a.Z or 0) - (b.Z or 0)}), v3mt) end,
    __mul = function(a, b)
        if type(b) == "number" then return setmetatable(mk("Vector3", {X = (a.X or 0) * b, Y = (a.Y or 0) * b, Z = (a.Z or 0) * b}), v3mt) end
        if type(a) == "number" then return setmetatable(mk("Vector3", {X = (b.X or 0) * a, Y = (b.Y or 0) * a, Z = (b.Z or 0) * a}), v3mt) end
        return setmetatable(mk("Vector3", {X = 0, Y = 0, Z = 0}), v3mt)
    end,
    __index = function(t, k)
        if k == "Unit" then
            local m = math.sqrt((t.X or 0) ^ 2 + (t.Y or 0) ^ 2 + (t.Z or 0) ^ 2)
            if m == 0 then return mk("Vector3", {X = 0, Y = 0, Z = 1}) end
            return setmetatable(mk("Vector3", {X = t.X / m, Y = t.Y / m, Z = t.Z / m}), getmetatable(t))
        elseif k == "Magnitude" then
            return math.sqrt((t.X or 0) ^ 2 + (t.Y or 0) ^ 2 + (t.Z or 0) ^ 2)
        end
        return nil
    end,
}
Vector3 = { new = function(x, y, z) return setmetatable(mk("Vector3", {X = x or 0, Y = y or 0, Z = z or 0}), v3mt) end }
CFrame = {
    new = function(pos) return mk("CFrame", {Position = pos or Vector3.new(0, 0, 0), LookVector = Vector3.new(0, 0, -1),
        RightVector = Vector3.new(1, 0, 0), UpVector = Vector3.new(0, 1, 0)}) end,
    lookAt = function(pos, target)
        local look = target - pos
        if look.Magnitude > 0 then look = look.Unit else look = Vector3.new(0, 0, -1) end
        return mk("CFrame", {Position = pos, LookVector = look, RightVector = Vector3.new(1, 0, 0), UpVector = Vector3.new(0, 1, 0)})
    end,
    Angle = function() return mk("CFrame", {}) end
}
Rect = { new = function() return mk("Rect", {}) end }
NumberRange = { new = function(a, b) return mk("NumberRange", {Min = a, Max = b or a}) end }
NumberSequence = { new = function(...) return mk("NumberSequence", {}) end }
NumberSequenceKeypoint = { new = function(t, v) return mk("NumberSequenceKeypoint", {Time = t, Value = v}) end }
ColorSequence = { new = function(...) return mk("ColorSequence", {}) end }
ColorSequenceKeypoint = { new = function(t, c) return mk("ColorSequenceKeypoint", {Time = t, Value = c}) end }
Font = {
    new = function(family, weight, style) return mk("Font", {Family = family or "rbxasset://fonts/families/Roboto.json"}) end,
    fromEnum = function(e) return mk("Font", {Family = "rbxasset://fonts/families/" .. tostring(e) .. ".json"}) end,
    fromName = function(n, w) return mk("Font", {Family = "rbxasset://fonts/families/" .. tostring(n) .. ".json"}) end,
    fromId = function(n, w) return mk("Font", {Family = "rbxasset://fonts/families/" .. tostring(n) .. ".json"}) end,
}
Ray = { new = function() return mk("Ray", {}) end }
RaycastParams = { new = function()
    return mk("RaycastParams", {FilterDescendantsInstances = {}, FilterType = "Exclude",
        IgnoreWater = false, CollisionGroup = "Default", RespectCanCollide = true, BruteForceAllSlow = false})
end }

-- ============================ инстансы ============================
local created, parents = {}, {}
CREATED = created -- глобальная ссылка для стресс-теста интерфейса
-- Свойства, которые эмулятор считает настоящими (как у Roblox-инстанса).
ALLOWED_PROPS = {}
for _, k in ipairs({
    "Visible", "Text", "Size", "Position", "AnchorPoint", "BackgroundColor3", "BackgroundTransparency",
    "TextColor3", "TextSize", "TextTransparency", "TextStrokeTransparency", "TextStrokeColor3", "FontFace",
    "TextXAlignment", "TextYAlignment", "TextWrapped", "TextScaled", "TextTruncate", "RichText", "LineHeight",
    "ZIndex", "Active", "AutoButtonColor", "Selectable", "Image", "ImageTransparency", "ImageColor3", "ScaleType",
    "Rotation", "ClipsDescendants", "BorderSizePixel", "BorderColor3", "LayoutOrder", "AutomaticSize",
    "PlaceholderText", "PlaceholderColor3", "ClearTextOnFocus", "CanvasSize", "CanvasPosition", "ScrollingDirection",
    "ScrollBarThickness", "ScrollingEnabled", "ScrollBarImageColor3", "ScrollBarImageTransparency", "ElasticBehavior",
    "Adornee", "StudsOffset", "AlwaysOnTop", "Enabled", "Brightness", "GroupTransparency", "DisplayOrder",
    "IgnoreGuiInset", "ResetOnSpawn", "ScreenInsets", "Scale", "Thickness", "Color", "ApplyStrokeMode",
    "LineJoinMode", "CornerRadius", "CellSize", "CellPadding", "SortOrder", "Padding", "FillDirection",
    "Transparency", "Value", "ClockTime", "MaxVisibleGraphemes", "SizeConstraint", "ItemLineAlignment",
    "PaddingLeft", "HorizontalAlignment", "VerticalAlignment", "Archivable", "RunContext", "Speed", "Pitch", "FieldOfView", "Ambient",
    "ZIndexBehavior", "ScreenInsets", "IgnoreGuiInset", "DisplayOrder", "ResetOnSpawn", "AutoLocalize",
    "SelectionGroup", "SelectionBehaviorUp", "SelectionBehaviorDown", "SelectionBehaviorLeft",
    "SelectionBehaviorRight", "SelectionBehaviorFront", "SelectionBehaviorBack", "SurfaceGuiSizingMode",
    -- служебные поля эмулятора для игроков и сервисов
    "UserId", "DisplayName", "Team", "Character", "CharacterAppearanceId", "AccountAge",
    "MembershipType", "LocalPlayer", "CurrentCamera", "Raycast", "GetServers",
    "GetPlayergui", "LoadCharacter", "TouchEnabled", "OnScreenKeyboardVisible",
    "PaddingLeft",
    "PaddingRight",
    "PaddingTop",
    "PaddingBottom",
    "AspectRatio",
    "AspectType",
    "DominantAxis",
    "TileSize",
    "ScaleType",
    "Blur",
    "Brightness",
    "Contrast",
    "Saturation",
    "On",
    "Condition",
    "Amount",
    "FocusDistance",
    "InFocusRadius",
    "FarIntensity",
    "NearIntensity",
    "Keypoints",
    "TimeOfDay",
    "FillColor",
    "FillTransparency",
    "AutomaticCanvasSize",
}) do ALLOWED_PROPS[k] = true end

-- Классы, у которых Roblox-инстанс действительно не принимает чужих полей.
-- Ошибка «X is not a valid member of Y» в игре появлялась именно на них (TextLabel и т.п.).
STRICT_CLASS = {}
for _, k in ipairs({"Frame", "TextLabel", "TextButton", "TextBox", "ImageLabel", "ImageButton", "ScreenGui",
        "CanvasGroup", "UIStroke", "UICorner", "UIGradient", "UIListLayout", "UIGridLayout", "UIPadding",
        "UIScale", "ScrollingFrame", "BlurEffect", "BillboardGui", "Frame", "Folder"}) do
    STRICT_CLASS[k] = true
end

-- У чисто-модификаторных классов Roblox нет GUI-членов (Visible, Position, Background*…).
-- Общий ALLOWED_PROPS пропускал бы их, и эмулятор оставался зелёным там, где Roblox
-- падал с «X is not a valid member of Y» — баг Visible на UIStroke прошёл именно так.
CLASS_MEMBERS = {
    UIStroke = {ApplyStrokeMode = true, Color = true, LineJoinMode = true, Thickness = true, Transparency = true},
    UICorner = {CornerRadius = true},
    UIScale = {Scale = true},
    UIGradient = {Color = true, Enabled = true, Offset = true, Rotation = true, Transparency = true,
        Texture = true, TextureSize = true, TextureSpeed = true},
    UIPadding = {PaddingBottom = true, PaddingLeft = true, PaddingRight = true, PaddingTop = true},
    UIListLayout = {FillDirection = true, HorizontalAlignment = true, HorizontalSortDirection = true,
        Padding = true, SortOrder = true, VerticalAlignment = true, VerticalSortDirection = true},
    UIGridLayout = {CellLayoutOrder = true, CellPadding = true, CellSize = true, FillDirection = true,
        HorizontalAlignment = true, SortOrder = true, StartCorner = true, VerticalAlignment = true},
}

-- методы, которые эмулятор подменяет на инстансах (в Roblox это настоящие члены)
EMU_METHOD = {}
for _, k in ipairs({"WaitForChild", "FindFirstChild", "FindFirstChildOfClass", "GetChildren", "GetDescendants",
        "GetAttribute", "SetAttribute", "GetPropertyChangedSignal", "IsA", "IsDescendantOf", "Clone", "Destroy",
        "FindFirstAncestorOfClass", "GetPlayers", "GetTeams", "GetService", "Connect", "Once", "Wait", "GetMouseLocation",
        "GetFocusedTextBox", "GetGuiObjectsAtPosition"}) do
    EMU_METHOD[k] = true
end

local function newInstance(cls)
    local o
    o = {
        ClassName = cls, Name = cls, Parent = nil, children = {},
        _signals = {}, _props = {},
    }
    -- универсальный __index: свойства, дети, методы
    setmetatable(o, {
        -- Roblox: у инстанса НЕТ настраиваемых полей. Запись своего поля — не «тихо
        -- проигнорировать», а ошибка "X is not a valid member of Y" и падение модуля.
        -- Разрешаем только внутренние ключи эмулятора и известные свойства/методы.
        __newindex = function(t, k, v)
            if type(k) == "string" and (k:sub(1, 1) == "_" or k == "children" or k == "ClassName" or k == "Name"
                or k == "Parent" or ALLOWED_PROPS[k]) then
                rawset(t, k, v)
                return
            end
            error(string.format("%s is not a valid member of %s", tostring(k), tostring(rawget(t, "ClassName"))), 2)
        end,
        __index = function(t, k)
            local raw = rawget(t, k)
            if raw ~= nil then return raw end
            if k == "FindFirstChild" then
                return function(self, name) for _, c in ipairs(self.children) do if c.Name == name then return c end end end
            elseif k == "FindFirstChildOfClass" then
                return function(self, cname) for _, c in ipairs(self.children) do if c.ClassName == cname then return c end end end
            elseif k == "FindFirstChildWhichIsA" then
                return function(self, cname) for _, c in ipairs(self.children) do if c.ClassName == cname then return c end end end
            elseif k == "FindFirstAncestorOfClass" or k == "FindFirstAncestorWhichIsA" then
                return function(self, cname)
                    local parent = self.Parent
                    while parent do
                        if parent:IsA(cname) then return parent end
                        parent = parent.Parent
                    end
                    return nil
                end
            elseif k == "GetChildren" then
                return function(self) return self.children end
            elseif k == "GetDescendants" then
                return function(self)
                    local out = {}
                    local function walk(n) for _, c in ipairs(n.children) do table.insert(out, c) walk(c) end end
                    walk(self)
                    return out
                end
            elseif k == "IsA" then
                return function(self, cname) return self.ClassName == cname end
            elseif k == "WaitForChild" then
                return function(self, name) return self:FindFirstChild(name) or newInstance(name) end
            elseif k == "Destroy" then
                return function(self) self.Parent = nil end
            elseif k == "Clone" then
                return function(self) return newInstance(self.ClassName) end
            elseif k == "GetPropertyChangedSignal" then
                return function(self) return mkSignal("prop", self) end
            elseif k == "GetAttribute" then
                -- настоящие атрибуты: логика страниц хранит в них выданный размер
                return function(self, name)
                    local a = rawget(self, "__attr")
                    return a and a[name] or nil
                end
            elseif k == "SetAttribute" then
                return function(self, name, value)
                    local a = rawget(self, "__attr")
                    if type(a) ~= "table" then a = {}; rawset(self, "__attr", a) end
                    a[name] = value
                end
            elseif k == "IsDescendantOf" then
                return function(self) return true end
            elseif k == "CreateEditableImage" then
                -- Roblox may deny editable-image creation; nil exercises the script's documented fallback.
                return function(self) return nil end
            elseif k == "GetPlayers" or k == "GetTeams" then
                return function(self) return {} end
            elseif k == "GetService" then
                return function(self, name) return service(name) end
            elseif k == "Connect" then
                return function(self, fn) return mkSignal("x", self) end
            elseif k == "Once" then
                return function(self, fn) return mkSignal("x", self) end
            elseif k == "Wait" then
                return function(self) return nil end
            elseif k == "Play" or k == "Pause" or k == "Cancel" then
                return function(self) end
            elseif k == "GetValue" then
                return function(self) return 60 end
            elseif k == "IsFocused" then
                return function(self) return false end
            elseif k == "GetMouseLocation" then
                return function(self) return Vector2.new(0, 0) end
            elseif k == "GetFocusedTextBox" then
                return function(self) return nil end
            elseif k == "GetGuiObjectsAtPosition" then
                return function(self) return {} end
            elseif k == "Create" then
                return function(self, inst, info, props)
                    local tw = mk("Tween", {})
                    tw.Play = function() end
                    tw.Cancel = function() end
                    tw.Pause = function() end
                    tw.Completed = mkSignal("tw", nil)
                    return tw
                end
            elseif k == "AddTag" or k == "RemoveTag" or k == "HasTag" then
                return function(self) return nil end
            elseif k == "GetTagged" then
                return function(self) return {} end
            elseif k == "BindToRenderStep" then
                return function(self, name, prio, fn)
                    RENDER_STEPS[name] = fn
                end
            elseif k == "UnbindFromRenderStep" then
                return function(self, name) RENDER_STEPS[name] = nil end
            elseif k == "ViewportPointToRay" or k == "ScreenPointToRay" then
                return function(self) return mk("Ray", {Origin = Vector3.new(0,0,0), Direction = Vector3.new(0,0,1)}) end
            elseif k == "WorldToViewportPoint" or k == "WorldToScreenPoint" then
                return function(self) return Vector3.new(400, 300, 1), true end
            elseif k == "Raycast" then
                return function(self) return nil end
            elseif k == "GetGuiInset" then
                return function(self) return Vector2.new(0, 0) end
            elseif k == "SetCore" or k == "SetCoreGuiEnabled" then
                return function(self) return true end
            elseif k == "PreloadAsync" or k == "Preload" then
                return function(self) return nil end
            elseif k == "GetRankInGroup" or k == "GetRoleInGroup" then
                return function(self) return 0, "Guest" end
            elseif k == "GetNetworkPing" then
                return function(self) return 0.05 end
            elseif k == "GetPlayerFromCharacter" then
                return function(self) return nil end
            elseif k == "JSONEncode" or k == "JSONDecode" then
                -- Настоящий JSON через Python: без него «сохранение настроек» в эмуляторе
                -- проверить нельзя — все сейвы превращались в nil.
                if k == "JSONEncode" then
                    return function(self, v) return __py_json_encode(v) end
                end
                return function(self, v) return __py_json_decode(tostring(v)) end
            elseif k == "HttpGet" or k == "GetAsync" then
                return function(self) return nil end
            elseif k == "GetInstanceAddedSignal" or k == "GetInstanceRemovedSignal" then
                return function(self, tag) return mkSignal("tag", self) end
            elseif k == "GetUserIdFromNameAsync" then
                return function(self) return 1 end
            end
            -- свойства по умолчанию
            if k == "AbsolutePosition" then
                -- как в игре: позиция в долях/пикселях минус AnchorPoint от собственного размера
                local pos = rawget(t, "Position")
                local size, ap = rawget(t, "AbsoluteSize"), rawget(t, "AnchorPoint")
                local sx = size and (size.X or 0) or 0
                local sy = size and (size.Y or 0) or 0
                local ax = ap and (ap.X or 0) or 0
                local ay = ap and (ap.Y or 0) or 0
                local bx, by = SCREEN.X / 2, SCREEN.Y / 2
                if type(pos) == "table" and type(pos.X) == "table" then
                    bx = (pos.X.Offset or 0) + (pos.X.Scale or 0) * SCREEN.X
                    by = (pos.Y.Offset or 0) + (pos.Y.Scale or 0) * SCREEN.Y
                end
                return Vector2.new(bx - sx * ax, by - sy * ay)
            end
            if k == "AbsoluteSize" then
                -- приближение как в игре: offset-размер + доля родителя (родителем считаем экран)
                local sz = rawget(t, "Size")
                if type(sz) == "table" and type(sz.X) == "table" then
                    local w = (sz.X.Offset or 0) + (sz.X.Scale or 0) * SCREEN.X
                    local h = (sz.Y.Offset or 0) + (sz.Y.Scale or 0) * SCREEN.Y
                    if w > 0.5 or h > 0.5 then return Vector2.new(w, h) end
                end
                -- без явного размера элемент занимает весь родитель; у ScreenGui родителя нет — экран
                local par = rawget(t, "Parent")
                if par then
                    local ps = par.AbsoluteSize
                    return Vector2.new(ps.X, ps.Y)
                end
                return SCREEN
            end
            if k == "ViewportSize" then return SCREEN end
            if k == "CanvasPosition" then return rawget(t, "CanvasPosition") or Vector2.new(0, 0) end
            if k == "Text" then return "" end
            if k == "Position" then return UDim2.new(0,0,0,0) end
            if k == "Size" then return UDim2.new(0,0,0,0) end
            if k == "Visible" then return true end
            if k == "Enabled" then return true end
            if k == "Transparency" then return 0 end
            if k == "BackgroundTransparency" then return 0 end
            if k == "Rotation" then return 0 end
            if k == "Thickness" then return 1 end
            if k == "CFrame" then
                return mk("CFrame", {Position = Vector3.new(0, 5, 0), LookVector = Vector3.new(0, 0, -1),
                    RightVector = Vector3.new(1, 0, 0), UpVector = Vector3.new(0, 1, 0)})
            end
            if k == "LookVector" or k == "RightVector" or k == "UpVector" then return Vector3.new(0, 0, -1) end
            if k == "p" or k == "X" then return 0 end
            if k == "Health" or k == "MaxHealth" then return 100 end
            if k == "Character" then return nil end
            if k == "LocalPlayer" then return nil end
            if k == "CurrentCamera" then return nil end
            if k == "ScreenInsets" then return "None" end
            if k == "ImageContent" then return nil end
            if k == "IsLoaded" then return true end
            if k == "Magnitude" then return 1 end
            if k == "Unit" then return t end
            if k == "X" or k == "Y" or k == "Z" then return 0 end
            if k == "Scale" then return 1 end
            if k == "Offset" then return 0 end
            if k == "Color" then return color(1,1,1) end
            if type(k) == "string" and k:sub(-6) == "Color3" then return color(1,1,1) end
            -- у ColorSequence/NumberSequence и т.п. значения берём с метатипом
            if rawget(t, k) ~= nil then return withC3(rawget(t, k)) end
            if k == "Team" then return nil end
            if k == "UserId" then return 1 end
            if k == "DisplayName" then return "Player" end
            if k == "TouchEnabled" then return true end
            if k == "OnScreenKeyboardVisible" then return false end
            if k == "OnScreenKeyboardPosition" then return Vector2.new(0, 0) end
            if k == "MouseIconEnabled" then return true end
            if k == "CharacterAutoLoads" then return true end
            if k == "Workspace" then return nil end
            if k == "Lighting" then return nil end
            if SIGNALS[k] then return mkSignal(k, t) end
            return nil
        end,
        __newindex = function(t, k, v)
            if k == "Parent" then
                local old = rawget(t, "Parent")
                if old and old.children then
                    for i, c in ipairs(old.children) do if c == t then table.remove(old.children, i) break end end
                end
                rawset(t, "Parent", v)
                if v and v.children then table.insert(v.children, t) end
                return
            end
            -- Roblox: у инстанса нет настраиваемых полей. Своё поле — не «тихо проглотить»,
            -- а ошибка "X is not a valid member of Y" и падение того кода, что его ставит.
            -- строгость только для GUI-инстансов: сервисы, игроки и камеры эмулятор
            -- настраивает сам, и подменять там члены — нормальный приём заглушки
            local cls = tostring(rawget(t, "ClassName"))
            local strict = STRICT_CLASS[cls]
            if strict and type(k) == "string" then
                local internal = k:sub(1, 1) == "_" or k == "children" or k == "ClassName" or k == "Name"
                    or EMU_METHOD[k]
                local ok
                if CLASS_MEMBERS[cls] then
                    -- у модификаторного класса список членов свой: общий ALLOWED_PROPS
                    -- пропускал бы, например, Visible на UIStroke, а Roblox его отвергает.
                    ok = internal or CLASS_MEMBERS[cls][k] == true
                else
                    ok = internal or ALLOWED_PROPS[k]
                end
                if not ok then
                    -- Раньше здесь стояло ещё `type(v) ~= "function"`, и тогда
                    -- `obj.style = function() ... end` проходил молча: эмулятор
                    -- зеленел там, где Roblox падал. Исключение теперь только по
                    -- именам из EMU_METHOD (подмена готовых методов заглушками).
                    error(string.format("%s is not a valid member of %s", tostring(k), cls), 2)
                end
            end
            rawset(t, k, v)
        end,
    })
    table.insert(created, o)
    return o
end

SIGNALS = {}
RENDER_STEPS = {}
-- Вызвать все обработчики сигнала (в Roblox их может быть несколько).
function fireAll(owner, kind, ...)
    local list = FIRE[owner] and FIRE[owner][kind]
    if type(list) ~= "table" then return end
    for _, fn in ipairs(list) do pcall(fn, ...) end
end
RAW_FIRE = true
for _, n in ipairs({"MouseEnter", "MouseLeave", "InputBegan", "InputEnded", "InputChanged",
        "Activated", "MouseButton1Click", "MouseButton1Down", "MouseButton1Up", "Focused", "FocusLost",
        "Changed", "Touched", "TouchEnded", "ChildAdded", "ChildRemoved", "DescendantAdded",
        "Destroying", "AncestryChanged", "SelectionChanged", "TextChanged", "CanvasPosition", "Deactivated",
        "PlayerAdded", "PlayerRemoving", "PlayerConnecting", "CharacterAdded", "CharacterRemoving",
        "RenderStepped", "Heartbeat", "Stepped", "PreRender", "PostSimulation", "PreSimulation",
        "TouchStarted", "TouchMoved", "TouchEnded", "TouchTap", "InputBegan", "InputEnded", "InputChanged",
        "JumpRequest", "StateChanged", "Died", "HealthChanged", "FocusLost", "Focused", "MouseButton1Down",
        "WindowFocusReleased"}) do
    SIGNALS[n] = true
end

FIRE = {}   -- [Instance] = {EventName = fn}
function mkSignal(kind, owner)
    local s = { _kind = kind, _owner = owner }
    s.Connect = function(self, fn)
        if RAW_FIRE and owner ~= nil and kind ~= nil then
            -- Roblox хранит ВСЕ подключения к сигналу, а не последнее. Раньше здесь
            -- обработчик перезаписывался, и второй подписчик (например, общая точка
            -- сохранения на UIS.InputEnded) в эмуляторе просто не вызывался.
            FIRE[owner] = FIRE[owner] or {}
            local list = FIRE[owner][kind]
            if type(list) ~= "table" then list = {} FIRE[owner][kind] = list end
            table.insert(list, fn)
        end
        return { Disconnect = function() end }
    end
    s.Once = function(self, fn) return { Disconnect = function() end } end
    s.Wait = function(self) return nil end
    return s
end

-- ============================ сервисы ============================
local services = {}
local function service(name)
    if services[name] then return services[name] end
    local o = newInstance(name)
    o.Name = name
    services[name] = o
    return o
end

game = {
    ClassName = "DataModel",
    GetService = function(self, name) return service(name) end,
    FindService = function(self, name) return service(name) end,
    PlaceId = 1, JobId = "job", GameId = 1,
    IsLoaded = function() return true end,
    Workspace = service("Workspace"),
}
game = setmetatable(game, {__index = function(t, k) return service(k) end})

-- сервисы с заданными свойствами
local function svc(name)
    local s = service(name)
    return s
end
local __lp = newInstance("Player")
__lp.Name = "Tester"
__lp.UserId = 1
local __plrgui = newInstance("PlayerGui")
__plrgui.Name = "PlayerGui"
__plrgui.Parent = __lp
__lp.WaitForChild = function(self, name) if name == "PlayerGui" then return __plrgui end return newInstance(name) end
__lp.FindFirstChild = function(self, name) if name == "PlayerGui" then return __plrgui end return nil end
local __teamService = svc("Teams")
local __redTeam = newInstance("Team")
__redTeam.Name = "Red"
__redTeam.TeamColor = {Color = color(1, 0.2, 0.2)}
__redTeam.Parent = __teamService
__teamService.GetTeams = function(self) return {__redTeam} end
svc("Players").LocalPlayer = __lp
svc("Players").GetPlayers = function(self) return {} end
local __rs = svc("RunService")
__rs.RenderStepped = mkSignal("RenderStepped", __rs)
__rs.Heartbeat = mkSignal("Heartbeat", __rs)
__rs.Stepped = mkSignal("Stepped", __rs)
__rs.PreRender = mkSignal("PreRender", __rs)
svc("RunService").IsClient = function() return true end
svc("RunService").IsServer = function() return false end
svc("RunService").IsStudio = function() return false end
local __uis = svc("UserInputService")
__uis.TouchStarted = mkSignal("TouchStarted", __uis)
__uis.TouchMoved = mkSignal("TouchMoved", __uis)
__uis.InputChanged = mkSignal("InputChanged", __uis)
__uis.InputEnded = mkSignal("InputEnded", __uis)
__uis.InputBegan = mkSignal("InputBegan", __uis)
svc("UserInputService").TouchEnabled = true
svc("UserInputService").MouseEnabled = false
svc("UserInputService").KeyboardEnabled = false
svc("UserInputService").GetMouseLocation = function() return Vector2.new(0, 0) end
svc("Workspace").CurrentCamera = newInstance("Camera")
svc("Workspace").CurrentCamera.ViewportSize = Vector2.new(800, 600)
SCREEN = Vector2.new(800, 600) -- AbsoluteSize у GUI должен совпадать с ViewportSize, как в игре
svc("Lighting").ClockTime = 14
svc("Stats").Network = {ServerStatsItem = {["Data Ping"] = newInstance("StatsItem")}}

Instance = {new = function(cls, parent)
    local o = newInstance(cls)
    if parent then o.Parent = parent end
    return o
end}
Instance.new = Instance.new

-- ============================ типы ============================
function typeof(v)
    if type(v) == "table" then
        local cls = v.ClassName
        if cls == nil then return "table" end
        -- Значения (Color3, Vector2, CFrame…) тоже несут ClassName, но Instance'ами не являются:
        -- иначе typeof(Color3) в эмуляторе отвечал "Instance", и проверки вроде
        -- typeof(c) == "Color3" молча не срабатывали — то есть эмулятор врал.
        if cls == "Color3" or cls == "Vector2" or cls == "Vector3" or cls == "CFrame"
            or cls == "UDim" or cls == "UDim2" or cls == "ColorSequence" or cls == "NumberSequence"
            or cls == "TweenInfo" or cls == "Ray" or cls == "Rect" then
            return cls
        end
        return "Instance"
    end
    return type(v)
end

task = {
    wait = function(t) return t end,
    spawn = function(fn, ...) local ok, err = pcall(fn, ...) if not ok then print("[task.spawn error] " .. tostring(err)) end end,
    delay = function(t, fn) local ok, e = pcall(fn) if not ok then print("[task.delay error] " .. tostring(e)) end end,
    defer = function(fn) pcall(fn) end,
    cancel = function() end,
}
wait = function(t) return t end
spawn = function(fn) pcall(fn) end
U = function(a, b, c, d)
    return mk("UDim2", {X = {Scale = a or 0, Offset = b or 0}, Y = {Scale = c or 0, Offset = d or 0}})
end
S = function(a, b) return mk("UDim2", {X = {Scale = a or 0, Offset = 0}, Y = {Scale = b or 0, Offset = 0}}) end
O = function(a, b) return mk("UDim2", {X = {Scale = 0, Offset = a or 0}, Y = {Scale = 0, Offset = b or 0}}) end
V2 = function(a, b) return mk("Vector2", {X = a or 0, Y = b or 0}) end
-- drag: в игре это перетаскивание ползунка; здесь сохраняем колбэки, чтобы «двигать» их из теста
function drag(o, change, begin, finish)
    o.change, o.begin, o.finish = change, begin, finish
end
tick = function() return os.clock() end
time = function() return os.clock() end
-- Файлы исполнителя: лежат на диске в каталоге EMU_FS (по умолчанию /tmp/enkaisy_emulate_fs).
-- Иначе «сохранил → перезапустил» не проверить: память процесса умирает вместе с прогоном.
function writefile(path, data) return __py_fs_write(tostring(path), tostring(data)) end
function readfile(path)
    local v = __py_fs_read(tostring(path))
    if v == nil then error("file not found: " .. tostring(path), 2) end
    return v
end
function isfile(path) return __py_fs_read(tostring(path)) ~= nil end
function delfile(path) return __py_fs_delete(tostring(path)) end
function listfiles() return __py_fs_list() end
function makefolder() return true end
function getworkspace() return "" end
function getcustomasset(p) return tostring(p) end

print = function(...)
    local parts = {}
    local n = select("#", ...)
    for i = 1, n do
        local v = select(i, ...)
        parts[#parts + 1] = tostring(v)
    end
    __py_print(table.concat(parts, " "))
end
warn = function(...)
    local parts = { "[warn] " }
    local n = select("#", ...)
    for i = 1, n do parts[#parts + 1] = tostring(select(i, ...)) end
    __py_print(table.concat(parts, " "))
end
-- pcall/xpcall в Roblox-скрипте глушат ошибки: печатаем их, иначе баг не видно
local __pcall = pcall
-- Повторы одной и той же ошибки не печатаем подряд: в скрипте есть законные
-- «попробуй и откатись» места (палитра Custom, Image API), и без этого 40 строк
-- вывода забивались одинаковым `invalid hex`, скрывая настоящую ошибку.
__pcall_seen = {}
pcall = function(f, ...)
    local ok, err = __pcall(f, ...)
    if not ok then
        local key = tostring(err)
        if not __pcall_seen[key] then
            __pcall_seen[key] = 1
            __py_print("[pcall error] " .. key)
        else
            __pcall_seen[key] = __pcall_seen[key] + 1
        end
    end
    return ok, err
end
-- getfenv: скрипт может искать API в окружении executor. В Lua 5.5 такой
-- функции нет, и каждая такая попытка давала [pcall error] в общем выводе, за которым
-- не видно настоящих ошибок. Отдаём пустое окружение — как в ROBLOX без исполнителя.
getfenv = function() return {} end

-- ============================ Luau-расширения стандартной библиотеки ============================
-- В Luau у table есть find/clear/create, у math — clamp, у string — split. В Lua 5.5 их нет,
-- поэтому дописываем: иначе эмуляция падает на местах, которые в игре работают.
function table.find(t, v, from)
    if type(t) ~= "table" then return nil end
    local i = from or 1
    while t[i] ~= nil do
        if t[i] == v then return i end
        i = i + 1
    end
    return nil
end
function table.clear(t)
    for k in pairs(t) do t[k] = nil end
end
function table.create(n, v)
    local t = {}
    for i = 1, (n or 0) do t[i] = v end
    return t
end
function math.clamp(x, lo, hi)
    if x ~= x then return lo end
    if x < lo then return lo end
    if x > hi then return hi end
    return x
end
math.atan2 = math.atan2 or function(y, x) if x == 0 then return (y > 0 and math.pi or -math.pi) / 2 end return math.atan(y / x) end
math.sign = function(x) return x > 0 and 1 or (x < 0 and -1 or 0) end
function math.round(x) return math.floor(x + 0.5) end
bit32 = bit32 or { band = function(a,b) return a end, bor = function(a,b) return a end,
    bxor = function(a,b) return a end, lshift = function(a,n) return a end, rshift = function(a,n) return a end }

Random = { new = function()
    return { NextNumber = function(self, a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end,
             NextInteger = function(self, a, b) return math.random(a, b) end }
end }
Instance_ = Instance
"""


def lint(src):
    """Ищем использование НЕОБЪЯВЛЕННЫХ имён (в Luau это глобал = nil в рантайме)."""
    import re
    from lupa import LuaRuntime
    L = LuaRuntime()
    declared = set()
    pats = [r"\blocal\s+(?:function\s+)?([\w, ]+?)\s*[=(]", r"\bfor\s+([\w, ]+?)\s*(?:=|in)\b",
            r"function\s*[\w.:]*\s*\(([^)]*)\)", r"^\s*([A-Za-z_]\w*)\s*=[^=]"]
    for line in src.split("\n"):
        for pat in pats:
            for m in re.finditer(pat, line):
                for n in m.group(1).split(","):
                    n = n.split("=")[0].strip()
                    if re.match(r"^[A-Za-z_]\w*$", n):
                        declared.add(n)
    # локальные переменные цикла for i = ... и параметры уже покрыты
    used = {}
    for i, line in enumerate(src.split("\n"), 1):
        code = line.split("--")[0]
        for m in re.finditer(r"(?<![\w.:])([A-Za-z_]\w*)\s*=(?!=)", code):
            declared.add(m.group(1))
        for m in re.finditer(r"(?<![\w.:\"'])([A-Za-z_][A-Za-z0-9_]{2,})\b(?!\s*=[^=])", code):
            used.setdefault(m.group(1), []).append(i)
    builtin = set("game workspace script print warn tostring tonumber type pcall xpcall ipairs pairs next select error assert "
        "setmetatable getmetatable rawget rawset unpack table string math os task Enum Instance Vector2 Vector3 CFrame "
        "Color3 ColorSequence ColorSequenceKeypoint NumberSequence NumberSequenceKeypoint NumberRange UDim UDim2 TweenInfo "
        "Rect Ray Region3 Random Font FontFace tick time wait spawn delay require typeof bit32 utf8 coroutine debug "
        "loadstring getgenv getrenv writefile readfile isfile delfile listfiles makefolder identifyexecutor "
        "getcustomasset getsynasset request syn http firetouchinterest fireclickdetector Drawing cleardrawcache "
        "setclipboard gethui getconnections hookfunction getrawmetatable setreadonly checkcaller is_synapse_function "
        "getnilinstances getinstances getloadedmodules decompile getscriptbytecode getscripthash protectgui "
        "cloneref islclosure newcclosure getnamecallmethod hookmetamethod getcallingscript _G _VERSION self nil true false "
        "and or not if then else elseif end function local return for while do repeat until break in".split())
    unknown = {n: v for n, v in used.items() if n not in declared and n not in builtin}
    return unknown



import re as _reg


def _is_call(expr):
    """Выражение — это вызов функции целиком (Players:GetPlayers(), pairs(t))?"""
    m = _reg.match(r"^[A-Za-z_][\w.:]*\s*\(", expr)
    if not m:
        return False
    i, depth = expr.index("(", m.start()), 0
    for j in range(i, len(expr)):
        if expr[j] == "(":
            depth += 1
        elif expr[j] == ")":
            depth -= 1
            if depth == 0:
                return j == len(expr) - 1
    return False


INLINE_FOR = _reg.compile(r"^(?P<pre>[^\n]*?)(?P<kw>\bfor\s+[\w\s,]+?\s+in\s+)(?P<seq>[\w.:]+)(?P<do>\s+do\s+)(?P<body>[^\n]+?)(?P<end>\s+end\b)", _reg.M)


def split_inline_for(text):
    """`for k in t do f(k) end` в одну строку Luau понимает, а Lua 5.5 — нет (видит вызов таблицы).
    Разворачиваем в несколько строк, чтобы эмулятор не врал про ошибки интерфейса."""
    def repl(m):
        rest = m.group(0)[m.end():]
        return "%s%s%s%s\n    %s\nend%s" % (m.group("pre"), m.group("kw"), m.group("seq"), m.group("do"),
                                            m.group("body").strip(), rest)
    return INLINE_FOR.sub(repl, text)


GEN_FOR = _reg.compile(r"^(?P<pre>[^\n]*?)(?P<kw>\bfor\s+)(?P<vars>[\w\s,]+?)\s+in\s+(?P<expr>.+?)\s+do\b(?P<tail>.*)$", _reg.M)


def normalize_generic_for(text):
    """Luau понимает `for k in t do` как обход таблицы (generalized iteration), в том числе
    для литералов и выражений. Lua 5.5 так не умеет — оборачиваем правую часть в pairs()."""
    def repl(m):
        expr = m.group("expr").strip()
        # литерал-таблица: pairs({...}) — всегда безопасно
        if expr.startswith("{"):
            return "%s%s%s in pairs(%s) do%s" % (m.group("pre"), m.group("kw"), m.group("vars").strip(), expr, m.group("tail"))
        # настоящие итераторы не трогаем
        if _reg.match(r"^(pairs|ipairs|next|string\.gmatch|[\w.]+:?gmatch)\s*\(", expr):
            return m.group(0)
        # сложное выражение с вызовом внутри — оставляем как есть
        if _reg.search(r"[\w\)]\s*\(", expr) and not _is_call(expr):
            return m.group(0)
        return "%s%s%s in pairs(%s) do%s" % (m.group("pre"), m.group("kw"), m.group("vars").strip(), expr, m.group("tail"))

    return GEN_FOR.sub(repl, text)


def main():
    L = LuaRuntime(unpack_returned_tuples=True)
    g = L.globals()

    log = []

    def py_print(s):
        log.append(str(s))

    g.__py_print = py_print
    g.__py_json_encode = json_encode
    def py_json_decode(text):
        return py_to_lua_table(L, json_decode(text)) if json_decode(text) is not None else None
    g.__py_json_decode = py_json_decode
    g.__py_fs_write = fs_write
    g.__py_fs_read = fs_read
    g.__py_fs_delete = fs_delete
    g.__py_fs_list = fs_list
    L.execute(LUA_PRELUDE)

    src = open(SOURCE, encoding="utf-8").read()
    # груз работает как в Roblox: сначала компиляция, потом выполнение сверху вниз
    # Luau-операторы (+= и т.п.) и continue — единственное, чего нет в Lua 5.5,
    # поэтому для проверки переводим их в обычную запись; остальное парсится как есть.
    import re
    import re as _re
    norm = _re.sub(r"(\b[\w\.\[\]\(\)]+)\s*(\+|-|\*|/|%|\^|\.\.)=\s*",
                   lambda m: "%s = %s %s " % (m.group(1), m.group(1),
                                              ".." if m.group(2) == ".." else m.group(2)),
                   src)
    # Lua 5.5 считает переменную for-цикла константной, в Luau переприсваивание разрешено:
    # переименовываем такие переменные, чтобы проверять остальной файл, а не этот нюанс
    import re as _r2
    def _fix_loops(text):
        out = []
        for line in text.split("\n"):
            m = _r2.match(r"^(\s*)for\s+(\w+)\s+in\s+(.+)\s+do\s*$", line)
            if m:
                var = m.group(2)
                out.append(line)
                out.append("__LOOPVAR__" + var)
                continue
            out.append(line)
        return "\n".join(out)
    _lines2, _forvars = norm.split("\n"), []
    _fix = []
    for _l in _lines2:
        _m = _re.match(r"^(\s*)for\s+(\w+)\s+(in|=)\s", _l)
        if _m: _forvars.append(_m.group(2))
        if _forvars:
            _v = _forvars[-1]
            if re.search(r"(?<![\w.:])" + _v + r"\s*=(?!=)", _l) and not _m:
                _l = re.sub(r"(?<![\w.:])" + _v + r"\s*=(?!=)", _v + "_x =", _l)
        if re.match(r"^\s*end\b", _l) and _forvars:
            _forvars.pop()
        _fix.append(_l)
    norm = "\n".join(_fix)
    norm = split_inline_for(norm)
    norm = normalize_generic_for(norm)
    # ошибку startMain скрипт глушит через pcall + SendNotification: в эмуляции печатаем её прямо
    norm = norm.replace('local ok, e = pcall(startMain)', 'local ok, e = xpcall(startMain, debug.traceback) if not ok then print("STARTMAIN ERROR: " .. tostring(e)) else print("STARTMAIN OK") end')
    norm = norm.replace('local ok, e = pcall(GLB.selfTest)', 'local ok, e = pcall(GLB.selfTest)')
    import pathlib as _pl
    norm_path = _pl.Path("/tmp/rbx/norm.lua")
    norm_path.parent.mkdir(parents=True, exist_ok=True)
    norm_path.write_text(norm, encoding="utf-8")
    loader = L.eval("function(code) local f, e = load(code, 'Enkaisy') if f then return f end return nil, e end")
    res = loader(norm)
    if isinstance(res, tuple):
        fn, err = (res + (None,))[:2]
    else:
        fn, err = res, None
    # continuation-стиль из lupa: load вернул два значения
    if fn is None and err is None:
        fn, err = res, None
    if fn is None:
        print("COMPILE ERROR:", err)
        # ограничение Lua 5.5 на 200 локалей: Luau держит до 200 на функцию,
        # но у нас лимит исчерпан и на функциях, которые в Luau компилируются —
        # тогда сообщаем, сколько осталось до лимита, и продолжаем анализ
        if "too many local variables" in (err or ""):
            print("(Lua 5.5 лимит 200; в Luau лимит тот же, но часть наших локалей — "
                  "внутренние замыкания, поэтому проверим остальной файл отдельно)")
        return
    print("COMPILE OK")
    try:
        fn()
        print("RUN OK (скрипт дошёл до конца без ошибок)")
        print("KEY SCREEN REMOVED: проверяется прямой запуск меню")
        for line in log:
            print("  ", line)
        # 3) кадровый цикл: измерение кадров и локальные HUD/ESP обновления
        frames = L.eval("""
function(n)
    local steps = {}
    local function addHandlers(handler)
        if type(handler) == "function" then
            table.insert(steps, handler)
        elseif type(handler) == "table" then
            for _, fn in ipairs(handler) do
                if type(fn) == "function" then table.insert(steps, fn) end
            end
        end
    end
    for _, fn in pairs(RENDER_STEPS) do addHandlers(fn) end
    for _, evs in pairs(FIRE) do addHandlers(evs.RenderStepped) end
    if #steps == 0 then return -1 end
    local ok, err = pcall(function() for i = 1, n do for _, fn in ipairs(steps) do fn(1 / 60) end end end)
    if not ok then return err end
    return 0
end""")
        res = frames(3)
        print("кадровый цикл (всё выключено):", "OK" if res == 0 else res)
        # 4) включаем только оставшиеся поддерживаемые компоненты и гоняем цикл
        on_all = L.eval("""
function()
    return pcall(function()
        local A = AIMCFG
        A.Enabled, A.TargetLock, A.Multipoint = true, true, true
        A.Hitbox, A.HitboxShow, A.HeadHitbox, A.ShowFOV, A.DebugHUD = true, true, true, true, true
        local C2 = CFG
        C2.On, C2.ShowBox, C2.ShowName, C2.ShowDist, C2.ShowHealth = true, true, true, true, true
        C2.TeamColors = true
        if updAll then updAll() end
        if paintQuick then paintQuick(true) end
    end)
end""")
        ok_all, err_all = (on_all + (None,))[:2] if isinstance(on_all, tuple) else (on_all, None)
        if not ok_all:
            print("ОШИБКА включения функций:", err_all)
        res2 = frames(30)
        print("кадровый цикл (всё включено):", "OK" if res2 == 0 else res2)

        # 6) Appearance: каждый ползунок прогоняем его же колбэком (как палец по полосе)
        #    и проверяем, что значение реально куда-то применилось, а не потерялось.
        appear = L.eval("""
function()
    local out, bad = {}, {}
    local function findTab(name)
        for _, o in ipairs(CREATED) do
            if o.Name == name and FIRE[o] and FIRE[o].Activated then return o end
        end
    end
    local tab = findTab("Appearance")
    if tab then pcall(fireAll, tab, "Activated") end
    -- меню должно быть открыто: applyLook применяет прозрачность окна только в открытом состоянии
    local op = nil
    for _, o in ipairs(CREATED) do if o.Name == "OpenMenu" then op = o end end
    if op and FIRE[op] and FIRE[op].InputBegan and FIRE[op].InputEnded then
        local touch = {UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin,
            Position = {X = 10, Y = 10, Magnitude = 0}}
        pcall(fireAll, op, "InputBegan", touch)
        touch.UserInputState = Enum.UserInputState.End
        pcall(fireAll, op, "InputEnded", touch)
    end
    for owner, evs in pairs(FIRE) do
        if evs.Activated and owner.Name == "Appearance" then fireAll(owner, "Activated") end
    end
    local function slider(label)
        for _, o in ipairs(CREATED) do
            if o.Name == "SliderHit" and FIRE[o] and FIRE[o].InputBegan then
                local l, p, d = nil, o.Parent, 0
                while p and d < 3 and not l do
                    for _, c in ipairs(p.children or {}) do
                        if c.Text and c.Text ~= "" and c ~= o then l = tostring(c.Text) break end
                    end
                    p, d = p.Parent, d + 1
                end
                if l == label then return o end
            end
        end
    end
    local function check(label, read)
        local o = slider(label)
        if not o then table.insert(bad, label .. ": ползунок не найден") return end
        local function set(x)
            local abs, size = o.AbsolutePosition, o.AbsoluteSize
            local touch = {UserInputType = Enum.UserInputType.Touch,
                Position = {X = abs.X + size.X * x, Y = abs.Y + size.Y * 0.5}}
            local ok, e = pcall(fireAll, o, "InputBegan", touch)
            if not ok then table.insert(bad, label .. ": " .. tostring(e)) end
        end
        set(0); local lo = read()
        set(1); local hi = read()
        if lo == nil or hi == nil then table.insert(bad, label .. ": значение не читается")
        elseif lo == hi then table.insert(bad, label .. ": не влияет (" .. tostring(lo) .. ")")
        else table.insert(out, label .. " " .. tostring(lo) .. " -> " .. tostring(hi)) end
    end
    -- окно ищем по имени, а не по ссылке из скрипта: эмулятор не должен требовать правок в нём
    local panel
    for _, o in ipairs(CREATED) do if o.Name == "MainWindow" then panel = o end end
    local function childOf(name, cls)
        for _, c in ipairs(panel and panel.children or {}) do
            if (name == nil or c.Name == name) and (not cls or c.ClassName == cls) then return c end
        end
    end
    local panelScale = childOf("MainScale", "UIScale") or childOf(nil, "UIScale")
    local bgImg = childOf("BgImage", "ImageLabel")
    local floatScale
    for o, _ in pairs(DRAGCB or {}) do end
    check("Menu Scale (zoom)", function() return panelScale and panelScale.Scale end)
    check("Menu Transparency", function() return panel and panel.GroupTransparency end)
    check("Background Transparency", function() return panel and panel.BackgroundTransparency end)
    check("Image Transparency", function() return bgImg and bgImg.ImageTransparency end)
    if #bad > 0 then
        local dbg = {}
        for _, c in ipairs(panel and panel.children or {}) do table.insert(dbg, tostring(c.Name)) end
        table.insert(bad, "дети окна: " .. table.concat(dbg, ","))
        return false, table.concat(bad, " // ")
    end
    return true, table.concat(out, " // ")
end""")
        ok_app, app_info = appear()
        print("Appearance-ползунки:", "OK" if ok_app else "ОШИБКА")
        if not ok_app:
            print("  ", app_info)
        else:
            print("  ", app_info)
        # 5) прокликиваем интерфейс: все кнопки, все ползунки, все поля ввода
        stress = L.eval("""
function()
    local bad, n = {}, 0
    local seen = {}
    local all = CREATED
    if type(all) ~= "table" then return 0, "created недоступен" end
    for _, o in ipairs(all) do
        if o.change and not seen[o] then
            seen[o] = true
            for _, v in ipairs({0, 0.25, 0.5, 0.75, 1}) do
                n = n + 1
                local ok, e = pcall(o.change, v, v)
                if not ok then table.insert(bad, (o.Name or "?") .. " slider: " .. tostring(e)) end
                if o.finish then pcall(o.finish) end
            end
        end
    end
    for owner, evs in pairs(FIRE) do
        for kind, fns in pairs(evs) do
            -- на один сигнал теперь может быть несколько обработчиков (как в Roblox)
            if (kind == "Activated" or kind == "MouseButton1Click") and owner.Text ~= "Check coordinates" then
                -- Requires a real render/layout pass; the headless mock has no GUI renderer.
                for _, fn in ipairs(type(fns) == "table" and fns or {fns}) do
                    n = n + 1
                    local ok, e = pcall(fn)
                    if not ok then table.insert(bad, (owner.Name or "?") .. " click: " .. tostring(e)) end
                end
            end
        end
    end
    return n, table.concat(bad, " // ")
end""")
        if os.environ.get("EMU_NO_STRESS"):
            # Стресс-тест жмёт «Полный сброс» и «Выгрузить», то есть перезаписывает
            # сохранённые настройки. Для проверки «сохранил → перезапустил» его выключают.
            print("нажатий/сдвигов: пропущены (EMU_NO_STRESS)")
            cnt, errs = 0, ""
        else:
            cnt, errs = stress()
            print("нажатий/сдвигов:", cnt)
        if errs and errs != "":
            print("ОШИБКИ ИНТЕРФЕЙСА:")
            print(errs)
        else:
            print("интерфейс: OK")
        # 7) кадры после кликов: если самих кадровых обработчиков не осталось (стресс-тест
        #    прожал «Выгрузить» во всех диалогах), это не ошибка — но тогда нечего проверять.
        alive = L.eval("""
function()
    local ns, nf = 0, 0
    for _, fn in pairs(RENDER_STEPS) do ns = ns + 1 end
    for _, evs in pairs(FIRE) do if evs.RenderStepped then nf = nf + 1 end end
    if ns + nf == 0 then return "0" end
    return "1"
end""")()
        if alive in (0, "0", None):
            print("кадровый цикл после кликов: пропущен (стресс-тест нажал «Выгрузить» — кадры сняты)")
        else:
            res3 = frames(20)
            print("кадровый цикл после кликов:", "OK" if res3 == 0 else "ОШИБКА: " + str(res3))
    except BaseException as e:  # noqa: BLE001
        print("RUNTIME ERROR:", str(e)[:2000])
        traceback.print_exc()
    print("--- printed output ---")
    for line in log[:60]:
        print("  ", line)
    if len(log) > 60:
        print("   ... ещё %d строк" % (len(log) - 60))
    try:
        seen = L.eval("(function() local out = {} for k, v in pairs(__pcall_seen) do "
                      "if v > 1 then out[#out + 1] = v .. 'x: ' .. k end end "
                      "return table.concat(out, ' ; ') end)()")
    except Exception:  # noqa: BLE001
        seen = ""
    if seen:
        print("--- повторяющиеся перехваченные ошибки ---")
        print("  ", seen[:1500])


if __name__ == "__main__":
    main()
