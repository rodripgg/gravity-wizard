# Gravity Wizard

Plataformas de puzles hecho en Godot 4.6 para una game jam. Eres un mago que puede
invertir la gravedad: la suya propia y la de las cajas que tiene alrededor.

## Controles

| Acción | Teclado / ratón | Mando |
|---|---|---|
| Moverse | A / D | Stick izquierdo |
| Saltar | Espacio | A |
| Hechizo de gravedad (sobre cajas y palancas) | Clic izquierdo | Gatillo derecho |
| Invertir tu propia gravedad | Clic derecho | Gatillo izquierdo |
| Apuntar | Ratón | Stick derecho |
| Reiniciar nivel | R | Select / Back |
| Volver al menú | Esc | — |

El maná **no se regenera**: el hechizo cuesta 15 y la inversión propia 25. Si te
quedas sin maná, reinicia con R.

## Niveles

| # | Nombre | Qué se aprende |
|---|---|---|
| 1 | Primeros pasos | Hechizo sobre cajas, botón y puente |
| 2 | Pasarelas flotantes | Cajas flotantes como plataformas |
| 3 | Mundo al revés | Invertir la gravedad propia |
| 4 | Caja al techo | Mandar una caja a un botón del techo |
| 5 | Palancas | Palancas que activan y desactivan mecanismos |
| 6 | La llave | Llaves y bloques con candado |
| 7 | Resortes | Resortes en el suelo y en el techo |
| 8 | Maná escaso | Gestionar el maná con orbes |
| 9 | Dos botones | Empujar cajas y combinar dos botones |
| 10 | Caja por el techo | Llevar una caja por el techo y bajarla |
| 11 | Pozo vertical | Subir "cayendo hacia arriba" |
| 12 | Cadena de mecanismos | Palanca, llave y caja con poco maná |
| 13 | Vaivén | Puentes alternos e inversión en pleno salto |
| 14 | Fortaleza | Dos pisos, caja, llave y orbes |
| 15 | La cima | Prueba final con todo lo anterior |

## Objetos (`scenes/objects`)

- **GravityBox**: caja que cae o sube según su gravedad. Con `starts_floating` queda
  quieta en el aire hasta recibir el hechizo.
- **PresureButton**: lo pulsan el jugador o una caja. Activa `target_bridge` y
  también los nodos de `extra_targets`.
- **Brigde**: puente o compuerta. `inverted = true` lo convierte en compuerta (se
  oculta al activarse) y `reveal_vertically` lo anima por filas.
- **Lever**: palanca. Cada impacto del hechizo alterna su estado y avisa a sus `targets`.
- **Key / LockBlock**: la llave abre los bloques con el mismo `lock_id`.
- **Spring**: resorte que lanza al jugador o a las cajas. Rótalo 180° para el techo.
- **ManaOrb**: recarga `mana_amount` puntos de maná.
- **Spike**, **Diamond** (meta del nivel, con `next_level_path`).

Si el jugador sale de los límites de la cámara (`CameraBounds`), muere.

## Herramientas

- `tools/level_gen.py` + `tools/levels.py`: los niveles 3 a 15 están definidos como
  mapas ASCII y se convierten en escenas `.tscn` con la misma estructura que el
  nivel 1. La leyenda está al principio de `level_gen.py`.
  ```bash
  python3 tools/level_gen.py        # regenera los niveles 3-15
  python3 tools/level_gen.py 7      # regenera solo el nivel 7
  ```
  Ojo: regenerar sobrescribe la escena. Si editas un nivel desde Godot, no lo
  vuelvas a generar.
- `tests/bot_runner.gd` + `tests/solutions.gd`: un bot simula las entradas del jugador
  y comprueba que cada nivel se puede completar.
  ```bash
  GODOT=/ruta/a/godot tests/run.sh all
  ```

## Publicar en la web (Cloudflare Workers)

El preset de exportación **Web** ya está en `export_presets.cfg`. No usa hilos, así
que no hacen falta cabeceras COOP/COEP.

Cloudflare Workers no acepta archivos de más de 25 MiB, y `index.wasm` pesa unos
38 MB. Por eso `tools/build_web.sh` lo sube comprimido (`index.wasm.gz`, unos 9 MB)
y un pequeño script inyectado en el HTML lo descomprime en el navegador.

**Despliegue manual**
```bash
python3 tools/fetch_web_templates.py                 # plantillas Web (o instálalas desde el editor)
GODOT=/ruta/a/godot tools/build_web.sh               # genera build/web
npx wrangler login                                   # solo la primera vez
npx wrangler deploy                                  # publica en https://gravity-wizard.<tu-subdominio>.workers.dev
```

**Despliegue automático**: `.github/workflows/deploy-web.yml` exporta y despliega
en cada push a `main`. Solo tienes que añadir en GitHub (Settings → Secrets and
variables → Actions) los secretos `CLOUDFLARE_API_TOKEN` (token con la plantilla
"Edit Cloudflare Workers") y `CLOUDFLARE_ACCOUNT_ID`.

Gráficos: Kenney (Pixel Platformer).
