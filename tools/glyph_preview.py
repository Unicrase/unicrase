#!/usr/bin/env python3
"""Превью папочных глифов Skin.glyphs — рисует их так же, как icon() в меню.

Ломаные path = отрезки толщиной 1.45/16 иконки, rings = окружности
(третье значение — диаметр) со штрихом 1.4/16 — пропорции один в один.
Второй лист (glyph_small.png) показывает каждый глиф в реальном размере
16 px, увеличенный nearest, — так он выглядит в меню.
"""
import math
import re
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
SRC = (ROOT / "Enkaisy_Combined_UI_v4_2.lua").read_text(encoding="utf-8")
BLOCK = SRC.split("Skin.glyphs = {", 1)[1].split("local function icon(", 1)[0]

FOLDERS = ["Main", "Targets", "Aim", "FOV", "Hitbox", "Color", "Players", "Servers", "Visual", "Appearance"]
SCALE = 18                      # 16 единичек сетки -> 288 px
CELL = 16 * SCALE
PAD = 18
LABEL = 26
BG = (17, 17, 19)               # Side серебряной темы
INK = (191, 195, 201)           # акцентный серый
LINE_W = round(1.45 * SCALE)    # 1.45/16 иконки
RING_W = round(1.4 * SCALE)


def glyph_of(name: str):
    line = next((l for l in BLOCK.splitlines() if l.strip().startswith(f"{name} = ")), None)
    if not line:
        raise SystemExit(f"глиф {name} не найден")
    paths, rings = [], []
    pm = re.search(r"paths = \{((?:\{[\d., ]+\}(?:, )?)+)\}", line)
    if pm:
        paths = [[float(n) for n in g.split(",")] for g in re.findall(r"\{([^}]+)\}", pm.group(1))]
    rm = re.search(r"rings = \{((?:\{[\d., ]+\}(?:, )?)+)\}", line)
    if rm:
        rings = [[float(n) for n in g.split(",")] for g in re.findall(r"\{([^}]+)\}", rm.group(1))]
    return paths, rings


def draw_glyph(d: ImageDraw.ImageDraw, ox: int, oy: int, paths, rings, scale=SCALE):
    lw = max(1, round(1.45 * scale))
    rw = max(1, round(1.4 * scale))
    for p in paths:
        pts = [(ox + p[i] * scale, oy + p[i + 1] * scale) for i in range(0, len(p), 2)]
        if len(pts) >= 2:
            d.line(pts, fill=INK, width=lw, joint="curve")
            r = lw // 2
            for x, y in (pts[0], pts[-1]):
                d.ellipse([x - r, y - r, x + r, y + r], fill=INK)
    for cx, cy, dia in rings:
        r = dia / 2 * scale
        x, y = ox + cx * scale, oy + cy * scale
        d.ellipse([x - r, y - r, x + r, y + r], outline=INK, width=rw)


def big_sheet():
    cols = 5
    rows = (len(FOLDERS) + cols - 1) // cols
    w = cols * (CELL + PAD) + PAD
    h = rows * (CELL + PAD + LABEL) + PAD
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)
    for i, name in enumerate(FOLDERS):
        col, row = i % cols, i // cols
        ox = PAD + col * (CELL + PAD)
        oy = PAD + row * (CELL + PAD + LABEL)
        paths, rings = glyph_of(name)
        draw_glyph(d, ox, oy, paths, rings)
        d.text((ox + CELL // 2, oy + CELL + 6), name, fill=(166, 170, 177), anchor="ma")
    out = ROOT / "tools" / "glyph_sheet.png"
    img.save(out)
    print(f"saved {out} ({w}x{h})")


def small_sheet():
    """Реальный размер 16 px, увеличенный nearest x8 — пиксельная правда."""
    ZOOM, cell, pad, label = 8, 16 * 8, 14, 22
    w = len(FOLDERS) * (cell + pad) + pad
    h = cell + pad * 2 + label
    img = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(img)
    for i, name in enumerate(FOLDERS):
        ox = pad + i * (cell + pad)
        tiny = Image.new("RGB", (16, 16), BG)
        dt = ImageDraw.Draw(tiny)
        paths, rings = glyph_of(name)
        draw_glyph(dt, 0, 0, paths, rings, scale=1)
        img.paste(tiny.resize((cell, cell), Image.NEAREST), (ox, pad))
        d.rectangle([ox - 1, pad - 1, ox + cell, pad + cell], outline=(48, 49, 53))
        d.text((ox + cell // 2, pad + cell + 4), name, fill=(166, 170, 177), anchor="ma")
    out = ROOT / "tools" / "glyph_small.png"
    img.save(out)
    print(f"saved {out} ({w}x{h})")


if __name__ == "__main__":
    big_sheet()
    small_sheet()
