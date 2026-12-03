#!/bin/bash
# Ejecuta el bot de pruebas. Uso: tests/run.sh [GODOT] all|N [-v]
G=${GODOT:-godot}
cd "$(dirname "$0")/.." && "$G" --headless --fixed-fps 60 -s res://tests/bot_runner.gd -- "$@" 2>&1 | grep -v "^$\|ObjectDB\|object.cpp\|Godot Engine"
