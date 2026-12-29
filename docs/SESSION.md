# Session notes (2026-12-29)

## Where things stand

- **The bench:** 1,158 parts, each with its own model, on the handoff data model (build tree with fire units, validator with reasons and caliber chain, stats,
  autofill, 92 calibers, 68 loads), 104 receivers and seven example builds to start from. Saved builds, build codes, a round picker, a shelf for
  what came off, settings on parts that switch, five makers. Part picker with pictures, on the lower half of a phone. See `docs/parts-format.md` and `docs/BUILD_NOTES.md`.
- **The range:** paper, plates, pop-ups, a runner and a table of things to break at 10 to 100 m; recoil, reloads, jams, heat and dirt; hands; several barrels fired together,
  in turn or alone; day, dusk and night; resting on the counter; eleven drills with medals; numbers that count only in some situations. See "Range" in `docs/BUILD_NOTES.md`.
- **Web build:** `tools/build_web.sh`, about 22 MB to download. Never opened in a real browser by us: only the unpacking code (in node) and the packed game (on a desktop) are tested.
- **After adding or changing** a model run `tools/bake_previews.gd` (needs a renderer); after adding parts `tools/assign_makers.py`; after changing a sound or the
  paper `tools/bake_range.gd`.
- **In review:** Hilt Forge, the energy blade workbench (pull request #6, `lightsaber/`).
- **Night of 28 December:** the owner asked for the gaps to be found and fixed all night, with new features and balance choices approved in advance. Pull requests #23
  onwards are that night's work, one for each feature, so that any one can be taken back with `git revert -m 1 <merge>`.
- **Not there yet:** wear and repair, wind and bullet drop, moving about, weather.

## Model batches

To add or redraw a part: read "Drawn parts" in `docs/parts-format.md`, pick the next family, write its functions in `scripts/models/`, add
them to `content/base/data/models.json`, look at every part on a sheet from both sides plus a whole gun, bake the picker pictures, run the four checks, save
the sheet in `docs/screenshots/models/`, then pull request and merge into `main`.

The modeling job is finished: every part has its own model, and the improvement pass over all of them (asked for by the owner on 27 Dec)
is done. The table is the record.

Order (decision D-005): receivers, barrels, optics, magazines, muzzle devices, handguards, stocks and grips, bolts and fire-control
parts, then adapters, mounts and small parts. `godot --headless --path . -s tools/check.gd -- --models --left` prints what is left.

| Batch | Parts | State |
| --- | --- | --- |
| 1 | 11 receivers, one per gun class; the drawing kit; quick-fill now prefers a feed and barrel length that suit the class | done |
| 2 | 32 receivers: the other pistols, revolvers, shotguns and lever guns; `tools/register_models.py` and `tools/list_parts.py` | done |
| 3 | 58 receivers: SMGs, carbines, rifles, marksman, bolt, support and exotic guns. All 104 receivers are now modeled. Picker pictures are cached and can be baked in parallel (`tools/bake_previews.gd` header) | done |
| 4 | 55 barrels: pistol, revolver, rifle, special and shotgun. All 70 barrels are modeled | done |
| 5 | 136 magazines and feeds: boxes, drums, spirals, belts, tubes, cylinders, clips, loaders, floor plates, followers, springs, catches and well adapters. All magazines are modeled | done |
| 6 | 170 optics: iron sights, red dots, holographic, prism, scopes, magnifiers, night vision, thermal, smart and offset sights. All optics are modeled. Feeds that need a tag on the receiver (tubes, belts, cylinders) can now be fitted, and quick-fill picks them | done |
| 7 | 88 muzzle devices (compensators, flash hiders, brakes, hybrids, suppressors, bayonets, chokes), 14 optic mounts and 17 reticles. All of those are modeled | done |
| 8 | 18 stocks, 9 butt pads, 10 cheek rests, 14 grips, 21 front grips, 16 handguards and 10 rail covers. 17 of these used to borrow another part's model and now have their own | done |
| 9 | 46 triggers, 12 bolts, 14 charging handles, 8 hammers, 12 bolt releases, 15 safeties and 9 ejection ports. Ten of these used to borrow a model. Safeties, reticles and butt pads are now pictured from the side that shows them | done |
| 10 | 11 lights, 11 lasers, 8 bipods, 8 slings, 40 accessories, 12 buffers, 20 springs, 11 gas parts and 8 chamber pieces. Only the 69 extenders are left | done |
| 11 | 69 extenders: clip-on extenders, optic and rail adapters, muzzle adapters, fire-unit frames and multi-barrel units, magazine couplers, drop-in cassettes. **No placeholder shapes are left** | done |
| 12 | Improvement pass, part 1: 67 parts redrawn (the 15 first magazines and the 5 that borrowed them, the 15 first triggers, which faced backwards, 10 grips, 2 stocks, bolts, handles, hammer, selector, basic sights, basic muzzle devices), 13 touched up. Dark and bright steel and rubber no longer read as pure black. `shared_models.json` is empty: every part has its own model. Quick-fill picks parts to match the receiver's look (`content/base/data/quick_fill.json`) | done |
| 13 | Improvement pass, part 2: all 104 receivers filled and looked over (`docs/screenshots/models/all-guns-*.jpg`). Ridge wire stock redrawn. Quick-fill leaves the guard's top rail empty, skips stocks on pistol-style guns and matches barrel lengths less strictly | done |

## Running on the owner's Windows PC

The project is at `C:\gungame`. A portable Godot 4.7.2 is at `%USERPROFILE%\Godot\4.7.2\` (RTX 3060).

```powershell
& "$env:USERPROFILE\Godot\4.7.2\Godot_v4.7.2-stable_win64.exe" --path C:\gungame
```

## The owner's prompts and steering, in order

Quoted as typed.

**Getting started**

1. "Show me what you can do with what I've connected. List what you can reach, offer three ways to start, and ask
   me which one I want." Chose: plan the parts system.
2. "plan the thousands of parts and integrations and build options and ammo types and magazine types and sight
   types and barrel types and etc"

**Parts and rules**

3. "expanded by variant templates? no each part has many alternative"
4. "and folr each part type on your gun you may swap it out"
5. "can turn a AR into a pistol by changing the reciever for example" / "as easy as that"
6. "write it up"
7. "onl certain upper recievers and barrels allow certain ammunition to be fired out of it, keep that in mind too"
8. "so long as the barrel allows it"
9. "can have multicaliber parts too" / "like a .45/12 gauge option"
10. "this should be so exaotic that you could potentially make a gun withtwo barrels that fire independently from
    two firing pins and all can be created fine"
11. "add parts like that that will modify and extend gun behavior as you put parts on that new connector"
12. "every single detail rendered" / "real continuity and mechanics"
13. "spend a lot of time writing" / "everything should be accounted for including interactions and rare quirks"

**Quality bar and engine**

14. "start building the parts in 3d"
15. "ohg sorry then overhaul"
16. "this will just be a really fun gun simualtor, full physics, full hold/jjam animations"
17. "overhaul al;l existing implementations" / "i mean we wrote a lot of paragraphs of features. maybe each feature
    could get more detail"
18. "i want immaculate detail so when the 3d builder takes the doc, there is no questions"
19. "use godot" / "high-poly realism"

**Local tools**

20. "you can utilize comfyui on my gpu to help complete this" / "use my local ai maybe" / "idk more use fo my
    gpu/cpu"
21. "dont add local compute to the doc, that is our meta knowledge/project knowledge"

**Handoff, running and pushing**

22. "handoff doc all in one pls" / "with decisions, steering, my chat etc" / "your replies that werent on topic"
23. "give me the doc then" / "progress?" / "hows it going"
24. "figure out how to run on saturn" (the PC's name)
25. "you w0ork in /gungame now" / "make the folder"
26. "push to git"
27. "writeup claude, instruction, prompts, session .md and push to git too and tell the readme to copy that in for
    the next claude puickup who is asked to pull it"

## Local compute (project knowledge, keep out of design docs)

The owner offered their GPU and CPU. ComfyUI was reachable on an RTX 3060 (12 GB) and has not been used yet.
Ideas raised, none started:

- ComfyUI for textures, finishes, concept images and thumbnails. It does not make the meshes or rigs.
- A local language model for first-draft part names, descriptions and stat tables, checked against the schema.
- Balance simulation over many random builds, and batch tuning of recoil, ballistics and jam rates.
- Overnight baking of normal maps, LODs and thumbnails, and automated per-part render checks.

The owner wants the handoff document to end with a separate "Project knowledge" appendix holding decisions,
their steering messages and these local-compute exchanges.
