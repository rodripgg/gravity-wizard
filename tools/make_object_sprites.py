#!/usr/bin/env python3
"""Genera los sprites propios de objetos (pixel art 18x18, estilo Kenney):
  assets/sprites/objects/mana_orb.png   orbe de maná morado
  assets/sprites/objects/glow.png       halo suave para objetos mágicos
  assets/sprites/objects/secret_coin.png moneda secreta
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


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    mana_orb()
    glow()
    secret_coin()
    print("sprites generados en", os.path.relpath(OUT, ROOT))
