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
- `modifiers` apply in the order set, add, mul_pct (summed, floor 0.10), clamp. Good changes of the same kind fade as they pile up. Modifiers
  with `state` count at the range, while their situation holds.
- Ids are `[a-z0-9_]` with a category prefix. Never reuse or renumber an id: `ids.lock.json` is append-only.
- Models: see "Models" below. Every part has one; a new part without one gets a generated stand-in.

Run `godot --headless --path . -s tools/check.gd -- --models` after any data change.

## Two kinds of files

- **Catalog** (`<prefix>_*.json`): generated from HANDOFF Part 5 by `tools/import_catalog.py`. Do not edit; extend the importer.
- **Detailed parts** (`detailed_<category>.json`): written by hand, with a model. The importer never touches files that start
  with `detailed_`. Take the next `uid` from `content/base/data/ids.lock.json` and add the id there.

Both follow the same record format and the same rules, so any part can be swapped for any other that fits the slot.

## Builds and presets

A build is a tree `{ id, finish, children: { slot_key: node } }`, see `content/base/data/presets.json` and
`scripts/core/build.gd`. The barrel and magazine sit inside the fire unit: `fu_1` (a unit bundle), then `barrel` and `feed`.
Swapping a part keeps the children that still fit the new part and moves the rest to the stash. Ids retired by a
`rename_id` entry in `content/base/data/migrations.json` load under their new name.

## Models

A part is drawn with the first of these that exists:

0. its own drawing function: `content/base/data/models.json` maps a catalog id to a script in `scripts/models/`, which has one
   static function named after the part (see "Drawn parts");
1. its own `asset` (a part has a drawing function or an `asset`, never both: drop the `asset` when you redraw one);
2. the `asset` of the part it is paired with in `content/base/data/shared_models.json` (`"catalog id": "detailed id"`). Use
   this when a catalog part describes the same shape as a detailed one. Name, stats and slots stay its own;
3. a generated placeholder (`scripts/modeling/placeholder.gd`).

```json
"asset": { "builder": "handguard", "variant": "hg_long",
  "anchors": { "slot_sight_front": "slot:front_sight" },
  "points": { "slot_rail_under": [0.3122, -0.0292, 0, 180, 0, 0] },
  "unit_anchors": { "feed": "slot:magazine" } }
```

- `builder` + `variant` select a GDScript builder in `scripts/parts/`, which draws into a `ModelBuilder` (CAD meshes come from
  `assets/cad/` through `add_cad`).
- `anchors` maps a slot's anchor to the socket name the builder uses. `points` places a slot the model has no socket for:
  x, y, z in metres, then optional rotation in degrees. Every slot of a detailed part needs one of the two (`check.gd` fails otherwise).
- `unit_anchors` (receivers) says where the slots of a unit bundle sit, for example the magazine at the mouth of the magwell.
- An offer may carry `explode: [x, y, z]`, the direction it moves in the explode view.

### Drawn parts

Every catalog part gets its own hand-made function, `static func <part id>(d: Draw) -> void`, in `scripts/models/<family>.gd`, and a
line in `models.json`. `Draw` (`scripts/modeling/draw.gd`) is a small drawing kit in millimetres: side profiles with pockets and
holes (`body`, `solid`, `side2`), cross-sections (`sec`), plan outlines (`plan`), hollow skins with windows (`shell`), soft shapes
(`loft`), turned shapes (`turn`, `cx`, `cz`, `cy`, `knurl`), straps, wires and springs, rails, screws, checkering and lettering.
`d.slot("grip", x, y, z)` places a slot; every slot of the record needs one. `d.move(...)` starts a moving group, `d.still()` ends it.
The meshes are made when a part is first used, so drawn parts add almost nothing to the download.

- Shared socket positions per class are in the `rcv_*.gd` helpers. Shapes are never shared: no two parts may differ only in size or colour.
- Pistols and revolvers scale their sight, bolt and trigger sockets down. Feed parts sit where `d.unit("feed", ...)` puts them:
  a box magazine at the mouth of the well (in the grip on pistols), a tube at its rear end under the barrel, a cylinder at its
  centre in the frame window, a belt at the left mouth of the feed tray.
- Look at every part: `xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/sheet.gd -- --out /abs/x.png --ids a,b,c`
  (`--guns` seats a full gun on each receiver id, `--view yaw,pitch` turns it, `--xray`, `--anim 0.4`). Finished sheets are in
  `docs/screenshots/models/`.
- `check.gd -- --models --left` counts what is still a placeholder.

Builder conventions:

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
- **Rail parts** (`accessory`, `foregrip`) stand on their mount along +Y; slots on the side or underside turn +Y away from the host.

## Detailed parts

145 records in `detailed_*.json`: the first hand-made guns and their parts, and later additions such as special barrels and magazines. All fictional.

The first ones came from the older `data/parts` format, mapped like this:

| Old | Now |
| --- | --- |
| `ridge_thread`, `ridge_nut`, `ridge_tube`, `ridge_grip`, `ridge_well`, `ridge_muzzle` | `shank_m` (to 330 mm) or `shank_l`, `hg_a`, `stk_a`, `grip_a`, `well_r`, `thr_m` |
| `ridge_fcg` trigger / hammer, `ridge_sel`, `ridge_charge`, `ridge_bolt` | `trg_a` / `pin_a`, `saf_a`, `chg_a`, `bolt_a` |
| `rail_t` optic / accessory / foregrip, sight bases | `rail_a` optic mount / `rail_m` / `rail_a`, `iron_f` and `iron_r` |
| `kestrel_55`, `strake_60`, `plover_50s` | `cal_ridge`, `cal_strake`, `cal_plover` (HANDOFF glossary, retired ids) |
| `recoil`, `accuracy` +1, `heat`, `rate`, `reload`, `flash` | `recoil_v` and `recoil_h`, `spread` -2%, `heat_gain`, `fire_rate`, `reload_time`, `physics.flash_scale` |

Signature parts (`scripts/parts/signature.gd`) are the distinct-looking alternatives: Helix spiral-fluted and Vent jacketed
barrels, Kraken compensator, Lantern cage hider, Hexcell suppressor, Old Grove walnut stock/grip/guard, Spine precision
stock, Lattice skeleton grip, Hive honeycomb rail, Coffin 50 quad-stack and Clear 30 magazines. Category builders hand
these variants to it. Presets `grove` and `hive` show them off.

Run `godot --headless --path . -s tools/check.gd -- --models` after any data change.
