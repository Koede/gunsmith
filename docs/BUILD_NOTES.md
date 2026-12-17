# Build notes: deviations and assumptions

Where the code differs from, or fills a gap in, `docs/design/HANDOFF.md`.

- **Placeholder axes.** Placeholder models use the workbench axes (+X toward the muzzle, +Y up), not the handoff's -Z.
  Convert when real art arrives.
- **Optic mounting.** The importer gives every receiver an `optic_cut` slot (cut_s on pistols, revolvers, SMGs and exotics,
  cut_l elsewhere) and every barrel a front sight slot unless it has a fixed post.
- **Pistol triggers.** The catalog has no `trg_p` trigger parts, so pistol and revolver trigger slots also accept `trg_a`.
- **Baselines.** Damage and velocity per caliber family are placeholder numbers (`stats.json` `family_base`), to be tuned.
- **Overlays.** Material, profile and rifling variant rows are saved in `content/base/data/overlays.json` but not applied yet.
- **Known data gaps** (reported by `check.gd` as warnings): no `special` family barrel exists, so five special
  receivers autofill without usable ammo; a few slots have nothing that fits them (`rail_a` from the can handguard,
  `gas_l`, `stk_brace`, `stk_s`, `trg_p`, `pin_fixed`).
- **Receiver swap.** `Build.swap_receiver` re-seats children by slot id or role and shelves the rest in `build.stash`.
