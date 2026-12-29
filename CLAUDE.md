# Gunsmith: project instructions

Read this and `docs/SESSION.md` before doing anything else in this repo.

## Goal

A fun, sandbox-style 3D gun simulator in **Godot 4** (GDScript). The player builds guns from a very large
number of parts, inspects them, and takes them to a firing range.

- High-poly, realistic PBR rendering, with every part visibly modeled.
- Full physics, and hold, reload and jam animations.
- Firearm behaviour is modeled at **game level only**. No real-world manufacturing, modification or conversion
  detail.
- All names are fictional: parts, makers and calibers.

## Design spec

`docs/design/HANDOFF.md` is the build spec (about 9,600 lines, so read it by section). Where it and another file in
`docs/design/` disagree, follow the handoff. The current workbench code predates it.

## Rules the game must keep

- Every part type on a gun can be swapped for any of its alternatives.
- The receiver sets the gun's class and which slots exist. Changing the receiver can turn a rifle into a pistol.
  Parts that still fit stay on; the rest are flagged to keep, replace or remove.
- The barrel is the final ammo gate. Upper receiver, bolt and magazine decide whether a round feeds and cycles.
- Parts may accept several calibers (for example one barrel that takes a pistol round and a shotgun shell).
- A gun may have several independent "fire units" (barrel, chamber, firing pin, feed).
- Extender parts add new connectors and change behaviour as parts are attached to them.
- Firing state (chamber, magazine, fouling, heat, wear) persists.
- Each part type has many distinct, hand-picked alternatives. Do not generate "variants" that only differ in size.
- Parts are data. They live in `content/base/parts/<category>/*.json`; see `docs/parts-format.md`. The catalog is
  generated from HANDOFF Part 5 by `tools/import_catalog.py` (ids are kept stable in `content/base/data/ids.lock.json`).
  Rerunning the importer overwrites the generated files, so extend the importer or `tools/catalog_fixes.py` instead of editing them. Hand-made parts
  with a model go in `detailed_<category>.json` next to them; the importer leaves those alone. After it, run
  `tools/assign_makers.py`; after changing a model `tools/bake_previews.gd`, after a range sound `tools/bake_range.gd`.

## How to work here

- Engine: the project declares Godot 4.4. It also runs on 4.7.2. It needs a Vulkan GPU (Forward+).
- Run: `godot --path .`
- Run all four checks before calling work done (the last takes about a minute; `-- --guns` and `-- --parts` are its two halves):

```
godot --headless --path . -s tools/check.gd -- --models
godot --headless --path . -s tools/test_build.gd
godot --headless --path . -s tools/test_ui.gd
godot --headless --path . -s tools/check_fit.gd
```

- Never rebuild a `Tree` from inside its own selection signal; defer it (`call_deferred`).
- Commit on a branch and open a pull request into `main`. No force pushes.

## Working with the owner

- Messages are short and often arrive in bursts. Read all of them as one steer, and act on the latest.
- Stay on topic and keep replies short.
- "Overhaul" means rework what exists in much more depth.
- Design docs hold game design only. Notes about the owner's computer or AI tools belong in `docs/SESSION.md`.
