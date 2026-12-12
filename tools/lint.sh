#!/usr/bin/env bash
# Parse-check all GDScript and run the headless content check.
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
timeout 120 "$GODOT" --headless --path . -s tools/check.gd 2>&1 | grep -v -E "ALSA|dummy|audio|^Godot Engine|^$"
