# Gunsmith: Part Interactions, Quirks and Edge Cases

Companion to `parts-system.md`. Game-mechanics level only. Draft from parallel passes; the four blocks below cover cross-part interactions, environment/state interactions, rare quirks and rules-engine edge cases.

---

## Environment and State Interactions (Game Design)

**Shared vocabulary.** Stats are 0-100 meters unless noted. `Heat` is barrel temperature. `Foul` is fouling. `Cond` is per-part condition. `Rel` is the base reliability stat. `Disp` is dispersion (spread). `Rec` is recoil. `Vel` is muzzle velocity. `Snd` is sound signature. Tags are written in `code`. Malfunction chance is computed as: `Rel` base, plus stacked modifiers (additive up to a cap, then multiplicative), clamped to 0.1%-60% per shot.

**UI standard.** Every modifier appears as a chip on the Stat Panel. Hovering a chip shows "Source, Effect, Fix" in one line. Every malfunction shows a cause breakdown (top 3 contributors, as percentages) in the post-event toast and in the Armory log.

---

### A. Thermal and Wear

1. **Barrel Heat Curve**
   - Rule: Each shot adds Heat. Heat decays over time, faster in wind and in rain, and slower in an enclosed space or with a heat-retaining shroud. Thresholds are Warm (40), Hot (70), and Critical (90).
   - Affects: `Disp` (+ at Hot), `Wear` rate (x1.5 at Hot, x2.5 at Critical), `Rel`, and zero shift. Tags: `thermal`.
   - UI: A vertical heat bar beside the ammo counter, with a colored glow on the barrel model. The tooltip reads "Hot: +18% spread, 1.5x wear. Cools in ~14s."

2. **Heat Soak and Zero Walk**
   - Rule: Above Hot, point of impact drifts slowly in a seeded direction (stable per barrel). Cooling reverses it, but part of the drift is kept (hysteresis) until re-zeroed.
   - Affects: Aim offset, `zero`, `Disp`. Tags: `thermal`, `precision`.
   - UI: A ghost reticle marks the "predicted impact" while Hot. The tooltip reads "Barrel drifting up-right 0.4 mil."

3. **Cook-Off Risk (rare)**
   - Rule: At Critical Heat with a round chambered and the action closed, there is a small chance per second of an unintended discharge. This applies only to closed-bolt designs, and only when the weapon is not fired for a few seconds. An open-bolt tag removes the risk.
   - Affects: Safety, `Rel`. Tags: `thermal`, `closed-bolt`, `open-bolt`.
   - UI: A red flashing "COOK-OFF RISK: clear chamber or cool" banner, with a one-tap "Drop mag and eject" prompt.

4. **Heat Warp and Barrel Life**
   - Rule: Time spent at Critical consumes a hidden "Barrel Life" pool. Heavier, longer barrels have a bigger pool. Finishes and liners change the pool size but not the cooling rate.
   - Affects: Barrel `Cond`, long-term `Disp`. Tags: `barrel`, `heavy`, `fluted`.
   - UI: A barrel lifespan ring in the Armory, with a warning once it falls below 30%.

5. **Fouling Accumulation**
   - Rule: Each shot adds Foul. The amount depends on ammo type (dirty, clean) and on whether the weapon is suppressed. Foul feeds the malfunction chance and, past 60, adds Disp.
   - Affects: `Rel`, `Disp`, `Vel` (slightly). Tags: `foul`, `dirty-ammo`, `suppressed`.
   - UI: A grime meter on the weapon inspection screen, and visible soot on the 3D model. The tooltip reads "Fouling 62: +9% jam chance. Clean at a bench."

6. **Cleaning and Lubrication**
   - Rule: Cleaning reduces Foul over time, at the cost of an action timer. Lube lowers friction malfunctions but attracts dust and mud. A good lube trades off against a hot-weather "burn-off" effect.
   - Affects: `Rel`, `Foul`, dust/mud susceptibility. Tags: `lube-wet`, `lube-dry`.
   - UI: A lube selector with a two-line tradeoff blurb. Example: "Wet lube: -30% friction jams, +40% dust pickup."

7. **Part Wear and Durability**
   - Rule: Each part (barrel, bolt, springs, trigger, rails) has its own `Cond`. Wear per shot is a base value times modifiers (Heat, Foul, +P, material). At 50% there is a small penalty, at 25% a large one, and at 0% the part fails.
   - Affects: Part `Cond`, `Rel`, `Disp`. Tags: `wear`, per-part material tags.
   - UI: An exploded-view silhouette that tints each part green, amber, or red, with a "Weakest link" callout.

8. **Weakest-Link Reliability**
   - Rule: Overall `Rel` is not an average. It is the worst part's `Rel` blended with a small weight on the second-worst. One worn spring can drag down an otherwise pristine gun.
   - Affects: `Rel`. Tags: `wear`.
   - UI: A single "Reliability" number with an underlined culprit part. Clicking the number opens the part breakdown.

9. **Break-In Period (rare quirk)**
   - Rule: New parts have a short break-in window where `Rel` is slightly worse and `Wear` rate is higher, then both improve to a small bonus. Swapping a part resets only that part's window.
   - Affects: `Rel`, `Wear`. Tags: `new-part`, `match-grade`.
   - UI: A "Breaking in: 120 rounds left" chip on the part.

---

### B. Malfunctions

10. **Malfunction Taxonomy**
    - Rule: Game-level types are Failure to Feed, Failure to Fire, Failure to Eject, Stovepipe/Jam, Double Feed, Squib (weak round), and Parts Failure. Each type has its own cause weights. For example, magazines drive Feed, ammo drives Fire/Squib, and Foul and Heat drive Eject.
    - Affects: `Rel`, uptime. Tags: `malf-feed`, `malf-fire`, `malf-eject`.
    - UI: A distinct icon and sound per type, plus a one-sentence cause line in the toast.

11. **Clearing Actions**
    - Rule: Each malfunction has a matching clear action (tap-rack, rack-and-reload, pull the mag, field strip). Using the wrong action wastes time. A guided "Immediate Action" prompt can be turned on in accessibility settings.
    - Affects: Time-to-clear, stress meter. Tags: `skill`, `training`.
    - UI: A radial prompt showing the correct action, with a faint hint on first occurrence.

12. **Squib and Barrel Obstruction (rare)**
    - Rule: A weak round has a small chance of leaving a projectile lodged. Firing the next round without checking triggers a high-damage parts failure. The player must run a "Check bore" action when a shot sounds or feels wrong.
    - Affects: Barrel `Cond`, safety. Tags: `malf-fire`, `weak-load`.
    - UI: A "Weak report" audio and haptic cue, and a persistent "CHECK BORE" prompt that blocks firing until acknowledged.

13. **Stress-Induced Fumble**
    - Rule: Under pressure (low health, timers, multiple enemies), clearing a malfunction takes longer and a wrong-action chance appears. Training perks and drills reduce both.
    - Affects: Time-to-clear. Tags: `stress`, `skill`.
    - UI: A clock ring on the clear prompt, with a "Stressed: +0.6s" note.

14. **Auto Cycling Stress (full-auto and burst)**
    - Rule: Sustained automatic fire multiplies Heat and Foul gain and adds a runaway-wear penalty, so the weapon degrades faster in long bursts than in the same round count spaced out.
    - Affects: `Heat`, `Foul`, `Wear`. Tags: `auto`, `burst`, `semi`.
    - UI: A "Sustained fire penalty" chip appears after N seconds of continuous firing.

---

### C. Ammo Interactions

15. **Ammo Mixing in Magazines**
    - Rule: Each round in a mag keeps its own type. The next round fired uses its own stats. Mixed loads cause point-of-impact shifts and, if power levels differ, cycling problems, since the action is tuned to one power band.
    - Affects: `Disp`, `Vel`, `Rel`. Tags: `ammo-mix`, `tracer`, `AP`, `subsonic`.
    - UI: The magazine UI shows a colored pip strip per round. A chip warns "Mixed loads: -6% cycling reliability, impact shift between rounds."

16. **Tracer and Loading Order**
    - Rule: Tracers are a visible aid but they burn dirtier, add `Foul`, and reveal the shooter's position. Every Nth-round pattern (for example every 5th) is a selectable loading preset.
    - Affects: `Foul`, `Visibility`, `Snd`. Tags: `tracer`, `signature`.
    - UI: A pattern picker with a live "Revealed" icon preview for enemies.

17. **Overpressure (+P) vs Durability**
    - Rule: +P rounds raise `Vel` and `Rec`, but apply a wear multiplier (x1.5 to x3 depending on tier) to the barrel, bolt, and springs. Guns tagged `light` or `tuned` take more extra wear, and `heavy-duty` parts take less.
    - Affects: `Vel`, `Rec`, `Wear`, `Rel`. Tags: `+P`, `+P+`, `heavy-duty`, `light`.
    - UI: The ammo tooltip carries a red up arrow on `Vel` and a durability warning. Example: "+P: +12% velocity, 2x part wear. Your Bolt Carrier Mk2 is rated for standard only."

18. **Part Pressure Ratings**
    - Rule: Each part has a rating tier (Standard, +P, Heavy). Firing ammo above the rating of any part adds a failure chance per shot on that part, not just wear. Matching ratings across parts is the player's fitting puzzle.
    - Affects: Parts failure chance. Tags: `rating-std`, `rating-+P`, `rating-heavy`.
    - UI: The loadout screen puts a rating badge on every part, and a mismatch is flagged with a red "Underrated" label.

19. **Subsonic Ammo in Non-Suppressed Guns**
    - Rule: Subsonic rounds lower `Vel` and drop `Rec`, but in guns not tuned for them (for example, gas-operated) they often fail to cycle. They also give weaker damage and shorter effective range. Without a suppressor, they are still loud, so the stealth benefit is mostly lost.
    - Affects: `Rel` (cycling), `Vel`, damage, `Snd`. Tags: `subsonic`, `gas-op`, `manual-op`, `suppressed`.
    - UI: A "Weak cycling" chip on the gun, plus "Subsonic gives little stealth benefit without a suppressor" in the ammo tooltip.

20. **Ammo Quality and Lot Variance (rare quirk)**
    - Rule: Ammo has a hidden lot quality drawn when found or purchased. Bad lots have higher dud and squib chances. Inspection (a perk or tool) reveals the lot grade before use.
    - Affects: `Rel`, `Disp`. Tags: `lot-good`, `lot-poor`, `surplus`, `match`.
    - UI: A hidden "?" lot icon that becomes a letter grade after inspection, plus a "Duds: 1 in 40" hint.

21. **Ammo Temperature Effect**
    - Rule: Ammo carried in extreme cold or left in a hot chamber changes `Vel` slightly. A round sitting in a Hot chamber for too long raises the cook-off risk (see item 3).
    - Affects: `Vel`, impact point. Tags: `cold`, `hot`.
    - UI: A small thermometer on the ammo pouch, and a "Cold ammo: -3% velocity" chip.

---

### D. Weather and Terrain

22. **Dust**
    - Rule: Dust builds up on exposed parts, faster in dry or windy zones and when the gun is wet-lubed. It raises feed and eject malfunction odds and fogs optics lenses.
    - Affects: `Rel`, optic clarity. Tags: `dust`, `open-ejection`, `sealed`.
    - UI: A dust overlay on the weapon model and a screen-edge haze. The tooltip reads "Dusty: +12% jam chance. Cover ports or wipe down."

23. **Mud and Water Ingress**
    - Rule: Dropping, sliding, or wading with the gun adds Mud. Mud raises malfunction odds sharply until cleared and blocks muzzle function if the barrel is submerged (firing with a blocked barrel is an obstruction event). Sealed parts and muzzle covers reduce the effect.
    - Affects: `Rel`, barrel safety. Tags: `mud`, `water`, `muzzle-cover`, `sealed`.
    - UI: A "Fouled with mud" toast with a quick "Wipe and clear" action. A muzzle cover icon appears on the HUD if equipped.

24. **Rain and Wetness**
    - Rule: Rain wets the gun, slowly reducing optic clarity, accelerating corrosion of unprotected parts, and speeding barrel cooling. Water droplets on lenses are cleaned with a wiping action.
    - Affects: Optic clarity, `Wear` (corrosion), cooling. Tags: `rain`, `corrosion`, `coated`.
    - UI: Droplet effects on the scope, and a "Rain: cooling +30%, corrosion risk +" tooltip.

25. **Cold, Ice, and Snow**
    - Rule: In extreme cold, lube can thicken (raising friction malfunction chance unless a cold-weather lube is used), and metal parts become more brittle (small parts-failure bump). Snow in the muzzle behaves like mud.
    - Affects: `Rel`, parts failure. Tags: `cold`, `lube-arctic`.
    - UI: A snowflake chip with "Cold: standard lube thickens, +10% jam chance."

26. **Heat and Desert Conditions**
    - Rule: Ambient heat slows cooling and raises baseline Heat, while dust is more common. Mirage appears over hot barrels (see item 32).
    - Affects: Cooling rate, `Heat`, optics. Tags: `desert`, `heat-sink`.
    - UI: The weather HUD lists "Ambient 41C: cooling -35%".

27. **Corrosion and Storage (rare quirk)**
    - Rule: Guns left wet or unmaintained between missions accumulate corrosion, a slow `Cond` loss that does not show until it crosses a threshold. A "Maintain" step in the Armory fully resets it.
    - Affects: Part `Cond`. Tags: `corrosion`, `coated`, `stainless`.
    - UI: A rust icon appears in the Armory with a "Needs maintenance" badge once the threshold is crossed.

---

### E. Optics and Visibility

28. **Day and Night Reticle Brightness**
    - Rule: Illuminated reticles have an adjustable brightness. In bright light a dim reticle washes out, and at night a bright reticle causes glare and (with NV) blooms.
    - Affects: Aim clarity, `Visibility`. Tags: `illuminated`, `NV-compatible`.
    - UI: A brightness slider with an auto-suggest. A "Too bright for night" warning appears on the reticle.

29. **Night Vision (NV) Interactions**
    - Rule: NV amplifies light but is washed out by muzzle flash and bright lights, causing a short whiteout after firing unflashed guns. A flash hider or suppressor reduces the whiteout. Lasers designed for NV are visible only through NV.
    - Affects: Visibility, aim recovery time. Tags: `NV`, `flash-hider`, `suppressed`, `IR-laser`.
    - UI: A whiteout meter and a note: "Muzzle flash washes out NV for 0.8s. Flash hider cuts this by 60%."

30. **Thermal Optics**
    - Rule: Thermal shows heat differences. Hot barrels and suppressors glow, which both helps the shooter find targets and gives enemy thermal users a clear view of the player's weapon. Rain and fog reduce range, and glass or water blocks the view.
    - Affects: Detection, `Visibility`. Tags: `thermal-optic`, `heat-signature`.
    - UI: A "Heat signature" icon on the shooter's HUD shows how visible they are to thermal. Weather chips list range loss.

31. **Optic Lens Fog and Dirt**
    - Rule: Condensation forms when moving quickly between temperature zones. Dirt and droplets reduce clarity. Anti-fog and lens covers remove the effect at a small cost in readiness time.
    - Affects: Optic clarity. Tags: `fog`, `lens-cover`, `anti-fog`.
    - UI: A fogged-lens overlay with a "Wipe" prompt.

---

### F. Suppressor and Signature

32. **Suppressor Heat and Mirage**
    - Rule: A suppressor heats quickly and creates heat shimmer (mirage) in front of the sight, which blurs the sight picture during long strings. It also adds Foul. Cooling covers, wraps, and pauses reduce mirage.
    - Affects: Aim clarity, `Foul`, `Heat`, `Visibility` (thermal). Tags: `suppressed`, `mirage`, `heat-wrap`.
    - UI: A shimmer effect over the sight and a "Mirage: -15% sight clarity" chip.

33. **Suppressor Backpressure and Cycling**
    - Rule: Suppressors alter gas flow in gas-operated guns, raising Foul and Rec in the action and (for some designs) bolt speed. Adjustable gas settings can offset this. Settings tuned for suppressed use perform worse unsuppressed.
    - Affects: `Rel`, `Rec`, `Foul`. Tags: `suppressed`, `adjustable-gas`, `gas-op`.
    - UI: A gas setting selector with notes: "Suppressed setting: cleaner action, +8% jam chance if unsuppressed."

34. **Suppressor Wear (baffle life)**
    - Rule: The suppressor has its own durability pool. +P, full-auto, and fouling shorten it. At low `Cond`, sound reduction drops in steps.
    - Affects: `Snd`, suppressor `Cond`. Tags: `suppressed`, `baffle`, `+P`, `auto`.
    - UI: A "Suppression 78%" gauge, with a breakpoint at which the sound cone icon visibly grows.

35. **Muzzle Flash and Signature**
    - Rule: Flash is its own visibility stat, separate from sound. It is worse at night, with short barrels, and with +P. Flash hiders reduce it. Suppressors reduce both flash and sound, but add Heat signature (item 30).
    - Affects: `Visibility`, NV whiteout. Tags: `flash`, `flash-hider`, `short-barrel`.
    - UI: A "Signature" widget with three bars (Sound, Flash, Thermal) that updates live with each part.

---

### G. Stability and Handling

36. **Sling Stability**
    - Rule: A properly adjusted sling gives a small steadiness bonus when aiming, if worn in the matching carry configuration. A poorly matched sling or an unattached one gives none, and a heavy sling can snag while moving.
    - Affects: Sway, `ADS time`. Tags: `sling`, `carry-mode`.
    - UI: A "Sling-assisted: -10% sway" chip while it applies, with a gray "No sling bonus" chip when the stance does not qualify.

37. **Bipod Stability**
    - Rule: A deployed bipod on a stable surface greatly reduces sway and recoil, but a poor surface (mud, ledge edge, loose ground) reduces or voids the bonus. Deploying and stowing take time, and moving with it deployed is blocked.
    - Affects: Sway, `Rec`, `Disp`. Tags: `bipod`, `prone`, `surface`.
    - UI: A ground quality indicator at the bipod feet (green, amber, red) with "Bipod on soft ground: only half the stability bonus."

38. **Weight, Stamina, and Sway**
    - Rule: Heavier loadouts tire the player faster, increasing sway after sprinting or long holds. A recovery timer returns steadiness. Perks and certain attachments, like a vertical grip, offset this.
    - Affects: Sway, stamina. Tags: `heavy`, `grip`, `stamina`.
    - UI: A breath/steady meter beside the reticle, plus "Winded: +25% sway for 3s."

39. **Barrel Length and Cooling Tradeoff**
    - Rule: Shorter barrels are lighter and handle faster but lose `Vel`, gain muzzle flash, and heat and foul quicker. Heavy barrels hold Heat longer but cool slowly after reaching the Hot threshold.
    - Affects: `Vel`, `Heat`, `Visibility`, handling. Tags: `short-barrel`, `heavy`, `fluted`.
    - UI: A barrel comparison card showing the tradeoffs in four icons (velocity, flash, heat, handling).

---

### H. Cross-System Interactions and Rare Quirks

40. **Stacking Cap and Priority**
    - Rule: Reliability modifiers stack additively inside a category (Environment, Ammo, Parts, Maintenance), and categories multiply. Total malfunction chance is capped at 60%, and Parts Failure chance is tracked separately so the player is never stuck in an unwinnable loop.
    - Affects: `Rel`. Tags: all.
    - UI: A "Reliability breakdown" view with four category bars and a final number.

41. **Compound Failure Warning ("Perfect Storm")**
    - Rule: If three or more negative states stack (for example Hot, Dusty, Mixed Ammo), a Perfect Storm flag appears and the game guarantees a visible warning at least a few seconds before a malfunction becomes likely, so failures read as foreseeable.
    - Affects: UX, `Rel`. Tags: `warning`.
    - UI: A pulsing weapon outline and a "Multiple issues: failure likely" prompt, with a one-click "Fix top issue" suggestion.

42. **Rare Quirk Roll: "Lemon" and "Golden" Parts**
    - Rule: Rarely, a crafted or looted part rolls a hidden quirk. A Lemon has a permanent small `Rel` penalty. A Golden part has a small bonus. Quirks are revealed after a break-in period or by a workshop inspection.
    - Affects: Part `Rel`. Tags: `lemon`, `golden`, `quirk`.
    - UI: A mystery "?" tag that resolves into a named quirk with a flavor line and a numeric effect.

43. **Preview, Simulation, and Range Test**
    - Rule: The Range lets players run a stress test (fixed round string) under chosen environment presets. It outputs average Heat, Foul, malfunction counts, and part wear, so the player can compare builds before a mission.
    - Affects: Player knowledge only. Tags: `testing`.
    - UI: A "Stress Test" button with presets (Desert, Rain, Cold, Mixed Ammo) and a report card with a clear "Weakest Link" summary and suggested fixes.

---

**Implementation notes**
- Keep every modifier data-driven (tag in, number out) so new parts and ammo can plug in without new code.
- Expose all hidden rolls (lot quality, quirks, break-in) only through in-world inspection, never as raw numbers before reveal.
- Use fixed color language everywhere: red for risk, amber for penalty, blue for cooling and stability, green for bonus.

---

## 0. Shared vocabulary
**Stats:** VEL (muzzle speed), RNG, ACC, REC (felt recoil), CLIMB (muzzle rise), HND (handling), ADS, SWAY, WT, BAL (balance point), RPM, REL (reliability), FOUL (fouling rate), REPORT (noise tier 1-5), CRACK (supersonic flag), FLASH, BLAST (backblast), CHK (cheek weld), HEAT, CON (concealment), LEGAL (fictional class rating).
**Tags:** `Hush`/`Std`/`Hot` (ammo power), `Clean`/`Dirty`, `Sub`/`Super` (vs. the sound threshold), `Direct`/`Piston`/`Blowback` (gas type), `Mount-A/B/QD` (muzzle mounts), `Well-X/Y/Z` (mag standards), `Slots` (rail units).
**Resolution order:** receiver class and standards, then barrel, then ammo, then gas, then muzzle stack, then optics and stock, then weight and balance, then final caps. Every item below writes into a stat waterfall the UI can show.
**Global caps:** diminishing returns on stacked bonuses, plus a REL floor of 5% so no build is a guaranteed brick.

---

## A. Barrel x Ammo x Suppressor

1. **Barrel Sweet Spot.** Each ammo has an `Optimal Length` band. Below it, VEL and RNG drop and FLASH and REPORT rise. Above it, VEL gains flatten while WT and HND worsen. *Affects:* VEL, RNG, FLASH, REPORT, WT, HND. *UI:* a barrel-length slider with a shaded "sweet spot" band for the loaded ammo, and a live VEL readout.

2. **Sound Threshold.** Each ammo has a base VEL. If final VEL is under the threshold, the round is `Sub` and CRACK is off. If over, `Super` applies and CRACK is on, which sets a REPORT floor that suppressors can't lower. *Affects:* CRACK, REPORT, detection radius. *UI:* a speed bar with a labeled sound-threshold line and a marker for the current build. A tooltip reads "Crack remains: a suppressor can't hide this."

3. **Barrel Trim Flips Class.** Shortening a barrel can push VEL across the threshold. A `Std` load on a short barrel may drop to `Sub` and lose its CRACK. A `Hot` load on a long barrel may exceed it. *Affects:* CRACK, VEL, REPORT. *UI:* a warning chip, "This change makes the load Subsonic/Supersonic," with before and after previews.

4. **Hush Load Penalty.** `Hush` ammo has low VEL, low REC, low REPORT, and low cycling energy. *Affects:* REPORT, REC, VEL, RNG, damage falloff. *UI:* ammo card with a "Quiet, weak, needs a tuned gas setting" badge and a damage-falloff graph.

5. **Hot Load Stress.** `Hot` ammo adds VEL and damage, and raises REC, FLASH, HEAT, FOUL, and part wear. *Affects:* VEL, REC, HEAT, FOUL, durability. *UI:* a red wear meter, "Shortens barrel/receiver life," and a per-part wear forecast.

6. **Suppressor Noise Reduction.** A suppressor lowers REPORT by N tiers, scaled by its volume rating and the muzzle pressure of the load. Short barrels leave more residual noise. *Affects:* REPORT, FLASH, CON. *UI:* a before/after noise ladder. A line reads "Short barrel: more pressure at the muzzle, so less benefit."

7. **Suppressor Without Hush.** A suppressor on a `Super` load cuts REPORT but can't clear CRACK. *Affects:* REPORT floor, detection radius. *UI:* a split meter showing "muzzle blast reduced" and "crack unchanged."

8. **Suppressor Mass.** A suppressor adds WT and moves BAL forward, which hurts HND and SWAY. It adds no VEL by default. *Affects:* WT, BAL, HND, ADS, SWAY, length. *UI:* a balance-point dot that slides forward, with ADS time shown in ms.

9. **Zero Shift.** Mounting or removing a muzzle device or suppressor causes a small POI shift. The "Re-zero" action costs time and range-day ammo. *Affects:* ACC (temporary). *UI:* a "Zero: off by X" badge with a one-click range-day prompt.

10. **Heat Shimmer.** Sustained fire with a suppressor builds HEAT. Past a threshold, mirage obscures high-magnification optics until it cools. *Affects:* HEAT, optic clarity, ACC. *UI:* a heat gauge, and an optic overlay that wobbles when HEAT is high.

---

## B. Gas System x Ammo x Suppressor

11. **Power Band.** Each gas system has an energy band it cycles reliably within. A `Hush` load below the band risks failure to cycle. A `Hot` load above it risks over-gassing, which gives high RPM, extra REC, and wear. *Affects:* REL, RPM, REC, wear. *UI:* a band chart with an ammo-energy marker. Green means in band, amber means edge, red means out of band.

12. **Adjustable Gas.** A gas regulator lets the player shift the band, at the cost of one slot and extra WT. The tradeoff is cycle reliability against REC and FOUL. *Affects:* REL, REC, FOUL, RPM. *UI:* a labeled slider, "Less gas: softer, may stall. More gas: harder, dirtier."

13. **Suppressor Backpressure.** A suppressor raises backpressure, so the system cycles harder. It adds RPM and REC, a gas-to-face effect, and heavy FOUL on `Direct` systems. `Piston` systems take less FOUL but more part wear. *Affects:* RPM, REC, FOUL, REL. *UI:* a "Backpressure" arrow on the gas diagram. A face-gas icon shows for `Direct`.

14. **Dirty Ammo x Suppressor x Gas.** FOUL accumulates as `ammo_dirt x suppressor_mult x gas_type_mult x rounds_fired`. Past thresholds REL steps down. *Affects:* FOUL, REL, cleaning interval. *UI:* a fouling bar with notches at "Gritty," "Sluggish," and "Stoppages," plus rounds-until-next-step.

15. **Gas Length x Barrel Length.** Each barrel has a gas-port position class (Short/Mid/Long). A gas system must match it, or it gets a `Timing Mismatch` penalty to REL and REC. *Affects:* REL, REC, HND. *UI:* the mismatch is flagged in the parts list with an "Incompatible timing" warning and a suggested fix.

16. **Blowback Weight Check.** `Blowback` systems need enough bolt mass for the load. Too light with `Hot` ammo gives harsh REC and wear. Too heavy with `Hush` ammo gives a failure to cycle. *Affects:* REL, REC, WT. *UI:* a bolt-weight meter with a "Recommended for this ammo" bracket.

17. **Buffer/Spring Tuning.** Heavier buffers or springs cut RPM and felt REC but demand more gas energy. Lighter ones do the reverse. *Affects:* RPM, REC, REL. *UI:* a single "Soft - Hard cycling" dial with two linked readouts.

---

## C. Magazine x Receiver Standards

18. **Mag-Well Match.** A receiver exposes one `Well-X/Y/Z` tag, and a magazine fits only matching tags. A mismatch is blocked and shown in red. *Affects:* compatibility. *UI:* a mag icon with a lock and the text "Needs Well-Y. This receiver is Well-X," with a list of compatible mags.

19. **Adapter Parts.** An adapter allows cross-standard fit. It costs REL, a slot, bulk, and sometimes reload speed. *Affects:* REL, reload speed, WT. *UI:* an amber "Adapted fit" tag with a tooltip listing the exact penalties.

20. **Feed Geometry x Ammo.** Ammo has a case-profile tag, and mags have a feed-lip profile. A mismatch causes `Feed Hiccups` (jam chance up) even in a matching well. *Affects:* REL, jam rate. *UI:* an ammo-fit badge on the mag card, "Perfect / Tolerated / Poor," with the jam-chance delta.

21. **Capacity x Handling.** Long mags and drums add WT, reduce prone stability, and cut ADS speed and mobility. Short mags reduce reload frequency but raise it per fight. *Affects:* capacity, HND, ADS, reload cadence, prone stance. *UI:* a capacity versus handling scatter plot with the current build as a dot.

22. **Max-Load Stiffness.** Rated capacity can bind in cheap mags. Loading to the limit adds jam chance, while "Load -1" removes it. *Affects:* REL, capacity. *UI:* a "Load -1" toggle in the loadout screen, with the REL change shown beside it.

---

## D. Optic x Stock Height x Rail Space

23. **Cheek Weld Height.** CHK depends on the gap between sightline height (receiver rail + mount + optic) and stock comb height. A big gap gives "floating head," with ACC and ADS speed penalties. *Affects:* CHK, ACC, ADS, SWAY. *UI:* a side-profile diagram with the sightline, comb, and gap, and a good/poor weld readout.

24. **Adjustable Comb.** An adjustable comb widens the CHK band and costs WT and a slot. *Affects:* CHK, WT. *UI:* a comb-height slider with a live weld indicator.

25. **Riser/Low Mount.** Mounts and risers shift sightline height in steps. The recommended choice is the one that lines up with the stock, which the UI highlights. *Affects:* CHK, sightline, optic fit. *UI:* a "Recommended mount" star on the mount that fixes the weld gap.

26. **Eye Relief x Length of Pull.** Each optic has an eye-relief window, and the optic's rail position plus stock length of pull decide where the eye lands. Outside the window you get vignette, a smaller field of view, and a slower ADS. *Affects:* FOV, ADS, comfort. *UI:* an eye-relief ruler with a green zone and a head marker, plus a "Move optic forward/back" hint.

27. **Rail Slot Budget.** Rails have a fixed `Slots` count. Optics, magnifiers, lights, and lasers each take slots, and anything over budget is blocked. *Affects:* attachment availability. *UI:* a rail strip with colored slot blocks and a red "No room" ghost on overflow.

28. **Optic Stack Conflicts.** A magnifier or flip-to-side mount needs a free neighbor slot and a compatible optic pairing. *Affects:* optic stack, CON. *UI:* a stack preview showing the paired optics' combined field of view and zoom.

29. **Backup Sights.** Backup sights fit only where slots and sightline clear. Co-witness quality depends on the sightline gap. *Affects:* backup sight use, ACC. *UI:* a "Co-witness: Good / Offset / Blocked" tag.

---

## E. Muzzle Device x Suppressor Stacking

30. **Single Muzzle Slot.** A barrel has one `Mount-A/B/QD` slot. A suppressor needs a compatible mount or adapter, and a muzzle device and a suppressor can't both attach unless the suppressor mounts on top of it (the "Over-mount" tag). *Affects:* compatibility. *UI:* a muzzle diagram with a mount-type label and an "Over-mount available" prompt.

31. **Redundant Flash Hider.** A flash hider under a suppressor adds no FLASH benefit and still costs WT. *Affects:* WT, FLASH. *UI:* a "Redundant" label in gray, with an "Auto-remove?" suggestion.

32. **Brake/Compensator Under Suppressor.** A brake or compensator reduces CLIMB and REC. Under a suppressor the effect is cut to half, and BLAST goes to the shooter's sides. *Affects:* REC, CLIMB, BLAST. *UI:* a split bar showing "Reduced by suppressor," and a note for prone or cover shots.

33. **Blast Dust.** Brakes kick up dust when prone or near walls, which blinds your own aim. Suppressors reduce the effect. *Affects:* visibility, BLAST. *UI:* a "Dust cloud" icon on the muzzle chip, with a "Not while suppressed" note when applicable.

34. **Integral Barrel Can.** An integrally suppressed barrel takes the muzzle slot, fixes barrel length, and doesn't allow the muzzle stack. Its REPORT bonus is fixed and its WT is front-biased. *Affects:* barrel choice, REPORT, WT. *UI:* an "Integral" tag with locked muzzle-slot art.

---

## F. Weight x Handling x Recoil

35. **Total Mass and Balance.** WT sums every part. BAL is the weighted center of the parts, and a forward BAL increases hold-steady and lowers swing speed, while a rear BAL does the opposite. *Affects:* HND, ADS, SWAY, REC. *UI:* a silhouette with a balance dot and a "Front-heavy / Neutral / Rear-heavy" label.

36. **Felt Recoil Formula.** Felt REC is roughly `impulse / mass`, adjusted by muzzle device, buffer, stock pad, and player STR. *Affects:* REC, CLIMB, follow-up shot time. *UI:* a waterfall chart from raw impulse to felt REC, with each part's contribution.

37. **Weight Sweet Spot.** Light builds are fast but kick hard, and heavy builds are steady but slow. The best HND is a middle band set by player STR. *Affects:* HND, REC, stamina. *UI:* a "Comfort band" on the WT bar, with a fatigue line past it.

38. **Counterweights.** Rear-weighted stocks or buffers can offset a heavy front. Any benefit is capped by the balance sweet spot, and past it you get "Tail-heavy." *Affects:* BAL, HND, WT. *UI:* a balance meter with a "Near-neutral" green zone.

---

## G. Brace vs Stock on Pistol Class

39. **Brace Bonus.** A brace gives a small SWAY and ADS bonus on `Pistol` class, with no CHK bonus and a short effective LOP. *Affects:* SWAY, ADS, CHK, class. *UI:* a "Brace: modest stability, keeps Pistol class" card.

40. **Stock Class Flip.** A true stock on a pistol receiver changes the class, for example Pistol to `Short Carbine`, which updates LEGAL rating, perks, and restrictions in the fictional charter. *Affects:* class, CHK, SWAY, LEGAL, CON. *UI:* a class-change preview modal listing every stat and rule that changes.

41. **Class by Tags, Not Names.** Class comes from receiver family, barrel length, overall length, and stock presence, so the same parts can land in different classes. *Affects:* class, LEGAL, perk eligibility. *UI:* a class badge with an "Why this class?" tooltip listing each tag that decided it.

---

## H. Class Change on Receiver Swap

42. **Swap Preview.** Swapping a receiver recomputes class and every compatibility check. Unfit parts go to a `Pending Tray` instead of being deleted. *Affects:* class, compatibility, all stats. *UI:* a before/after diff table, with "Keep / Re-slot / Store" actions.

43. **Chambering Lock.** A receiver family fixes its chambering. Mismatched barrels and ammo are flagged, and loaded ammo auto-unloads to inventory. *Affects:* ammo, barrel, mags. *UI:* a red chambering banner, "Ammo and barrel need X", with a one-click swap to matching parts.

44. **Carry-Over Wear and Mods.** Wear stays with each part, so a swap doesn't reset it. Receiver-specific mods are lost, and their refund is shown. *Affects:* durability, mods, economy. *UI:* a "Carried over / Lost / Refunded" list.

---

## I. Rare Quirks

45. **Heat-Soak Drift.** A very hot barrel shifts POI after long strings, and a cold bore also gives a small first-shot offset. *Affects:* ACC, HEAT. *UI:* a thermometer with "POI drift +X" text.

46. **Mixed Load Mismatch.** Loading `Hush` and `Hot` rounds in the same mag causes cycling inconsistency when the gas setting is tuned to only one. *Affects:* REL, REC. *UI:* a mag-contents bar with a mismatch warning.

47. **Case Slap.** Ejection direction versus optic offset or a left-handed shooter can cause face hits or blocked ejection. *Affects:* REL, comfort, ADS. *UI:* an ejection-arc diagram with a "Clear / Tight / Blocked" tag.

48. **Fold Clearance.** A folding stock may be blocked by a suppressor, long optic, or rail accessory when folded. *Affects:* fold, CON, carry length. *UI:* a folded ghost view with collisions marked in red.

49. **Weather Lube.** Cold, dust, or mud shifts the REL and FOUL curves, and different lubricants help in different conditions. *Affects:* REL, FOUL. *UI:* a weather chip with "Best lube" suggestions.

50. **Support Reach.** A long handguard with heavy front accessories raises the STR check for the support hand. Weak or tired players see more SWAY. *Affects:* SWAY, stamina. *UI:* a fatigue meter that fills while aiming.

51. **Soft Cap Warnings.** Stacked bonuses past a threshold show diminishing returns, and the UI states which stat is capped and by what. *Affects:* all stats. *UI:* a "Maxed out" icon beside capped stats.

---

## UI Conventions
- Every stat has a **waterfall tooltip** listing each part's +/- contribution.
- Every incompatibility has **three parts**: what's wrong, why, and a one-click fix.
- Use consistent color coding: green is good, amber is a tradeoff, red is a block.
- Interactions that change class, ammo, or noise tier get a **confirmation preview** first.
- Rare quirks appear as small icons that expand into full explanations, so they don't clutter the main view.

---

## Rare Quirks and Easter Eggs

### 0. Global Rules (so every quirk resolves predictably)
- **Stats:** DMG, ROF, RNG, STB (stability), HDL (handling), MAG, WGT, HEAT, NOISE, LUCK (hidden RNG bias).
- **Tags:** `Manufacturer:*`, `Class:*`, `Quirk:*`, `Cursed`, `Prototype`, `Legendary`, `Novelty`, `Sound:*`, `VFX:*`.
- **Resolution order:** base stats, then flat part mods, then set bonuses, then quirk perks and drawbacks, then conflict rules, then multipliers, then clamps. Every stat clamps to a floor and ceiling, and the UI shows when a clamp is hit.
- **Quirk stacking cap:** at most 3 active Legendary/Cursed effects per build. A 4th goes "dormant" (greyed out, tooltip "Too much personality").
- **Conflict priority:** Cursed > Legendary > Prototype > Set > Normal. Same-priority conflicts resolve by slot order, and the UI shows the winner.
- **Explain-everything rule:** every non-obvious modifier appears in a **Why?** panel as a ledger line with source icon, stat, and amount (e.g. "-8 STB: Mismatch Penalty (3 brands)").
- **Transparency tiers:** a quirk is shown as `???` until its trigger fires once. After that it is a permanent Codex entry. Cursed parts always warn on equip, but the exact drawback stays vague until triggered.

---

### 1. Legendary / Unique Parts
1. **The Overachiever (Barrel)**
   - Rule: +35% DMG and +RNG, but ROF is locked to the lowest ROF in the build.
   - Affects: DMG, RNG, ROF.
   - UI: Gold border plus "Legendary" banner. Text: "Hits like a freight train. Reloads like it's thinking about it."
2. **Grandfather's Spare (Receiver)**
   - Rule: Every 100 shots fired in a save file permanently adds +1% DMG, to a max of +25%. It resets if the part is swapped out.
   - Affects: DMG (persistent).
   - UI: Progress bar on the part card: "Seasoned: 37/100".
3. **Glass Cannon Mk. Ø (Frame)**
   - Rule: Doubles DMG and halves durability. At 0 durability the part shatters into a junk item.
   - Affects: DMG, DUR tag `Fragile`.
   - UI: Cracked-glass shader plus a red durability pip that pulses.
4. **Whisper-in-a-Bottle (Muzzle)**
   - Rule: NOISE becomes 0, but each kill within 10 s adds +10 NOISE (stacking), then NOISE resets.
   - Affects: NOISE, event-driven.
   - UI: A noise meter that visibly "holds its breath" in the HUD.
5. **The Unfinished Draft (Stock)**
   - Rule: Takes any one stat and copies the highest stat on the build into it, then disables the highest stat's perk.
   - Affects: Any (player-chosen via dropdown).
   - UI: Preview diff before confirming: "Copy [X] into [Y]? You lose Z."
6. **Lucky Penny Sight**
   - Rule: +15 LUCK. Crits are 2x more frequent, but any miss streak of 5 or more cancels the bonus for the encounter.
   - Affects: LUCK, crit rate.
   - UI: A coin that flips on the scope reticle. Heads means active, tails means cancelled.

### 2. Cursed / Jinxed Parts
7. **Hex-Coil Trigger (Cursed)**
   - Rule: +20% ROF. Every 7th shot is a dud (no damage, a comedic "pft" sound).
   - Affects: ROF, DMG consistency.
   - UI: Purple smoke. Tooltip: "Something is wrong with every seventh one."
8. **Mirror Mag (Cursed)**
   - Rule: +50% MAG, but 5% of reloads load the mag backwards. That reload takes twice as long and plays a goofy animation.
   - Affects: MAG, reload time.
   - UI: Reversed text on the card. Flavor: "Uses what it likes."
9. **Debt Collector (Cursed)**
   - Rule: Equipping grants +40 currency now. Each mission costs 5% of earnings until the part is destroyed or paid off (200).
   - Affects: Economy.
   - UI: A visible "Owed: 160/200" tag in the build summary. Cannot be hidden.
10. **Bad Omen Scope (Jinxed)**
    - Rule: The first shot at each new target has -50% accuracy. After that the part gives +30% accuracy to the same target.
    - Affects: Accuracy, STB.
    - UI: A black cat icon crosses the reticle on first shot. Tooltip: "Warm-up required."
11. **Sticky Fingers Grip**
    - Rule: HDL +25, but swapping weapons takes 3x longer. A small chance of the weapon "refusing to let go".
    - Affects: HDL, swap time.
    - UI: A gum-stringing VFX plus a "refuses to be dropped" toast.

### 3. Parts That Conflict Hilariously
12. **Two Captains, One Ship**
    - Rule: Two parts tagged `Authoritative` in one build cause "Argument" every 10 s, with 2 s of weapon lockout while a speech bubble fight plays.
    - Affects: Uptime (tag `Authoritative`).
    - UI: Comic dialogue bubbles above the gun. The Why? panel lists "-2 s uptime per 10 s".
13. **Silent Boom**
    - Rule: A `Silenced` muzzle plus a `Bombastic` barrel makes NOISE read 0 while the screen shake and VFX are maxed. Enemy AI hears nothing but players get sensory overload.
    - Affects: NOISE, VFX intensity.
    - UI: Banner "Quiet. Very quiet. Loud." plus a muted-audio indicator.
14. **Extra-Strength Everything**
    - Rule: Stacking 3+ `Heavy` parts pushes WGT over the carry limit. Past it, HDL goes negative and the gun drags on the floor for movement.
    - Affects: WGT, HDL, movement speed.
    - UI: A comedic wheelbarrow icon replaces the gun-hold icon. Tooltip: "Maybe get a trolley."
15. **Opposites Attract**
    - Rule: A `Cold` part plus a `Hot` part cancel each other's HEAT effects, but produce a "Lukewarm" buff of +10 STB and a harmless puff of steam.
    - Affects: HEAT, STB.
    - UI: A thermometer pointing to the middle with a happy face.

### 4. Set Bonuses (Matching Manufacturer)
16. **Halvorn Works 3-set: "Over-Built"**
    - Rule: 3 matching Halvorn parts give +20 durability, -5% ROF. 5 parts also give immunity to `Fragile` penalties.
    - Affects: DUR, ROF.
    - UI: A set-ring around the part icons. Tooltip: "(3) Tough. (5) Tougher."
17. **Kestrel-Vane 3-set: "Aerodynamic"**
    - Rule: 3 parts give +15% movement speed while aiming and +5 HDL. 5 parts give a free "dash-reload".
    - Affects: HDL, movement.
    - UI: A feather icon animates on completion.
18. **Ombra Foundry 4-set: "Shady Dealings"**
    - Rule: -50% NOISE and shots deal +20% DMG from behind. All 5 parts remove the DMG penalty at long range.
    - Affects: NOISE, positional DMG.
    - UI: The set ring glows only in shadow. Tooltip includes "(Rare effect, found only in dim areas)".
19. **Piston & Pine 3-set: "Hearth & Home"**
    - Rule: Passive health regen near placed campfire props. Full 5-set also gives a warm sound palette.
    - Affects: Utility, Sound:Warm.
    - UI: A tiny cabin icon plus crackle audio preview.
20. **Rainbow Set (all five manufacturers, one each)**
    - Rule: Overrides the mismatch penalty with "Variety Pack": +5 to every stat, and all VFX colors cycle.
    - Affects: All stats, VFX.
    - UI: A rainbow ring. Banner: "Surprisingly Balanced."

### 5. Mismatched-Parts Penalties
21. **Brand Clash**
    - Rule: 3 or more manufacturers in one build gives -3 STB per extra brand beyond 2. It is waived by the Rainbow Set (see #20).
    - Affects: STB.
    - UI: Yellow warning triangle plus the Why? line "-3 STB (3 brands)".
22. **Wrong-Size Parts**
    - Rule: `Class:Heavy` parts on a `Class:Light` frame give -15 HDL and "Wobbly" visuals. The reverse gives -10% DMG and a "Lost in the Sauce" anim.
    - Affects: HDL, DMG, visuals.
    - UI: A size-mismatch glyph on the connection point.
23. **Mixed-Era Parts**
    - Rule: Vintage tag plus Futuristic tag causes "Anachronism": a 5% chance per shot that VFX swap to the wrong era (comedic).
    - Affects: Visual only, no stat change.
    - UI: A tiny clock with a "?" badge. Tooltip: "Purely cosmetic. Mostly."

### 6. Prototype Parts with Random Traits
24. **Prototype Rolls**
    - Rule: Prototype parts roll 1 positive and 1 negative trait at acquisition from weighted pools. Traits are visible only after the first mission.
    - Affects: Any stat (per trait).
    - UI: A "?" lab-beaker icon. After reveal, show roll tier (Meh/Good/Spicy).
25. **Re-roll Bench**
    - Rule: Spend scrap to re-roll one trait, 3 times max. The third re-roll can't match a previous result.
    - Affects: Economy, trait pool.
    - UI: A slot-machine animation. A "Lock" button holds the good trait.
26. **Unstable Prototype**
    - Rule: Stat values swing +/-10% every mission around a base.
    - Affects: All stats on that part.
    - UI: A wobble bar shows the current swing and past values.

### 7. Hidden Synergies and Discovery Unlocks
27. **Three of a Kind**
    - Rule: 3 parts sharing one hidden tag (e.g. `Rusty`) unlock a hidden "Patina" bonus: +10% DMG and a vintage visual.
    - Affects: DMG, VFX.
    - UI: Reveals as a Codex entry "Hidden Synergy discovered!" with the tag highlighted.
28. **Lullaby Barrel**
    - Rule: Hold the gun still for 30 s in the builder. It hums, unlocking the "Lullaby" firing sound and 5% less recoil visual.
    - Affects: Sound, tiny visual.
    - UI: A discovery toast "You found a secret." No stat shown, to keep the mystery.
29. **Order of Operations**
    - Rule: Installing parts in a specific slot order (A, then B, then C) gives a hidden "Careful Assembly" +5 STB. The order is cosmetic otherwise.
    - Affects: STB.
    - UI: Hint appears after 3 failed attempts: "The order matters. Sometimes."
30. **Konami Barrel**
    - Rule: Typing the classic input code on the builder screen unlocks a joke muzzle that fires confetti. DMG is 1.
    - Affects: Novelty, DMG.
    - UI: Fanfare plus an "Easter Egg" Codex tab entry.

### 8. Bugs-as-Features
31. **Infinite Reload Glitch**
    - Rule: Reloading during a certain animation frame gives a free instant reload, but only once per mission. It is "patched" in later versions.
    - Affects: Reload.
    - UI: A "Known Issue" tag. Dev note: "We call it tech."
32. **Floaty Bullet**
    - Rule: A projectile bug makes shots slow down at max range and then "drift" 2 s toward the nearest enemy.
    - Affects: RNG, accuracy.
    - UI: A bug icon and a tooltip "Intended behavior (pinky promise)".
33. **Negative Weight**
    - Rule: A part's WGT value goes below 0 (via exploit), making the gun slightly float. Total WGT clamps at 0.
    - Affects: WGT clamp.
    - UI: A balloon icon. Tooltip: "Clamped at zero. We checked."

### 9. Sound and Visual Effect Parts
34. **Cartoon Muzzle**
    - Rule: Changes the firing sound to a "bonk" and the VFX to a stars burst. No stat change.
    - Affects: Sound:Cartoon, VFX.
    - UI: A "Cosmetic Only" badge. Sound preview button.
35. **Cathedral Reverb Barrel**
    - Rule: Adds a 1 s echo tail to all shots. Enemy AI hear echoes as a second source, causing a 10% chance to investigate the wrong spot.
    - Affects: Sound, AI behavior.
    - UI: A waveform icon. Tooltip: "Confuses listeners."
36. **Neon Tracer Chamber**
    - Rule: Tracers become neon trails. +5 NOISE-equivalent visibility to enemies.
    - Affects: VFX, visibility.
    - UI: A neon tube icon plus a warning "Easier to spot."

### 10. Novelty Builds and Achievements
37. **Pocket Rocket (Tiny Gun)**
    - Rule: A build under a minimum total length triggers "Pocket Size": +20 HDL, -40% RNG, and a squeaky sound.
    - Affects: HDL, RNG, Sound.
    - UI: Banner "Smol." Achievement: **"Concealed Carry-On"**.
38. **The Longboi (Absurd Length)**
    - Rule: Stacking 4 or more barrel extenders over a threshold triggers "Bridge Builder": +60% RNG, -50% HDL, and the gun clips through walls visually.
    - Affects: RNG, HDL, visuals.
    - UI: Measuring-tape UI shows length. Achievement: **"Is That a Plank?"**
39. **Perfectly Mediocre**
    - Rule: Every stat within +/-1 of the midpoint triggers "Average Joe": +10% XP.
    - Affects: XP.
    - UI: A shrug emoji and the achievement **"Meh, It's Fine"**.
40. **Kitchen Sink**
    - Rule: Using 5 or more different manufacturers and 3 or more Quirks triggers "Chaos Agent": a random 1 of 10 temporary buffs each mission.
    - Affects: Random buffs.
    - UI: A dice icon. Achievement: **"What Even Is This?"**

---

### Interaction and Edge-Case Ledger
- **Cursed + Legendary on the same slot:** the Cursed drawback applies first, then the Legendary perk. The UI shows both in order, with a "Cursed first" tag.
- **Set bonus + Mismatch:** a set bonus counts only matching parts. Parts outside the set still count as separate brands for mismatch, so a 3-Halvorn plus 2 others build still takes Brand Clash.
- **Prototype + Set:** a Prototype part counts as its manufacturer for sets, but its random traits are not reduced by set bonuses.
- **Dormant quirks:** removing one quirk reactivates the first dormant quirk, in the order installed.
- **Clamps:** if a stat hits floor or ceiling, the Why? panel shows the full unclamped total with the final value ("-45 -> -20, floor reached").
- **Save/load safety:** any persistent counters (e.g. Grandfather's Spare) are stored per part instance, not per slot.
- **Discovery log:** every quirk, synergy and bug-feature gets a Codex page with a first-found date, conditions (once discovered), and a "mastery count".
- **Accessibility:** every sound-only or visual-only effect has the other channel as text. Flashing VFX have a reduce-motion setting.

---

## Rules Engine Edge Cases

**Conventions:** Slot = attachment point. Tag = rule label (e.g. `suppressible`, `heavy-frame`). Stat = number (Recoil, Handling, Range, Weight, Capacity, Cost). Rules resolve deterministically. Every result carries a reason trace the UI can read back. Fictional examples: Kestrel frame, Vanta barrel, Ember-S/Ember-L rounds, Halo rail.

### A. Part Graph and Swapping

1. **Parent swap with children**
   - Rule: Before a parent swap, the engine previews every child against the new parent. Children that fit stay. Children that don't are moved to a Tray (see 2) instead of being deleted.
   - Affects: Slot validity, all stats (recomputed), tags granted by lost children.
   - UI: A "Swap preview" lists kept parts (green), moved parts (amber) and stat deltas. Confirm or cancel. One-step undo restores everything.

2. **Orphan tray**
   - Rule: Displaced parts go to a temporary Tray, not the inventory. The player can re-seat them, auto-fit them, or discard them. Tray parts add no stats.
   - Affects: Stats (none from tray), Cost refund (applied only on discard).
   - UI: A tray strip under the build with "Fits: Halo rail, Slot 3" hints. A badge reads "2 parts unattached".

3. **Circular requires**
   - Rule: If A requires B and B requires A, both are valid when installed together, and neither installs alone. The engine treats the cycle as one bundle. Detection happens at data-validation time, not at runtime.
   - Affects: Slot validity, tags.
   - UI: Installing one half offers "Also add B?" as a single bundle. The tooltip reads "These two parts only work as a pair."

4. **Circular or mutual forbids**
   - Rule: A forbids B and B forbids A is the normal symmetric case. A forbids B with B silent is treated as symmetric. The engine always enforces the union of both directions.
   - Affects: Slot validity, tags.
   - UI: The blocked part is greyed with "Conflicts with: [Part A]". Clicking it offers "Replace A with this".

5. **Requires and forbids collision**
   - Rule: If a part's requirement is forbidden by the same part, or by another installed part, the part is unplaceable. The data linter rejects these at build time. Any that reach runtime show as "Unavailable" instead of crashing.
   - Affects: Slot validity.
   - UI: A "Why can't I?" link shows the full chain, e.g. "Needs Halo rail, but Kestrel-Slim blocks Halo rail".

6. **Multiple valid parents**
   - Rule: A part may declare several parent slots. When more than one is open, the engine uses a fixed priority: the player's last-used slot, then the slot with the lowest index. The part records which parent it chose, and it never silently re-parents.
   - Affects: Slot occupancy, stat-scope (parent-relative modifiers apply to the chosen parent only).
   - UI: Ghost previews highlight all legal slots. A small selector appears on the part card. The chosen parent is shown in the part's info panel.

7. **One part occupying two slots**
   - Rule: A multi-slot part holds a primary slot and one or more claimed slots. It counts once for stats and cost. Removing it frees all slots. If a claimed slot is already occupied, placement is blocked unless the player accepts displacing that occupant.
   - Affects: Slot occupancy, stats counted once, tag duplication.
   - UI: A linked outline spans both slots. The hover text reads "Uses 2 slots: Top rail + Side rail".

8. **Parts that remove slots**
   - Rule: A slot-removing part hides the slot and sends its occupant to the Tray. The removal is reversible, so removing the part restores the slot empty. Occupants are not restored automatically, unless the player used undo.
   - Affects: Slot count, stats of removed occupant, tags.
   - UI: A struck-through slot ghost reads "Slot disabled by [Part]". The swap preview lists the occupant that will move.

9. **Parts that add slots**
   - Rule: Added slots appear after the part is placed and are empty. When the part is removed, its added slots and their contents go to the Tray together.
   - Affects: Slot count, stats, tags.
   - UI: New slots pulse once. A "+2 slots" chip appears on the part card.

10. **Slot cascades and depth cap**
    - Rule: Parts can add slots that hold parts that add slots, up to a depth cap (default 4). Anything deeper is rejected with a clear error. The engine resolves cascades breadth-first.
    - Affects: Slot validity, performance.
    - UI: The tree view shows depth. At the cap the message reads "Max nesting reached".

11. **Self-hosting loop**
    - Rule: A part cannot add a slot that accepts itself or an ancestor. The linter blocks this in data. A runtime check also refuses the placement.
    - Affects: Slot validity.
    - UI: The generic "Can't mount here" message with a detail line: "A part can't hold itself."

### B. Modifier Resolution

12. **Load-order phases**
    - Rule: Modifiers resolve in fixed phases: (1) base stats, (2) flat adds, (3) additive percent, (4) multiplicative percent, (5) overrides/sets, (6) clamps. Within a phase, order is by slot index, then part ID, so results never depend on install order.
    - Affects: All numeric stats.
    - UI: The stat breakdown panel lists lines in phase order with icons. A footnote reads "Order doesn't depend on when you added things."

13. **Conflicting conditional modifiers**
    - Rule: If two conditionals target the same stat with contradictory effects (+Handling when short vs -Handling when heavy), both apply in their phase. If both are overrides, the one with the higher priority value wins. A tie goes to the later slot index, and the engine logs a data warning.
    - Affects: Any stat, tags used in conditions.
    - UI: The breakdown shows the losing modifier struck through with "Overridden by [Part]".

14. **Conditions that depend on conditions**
    - Rule: A condition may read tags that other modifiers grant. The engine runs tag resolution to a fixed point (max 5 passes), then runs stat resolution. If tags oscillate (A grants a tag that removes A's trigger), the engine stops at pass 5 and keeps the last stable state, flagged "unstable".
    - Affects: Tags, then all conditional stats.
    - UI: A yellow "Unstable combo" badge with "These parts keep switching each other off. We're showing the safest state."

15. **Tag grant and revoke ordering**
    - Rule: Revokes beat grants for the same tag in the same pass. A part cannot revoke a tag its own slot depends on.
    - Affects: Tags, anything gated on those tags.
    - UI: Tag chips show source on hover. A removed tag shows "Removed by [Part]".

16. **Non-stacking groups**
    - Rule: Modifiers share a stack group (e.g. `muzzle-effect`). Only the strongest in the group applies. Ties are broken by the lowest part ID.
    - Affects: The stats named by the group.
    - UI: The duplicates are dimmed in the breakdown with "Doesn't stack with [Part]".

17. **Caps, floors and diminishing returns**
    - Rule: Each stat has hard min/max and an optional soft cap past which gains are halved. Negative-weight or zero-capacity results are clamped to the floor. The clamp happens last.
    - Affects: All stats.
    - UI: The stat bar shows a marker at the soft cap. A tooltip reads "Past this point, gains are halved". A clamped stat shows "Maxed".

18. **Rounding and display**
    - Rule: The engine computes in full precision and rounds only for display. Comparisons and saves use unrounded values.
    - Affects: All stats.
    - UI: Rounded numbers can show a "~". Compare views show deltas of at least 0.1 only, so "+0" never hides a real change.

### C. Ammo, Caliber and Feed

19. **Ambiguous caliber conversion**
    - Rule: If two installed parts could convert the gun to different ammo (a Vanta-L barrel set and an Ember conversion kit), the conversion resolved by the deepest slot wins. If they sit at the same depth, the build is flagged "ambiguous" and the gun can't fire until the player picks one. The engine never guesses.
    - Affects: Ammo type tag, Damage, Range, Capacity, Recoil.
    - UI: A blocking prompt: "Two parts set different ammo. Choose Ember-S or Ember-L." The unchosen part is marked inactive.

20. **Stale conversion fallout**
    - Rule: After the ammo type changes, ammo-specific parts (magazines, suppressors rated for one round) are rechecked. Incompatible ones are marked "Mismatch" and contribute no stats. The player is offered an auto-swap to equivalents.
    - Affects: Capacity, Damage, ammo-gated tags.
    - UI: A list of mismatches with "Swap all" and "Keep (inactive)" buttons.

21. **Dual-feed guns**
    - Rule: A dual-feed build has two feed sources (e.g. Mag A, Mag B), each with its own ammo type, capacity and modifiers. The active source determines Damage, Recoil and Range. Total capacity is the sum, but reload time uses the source being reloaded.
    - Affects: Capacity, reload time, Damage, Recoil, ammo tags.
    - UI: A paired readout shows A and B columns with the active source highlighted. The bottom line shows combined values.

22. **Dual-feed with one source missing**
    - Rule: If a source slot is empty, that side is simply inactive. The gun is still valid if at least one source is valid. If neither is valid, the gun is "Can't fire".
    - Affects: Capacity, validity.
    - UI: The empty side shows a ghost with "No feed". A global status chip shows "Single-feed mode".

23. **Source-switch cost**
    - Rule: Switching between sources has a fixed delay. Switching between different ammo types adds a small extra delay. Both are modifiable by parts. The delay is part of stats and is not computed at fire time.
    - Affects: Handling, switch time.
    - UI: A "Swap time" stat with a breakdown line per cause.

24. **Shared-ammo-type dual feed**
    - Rule: If both sources use the same ammo type, there is no extra delay and capacity simply adds.
    - Affects: Capacity, switch time.
    - UI: A "Same ammo, no swap penalty" note.

### D. Handedness and Variants

25. **Left/right variants**
    - Rule: Handed parts come in mirrored pairs sharing a family ID. A build has one handedness setting. Parts are valid only in their matching variant, or are marked neutral.
    - Affects: Slot validity, Handling (a mismatch adds a penalty), visuals.
    - UI: A handedness toggle at the top of the screen. Mismatched parts show a "Wrong hand" badge.

26. **Flip handedness on an existing build**
    - Rule: Flipping the build swaps each handed part for its family mirror. Parts with no mirror go to the Tray (see 2). Stats are recomputed. The flip is atomic, and one undo reverts it.
    - Affects: Slot validity, Handling, Cost, stats.
    - UI: A preview dialog: "12 swapped, 1 no mirror available". Unmirrored parts are named.

27. **Asymmetric and side-specific slots**
    - Rule: Some slots exist only on one side (e.g. an ejection-side accessory). Flipping moves the slot to the other side, and any occupant follows. If the occupant can't go to the other side, it goes to the Tray.
    - Affects: Slot positions, validity, visuals.
    - UI: Slots are labeled by side. A flip animation shows slot movement.

28. **Neutral parts**
    - Rule: Neutral parts work in both variants and are never penalized. Their visuals are mirrored automatically in the viewport, and this is not a separate part.
    - Affects: Slot validity.
    - UI: A "Both hands" icon on the part card.

### E. Saved Builds and Migration

29. **Version-stamped saves**
    - Rule: Every save stores the data version and part IDs, never computed stats. Stats are always recomputed on load.
    - Affects: All stats, tags.
    - UI: Load shows "Updated to the latest rules" once, with a link to the patch notes.

30. **Removed part**
    - Rule: A removed part is replaced by its declared successor if one exists. Otherwise it becomes a placeholder "Retired part" that adds no stats, with a refund to currency if applicable.
    - Affects: Slot occupancy, Cost, stats.
    - UI: A load report: "1 part retired: [Name]. Refunded 120." The slot is marked for the player to refill.

31. **Renamed, split and merged parts**
    - Rule: A migration table maps old IDs to new ones. A split part maps to the closest variant by tags, and the player is told which. A merged part maps to the survivor. No guessing is done outside the table.
    - Affects: Part IDs, stats, tags.
    - UI: The load report lists each mapping and links to the new part card.

32. **Slot schema change**
    - Rule: If a frame loses a slot, the occupant goes to the Tray. If a frame gains slots, they load empty.
    - Affects: Slot validity, stats.
    - UI: "Frame changed: 1 slot removed, 1 part moved to Tray."

33. **Rebalanced stats**
    - Rule: Saved builds use the live values. The old numbers are not kept. A changelog entry may flag builds whose rating moved by more than 10%.
    - Affects: All stats.
    - UI: A "Changed since your save" chip with old vs new rating.

34. **Newer or tampered save**
    - Rule: A save from a newer version is loaded read-only, and unknown parts show as placeholders. Imported or shared build codes are re-validated by the same engine. Illegal combinations are never accepted just because they were saved.
    - Affects: Validity, all stats.
    - UI: A banner reads "This build uses newer parts. Update to edit." Invalid imports show the first failing rule.

### F. Missing Assets and Ownership

35. **Missing mesh or material**
    - Rule: The engine always loads rules from data, never from assets. A missing mesh gets a labeled placeholder box at the slot's attach point. Stats and rules work normally.
    - Affects: Visuals only.
    - UI: A small "No model" tag on the part. The error is logged for the dev build.

36. **Missing attach point or socket**
    - Rule: If a socket is missing, the part uses the slot's origin transform and shows a visual-only warning. The part stays valid.
    - Affects: Visuals only.
    - UI: A dev-only overlay. Players see a "Preview may be off" note.

37. **Missing icon, sound or description**
    - Rule: Fall back to a generic icon, a silent default, and auto-generated text from the part's stats and tags.
    - Affects: Presentation only.
    - UI: Text is generated, e.g. "Barrel: +Range, -Handling".

38. **Part not owned or locked**
    - Rule: A build may include parts the player doesn't own (from a shared code). They load as "Locked previews" that count stats in the preview but not in play, and the build can't be equipped until all parts are owned.
    - Affects: Equip validity, Cost.
    - UI: A lock icon with an unlock hint or purchase prompt. A "Preview stats" vs "Your stats" toggle.

### G. Balance Outliers

39. **Runaway stacking**
    - Rule: A global cap per stat (see 17) and a per-build "power budget" limit extreme builds. Exceeding the budget has no effect on stats, but prevents equipping in ranked modes.
    - Affects: All stats, Cost, rating.
    - UI: A budget bar with a red zone, "Over limit in Ranked".

40. **Outlier detection**
    - Rule: An automated sweep builds many random and greedy builds in test, flagging any whose rating exceeds the 99th percentile by a set margin. Flagged combos get a tag in data for tuning, never a player-facing nerf at runtime.
    - Affects: Rating, tags (dev only).
    - UI: Dev dashboard only. Players see no change until a patch ships.

41. **Degenerate low builds**
    - Rule: A build with a stat at its floor (Handling 0, Capacity 0) is still legal but is labeled "Unplayable" if it can't fire. The engine never blocks saving it.
    - Affects: Validity, Capacity, Handling.
    - UI: A grey "Can't fire" status with the reason and a one-click "Show fix".

42. **Rule explanation trace**
    - Rule: Every blocked placement, clamped stat and overridden modifier records a reason code and the parts involved. The UI reads from this trace and never invents explanations.
    - Affects: UI only (all stats and tags).
    - UI: A "Why?" button on any stat, slot or greyed part opens the trace as a short readable chain.
