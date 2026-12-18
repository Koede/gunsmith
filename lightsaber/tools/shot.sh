#!/usr/bin/env bash
# Render a screenshot headlessly (software GL under Xvfb).
# Usage: GODOT=godot tools/shot.sh /abs/out.png [WxH] [workbench args, e.g. --blade double --cam 20,10]
set -e
OUT="$1"; shift
RES="${1:-1280x720}"; shift || true
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
W="${RES%x*}"; H="${RES#*x}"
timeout 180 xvfb-run -a -s "-screen 0 ${W}x${H}x24" "$GODOT" --path . --rendering-driver opengl3 --resolution "${W}x${H}" -- --shot "$OUT" "$@" 2>&1 | grep -v -E "ALSA|audio|dummy driver|^$|Godot Engine|leaked|cleanup" || true
