#!/usr/bin/env python3
"""Generador de niveles para Gravity Wizard.

Convierte mapas ASCII (definidos en tools/levels.py) en escenas .tscn de Godot
con la misma estructura que Level01:

  LevelXX (Node2D, level_01.gd)
  ├─ TileMapLayer2   (fondo, escala 6)
  ├─ Interactables   (botones, palancas, puentes/compuertas, llaves, resortes, orbes, diamante)
  ├─ TileMapLayer    (plataformas)
  ├─ PlayerSpawn
  ├─ Objects         (cajas de gravedad)
  ├─ Hazards         (pinchos)
  ├─ Player
  └─ CameraBounds    (TopLeft / BottomRight)

Uso:  python3 tools/level_gen.py            (regenera todos los niveles de levels.py)
      python3 tools/level_gen.py 5 6        (sólo los niveles 5 y 6)

OJO: regenerar sobrescribe la escena; si editas un nivel en Godot, deja de
regenerarlo (quítalo de levels.py o no lo pases como argumento).

Leyenda del mapa (1 carácter = 1 tile de 18x18 px):
  #  terreno sólido            .  vacío
  P  jugador                   D  diamante (meta)
  ^  pinchos (se orientan solos según la pared/suelo/techo vecino)
  B  caja de gravedad          F  caja flotante (sin gravedad hasta recibir el hechizo)
  _  botón de presión (suelo o techo, se orienta solo)
  L  palanca (se activa con el hechizo)
  K  llave                     X  bloque con candado
  S  resorte (suelo o techo, se orienta solo)
  M  orbe de maná
  C  punto de control (suelo o techo, se orienta solo)
  $  moneda secreta (opcional, una por nivel)
  H  caja de plomo (no se empuja; al caer rompe bloques frágiles)
  U  caja ligera (cae hacia arriba, no aplasta, el pulso la lanza lejos)
  =  bloque frágil (lo rompe una caja de plomo al caerle encima)
  z  zona de gravedad (cada grupo conexo de "z" forma un rectángulo; invierte
     la gravedad del mago y de las cajas mientras están dentro)
  a-y  (minúsculas salvo z) celdas de un puente/compuerta/zona; su tipo se define en "groups":
       "show" = aparece al activarse (puente), "hide" = desaparece al activarse (compuerta),
       "zone_off" = zona de gravedad que se enciende al activarse,
       "zone_on" = zona de gravedad que se apaga al activarse
  Los botones y palancas se enlazan, en orden de lectura (fila a fila, de izquierda
  a derecha), con las cadenas de "links": p.ej. links=["a", "bc"].
"""
import base64
import os
import random
import struct
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = 18  # tamaño de tile en px

THEMES = {  # filas del atlas para la superficie (fina, gruesa)
    "grass": (0, 1),
    "sand": (2, 3),
    "snow": (4, 5),
}
DECOR = {  # tiles decorativos sin colisión (plantas, árboles, muñecos de nieve...)
    "grass": [(4, 6), (5, 6), (6, 6), (8, 6), (5, 6)],
    "sand": [(7, 6), (4, 6), (8, 6), (7, 6)],
    "snow": [(6, 6), (5, 7), (4, 7), (6, 6)],
}
BG_THEMES = {  # (columna inicial, ancho) en tilemapBG.png
    "snow": (0, 4),
    "sand": (4, 2),
    "grass": (6, 2),
}

EXT = [
    ("Script", "res://scripts/levels/level_01.gd", "uid://buam1t01vpsm6", "level"),
    ("TileSet", "res://assets/sprites/tiles/KennieTileMapBackground.tres", "uid://clm84mvai7xt3", "bgset"),
    ("TileSet", "res://assets/sprites/tiles/KennieTileMapPlatformer.tres", "uid://bcjmjyq4txmbn", "tiles"),
    ("PackedScene", "res://scenes/player/Player.tscn", "uid://c1st5f6s64oob", "player"),
    ("PackedScene", "res://scenes/objects/Spike.tscn", "uid://b0ru650bbum1k", "spike"),
    ("PackedScene", "res://scenes/objects/GravityBox.tscn", "uid://b6wfomgcyv100", "box"),
    ("PackedScene", "res://scenes/objects/Diamond.tscn", "uid://o65ipw740s2d", "diamond"),
    ("PackedScene", "res://scenes/objects/PresureButton.tscn", "uid://xvs5bw1morq2", "button"),
    ("Script", "res://scripts/objects/brigde.gd", "uid://b21acq4jk6qvc", "bridge"),
    ("PackedScene", "res://scenes/objects/Lever.tscn", None, "lever"),
    ("PackedScene", "res://scenes/objects/Key.tscn", None, "key"),
    ("PackedScene", "res://scenes/objects/LockBlock.tscn", None, "lock"),
    ("PackedScene", "res://scenes/objects/Spring.tscn", None, "spring"),
    ("PackedScene", "res://scenes/objects/ManaOrb.tscn", None, "orb"),
    ("PackedScene", "res://scenes/objects/Checkpoint.tscn", None, "checkpoint"),
    ("PackedScene", "res://scenes/objects/SecretCoin.tscn", None, "coin"),
    ("PackedScene", "res://scenes/objects/FragileBlock.tscn", None, "fragile"),
    ("PackedScene", "res://scenes/objects/GravityZone.tscn", None, "zone"),
]
OBJECT_CHARS = set("PD^BF_LKXSMC$HU=z")
PI = 3.1415927


def encode_cells(cells):
    data = bytearray(b"\x00\x00")
    for (x, y), (ax, ay) in sorted(cells.items(), key=lambda c: (c[0][1], c[0][0])):
        data += struct.pack("<hhHHHH", x, y, 0, ax, ay, 0)
    return base64.b64encode(bytes(data)).decode()


def v2(x, y):
    def f(n):
        return str(int(n)) if float(n).is_integer() else ("%.4f" % n).rstrip("0")
    return "Vector2(%s, %s)" % (f(x), f(y))


class Level:
    def __init__(self, num, d):
        self.num = num
        self.d = d
        rows = [r.rstrip("\n") for r in d["map"].strip("\n").split("\n")]
        self.w = max(len(r) for r in rows)
        self.rows = [r.ljust(self.w, ".") for r in rows]
        self.h = len(self.rows)
        self.groups = d.get("groups", {})

    def ch(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.rows[y][x]
        return "#"  # fuera del mapa cuenta como sólido

    def solid(self, x, y):
        return self.ch(x, y) == "#"

    def support(self, x, y):
        c = self.ch(x, y)
        return c == "#" or c == "X" or c == "=" or (c in self.groups and not self.groups[c].startswith("zone"))

    def zones(self):
        """Rectángulos (x, y, w, h) que envuelven cada grupo conexo de "z"."""
        seen, out = set(), []
        for y in range(self.h):
            for x in range(self.w):
                if self.ch(x, y) != "z" or (x, y) in seen:
                    continue
                stack, cells = [(x, y)], []
                seen.add((x, y))
                while stack:
                    cx, cy = stack.pop()
                    cells.append((cx, cy))
                    for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                        if 0 <= nx < self.w and 0 <= ny < self.h and (nx, ny) not in seen and self.ch(nx, ny) == "z":
                            seen.add((nx, ny))
                            stack.append((nx, ny))
                xs = [c[0] for c in cells]
                ys = [c[1] for c in cells]
                out.append((min(xs), min(ys), max(xs) - min(xs) + 1, max(ys) - min(ys) + 1))
        return out

    def orient(self, x, y):
        """Rotación para objetos que se apoyan en una superficie."""
        if self.support(x, y + 1):
            return 0.0
        if self.support(x, y - 1):
            return PI
        if self.support(x - 1, y):
            return PI / 2
        if self.support(x + 1, y):
            return -PI / 2
        return 0.0

    def terrain_cells(self):
        thin, thick = THEMES[self.d.get("theme", "grass")]
        cells = {}
        for y in range(self.h):
            for x in range(self.w):
                if not self.solid(x, y):
                    continue
                up, down = self.solid(x, y - 1), self.solid(x, y + 1)
                left, right = self.solid(x - 1, y), self.solid(x + 1, y)
                col = 2
                if not left and not right:
                    col = 0
                elif not left:
                    col = 1
                elif not right:
                    col = 3
                if not up:
                    row = thin if not down else thick
                else:
                    row = 6 if down else 7
                cells[(x, y)] = (col, row)
        return cells

    def decor_cells(self):
        """Decoración aleatoria (determinista) sobre el suelo, lejos de objetos."""
        rng = random.Random(self.num * 7919)
        options = DECOR[self.d.get("theme", "grass")]
        cells = {}
        for y in range(1, self.h):
            for x in range(1, self.w - 1):
                if not self.solid(x, y) or self.ch(x, y - 1) != ".":
                    continue
                if self.ch(x, y - 2) != "." or self.ch(x, y - 3) != ".":
                    continue
                around = [self.ch(x + dx, y - 1 + dy) for dx in (-2, -1, 0, 1, 2) for dy in (-1, 0)]
                if any(c not in ".#" for c in around):
                    continue
                if (x - 1, y - 1) in cells:
                    continue
                if rng.random() < 0.14:
                    cells[(x, y - 1)] = rng.choice(options)
        return cells

    def bg_cells(self):
        c0, cw = BG_THEMES[self.d.get("theme", "grass")]
        size = 24 * 6
        x0, x1 = -2, (self.w * T) // size + 2
        y0, y1 = -2, (self.h * T) // size + 2
        horizon = ((self.h * T) // 2) // size
        cells = {}
        for j in range(y0, y1 + 1):
            row = 0 if j < horizon else (1 if j == horizon else 2)
            for i in range(x0, x1 + 1):
                cells[(i, j)] = (c0 + (i % cw), row)
        return cells

    def build(self):
        d = self.d
        out = []
        subs = []
        ids = {e[3]: "%d_%s" % (i + 1, e[3]) for i, e in enumerate(EXT)}
        name = "Level%02d" % self.num
        center = lambda x, y: ((x + 0.5) * T, (y + 0.5) * T)

        nodes = []

        def node(text):
            nodes.append(text)

        node('[node name="%s" type="Node2D"]\nscript = ExtResource("%s")\nlevel_number = %d\nlevel_title = "%s"\n%s'
             % (name, ids["level"], self.num, d["title"], 'level_hint = "%s"\n' % d["hint"] if d.get("hint") else ""))
        node('[node name="TileMapLayer2" type="TileMapLayer" parent="."]\nscale = Vector2(6, 6)\n'
             'tile_map_data = PackedByteArray("%s")\ntile_set = ExtResource("%s")\n' % (encode_cells(self.bg_cells()), ids["bgset"]))
        node('[node name="Interactables" type="Node2D" parent="."]\n')

        # --- grupos de puente/compuerta
        group_cells = {}
        for y in range(self.h):
            for x in range(self.w):
                c = self.ch(x, y)
                if c in self.groups:
                    group_cells.setdefault(c, []).append((x, y))
        group_node = {}
        for g in sorted(group_cells):
            cs = group_cells[g]
            kind = self.groups[g]
            if kind.startswith("zone"):
                # Zona de gravedad conmutable: "zone_on" (encendida, se apaga al activarse)
                # o "zone_off" (apagada, se enciende al activarse).
                xs = [c[0] for c in cs]
                ys = [c[1] for c in cs]
                gx, gy = min(xs), min(ys)
                nname = "Zone" + g.upper()
                group_node[g] = nname
                node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\nsize = %s\n'
                     'starts_active = %s\ninverted = %s\n'
                     % (nname, ids["zone"], v2(gx * T, gy * T), v2((max(xs) - gx + 1) * T, (max(ys) - gy + 1) * T),
                        str(kind == "zone_on").lower(), str(kind == "zone_on").lower()))
                continue
            xs = [c[0] for c in cs]
            ys = [c[1] for c in cs]
            gx, gy = min(xs), min(ys)
            gw, gh = max(xs) - gx + 1, max(ys) - gy + 1
            vertical = gh > gw
            tiles = {}
            for (x, y) in cs:
                if vertical or gw == 1:
                    tiles[(x - gx, y - gy)] = (9, 0)
                else:
                    tiles[(x - gx, y - gy)] = (8 if x == gx else (10 if x == gx + gw - 1 else 9), 2)
            nname = ("Gate" if kind == "hide" else "Bridge") + g.upper()
            group_node[g] = nname
            sid = "RectangleShape2D_%s" % g
            # Los tiles de terreno tienen la superficie 2 px por debajo del borde del tile:
            # el puente horizontal se baja 2 px para quedar al ras del suelo (igual que en Level01).
            # En el techo (terreno al lado que acaba en esta fila) la superficie útil también
            # queda 2 px por dentro del tile: el puente se sube 2 px para no dejar un escalón.
            ceiling = self.solid(gx - 1, gy) and not self.solid(gx - 1, gy + 1)
            inset = 0 if (vertical or gw == 1) else (-2 if ceiling else 2)
            subs.append('[sub_resource type="RectangleShape2D" id="%s"]\nsize = %s\n' % (sid, v2(gw * T, gh * T)))
            starts_active = kind == "hide"
            node('[node name="%s" type="StaticBody2D" parent="Interactables"]\nposition = %s\nscript = ExtResource("%s")\n'
                 'starts_active = %s\ninverted = %s\nreveal_vertically = %s\n'
                 % (nname, v2(gx * T, gy * T + inset), ids["bridge"], str(starts_active).lower(),
                    str(kind == "hide").lower(), str(vertical).lower()))
            node('[node name="VisualPivot" type="Node2D" parent="Interactables/%s"]\n' % nname)
            node('[node name="TileMapLayer" type="TileMapLayer" parent="Interactables/%s/VisualPivot"]\n'
                 'tile_map_data = PackedByteArray("%s")\ntile_set = ExtResource("%s")\n' % (nname, encode_cells(tiles), ids["tiles"]))
            node('[node name="CollisionShape2D" type="CollisionShape2D" parent="Interactables/%s"]\nposition = %s\n'
                 'shape = SubResource("%s")\n%s' % (nname, v2(gw * T / 2, gh * T / 2), sid, "" if starts_active else "disabled = true\n"))

        # --- objetos
        links = list(d.get("links", []))
        lever_opts = list(d.get("lever_opts", []))
        counters = {}
        player_pos = None
        objects, hazards = [], []

        def uname(base):
            counters[base] = counters.get(base, 0) + 1
            return base if counters[base] == 1 else "%s%d" % (base, counters[base])

        def rot(r):
            return "" if r == 0 else "rotation = %s\n" % (("%.7f" % r).rstrip("0"))

        def paths(gs):
            return ", ".join('NodePath("../%s")' % group_node[g] for g in gs)

        for y in range(self.h):
            for x in range(self.w):
                c = self.ch(x, y)
                cx, cy = center(x, y)
                if c == "P":
                    player_pos = (cx, (y + 1) * T - 26)
                elif c == "D":
                    nxt = d.get("next", "res://scenes/levels/Level%02d.tscn" % (self.num + 1))
                    node('[node name="Diamond" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\nnext_level_path = "%s"\n'
                         % (ids["diamond"], v2(cx, cy), nxt))
                elif c == "^":
                    hazards.append('[node name="%s" parent="Hazards" instance=ExtResource("%s")]\nposition = %s\n%s'
                                   % (uname("Spike"), ids["spike"], v2(cx, cy), rot(self.orient(x, y))))
                elif c in "BFHU":
                    extra = {"F": "starts_floating = true\n", "H": "weight = 1\n", "U": "weight = 2\n"}.get(c, "")
                    objects.append('[node name="%s" parent="Objects" instance=ExtResource("%s")]\nposition = %s\n%s'
                                   % (uname("GravityBox"), ids["box"], v2(cx, cy + (-1 if c == "U" else 1)), extra))
                elif c == "=":
                    node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n'
                         % (uname("FragileBlock"), ids["fragile"], v2(cx, cy)))
                elif c == "z":
                    pass  # zonas: se crean abajo, por grupos conexos
                elif c in "_L":
                    gs = links.pop(0) if links else ""
                    if c == "_":
                        extra = ""
                        if len(gs) > 1:
                            extra = "extra_targets = Array[NodePath]([%s])\n" % paths(gs[1:])
                        node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n%s%s%s'
                             % (uname("PresureButton"), ids["button"], v2(cx, cy), rot(self.orient(x, y)),
                                'target_bridge = NodePath("../%s")\n' % group_node[gs[0]] if gs else "", extra))
                    else:
                        opts = lever_opts.pop(0) if lever_opts else {}
                        node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n%stargets = Array[NodePath]([%s])\n%s'
                             % (uname("Lever"), ids["lever"], v2(cx, cy), rot(self.orient(x, y)), paths(gs),
                                "one_shot = true\n" if opts.get("one_shot") else ""))
                elif c == "K":
                    node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n' % (uname("Key"), ids["key"], v2(cx, cy)))
                elif c == "X":
                    node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n' % (uname("LockBlock"), ids["lock"], v2(cx, cy)))
                elif c == "S":
                    node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n%s%s'
                         % (uname("Spring"), ids["spring"], v2(cx, cy), rot(self.orient(x, y)),
                            "launch_speed = %s\n" % d["spring_speed"] if "spring_speed" in d else ""))
                elif c == "C":
                    node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n%s%s'
                         % (uname("Checkpoint"), ids["checkpoint"], v2(cx, cy), rot(self.orient(x, y)),
                            "refill_mana = %s\n" % d["checkpoint_mana"] if "checkpoint_mana" in d else ""))
                elif c == "$":
                    node('[node name="SecretCoin" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n'
                         % (ids["coin"], v2(cx, cy)))
                elif c == "M":
                    node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\n%s'
                         % (uname("ManaOrb"), ids["orb"], v2(cx, cy), "mana_amount = %s\n" % d["orb_amount"] if "orb_amount" in d else ""))
                elif c not in ".#" and c not in self.groups:
                    raise ValueError("Nivel %d: carácter desconocido %r en (%d,%d)" % (self.num, c, x, y))
        for (zx, zy, zw, zh) in self.zones():
            node('[node name="%s" parent="Interactables" instance=ExtResource("%s")]\nposition = %s\nsize = %s\n'
                 % (uname("GravityZone"), ids["zone"], v2(zx * T, zy * T), v2(zw * T, zh * T)))
        if links:
            raise ValueError("Nivel %d: sobran links %r" % (self.num, links))
        if player_pos is None:
            raise ValueError("Nivel %d: falta P" % self.num)

        node('[node name="TileMapLayer" type="TileMapLayer" parent="."]\ntile_map_data = PackedByteArray("%s")\ntile_set = ExtResource("%s")\n'
             % (encode_cells({**self.decor_cells(), **self.terrain_cells()}), ids["tiles"]))
        node('[node name="PlayerSpawn" type="Marker2D" parent="."]\nposition = %s\n' % v2(*player_pos))
        node('[node name="Objects" type="Node2D" parent="."]\n')
        nodes.extend(objects)
        node('[node name="Hazards" type="Node2D" parent="."]\n')
        nodes.extend(hazards)
        mana = d.get("mana")
        node('[node name="Player" parent="." instance=ExtResource("%s")]\nposition = %s\ndeath_restart_delay = 2.0\n'
             'death_bounce_horizontal_force = 16.0\ndeath_bounce_vertical_force = 32.0\n%s'
             % (ids["player"], v2(*player_pos), "current_mana = %s.0\n" % mana if mana is not None else ""))
        node('[node name="CameraBounds" type="Node2D" parent="."]\n')
        node('[node name="TopLeft" type="Marker2D" parent="CameraBounds"]\nposition = Vector2(0, 0)\n')
        node('[node name="BottomRight" type="Marker2D" parent="CameraBounds"]\nposition = %s\n' % v2(self.w * T, self.h * T))

        header = "[gd_scene format=4]\n"
        exts = []
        for i, (typ, path, uid, key) in enumerate(EXT):
            u = ' uid="%s"' % uid if uid else ""
            exts.append('[ext_resource type="%s"%s path="%s" id="%s"]' % (typ, u, path, ids[key]))
        parts = [header, "\n".join(exts) + "\n"] + subs + nodes
        return "\n".join(parts)


def main(argv):
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    from levels import LEVELS
    wanted = {int(a) for a in argv} if argv else set(LEVELS)
    for num in sorted(LEVELS):
        if num not in wanted:
            continue
        lvl = Level(num, LEVELS[num])
        path = os.path.join(ROOT, "scenes", "levels", "Level%02d.tscn" % num)
        with open(path, "w") as f:
            f.write(lvl.build())
        print("generado", os.path.relpath(path, ROOT), "%dx%d" % (lvl.w, lvl.h))


if __name__ == "__main__":
    main(sys.argv[1:])
