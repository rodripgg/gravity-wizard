#!/bin/bash
# Exporta el juego para Web y lo deja listo para Cloudflare Workers en build/web.
# Uso: GODOT=/ruta/a/godot tools/build_web.sh
#
# Cloudflare Workers limita cada archivo a 25 MiB y index.wasm pesa ~38 MB,
# así que se sube comprimido (index.wasm.gz, ~9 MB). El script que se inyecta en
# el HTML (html/head_include en export_presets.cfg) lo descomprime en el navegador.
set -euo pipefail
G=${GODOT:-godot}
cd "$(dirname "$0")/.."
rm -rf build/web && mkdir -p build/web
"$G" --headless --import >/dev/null 2>&1 || true
"$G" --headless --export-release "Web" build/web/index.html
gzip -9 -c build/web/index.wasm > build/web/index.wasm.gz
rm build/web/index.wasm
ls -lh build/web
