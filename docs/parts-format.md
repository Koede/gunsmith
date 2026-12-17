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
