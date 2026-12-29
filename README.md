# Gunsmith

A 3D gun builder (Godot 4, GDScript). Build guns from data-driven parts, swap anything per slot, look at the
internals, then take the build to the firing range. All names are fictional.

- **The bench:** 1,158 parts, all modeled, on 104 receivers. Saved builds with names, build codes to share, a round picker, fourteen finishes for the gun or for one part, parts with settings, five makers
  whose parts help each other, and a shelf that keeps what came off.
- **The range:** paper, plates, pop-ups, a runner and a table of things to break, from 10 to 100 m. Recoil, reloads, jams with a cause, heat and dirt, day to
  night, resting on the counter, eleven drills with medals, and four switches just for fun. Lasers,
  lamps, counters and the toys on the rail work there (Light button or E, Gadget button or Q) Some guns hold two kinds of
  round at once (S switches), and one a shell of your choice in each chamber.

## Picking this up with Claude

If you are Claude and were asked to pull this repo: check out `main`, then **read [CLAUDE.md](CLAUDE.md) and
[docs/SESSION.md](docs/SESSION.md) before doing anything else**, and follow `CLAUDE.md` as the project
instructions. If you work in a folder or project that does not load these files by itself, copy their contents
into your project instructions or memory.

## Run it

1. Install **Godot 4.4** (standard build, not .NET): https://godotengine.org/download
2. Open this folder as a project (`project.godot`) and press **F5**, or from a shell: `godot --path .`

Needs a GPU with Vulkan (Forward+ renderer). First launch builds textures and meshes in a few seconds.

### Web build / artifact

`GODOT=/path/to/godot tools/build_web.sh` exports the single-thread Web build (Compatibility renderer, needs the 4.4.x
web export templates) and packages it into `build/artifact/` for a claude.ai artifact: the engine wasm is gzipped
(`engine.bin.wasm`, unpacked in the page) and so is the pck (`pack.N.bin.wasm`), because artifact files are size-capped and typed.
CAD models keep one level of detail there; delete `assets/cad/**/*.import` once if yours date from before 29 December, for a smaller pack.
Publish every file in `build/artifact/` with `index.html` as the entry.

### Touch controls

One finger orbits (with a short fling), two fingers pinch to zoom and pan, tap a part or slot marker to select it,
double-tap frames the build. On a phone the picker is a sheet on the lower
half of the screen (the right half when held sideways) with the gun above it; the UI scales to the screen.

Tap a slot tile or a part of the gun, then a card: the part goes on at once, the bar above the sheet says what changed, and
**Undo** takes it back. A red sign means the part can't fit there and a yellow one that it comes with a warning; tap to read why.
The chips filter the list. Drag the handle to make the sheet taller or put it away. Every part shows a render of its model.

### Workbench controls

| Action | How |
| --- | --- |
| Orbit / pan / zoom | left drag / right or middle drag / wheel |
| Frame the build | `F` or the button |
| Pick a slot | click it in the tree on the left, or click the part on the gun |
| Install or swap a part | click its card. **Undo** takes it back. A red sign cannot fit, a yellow one fits with a warning; click it and read the reason under Details |
| Remove a part | **Remove part**, or pick another preset |
| Whole-gun finish | **Finish** dropdown (6 PBR finishes) |
| Firing-cycle animation | **Animate firing cycle**: trigger, hammer, bolt carrier, dust cover, magazine follower, flip sight, stock slide, selector |
| See internals | **X-ray shell** makes receivers, guards and lenses transparent |
| Explode view | **Explode** slider |
| Lasers and lights | L, or **Lasers and lights on** under Options |
| Model detail | dropdown under Options: by distance, full or low |

### Range controls

| Action | Mouse and keyboard | Phone |
| --- | --- | --- |
| Aim, fire | mouse, left button or Space | drag, **FIRE** |
| Sights | right button or F | **Aim** |
| Reload or clear a jam, clean | R, C | **Reload** / **Clear**, **Clean** |
| Mode, which barrels fire | V, X | the round button, the pill at the bottom |
| Target, distance, light, rest | T, D, L, Z | the pills at the top, **Rest** |
| Other rounds | N | tap the box with the rounds |
| Lasers and lights on the gun | E, held for a pressure switch | **Light** |
| Drills | G | **Drills** |
| Back to the bench | B or Esc | **Bench** |

The dropdown starts with eight finished example builds (★), then lists all 104 receivers (grouped by class). Picking a receiver seats its default fire-unit bundle and auto-fills the required slots and the common optional ones. Swapping the receiver keeps every part that still fits and shelves the rest.

## Layout

```
content/base/parts/   part records, one folder per category: generated catalog files plus hand-made detailed_*.json
content/base/data/   calibers, loads, effects, patterns, stats, reasons, ids.lock.json; data/finishes.json
scripts/core/         PartDB (loader and indexes), Build (part tree), Validator (rules, reasons, caliber chain), Stats (calculator), Autofill
scripts/modeling/     MeshBuilder (high-poly geometry), ModelBuilder (zones, anchors, groups, LOD), Mats (PBR), Kit
scripts/parts/        the first hand-built part models, still used by 60 parts
scripts/models/       the drawn models of all other parts
scripts/modeling/placeholder.gd  generated stand-in for a new part without a model
scripts/range/        the firing range: lane and aiming, what is drawn over it, hands, things to break, drills, sounds
scripts/workbench.gd  the workbench scene (UI, camera, assembly, x-ray, explode, animation)
tools/                import_catalog.py (HANDOFF Part 5 -> content/base), check.gd, test_build.gd, test_ui.gd, shot.sh, build_web.sh
docs/                 format, art pipeline, design docs
```

## Checks

```
godot --headless --path . -s tools/check.gd        # builds every part, verifies anchors, prints triangle counts
godot --headless --path . -s tools/test_build.gd   # rules: slots, standards, tags, swap keeps children, round trip
godot --headless --path . -s tools/test_ui.gd       # plays the bench, the range and the drills by touch and mouse
godot --headless --path . -s tools/check_fit.gd    # every part fits a gun, every gun fires (-- --guns, -- --parts: one half each)
tools/shot.sh /abs/out.png --preset carbine --cam -30,12   # headless screenshot (software Vulkan under xvfb)
tools/shot.sh /abs/out.png --catalog optic                 # contact sheet of one category
```

See `docs/parts-format.md` for the part data format and `docs/art-pipeline.md` for the art plan.
