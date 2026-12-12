# Gunsmith: Core Build Rules (decisions from Forest)

These rules extend `parts-system.md`. They override it where they differ. Game-mechanics level only.

## 1. Everything is swappable
Every part type on a gun can be swapped for any alternative of that type. A swap re-runs the validator. Children that no longer fit are flagged, and the player chooses to keep, replace or remove each one. Nothing is silently deleted.

## 2. The receiver sets the class
The receiver is a swappable part like any other. It defines the gun's class (rifle, carbine, pistol, SMG, shotgun...), which slots exist, and which standards they use. Swapping an AR upper/lower for a pistol receiver turns the rifle into a pistol: parts on shared standards stay on, the rest are flagged, and the part pool filters to what fits the new class. No special "conversion mode". Optional per-class rules (e.g. a barrel length cap or no full stock on pistol class) are a setting.

## 3. Ammo and caliber rules
- Every part that touches the round (upper receiver, barrel, bolt, magazine, feed) lists the calibers it accepts. A part may list several.
- **The barrel is the final gate.** A round fires only if the barrel accepts its caliber. The other parts decide whether it feeds and cycles. A barrel that doesn't list a caliber blocks it regardless of everything else.
- The build's usable ammo is the set of calibers every relevant part shares. A multi-caliber barrel with a single-caliber bolt fires only what the bolt takes.
- Loads can have extra needs (pressure rating, suppressor-ready barrel, minimum barrel length). These are checked against the barrel first, then the rest of the chain.
- Changing barrel or receiver to another caliber flags bolt, magazine and loaded ammo as mismatched.
- Ammo is chosen at the range and stored with the build, not installed as a tree part.

## 4. Multi-caliber parts
A multi-caliber part (e.g. a .45 / 12 gauge barrel) is treated as two ammo families on one gun. The player picks which family to load. Stats and range use that family's numbers. Feed parts only need to accept the family picked. A switch penalty (delay or handling) can be a per-part setting.

## 5. Fire units (multi-barrel guns)
- A **fire unit** = barrel + chamber + firing pin/hammer + ammo feed. Normal guns have one. A receiver offers N fire-unit slots.
- Each unit has its own caliber, ammo, feed, state (chambered round, heat, fouling, wear) and cycle. Caliber rules are checked per unit.
- Stock, optics, grips and rails are shared. Combined stats count all units; noise follows the unit that fires.
- Each unit is linked to a trigger or fire mode (separate triggers, selector, linked double-fire). A unit with no link shows a warning.
- The receiver's unit count is a soft limit: over-loaded builds get penalties, not blocks, so exotic builds can be made.
- Example: two barrels, two firing pins, independent fire, any caliber mix.

## 6. Extender parts
Parts that add connectors and change gun behavior when other parts are placed on them:
- **Fire-unit adapters** (side-by-side or over-under blocks, extra barrel connectors).
- **Behavior modules** (linked fire, unit selector, new fire modes like burst, binary or alternating).
- **Connector adapters** that add new slot types or bridge standards, with a cost in weight, reliability or slots.
- **Chain parts** whose behavior depends on what is attached to their own connectors.
They use the same system (parts add slots and conditional modifiers). Stacking limits: per-part slot caps, a total complexity budget, diminishing returns on stacked bonuses, and a reliability floor.

## 7. Real continuity and mechanics
- State persists: chambered round, magazine contents, fouling, heat and wear carry across shots and sessions.
- Firing runs as a cycle: trigger, firing pin, chamber, bolt, gas, ejection, feed. Each part affects its step. Failures (bad spring, mismatched gas setting, wrong feed) cause real stoppages that the player can clear, not random misses.
- Each fire unit keeps its own cycle and history.
- Modeled and shown at game level; no real-world build detail.

## 8. Every detail rendered
- Every part has a real 3D model, with moving pieces where they matter (bolt, trigger, hammer, selector, magazine follower, ejected case).
- Cutaway/inspect mode shows internals (gas system, bolt, springs) reacting to installed parts.
- Anything that changes the gun shows on the gun: barrel length, suppressors, mounts, finishes, wear.
- Full-detail models on the workbench, lighter ones for thumbnails/distance.
- **Cost warning:** thousands of detailed, animated models is a very large art job. Plan: placeholders first with correct anchors, then detail passes by priority (receivers, barrels, optics, magazines first). Flagged as a decision for Forest.

## 9. Open decisions
- Fictional names only? (Recommended; the review found some names too close to real products or calibers.)
- Art scope and order of detail passes.
- Which platforms and calibers come first.
- Pistol-class limits on or off.
