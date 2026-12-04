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
| Pulso gravitatorio (desde el nivel 21) | E / Shift / clic central | X / RB |
| Apuntar | Ratón | Stick derecho |
| Reiniciar nivel | R | LB |
| Pausa | Esc / P | Start |

**Táctil** (se activa solo al tocar la pantalla): flechas para moverse, botones de
*Saltar*, *Invertir gravedad* y *Pulso* (desde el nivel 21), y **tocar cualquier punto** lanza el hechizo hacia allí.
En móviles el juego pasa a pantalla completa al pulsar en la portada y pide girar
el dispositivo si está en vertical. Iconos: `tools/make_touch_icons.py`.

El juego tiene portada ("pulsa para empezar", adaptada a teclado, mando o táctil), menú principal (continuar, selector de niveles, opciones de
volumen, controles), menú de pausa, música, efectos de sonido y guarda el progreso
(`user://save.cfg`).

El maná (barra morada) **no se regenera**: el hechizo cuesta 15, la inversión propia 25
y el pulso 20.
Los orbes morados lo recargan y los puntos de control (banderas) lo rellenan. Si te
quedas sin maná, R reinicia desde el último punto de control; "Reiniciar" en la pausa,
desde el principio.

Cada nivel desde el 3 esconde una **moneda secreta** (icono bajo la barra de maná y en
el selector de niveles). Una caja que te cae encima te aplasta.

**Game feel**: polvo al correr y aterrizar, estiramiento al saltar/caer, partículas
moradas en hechizos e inversiones, temblor de cámara por "trauma" y pausa breve al
morir (`scripts/autoload/fx.gd`, autoload `FX`). Salto con *coyote time*, *buffer* y
altura variable. La cámara (`scripts/fx/game_camera.gd`) mira hacia delante y deja
margen extra en táctil para que los botones no tapen al mago. Los botones táctiles
se hunden al pulsarlos; *Saltar* está justo encima de *Invertir gravedad*.

## Niveles

| # | Nombre | Qué se aprende |
|---|---|---|
| 1 | Primeros pasos | Hechizo sobre cajas, botón y puente |
| 2 | Pasarelas flotantes | Cajas flotantes como plataformas |
| 3 | Mundo al revés | Invertir la gravedad propia |
| 4 | Caja al techo | Mandar una caja a un botón del techo |
| 5 | Palancas | Causa y efecto, orden y punto de vista |
| 6 | La llave | Rodeo por una cueva con regreso por otro sitio |
| 7 | Resortes | Arco vertical, aplastadoras con ritmo, salto de fe |
| 8 | Maná escaso | Elegir ruta según el maná; primer punto de control |
| 9 | Dos botones | Empujar cajas a ranuras |
| 10 | Caja por el techo | El mundo al revés como espejo |
| 11 | Pozo vertical | Subir "cayendo hacia arriba" en zigzag |
| 12 | Cadena de mecanismos | Palanca, llave, caja y botón encadenados |
| 13 | Vaivén | Una palanca pone un puente y quita otro (también en el techo) |
| 14 | Fortaleza | Dentro/fuera y dos plantas unidas por un pozo |
| 15 | La cima | Examen final: cuatro pisos hacia arriba |
| 16 | Zonas de gravedad | Zonas que invierten la gravedad mientras estás dentro |
| 17 | Reflejos | Invertirse dentro de una zona; cajas por zonas |
| 18 | Ascensores | Zonas abiertas por arriba como ascensores, con aplastadoras |
| 19 | Plomo | La caja de plomo: no se empuja y rompe bloques frágiles |
| 20 | Martillo de plomo | Romper el suelo con el plomo para abrir camino |
| 21 | Pulso gravitatorio | Nuevo poder: impulso contra la gravedad (también en el aire) |
| 22 | Ondas | Pulso para saltos largos y para lanzar cajas |
| 23 | Cajas ligeras | Cajas que caen hacia arriba; el pulso las lanza lejos |
| 24 | Ecos | Repaso de zonas, plomo, pulso y cajas ligeras |
| 25 | Bastión | Llave y dos plantas con todas las mecánicas nuevas |
| 26 | Interruptores | Zonas que se encienden y apagan con palancas y botones |
| 27 | Relevos | Zonas encadenadas; una palanca enciende una y apaga otra |
| 28 | Contrapeso | Plomo hacia el techo frágil y caja ligera cabeza abajo |
| 29 | Péndulo | Zonas sobre pinchos, maná exacto y salto + pulso al límite |
| 30 | Singularidad | Examen final: cinco retos seguidos con el maná justo |

Los niveles 16-30 añaden tres mecánicas y suben la dificultad poco a poco: del 26 en
adelante combinan puzles de varios pasos con maná exacto, pocos puntos de control y
saltos al límite.

### Principios de diseño

Los niveles 3-30 siguen *Run and Jump: The Meaning of the 2D
Platformer* (Peter McDonald). Cada nivel lleva una nota `design` en `tools/levels.py`.
- **Cinco pares espaciales**: arco horizontal/vertical, estrecho/abierto,
  dentro/fuera (rodeos con regreso anticipado), plano/profundo y cámara fija/en
  movimiento.
- **Enseñar → desarrollar → giro → prueba**, con respiros (puntos de control, tramos
  tranquilos) tras los picos de tensión.
- **Los coleccionables guían**: los orbes marcan la línea segura o pagan un rodeo.
- **"Cada juego son dos juegos"**: las monedas secretas siguen siempre la misma regla
  (están en el techo o tras un rodeo, sólo se ven mirando "al revés").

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
- **ManaOrb**: orbe morado que recarga `mana_amount` puntos de maná.
- **Checkpoint**: bandera; guarda posición, gravedad y maná (`refill_mana`).
- **SecretCoin**: moneda secreta del nivel (se guarda en `progress/secrets`).
- Una caja que cae sobre el jugador a más de `crush_speed` lo aplasta.
- **GravityZone**: zona morada que invierte la gravedad del mago y de las cajas mientras
  están dentro (si está abierta por arriba funciona como ascensor). Con `starts_active`
  e `inverted` las palancas y botones la encienden o la apagan; al apagarse, lo que
  tenía dentro recupera su gravedad.
- **GravityBox** `weight`: *Pesada* (plomo: no se empuja ni se lanza, al caer rompe los
  bloques frágiles) o *Ligera* (cae hacia arriba, no aplasta, el pulso la lanza lejos).
- **FragileBlock**: bloque que rompe una caja de plomo al caerle encima (rompe también
  los frágiles vecinos).
- **Pulso gravitatorio** (mago, desde el nivel 21, `Game.PULSE_LEVEL`): impulso contra
  su gravedad, también en el aire, que empuja las cajas cercanas en horizontal.
- **Spike**, **Diamond** (meta del nivel, con `next_level_path`).

Si el jugador sale de los límites de la cámara (`CameraBounds`), muere.

## Herramientas

- `tools/level_gen.py` + `tools/levels.py`: los niveles 3 a 30 están definidos como
  mapas ASCII y se convierten en escenas `.tscn` con la misma estructura que el
  nivel 1. La leyenda está al principio de `level_gen.py`.
  ```bash
  python3 tools/level_gen.py        # regenera los niveles 3-30
  python3 tools/level_gen.py 7      # regenera solo el nivel 7
  ```
  Ojo: regenerar sobrescribe la escena. Si editas un nivel desde Godot, no lo
  vuelvas a generar.
- `tools/make_object_sprites.py`: genera el orbe de maná, su brillo, la moneda secreta,
  las cajas de plomo y ligera y el bloque frágil.
- `tools/make_audio.py`: genera por síntesis los efectos (`assets/audio/sfx`) y las
  dos músicas en bucle (`assets/audio/music`). Requiere `numpy`.
- `tests/bot_runner.gd` + `tests/solutions.gd`: un bot simula las entradas del jugador
  y comprueba que cada nivel se puede completar.
  `secret` comprueba además la ruta de la moneda secreta. Comandos del bot (incluido
  `["pulse", dirección, segundos]`)
  documentados al principio de `tests/solutions.gd`.
  ```bash
  GODOT=/ruta/a/godot tests/run.sh all
  GODOT=/ruta/a/godot tests/run.sh secret all
  ```
- `tests/screenshot.gd`: captura de un nivel para revisar el encuadre
  (`godot -s res://tests/screenshot.gd -- 12 salida.png [touch] [x,y]`).

## Publicar en la web (Cloudflare Workers + GitHub)

`npm run build` (`tools/build-web.mjs`) descarga Godot 4.6 y las plantillas Web, y
exporta el juego a `build/web`. Como Workers no acepta archivos de más de 25 MiB,
`index.wasm` (~38 MB) se sube comprimido (`index.wasm.gz`, ~9 MB) y un script
inyectado en el HTML lo descomprime en el navegador. Sin hilos: no hacen falta
cabeceras COOP/COEP.

**Despliegue automático desde GitHub (Workers Builds)**
1. Cloudflare → *Workers & Pages* → *Create* → *Import a repository* y elige este repo.
2. Nombre del Worker: `gravity-wizard` (debe coincidir con `wrangler.jsonc`).
3. Build command: `npm run build` · Deploy command: `npx wrangler deploy`.
4. Rama de producción: la que quieras publicar (p. ej. `main`). Cada push la despliega.

**Manual**
```bash
npm install
npm run build        # en macOS/Windows: GODOT=/ruta/a/godot npm run build
npx wrangler deploy
```

**Reducir más el tamaño**: el 90 % es el motor (`index.wasm`). Compilando una
plantilla Web propia sin 3D ni módulos que no se usan (`scons platform=web
target=template_release threads=no disable_3d=yes optimize=size
module_text_server_adv_enabled=no module_text_server_fb_enabled=yes ...`) el wasm
baja aproximadamente a la mitad. Requiere Emscripten y configurarla como
*custom template* en el preset Web.

Gráficos: Kenney (Pixel Platformer).
