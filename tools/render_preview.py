#!/usr/bin/env python3
"""Design-preview mock of the Enkaisy window (NOT a Roblox screenshot).

Roblox cannot run in this sandbox, so this renderer rebuilds the window from the
*actual* values parsed out of Enkaisy_Combined_UI_v4_2.lua: THEMES.Dark palette,
OUT stroke alphas, Skin geometry, folder glyphs, and real feature strings.
Used only to visually verify layout/colour decisions against the reference.

Usage: python3 tools/render_preview.py
  -> tools/preview_1_top.png, tools/preview_2_scrolled.png
"""
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
LUA = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")


def between(a, b):
    return LUA.split(a, 1)[1].split(b, 1)[0]


def hsv_to_rgb(h, s, v):
    i = int(h * 6) % 6
    f = h * 6 - int(h * 6)
    p, q, t = v * (1 - s), v * (1 - f * s), v * (1 - (1 - f) * s)
    r, g, b = [(v, t, p), (q, v, p), (p, v, t), (p, q, v), (t, p, v), (v, p, q)][i]
    return tuple(round(c * 255) for c in (r, g, b))


# ---------------------------------------------------------------- parse values
themes_blk = between("local THEMES = {", "local THEME_ORDER")
m = re.search(r"Dark = \{(.*?)\},\n", themes_blk, re.S)
PAL = {k: tuple(int(n) for n in v.split(","))
       for k, v in re.findall(r"(\w+) = \{([\d, ]+)\}", m.group(1))}
assert len(PAL) == 9, PAL

OUT = {k: float(v) for k, v in
       re.findall(r"(\w+) = ([\d.]+)", between("local OUT = {", "\n"))}

acc_m = re.search(r"Accent = \{h = ([\d.]+), s = ([\d.]+), v = ([\d.]+)\}", LUA)
ACC = hsv_to_rgb(*(float(g) for g in acc_m.groups()))
PAL["Acc"] = ACC  # default accent (metallic silver) for the mock


def linear(c):
    c /= 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


lum = 0.2126 * linear(ACC[0]) + 0.7152 * linear(ACC[1]) + 0.0722 * linear(ACC[2])
ACC_TX = PAL["Win"] if (lum + 0.05) / 0.05 >= 1.05 / (lum + 0.05) else (255, 255, 255)

SK = {k: float(v) for k, v in re.findall(
    r"(\w+) = ([\d.]+)", re.search(r"local Skin = \{(.*?)\}", LUA, re.S).group(1))}

HDR, RAIL, RAILB, TABH, TGAP = SK["Header"], SK["Rail"], SK["RailBase"], SK["Tab"], 2
GAP, INSET, ROW, RADIUS = SK["Gap"], SK["Inset"], SK["Row"], SK["Radius"]
W, H = 672, 448
SIDEBAR = RAIL * W + RAILB            # 172
PAGE_X = RAIL * W + RAILB + INSET     # 186
PAGE_W = (1 - RAIL) * W - RAILB - 26  # 474
CY = HDR + 40                         # 94
PAGE_BOTTOM = CY + (H - CY - 9)       # 439
HOLDER_TOP = HDR + 10
HOLDER_H = (H - HDR) - 93
HOLDER_BOTTOM = HOLDER_TOP + HOLDER_H  # 365

folders = re.findall(r'\{id = "(\w+)"(?:, title = "([^"]+)")?',
                     between("local folders = {", "local repaints"))
TITLES = [t or i for i, t in folders]
IDS = [i for i, _ in folders]

gblock = between("Skin.glyphs = {", "local function icon(")


def balanced(s, i):
    depth = 0
    while i < len(s):
        if s[i] == "{":
            depth += 1
        elif s[i] == "}":
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError("unbalanced")


GLYPHS = {}
for gid in IDS + ["Search"]:
    pos = gblock.find(gid + " = {")
    if pos < 0:
        continue
    start = gblock.find("{", pos)
    chunk = gblock[start:balanced(gblock, start)]
    g = {"paths": [], "rings": []}
    for key in ("paths", "rings"):
        kp = chunk.find(key + " = ")
        if kp < 0:
            continue
        ks = chunk.find("{", kp)
        ke = balanced(chunk, ks)
        for inner in re.findall(r"\{([^{}]+)\}", chunk[ks:ke]):
            g[key].append([float(n) for n in inner.split(",")])
    GLYPHS[gid] = g

# ---------------------------------------------------------------- drawing utils
K = 4  # supersample factor; final image is 2x logical


def px(v):
    return round(v * K)


def blend(base, alpha):
    """white stroke with opacity `alpha` over `base` -> RGB"""
    return tuple(round(c + (255 - c) * alpha) for c in base)


def stroke_t(token):
    return 1.0 - OUT[token]


FONT_DIR = Path("/usr/share/fonts/truetype/dejavu")


def font(size, bold=False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    return ImageFont.truetype(str(FONT_DIR / name), px(size))


class Canvas:
    def __init__(self):
        self.img = Image.new("RGB", (px(W), px(H)), (35, 35, 35))
        self.d = ImageDraw.Draw(self.img)

    # -- geometry (logical coordinates) ------------------------------------
    def rrect(self, x, y, w, h, r, fill=None, outline=None, width=1):
        self.d.rounded_rectangle([px(x), px(y), px(x + w), px(y + h)],
                                 radius=max(1, px(r)), fill=fill, outline=outline,
                                 width=max(1, px(width)))

    def rect(self, x, y, w, h, fill):
        self.d.rectangle([px(x), px(y), px(x + w), px(y + h)], fill=fill)

    def line(self, pts, fill, width=1):
        self.d.line([(px(x), px(y)) for x, y in pts], fill=fill,
                    width=max(1, px(width)), joint="curve")

    def circle(self, cx, cy, r, fill=None, outline=None, width=1):
        self.d.ellipse([px(cx - r), px(cy - r), px(cx + r), px(cy + r)],
                       fill=fill, outline=outline, width=max(1, px(width)))

    def text(self, s, x, y, f, fill, anchor="lt"):
        self.d.text((px(x), px(y)), s, font=f, fill=fill, anchor=anchor)

    def textlen(self, s, f):
        return self.d.textlength(s, font=f) / K

    def glyph(self, gid, cx, cy, size, color):
        g = GLYPHS.get(gid)
        if not g:
            return
        lw = 1.45 / 16 * size
        for p in g["paths"]:
            pts = [(cx - size / 2 + p[i] / 16 * size,
                    cy - size / 2 + p[i + 1] / 16 * size)
                   for i in range(0, len(p) - 1, 2)]
            if len(pts) >= 2:
                self.line(pts, color, lw)
        for r in g["rings"]:
            rr = r[2] / 16 * size / 2
            self.circle(cx - size / 2 + r[0] / 16 * size,
                        cy - size / 2 + r[1] / 16 * size,
                        rr, outline=color, width=lw)

    def paste(self, image, x, y):
        self.img.paste(image, (px(x), px(y)), image)


# ---------------------------------------------------------------- components
CROWN = Image.open(ROOT / "assets" / "unicrase-crown.png").convert("RGBA")


def draw_switch(cv, x, y, on):
    """36x20: ON = metallic silver track / dark graphite knob;
    OFF = dark graphite track / muted steel knob"""
    cv.rrect(x, y, 36, 20, 10, fill=PAL["Acc"] if on else PAL["Hi"])
    cv.rrect(x + (19 if on else 3), y + 3, 14, 14, 7,
             fill=ACC_TX if on else PAL["Mut"])


def card_base(cv, x, y, w, h):
    cv.rrect(x, y, w, h, RADIUS, fill=PAL["Card"],
             outline=blend(PAL["Card"], stroke_t("Idle")), width=1)


def toggle_row(cv, x, y, w, title, caption, on):
    card_base(cv, x, y, w, ROW)
    cv.text(title, x + INSET, y + 8, font(14, True), PAL["W"])
    if caption:
        cv.text(caption, x + INSET, y + 30, font(12), PAL["Mut"])
    draw_switch(cv, x + w - INSET - 36, y + ROW / 2 - 10, on)


def slider_row(cv, x, y, w, title, value, frac):
    card_base(cv, x, y, w, ROW)
    cv.text(title, x + INSET, y + 8, font(14, True), PAL["W"])
    cv.text(value, x + w - INSET, y + 17, font(13), PAL["W"], anchor="rm")
    tx, tw, ty = x + INSET, w - 2 * INSET, y + 40
    cv.rrect(tx, ty - 2, tw, 4, 2, fill=PAL["Hi"])
    cv.rrect(tx, ty - 2, tw * frac, 4, 2, fill=PAL["Acc"])
    cv.circle(tx + tw * frac, ty, 6, fill=PAL["W"])


def cycle_row(cv, x, y, w, title, value, active):
    card_base(cv, x, y, w, ROW)
    cv.text(title, x + INSET, y + 8, font(14, True), PAL["W"])
    f = font(12)
    label = f"{value}  \u203a"
    pw = cv.textlen(label, f) + 18
    px0 = x + w - INSET - pw
    cv.rrect(px0, y + 16, pw, 24, 6, fill=PAL["Sel"],
             outline=blend(PAL["Sel"], stroke_t("Soft")), width=1)
    cv.text(label, px0 + pw / 2, y + 28, f,
            PAL["W"] if active else PAL["Mut"], anchor="mm")


def section(cv, x, y, text):
    cv.text(text.upper(), x + 2, y + 17, font(10, True), PAL["Mut"], anchor="ls")


def seg_control(cv, x, y, w, labels, idx):
    cv.rrect(x, y, w, 40, 8, fill=PAL["Card"],
             outline=blend(PAL["Card"], stroke_t("Idle")), width=1)
    cv.rrect(x + idx * (w / 3) + 3, y + 3, w / 3 - 6, 34, 6, fill=PAL["Sel"],
             outline=blend(PAL["Sel"], stroke_t("Hover")), width=1)
    for i, lab in enumerate(labels):
        cv.text(lab, x + (i + 0.5) * (w / 3), y + 20, font(12, True),
                PAL["W"] if i == idx else PAL["Mut"], anchor="mm")


def draw_header(cv, esp_on, aim_on):
    cv.rrect(0, 0, W, HDR + 14, 14, fill=PAL["Side"])   # rounded top
    cv.rect(0, HDR, W, 14, PAL["Win"])                  # straight bottom
    cv.rect(0, HDR - 1, W, 1, PAL["Line"])
    crown = CROWN.resize((px(32), px(32)), Image.LANCZOS)
    cv.paste(crown, 12, 11)
    cv.text("Enkaisy", 54, 11, font(16, True), PAL["W"])
    cv.text("ESP + AIM", 54, 29, font(10), PAL["Mut"])

    def badge(x, bw, text, dot_on=None):
        cv.rrect(x, 17, bw, 21, 6,
                 fill=PAL["Sel"] if dot_on is not None else PAL["Card"])
        if dot_on is not None:
            cv.circle(x + 10.5, 27.5, 2.5, fill=PAL["W"] if dot_on else PAL["Mut"])
            cv.text(text, x + 11 + (bw - 11) / 2, 27.5, font(11), PAL["Mut"],
                    anchor="mm")
        else:
            cv.text(text, x + bw / 2, 27.5, font(11), PAL["Mut"], anchor="mm")

    badge(138, 46, "ESP", esp_on)
    badge(190, 46, "AIM", aim_on)
    badge(242, 78, "v4.2 \u00b7 Mobile")

    for i, kind in enumerate(("Min", "Max", "Close")):
        bx = W - 66 + i * 30
        hover = kind == "Close"          # hovered state shown for preview
        if hover:
            cv.rrect(bx, 10, 30, 34, 6,
                     outline=blend(PAL["Side"], stroke_t("Hover")), width=1)
        col = PAL["W"] if hover else PAL["Mut"]
        cx, cy = bx + 15, 27
        if kind == "Min":
            cv.line([(cx - 7, cy), (cx + 7, cy)], col, 1.4)
        elif kind == "Max":
            cv.rrect(cx - 7, cy - 7, 14, 14, 1.5, outline=col, width=1.4)
        else:
            cv.line([(cx - 6, cy - 6), (cx + 6, cy + 6)], col, 1.4)
            cv.line([(cx - 6, cy + 6), (cx + 6, cy - 6)], col, 1.4)


def draw_sidebar(cv, active_idx, scroll):
    cv.rect(0, HDR, SIDEBAR, H - HDR, PAL["Side"])
    cv.rect(SIDEBAR - 1, HDR, 1, H - HDR, PAL["Line"])
    for i, (gid, title) in enumerate(zip(IDS, TITLES)):
        ty = HOLDER_TOP + i * (TABH + TGAP) - scroll
        if ty + TABH < HOLDER_TOP or ty > HOLDER_BOTTOM:
            continue
        sel = i == active_idx
        tx, tw = 8, SIDEBAR - 15
        if sel:
            cv.rrect(tx, ty, tw, TABH, 8, fill=PAL["Sel"],
                     outline=blend(PAL["Sel"], stroke_t("Active")), width=1)
        cv.glyph(gid, tx + 19, ty + TABH / 2, 15, PAL["W"] if sel else PAL["Mut"])
        cv.text(title, tx + 39, ty + TABH / 2, font(13),
                ACC if sel else PAL["Mut"], anchor="lm")
        if gid == "Main":
            cv.circle(tx + tw - 8, ty + TABH / 2, 2, fill=PAL["W"])
    # tabs list is scrollable: clip everything below the holder down to the search field
    cv.rect(6, HOLDER_BOTTOM, 160, (H - 77) - HOLDER_BOTTOM, PAL["Side"])
    canvas_h = len(IDS) * (TABH + TGAP)
    if canvas_h > HOLDER_H:  # tabs scrollbar (2 px, muted silver)
        thumb_h = HOLDER_H * HOLDER_H / canvas_h
        thumb_y = HOLDER_TOP + (HOLDER_H - thumb_h) * scroll / (canvas_h - HOLDER_H)
        col = blend(PAL["Side"], (1 - 0.65) * 1.0)
        col = tuple(round(PAL["Mut"][c] * 0.35 + PAL["Side"][c] * 0.65) for c in range(3))
        cv.rrect(SIDEBAR - 6, thumb_y, 2, thumb_h, 1, fill=col)
    # search field
    sy = H - 77
    cv.rrect(10, sy, SIDEBAR - 20, 28, 7, fill=PAL["Input"],
             outline=blend(PAL["Input"], stroke_t("Idle")), width=1)
    cv.glyph("Search", 25, sy + 14, 13, PAL["Mut"])
    cv.text("Поиск", 41, sy + 14, font(12), PAL["Mut"], anchor="lm")
    # bottom divider, counter, stats
    cv.rect(10, H - 41, SIDEBAR - 20, 1, PAL["Line"])
    cv.text("Players: 3 \u2022 NPC: 7", 12, H - 30, font(11), PAL["Mut"], anchor="lm")
    cv.text("60 FPS", 12, H - 14, font(10), (226, 226, 230), anchor="lm")
    cv.text("45 ms", 12 + (SIDEBAR - 24) / 2, H - 14, font(10), (226, 226, 230),
            anchor="lm")


def draw_page_chrome(cv, title, thumb_frac, thumb_pos):
    gid = IDS[TITLES.index(title)] if title in TITLES else "Main"
    cv.glyph(gid, RAIL * W + RAILB + 24, HDR + 21, 18, PAL["W"])
    cv.text(title, RAIL * W + RAILB + 42, HDR + 9, font(18, True), PAL["W"])
    # page scrollbar (right edge of the page)
    top, h = CY, PAGE_BOTTOM - CY
    th = h * thumb_frac
    ty = top + (h - th) * thumb_pos
    col = tuple(round(PAL["Mut"][c] * 0.4 + PAL["Win"][c] * 0.6) for c in range(3))
    cv.rrect(PAGE_X + PAGE_W + 2, ty, 2, th, 1, fill=col)


# ---------------------------------------------------------------- screens
def base_canvas(active=0):
    cv = Canvas()
    draw_header(cv, esp_on=True, aim_on=False)
    draw_sidebar(cv, active_idx=active, scroll=0)
    return cv


def screen_top():
    cv = base_canvas()
    x, w, y = PAGE_X, PAGE_W, CY
    section(cv, x, y, "ESP"); y += 18 + GAP
    toggle_row(cv, x, y, w, "Enable ESP",
               "Включает подсветку игроков и NPC.", True); y += ROW + GAP
    section(cv, x, y, "Цели подсветки"); y += 18 + GAP
    seg_control(cv, x, y, w, ["Players", "NPC", "Both"], 0); y += 40 + GAP
    section(cv, x, y, "Отображение"); y += 18 + GAP
    toggle_row(cv, x, y, w, "Highlight", "Подсвечивает цели.", True); y += ROW + GAP
    toggle_row(cv, x, y, w, "Names", "Показывает имена целей.", False); y += ROW + GAP
    toggle_row(cv, x, y, w, "HP bar", "Показывает полосу здоровья.", True)
    cv.rect(PAGE_X, PAGE_BOTTOM, PAGE_W, H - PAGE_BOTTOM, PAL["Win"])  # page clip
    draw_page_chrome(cv, "ESP", 0.5, 0.0)
    return finish(cv)


def screen_scrolled():
    cv = base_canvas()
    x, w, y = PAGE_X, PAGE_W, CY
    section(cv, x, y, "Размер и прозрачность"); y += 18 + GAP
    slider_row(cv, x, y, w, "Text max distance", "∞", 1.0); y += ROW + GAP
    section(cv, x, y, "Форма и позиция"); y += 18 + GAP
    cycle_row(cv, x, y, w, "Box style", "Fill + outline", True); y += ROW + GAP
    cycle_row(cv, x, y, w, "Name position", "Above", True); y += ROW + GAP
    section(cv, x, y, "Фильтры"); y += 18 + GAP
    toggle_row(cv, x, y, w, "Visible only",
               "Показывает только цели, видимые из камеры (сквозь стены — нет).", False)
    y += ROW + GAP
    cycle_row(cv, x, y, w, "Friends", "Color", True)
    cv.rect(PAGE_X, PAGE_BOTTOM, PAGE_W, H - PAGE_BOTTOM, PAL["Win"])  # page clip
    draw_page_chrome(cv, "ESP", 0.5, 1.0)
    return finish(cv)


def finish(cv):
    mask = Image.new("L", cv.img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, px(W) - 1, px(H) - 1],
                                           radius=px(14), fill=255)
    out = Image.new("RGB", cv.img.size, (35, 35, 35))
    out.paste(cv.img, (0, 0), mask)
    d = ImageDraw.Draw(out)
    d.rounded_rectangle([0, 0, px(W) - 1, px(H) - 1], radius=px(14),
                        outline=blend(PAL["Win"], stroke_t("Window")), width=px(1))
    return out.resize((W * 2, H * 2), Image.LANCZOS)


def draw_btn(cv, x, y, w, h, text, primary=False, fs=13):
    if primary:
        cv.rrect(x, y, w, h, 8, fill=PAL["Acc"])
        cv.text(text, x + w / 2, y + h / 2, font(fs, True), ACC_TX, anchor="mm")
    else:
        cv.rrect(x, y, w, h, 8, fill=PAL["Input"],
                 outline=blend(PAL["Input"], stroke_t("Idle")), width=1)
        cv.text(text, x + w / 2, y + h / 2, font(fs), PAL["Mut"], anchor="mm")


def screen_servers():
    """Servers page: filter (players 1..16), sort, find-best, joined list rows."""
    cv = base_canvas(IDS.index("Servers"))
    x, w, y = PAGE_X, PAGE_W, CY
    section(cv, x, y, "Подбор сервера"); y += 18 + GAP
    slider_row(cv, x, y, w, "Players min", "5", (5 - 1) / 15); y += ROW + GAP
    slider_row(cv, x, y, w, "Players max", "5", (5 - 1) / 15); y += ROW + GAP
    cycle_row(cv, x, y, w, "Sort by", "Ping", True); y += ROW + GAP
    draw_btn(cv, x, y, w, 44, "Найти лучший сервер", primary=True); y += 44 + GAP
    section(cv, x, y, "Список серверов (1)"); y += 18 + GAP
    cv.text("Загружено 37 · под фильтр 1 · тап по строке — перейти.",
            x + INSET, y + 4, font(11), PAL["Mut"]); y += 20
    card_base(cv, x, y, w, 40)
    cv.text("5/16   ·   42 ms", x + INSET, y + 20, font(13), PAL["W"], anchor="lm")
    cv.text("Перейти ›", x + w - INSET, y + 20, font(11), PAL["Mut"], anchor="rm")
    cv.rect(PAGE_X, PAGE_BOTTOM, PAGE_W, H - PAGE_BOTTOM, PAL["Win"])  # page clip
    draw_page_chrome(cv, "Servers", 0.35, 0.0)
    return finish(cv)


def main():
    print("palette:", {k: "#%02X%02X%02X" % v for k, v in PAL.items()})
    print("OUT:", OUT)
    print("accent: #%02X%02X%02X" % ACC, "AccTx: #%02X%02X%02X" % ACC_TX)
    print("geometry: sidebar=%g pageX=%g pageW=%g CY=%g holderBottom=%g"
          % (SIDEBAR, PAGE_X, PAGE_W, CY, HOLDER_BOTTOM))
    p1 = ROOT / "tools" / "preview_1_top.png"
    p2 = ROOT / "tools" / "preview_2_scrolled.png"
    p3 = ROOT / "tools" / "preview_3_servers.png"
    screen_top().save(p1)
    screen_scrolled().save(p2)
    screen_servers().save(p3)
    print("wrote", p1.name, p2.name, "and", p3.name)


if __name__ == "__main__":
    main()
