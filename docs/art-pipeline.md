# Art pipeline

Direction: **high-poly realism**, PBR materials, LODs for performance.

## What exists now

- Procedural, high-detail models (about 2k to 14k triangles per part at LOD0, roughly 55k for a full carbine). Bevelled edges,
  real rails, threads, ribs, lens discs, cartridges, internals.
- PBR materials per zone with procedural normal and roughness grain (metal, stippled polymer, brushed alloy, rubber, coated glass,
  emissive reticles). Six whole-gun finishes in `data/finishes.json`.
- Three LOD levels per part with distance fade.

## Catalog parts

The catalog's parts are drawn by hand-written functions (`scripts/models/`, see `docs/parts-format.md`), not stored as CAD meshes: about
2k to 12k triangles each and no download cost, where a CAD part takes 0.6 MB. `docs/SESSION.md` lists which families are done.

## Raising detail

Builders take a quality factor, so adding detail is a per-part pass (receivers, barrels, optics, magazines first, as in
`parts-core-rules.md`): more segments, engraved markings, wear, small hardware. The count targets can be raised without
touching data.

## ComfyUI (planned)

The project owner's ComfyUI instance (RTX 3060, 12 GB) is reachable from the linked computer. Planned uses, none required to run the game:

1. **Tileable PBR texture sets** (albedo, normal, roughness) for anodized, parkerized and cerakote coatings, polymer stipple, wood and wear
   masks. A finish will be able to point at texture paths to replace the procedural grain (not wired up yet).
2. **Decals and markings** (fictional logos, proof marks).
3. **Reference-to-3D** only as a blockout aid; final parts stay authored so anchors and zones are exact.

Generated textures should be committed under `assets/textures/` with the workflow JSON beside them.
