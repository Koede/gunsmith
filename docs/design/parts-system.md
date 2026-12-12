# Gunsmith: Parts and Customization System (Design)

Status: draft v1. Design only, no code. Repo `Koede/gunsmith` is empty, so everything here is from scratch.

## 1. Core idea

A gun is a **tree of parts**. Each part sits in a **slot** on its parent. Parts are **data**, not code: a part is a row in a data file that says what it is, what slots it offers, what slots it fits, what it does to stats, and which 3D asset to show. The game never hard-codes "AK" or "scope". It only knows slots, tags, and modifiers. That is what lets thousands of parts exist without thousands of special cases.

## 2. Slots

- A **slot** is a named socket on a part, with a **type** (e.g. `barrel`, `optic_rail`, `grip`, `magazine_well`, `muzzle`) and an optional **size/standard** (e.g. `thread_1/2x28`, `picatinny`, `m-lok`).
- The **receiver** is the root part. Its slots define the platform (AR-style, bolt-action, pistol, etc.).
- Parts can **offer** more slots. A handguard offers rail slots, a rail offers optic/light/laser slots, a stock offers a cheek-rest slot. So the tree grows as you build.
- Each slot is `required`, `optional`, or `exclusive-with` another slot (e.g. a fixed iron sight blocks a rail optic).
- A slot may accept one part, or several (e.g. a rail with four mount points).

## 3. Compatibility rules

Keep rules **declarative and tag-based**, checked in this order:

1. **Slot type match.** The part's `fits` type equals the slot type.
2. **Standard match.** Slot standard equals part standard, or the part lists it as compatible. Adapter parts bridge two standards (e.g. thread adapter), which keeps the base rules strict.
3. **Tag requires / forbids.** A part can say `requires: [suppressor_ready_barrel]` or `forbids: [fixed_front_sight]`. Tags come from other installed parts, so the rule is about the build, not a part ID.
4. **Caliber/ammo chain.** Barrel, bolt, magazine, and ammo must agree on caliber. Compare one `caliber` field, not a rule per pair.
5. **Capacity limits.** Weight, rail space, and an optional "max accessories" budget per host part.

The validator returns **why** a part is rejected ("needs a threaded barrel"), so the UI can grey it out with a reason. Rules run on every change and also when loading a saved build.

## 4. Attachments

Attachments are normal parts in accessory slots (optics, lights, lasers, bipods, suppressors, foregrips). They differ only in that they usually offer **toggles** (laser on, light on) and sometimes **sub-slots** (a magnifier behind a red dot, a mount between rail and optic). Removing a part removes its whole subtree. The UI warns and offers to keep compatible children where it can.

## 5. Stat modifiers

Each part has a `modifiers` list. A build's stats are computed by walking the tree and folding modifiers over a **base stat block** from the receiver.

- Stats: damage, fire rate, recoil (vertical/horizontal), spread, muzzle velocity, range, weight, handling (aim speed), noise, durability, magazine size.
- Modifier kinds, applied in a fixed order: **set**, then **add**, then **multiply** (percent), then **clamp** to min/max. Fixed order keeps results predictable and easy to show in the UI.
- **Conditional modifiers** use tags: "+10% recoil control if a vertical grip is fitted." These give parts that feel different without new code.
- **Synergies** are just conditional modifiers; no separate system.
- The stat panel shows the **delta** each part caused, so players can learn why a build feels the way it does.

## 6. Variants and finishes

Split what a part **is** from how it **looks**:

- **Variant**: a gameplay change on the same base part (e.g. 16" vs 14.5" barrel, long vs short handguard). Its own part entry with its own modifiers, linked by a `family` id so the UI can group them.
- **Finish**: a cosmetic only. A finish is a material set (color, metalness, roughness, wear, optional decal) applied to named **material zones** on the 3D asset (`metal`, `polymer`, `wood`). Finishes never change stats.
- Finishes are shared across parts, so adding "Cerakote Flat Dark Earth" is one entry that applies everywhere. Players can apply one finish to the whole gun or per part.
- Optional unlock tier or cost per finish (progression hook for later).

## 7. Data format and loading for thousands of parts

- **Format:** JSON (or YAML for authoring, compiled to JSON), one file per **family or category** (`parts/barrels.json`, `parts/optics/*.json`), plus `slots.json`, `tags.json`, `finishes.json`, `stats.json`. Small files merge cleanly in git and are easy to review.
- **Part record (shape, not final):**
  `id`, `name`, `family`, `category`, `fits` (slot type + standard), `offers` (slots), `tags`, `requires`, `forbids`, `modifiers`, `asset` (see section 8), `material_zones`, `weight`, `price`, `rarity`.
- **Loading:** at startup, load **only an index** (id, name, category, fits, tags, thumbnail path). It is small even at 10,000+ parts. Full part records load on demand when a part is shown or installed, and are cached. This keeps start-up fast.
- **Lookup:** build in-memory indexes at load: by id, by slot type/standard, by tag. Filtering "what fits this slot?" then becomes an index lookup, not a scan.
- **Validation at build time:** a content checker runs in CI. It catches duplicate IDs, missing assets, slots nobody fills, parts no slot accepts, and compatibility dead-ends. With thousands of parts, this checker matters more than any one feature.
- **Saved builds** store only part IDs, slot paths, finishes, and a data version, so they stay tiny and can be shared as a short code. A version field lets old builds migrate when parts change.
- **Mods/extra content:** later, additional folders can add or override entries by id, with the same validator.

## 8. Mapping parts to 3D assets

- One **glTF/GLB** model per part (or per family with swappable meshes for variants). Keep each part's model small and built for assembly.
- Each model has **named anchor nodes** that match its slots (`slot:barrel`, `slot:rail_top_1`). Attaching a part means moving the child so its own `mount` node lines up with the parent's slot anchor. No hand-placed positions per combination.
- The part record's `asset` field points to the GLB, names the `mount` node, and lists **material zones** (mesh names) so finishes can recolor them.
- **Level of detail:** low-poly versions for the part-picker grid and distant views; full model on the workbench. Thumbnails are rendered once and cached.
- **Placeholders first:** until art exists, any part can use a generated box/cylinder with the right anchor points, so the system can be built and tested before models arrive.
- Rule of thumb for scale: shared dimensions per standard (rail slot spacing, barrel diameter) in one table, so artists and the validator agree.

## 9. Feeding the firing range

The range only needs a **build summary**, not the parts tree. When the player leaves the workbench, the game computes:

- Final **stat block** (damage, fire rate, recoil pattern parameters, spread, velocity, noise, handling).
- **Ammo type** and magazine size.
- **Fire modes** (semi, burst, auto) from the parts that grant them.
- **Visual assembly**: the same GLB tree and finishes, shown as the held weapon.
- **Optic data**: zoom, reticle, and sight offset from the installed optic, so aiming matches the model.

The range feeds results back (hits, group size, time on target) for a **stats readout** that lets the player compare builds. Changing one part and re-testing should take seconds: stay in one scene, with a workbench mode and a range mode, sharing the same loaded build.

## 10. Diagram

```mermaid
flowchart LR
  subgraph Data["Data files (JSON)"]
    P[parts/*.json]
    S[slots, tags, stats]
    F[finishes.json]
  end
  subgraph Core["Parts system"]
    L[Loader + index]
    B[Build tree: parts in slots]
    V[Compatibility validator]
    C[Stat calculator]
  end
  subgraph Game["Game"]
    W[Workbench UI + 3D assembly]
    R[Firing range]
  end
  A[GLB assets + anchors]
  P --> L
  S --> L
  F --> L
  L --> B
  B --> V
  V -->|ok / reasons| W
  B --> C
  C -->|stat panel| W
  C -->|build summary| R
  A --> W
  A --> R
  W -->|player edits| B
  R -->|results| W
```

## 11. Suggested first milestone: "One gun, end to end"

Goal: prove the whole pipeline with a small, real slice.

- **Content:** one platform (an AR-style rifle). About 30 parts: 1 receiver, 3 barrels, 3 handguards, 3 stocks, 3 grips, 3 magazines, 4 optics, 3 muzzle devices, 2 lights/lasers, plus a few adapters. 6 finishes. Placeholder geometry is fine.
- **System:** data loader, slot tree, validator with reasons, stat calculator with delta display, save/load by code.
- **Workbench:** pick a slot, see compatible parts only, swap parts, apply a finish, see stats change.
- **Range:** one lane, a few targets, firing with the computed stats, simple hit/group readout.
- **Tooling:** the CI content checker from section 7.
- **Done when:** a player can build three different rifles, feel the difference on the range, and save one.

After that, scale the content (hundreds, then thousands of parts), add more platforms, and then progression, unlocks, and wear.

## 12. Open questions for Forest

- Realism vs arcade: strict real-world compatibility, or looser rules that favor fun?
- Single-player only, or shareable build codes and a community content pipeline?
- Target platform (browser/web with Three.js, or an engine like Unity/Godot)? This affects the asset pipeline and loading plan, not the rules above.
