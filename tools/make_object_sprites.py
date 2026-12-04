#!/usr/bin/env python3
"""Genera los sprites propios de objetos (pixel art 18x18, estilo Kenney):
  assets/sprites/objects/mana_orb.png   orbe de maná morado
  assets/sprites/objects/glow.png       halo suave para objetos mágicos
  assets/sprites/objects/secret_coin.png moneda secreta
  assets/sprites/objects/heavy_box.png   caja de plomo (16x16)
  assets/sprites/objects/light_box.png   caja ligera / globo (16x16)
  assets/sprites/objects/fragile.png     bloque frágil (18x18)
Uso: python3 tools/make_object_sprites.py   (requiere Pillow)
"""
import math
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "assets", "sprites", "objects")

OUTLINE = (62, 28, 86, 255)
DARK = (110, 46, 170, 255)
MID = (152, 76, 226, 255)
LIGHT = (196, 132, 255, 255)
SHINE = (246, 228, 255, 255)


def mana_orb():
    im = Image.new("RGBA", (18, 18), (0, 0, 0, 0))
    px = im.load()
    cx, cy, r = 8.5, 9.0, 6.2
    for y in range(18):
        for x in range(18):
            d = math.hypot(x + 0.5 - cx - 0.5, y + 0.5 - cy)
            if d <= r:
                # sombreado: luz desde arriba a la izquierda
                lx, ly = (x - (cx - 2.0)), (y - (cy - 2.5))
                l = math.hypot(lx, ly) / (r * 1.6)
                col = LIGHT if l < 0.45 else (MID if l < 0.8 else DARK)
                px[x, y] = col
            elif d <= r + 1.0:
                px[x, y] = OUTLINE
    # brillo
    for (x, y) in [(6, 5), (7, 5), (5, 6), (6, 6), (5, 7)]:
        px[x, y] = SHINE
    px[11, 12] = LIGHT
    # pequeña chispa arriba a la derecha
    for (x, y) in [(15, 2), (15, 4), (14, 3), (16, 3)]:
        px[x, y] = SHINE
    px[15, 3] = LIGHT
    im.save(os.path.join(OUT, "mana_orb.png"))


def glow():
    size = 48
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = im.load()
    c = (size - 1) / 2
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - c, y - c) / c
            if d < 1:
                a = int(255 * (1 - d) ** 2)
                px[x, y] = (255, 255, 255, a)
    im.save(os.path.join(OUT, "glow.png"))


def secret_coin():
    im = Image.new("RGBA", (18, 18), (0, 0, 0, 0))
    px = im.load()
    O, D, M, L, S = (111, 62, 67, 255), (214, 140, 22, 255), (244, 180, 27, 255), (254, 228, 129, 255), (255, 252, 230, 255)
    cx, cy, r = 9.0, 9.0, 6.5
    for y in range(18):
        for x in range(18):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if d <= r - 2.2:
                px[x, y] = M
            elif d <= r - 1.2:
                px[x, y] = D
            elif d <= r:
                px[x, y] = L if (x + y) < 17 else M
            elif d <= r + 1.0:
                px[x, y] = O
    # estrella central
    for (x, y) in [(9, 5), (8, 6), (9, 6), (6, 8), (7, 8), (8, 8), (9, 8), (10, 8), (11, 8), (12, 8),
                   (8, 7), (9, 7), (10, 7), (10, 6), (8, 9), (9, 9), (10, 9), (11, 9), (7, 9),
                   (8, 10), (10, 10), (7, 11), (11, 11), (9, 10)]:
        px[x - 0, y] = S if y < 9 else L
    im.save(os.path.join(OUT, "secret_coin.png"))

def box(name, fill, light, dark, outline, mark, mark_col):
    im = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    px = im.load()
    for y in range(16):
        for x in range(16):
            if x in (0, 15) or y in (0, 15):
                px[x, y] = outline
            elif x == 1 or y == 1:
                px[x, y] = light
            elif x == 14 or y == 14:
                px[x, y] = dark
            else:
                px[x, y] = fill
    for (x, y) in mark:
        px[x, y] = mark_col
    im.save(os.path.join(OUT, name))


def heavy_box():
    O, F, L, D = (34, 32, 48, 255), (92, 98, 118, 255), (140, 148, 168, 255), (58, 62, 80, 255)
    rivets = [(3, 3), (12, 3), (3, 12), (12, 12)]
    # pesa (trapecio) en el centro
    weight = [(x, y) for y in range(7, 12) for x in range(5 - (y - 7) // 2, 11 + (y - 7) // 2)]
    weight += [(7, 5), (8, 5), (6, 6), (9, 6)]
    box("heavy_box.png", F, L, D, O, rivets, (200, 206, 222, 255))
    im = Image.open(os.path.join(OUT, "heavy_box.png"))
    px = im.load()
    for (x, y) in weight:
        px[x, y] = (40, 40, 56, 255)
    for (x, y) in [(7, 9), (8, 9), (7, 10), (8, 10)]:
        px[x, y] = (150, 156, 176, 255)
    im.save(os.path.join(OUT, "heavy_box.png"))


def light_box():
    O, F, L, D = (70, 56, 110, 255), (214, 226, 255, 255), (250, 252, 255, 255), (160, 172, 220, 255)
    # flecha hacia arriba: cae hacia arriba
    arrow = [(7, 4), (8, 4), (6, 5), (7, 5), (8, 5), (9, 5), (5, 6), (6, 6), (9, 6), (10, 6)]
    arrow += [(7, y) for y in range(6, 12)] + [(8, y) for y in range(6, 12)]
    box("light_box.png", F, L, D, O, arrow, (120, 110, 210, 255))


def fragile():
    im = Image.new("RGBA", (18, 18), (0, 0, 0, 0))
    px = im.load()
    O, F, L, D, C = (78, 46, 40, 255), (186, 132, 96, 255), (222, 176, 132, 255), (140, 92, 70, 255), (92, 52, 44, 255)
    for y in range(18):
        for x in range(18):
            if x in (0, 17) or y in (0, 17):
                px[x, y] = O
            elif x == 1 or y == 1:
                px[x, y] = L
            elif x == 16 or y == 16:
                px[x, y] = D
            else:
                px[x, y] = F
    crack = [(4, 2), (5, 3), (5, 4), (6, 5), (7, 6), (7, 7), (8, 8), (9, 8), (10, 9), (11, 10), (11, 11), (12, 12),
             (13, 13), (13, 14), (14, 15), (7, 8), (6, 9), (5, 10), (4, 11), (3, 12), (11, 9), (12, 8), (13, 7), (14, 6), (15, 5)]
    for (x, y) in crack:
        px[x, y] = C
    im.save(os.path.join(OUT, "fragile.png"))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    mana_orb()
    glow()
    secret_coin()
    heavy_box()
    light_box()
    fragile()
    print("sprites generados en", os.path.relpath(OUT, ROOT))
