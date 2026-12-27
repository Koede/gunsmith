# Part data format

Parts are **data**: `content/base/parts/<category>/<family>.json`, an array of records (at most 40 per file).
The authority is `docs/design/HANDOFF.md` (Part 2 glossary, Part 4 feature 01 and 02). This page is the short version.

```json
{
  "id": "brl_example_16", "uid": 1234, "name": "Example 16 Barrel", "category": "barrel",
  "fits":   { "type": "barrel", "standard": "shank_l", "also_fits": ["shank_m"], "roles": [] },
  "offers": [ { "id": "muzzle", "type": "muzzle", "standard": "pin_thread", "rule": "optional", "capacity": 1 } ],
  "tags": ["fam:inter"], "requires": [], "requires_any": [], "forbids": [],
  "ammo": { "accepts": ["cal_ridge"], "accepts_families": [], "length_mm": 0, "bore": 5.6 },
  "modifiers": [ { "stat": "velocity", "op": "add", "value": 40, "label": "Long barrel" } ],
  "mass": 0.9, "price": 120, "rarity": "common"
}
```

- `fits.type` must equal the slot's `type`; `fits.standard` (or `also_fits`) must match its `standard`.
- A slot with `capacity` n expands to keys `id#1..n`. Slot anchors in the model are `slot_<id>` or `slot_<id>_<pos>`.
- `requires`, `requires_any`, `forbids` take tags with a scope (`self`, `host`, `ancestors`, `children`, `subtree`,
  `fire_unit`, `build`). Refusals return a readable reason from `content/base/data/reasons.json`.
- The barrel is the final ammo gate: usable calibers in a fire unit are the barrel's, narrowed by the other parts in the
  chain. A narrowed or empty chain is flagged, not blocked.
- `modifiers` apply in the order set, add, mul_pct (summed, floor 0.10), clamp. Modifiers with `state` only count.
- Ids are `[a-z0-9_]` with a category prefix. Never reuse or renumber an id: `ids.lock.json` is append-only.
- Models: every part gets a generated placeholder (`scripts/modeling/placeholder.gd`) from its `fits.type` and slots.
  Real art replaces it later without touching the data.

Run `godot --headless --path . -s tools/check.gd -- --models` after any data change.

## Builds and presets

A build is a tree `{ id, finish, children: { anchor_id: node } }`, see `data/presets.json` and `scripts/core/build.gd`.
Swapping a part keeps the children whose anchors still exist on the new part (nothing is silently deleted); the validator
audit lists any that no longer fit.

## Models

`asset.builder` + `asset.variant` select a GDScript builder in `scripts/parts/`. A builder draws into a `ModelBuilder`:

- **Axes and units:** +X is the muzzle direction, +Y up, Z lateral. Metres. Receiver origin is the barrel axis at the front face of the upper.
- **Material zones:** `metal`, `alu`, `polymer`, `wood` take the finish colours. Fixed zones: `steel_dark`, `steel_bright`, `brass`,
  `rubber`, `glass`, `lens_coat`, `emissive_red`, `emissive_white`, `mark_white`, `hole`. Materials are PBR (`scripts/modeling/mats.gd`)
  with triplanar procedural grain, so generated meshes need no UVs.
- **Anchors:** `b.anchor_at("slot:barrel", pos)` names a socket. Every non-root part has a `mount` anchor; attaching moves the child so its `mount`
  lands on the parent's slot anchor, so no per-combination positioning exists. Anchors become `Node3D`s (`slot:` becomes `slot_`).
  Side and underside rail anchors are rotated so a child's local +Y points away from the host.
- **Moving parts:** `b.begin_group(name, pivot, anim)` ... `b.end_group()`. `anim` is `{type: rotate|slide, axis, amount, keys: [[t, 0..1], ...]}`
  over a 0..1 firing cycle (trigger, hammer, bolt carrier, bolt head, dust cover, follower, flip sight, stock slide, selector).
- **LOD:** the builder runs three times at quality 1.0, 0.45 and 0.2 (`PartDB.LODS`); segment counts scale with `q`. Meshes fade by distance.
- **Replacing a procedural model:** a part with a real glTF later keeps the same record, anchors and zone names.

## The 50 parts

2 receivers, 5 barrels, 5 handguards, 5 stocks, 5 grips, 5 magazines, 4 optics, 2 iron sights, 6 muzzle devices, 3 accessories
(light, laser, foregrip), 2 bolt carriers, 2 triggers, hammer, selector, 2 charging handles. All fictional (Ridge, Kestrel, Ember, ...).


Signature parts (`scripts/parts/signature.gd`) are the distinct-looking alternatives: Helix spiral-fluted and Vent jacketed
barrels, Kraken compensator, Lantern cage hider, Hexcell suppressor, Old Grove walnut stock/grip/guard, Spine precision
stock, Lattice skeleton grip, Hive honeycomb rail, Coffin 50 quad-stack and Clear 30 magazines. Category builders hand
these variants to it. Presets `grove` and `hive` show them off.
