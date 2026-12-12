#!/usr/bin/env bash
# Render a screenshot of the workbench headlessly using software Vulkan (lavapipe) under Xvfb.
# Usage: GODOT=/path/to/godot tools/shot.sh /abs/out.png [workbench args, e.g. --preset carbine --cam -30,12,0.9 --hideui]
set -e
OUT="$1"; shift
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
export VK_ICD_FILENAMES="${VK_ICD_FILENAMES:-/opt/lavapipe/lvp_icd.json}"
timeout 240 xvfb-run -a -s "-screen 0 1600x900x24" "$GODOT" --path . --rendering-driver vulkan --resolution 1600x900 -- --shot "$OUT" "$@" 2>&1 | grep -v -E "ALSA|audio|dummy driver|^$|Godot Engine" || true
