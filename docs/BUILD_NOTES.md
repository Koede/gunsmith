# Build notes: deviations and assumptions

Where the code differs from, or fills a gap in, `docs/design/HANDOFF.md`.

- **Detailed and catalog parts.** Both stay separate parts, even where they describe the same thing. Every part has its own model.
- **Detailed underside rails.** One old slot took a light or a foregrip. The catalog has separate slot types, so detailed guards
  now have two: `foregrip` and `rail_under`. The `heavy` preset has its vertical grip underneath instead of on the side rail.
- **Suppressors** no longer need a `threaded` tag: `thr_m` already means a thread, and catalog barrels do not carry the tag.
- **Bolts in the ammo chain.** The bolt sits on the receiver, and its calibers now narrow every fire unit.
- **Autofill** prefers a part with a detailed model among equally common ones.
- **Counters** (`GunReadouts`, `scripts/parts/gun_readouts.gd`): digits, windows, needles and lamps on the parts follow the gun, on the bench and at the range. The
  models mark digits with `Draw.live` (the text is the example on the part card) and the rest with named groups. An ammo counter also shows its number beside the
  sights while you aim. The fifteen hand-made magazines have a place for a counter, measured by `tools/side_mounts.gd`.
- **Toys on the rail** (`RangeGadgets`, `scripts/range/gadgets.gd`): paint, foam rocket, gel, glitter, smoke, bubbles, whistle, scanner and confetti. The Gadget button (Q)
  carries the name of the next one that is ready. They are off in a drill, a drill starts with clear air, and a card made with their help is not kept for comparing.
- **More than one kind of round** (`AmmoLanes`, `scripts/core/ammo_lanes.gd`): two lanes that a button (S) switches between, or a load of its own in each chamber of
  the Choir Cylinder. The fire unit's `load` is always what fires next, so stats and rules know nothing of the rest; the other load(s) are the `load` of the part
  that holds them, and counts are in the unit's `state` (`other`, `up`). On the bench the ammo list has a chip for each lane or chamber.
- **Shots off the wall** (`RangeTricks.bank`): the Ricochet Gun's shots mirror once on a wall, the floor or the ceiling at 80% damage; a ring shows where they come down.
- **Bursts** are followed by a wait of 0.25 s (`burst_pause_s`, `burst_pause_pct`). A dead-man safety goes on after 5 s without a hand on the gun. The Steepback grip makes
  each swing towards the next target carry 1/0.85 as far for 1.2 s after a hit.
- **Side rails.** The catalog's `rail_side_l` and `rail_side_r` roles are read as one role, `rail_side`, so lights and lasers fit every
  guard with a side rail. Only two guards had one, so every handguard that is not a pump forend now takes an accessory on each side, on a pad that
  shows once it is used; `tools/side_mounts.gd` measures where, into `data/side_mounts.json`. Rail lights, lasers and gadgets go under a barrel as well, and the
  toy gadgets, whose own socket was on two guns, go on any rail (`open_up` in `catalog_fixes.py`).
- **Axes.** Models use the workbench axes (+X toward the muzzle, +Y up), not the handoff's -Z.
- **Optic mounting.** The importer gives every receiver an `optic_cut` slot (cut_s on pistols, revolvers, SMGs and exotics,
  cut_l elsewhere) and every barrel a front sight slot unless it has a fixed post.
- **Pistol triggers.** The catalog has no `trg_p` trigger parts, so pistol and revolver trigger slots also accept `trg_a`.
- **Baselines.** Damage and velocity per caliber family are placeholder numbers (`stats.json` `family_base`), to be tuned.
- **Overlays.** Material, profile and rifling variant rows are saved in `content/base/data/overlays.json` but not applied yet.
- **Catalog repairs.** The tables in the handoff leave some rules in words. `tools/catalog_fixes.py` holds the hand decisions that
  turn them into data, and `tools/import_catalog.py` applies them, so a rerun of the importer keeps them:
  - *Wells.* A receiver has one feed slot (in its fire unit), and `wells` on the receiver says which magazine standards it takes. The old
    extra `magwell` slot is gone.
  - *Special receivers.* Solstice, Coilrail, Seeker, Tag Dart and Ember name the one or two special calibers they fire. Their barrels and
    feeds are hand-made parts (`detailed_special_barrels.json`, `detailed_special_magazines.json`).
  - *Frames.* Seven extenders (Stacked Pair and so on) are yokes with a `unit_a`, `unit_b`, ... slot per barrel. Fitting one moves the
    barrel into its first unit; the old feed goes to the shelf, because a frame loads at its breeches (`unit_feed`).
  - *Hammers.* The `pin` slot of the fire unit is the only hammer slot. Receivers drawn with their own hammer, grip panels, bolt knob or
    pump hide that piece when a part takes its place (`own_<slot>` groups, see parts-format.md).
  - *Pumps and knobs.* Pump guns have a `handguard` slot of standard `hg_p`, bolt guns a `charging_handle` slot of standard `chg_k` and a
    `bolt_release` slot of standard `rel_b`.
  - *Wording.* The tables' shorthand ("Acc+1", "Ctl") is spelled out in descriptions.
- **Ammo.** A fire unit remembers the caliber and load chosen for it (`caliber`, `load`). Without a choice the first usable caliber counts.
  The round's modifiers and the load's are applied after the gun's own (rule 8.4).
- **Which modifiers count.** A modifier with `when` counts while its tag is on the gun (in the scope it names). One with `state` depends on
  what the gun is doing and waits for the range. Parts the rules refuse keep their weight and count for nothing else. When two parts set the
  same stat, the one nearest the receiver wins.
- **Barrel length bands.** Shotgun tubes are short up to 450 mm and long from 640 mm; the handoff's 300/500 bands stay for rifles, 100/150
  for sidearms.
- **Checks.** `tools/check_fit.gd` builds real guns: every part must go on at least one, every receiver must fire after quick-fill, and
  random swaps must lose nothing.
- **Receiver swap.** `Build.swap_receiver` re-seats children by slot id or role and shelves the rest in `build.stash`.
- **Part pictures.** Modelled parts and the example builds have baked renders in `content/base/previews/` (WebP atlas pages,
  stored as `.bin` so Godot packs it as is). Parts without a model get a drawing made from their record by
  `scripts/ui/part_sketch.gd`: length, capacity, zoom, tags and name set the shape, so the drawings are illustrations, not the
  placeholder on the gun. `test_ui.gd` fails when two parts for the same slot would get the same drawing.
- **Long menus on a phone.** An `OptionButton` list taller than the screen opens under the finger, and by default lifting the
  finger picks a row and closes it. The menus open on release, and the phone uses the Builds cards instead of the 110-row menu.

## Balance

- **Good changes fade.** The good percent changes of one stat count in full up to 30 points together, half up to 60, and
  less and less beyond, never more than 75. Flat changes do the same with steps per stat (`soft_steps` in
  `content/base/data/stats.json`). Bad changes always count in full. Before this, five parts took the spread from 5.6 to
  0.6 mrad and the recoil from 40 to 4; the best that can be built on the same receiver is now roughly 1.5 and 13.
  Capacity, fire rate, damage and velocity do not fade: a drum that says double means double.
  Handoff D-050 (percents are summed) still holds; the fade comes after the sum.
- **Suppressors** count double what their table says, and the four hand-made ones use the same scale, so a can takes 16 to
  32 off the noise instead of 8 to 40. No gun gets below 8.
- **Prices** of the 336 parts whose table has no cost column follow what the part does (`price_by_worth` in
  `tools/import_catalog.py`), and so does their rarity. They all cost 100 before. Quick fill does not
  look at these worked-out prices.
- **One glass counts.** Scopes and reticles after the best one count a quarter (`SIGHT_FACTOR`): rails used to fill up with scopes. Iron sights are apart.
- **Balance pass of 29 Dec** (end of `tools/catalog_fixes.py`): 60 parts that a cheaper sibling beat in every number got one thing they are best or
  second best at, 26 that won everywhere were cut back, rifles start more reliable and levers steadier. About 157 parts are still beaten on numbers
  alone; most of them are novelties, info gadgets and night sights.
- Three adapters that could be chained into themselves for a bonus each time now go on once per chain.

## Range

First milestone of the handoff ("One gun, end to end"): `scripts/core/gun_cycle.gd` holds the rules of one barrel while it
fires, `scripts/range/range.gd` the lane, the aiming and the scoring, `range_hud.gd` what is drawn over it and `sfx.gd` the
sounds. Sounds and the paper target are worked out in code and written once by `tools/bake_range.gd`. The Range button on the bench opens it with the gun on the
bench; the model is lent, not copied.

- **State** (chamber, magazine, heat, dirt, shots, stoppage) lives in `node["state"]` of the fire unit, so it survives the
  bench, undo, saving and another receiver. Build codes leave it out. Heat goes on falling while the gun is put away (`at` in the state). A new
  magazine comes full.
- **Hot barrels** glow and shoot 18% wider from 70 heat, 30% from 90 (feature 06 rule 19). A tube takes 2.2 times the reload time however many rounds
  it holds (feature 09).
- **Stoppages** are never a bare roll. Each step (strike, gas, eject, feed) starts with a margin; an unreliable build, dirt,
  heat, a weak load or an over-full magazine take points off, and the step fails when a jitter of +-14 crosses the rest. The
  margins are ours: a clean gun of ordinary reliability does not jam; fired without a pause it starts to after about 100 rounds, from dirt alone after about 200. `forecast()` is the exact chance and is what the screen shows. Clean resets dirt and heat.
- **Where a shot goes**: the aim (drag, sway, recoil that has not settled) plus a point in a disc of the gun's spread in
  mrad, as in handoff feature 10; twice that from the hip. Sights are set for the distance chosen. The card tells the part of
  the group that is the gun's from the part that is the hands'.
- **Shot loads** send 5 to 20 pellets inside the gun's own spread. The handoff's four times wider cloud is not used, because
  our shot calibers already carry a wide spread.
- **Sights**: the eye goes behind the glass of the strongest optic on the rail; from 2x up the picture is drawn like a scope,
  and so is a tube whose model is solid behind the lens. Without one it looks over or through the irons.
- **Hands** (`hands.gd`, handoff feature 11 first cut): no authored poses. The grip and the front end are cut with planes, the
  cuts give their size, and fingers of capsules are laid round them, so any grip on any gun is held. They follow the named
  moving parts of the models (`own_handguard`, `lever`, `handle`, `slide`, the feed) for pumping, reloading and clearing.
- **Several barrels**: a pull fires all of them, one of them, or the next that can (`link` in range.gd). Each keeps its own rounds,
  heat, dirt and stoppages. In turn, the rate is shared out over the barrels. No extra part is needed to choose; the handoff's
  linking modules (feature 05) are not asked for.
- **Rounds**: tapping the box with the rounds lists what the barrels in use take (`pick_ammo`, feature 14 rules 24 and 25). Picking one empties the gun and
  the hands load it; the bench keeps the choice.
- **Switches for fun** (feature 14 rule 31, D-104): `FiringRange.fun`: giant targets, slow motion, low gravity, everything explodes. Never saved, off in drills and when you
  leave, and a string shot with one is not kept to compare with. Targets grow to twice their size, not three times: at three the plates run into each other.
- **Pop-ups** (feature 14 rule 8): three 35 cm plates, one at a time up for 1.5 s (2 s at 50 m, 2.5 s at 100 m), ten to a round.
- **Table** (`junk.gd`): cans, bottles, melons, a crate and a keg as rigid bodies, frozen until the first hit. Broken pieces are
  only drawn, not simulated, to keep phones fast.
- **Situations** (`scripts/core/moment.gd`): about 360 modifiers carry a `state` such as `{"braced": true}`. `now()` in range.gd says how things stand
  for a barrel's next shot, `Stats.compute(build, now)` counts the ones that hold, and the screen names them in green. Each mix of conditions is worked out
  once and kept. Conditions the range has no notion of (weather, moving, armor) are in `Moment.NOT_YET`; the part's card says so. How the gun is held,
  folded and hung with add-ons counts on the bench too. A string of fire ends after 2 s (D-231); a pause is 1 s.
- **Rest** (elbows on the counter) stands for braced, rested on cover, prone and crouched, and for deployed when there is a bipod. It takes 60% off the sway, 78%
  with a bipod, and a fifth off the kick. **Lights** go from day to dusk to night. **Lasers and lamps on the gun** are `GunLights` (`scripts/parts/gun_lights.gd`), one for the bench and one for the range:
  the models mark each lens with an anchor (`Draw.lens`: `beam`, `irbeam`, `lamp`, `irlamp`), and it draws a beam to where it ends, the dot, the haze and glare of a
  lamp and the light itself. The Light button (E) goes through what the gun has; a pressure switch lights while it is held. Infrared shows only through a light-tube
  night sight, which sees half as far without a lamp of its own. The states `lamp` and `ir_lamp` let a part count only while the light is on.
- **Range, penetration, durability**: beyond its range a gun spreads up to 75% wider and hits up to half as hard; penetration carries a bullet through what it breaks on the
  table; a durable gun gets dirty more slowly. All ours: the handoff's falloff, armor and wear need targets and a shop we do not have.
- **Drills** (`drill.gd`, `content/base/data/drills.json`; handoff feature 14, rule 29): eleven challenges, each with a target, a distance, a limit and three medals. A drill
  fills and cleans the gun, or sets the state it asks for, and gives everything back afterwards. The best result of each is kept in `user://drills.json`. The
  thresholds are ours and untried by people: change them in the data. Drills on paper want one bullet a shot, because a cloud always finds the middle.
- **Single parts** (`tricks.gd`): tracers, the case catcher, cooler pack, combo tracker, chime spring and
  confetti, triggers that fire when they are let go, bolts and gas parts that lock for a moment, a kicker that clears a standing case. A revolver turns past a dud. A part
  whose special effect the catalog puts off (`deferred:`) says "not in the game yet" on its card, unless its id is in `RangeTricks.WORKS`.
- Not there yet: wear, wind and drop, moving about.

## Makers

Five houses from the handoff (feature 15, rule 16): Halvorn Works, Kestrel-Vane, Ombra, Vanta and Halo Forge. Four parts of one
house on a gun bring a small bonus, six a second one (the handoff has three and five; most quick-filled guns had three by chance), and a part from each of the five another. `tools/assign_makers.py` gives
each part the house whose trade its numbers suit best, at most 13% of a category for each house; about half the parts have no
name. Rerun it after adding parts (`tools/check.gd` complains about ids that are gone). The handoff's penalty for mixing brands
is left out: quick-filled guns are a mix, and a sandbox should not punish that.

## The Magpie: one bore, two rounds

`rcv_magpie_twobore`, `mag_magpie_cylinder`, `brl_magpie_short` and `brl_magpie_long` are the owner's ".45 / 12 gauge" wish in fictional terms: the barrels accept `cal_dray` and
`cal_stdbore`, the long cylinder (needs `cyl:long` on the receiver) accepts both families, and the ordinary revolving cylinder takes no shells. Parts that share the receiver's
`part_family` are what quick-fill reaches for first.
