# Part data format and modeling conventions

Parts are **data**. The game only knows slots, tags and modifiers; a part record says what it is, what slots it offers,
what slot it fits, and which model builder draws it. This follows `docs/design/parts-system.md` and
`parts-core-rules.md`.

## Record (`data/parts/*.json`, an array per file)

```json
{
  "id": "br_ridge_16",
  "name": "Ridge 16 Line Barrel",
  "family": "ridge_barrel",
  "category": "barrel",
  "fits":   { "slot": "barrel", "standard": "ridge_thread" },
  "offers": [ { "slot": "muzzle", "anchor": "slot:muzzle", "standard": "ridge_muzzle",
                "required": false, "explode": [1, 0, 0] } ],
  "tags": ["barrel:standard", "threaded"],
  "requires": [], "forbids": [],
  "caliber": ["kestrel_55"],
  "modifiers": [ { "stat": "weight", "op": "add", "value": 0.95 } ],
  "asset": { "builder": "barrel", "variant": "b16" },
  "weight": 0.95, "price": 120, "rarity": "common", "shell": false, "note": "..."
}
```

- `fits.slot` must equal the slot type of the offer it goes into. `fits.standard` is a string or a list; the offer's
  `standard` must be in it (adapters would bridge standards).
- `requires` / `forbids` are tags checked against the whole build (for example the long quad rail forbids `barrel:short`,
  the drum forbids `light_frame`). A refusal returns a readable reason for the UI.
- `caliber` is a list. The usable ammo of a build is the intersection over receiver, barrel, bolt and magazine.
  A mismatch is a **soft** warning (flagged, not blocked), as in the core rules.
- `offers[].anchor` names an anchor node the model must provide. `explode` is the explode direction hint.
- `shell: true` marks parts that go transparent in X-ray mode.
- `modifiers` use the design's set, add, mul order. They are displayed but the stat calculator is not built yet.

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
