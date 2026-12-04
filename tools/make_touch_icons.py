"""Genera los iconos de los controles táctiles (assets/sprites/ui/touch_*.png)
y el aviso de girar el dispositivo. Uso: python3 tools/make_touch_icons.py"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent.parent / "assets/sprites/ui"
SS = 4  # supermuestreo para bordes suaves
FILL = (40, 18, 70, 165)
BORDER = (225, 200, 255, 235)
INK = (240, 228, 255, 255)
GOLD = (255, 214, 120, 255)


def base(size):
    s = size * SS
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    w = 5 * SS
    d.ellipse((w, w, s - w, s - w), fill=FILL, outline=BORDER, width=w)
    return im, d, s


def save(im, size, name):
    im.resize((size, size), Image.LANCZOS).save(OUT / name)


def arrow(d, tip, direction, length, width, head, color):
    """Flecha recta. direction: (dx, dy) unitario."""
    tx, ty = tip
    dx, dy = direction
    px, py = -dy, dx
    bx, by = tx - dx * head, ty - dy * head
    d.polygon([(tx, ty), (bx + px * head * 0.8, by + py * head * 0.8), (bx - px * head * 0.8, by - py * head * 0.8)], fill=color)
    ex, ey = tx - dx * length, ty - dy * length
    d.line([(bx, by), (ex, ey)], fill=color, width=width)


def move_icon(name, direction):
    im, d, s = base(128)
    c = s / 2
    k = 1 if direction > 0 else -1
    pts = [(c + k * 26 * SS, c), (c - k * 14 * SS, c - 26 * SS), (c - k * 14 * SS, c + 26 * SS)]
    d.polygon(pts, fill=INK)
    save(im, 128, name)


def jump_icon():
    im, d, s = base(128)
    u = SS
    # suelo
    d.line([(34 * u, 92 * u), (94 * u, 92 * u)], fill=INK, width=6 * u)
    # figura en el aire sobre el suelo y flecha hacia arriba
    d.ellipse((58 * u, 56 * u, 70 * u, 68 * u), fill=INK)
    d.rounded_rectangle((57 * u, 68 * u, 71 * u, 84 * u), radius=4 * u, fill=INK)
    arrow(d, (64 * u, 20 * u), (0, -1), 30 * u, 8 * u, 18 * u, GOLD)
    save(im, 128, "touch_jump.png")


def flip_icon():
    im, d, s = base(128)
    u = SS
    # techo y suelo
    d.line([(34 * u, 30 * u), (94 * u, 30 * u)], fill=INK, width=6 * u)
    d.line([(34 * u, 98 * u), (94 * u, 98 * u)], fill=INK, width=6 * u)
    # figura de pie (abajo) y su "reflejo" cabeza abajo (arriba)
    d.ellipse((38 * u, 68 * u, 48 * u, 78 * u), fill=INK)
    d.rounded_rectangle((37 * u, 78 * u, 49 * u, 95 * u), radius=3 * u, fill=INK)
    d.ellipse((38 * u, 50 * u, 48 * u, 60 * u), outline=INK, width=2 * u)
    d.rounded_rectangle((37 * u, 33 * u, 49 * u, 50 * u), radius=3 * u, outline=INK, width=2 * u)
    # flecha doble vertical
    arrow(d, (78 * u, 36 * u), (0, -1), 0, 6 * u, 14 * u, GOLD)
    arrow(d, (78 * u, 92 * u), (0, 1), 0, 6 * u, 14 * u, GOLD)
    d.line([(78 * u, 48 * u), (78 * u, 80 * u)], fill=GOLD, width=6 * u)
    save(im, 128, "touch_flip.png")


def pause_icon():
    im, d, s = base(96)
    u = SS
    d.rounded_rectangle((32 * u, 28 * u, 42 * u, 68 * u), radius=2 * u, fill=INK)
    d.rounded_rectangle((54 * u, 28 * u, 64 * u, 68 * u), radius=2 * u, fill=INK)
    save(im, 96, "touch_pause.png")


def rotate_icon():
    size = 200
    u = SS
    s = size * u
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # teléfono en horizontal
    d.rounded_rectangle((30 * u, 62 * u, 170 * u, 138 * u), radius=12 * u, outline=INK, width=6 * u)
    d.ellipse((152 * u, 95 * u, 160 * u, 103 * u), fill=INK)
    # flecha curva de giro
    d.arc((40 * u, 10 * u, 160 * u, 190 * u), 200, 330, fill=GOLD, width=7 * u)
    arrow(d, (150 * u, 44 * u), (0.6, 0.8), 0, 7 * u, 18 * u, GOLD)
    im.resize((size, size), Image.LANCZOS).save(OUT / "rotate_device.png")

def pulse_icon():
    im, d, s = base(128)
    u = SS
    # figura en el centro y ondas concéntricas (pulso gravitatorio)
    d.ellipse((58 * u, 54 * u, 70 * u, 66 * u), fill=INK)
    d.rounded_rectangle((57 * u, 66 * u, 71 * u, 82 * u), radius=4 * u, fill=INK)
    for r in (26, 38):
        d.arc((64 * u - r * u, 68 * u - r * u, 64 * u + r * u, 68 * u + r * u), 200, 340, fill=GOLD, width=6 * u)
        d.arc((64 * u - r * u, 68 * u - r * u, 64 * u + r * u, 68 * u + r * u), 20, 160, fill=GOLD, width=6 * u)
    save(im, 128, "touch_pulse.png")


if __name__ == "__main__":
    move_icon("touch_left.png", -1)
    move_icon("touch_right.png", 1)
    jump_icon()
    flip_icon()
    pulse_icon()
    pause_icon()
    rotate_icon()
    print("Iconos generados en", OUT)
