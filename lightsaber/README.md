# Hilt Forge: energy blade workbench

A phone-friendly Godot 4.4 web app, sibling of the Gunsmith workbench. Build a glowing-blade hilt from swappable parts,
pick a blade type and a crystal, ignite it, swing it and clash it. All parts are procedural (revolved profiles plus a few
primitives) and all names are invented.

- Slots: blade (9 types), crystal (10 colours/behaviours + custom hue), emitter (6), grip (6), guard (6), switch (6), pommel (6),
  plus two finish sets (body and trim, 11 finishes) and glow, length, volume sliders.
- Controls: one finger orbits (with fling), two fingers pinch and pan, tap a part to jump to its tab and zoom to it, tap the blade
  to clash it, double-tap to re-frame. Mouse: drag, wheel, right-drag. Space ignites/retracts.
- Sound is synthesised at start (hum loop, ignite, retract, clash); the hum pitch follows swing speed.
- The last build is remembered in `user://hilt_forge.cfg` (browser storage on the web).

## Run and check

    godot --path lightsaber                       # needs a GPU (Compatibility renderer)
    GODOT=godot lightsaber/tools/shot.sh /tmp/a.png 1280x720 --blade double --crystal amethyst --cam 20,8
    GODOT=godot lightsaber/tools/build_web.sh     # web export + artifact packaging into lightsaber/build/artifact

Screenshot args after `--`: `--blade --crystal --emitter --grip --guard --switch --pommel --body --trim --tab --focus <slot> --cam yaw,pitch,dist --off --swing t`.

## Layout

- `scripts/lathe.gd` revolve and tube mesh builders
- `scripts/parts.gd` catalog, finishes, part builders, hilt assembly
- `scripts/blade.gd` blade rendering (additive glow layers, light, whip ripple, crackle)
- `scripts/sfx.gd` synthesised audio
- `scripts/workbench.gd` scene, UI, camera/touch input
