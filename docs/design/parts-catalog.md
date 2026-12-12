# Gunsmith: Parts Catalog (distinct alternatives)

Companion to `parts-system.md`, `parts-core-rules.md` and `parts-interactions.md`. Game-mechanics level only, fictional names.

**Principle (from Forest):** every part type has many hand-picked, genuinely different alternatives. Nothing is template-generated. Every part type on a gun can be swapped for any alternative of that type.

> **Draft status.** These are first drafts from parallel passes. A review pass found issues listed in the "Review notes" at the end (some sub-categories are still number ladders, duplicates between sections, a few rows to abstract, some names too close to real products). Treat as a design backlog, not final content.

---

# Calibers, Loads and Special Effects Catalog (fictional)

**Stat key.** Each stat is a modifier against a family baseline of 0, on a -3 to +3 scale. Dmg is damage, Rcl is recoil (+ means more recoil), Rng is effective range, Pen is armor penetration, Noi is noise, Wt is weight per round and mag, Cap is mag capacity, Rel is reliability, Hnd is handling, Acc is accuracy, and Hvy is heat or barrel wear. For Rcl, Noi, Wt and Hvy, higher is worse.

**Tag key.** `REQ:` is a tag the weapon must have. `PROV:` is a tag the part gives the weapon. `SYN:` is a tag with a bonus synergy. `CONF:` is a tag it can't be paired with. Every caliber PROVs its own `CAL:` tag, which is what mags, barrels and ammo match on.

---

## 1. Pistol Calibers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Harrow 9 | The default. No strengths, no weaknesses, huge ammo availability | all 0; Cheap | PROV: CAL:HARROW9, Ammo-Common |
| Wren 7 | Tiny, snappy and cheap. Huge mags, thin damage | Dmg-1 Rcl-1 Cap+2 Wt-1 | PROV: CAL:WREN7, SYN: Compact-Frame |
| Dray 11 | Slow, heavy slug that shoves enemies. Big knockback | Dmg+2 Rcl+2 Cap-2 Rng-1 Noi+1 | PROV: CAL:DRAY11, Stagger+ |
| Needle 4.8 | Tiny high-speed bottleneck round that punches armor | Dmg-1 Pen+2 Rcl-1 Rng+1 Rel-1 | PROV: CAL:NEEDLE48, SYN: Armor-Pierce loads |
| Sable 10 | Middle child that trades capacity for punch. Cult favorite | Dmg+1 Rcl+1 Cap-1 | PROV: CAL:SABLE10 |
| Pip 6 | Pocket-pistol round. Barely lethal, nearly silent | Dmg-2 Noi-2 Wt-2 Hnd+2 | PROV: CAL:PIP6, SYN: Micro-Frame, Concealed+ |
| Lancer 9L | Overpressure 9 variant. Faster and hotter | Dmg+1 Rng+1 Rcl+1 Hvy+1 Rel-1 | PROV: CAL:LANCER9L, REQ: Reinforced-Slide |
| Tumbler 12 | Wide, slow, deliberate. Hits like a shove | Dmg+2 Rcl+1 Rng-2 Cap-2 | PROV: CAL:TUMBLER12, Stagger++ |
| Quill 6.5P | Long-necked pistol round for carbine-pistols. Flat shooting | Rng+2 Acc+1 Wt+1 Rcl+1 | PROV: CAL:QUILL65P, REQ: Long-Barrel(pistol) |
| Dusk 9S | Born subsonic. Quiet without needing a suppressor | Noi-2 Dmg-1 Rng-1 Rel+1 | PROV: CAL:DUSK9S, Subsonic-Native, SYN: Suppressor |
| Brawler 10.5 | Short stubby round. Compact guns, brutal in close | Dmg+1 Rng-2 Hnd+1 Cap-1 | PROV: CAL:BRAWLER105, SYN: Compact-Frame |
| Corvid 8 | Rapid-cycle round. Light kick, wins fast follow-ups | Rcl-1 Dmg-1 Cap+1 Rel+1 | PROV: CAL:CORVID8 |
| Anvil 11.5 | Hand-cannon-lite. Slow rate of fire, reliable one-shot cheap kills | Dmg+3 Rcl+3 Cap-3 Noi+2 | PROV: CAL:ANVIL115, REQ: Heavy-Frame |
| Gnat 3.5 | Ultra-micro round. Wins on weight and cap alone | Dmg-3 Wt-3 Cap+3 Hnd+2 | PROV: CAL:GNAT35, Cheap |

## 2. SMG / PDW Calibers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Harrow 9 (SMG load) | Same cartridge as the pistol, longer barrel. Predictable and cheap | Rng+1 Acc+1 | SYN: Harrow-9 Pistol (ammo swap) |
| Bramble 9x25 | Long-case SMG round. Hits harder at range than pistol 9s | Dmg+1 Rng+2 Rcl+1 | PROV: CAL:BRAMBLE925, REQ: SMG-Receiver |
| Mote 4.6 | PDW round. Light, flat, armor-friendly, soft damage | Dmg-1 Pen+2 Rcl-2 Wt-2 Cap+2 | PROV: CAL:MOTE46, SYN: PDW-Frame |
| Drift 5.5 | PDW sibling. More damage, less pen, more noise | Dmg+1 Pen+1 Noi+1 Rcl-1 | PROV: CAL:DRIFT55, SYN: PDW-Frame |
| Hush 9 | Subsonic SMG round, slow and quiet. Needs a suppressor to shine | Dmg-1 Noi-3 Rng-1 | PROV: CAL:HUSH9, Subsonic-Native |
| Dray 11 SMG | Heavy slow SMG round. Hits like a truck and controls surprisingly well | Dmg+2 Rcl+1 Rng-1 Cap-1 | SYN: Heavy-Frame |
| Rattler 7.6 | Hot and fast. Climbs hard but shreds | Dmg+1 Rate+1 Rcl+2 Hvy+2 | PROV: CAL:RATTLER76 |
| Fennel 5.2 | Whisper-weight cartridge. 100-round drums, low threat | Dmg-2 Cap+3 Wt-2 Noi-1 | PROV: CAL:FENNEL52 |
| Bolt-Pistol 10 | Auto-pistol round, big bore. Short-range monster | Dmg+2 Rng-2 Hvy+1 | PROV: CAL:BOLTP10, REQ: Open-Bolt |
| Skiff 7 | Cheap bulk. Barely loses to any other option | Cap+1 Cost-2 Rel+2 Dmg-1 | PROV: CAL:SKIFF7 |
| Whelk 6.8 | Compromise carbine-cartridge, SMG-sized. Longest reach in the class | Rng+3 Wt+1 Rcl+1 | PROV: CAL:WHELK68 |
| Tern 9 Sonic | Overdriven. Fast bullet, loud crack, short barrel life | Dmg+1 Noi+2 Hvy+2 | PROV: CAL:TERN9S |

## 3. Intermediate Rifle Calibers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Kestrel 5.5 | The standard. Light, flat, easy to control | Rcl-1 Wt-1 Cap+1 | PROV: CAL:KESTREL55, Ammo-Common |
| Marrow 7.6 | Heavy intermediate. Hits harder, shorter legs | Dmg+2 Rcl+1 Wt+1 Rng-1 | PROV: CAL:MARROW76 |
| Strake 6.0 | Efficient long-range intermediate. Wind-immune | Rng+2 Acc+1 Wt0 | PROV: CAL:STRAKE60, SYN: Optics |
| Tarn 6.8 | The compromise. High pen, medium weight | Pen+1 Dmg+1 Rcl+1 | PROV: CAL:TARN68 |
| Gimlet 4.3 | Very small, very fast. Wounds well, deflects poorly | Dmg+1 Rng+1 Pen-1 Rel-1 | PROV: CAL:GIMLET43 |
| Plover 5.0 Short | Tiny carbine round for CQB builds. Short barrels fine | Hnd+2 Rng-2 Noi-1 | PROV: CAL:PLOVER50S, SYN: SBR-Barrel |
| Arden 7.0 | Quiet-ish heavy round. Subsonic-friendly | Noi-1 Dmg+1 Rng-1 | PROV: CAL:ARDEN70, SYN: Suppressor |
| Bellow .30 Short | Old-school stub-case. Smooth, gentle, hits like a hammer | Dmg+2 Rcl+1 Rng-1 | PROV: CAL:BELLOW30S |
| Crake 5.9 | Hyper-velocity. Long reach, barrel-eater | Rng+2 Hvy+2 Rel-1 | PROV: CAL:CRAKE59, REQ: Reinforced-Barrel |
| Lumen 6.5 Match | Accuracy-first. Painful on the wallet | Acc+3 Dmg0 Cost+2 | PROV: CAL:LUMEN65M, SYN: Match-Barrel |
| Dune 7.4 | Desert-reliable. Handles grit better than any other | Rel+3 Wt+1 Rcl+1 | PROV: CAL:DUNE74 |
| Fable 5.7 Auto | Tuned for full-auto belts. Barrel-friendly, cheap | Rcl-2 Hvy-1 Dmg-1 | PROV: CAL:FABLE57A, SYN: Belt-Feed |
| Thorn 6.2 | Armor-defeating intermediate, ugly kick | Pen+2 Rcl+2 Wt+1 | PROV: CAL:THORN62 |

## 4. Full-Power Rifle Calibers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Bastion .30 | The battle-rifle standard. Reliable, hard, heavy | Dmg+2 Rcl+2 Wt+2 Rng+1 | PROV: CAL:BASTION30 |
| Longshank 6.5X | Flat-shooting long-range round. Precision queen | Rng+3 Acc+2 Rcl+1 | PROV: CAL:LONGSHANK65X |
| Warden 7.9 | Old-world heavy. Slow but brutal at midrange | Dmg+3 Rng0 Wt+2 Rcl+2 | PROV: CAL:WARDEN79 |
| Pike .308 | Light-recoil full-power. Wins on control | Rcl+1 Dmg+2 Acc+1 | PROV: CAL:PIKE308 |
| Bulwark .338 | Anti-materiel-lite. Long reach, huge noise | Dmg+3 Rng+3 Wt+3 Noi+3 | PROV: CAL:BULWARK338, REQ: Heavy-Receiver |
| Gale 7.0 Mag | Belted. Fast and furious, flat | Rng+2 Hvy+2 Rcl+2 | PROV: CAL:GALE70M |
| Cairn 8.6 | Heavy bore. Great vs. vehicles and big game | Dmg+3 Pen+2 Wt+3 | PROV: CAL:CAIRN86 |
| Veil 7.6 Sub | Subsonic rifle round. Smooth, soft, silent | Noi-3 Rng-2 Dmg+1 | PROV: CAL:VEIL76SUB, Subsonic-Native |
| Hallow 6.0 Rapid | Rapid-fire full-power. Light, belt-fed, ammo-hungry | Rcl-1 Wt+1 Cap+1 | PROV: CAL:HALLOW60R, SYN: Belt-Feed |
| Aegir .50 | Big-bore. Hits like a thrown car | Dmg+4 Rng+3 Wt+4 Noi+4 Rcl+4 | PROV: CAL:AEGIR50, REQ: Mounted/Heavy |
| Fallow 7.2 | Brush gun. Dense foliage, wide-bore, cheap | Dmg+2 Rng-1 Rel+2 | PROV: CAL:FALLOW72 |
| Ember 6.8X | Hotloaded. Great reach, great wear | Rng+2 Dmg+1 Hvy+3 | PROV: CAL:EMBER68X |
| Oak 7.5 Classic | Elegant hunting round. Quiet-ish, gorgeous | Acc+1 Noi-1 Cost+1 | PROV: CAL:OAK75 |

## 5. Magnum Calibers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Ironside .44M | Hand-cannon classic. Giant flash and huge kick | Dmg+3 Rcl+3 Noi+3 | PROV: CAL:IRONSIDE44M |
| Hearth .357H | Lighter magnum. Flat and fast | Dmg+2 Rcl+2 Rng+1 | PROV: CAL:HEARTH357H |
| Tusk .500T | Elephant killer. Walking-pace revolver | Dmg+4 Rcl+4 Cap-3 | PROV: CAL:TUSK500T, REQ: Heavy-Frame |
| Pelt .41P | Compromise magnum. Hits well for the recoil | Dmg+2 Rcl+2 Cap-1 | PROV: CAL:PELT41P |
| Cobalt .454C | Hot, flat, rather bright | Dmg+3 Rcl+3 Noi+3 | PROV: CAL:COBALT454C |
| Riven .460R | Rifle-length magnum. Strong pen | Pen+3 Dmg+3 Wt+2 | PROV: CAL:RIVEN460R |
| Gust .327G | Small-bore magnum. Fast, light, many shots | Rcl+1 Cap+1 Dmg+1 | PROV: CAL:GUST327G |
| Halcyon .30 Carbine-M | Carbine-sized magnum. Dual-use | Rng+2 Dmg+2 Rcl+1 | PROV: CAL:HALCYON30CM |
| Dirge .475D | Brutish, slow and extremely heavy | Dmg+4 Stagger+2 Rng-1 | PROV: CAL:DIRGE475D |
| Spire .22M Hot | Tiny magnum for varmints. Needle-fast | Dmg+1 Rng+2 Rcl0 | PROV: CAL:SPIRE22M |

## 6. Rimfire Calibers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Sparrow .22 | Plinking default. Cheap, quiet | Dmg-3 Noi-2 Cost-3 Cap+2 | PROV: CAL:SPARROW22 |
| Sparrow .22 Mag | Hot rimfire. Flat, loud | Dmg-2 Rng+2 Noi0 | PROV: CAL:SPARROW22M |
| Gnat .17 | Needle-bullet rimfire, very flat | Dmg-2 Rng+2 Acc+1 | PROV: CAL:GNAT17 |
| Linnet .17 Hot | Faster than the Gnat, wind-sensitive | Rng+3 Dmg-1 Hvy+1 | PROV: CAL:LINNET17H |
| Thrush .22 Short | Weak, ultra-quiet. Trick-shot ammo | Noi-3 Dmg-3 Rng-2 | PROV: CAL:THRUSH22S, Subsonic-Native |
| Bantam .25 R | Larger rimfire. Better pen, scarce | Dmg-1 Pen+1 Cost+1 | PROV: CAL:BANTAM25R |
| Wick .22 Auto | Tuned for semi-auto. Cycles dirty ammo fine | Rel+2 Cap+1 | PROV: CAL:WICK22A |
| Raven .30 R | Heavy rimfire. Almost a centerfire | Dmg+1 Pen+1 Cost+2 | PROV: CAL:RAVEN30R |
| Rook .22 Match | Pistol competition rimfire | Acc+2 Rcl-2 Cost+1 | PROV: CAL:ROOK22M, SYN: Match-Barrel |

## 7. Shotgun Gauges

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard 12 | Default. Everything fits | all 0 | PROV: GAUGE:12 |
| Heavy 10 | Dock-sized boomstick. Huge payloads | Dmg+3 Rcl+3 Wt+3 | PROV: GAUGE:10, REQ: Heavy-Receiver |
| Light 20 | Easier on the shoulder. Slim pellet counts | Rcl-1 Dmg-1 Wt-1 | PROV: GAUGE:20 |
| Compact 28 | Tiny and fast. Great for upland | Rcl-2 Wt-2 Dmg-2 | PROV: GAUGE:28 |
| Pocket .410 | Smallest. Cute, weak, flat patterns | Rcl-3 Dmg-3 Cap+2 | PROV: GAUGE:410 |
| Stout 16 | Old-timer's balance | Rcl0 Dmg0 Acc+1 | PROV: GAUGE:16 |
| Monster 8 | Fixed-mount only. Anti-vehicle blasts | Dmg+4 Wt+4 Mobility-3 | PROV: GAUGE:8, REQ: Mounted |
| Slim 12 Mag | Magnum 12. More shells, more kick | Dmg+1 Rcl+1 Cap-1 | PROV: GAUGE:12M |
| Auto 12 | Self-loader-tuned. Cheap and reliable cycling | Rel+2 Dmg-1 | PROV: GAUGE:12A, REQ: Gas-Action |
| Bore 12 Rifled | Slug-specific bore. Accurate, patterns poor | Acc+2 Spread-All | PROV: GAUGE:12R |
| Hex 14 | Rare compromise. Collectible | Dmg+1 Rcl+1 Cost+2 | PROV: GAUGE:14 |
| Dart 32 | Mini-gauge for darts and stun | Dmg-3 Noi-1 | PROV: GAUGE:32 |

---

# Load Types

## 8. Pistol and SMG Loads

| Name | Identity | Stats | Tags |
|---|---|---|---|
| FMJ Standard | Baseline | all 0 | PROV: Load:FMJ |
| Hollow Point (HP) | Opens up. Great vs. unarmored, bad vs. armor | Dmg+2 Pen-2 Over-Pen-1 | PROV: Load:HP |
| Armor-Piercing (AP) | Hard core. Defeats vests | Pen+3 Dmg-1 Cost+2 | PROV: Load:AP |
| Match Grade | Tight tolerances. Accuracy first | Acc+2 Cost+1 | PROV: Load:MATCH |
| Subsonic | Slow. Almost silent with suppressor | Noi-2 Rng-1 Dmg-1 | PROV: Load:SUBSONIC, SYN: Suppressor |
| Hot (+P) | Pushed pressure. Hard, loud | Dmg+1 Rcl+1 Hvy+2 | PROV: Load:HOT |
| Frangible | Disintegrates on hard surfaces. No ricochet | Dmg-1 Pen-3 Ricochet-All | PROV: Load:FRANGIBLE |
| Tracer | Glow-trail aids fire correction | Visible+3 Dmg-1 | PROV: Load:TRACER |
| Incendiary | Sparks on hit. Sets targets alight | Burn+2 Dmg-1 Rel-1 | PROV: Load:INCEND |
| Soft-Point | In-between FMJ and HP | Dmg+1 Pen-1 | PROV: Load:SP |
| Reduced Recoil | Light charge. Faster follow-ups | Rcl-2 Dmg-1 Rng-1 | PROV: Load:LOW |
| Wadcutter | Flat nose. Heavy bruising, no pen | Dmg+1 Pen-2 Rng-1 | PROV: Load:WADCUT |
| Rubber/Impact | Less-lethal. Stun and stagger | Stun+2 Dmg-3 | PROV: Load:IMPACT |
| Fragmenting | Breaks into shrapnel. Wounds, no pen | Bleed+2 Pen-2 | PROV: Load:FRAG |

## 9. Rifle Loads (Intermediate and Full-Power)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| FMJ Ball | Baseline | all 0 | PROV: Load:BALL |
| Open-Tip Match | Precision. Fragile at range | Acc+2 Rng+1 | PROV: Load:OTM |
| Armor-Piercing (steel core) | Dependable pen | Pen+2 Dmg0 | PROV: Load:AP |
| AP-Heavy (tungsten) | Defeats plates, very costly | Pen+4 Cost+3 Wt+1 | PROV: Load:APH |
| Soft-Point Hunting | Big expanding wound | Dmg+2 Pen-1 | PROV: Load:SP |
| Subsonic Heavy | Quiet, short range | Noi-3 Rng-2 Dmg+1 | PROV: Load:SUBSONIC |
| Tracer | Trace and mark | Visible+3 Dmg-1 | PROV: Load:TRACER |
| Incendiary | Fire effect on impact | Burn+2 Dmg-1 | PROV: Load:INCEND |
| Explosive-Tip | Small blast, rare | Splash+2 Pen-1 Rel-1 | PROV: Load:EXPL |
| Frangible | Anti-over-pen, indoor-safe | Pen-3 Ricochet-All | PROV: Load:FRANGIBLE |
| Penetrator Long | Long-rod, tungsten, ultra-high pen | Pen+4 Dmg-1 Rcl+1 | PROV: Load:LONGROD |
| Wound-Ballistic | Tumbles. Heavier bleeding | Bleed+2 Pen-1 | PROV: Load:TUMBLE |
| Barrier-Blind | Punches vehicle glass and doors | Pen+2 vs. barriers | PROV: Load:BARRIER |
| Overpressure | Hot load. Strains parts | Rng+1 Hvy+2 | PROV: Load:OVERP |
| Reduced-Flash | Hides muzzle flash | Visible-2 Dmg-1 | PROV: Load:LOWFLASH |
| Training | Cheap, weak, practice | Cost-3 Dmg-2 | PROV: Load:TRAIN |

## 10. Magnum Loads

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Heavy Cast | Hard cast penetration | Pen+2 Rcl+1 | PROV: Load:CAST |
| Jacketed HP | Deep expansion | Dmg+2 Pen-1 | PROV: Load:JHP |
| Light Special | Low-pressure plinking | Rcl-2 Dmg-1 | PROV: Load:SPECIAL |
| Hot Brush | Fast, heavy, dense cover | Pen+1 Rng+1 | PROV: Load:BRUSH |
| Shot-Capsule | Short-range shot load | Spread+2 Dmg-2 | PROV: Load:CAPSULE |
| Flat-Point | Wide cavity | Dmg+1 Stagger+1 | PROV: Load:FLAT |
| Explosive-Flare | Marks and burns | Burn+1 Light+2 | PROV: Load:FLARE |
| Bear Load | Hardest hitting and slowest | Dmg+3 Rcl+2 Rng-1 | PROV: Load:BEAR |

## 11. Rimfire Loads

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard LRN | Baseline | all 0 | PROV: Load:LRN |
| High-Velocity HP | Quick, bigger mess | Dmg+1 Noi+1 | PROV: Load:HVHP |
| Subsonic | Hush, trick ammo | Noi-2 Rng-1 | PROV: Load:SUBSONIC |
| CB Cap | Practically a toy | Noi-3 Dmg-2 | PROV: Load:CB |
| Target Match | Super tight | Acc+2 | PROV: Load:MATCH |
| Segmented | Splits into pieces | Bleed+1 Pen-1 | PROV: Load:SEG |
| Shot Round | Tiny shot. Vermin clearing | Spread+1 Dmg-1 | PROV: Load:SHOTR |
| Poly-Tip | Light, fast, flat | Rng+1 Acc+1 | PROV: Load:POLY |

## 12. Shotgun Shell Loads

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Birdshot | Many tiny pellets, weak at distance | Spread+2 Dmg-2 Pellets+3 | PROV: Load:BIRD |
| Target Shot | Even lighter pattern | Dmg-2 Rcl-1 | PROV: Load:TARGET |
| Buckshot | The default fight load | Pellets 9 Dmg0 | PROV: Load:BUCK |
| Heavy Buck | Larger pellets, fewer, farther | Rng+1 Pellets-2 Dmg+1 | PROV: Load:HBUCK |
| Reduced-Recoil Buck | Tamed pattern | Rcl-2 Rng-1 | PROV: Load:RRBUCK |
| Slug (Foster) | One heavy hit | Rng+2 Dmg+3 | PROV: Load:SLUG |
| Sabot Slug | Long-range, rifled-barrel loved | Rng+3 Acc+2 | PROV: Load:SABOT, REQ: Rifled-Bore |
| Flechette | Dart bundle with deep pen | Pen+2 Spread-1 | PROV: Load:FLECH |
| Dragon's Breath | Flame jet, short range | Burn+3 Dmg-1 Rng-3 | PROV: Load:DRAGON |
| Breaching Round | Smashes locks and hinges | Door-Dmg+4 Dmg-3 | PROV: Load:BREACH |
| Bean Bag | Less-lethal stun | Stun+3 Dmg-3 | PROV: Load:BEANBAG |
| Rubber Buck | Less-lethal spread | Stun+2 Dmg-2 | PROV: Load:RBUCK |
| Net Shell | Entangles targets | Slow+3 Dmg-3 | PROV: Load:NET |
| Gas Shell | Short cloud effect | Cloud+3 Dmg-3 | PROV: Load:GAS |
| Slug-Frangible | Door-breaker with no over-pen | Pen-3 Dmg+1 | PROV: Load:FRANGSLUG |
| Explosive Slug | Splash | Splash+2 Rel-1 | PROV: Load:EXSLUG |
| Magnum Birdshot | Fast and wide | Rng+1 Rcl+1 | PROV: Load:MAGBIRD |
| Saltshot | Cheap folk-ward load | Stun+1 Dmg-2 | PROV: Load:SALT |

---

# Special Effects (Ammo Modifiers)

Apply as a secondary layer on a Load. Max 1 special effect per load, and each effect has a Cost multiplier.

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Burn (DOT) | Sets targets alight for damage over time | DOT+2 Cost+1 | PROV: Fx:BURN |
| Bleed | Wounds that keep bleeding | Bleed+2 | PROV: Fx:BLEED |
| Shock Arc | Brief stun, short-circuits electronics | Stun+1 Electronics-Dmg+2 | PROV: Fx:SHOCK |
| Cryo | Slows targets | Slow+2 | PROV: Fx:CRYO |
| Acid | Eats armor over time | ArmorShred+2 | PROV: Fx:ACID |
| Poison | Slow and silent | DOT+1 Noi-1 | PROV: Fx:POISON |
| Explosive | Small area burst | Splash+2 Rel-1 | PROV: Fx:EXPL |
| Ricochet | Bounces to nearby targets | Chain+1 Acc-1 | PROV: Fx:RICO |
| Homing | Slight course correction | Acc+2 Cost+3 | PROV: Fx:HOMING |
| Smoke-Trail | Hides firer, reveals bullets | Visible+2 Conceal+1 | PROV: Fx:SMOKE |
| Flash-Mark | Marks target for allies | Mark+2 | PROV: Fx:MARK |
| Sticky | Adheres, then pings for damage | DOT+1 Stick | PROV: Fx:STICKY |
| Gravity Well | Pulls nearby enemies | Pull+2 | PROV: Fx:GRAV |
| Phase | Ignores thin cover | Pen-Cover+3 Dmg-1 | PROV: Fx:PHASE |
| Echo | Follow-up hit | DoubleHit+1 Cost+2 | PROV: Fx:ECHO |
| Lumen | Lights targets for night ops | Light+3 Visible+1 | PROV: Fx:LUMEN |
| Dampening | Muffles the shot's sound | Noi-2 | PROV: Fx:DAMP |
| Concussive | Knockback | Stagger+3 Dmg-1 | PROV: Fx:CONC |
| Scrambler | Disables enemy gadgets | Gadget-Disable+2 | PROV: Fx:SCRAM |
| Lifesteal | Heals the shooter | Heal+1 Dmg-1 | PROV: Fx:LEECH |

---

## Cross-Family Rules

- A weapon accepts only loads whose `Fam` tag matches its caliber family.
- `Subsonic-Native` calibers skip the subsonic loss and gain +1 Rel with a suppressor.
- `Hvy` accumulates per shot. Overpressure, Hot and Hot Brush loads raise it fastest, and it needs a reinforced barrel or the weapon jams more.
- `REQ: Reinforced-Slide`, `Reinforced-Barrel` and `Heavy-Frame` are provided by parts in other catalog sections.

---

# Barrels and Muzzle Devices Catalog (fictional brands)

## Legend

**Stat deltas** modify the host weapon's stat on a roughly -3 to +3 scale. For Recoil (Rcl), Weight (Wgt), Noise (Nse), Flash (Fls), Heat (Hot) and Spread (Spr), negative is good. For Handling (Hnd), Range (Rng), Accuracy (Acc), Durability (Dur) and Reliability (Rel), positive is good. Other abbreviations are Cap (ammo capacity), Mel (melee), Draw (swap or deploy time) and Zm (zoom or sight picture).

**Caliber families:** `RIM` rimfire, `PST` pistol, `INT` intermediate rifle, `BTL` full-power battle, `MAG` magnum, `HVY` anti-materiel, `SHL` shotgun shell.

**Tags:**
- `N:` means the part needs this tag on the host.
- `G:` means the part provides this tag.
- `X:` means the part excludes this tag.
- Standards: `THR-S/M/L` are small, medium and large muzzle threads. `CHK` is a choke thread. `PIN` is a permanent fixed device. `LUG` is a bayonet lug. `GAS-C/M/L` are carbine, mid and long gas lengths. `FF` is free-float handguard. `QD` is quick-detach mount. `SUP` is suppressor-ready.

---

## 1. Rifle Barrels by Length and Role

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Wasp 7 | Palm-sized close-quarters stub with a huge fireball | Hnd+3 Rng-3 Acc-2 Wgt-3 Fls+2 Nse+2 | N:INT G:THR-S, GAS-C |
| Hornet 10 | Short assault barrel that is loud but nimble | Hnd+2 Rng-2 Acc-1 Wgt-2 Fls+1 | N:INT G:THR-M, GAS-C |
| Corvid 14 | Standard carbine tube, the all-rounder | Hnd+1 Rng-1 Wgt-1 | G:THR-M, GAS-C |
| Ranger 16 | Mid-gas barrel with smooth cycling and soft recoil | Rcl-1 Rng 0 Rel+1 | G:THR-M, GAS-M |
| Longwalk 20 | Full-length service barrel with high muzzle velocity | Rng+2 Acc+1 Hnd-1 Wgt+1 Fls-1 | G:GAS-L |
| Warden 24 | Marksman tube whose long sight line suits scopes | Rng+3 Acc+2 Hnd-2 Wgt+2 Zm+1 | G:FF-ok, THR-L |
| Cannonade 28 | Extreme-reach barrel that is awkward indoors | Rng+4 Acc+2 Hnd-3 Wgt+3 Nse+1 | N:BTL/MAG, bipod suggested |
| Switchback Takedown 16 | Hinge-joint barrel that swaps in the field | Draw: swaps in 3s, Acc-1 Rel-1 | G:swap-barrel |
| Step-Down Taper 18 | Thick at the breech, thin at the muzzle; balanced feel | Hnd 0 Acc+1 Hot-1 | G:THR-M |
| Kestrel Light 16 | Slim barrel for long carrying | Wgt-2 Hnd+2 Hot+2 Acc-1 | G:THR-M |
| Anvil Heavy 18 | Thick barrel that shrugs off sustained fire | Wgt+2 Hot-3 Acc+1 Rcl-1 Hnd-2 | G:THR-L |
| Cinderblock Piston 16 | Short-stroke piston barrel that stays clean when dirty | Rel+3 Dur+1 Wgt+1 Acc-1 | G:GAS-M, piston |
| Scorcher Overbore 22 | Hot-load barrel with flat trajectory and a short life | Rng+3 Dmg+1 Dur-3 Fls+2 | N:BTL |
| Mumble Slow-Roll 9 | Subsonic specialist, best with a can | Nse-1 Rng-3 Dmg-1 (SUP: Nse-2 more) | G:SUP, THR-M |
| Gazelle Carbine 12 | Folding-stock-friendly short barrel | Hnd+2 Rng-2, enables Compact Stock | G:THR-M |
| Sentinel DMR 20 | Match-grade semi-auto barrel | Acc+3 Rng+2 Rel-1 | N:BTL G:FF-ok |

---

## 2. Barrel Materials and Finishes

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Plainsteel | Cheap baseline | none (cheap) | none |
| Bluebolt Chromelined | Long-life bore for dirty fights | Dur+2 Rel+1 Acc-1 | none |
| Froststeel | Stainless, rust-proof and accurate | Acc+1 Dur+1 Wgt+1; immune to weather | none |
| Ironbark Forged | Rugged cold-hammered steel | Dur+3 Hot-1 Wgt+1 | none |
| Kestrel Carbon Sleeve | Carbon-wrap, very light and cool-running | Wgt-2 Hot-2 Dur-1 Cost+2 | N:FF |
| Whisperlite Titanium | Ultra-light, ideal for cans; loud and brittle | Wgt-3 Dur-2 Nse+1 | G:SUP |
| Cryo-Tempered | Slow heat buildup | Hot-2 Acc+1 | none |
| Ceramic-Glaze Liner | Super-hard bore with a very long life | Dur+3 Acc+1 Cost+3; Rel-1 in cold | none |
| Tungsten-Lined Throat | Survives overbore loads | Dur+2 Dmg+1 Wgt+1 | N:MAG/HVY |
| Brightwater Alloy | Marine finish, doesn't corrode | Weather-proof, Acc 0 | none |
| Damascus Showpiece | Pattern-welded cosmetic barrel | Dur-1; +prestige, +trade value | none |
| Bronze-Bore Antique | Heritage barrel with slow lead fouling | Acc-2 Dur-1; +heritage tags | blocks modern ammo |
| Dark-Anodized Lite | Matte finish that hides glare | Fls-1 detect-1 | none |
| Nitro-Cold Match | Hand-lapped competition bore | Acc+3 Dur-1 Cost+3 | none |

---

## 3. Barrel Profiles and Special Types

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Pencil Slim | Featherweight skinny tube | Wgt-2 Hnd+2 Hot+2 Acc-1 | none |
| Sporter Taper | Classic hunting profile | Wgt-1 Hnd+1 Acc 0 | none |
| Government Profile | Thick under the handguard, thin at the front | Hnd 0 Dur+1 | G:GAS-M/FF |
| Heavy Contour | Stiff and slow to heat | Acc+1 Hot-2 Wgt+2 Hnd-1 | none |
| Bull Barrel | Fat constant-diameter tube for precision | Acc+2 Hot-3 Wgt+3 Hnd-2 | G:FF |
| Varmint Wedge | Thick at the chamber with a fine muzzle | Acc+2 Wgt+1 Zm+1 | none |
| Fluted Bull | Grooved heavy barrel that is lighter and cooler | Acc+2 Hot-2 Wgt+2 Hnd-1 | none |
| Fluted Pencil | Light and stiff, a ranger's pick | Wgt-2 Hot+1 Acc 0 | none |
| Spiral-Fluted | Twisted grooves look good and cool well | Hot-2 Wgt-1 Acc+1 | cosmetic |
| Shrouded Heatsink | Perforated sleeve that prevents mirage and burns | Hot-3 Wgt+1 mirage immunity | blocks N:FF |
| Handguard-Integrated Barrel | Shroud doubles as a handguard | Hnd+1 Wgt+1 | G:rail slot |
| Integrally Suppressed (ported) | Baked-in can with a permanent small port | Nse-3 Rng-1 Rel-1 Wgt+2 | X:muzzle devices |
| Integral Wrap-Around Suppressed | Long barrel folded inside the can | Nse-4 Rng 0 Wgt+3 Hnd-1 | X:muzzle devices |
| Vented Ported Barrel | Holes along the tube that tame flip | Rcl-1 Fls+1 Nse+1 | G:SUP-incompatible |
| Octagon Heritage | Old-fashioned eight-sided barrel | +prestige Hnd+1 Wgt+1 Acc 0 | none |
| Match-Lapped Chambered | Tolerance-tight match barrel | Acc+3 Rel-1 | N:match ammo |

---

## 4. Rifling Styles

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Land-and-Groove | Old reliable standard | none | none |
| Polygonal | Rounded-profile bore with high velocity and easy cleaning | Rng+1 Dur+1 Rel+1 Acc 0 | not for lead ammo |
| Fast-Twist | Best with long, heavy bullets | Dmg+1 Rng+1 Hnd 0 Acc-1 | N:heavy bullets |
| Slow-Twist | Light-bullet specialist | Acc+1 Rng-1 | N:light ammo |
| Gain-Twist | Rifling that tightens toward the muzzle; hard to make | Acc+2 Rng+1 Cost+2 | none |
| Micro-Groove | Many shallow grooves, gentle on bullets | Acc+1 Dur+1 Rng-1 | none |
| Smoothbore | No spin, built for shot or flechettes | Spr+1 Acc-2 Rng-3 | G:SHL |
| Smoothbore Flechette | Tight dart pattern | Acc+1 Rng+1 Dmg-1 | N:flechette |
| Slug-Rifled (partial) | Twist only near the muzzle | Acc+1 Spr-1 | N:SHL |
| Paradox Muzzle-Rifled | Shotgun with a rifled throat | Rng+1 Acc+1 Spr+1 | G:SHL/slug |
| Cut-Rifled Match | Hand-cut rifling for precision | Acc+3 Dur-1 | none |
| Button-Pulled Budget | Cheap and uniform | Acc 0 Cost-2 | none |

---

## 5. Pistol Barrels

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Pocket 2.0 | Tiny, loud and fast | Hnd+3 Rng-3 Acc-2 Nse+1 | N:PST |
| Compact 3.5 | Concealment-friendly | Hnd+2 Rng-1 Acc-1 | N:PST |
| Duty 4.5 | Balanced service barrel | none | N:PST |
| Match 5.0 Bull | Heavy and accurate | Acc+2 Wgt+1 Hnd-1 | N:PST |
| Longslide 6.0 | Long sight radius | Acc+2 Rng+1 Hnd-1 | N:PST |
| Threaded Tactical | Pre-threaded for a can or comp | Neutral, G:THR-S | N:PST |
| Compensated Integral | Ported barrel with built-in comp | Rcl-2 Fls+2 Nse+1 | G:no thread |
| Revolver Snub 2 | Short wheelgun tube | Hnd+3 Rng-3 Nse+1 | N:PST |
| Revolver Service 4 | Classic duty length | none | N:PST/MAG |
| Revolver Hunter 8 | Long magnum-revolver barrel | Rng+2 Acc+2 Hnd-2 Wgt+2 | N:MAG |
| Vent-Rib Revolver | Ribbed barrel that reduces glare | Zm+1 Wgt+1 | none |
| Underlug Heavy | Weighted lug that dampens flip | Rcl-1 Wgt+1 | none |
| Hex-Rifled Pistol | Polygonal bore | Rng+1 Dur+1 | none |
| Carbine Conversion 16 | Pistol caliber on a rifle tube | Rng+2 Hnd-1 Acc+1 | G:rifle-pistol |

---

## 6. Shotgun Barrels

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Coachbreak Stub 12 | Snubbed double barrel for point-blank use | Hnd+3 Spr+2 Rng-3 Fls+2 | N:SHL |
| Riot Cylinder 18 | Standard short barrel | Hnd+2 Rng-1 | N:SHL G:CHK |
| Field Barrel 28 | Walking-hunter barrel | Rng+1 Acc+1 Hnd-1 | N:SHL G:CHK |
| Skeet Vent 26 | Ventilated rib for fast target breaks | Hnd+1 Zm+1 | N:SHL G:CHK |
| Trap Long 30 | High rib for rising targets | Acc+2 Rng+1 Hnd-2 | N:SHL G:CHK |
| Turkey Tight 22 | Dense pattern tube | Rng+2 Spr-2 | N:SHL G:CHK |
| Full-Rifled Slug | Entire bore rifled | Acc+3 Rng+2 Spr-3 | N:SHL X:CHK |
| Cantilever Scoped | Mounts optics on the barrel | Acc+2 Zm+2 | N:SHL G:scope slot |
| Magnum 3.5 | Longer chamber and punchy loads | Dmg+2 Rcl+2 | N:SHL/MAG |
| Over/Under Pair | Two stacked barrels; fires both | Cap 2, Dmg+1 per shot | G:CHK x2 |
| Side-by-Side Classic | Hammerless pair with fast reload | Hnd+1 Cap 2 | G:CHK x2 |
| Drilling Combo | Two shot barrels with a rifle barrel | versatile, Wgt+2 | N:SHL/INT |
| Breacher Standoff | Barrel with door-lock stud | Hnd 0 Nse+1; opens locks | G:standoff stud |
| Shrouded Heat-Sink | Takes sustained fire without burns | Hot-3 Wgt+1 | none |
| Youth Light | Light barrel with reduced recoil | Rcl-1 Wgt-2 Dmg-1 | none |
| Vent-Port Gale | Gas ports reduce rise | Rcl-1 Fls+1 | none |

---

## 7. Caliber-Family and Exotic Barrels

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Pip Rimfire Thin | Ultra-light plinker barrel | Rcl-3 Wgt-2 Nse-1 Dmg-2 | N:RIM |
| Peashooter Heavy Rimfire | Bull-profile rimfire for target work | Acc+2 Wgt+1 | N:RIM |
| Hustler PCC 16 | Pistol-caliber carbine barrel | Rcl-2 Hnd+1 Rng-1 | N:PST |
| Dragoon Magnum | Heavy-walled magnum barrel | Dmg+2 Rcl+2 Nse+1 | N:MAG |
| Behemoth 32 | Anti-materiel monster | Rng+4 Dmg+3 Wgt+4 Hnd-4 | N:HVY |
| Bigbore Lever Octagon | Big, slow lever-action barrel | Dmg+2 Rng-1 Wgt+1 | N:MAG, lever action |
| Wildcat Overbore | Experimental load barrel | Rng+3 Dur-3 Fls+3 | N:BTL, random malfunction |
| Quiet Subsonic Series | Long, slow tube for suppressed use | Nse-1 Dmg-1 Rng-2 | G:SUP |
| Needlefire Fine-Bore | Small caliber at very high velocity | Rng+2 Dmg-1 Acc+1 | N:INT |
| Dual-Caliber Swap | Two bores and a sleeve | Draw: switches caliber, Acc-1 | G:2-cal |
| Grenade Spigot Barrel | Barrel with launcher adapter | Wgt+1 Hnd-1 | G:grenade |
| Break-Action Hunter Pair | Rifle plus shotgun break action | Cap 2 Hnd 0 | N:SHL/INT |

---

## 8. Compensators

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Single-Baffle Cap | Simple muzzle cap that tames climb | Rcl-1 Fls+1 Nse+1 | N:THR-M |
| Two-Chamber Klaxon | Double chamber for stronger control | Rcl-2 Nse+2 Fls+1 | N:THR-M |
| Slant-Cut Ramp | Angled cut that pulls the muzzle down | Rcl-1 (vertical -2) Hnd+1 | N:THR-M/S |
| Jetport Dual-Axis | Gas jets in both axes | Rcl-2 (all axes) Fls+2 Nse+2 | N:THR-M |
| Horizontal Slot | Slots that cut sideways drift | Rcl-1 (horizontal -2) Fls+1 | N:THR-M |
| Pistol Slide Comp | Integral to the slide | Rcl-2 Hnd-1 Fls+2 | N:PST G:PIN |
| Bleed-Valve Switchable | Open and closed settings | Rcl-2 or Nse-1; Draw 1s | N:THR-M |
| Mini-Flip Pocket | Tiny comp for small guns | Rcl-1 Wgt+0 | N:THR-S |
| Cyclone Spiral | Spiral vents steady the muzzle | Rcl-2 Acc+1 Fls+2 | N:THR-M |
| Heavy Weighted Comp | Doubles as a muzzle weight | Rcl-2 Hnd-1 Wgt+2 | N:THR-L |
| Raceway Carbon | Light carbon-body comp | Rcl-1 Wgt-1 Dur-1 | N:THR-M |
| Reflex Mirror Port | Redirects blast away from the user | Rcl-1 Fls-1 Nse+2 | N:THR-M |
| Shotgun Vent Comp | Comp for shells | Rcl-2 Spr+1 | N:CHK |
| Rail-Mounted Comp | Mounts to the barrel's top rail | Rcl-1 Fls 0 | G:slot used |

---

## 9. Muzzle Brakes

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Pepperpot | Round ports in a cylinder | Rcl-2 Nse+2 Fls+1 | N:THR-M |
| Double Baffle Thunder | Two side baffles | Rcl-3 Nse+3 Fls+2 | N:THR-L |
| Cutaway Radial | Large radial slots | Rcl-3 Nse+3 Hnd-1 | N:THR-L |
| Rear-Port Thunderfin | Gas goes backward | Rcl-3 Nse+4 Hnd 0 | N:THR-L |
| Dual-Direction Crown | Vents up and sideways | Rcl-2 Acc+1 Nse+2 | N:THR-M |
| Muzzle Anchor 3-Baffle | Heavy baffle stack | Rcl-4 Nse+4 Wgt+2 | N:THR-L |
| Spiral Vortex | Spiral channels | Rcl-2 Fls-1 Nse+2 | N:THR-M |
| Dragonfly Light | Winged light brake | Rcl-2 Wgt-1 Dur-1 | N:THR-M |
| Dust-Guard Desert | Vents face away from the ground | Rcl-2 Nse+3; no dust cloud | N:THR-M |
| Pocket-Tilt Magnum | Magnum-rated brake | Rcl-3 Nse+3 Dur+1 | N:THR-L MAG |
| Anti-Materiel Jumbo | Huge two-chamber brake | Rcl-4 Nse+4 Wgt+3 | N:HVY THR-L |
| Hunting Trophy Slim | Quiet-ish and low profile | Rcl-1 Nse+1 | N:THR-M |
| Brake-Mount Integral | Unthreaded barrel brake | Rcl-2 Nse+2 | G:PIN |
| Shotgun Port Gale | Ported brake tube | Rcl-2 Spr+1 | N:CHK |

---

## 10. Flash Hiders

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Trident Prong | Three open prongs | Fls-2 Wgt 0 | N:THR-M |
| Aviary Birdcage | Slots around a closed cage | Fls-2 Rcl-1 | N:THR-M |
| Cinder Bladed | Blades split the flash | Fls-3 Nse+1 | N:THR-M |
| Closed-Tine Tube | Closed tines hold flash in | Fls-3 Dur+1 | N:THR-M |
| Dusk Ring | Low-profile ring for night use | Fls-2 Nse 0 Hnd+1 | N:THR-M |
| Spark Veil | Fine-mesh cone | Fls-3 Rcl+1 | N:THR-M |
| Torch Splitter | Sends flash sideways | Fls-2 Acc+1 | N:THR-M |
| Smoke Dispersal Cone | Cone that diffuses smoke | Fls-2 smoke-1 | N:THR-M |
| Pistol Mini Tines | Small pistol hider | Fls-2 Wgt 0 | N:THR-S |
| Heavy Cage Magnum | Withstands hot loads | Fls-3 Dur+2 Wgt+1 | N:THR-L |
| Muzzle Shroud Hide | Full-diameter hider | Fls-4 Hnd-1 Wgt+1 | N:THR-L |
| Pinned Fixed Hider | Permanently attached | Fls-2 | G:PIN |
| Shotgun Cup Hider | Cup-shaped flash reducer | Fls-2 Spr+1 | N:CHK |
| Mirage Breaker | Cuts mirage above the barrel | Fls-1 Zm+1 | N:THR-M |

---

## 11. Suppressors

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Thimble Micro | Tiny pocket can | Nse-2 Wgt+0 Rng-1 | N:PST, THR-S |
| Hush Mid-Pistol | Standard pistol can | Nse-3 Wgt+1 Hnd-1 | N:PST, THR-S |
| Whisper Long | Long pistol can | Nse-4 Wgt+2 Hnd-2 | N:PST, THR-S |
| Pip Rimfire Disposable | Single-use rimfire can | Nse-4 Dur-3 (spent after 200 shots) | N:RIM |
| Needle Titanium | Light rimfire tube | Nse-3 Wgt-2 | N:RIM THR-S |
| Cricket Compact | Short carbine can | Nse-2 Wgt+1 Hnd-1 | N:INT THR-M |
| Muffle-7 | Standard rifle can | Nse-3 Wgt+1 Rng-1 | N:INT/BTL THR-M |
| Cathedral High-Cap | Large volume, deep silence | Nse-5 Wgt+3 Hnd-3 | N:BTL THR-L |
| Chameleon Modular | Reconfigure length | Nse-2 to -4, Draw 3s | N:THR-M |
| Dew Wet-Can | Liquid-filled, extra quiet at first | Nse-4 first 3 shots, then -2 | N:THR-M |
| Spine Monocore | Single-core design | Nse-3 Wgt-1 Rel+1 | N:THR-M |
| Chimney Stack | Stacked sections | Nse-3 Wgt+2 Acc+1 | N:THR-L |
| Hush-Gauge Shotgun | Large-diameter shell can | Nse-3 Wgt+3 Spr+1 | N:CHK |
| Drumroll Support | Heavy sustained-fire can | Nse-3 Hot+2 Dur+2 Wgt+3 | N:BTL THR-L |
| Hush Thunder AM | Anti-materiel suppressor | Nse-4 Wgt+4 Rng-1 | N:HVY |
| Gale Flow-Through | Low back-pressure design | Nse-3 Rel+1 gas+1 | N:THR-M |
| Shroud-Can Handguard | Suppressor over the barrel doubling as handguard | Nse-3 Hnd-1 Wgt+2 | N:SUP, G:rail slot |
| Field Kit Wrap-Can | One-use disposable can | Nse-2 Dur-3 | N:THR-M |
| Overwatch Long Silencer | Thin and long for snipers | Nse-4 Rng-1 Hnd-3 Wgt+2 | N:BTL THR-L |
| Lantern Glow | Reduces flash and noise together | Nse-3 Fls-2 Wgt+2 | N:THR-M |

---

## 12. Thread Adapters and Mounts

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard Thread Adapter | Converts one thread class to another | Wgt+0 | N:THR-x G:THR-y |
| Reducer Collar | Steps a large mount down to a smaller bore | Wgt+0 Acc-1 | N:THR-L G:THR-S |
| Quick-Detach Mount | Fast attach and detach | Draw: 1s, Acc-1 | G:QD |
| Piston-Lock Booster Mount | Reduces recoil on a can | Rcl-1 Wgt+1 | N:SUP |
| Pinless Muzzle Cuff | Clamps over an unthreaded barrel | Acc-1 Dur-1 | G:THR-M |
| Ratchet Dial Mount | Adjustable lock | Acc+1 Draw: 2s | G:QD |
| Rapid-Swap Shuttle | Swap brake and can in one second | Draw: 1s Wgt+1 | G:QD x2 |
| Shim Alignment Ring | Aligns heavy cans | Acc+1 Wgt+0 | N:SUP |
| Rimfire Adapter | Fits rimfire-size threads | Wgt-1 | N:RIM THR-S |
| Shotgun Choke Adapter | Lets muzzle devices fit a choke thread | Spr+1 | N:CHK G:THR-M |
| Proof Cap Protector | Keeps threads from damage | Dur+1 | cosmetic |
| Pinned Permanent Mount | Permanent mount, rugged | Dur+2; no swap | G:PIN |

---

## 13. Bayonets and Muzzle-End Attachments

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Spike Fold-Out | Folding spike under the barrel | Mel+1 Draw: 1s Hnd-1 | N:LUG |
| Knife Bayonet | Classic blade | Mel+2 Hnd-1 | N:LUG |
| Sword Bayonet | Long, heavy blade | Mel+3 Hnd-2 Wgt+1 | N:LUG |
| Socket Bayonet | Fits around the muzzle | Mel+2 Acc-1 | N:LUG |
| Tanto Bayonet | Thick, armor-piercing tip | Mel+2 vs armor+1 | N:LUG |
| Saw-Back Bayonet | Sawback blade for utility | Mel+1 util+1 | N:LUG |
| Bayonet-Wirecutter | Doubles as a wirecutter | Mel+1 util+2 | N:LUG |
| Bayonet-Bipod Hybrid | Bayonet-mounted legs | Rcl-1 Mel+1 Wgt+1 | N:LUG |
| Breacher Knocker | Muzzle spike for doors | Mel+1 breach+2 | N:THR-M |
| Muzzle Hook | Lets you climb or pull | util+2 Wgt+1 | N:THR-M |
| Spigot Grenade Ring | Rifle grenade adapter | Rcl+1 | N:THR-M G:grenade |
| Muzzle Flag Marker | Visible team marker | Detect+1 | cosmetic |
| Ceremonial Sabre Lug | Show piece | Mel+1 prestige | N:LUG |
| Entrenching Blade Lug | Digging blade | Mel+1 util+1 | N:LUG |

---

## 14. Choke Tubes

| Name | Identity | Spread | Stats | Tags |
|---|---|---|---|---|
| Cylinder | No constriction | Spr+3 | Rng-2 | N:CHK |
| Skeet | Barely tight | Spr+2 | Rng-1 | N:CHK |
| Improved Cylinder | Light constriction | Spr+1 | Rng 0 | N:CHK |
| Light Modified | Slightly tight | Spr 0 | Rng+0 | N:CHK |
| Modified | Medium pattern | Spr-1 | Rng+1 | N:CHK |
| Improved Modified | Dense | Spr-2 | Rng+1 | N:CHK |
| Full | Tight, long reach | Spr-3 | Rng+2 | N:CHK |
| Extra-Full Turkey | Very tight | Spr-4 | Rng+3 Dur-1 | N:CHK |
| Waterfowl Steel-Safe | Rated for hard shot | Spr-2 | Dur+2 | N:CHK |
| Ported Choke | Vent holes tame rise | Spr-1 | Rcl-1 Nse+1 | N:CHK |
| Extended Choke | Sticks out of the muzzle | Spr varies | Dur+1 Hnd-1 | N:CHK |
| Rifled Slug Choke | Spins slugs | Spr-3 | Acc+2 | N:CHK |
| Adjustable Dial Choke | Rotates to tighten or open | Spr+3 to -3, Draw 1s | Wgt+1 | N:CHK |
| Duckbill Spreader | Flattened horizontal pattern | Spr+2 horizontal | Rng-1 | N:CHK |
| Cross-Cut Diffuser | Cross-shaped pattern | Spr+3 | Rng-2 | N:CHK |
| Hi-Vis Tube | Colored for aiming | Spr 0 | Zm+1 | N:CHK |
| Tungsten-Rated | Heavy-shot tube | Spr-2 | Dmg+1 | N:CHK |
| Suppressor-Compatible Choke | Mount for a shell can | Spr 0 | G:SUP | N:CHK |
| Flash Choke | Dampens flash | Spr 0 | Fls-2 | N:CHK |
| Breach Standoff Choke | Breaching tool | Spr+1 | breach+2 | N:CHK |

---

## 15. Hybrids and Utility Muzzle Devices

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Brake-Flash Combo | Brake plus hider | Rcl-1 Fls-1 Nse+1 | N:THR-M |
| Comp-Can Mount | Compensator that accepts a can | Rcl-1 | N:THR-M G:SUP |
| Blank Firing Adapter | Training only | Dmg 0, no live fire | N:THR-M |
| Muzzle Cap Cover | Protects the bore | Dur+1 | cosmetic |
| Barrel Weight Sleeve | Weighted sleeve | Acc+1 Hnd-1 Wgt+2 | N:THR-M |
| Harmonic Tuner | Adjustable weight, accuracy up | Acc+2 Draw: tuning 5s | N:THR-M |
| Barrel Damper Ring | Reduces vibration | Acc+1 Wgt+1 | none |
| Heat Shroud Sleeve | Heat guard | Hot-2 Wgt+1 | none |
| Muzzle Chronograph | Reads velocity | Zm 0, data+1 | N:THR-M |
| Muzzle Light | Torch on the muzzle | Detect+1 | N:THR-M |
| Tracer Marker | Marks shots | Detect+1 Fls+1 | N:THR-M |
| Bore Guide | Cleaning aid | Dur+1 | cosmetic |

---

# Magazines and Feed Systems: Game Catalog

**Legend.** Every stat is a modifier relative to the part's class baseline.
- `Cap` is rounds held.
- `Wt` is weight.
- `Hnd` is handling and swing speed.
- `Rld` is reload speed.
- `Rel` is reliability (jam resistance).
- `Rec` is recoil.
- `Noi` is noise.
- `Dur` is durability.
- `Con` is concealment.
- `+`, `++` and `-` show direction and strength.

**Tags.**
- `REQ:` means the part needs a compatible host.
- `PROV:` means the part grants a slot, tag or ability.
- `Well-S`, `Well-P`, `Well-R` and `Well-H` are the sidearm, SMG, rifle and heavy magazine-well standards.
- Calibre classes are `L` (light), `M` (medium), `H` (heavy) and `Sh` (shell).
- `Top-Cover` and `Belt-Cover` are receiver feed variants. `Tube-U` is an under-barrel tube, `Tube-B` a buttstock tube and `Tube-Lat` a side-mounted tube.
- `Clip-Bridge` is a charger-guide receiver.

---

## 1. Single-Stack Box Magazines

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Harrowgate Slimline 8 | Classic slim sidearm mag, disappears in the grip | Cap 8, Con ++, Rel +, Wt - | REQ: Well-S |
| Kestrel Pocketeer 6 | Tiny backup mag, stubby and flush | Cap 6, Con +++, Hnd +, Rld + | REQ: Well-S, PROV: Flush-Fit |
| Brannock Service 10 | Steel workhorse, balanced everything | Cap 10, Rel ++, Dur ++, Wt + | REQ: Well-S |
| Orlov M-Stack 7 | Long-throated mag for heavy cartridges | Cap 7, Rec +, Dmg-calibre H, Wt + | REQ: Well-S, Cal H |
| Pale Meridian Needle 12 | Extra-long single column, lots of length | Cap 12, Hnd -, Con -, Rel + | REQ: Well-S |
| Voss Match Single | Hand-polished feed lips, tight tolerances | Rel +++, Acc +, Rld -, Cost ++ | REQ: Well-S, Tag: Match-Grade |
| Dunmore Bolt-Mag 5 | Rifle single-stack, slim and reliable | Cap 5, Rel ++, Hnd +, Wt - | REQ: Well-R |
| Granitewick Hunter 4 | Hunting-rifle compact box, quiet shell guides | Cap 4, Noi +, Con +, Wt -- | REQ: Well-R |
| Tallow Rim Mag 6 | Specialised for rimmed rounds, never double-feeds | Cap 6, Rel ++ (rimmed), Rld - | REQ: Well-R, Cal Rimmed |
| Ashcroft Bantam 3 | Mini hide-away mag for precision builds | Cap 3, Wt --, Hnd ++, Rld ++ | REQ: Well-R, Tag: Precision |
| Marlowe Hybrid Single | Steel body with polymer feed lips, hush-rattle | Cap 9, Noi +, Rel +, Dur + | REQ: Well-S |
| Kellan Trench 5 | Dirt-proof sealed single-stack, slow to seat | Rel +++ (dirty), Rld --, Wt + | REQ: Well-R, PROV: Sealed |

---

## 2. Double-Stack and Dual-Feed Box Magazines

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Harrowgate Stagger 15 | Standard double-stack, the baseline everything is balanced against | Cap 15, Rel +, Wt 0 | REQ: Well-S |
| Harrowgate Stagger 17 | Full-length double-stack, grip-length extension | Cap 17, Hnd -, Con - | REQ: Well-S |
| Kestrel Wide-Body 20 | Fat mag, huge capacity, grip bulks up | Cap 20, Hnd --, Wt +, Con -- | REQ: Well-S |
| Voss-Lindqvist SMG Stack 25 | Short wide staggered mag, curved for SMGs | Cap 25, Rld +, Hnd 0 | REQ: Well-P |
| Voss-Lindqvist SMG Stack 32 | Long stick for suppressive bursts | Cap 32, Hnd -, Rec -, Rld -- | REQ: Well-P |
| Brannock Rifle Stick 20 | Straight-sided rifle mag, solid and stackable | Cap 20, Rel ++, Dur ++, Wt + | REQ: Well-R |
| Brannock Rifle Stick 30 | Standard assault-rifle mag, the all-rounder | Cap 30, Rel +, Wt + | REQ: Well-R |
| Orlov Banana 30 | Curved dual-stack for tilted feed angle | Cap 30, Rel ++, Hnd +, Prone - | REQ: Well-R, PROV: Curved |
| Pale Meridian Twin-Tier 45 | Oversized extended dual-stack, near drum capacity | Cap 45, Hnd --, Wt ++, Prone -- | REQ: Well-R |
| Tallow Compact 10 | Short double-stack for carbines, hides under stocks | Cap 10, Hnd ++, Con ++ | REQ: Well-R |
| Dunmore Squad Mag 24 | Mid-size, balances prone and standing use | Cap 24, Prone +, Rld + | REQ: Well-R |
| Ashcroft Heavy Stack 18 | Heavy-calibre double-stack, shell-reinforced | Cap 18, Rec +, Dur +++, Wt ++ | REQ: Well-H, Cal H |
| Marlowe Twin-Column Battle 40 | Capacity-first dual column | Cap 40, Wt ++, Rld - | REQ: Well-R |
| Kellan Translucent 30 | See-through window, rounds-left display | Cap 30, Dur -, PROV: Ammo-Count-Visible | REQ: Well-R |

---

## 3. Drum Magazines

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Hargreave Pan 50 | Flat pan magazine for light guns, low profile | Cap 50, Wt +, Hnd -, Prone + | REQ: Well-P, Top-Cover |
| Hargreave Saucer 75 | Wide pan, huge round count, bulky | Cap 75, Wt ++, Hnd -- | REQ: Well-P |
| Veldt Barrel Drum 100 | Classic round drum, big and loud | Cap 100, Noi +, Wt +++, Hnd --- | REQ: Well-R |
| Veldt Twin-Pod 120 | Two connected drums, ambidextrous feed | Cap 120, Wt +++, Hnd ---, Rld -- | REQ: Well-R |
| Cobalt Quickwind 60 | Smaller drum, spring wound fast | Cap 60, Rld +, Hnd -, Wt + | REQ: Well-P |
| Larch Lightdrum 45 | Polymer drum, cheap and brittle | Cap 45, Wt -, Dur --, Rel - | REQ: Well-S |
| Ashcroft Siege Drum 150 | Heavy drum for sustained fire, tripod-ready | Cap 150, Wt ++++, Hnd ----, Rec - | REQ: Well-R, Tag: Mounted |
| Tallow Spinner 70 | Spring-driven revolving drum, rattles | Cap 70, Rel -, Noi ++, Rld + | REQ: Well-P |
| Orlov Tanker 100 | Armoured drum, takes a hit | Cap 100, Dur +++, Wt +++ | REQ: Well-R |
| Marlowe Snail 90 | Wide-shallow drum, tight to the body | Cap 90, Hnd -, Con + | REQ: Well-P |

---

## 4. Helical / Spiral Magazines

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Coilspire 100 | Long tube, spiral feed, slim body | Cap 100, Wt +++, Hnd --, Rel - | REQ: Well-R |
| Coilspire Shorty 50 | Half-length coil, easier to swing | Cap 50, Wt ++, Hnd - | REQ: Well-P |
| Corkscrew Match 60 | Accurate feed, slow load | Cap 60, Rel +, Rld --- | REQ: Well-R |
| Whirlfeed Sidearm 30 | Pistol-class spiral | Cap 30, Hnd -, Con - | REQ: Well-S |
| Auger Stack 120 | Mid-barrel loading, oversized | Cap 120, Wt ++++, Hnd ---- | REQ: Well-H |
| Tallow Helix 40 | Light, quiet spring feed | Cap 40, Noi ++, Rel 0 | REQ: Well-P |
| Orlov Spindle 80 | Dual-helix interlaced, balanced | Cap 80, Wt ++, Rld - | REQ: Well-R |
| Pale Meridian Ribbon 70 | Flat helix, slim profile | Cap 70, Con +, Hnd - | REQ: Well-P |
| Kestrel Bore-Wind 55 | Sealed, dirt resistant | Cap 55, Rel ++, Rld -- | REQ: Well-R, PROV: Sealed |

---

## 5. Tube Magazines

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Underslung Tube 5 | Classic under-barrel tube | Cap 5, Hnd 0, Rld -- | REQ: Tube-U, Cal Sh |
| Underslung Tube 7 | Extended under-barrel tube | Cap 7, Hnd -, Wt + | REQ: Tube-U, Cal Sh |
| Underslung Tube 9 | Barrel-length tube, huge cap | Cap 9, Hnd --, Wt ++ | REQ: Tube-U, Cal Sh |
| Over-Under Duo | Two tubes, swap ammo types on the fly | Cap 6+6, Wt ++, PROV: Dual-Ammo | REQ: Tube-U, Cal Sh |
| Buttstock Tube 8 | Tube hidden in the stock | Cap 8, Hnd +, Rld -, Con + | REQ: Tube-B |
| Buttstock Reservoir 12 | Long stock tube, rod-feed | Cap 12, Hnd -, Prone + | REQ: Tube-B |
| Side-Saddle Tube 4 | Short side tube, quick cheek access | Cap 4, Rld +, Hnd + | REQ: Tube-Lat |
| Speed-Load Gate Tube | Open gate, fast reload | Cap 6, Rld +++, Rel - | REQ: Tube-U |
| Pump Rack Tube | Pump-optimised, extra smooth cycle | Cap 6, Rel +, Rec - | REQ: Tube-U, Tag: Pump |
| Hunter Tube 3 | Law-compliant limited tube | Cap 3, Wt --, Hnd ++ | REQ: Tube-U |
| Lever Loop Tube | Lever-action tube, slim and long | Cap 10, Hnd -, Con -, Rel + | REQ: Tube-U, Tag: Lever |

---

## 6. Belt and Box Feeds

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Cloth Belt 50 | Cheap cloth belt, easy to drape | Cap 50, Wt -, Rel - | REQ: Belt-Cover |
| Metal Link Belt 100 | Standard disintegrating link, sturdy | Cap 100, Rel +, Wt + | REQ: Belt-Cover |
| Metal Link Belt 200 | Long belt, hangs from the shoulder | Cap 200, Wt ++, Hnd -- | REQ: Belt-Cover |
| Belt Box 100 | Side box holding the belt neatly | Cap 100, Wt ++, Hnd -, Rld + | REQ: Belt-Cover |
| Belt Box 250 | Large box, supports sustained fire | Cap 250, Wt +++, Hnd --- | REQ: Belt-Cover, Tag: Mounted |
| Pouch Belt 25 | Mini pouch for light MGs | Cap 25, Wt -, Hnd ++ | REQ: Belt-Cover |
| Tank Chain 500 | Huge belt for vehicle guns | Cap 500, Wt ----, PROV: Vehicle-Only | REQ: Belt-Cover, Tag: Vehicle |
| Quiet Link 100 | Rubber-coated, quiet, wears faster | Cap 100, Noi ++, Dur - | REQ: Belt-Cover |
| Dual-Belt Switcher | Two belts, swap ammo types mid-fire | Cap 100+100, Wt ++, PROV: Dual-Ammo | REQ: Belt-Cover |
| Reinforced Brass Link | Slow-loading but never snaps | Cap 100, Rel +++, Wt ++, Rld -- | REQ: Belt-Cover |

---

## 7. Internal / Fixed Magazines

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Fixed Box Mag 5 | Fixed box magazine, load from top | Cap 5, Hnd +, Rel +, Wt - | REQ: Rcv-Int |
| Fixed Box Mag 10 | Longer fixed box | Cap 10, Rel +, Wt 0 | REQ: Rcv-Int |
| Hinged Floor-Plate Mag | Drops open from below for rapid unloading | Cap 5, Rld ++, Rel + | REQ: Rcv-Int |
| Internal Rotary 6 | Rotating internal cylinder-feed | Cap 6, Hnd +, Rld -- | REQ: Rcv-Int |
| Revolving Cylinder 6 | Classic cylinder, speed-loader ready | Cap 6, Rel +++, Rec + | REQ: Rcv-Cyl, PROV: Speedloader-Slot |
| Revolving Cylinder 8 | Heavy 8-shot cylinder | Cap 8, Wt +, Hnd - | REQ: Rcv-Cyl, PROV: Speedloader-Slot |
| Break-Action Pair | Two chambers, fast swap | Cap 2, Rld +, Rel +++ | REQ: Rcv-Break |
| Magazine Cut-Off Mag | Switch between single-shot and feed | Cap 7, PROV: Single-Shot-Mode | REQ: Rcv-Int |
| Tilt-Block Mag 4 | Falling-block internal | Cap 4, Rel +, Rec - | REQ: Rcv-Int |
| Multi-Barrel Cluster | Several barrels as magazine | Cap 4, Wt ++, Rld ---, Noi + | REQ: Rcv-Cluster |

---

## 8. Stripper Clips, En-Bloc and Chargers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Plain Stripper Clip 5 | Standard clip, push-down load | Rld +, Wt -- | REQ: Clip-Bridge, PROV: Clip-Slot |
| Stripper Clip 10 | Double clip, faster reload | Rld ++ | REQ: Clip-Bridge |
| En-Bloc 8 | Clip goes in with rounds, ejects when empty | Cap 8, Rld +, Rel + | REQ: Rcv-EnBloc |
| En-Bloc Ping | Distinctive ejection noise, tells the enemy | Cap 8, Noi +++ | REQ: Rcv-EnBloc |
| Charger Strip 6 | Pocket-friendly strip | Cap 6, Wt --, Con ++ | REQ: Clip-Bridge |
| Bandoleer Clips | Pre-loaded clip belt | Rld +, Wt +, Cap per clip 5 | REQ: Clip-Bridge |
| Paper Packet | Single-use packet, cheap, one-shot | Cap 5, Rel -, Cost -- | REQ: Clip-Bridge |
| Twin-Rail Guide | Dual-sided charger-guide | Rld ++, Rel + | REQ: Clip-Bridge |

---

## 9. Speedloaders and Loading Aids

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Round Speedloader 6 | Twist-release ring | Rld +++, Wt - | REQ: Speedloader-Slot |
| Moon Clip 6 | Thin flat clip, quick and cheap | Rld ++, Wt -- | REQ: Speedloader-Slot |
| Half-Moon Clip 3 | Half-clip, easy to carry | Rld +, Con ++ | REQ: Speedloader-Slot |
| Strip Loader 5 | Strip with flick-off feed | Rld ++, Rel + | REQ: Tube-U |
| Shell Holder Sleeve | Sleeve for shells, forearm-mounted | Rld +, Hnd - | REQ: Tube-U |
| Magazine Loader Tool | Hand tool to fill a mag faster | Rld off-combat ++ | PROV: Fast-Fill |
| Loader Block | Single-motion block | Rld ++, Wt + | REQ: Speedloader-Slot |
| Dump Pouch Loader | Drop rounds into a pouch for cylinder | Rld +, Con ++ | REQ: Speedloader-Slot |
| Loader Belt | Pre-cut ammo belt in cylinder rounds | Rld ++, Wt + | REQ: Rcv-Cyl |
| Tactical Triple Loader | Three loads at once | Rld ++++, Wt ++ | REQ: Speedloader-Slot |

---

## 10. Base Plates (Extended and Quick-Release)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Flush Plate | Standard, hides in grip | Hnd +, Con ++ | REQ: Any box mag |
| Extended +2 | Adds two rounds | Cap +2, Hnd - | REQ: Any box mag |
| Extended +5 | Adds five rounds, bulky | Cap +5, Hnd --, Con -- | REQ: Any box mag |
| Grip Extension Plate | Longer grip surface | Hnd +, Rec -, Con - | REQ: Any box mag |
| Rubber Bumper Plate | Soft, drop-safe | Dur +, Noi - | REQ: Any box mag |
| Quick-Release Plate | Pop out the mag fast | Rld ++, Rel - | REQ: Any box mag |
| Spring-Ejector Plate | Mag drops free instantly | Rld +++, Wt + | REQ: Any box mag |
| Weighted Tungsten Plate | Heavy, damps recoil | Rec ++, Wt ++ | REQ: Any box mag |
| Pull-Tab Plate | Handle for gloved hands | Rld +, Con - | REQ: Any box mag |
| Rail Plate | Mounts to rail, lights fit | PROV: Mag-Rail-Slot | REQ: Any box mag |
| Hex Plate | Pocket-proof, doesn't snag | Con +, Rel + | REQ: Any box mag |
| Reload-Counter Plate | Click counter for rounds fired | PROV: Ammo-Count | REQ: Any box mag |

---

## 11. Couplers and Multi-Mag Systems

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Parallel Clamp | Two mags side by side, flip to reload | Rld +++, Wt ++, Hnd - | REQ: Well-R, PROV: Dual-Mag |
| Jungle Tape | Tape or strap joins two mags | Rld ++, Rel - | REQ: Well-R |
| Swing-Coupler | Swing to fresh mag | Rld ++, Hnd - | REQ: Well-R |
| Tri-Clamp | Three-mag rack | Rld ++++, Wt +++ | REQ: Well-R |
| Slide-Coupler | Slides left or right | Rld +++, Wt +, Rel + | REQ: Well-R |
| Magwell Funnel | Funnel-shaped well for fast insert | Rld ++, Hnd - | PROV: Funnel-Well |
| Mag Dump Pouch Coupler | Strap on the pouch | Rld +, Con - | REQ: Pouch |
| Double-Stacked Pistol Link | Pistol mag joined end to end | Cap x2, Hnd --- | REQ: Well-S |

---

## 12. Followers and Springs

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard Follower | Baseline, nothing special | Rel 0 | |
| Tilt-Resist Follower | Fixes tilting, for dirty use | Rel ++ | |
| Weighted Follower | Heavy, reliable feed | Rel +, Wt + | |
| Self-Lubricating Follower | Smooth, low wear | Rel +, Noi - | |
| Glow Follower | Visible last-round warning | PROV: Last-Round-Glow | |
| Hold-Open Follower | Bolt locks back when empty | Rld +, Rel + | PROV: Bolt-Hold |
| Anti-Tilt Roller Follower | Roller spring track | Rel +++, Wt + | |
| Silent Follower | Rubber-tipped | Noi ++, Dur - | |
| Heavy Spring | Strong push, harder to load | Rel +, Rld - | |
| Light Spring | Easy to load, jams in dirt | Rld +, Rel - | |
| Variable-Rate Spring | Smooth through the whole mag | Rel ++, Cost + | |
| Wide-Coil Spring | Long life, bulky | Dur ++, Wt + | |

---

## 13. Pouches and Carriers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Belt Pouch Single | One mag on the hip | Rld +, Wt - | PROV: 1 Mag-Slot |
| Belt Pouch Double | Two mags, forward carry | Rld +, Wt + | PROV: 2 Mag-Slot |
| Chest Rig 4 | Four mags on the chest | Rld ++, Hnd - | PROV: 4 Mag-Slot |
| Chest Rig 8 | Full rack, heavy | Rld ++, Wt ++, Hnd -- | PROV: 8 Mag-Slot |
| Hidden Sleeve Pouch | Inside the sleeve | Con +++, Rld - | PROV: 1 Mag-Slot |
| Ankle Pouch | Backup mag | Con ++, Rld -- | PROV: 1 Mag-Slot |
| Drop Pouch | Dump empties safely | Rld +, Wt - | PROV: Dump-Slot |
| Tension Pouch | Strap holds the mag tight | Rel + | PROV: 2 Mag-Slot |
| Waist Rig Roll | Roll-up mag roll | Con +, Wt - | PROV: 3 Mag-Slot |
| Armour Plate Pouch | Pouch on armor | Def +, Wt ++ | PROV: 2 Mag-Slot |
| Quick-Draw Holster Mag | Mag pouch next to holster | Rld +++ | PROV: 1 Mag-Slot |
| Belt-Box Backpack | Holds belt boxes | Wt +++ | PROV: Belt-Slot |

---

## 14. Magazine-Mounted Accessories

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Mag Light | Small torch on the mag | Vis +, Wt + | REQ: Mag-Rail-Slot |
| Strobe Mag Light | Blinding flash | Vis ++, Noi 0 | REQ: Mag-Rail-Slot |
| Laser Mag Pointer | Aim aid on the mag | ADS +, Con - | REQ: Mag-Rail-Slot |
| Ammo Counter | Digital count | PROV: Ammo-Count | REQ: Mag-Rail-Slot |
| Tracer Counter | Last-3 tracer rounds | PROV: Last-Round-Warning | REQ: Mag-Rail-Slot |
| Mag Grip | Stabilising front grip | Rec -, Hnd + | REQ: Mag-Rail-Slot |
| Mag Bipod | Folding legs | Rec --, Prone +++ | REQ: Mag-Rail-Slot |
| Tether Strap | Never drop the mag | Rld -, Rel + | REQ: Mag-Rail-Slot |
| Quiet Cover | Muffles mag clatter | Noi + | REQ: Any box mag |
| Armour Skin | Reinforced shell | Dur +++, Wt + | REQ: Any box mag |

---

## 15. Magazine Body Materials

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Stamped Steel | Tough, cheap | Dur ++, Wt + | |
| Aluminium | Light, dents easily | Wt -, Dur - | |
| Polymer | Light, tough, quiet | Wt --, Noi + | |
| Reinforced Polymer | Steel-reinforced | Dur ++, Wt - | |
| Carbon-Fibre | Ultralight, expensive | Wt ---, Cost +++ | |
| Titanium | Premium | Dur +++, Wt -, Cost ++++ | |
| Translucent Poly | See rounds | PROV: Ammo-Visible | |
| Brass Plated | Classic look, heavy | Wt ++, Dur + | |
| Ceramic Coated | Dirt shedding | Rel ++ | |
| Fabric Composite | Soft, silent | Noi +++, Dur -- | |

---

## 16. Release and Retention Mechanisms

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Thumb Release | Press the button | Rld +, Rel + | |
| Paddle Release | Lever behind guard | Rld ++, Hnd - | |
| Heel Release | Slow retention | Rel +++, Rld -- | |
| Ambi Release | Both sides | Rld +, Cost + | |
| Auto-Drop | Mag drops when empty | Rld ++, Rel - | |
| Lock-Out Release | Cannot drop accidentally | Rel ++, Rld - | |
| Bolt-Catch Release | Release bolt and mag | Rld +, Hnd + | |
| Silent Release | Hush latch | Noi ++ | |

---

# Sights and Optics Catalog (game-level, fictional brands)

**Legend.** Stat deltas are relative to a bare rail or empty slot. ADS = aim-down-sight speed. FOV = peripheral view while aiming. Acc = precision at range. Rng = effective range. Wt = weight. Prof = sight-line height. Pwr = power or battery dependence. Rel = reliability. Vis = visibility in poor light. Sig = visual or thermal signature.
**Tags.** `REQ:` is what the part needs. `PROV:` is what it adds. `SLOT:` names a mount slot or footprint.
**Rail standards (fictional).** `Rail-A` is the common top rail. `Rail-K` is the keyed lightweight rail. `Rail-M` is the micro-rail. `Dove` is the fixed integral dovetail. `Cut-S/M/L` are direct-mount cutouts, small, medium and large.
**Tier hint.** C = common, U = uncommon, R = rare, E = exotic.

---

## 1. Front Iron Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Blade Post | Plain thin post, the default. | ADS +0, Acc +1, Vis -1 | REQ: FrontSightBase |
| Fat Hunter Bead | Big brass bead, quick in brush and timber. | ADS +2, Acc -1, FOV +1 | REQ: FrontSightBase |
| Tritium Dot Post | Glows faintly in the dark. | Vis +3 (dusk/night), Acc +0, Wt +0.02 | tritium (no Pwr), glow-visible Sig +1 |
| Fiber Chaser | Light-gathering fiber rod, bright by day. | Vis +2 (day), Rel -1 (snaps on hard hits) | REQ: FrontSightBase |
| Ring Ghost Front | Open ring that pairs with an aperture rear. | Acc +3, ADS -2 | PROV: ring-pairing; REQ: aperture rear for full bonus |
| Winged Guard Post | Armored wings protect the post. | Rel +3, FOV -1, Wt +0.05 | REQ: FrontSightBase |
| Knife-Edge Match | Razor-thin blade for precision. | Acc +4, Vis -2, ADS -1 | REQ: FrontSightBase |
| Gas-Block Integral | Front sight fused with the gas block. | Wt +0.1, Rel +2, no height swap | PROV: Dove; REQ: gas-block slot |
| Adjustable Globe | Hooded globe with swappable inserts. | Acc +3, Vis +1, ADS -1, Wt +0.06 | PROV: insert slots x3 |
| Square Tower | Wide square post, pairs with notch rears. | ADS +1, Acc +1 | notch-pairing bonus |
| Barrel-Band Ramp | Ramped band-mounted front for long barrels. | Rel +1, Prof +1 | REQ: long-barrel band slot |
| Muzzle-Clamp Bead | Clamps on at the muzzle with no gunsmith work. | ADS +1, Rel -1 | REQ: muzzle-end free (conflicts with brakes) |
| Cut-Wire Pin | Minimal pin, almost no weight. | Wt -0.03, Acc -1, FOV +2 | REQ: FrontSightBase |
| Folding Tall Front | Pairs with a tall flip-up rear. | Prof +2, stows under optics | PROV: co-witness helper |
| Reticle Shadow Post | Shadow-cut post that shades glare. | Glare -2, Vis +1 | REQ: FrontSightBase |

## 2. Rear Iron Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Notch Rear | Simple U-notch. | Baseline | REQ: RearSightBase |
| Peep Aperture | Small ring, very sharp picture. | Acc +3, FOV -2, Vis -2 | pairs with post front |
| Ghost Ring Wide | Thin wide ring, fast and forgiving. | ADS +2, Acc +1, FOV +1 | pairs with ring front |
| Buckhorn Classic | Wide horns frame the target. | FOV +2, Acc -1, Wt +0.02 | REQ: RearSightBase |
| Express Leaf | Folding leaves, ranges marked 100/200/300. | Rng +1 (stepped), ADS -1 | PROV: range steps x3 |
| Tangent Ladder | Tall elevated ladder for long shots. | Rng +3, Acc +2, ADS -3, Wt +0.1 | long-barrel pairing |
| Tritium Night Notch | Glowing dots flank the notch. | Vis +3 (low light), ADS +1 | tritium |
| Windage Micro-Dial | Clicky dial for wind and elevation. | Acc +3, Wt +0.08, Rel -1 | PROV: adjustment dials |
| Wedge-Cut Fast | Wide wedge with cut sides. | ADS +3, Acc -1 | REQ: RearSightBase |
| Armor Peep Hood | Hooded aperture, ignores glare. | Glare -3, FOV -2, Rel +2 | PROV: hood |
| Dual-Aperture Flip | Flip between large and tiny apertures. | ADS +2 (large), Acc +3 (small), Wt +0.05 | PROV: toggle |
| Receiver Cheek Sight | Mounted low on the receiver for hunting stocks. | Prof -1, FOV +1 | REQ: receiver cut Dove |
| Skeleton Notch | Open frame, minimal weight. | Wt -0.04, ADS +1, Rel -1 | REQ: RearSightBase |
| Scope-Clear Rear | Folds flat so a scope can sit above it. | Rel +1, PROV: scope clearance | co-witness safe |

## 3. Backup and Flip-Up Iron Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Spring Flip Pair | Basic flip-up front and rear. | Wt +0.18, Rel +1 | PROV: backup, stows flat |
| Offset Cant Iron | Canted irons, flip to the side. | Prof +1, ADS +1 (when switched) | pairs with offset logic |
| Tritium Flip Pair | Glow dots, no battery. | Vis +3, Wt +0.2 | tritium |
| Ultralite Polymer Flip | Cheap and very light. | Wt -0.1, Rel -2 | break risk on crits |
| Steel Duty Flip | Overbuilt metal. | Rel +3, Wt +0.3 | duty-grade |
| Low-Profile Fixed Backup | Always up, tiny. | Wt +0.08, FOV -1 | no stow, no spring |
| Dual-Height Backup | Two height settings for riser mounts. | Prof ±1, Wt +0.12 | PROV: riser-compatible |
| Auto-Pop Release | Pops up when the optic is lost. | ADS +2 (on pop), Wt +0.15 | trigger: optic-fail |

## 4. Red Dot and Reflex Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Nibble Micro-Dot | Tiny open emitter, ultra light. | Wt -, ADS +2, FOV +3, Rel -1, Pwr low | Cut-S, open |
| Brightview Tube Dot | Classic 1x tube with 30 mm body. | ADS +1, Rel +2, Pwr very low, Wt +0.2 | Rail-A, enclosed |
| Husk Enclosed Duty | Sealed duty reflex, rain and mud-proof. | Rel +4, FOV +1, Wt +0.15 | Cut-M, sealed |
| Wideglass Panorama | Huge window, fast pickup. | FOV +4, ADS +3, Wt +0.1, Rel -1 | Cut-L |
| Pistol Slip Dot | Slide-mounted pistol reflex. | ADS +2, Prof +1, Rel -1 | REQ: slide cut Cut-S |
| Solar Sipper | Solar-assisted, ignores battery drain. | Pwr none, Vis -1 (dim light) | solar |
| Night-Mode Cat-Eye | Auto-dims for night-vision gear. | Vis +2 (NV), Pwr +1 | PROV: NV-compatible |
| Dual-Dot Switch | Toggle between 2 and 6 MOA dots. | ADS +1, Acc +1, Wt +0.04 | switch |
| Ring-And-Dot Hybrid | Ring for close, dot for precision. | ADS +2, Acc +1 | hybrid reticle |
| Rusted Barn Dot | Cheap, flickers when hot. | Cost -, Rel -3, Pwr medium | junk-tier |
| Shake-Awake Motion Dot | Auto-on with motion, saves battery. | Pwr -3 (saves), ADS +0 | motion sensor |
| Blast Shield Dot | Hooded window against sand and spray. | Rel +3, FOV -1, Wt +0.1 | hooded |
| Magnetic Quick-Dot | Detach mount, stows in the pocket. | ADS +1, Wt +0.1 | PROV: quick-detach, REQ: Rail-M |
| Reaper Red/Green Dual | Switches red or green for different backgrounds. | Vis +1 (varied terrain), Wt +0.05 | color toggle |
| Tube Mini-Compact | 1x tube, 20 mm. | Wt -0.05, ADS +2, FOV +1 | Rail-M |
| Ward Crown Luxury | Premium glass, no distortion. | Acc +2, Rel +2, Cost +++ | Cut-M, E-tier |
| Pocket Peek Dot | Ultra-tiny emitter, shallow window. | FOV -2, Wt -0.1, ADS +1 | Cut-S, PROV: low-profile |
| Pro-Match Large Dot | Huge window for sport shooting. | FOV +4, ADS +2, Rel -1 | Cut-L |

## 5. Holographic Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Halo-1 Standard | Big window, big circle-dot. | FOV +4, ADS +2, Pwr high, Wt +0.3 | Rail-A |
| Halo Compact | Smaller, lighter. | FOV +2, Pwr high, Wt +0.2 | Rail-K |
| Duty Holo Sealed | Rugged sealed holo. | Rel +3, Wt +0.4 | Rail-A |
| Wide Eye Holo | Ultra-wide window, closest to unlimited field. | FOV +5, ADS +3, Wt +0.45 | Rail-A |
| Astigmatism Friendly | Crisp lines instead of a dot. | Acc +2 (for blurred eyes), Vis +1 | mod: accessibility |
| Night Holo | NV dimming to the lowest levels. | Vis +2 (NV), Pwr high | PROV: NV-compatible |
| Sparse Clean Holo | No frills, longer battery. | Pwr medium, Rel +1 | Rail-A |
| Dual Reticle Holo | Swap two reticle sets. | ADS +1, Acc +1 | PROV: reticle toggle |
| Hot-Swap Battery Holo | Side-load battery tray. | Rel +2 (field swap), Wt +0.05 | quick-battery |
| Mini Holo Mount | Pistol-caliber carbine slim holo. | Wt -0.15, Rng -1 | Rail-M |

## 6. Prism Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Glimmer Prism 2x | Compact 2x with etched reticle. | Zoom 2x, Rel +3, Pwr none (reticle works unlit) | Rail-A |
| Etched Prism 3x | 3x prism that works with a dead battery. | Zoom 3x, Rng +1, FOV -1 | Rail-A |
| Prism Brick 4x | Heavy 4x, high glass quality. | Zoom 4x, Rng +2, Wt +0.45 | Rail-A |
| Prism Slim 1.5x | Thin, nearly 1x. | Zoom 1.5x, ADS +1, Wt -0.1 | Rail-K |
| Ranger Prism | BDC ladder to 500m. | Zoom 3x, Rng +2 | BDC reticle |
| Night Prism | Illumination fits NV. | Vis +2, Pwr low | NV |
| Rugged Prism 5x | Fixed 5x tank. | Zoom 5x, Rel +4, Wt +0.6, FOV -2 | Rail-A |
| Compact Prism Pistol-Carbine | For short barrels. | Wt -0.2, Zoom 2x | Rail-M |
| Triple Reticle Prism | Pick from three reticles. | ADS +0, Acc +1 | reticle toggle |
| Fisheye Prism | Wide FOV, small distortion. | FOV +3, Acc -1 | wide-angle |

## 7. Fixed-Power Scopes

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Pinewood 2.5x | Light hunting scope. | Zoom 2.5x, Rng +1, Wt +0.3 | Rail-A rings |
| Sentinel 4x | Reliable all-rounder. | Zoom 4x, Rng +2, Rel +2 | Rail-A rings |
| Bruiser 6x | Beefy tube. | Zoom 6x, Rng +3, Wt +0.7, Rel +3 | Rail-A rings |
| Scout Long-Eye Relief | Forward-mounted, keeps both eyes open. | Zoom 2.5x, FOV +2, ADS +1 | REQ: forward rail slot |
| Hawkeye 8x | Fixed 8x with fine reticle. | Zoom 8x, Acc +3, ADS -2, Wt +0.9 | Rail-A rings |
| Mil Fixed 10x | Precision fixed 10x with a ranging reticle. | Zoom 10x, Rng +4, Wt +1.2 | PROV: ranging reticle |
| Speed Scope 3x | Fast pickup. | Zoom 3x, ADS +2, FOV +1 | Rail-K |
| Zen Pistol Scope | Long eye relief for handguns. | Zoom 2x, Rng +1, Wt +0.25 | REQ: top slot (pistol) |
| Brass Antique Tube | Vintage look and charm. | Zoom 4x, Rel -2, Acc -1 | cosmetic bonus |
| Lead-Glass Bullseye | Super sharp, narrow field. | Acc +4, FOV -3 | R-tier |
| Rimfire Tiny Scope | Light scope for small calibers. | Zoom 3x, Wt -0.2, Rng -1 | rimfire-only |
| Dovetail Fixed Hunter | Built-in mount. | Rel +2, Wt +0.1, Prof -1 | REQ: Dove |

## 8. Low-Power Variable Optics (LPVO)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Fortis 1-6x | Classic LPVO, true 1x. | Zoom 1-6x, ADS +0, Wt +0.7 | Rail-A, 1x true |
| Swift 1-4x | Short and light. | Zoom 1-4x, Wt +0.45, ADS +1 | Rail-K |
| Reaper 1-8x | Wide zoom range, heavy. | Zoom 1-8x, Wt +0.9, Rng +3 | Rail-A |
| Dual-Focal LPVO | Reticle sized to magnification. | Zoom 1-6x, Acc +2 | FFP |
| Night-Illuminated LPVO | Daylight-bright reticle. | Vis +2, Pwr low | illum |
| Rugged LPVO | Mil-spec tube. | Rel +4, Wt +0.95 | Rail-A |
| Compact LPVO 1-3x | Handy for close ranges. | Zoom 1-3x, Wt +0.3 | Rail-K |
| Lens Cap Flip LPVO | Includes caps. | Rel +1 | cosmetic |
| CQB LPVO | Wide eyebox, fast. | ADS +2, FOV +2 | Rail-A |
| Match LPVO 1-10x | Precision stretch. | Zoom 1-10x, Acc +3, Wt +1.1 | Rail-A |
| Sniper-Lite 3-9x | Light hunting variable. | Zoom 3-9x, Wt +0.5 | Rail-A |

## 9. Mid-Range Variable Scopes

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Woodsman 2-7x | Light brush scope. | Zoom 2-7x, Wt +0.4 | Rail-A rings |
| Ranger 3-9x | Classic hunting scope. | Zoom 3-9x, Rng +3 | Rail-A rings |
| Field Marshal 4-12x | Heavier, better glass. | Zoom 4-12x, Rng +4, Wt +0.8 | Rail-A rings |
| Parallax Dial 3-12x | Side parallax dial. | Acc +2, Wt +0.7 | PROV: parallax |
| Rimfire 3-9x | Cheap and light. | Wt +0.3, Rel -1 | rimfire |
| Brush Buster 2-10x | Wide FOV at low power. | FOV +2, Rng +3 | Rail-A rings |
| Tactical 4-14x | Bigger turret set. | Acc +3, Wt +1.0 | PROV: turrets |
| Pistol-Caliber Variable | For handgun caliber carbines. | Zoom 1.5-5x | Rail-A |
| Heritage Wood-Finish | Cosmetic and a stat. | Rel +1, FOV +1 | cosmetic |

## 10. Long-Range Scopes

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Longarm 5-25x | Precision glass, big turrets. | Zoom 5-25x, Rng +6, Wt +1.4 | Rail-A rings |
| Grand Sentinel 6-24x | Wide zoom range. | Rng +6, Acc +4, Wt +1.3 | Rail-A rings |
| Titan 8-32x | Extreme zoom. | Zoom 8-32x, Rng +7, FOV -3, Wt +1.6 | needs stable support |
| Eagle 4-20x | Lighter long-range tube. | Zoom 4-20x, Wt +1.1 | Rail-A rings |
| FFP Mil Scope | Reticle scales with zoom. | Acc +4 | FFP, ranging |
| SFP Hunter Scope | Reticle fixed size. | ADS +1 | SFP |
| Ballistic Computer Scope | Auto elevation. | Rng +5, Pwr high | PROV: auto-hold |
| Ultra-Wide Long Scope | Wide field at high zoom. | FOV +3, Wt +1.5 | R-tier |
| Zero-Stop Turret Scope | Zero stop, simple. | Rel +2 | PROV: zero-stop |
| Illuminated Long Scope | Bright etched reticle. | Vis +2, Pwr low | illum |

## 11. Thermal Optics

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Heat Lens 1x | Basic thermal for close ranges. | Vis +4 (dark/smoke), FOV +1 | Rail-A, Pwr high |
| Heat Lens 4x | Mid thermal. | Zoom 4x, Rng +3 | Pwr high |
| Hunter Thermal | Warm-body highlights. | Vis +5 (night) | Pwr high |
| Clip-On Thermal | Clips in front of a day scope. | Wt +0.6 | PROV: stacking |
| Pocket Thermal Monocular | Handheld scanner. | Rng +4 scan | no weapon slot |
| Smoke Piercer | Cuts through smoke and fog. | Vis +4 (smoke) | Pwr high |
| White-Hot / Black-Hot Toggle | Palette swap. | Acc +1 | toggle |
| Cheap Bolometer | Low-res. | Vis +2, Cost -- | C-tier |
| Dual-Sensor Thermal | Day and heat in one. | ADS -1, Wt +1.2 | PROV: dual mode |
| Stealth Thermal | Low glow on the screen. | Sig -2 | Pwr high |

## 12. Night Vision Optics

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Green-Phosphor Scope | Classic green night scope. | Vis +4 (night), Pwr medium | Rail-A |
| White-Phosphor Scope | Sharper contrast. | Acc +1 | Pwr medium |
| Clip-On NV | Clip-on in front of a day scope. | Wt +0.5 | PROV: stacking |
| NV Reflex Combo | NV scope with an IR dot. | ADS +1 | IR-dot |
| Gen-Lite NV | Cheap and noisy. | Vis +2, Acc -1 | C-tier |
| Gen-Prime NV | Premium crisp image. | Vis +5, Acc +2 | R-tier |
| Wide-FOV NV | Wide view. | FOV +3 | Wt +0.7 |
| IR Illuminator Combo | Built-in IR lamp. | Sig +2 (visible to NV) | Pwr high |
| Daylight-Safe NV | Survives bright light. | Rel +2 | auto-shut |

## 13. Magnifiers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Flip-To-Side 3x | Swings out of the way. | Zoom 3x, Wt +0.35 | REQ: 1x optic ahead |
| Fixed 4x Magnifier | Fixed behind the dot. | Zoom 4x, Wt +0.45 | REQ: 1x optic ahead |
| Quick-Detach 2x | Light magnifier. | Zoom 2x, Wt +0.25 | QD |
| Compact 3x | Short body. | Wt +0.25 | REQ: Rail-K |
| Ranger 5x Magnifier | Heavy 5x. | Zoom 5x, Rng +3 | REQ: 1x optic |
| Wide-View 3x | Wide window. | FOV +2 | REQ: 1x optic |
| Pivot Magnifier | Pivot in place. | ADS +1 | cosmetic |
| Night Magnifier | NV-compatible. | Vis +2 | Pwr none |

## 14. Offset Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| 45-Degree Mini Dot | Canted mini reflex. | ADS +2 (side), Prof +1 | PROV: offset slot |
| 45-Degree Iron Pair | Canted irons. | Wt +0.15 | PROV: offset slot |
| Side-Rail Micro | Mini dot mounted on the side. | Wt +0.1 | REQ: side rail |
| Rotating Offset Mount | Rotate on demand. | ADS +1 | REQ: Rail-K |
| Offset Laser Combo | Laser for point shooting. | Sig +1 | laser |
| Spare Mini Reflex | Backup emitter. | Wt +0.08 | duplicate |
| Fold-Down Offset | Folds flat. | Rel +1 | flat stow |
| Tall Offset Riser | Offset for tall optics. | Prof +2 | riser |

## 15. Laser Sights

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Red Laser Dot | Visible dot. | ADS +3 (hip), Sig +2 | Rail-M, Pwr low |
| Green Laser | Bright by day. | Vis +2, Sig +2 | Pwr medium |
| IR Pointer | Visible only through NV. | Sig -1 | NV-only |
| Flashlight-Laser Combo | Light plus laser. | Wt +0.2 | PROV: light |
| Pistol Guide-Rod Laser | Built into the guide. | Wt +0.05 | pistol |
| Grip Laser | In the grip. | ADS +2 | grip slot |
| Trigger-Guard Laser | Clamps on the guard. | Wt +0.08 | pistol |
| Pulse Laser | Pulsed, hard to spot. | Sig +1 | Pwr medium |
| Range-Finder Laser | Reads range. | Rng +2 (aim assist) | Pwr high |
| Dual IR/Visible | Switch modes. | Wt +0.18 | toggle |

## 16. Reticle Types

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Plain Crosshair | Simple. | Baseline | all scopes |
| Duplex | Thick edges, thin center. | ADS +1, Acc +1 | scopes |
| BDC Ladder | Drop-compensating marks. | Rng +2 | scopes |
| Mil-Dot | Dots for range estimation. | Acc +2 | scopes |
| Christmas Tree | Wide holdover grid. | Rng +3, ADS -1 | scopes |
| Circle-Dot | Circle plus dot. | ADS +2 | dots |
| Chevron | Arrow for fast pickup. | ADS +2 | LPVO |
| Horseshoe | Open ring. | ADS +3 | LPVO |
| Segmented Circle | Segments for lead. | Acc +1 | LPVO |
| Fine Crosshair | Thin lines. | Acc +3, Vis -2 | long-range |
| Illuminated Dot Only | Dot only. | FOV +1 | dots |
| Triangle Post | Triangle tip. | Acc +2 | hunting |
| Thermal Crosshair | Thermal overlay. | Vis +1 | thermal |
| Rangefinder Box | Box ranging. | Rng +2 | scopes |
| Wind Dot Grid | Wind hold dots. | Rng +3 | long-range |
| Reticle Swap Kit | Swap reticles. | Cost + | PROV: reticle slot |

## 17. Mounts and Risers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Fixed Ring Pair | Plain rings. | Rel +2 | Rail-A |
| Quick-Detach Lever | Fast removal. | ADS +0, Rel -1 | QD |
| One-Piece Cantilever | Forward mount. | Rel +3, Wt +0.2 | Rail-A |
| Low Profile Mount | Hugs the rail. | Prof -1 | Rail-A |
| High Riser | Raises the optic. | Prof +2 | riser |
| Offset Cant Mount | Canted mount. | ADS +1 | offset |
| Lightweight Alloy Mount | Light. | Wt -0.1 | Rail-K |
| Heavy Steel Mount | Extra stiff. | Rel +4, Wt +0.3 | Rail-A |
| Tilt Mount | Tilts for long range. | Rng +2 | tilt |
| Absolute Co-Witness Mount | Aligns irons. | Prof +1 | co-witness |
| Lower-Third Mount | Lower 1/3. | Prof +1 | co-witness |
| Pistol Plate Adapter | Pistol optic adapter. | Wt +0.05 | pistol |
| Direct-Cut Adapter | Cut-S to Cut-M. | Wt +0.04 | adapter |
| Slide Mount | Slide-mounted optic mount. | Rel -1 | slide |
| Magnifier Pivot Mount | Pivot plate. | Wt +0.1 | magnifier |
| Thermal Stack Mount | Stacks thermal and day. | Wt +0.4 | stack |

---

**Note.** Several sub-categories fall short of the 8 to 20 alternatives minimum on distinctness. Later rows in Sections 14 to 17 are thin identity-wise, and the rows in Sections 8 to 13 mostly differ by number sets. A second pass should add distinct mechanics, for example:
- parallax errors
- eye-relief penalties
- scope-shine glints
- fogging
- battery drain events
- reticle-lag on thermal

That would give each part its own behavior, not just different numbers.

---

# Catalog: Stocks, Grips, Forends, Fire Control, Controls, Buffers and Springs

All names and brands are fictional. Stats are game-level deltas.

**Legend**
- **Ctl** = recoil control, **Hnd** = handling/swing speed, **ADS** = aim-down-sights speed, **Stb** = hold steadiness, **Rng** = effective range, **Rel** = reliability, **Cap** = capacity.
- **Ctl, Hnd, ADS, Stb, Rng and Rel**: + is good.
- **Wt** (weight) and **Nz** (noise): + is bad.
- **Rate** = fire-rate change. **Hat** = heat buildup, where + is bad.
- **Tags**: `REQ:` needs it, `PROV:` provides it, `BLOCK:` excludes it, `SYN:` bonus when paired.
- **Slot tags**: STK, GRIP, FRG (forend), FCG (fire control), CHG (charging), SAF, REL (bolt release), BUF.
- **Rail slots**: RAIL-T (top), RAIL-S (side), RAIL-U (underside), RAIL-M (modular lattice).

---

## 1. Stocks (STK)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Ironwood Classic | Fixed wooden furniture, heavy, stable and quiet-feeling | Ctl+10, Stb+12, Hnd-8, ADS-6, Wt+0.6 | PROV: cheek-rest; BLOCK: folding |
| Vanguard Tele-6 | Six-position telescoping tube, a jack-of-all-trades | Ctl+2, Hnd+2, adjustable length (3 presets) | REQ: BUF-tube |
| Kestrel Skeleton | Wire-frame minimalist, very light | Wt-0.4, Hnd+10, ADS+8, Ctl-8, Stb-6 | |
| Bulwark Heavy Block | Weighted slab with a hydraulic pad | Ctl+16, Stb+10, Hnd-12, Wt+0.9 | Heavy-class only |
| Nomad Side-Fold | Folds beside the receiver, shortens the weapon | Pack length -35%, Rel-4, Stb-5 | PROV: compact-state; REQ: fold-hinge |
| Hinge-Lock Folding Brace | Folds up with the gun still firing; wobbly | Ctl-6, Stb-8, Hnd+6 | Pistol-brace class |
| Marksman Adjustable Comb | Cheek riser plus length-of-pull dials | Stb+14, Rng+6, ADS-4, Wt+0.3 | PROV: cheek-rest; SYN: high-zoom scopes (+3% zoom steadiness) |
| Thumbhole Sporter | Thumbhole frame that locks the hand in | Stb+8, Ctl+5, Hnd-3 | BLOCK: forward-grip |
| Gel-Pad Recoil Stock | Gel-filled butt-pad that takes the hit | Ctl+12, Nz+0, Hnd-2, Wt+0.3 | SYN: high-caliber |
| Spring-Piston Absorber | Internal piston sleeve smooths burst recoil | Ctl+9 in bursts, Ctl+3 sustained, Rel-3 | REQ: BUF-tube |
| Stalker Silent Cheek | Padded, noise-damped, bump-proof | Nz-8, Hnd-4 | SYN: suppressors (+4 stealth) |
| Brawler Club Butt | Hardened butt used for melee | Melee dmg+30%, Wt+0.5, Hnd-6 | Unlocks butt-strike move |
| Cobalt Collapsing Rod | Ultra-compact rod stock; sacrifices aim | Pack length -50%, Stb-12, Ctl-10 | PDW-class |
| Vault Storage Stock | Hollow stock holding a small kit | Wt+0.3, Hnd-3 | PROV: 1 stash slot (battery/cleaning/mag) |
| Drift Hybrid Skeleton-Fold | Folding skeleton, a light all-rounder | Wt-0.2, Hnd+7, Ctl-4 | PROV: compact-state |
| Rampart Armored Stock | Ballistic-plated buttstock, shields the shoulder | Stb+4, Wt+0.8, Hnd-8 | Gives +5% flinch resist when hit |
| Stratus Carbon Tele | High-end light telescoping design | Wt-0.3, Ctl+4, Hnd+5, cost+ | Premium tier |

---

## 2. Grips (GRIP)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard A-Grip | Neutral baseline, rounded | None | |
| Rubberized Anglefront | Textured, high-friction, sweaty-hand-proof | Ctl+5, Hnd+2 | |
| Upright Tactical | Near-vertical, fast target transitions | Hnd+8, ADS+5, Ctl-3 | |
| Palm-Swell Match | Ergonomic swelled hand-filler | Stb+10, Rng+4, ADS-3 | SYN: match triggers |
| Stubby Vertical Foregrip | Short fore-grip for control | Ctl+9, Hnd-3 | REQ: RAIL-U; PROV: GRIP-front |
| Angled Forward Grip | Hand sits forward and angled | Ctl+7, ADS+3, Hnd-2 | REQ: RAIL-U |
| Bipod Grip Hybrid | Fore-grip with a bipod that deploys | Prone Ctl+16, Prone Stb+18, Wt+0.6, deploy time 0.5s | REQ: RAIL-U |
| Hand-Stop Wedge | Prevents the hand sliding forward | Ctl+4, Rel+0, safety on suppressors | REQ: RAIL-U |
| Pistol-Style Compact | Tiny single-hand-friendly | Hnd+10, Stb-6, Wt-0.1 | Pistol-class |
| Thumb-Rest Competition | Shelf plus thumb rest for fixed holds | Stb+12, Hnd-2 | BLOCK: ambidextrous-swap |
| Ambi Switch Grip | Left/right symmetrical, quick swap | Hnd+3, swap time -30% | PROV: ambi-controls |
| Gripped Battery Pod | Houses a rechargeable battery for accessories | Wt+0.2, Hnd-2 | PROV: powered-accessory feed |
| Folding Fore-Pistol | Folds flat when not in use | Wt+0.1, Hnd+2 | PROV: RAIL-U (compact) |
| Cradle Curved Grip | Cradle design for the support hand | Ctl+6, Stb+6, Hnd-4 | Heavy barrels only |
| Rail-Stub Light Handle | Stubby handle with a mini rail | Wt+0.1 | PROV: RAIL-S |
| Wraparound Trigger-Guard Grip | Integrated trigger-guard grip | Stb+6, Rel+0 | BLOCK: gloves-thick |
| Quiet-Touch Foam Grip | Foam sleeve cuts rustling sound | Nz-3, Ctl+2 | SYN: stealth set |

---

## 3. Handguards / Forends (FRG)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Wood Slab Forend | Classic hunter-style forend | Stb+8, Wt+0.3, Hnd-3 | Few attachments |
| Slim Round Handguard | Light and sleek, a few rail stubs | Wt-0.2, Hnd+6 | PROV: RAIL-U x1 |
| Free-Float Tube | Rigid tube that isolates the barrel | Rng+6, Stb+5, Hat-6 | PROV: RAIL-T; REQ: barrel-nut |
| Quad-Rail Block | Rail on all four sides, a bolt-on bazaar | Wt+0.5, Hnd-4, mod slots +4 | PROV: RAIL-T/S/U/S |
| Lattice-Slot Modular (L-Mod) | Lattice cutouts for modular slots | Wt-0.1, slots +3 | PROV: RAIL-M |
| Heat-Shield Ventilated | Vented shell vents heat away | Hat-18, Nz+0, Wt+0.2 | Sustained-fire builds |
| Short Carbine Guard | Short and quick | Hnd+9, ADS+6, Rng-4 | PROV: RAIL-U x1 |
| Long-Rifle Guard | Long forend boosts range stability | Rng+8, Stb+10, Hnd-9 | PROV: RAIL-T |
| Suppressor Shroud | Hosts and conceals a can | Nz-6, Wt+0.4 | REQ: threaded barrel; PROV: suppressor mount |
| Gas-Block Integrated Fairing | Streamlined gas-system shroud | Rel+4, Ctl+2 | REQ: gas-system |
| Armored Ballistic Guard | Ballistic plates protect hands | Wt+0.7, Hnd-5, hand-hit immunity | Heavy tier |
| Bayonet-Lug Wood | Includes a bayonet lug | Melee dmg+, Hnd-2 | PROV: bayonet mount |
| Under-Barrel Launcher Mount | Reinforced for launcher | Wt+0.6, Hnd-6 | PROV: underbarrel-weapon slot |
| Folding Bipod Handguard | Bipod built into the forend | Prone Stb+20, Wt+0.7 | BLOCK: RAIL-U front |
| Thermal-Wrapped Guard | Rubber wrap for hot hold | Hat-10, Hnd+0 | |
| Skeletal Cutaway | Super light open skeleton | Wt-0.4, Hnd+8, Hat+8 (exposed) | |
| Rail-Cam Transformer | Rail sections swap between slim and full | Slots 2 to 4 (toggle 1s) | PROV: RAIL-M |
| Pump-Slide Forend | Shotgun slide-action forend | Rate +, Rel+3 | Pump-action only |
| Tube-Mag Forend | Forend holding a tube magazine | Cap+2 | Shotgun class |

---

## 4. Triggers and Fire-Control Groups (FCG)

### 4a. Single-Stage Triggers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Stock Single (Reg-1) | Baseline pull | None | |
| Crisp Cut | Short, clean break | Rate+3, Stb+2 | |
| Heavy Duty | Long, safe pull | Rel+6, Rate-4, accidental-fire-resist | |
| Flat-Face Racer | Flat shoe, fast reset | Rate+6, Stb-2 | |
| Curved Comfort | Curved shoe, easy for many hand sizes | Stb+4, Hnd+1 | |
| Dirt-Proof Sealed | Sealed from mud | Rel+10, Wt+0.1 | |
| Light-Touch Competition | Super-light pull | Rate+8, Stb-3 | SYN: match grip |
| Shielded Guard-Trigger | Hooded against snags | Rel+4, Hnd-1 | |

### 4b. Two-Stage Triggers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Duo-Step Standard | Take-up, then wall, then break | Stb+8, Rate-3 | |
| Marksman Two-Step | Long staging, ultra-clean wall | Stb+12, Rng+4, Rate-6 | |
| Hunter Soft-Wall | Light wall, forgiving | Stb+6, Hnd+1 | |
| Battle Two-Stage | Tough and quick staging | Stb+5, Rel+4, Rate-1 | |
| Adjustable Staging | Stage 1/2 weight dial | Customizable Stb/Rate | PROV: tuning UI |
| Sniper Hair-Wall | Hair-trigger wall | Stb+16, Hnd-6, accidental-fire risk | Bolt-class |
| Competition Tandem | Quick staging, short reset | Stb+9, Rate+2 | |
| Silent-Break | Quiet, cushioned break | Stb+7, Nz-2 | SYN: stealth |

### 4c. Binary-Mode Triggers (pull-and-release gameplay)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Echo Binary | Fires on pull and again on release | Rate+80% (effective), Ctl-14, ammo drain+ | Restricted tier; REQ: semi-auto |
| Pulse Binary Lite | Gentler release shot | Rate+45%, Ctl-8 | Restricted tier |
| Rhythm Binary | Beat-timed bonus on the release shot | Release dmg +15% when timed | |
| Twin-Tap Binary | Release shot is quieter | Rate+60%, Nz-3 on release shot | |
| Safe-Binary Toggle | One-key switch to ordinary single-fire | Rate +/-, swap time 0.3s | PROV: mode-switch |
| Heavy Binary | Slow, harder-hitting pairs | Pair dmg+10%, Ctl-18 | Heavy-class |
| Match Binary | Tight pairs for accuracy | Pair Stb-3, Rng-4 | |
| Overload Binary | Heat build-up penalty on long chains | Rate+90%, Hat+30 | |

### 4d. Burst Trigger Groups

| Name | Identity | Stats | Tags |
|---|---|---|---|
| 3-Round Burst (Tri-Cut) | Fixed three-shot burst | Ctl+8 (burst), Rate-, ammo efficiency+ | Restricted tier; PROV: BURST mode |
| 2-Round Tap (Twin Burst) | Fast two-shot bursts | Ctl+6, ADS+2 | |
| 4-Round Surge | Longer burst, high alpha damage | Burst dmg+, Ctl-4 | |
| Variable Burst Dial | Choose 2/3/4 | Flexible, Wt+0.1 | PROV: mode-switch |
| Delayed-Burst Rhythm | Pause between bursts, resets recoil | Ctl+14, DPS-6% | |
| Quick-Reset Burst | Instant resets | Rate+4, Ctl-2 | |
| Hybrid Burst-Semi | Switch between burst and semi | Versatile; swap 0.4s | PROV: mode-switch |
| Burst-Plus Heat Gate | Auto-throttles when overheating | Hat-12, DPS-4% | |

### 4e. Match Triggers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Glass-Break Match | Super crisp break | Stb+14, Rng+5, Rel-4 | Premium |
| Feather Match | Very light pull | Stb+10, Rate+4 | |
| Zero-Creep Match | No creep, very predictable | Stb+12, Hnd-1 | |
| Roller Match | Smooth rolling shoe | Stb+8, Rate+3 | |
| Benchrest Match | Super-heavy, ultra-refined | Stb+18, Rng+8, Rate-8 | Bolt/Sniper |
| Field Match | Match feel with dirt tolerance | Stb+8, Rel+4 | |
| Competition Pro Sealed | Pro sealed | Stb+11, Rel+6, cost++ | |
| Custom-Tuned Elite | Craftable perfection | Stb+16, Rel-2, requires crafting | Crafted-only |

### 4f. Drop-In Fire-Control Modules

| Name | Identity | Stats | Tags |
|---|---|---|---|
| QuickCassette Standard | Plug-and-play cassette | Install time -70%, Stb+3 | PROV: swappable |
| Cassette Match | Match-grade in cassette form | Stb+9, install -70% | |
| Cassette Rugged | Sealed for hard use | Rel+8, Wt+0.1 | |
| Cassette Lite | Light polymer | Wt-0.1, Rel-2 | |
| Cassette Modular-Mode | Holds 2 modes, mode swap | Mode count 2 | PROV: mode-switch |
| Cassette Smart | Display with shot counter | Info+, Wt+0.1 | PROV: round-counter |
| Cassette Hot-Swap | Swap mid-mission | Swap time 1.5s | Ties to inventory slots |
| Cassette Heavy-Cal | Built for big rounds | Rel+6, Rate-3 | Heavy-cal |
| Cassette Stealth | Dampened | Nz-2, Rate-2 | |

---

## 5. Charging Handles (CHG)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard T-Latch | Baseline | None | |
| Ambi Dual-Latch | Reach with either hand | Hnd+4, left/right swap free | PROV: ambi-controls |
| Oversized Gripper | Big paddle, glove-friendly | Hnd+6 (gloves), Wt+0.1 | |
| Compact Nub | Tiny nub, snag-free | Wt-0.05, Hnd-2, snag-free | |
| Side-Charge | Side handle, off optics | Hnd+3, Rel+2 | REQ: side-charge receiver |
| Reciprocating Folding | Folds, never loses grip when cycling | Rel+4, Wt+0.1 | |
| Forward-Assist Combo | Press-to-seat extra | Rel+7, Wt+0.1 | |
| Extended-Lever | Long lever for leverage | Hnd+5 (clear jam time -25%) | |
| Locking Hold-Open | Latch holds bolt open | Hnd+2, reload time -3% | PROV: hold-open |
| Quiet-Charge | Cushioned, whisper return | Nz-5, Rate-1 | SYN: stealth |
| Heavy Hammer-Knob | Weighted knob adds mass | Rel+3, Stb+2, Wt+0.3 | |
| Paracord Pull | Cord loop | Wt-0.05, Hnd+1 | |
| Left-Hand Lever | Pure left side | Hnd+3 (left-handed) | |
| Pump-Cycle Handle | Tuned for pump-actions | Rate+5 | Shotgun class |
| Bolt-Knob Match | Bolt-action knob | Cycle time -8% | Bolt class |

---

## 6. Safeties (SAF)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard Selector | Baseline lever | None | |
| Ambi Selector | Both sides | Hnd+3 | PROV: ambi-controls |
| Short-Throw Selector | 45-degree throw | Safe-off time -40% | |
| Extended Lever | Long, glove-friendly | Hnd+2 (gloves) | |
| Paddle Selector | Thumb paddle | Safe-off time -30%, Wt+0.05 | |
| Crossbolt Push-Safe | Push button | Rel+2, Hnd+0 | Hunter style |
| Tang Safety | Tang switch | Hnd+1 | Shotgun |
| Grip Safety | Squeezed grip releases | Safe-off auto, accident-resist+ | Pistol class |
| Dual-Mode Selector | Safe/semi/burst | Mode count 3 | PROV: mode-switch |
| Lockout Key-Switch | Key-locked safe | Anti-theft; safe-off time +60% | Story/stealth |
| Silent Safe | Dampened click | Nz-2 | |
| Illuminated Safe | Glow indicators | Info+, night-visible | |
| Decocker Lever | Safe decock | Rel+3 | Hammer-fired |
| Smart Biometric Safety | Only owner fires | Safe-off time +20%, theft proof | Premium |

---

## 7. Bolt Releases (REL)

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard Release | Baseline | None | |
| Extended Paddle | Big paddle | Reload time -4% | |
| Ambi Release | Both sides | Hnd+3 | PROV: ambi-controls |
| Magwell-Flare Autorelease | Auto-releases on mag seat | Reload time -8%, Rel-2 | |
| Hold-Open Plus | Robust hold-open | Rel+3 | |
| Slim Low-Profile | Snag-free | Wt-0.02, Hnd-1 | |
| Tactical Triangle | Triangle paddle for the gloved thumb | Reload -3% | |
| Competition Wide | Wide pad for speed | Reload time -6% | |
| Quiet Release | Soft stop | Nz-2 | |
| Pistol Slide-Catch Extended | Pistol slide catch | Reload -4% | Pistol |
| Bolt-Action Stop Lever | For bolt actions | Cycle Rel+2 | Bolt |
| Fail-Safe Latch | Refuses auto-release when jammed | Rel+5, Reload +2% | |

---

## 8. Buffers and Springs (BUF)

### 8a. Buffers

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard Buffer | Baseline | None | |
| Heavy Buffer | Mass tames cyclic rate | Ctl+8, Rate-6, Rel+3 | |
| Carbine+ Buffer | Slightly heavier | Ctl+4, Rate-2 | |
| Light Buffer | Fast cyclic | Rate+6, Ctl-5 | |
| Hydraulic Buffer | Fluid-damped | Ctl+10, Rel+2, Wt+0.1 | |
| Tungsten Core Buffer | Densest core | Ctl+12, Rate-8, Wt+0.2 | Premium |
| Adjustable Weights Buffer | Add/remove weights | Ctl+/-, tuneable | PROV: tuning UI |
| Spring-Mass Dual | Dual-mass design | Ctl+9, Rel+4 | |
| Silent Buffer | Soft stop | Nz-4 | |
| Dirty-Gun Buffer | Eats carbon | Rel+8, Ctl+1 | |

### 8b. Recoil and Main Springs

| Name | Identity | Stats | Tags |
|---|---|---|---|
| Standard Spring | Baseline | None | |
| Heavy-Duty Spring | Firmer | Rel+6, Rate-3 | |
| Light-Cycle Spring | Faster cycling | Rate+5, Rel-3 | |
| Progressive Spring | Damped cycle | Ctl+6, Rel+2 | |
| Dual-Rate Spring | Flexible for loads | Rel+4, Rate+1 | SYN: varied ammo |
| Cold-Weather Spring | Resists cold | Rel+8 in cold | Environmental |
| Match Spring | Consistent return | Stb+5, Rate-1 | |
| Wear-Tolerant Spring | Long-life | Durability+, Rel+3 | |
| Silent Return Spring | Smooth, quiet | Nz-3 | |
| Overpressure Spring | High-power loads | Rel+5 (+P ammo), Rate-4 | |

---

# Catalog: Platforms, Internals, Accessories

All names are fictional. Stats are game deltas on a -3 to +3 scale unless a number is given. "Rec" is recoil, and a negative Rec is better. "Hnd" is handling, "ADS" is aim-down-sights speed, "Rel" is reliability, "Nse" is noise, "Wt" is weight, "Cap" is capacity and "ROF" is rate of fire. "Needs" lists the tags a part requires and "Gives" lists the tags it provides.

**Tag vocabulary**
- Slots: `rail-top`, `rail-side`, `rail-under`, `muzzle-mount`, `stock-mount`, `grip-mount`, `bayo-lug`, `novelty-slot`.
- Platform classes: `class:rifle`, `class:pistol`, `class:smg`, `class:shotgun`, `class:bolt`, `class:lever`, `class:dmr`, `class:carbine`.
- Fire modes: `mode:semi`, `mode:burst`, `mode:auto`, `mode:manual`.
- Magazine and feed types: `feed:box`, `feed:drum`, `feed:tube`, `feed:belt`, `feed:internal`.
- Internals: `cycle:gas`, `cycle:blowback`, `cycle:manual`, `cycle:lever`, `cycle:pump`.

---

## 1. Receivers / Platforms

### 1.1 Assault Rifle Platforms (`class:rifle`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Harrow AR-9 | Balanced all-rounder with the widest mod support | Rec 0, Hnd 0, Rng 0, Wt 0, Rel 0 | Gives rail-top, rail-under, muzzle-mount, stock-mount, mode:semi/auto |
| Voss Kestrel | Lightweight polymer frame, snappy but twitchy | Hnd +2, Wt -2, Rec +1, Rel -1 | Gives rail-top, mode:semi/burst |
| Ironclad M-71 | Heavy stamped-steel workhorse that never jams | Rel +3, Wt +2, Hnd -2, Rec -1 | Gives rail-side, bayo-lug, mode:semi/auto |
| Halcyon Bullpup-X | Bullpup layout with a long barrel in a short body | Rng +1, Hnd +1, ADS -1, Wt -1 | Gives rail-top; no stock-mount; reload -1 |
| Tundra RK-47 | Hard-hitting, loose-tolerance, easy to maintain | Dmg +1, Rec +1, Acc -1, Rel +2 | Gives bayo-lug, mode:semi/auto |
| Meridian Sabre | Precision-tuned semi-only match rifle | Acc +2, Rec -1, ROF -2 | Gives rail-top, mode:semi only |
| Gallowglass G3 | Burst-fire "tactical" frame with built-in optic rail | Acc +1, Zm +0.5x built-in | Gives optic-integral, mode:burst |
| Pike Armory Raider | Modular chassis with extra attachment slots | Slots +2, Wt +1, Hnd -1 | Gives rail-top, rail-under, rail-side, rail-bottom2 |
| Nimbus FA-Lite | Competition frame, minimal kick | Rec -2, Dmg -1, Wt -1 | Gives rail-top, mode:semi/auto |
| Brannock Siege Rifle | Belt-fed assault variant, bulk and suppression | Cap +3, Wt +3, Hnd -3, ROF +1 | Gives feed:belt, bipod-ready |
| Quill Compact AR | Shortened frame for CQB play | Hnd +2, Rng -2, Nse +1 | Gives rail-top; barrel-length cap short |
| Solstice Arc | Energy-flavored dual-mode prototype (game-flavor only) | Dmg +1 semi / ROF +1 auto toggle, Heat meter | Gives mode:semi/auto, heat-gauge |

### 1.2 Pistol Frames (`class:pistol`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Sparrow P-1 | Slim sidearm, fast to draw | ADS +2, Cap -1, Rec +1 | Gives rail-under, mode:semi |
| Bulwark .Heavy | Large-frame hand cannon | Dmg +3, Rec +3, Cap -2, Wt +2 | Gives rail-under, mode:semi |
| Lumen Duty | Duty-style frame with a light slot | Cap +1, Rel +1 | Gives rail-under, light-ready |
| Cutter Machine Pistol | Pistol frame with an auto selector | ROF +3, Acc -2, Rec +2 | Gives mode:auto, stock-mount (clip-on) |
| Dovetail Derringer | Pocket two-shot, hides in any holster | Cap -3, Wt -3, Conceal +3 | Gives no rails |
| Marshal Revolver | Six-shot wheel gun with big stopping power | Dmg +2, Cap -2, Rel +2, reload -1 | Gives feed:internal, mode:semi |
| Phalanx Competition | Long slide, big magazine, tuned trigger | Acc +2, Cap +2, Wt +1 | Gives rail-top, muzzle-mount |
| Gale Dual-Barrel | Over-and-under pistol fires two shots at once | Burst x2, Reload -2 | Gives mode:manual |
| Ember Flare Pistol | Utility sidearm with non-lethal flares | Dmg -3, Util +2 | Gives novelty-slot |
| Morrow Carbine-Pistol | Braceable oversize pistol | Rng +1, Hnd -1 | Gives stock-mount (brace), rail-top |
| Tick Micro | Tiny frame, whisper-quiet snap | Nse -1, Dmg -1, Cap -1 | Gives muzzle-mount (small) |

### 1.3 SMG Platforms (`class:smg`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Wasp-7 | Cheap and fast, short range | ROF +2, Rng -2, Hnd +2 | Gives rail-top, mode:auto |
| Karst Compact | Folding frame, tiny footprint | Wt -2, Hnd +2, Acc -1 | Gives stock-mount (fold) |
| Rook Brawler | Heavy slow-firing SMG with a punchy hit | Dmg +1, ROF -1, Rec -1 | Gives rail-top, mode:semi/auto |
| Silken PDW | Personal-defense weapon, armor-piercing flavor | Pen +2, Dmg -1, Cap +2 | Gives feed:box, rail-top |
| Tempest Vector-Style Frame | Low-recoil stacked layout, muzzle stays down | Rec -2, ROF +2, Wt +1 | Gives rail-top, mode:burst/auto |
| Dune Rattler | Open-frame budget SMG, loud and jam-prone | Nse +2, Rel -2, Cost -2 | Gives mode:auto |
| Hush Mk2 | Integrally suppressed frame, subsonic only | Nse -3, Rng -1, Dmg -1 | Gives integral-suppressor; no muzzle-mount |
| Corvid Drum SMG | Huge drum, slow draw | Cap +3, Hnd -2, Wt +2 | Gives feed:drum |
| Whisk Machine-Skirmisher | Dual-wield capable | Hnd +1, ADS +1, one-handed | Gives dual-wield flag |

### 1.4 Shotgun Platforms (`class:shotgun`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Barrow Pump-12 | Classic pump, reliable and cheap | Rel +2, ROF -1, Dmg +1 | Gives cycle:pump, feed:tube |
| Hammerfall Auto-12 | Semi-auto, fast follow-ups | ROF +1, Rel -1 | Gives mode:semi, feed:tube |
| Twin Gorge | Side-by-side double, two huge blasts | Dmg +3, Cap -3, reload -2 | Gives mode:manual |
| Scatterbox Drum | Drum-fed spray gun | Cap +3, Wt +2, Hnd -2 | Gives feed:drum |
| Roadside Sawn | Short-barreled sawn-off style, brutal and short | Dmg +2, Rng -3, Hnd +2 | Gives no rails |
| Kite Tactical | Rail-covered, light-ready | Hnd +1, Slots +1 | Gives rail-top, rail-side |
| Pellet Lord Bullpup | Compact bullpup shotgun | Hnd +1, Wt -1 | Gives rail-top; no stock-mount |
| Basalt Slug | Slug-optimized, rifled feel | Rng +2, Spread -2 | Gives rail-top; slug-only |
| Choir Revolver Shotgun | Five-shell cylinder | Cap -1, Rel +1, Dmg +1 | Gives feed:internal |
| Gambler Lever Scatter | Lever cycling shotgun | ROF -1, Hnd 0, Style +2 | Gives cycle:lever |

### 1.5 Bolt-Action Platforms (`class:bolt`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Longwatch SR-8 | Standard sniper, long reach | Rng +3, Acc +2, ROF -3 | Gives rail-top, bipod-ready |
| Hollow Ridge Scout | Light scout rifle for mobile play | Hnd +1, Rng +1, Wt -2 | Gives rail-top |
| Anvil Magnum | Huge calibre, armor-shredding | Dmg +3, Rec +3, Pen +3, Wt +2 | Gives muzzle-mount (brake-ready) |
| Willow Hunter | Wood-stocked, quiet-ish, great hip-fire | Nse -1, Style +2 | Gives rail-top (optional) |
| Obelisk Anti-Material | Extremely heavy, structure-damage bonus | Dmg +3, Wt +3, Hnd -3 | Gives bipod-ready, feed:box (small) |
| Falcon Takedown | Splits into two parts, concealable | Wt -1, Conceal +2, Acc -1 | Gives rail-top |
| Ledger Target | Match-grade, tight groupings | Acc +3, Hnd -1 | Gives rail-top, cheekrest-slot |
| Frontier Carbine-Bolt | Short, brisk bolt gun | Hnd +2, Rng -1, ROF -2 | Gives bayo-lug |
| Ghost Whisper Bolt | Subsonic specialist | Nse -3, Dmg -1 | Gives integral-suppressor |
| Relic M-1896 | Antique, cheap, high style, low slots | Slots -2, Rel +1, Cost -2 | Gives no rails; bayo-lug |

### 1.6 Lever-Action Platforms (`class:lever`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Prairie 73 | Classic lever, nostalgic and steady | Rel +2, Hnd +1, ROF -1 | Gives cycle:lever, feed:tube |
| Copperhead Short | Short barrel, close-range stopper | Hnd +2, Rng -1 | Gives cycle:lever |
| Longrider 86 | Heavy, long reach | Dmg +1, Rng +1, Wt +1 | Gives cycle:lever, rail-top (scout) |
| Brimstone Magnum Lever | High-power lever, nasty kick | Dmg +2, Rec +2 | Gives cycle:lever |
| Gunslinger Twin-Action | Fast flip-lever trick | ROF +1, Style +2, Acc -1 | Gives cycle:lever, trick-reload |
| Sidewinder Carbine | Rail-equipped modern lever | Slots +2, Hnd +1 | Gives rail-top, rail-side |
| Dustdevil Pistol-Lever | Large pistol-calibre lever pistol | Hnd +2, Dmg -1 | Gives cycle:lever |
| Saltlick Sharpshooter | Tang-sight lever with built-in ladder | Zm +1.5x built-in, Hnd -1 | Gives optic-integral |

### 1.7 DMR Platforms (`class:dmr`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Arbiter DM-10 | Semi-auto precision with a mid-range focus | Acc +2, Rng +2, ROF -1 | Gives rail-top, mode:semi |
| Citadel Marksman | Heavy frame, near-zero recoil | Rec -2, Wt +2 | Gives bipod-ready |
| Kestrel Light DMR | Mobile marksman rifle | Hnd +1, Rng +1, Rec +1 | Gives rail-top |
| Harbinger Burst DMR | Three-round burst, tight cluster | ROF +1 burst, Acc +1 | Gives mode:burst |
| Rampart Bullpup DMR | Compact long-range | Hnd 0, Rng +2, Wt -1 | Gives rail-top; no stock-mount |
| Lancet Match | Match trigger, exquisite and fragile | Acc +3, Rel -1, Cost +2 | Gives rail-top |
| Mule Battle Rifle | High-power, hard hitting | Dmg +2, Rec +2 | Gives rail-top, bayo-lug |
| Veil Silent DMR | Supersonic-limited, low-signature | Nse -2, Rng -1 | Gives integral-suppressor |
| Tallgrass Scout-DMR | Camo-integrated, bonus stealth | Stealth +2, Wt -1 | Gives rail-top |

### 1.8 Carbine Platforms (`class:carbine`)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Sprint C-4 | Short rifle with a small mobility bonus | Hnd +2, Rng -1 | Gives rail-top, stock-mount |
| Bolt Hawk Carbine | Pistol-calibre carbine with rail | Rec -1, Dmg -1, Cap +1 | Gives rail-top, mode:semi |
| Riverbend Trapper | Light carbine, easy to carry | Wt -2, Hnd +1 | Gives rail-top |
| Banner Guard | Folded-stock carbine for vehicle use | Wt -1, Hnd +1 | Gives stock-mount (fold) |
| Ranger Mk1 | Quiet, accurate, mid-range | Nse -1, Acc +1 | Gives rail-top, muzzle-mount |
| Smokestack Auto-Carbine | Full-auto carbine | ROF +2, Rec +1 | Gives mode:auto |
| Cedar Hunter Carbine | Wood furniture, low slot count | Style +2, Slots -1 | Gives rail-top (single) |
| Paladin Folding | Folding platform with a bonus pack | Wt -1, Slots +1 | Gives fold-flag |
| Grayling Bullpup Carbine | Very compact | Hnd +2, Rng -1, ADS +1 | Gives rail-top |

---

## 2. Internals

### 2.1 Bolts / Bolt Carriers
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Standard Carrier | Baseline | 0 | cycle:gas |
| Lightweight Skeleton | Fast cycling, rougher feel | ROF +1, Rec +1, Rel -1, Wt -1 | cycle:gas |
| Heavy Tungsten | Slows cycling, steadies muzzle | ROF -1, Rec -1, Wt +1 | cycle:gas |
| Chrome-Lined Sleeve | Resists fouling | Rel +2, Cost +1 | any |
| Ceramic-Coated Slider | Smooth, quiet cycling | Nse -1, Rel +1 | any |
| Rotating Cam Bolt | Slow and sturdy | ROF -1, Rel +2 | cycle:manual |
| Quick-Throw Bolt | Faster cycling for bolt guns | ROF +2, Acc -1 | class:bolt |
| Silent Bolt | Dampened | Nse -2, ROF -1 | any |
| Rapid-Strip Bolt | Fast clear of jams | Jam-clear +2, Rel +1 | any |
| Floating Carrier | Stabilizes shots | Acc +1, Wt +1 | cycle:gas |
| Overclock Bolt | Boosts ROF, heat risk | ROF +3, Rel -2, Heat +2 | mode:auto |
| Match Bolt | Precise but picky | Acc +2, Rel -1 | mode:semi |

### 2.2 Gas Systems
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Mid-Length Tap | Baseline mid | 0 | cycle:gas |
| Short-Stroke Piston | Cleaner, tougher | Rel +2, Wt +1 | cycle:gas |
| Adjustable Valve | Tune to ammo type | Tune +2 (3 settings) | cycle:gas |
| Suppressor-Tuned Gas | Reduces back-pressure | Nse -1, Rec +1 | muzzle-mount |
| Over-Gassed Racer | High ROF, heavy recoil | ROF +2, Rec +2 | mode:auto |
| Under-Gassed Sniper | Low ROF, gentle | ROF -2, Rec -1, Rel -1 | class:dmr/bolt |
| Direct-Feed Impingement | Light and compact | Wt -1, Rel -1 | cycle:gas |
| Dual-Piston | Redundant, steady | Rel +3, Wt +2 | cycle:gas |
| Muffler Gas | Slow quiet | Nse -2, ROF -1 | cycle:gas |
| Burst-Timer Gas | Smooths bursts | burst recovery +2 | mode:burst |
| Heat-Sink Gas | Resists heat | Heat -2, Wt +1 | cycle:gas |
| Pressure-Reg Gas | Auto-tunes | Rel +1, Cost +2 | cycle:gas |

### 2.3 Recoil Springs
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Stock Spring | Baseline | 0 | any |
| Heavy Spring | Strong return, slow ROF | Rec -1, ROF -1 | any |
| Light Spring | Quick cycle, harsh | ROF +1, Rec +1 | any |
| Progressive Spring | Tailored feel | Rec -1 | any |
| Dual-Rate Spring | Switches by ammo | Rec -1, Cost +1 | any |
| Buffer Tube Spring | Reduces felt kick | Rec -1, Wt +1 | stock-mount |
| Competition Spring | Fast, fragile | ROF +2, Rel -2 | any |
| Tactical Spring | All-round durable | Rel +1 | any |
| Glass-Smooth Spring | Quiet cycle | Nse -1 | any |
| Overbuilt Spring | Doubles life | Rel +2, Wt +1 | any |

### 2.4 Buffers
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Carbine Buffer | Baseline | 0 | stock-mount |
| Heavy Buffer | Softer kick | Rec -1, Wt +1 | stock-mount |
| H3 Triple-Weight | Tunable weight | Rec -1/-2, Wt +2 | stock-mount |
| Hydraulic Buffer | Smooth recoil | Rec -2, Cost +2 | stock-mount |
| Light Buffer | Fast cycle | ROF +1, Rec +1 | stock-mount |
| Adjustable Buffer | Slot for mods | Tune +1 | stock-mount |
| Quiet Buffer | Quieter | Nse -1 | stock-mount |
| Reinforced Buffer | Durable | Rel +2 | stock-mount |

### 2.5 Hammers / Triggers
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Standard Hammer | Baseline | 0 | any |
| Match Hammer | Crisp release | Acc +2, Rel -1 | mode:semi |
| Hair-Trigger | Instant, risky | ROF +1, Safety -2 | mode:semi |
| Heavy Hammer | Dependable | Rel +2, ROF -1 | any |
| Burst Hammer | Three-round action | mode:burst | mode:burst |
| Binary Trigger | Fires on pull and release | ROF +2, Acc -1, Rel -1 | mode:semi |
| Two-Stage Trigger | Prepared fire | Acc +1 | mode:semi |
| Crisp Auto-Sear | Controlled auto | Rec -1 | mode:auto |
| Rapid Auto-Sear | Faster auto | ROF +2, Rec +1 | mode:auto |
| Safety Hammer | Prevents accidents | Safety +2, ROF -1 | any |
| Silent Hammer | Quiet | Nse -1 | any |
| Lever Hammer | Smooth lever | Hnd +1 | cycle:lever |

---

## 3. Accessories

### 3.1 Lights
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Pinpoint Torch | Tight beam | Range +2, Blind radius -1 | rail-side/under |
| Floodlamp | Wide beam | Range +1, Radius +2 | rail-side/under |
| Strobe Light | Disorients | Blind +2, Battery -2 | rail-side |
| IR Illuminator | Night-vision aid | Night +2 | rail-side |
| Pistol Micro-Light | Tiny | Wt -2, Range +1 | rail-under |
| Red-Filter Light | Low glare | Stealth +1 | rail-side |
| Pressure-Switch Light | On-demand | Hnd +1 | rail-under |
| Beacon Light | Marks target | Mark +1 | rail-side |
| Rechargeable Lamp | Long life | Battery +2, Wt +1 | rail-side |
| Muzzle Lamp | Lights up muzzle | Style +1 | muzzle-mount |

### 3.2 Lasers
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Red Dot Laser | Basic aim help | ADS +1, Hip-spread -1 | rail-side |
| Green Beam | Brighter | ADS +1, Visibility +1 | rail-side |
| IR Laser | Hidden to naked eye | Stealth +2, NV only | rail-side |
| Pulse Laser | Reduces recoil bloom | Bloom -2 | rail-side |
| Range-Finder Laser | Distance readout | Range info | rail-top |
| Combo Light-Laser | Two in one | Wt +1, Slots saved | rail-under |
| Underbarrel Laser | Pistol use | Hip-spread -2 | rail-under |
| Rainbow Laser | Cosmetic | Style +2 | rail-side |

### 3.3 Bipods
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Folding Bipod | Standard | Prone Rec -2, Wt +1 | rail-under |
| Spring Legs | Quick deploy | Deploy +2 | rail-under |
| Tall Bipod | Higher clearance | Rec -2, Hnd -1 | rail-under |
| Short Stubs | Compact | Wt -1 | rail-under |
| Tripod Bipod | Hold steadier | Rec -3, Hnd -2 | bipod-ready |
| Swivel Bipod | Pan angle | Aim +1 | rail-under |
| Shield Bipod | Cover | Defense +1 | bipod-ready |
| Canted Bipod | Tilts | Hnd +1 | rail-under |

### 3.4 Slings
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Single-Point | Fast swap | Draw +2 | stock-mount |
| Two-Point | Steady | Sway -1 | stock-mount |
| Three-Point | Comfortable | Wt -1 | stock-mount |
| Padded Sling | Heavy weapons | Wt -2 perceived | stock-mount |
| Tactical Bungee | Quick | Draw +1 | stock-mount |
| Battle Sling | Rugged | Rel +1 | stock-mount |
| Competition Sling | Aim stable | Sway -2 | stock-mount |
| Silent Sling | Quiet | Nse -1 | stock-mount |

### 3.5 Foregrips
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Vertical Grip | Steady | Rec -1 | rail-under |
| Angled Grip | Fast aim | ADS +1 | rail-under |
| Stub Grip | Short | Hnd +1 | rail-under |
| Hand Stop | Light, forward | Rec -1, Wt -1 | rail-under |
| Folding Grip | Stows | Slots saved | rail-under |
| Bipod Grip | Dual use | Rec -1 | rail-under |
| Padded Grip | Comfort | Sway -1 | rail-under |
| Heat Grip | Resists heat | Heat -1 | rail-under |

### 3.6 Rail Covers
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Rubber Panel | Standard | Hnd +1 | rail |
| Ladder Cover | Grip texture | Hnd +1 | rail |
| Armored Cover | Protects | Rel +1, Wt +1 | rail |
| Heat Shield | Resists heat | Heat -2 | rail |
| Camo Panel | Stealth | Stealth +1 | rail |
| Silent Cover | Quiet | Nse -1 | rail |

### 3.7 Bayonets
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Combat Blade | Standard | Melee +1 | bayo-lug |
| Spike Bayonet | Piercing | Melee +2 | bayo-lug |
| Tomahawk Blade | Chops | Melee +2, Wt +1 | bayo-lug |
| Folding Blade | Stows | Wt -1 | bayo-lug |
| Wire-Cutter Blade | Utility | Util +1 | bayo-lug |
| Jester Blade | Cosmetic | Style +2 | bayo-lug |
| Heavy Cleaver | Damage | Melee +3, Hnd -1 | bayo-lug |
| Hooked Blade | Control | Melee +1 | bayo-lug |

### 3.8 Novelty Slot Attachments (non-realistic, game-flavor only)
| Name | Identity | Stats | Needs / Gives |
|---|---|---|---|
| Confetti Launcher | Party blast, no damage | Style +3, Dmg 0 | novelty-slot |
| Foam Rocket Tube | Slow soft projectile | Dmg 0, Stun +1 | novelty-slot |
| Smoke Puff Mortar | Cover cloud | Cover +2 | novelty-slot |
| Glitter Grenade Pod | Distracts | Distract +2 | novelty-slot |
| Gel Blob Launcher | Slows enemies | Slow +2 | novelty-slot |
| Bubble Cannon | Fun | Style +2 | novelty-slot |
| Sound Whistle Pod | Lures | Noise +2 | novelty-slot |
| Paint Splat Gun | Marks | Mark +2 | novelty-slot |

---

# Review notes (open issues to fix in the next pass)

Problems found (plain-text list):

**1. Distinctness (parts that are variant templates or number ladders, not distinct alternatives)**
- Several sub-categories are the same part at different sizes or values. Examples:
  - Barrel Sec 1 and pistol barrels: length ladders (Wasp 7 through Cannonade 28; Pocket 2.0 through Longslide 6.0).
  - Choke tubes (Sec 14): a constriction ladder from Cylinder to Extra-Full. Light Modified is numerically the same as Improved Cylinder. Cross-Cut Diffuser has the same stats as Cylinder.
  - Magazines: Stagger 15/17, Stripper Clip 5/10, Underslung Tube 5/7/9, Metal Link Belt 100/200, Extended +2/+5, Fixed Box 5/10, Revolving Cylinder 6/8.
  - Optics: Fixed scopes 4x/6x/8x/10x, Prism 2x/3x/4x/5x, and the LPVO, variable and long-range scope lines.
- Flash hiders (Sec 10), muzzle brakes (Sec 9), compensators (Sec 8) and suppressors (Sec 11) are mostly the same stat line (Fls-2/-3, Rcl-2/-3, N:THR-M) with a different shape name. Each part needs its own mechanic, such as a trade-off, a conditional bonus or a drawback, not just different numbers.
- Thin sub-categories:
  - Barrel catalog: Bayonets, Thread Adapters, Hybrids.
  - Magazine catalog: Release mechanisms, Followers and Springs, Body Materials.
  - Stocks catalog: Bolt Releases, Safeties, Rail Covers.
  - Platforms catalog: Slings, Foregrips, Bipods, Novelty attachments.
  - Optics sections 8–17, which the catalog's own note admits are unfinished.
- Rail Covers has only 6 entries, below the 8-to-20 minimum.
- Near-duplicate rows:
  - Kestrel Light 16 and Pencil Slim have identical stats.
  - Hex-Rifled Pistol duplicates Polygonal.
  - Shrouded Heatsink (Sec 3) duplicates Shrouded Heat-Sink (Sec 6).
  - Cut-Rifled Match, Match-Lapped and Nitro-Cold Match overlap.
- The same sub-categories appear in more than one catalog (Bayonets, Foregrips and Bipod Grip, Buffers, Recoil Springs, Triggers/Hammers, Charging handles, Bipods, Magnifiers). Decide on one home for each, or the catalogs will conflict.

**2. Real-world content (none of it is build instructions, but some is borderline)**
- No manufacturing or build steps found. The parts are game-level stats only.
- Rows that mirror real conversion or evasion topics and are worth abstracting or renaming:
  - Rapid Auto-Sear and Crisp Auto-Sear.
  - Binary Trigger and Echo Binary.
  - Cutter Machine Pistol (auto selector on a pistol frame).
  - Pinless Muzzle Cuff ("clamps over an unthreaded barrel").
  - Muzzle-Clamp Bead ("no gunsmith work").
  - Hinge-Lock Folding Brace.
  - Jungle Tape.
- Rows that name real manufacturing processes: Button-Pulled Budget, Cut-Rifled Match, Gain-Twist ("hard to make") and Hand-lapped. Fine as flavor, but keep them at that level.

**3. Fictional names**
- Several names are too close to real products or calibers:
  - Real calibers and gauges used outright: Pike .308, Bulwark .338, Hearth .357H, .44M, .454, .500, .410, .22 and .17.
  - Gun-model echoes: Tundra RK-47, Gallowglass G3, Harrow AR-9, Prairie 73, Longrider 86, Relic M-1896, "Vector-Style Frame", Ironclad M-71.
  - Real optics or brand names: Fortis 1-6x, Swift 1-4x, Kestrel, Brannock.
- Names collide across catalogs, which will break unique IDs:
  - Kestrel is used about 8 times.
  - Wasp 7 is both a barrel and an SMG.
  - Warden is both a barrel and a caliber.
  - Corvid is a barrel, a caliber and an SMG.
  - Pip, Gnat, Anvil, Bulwark, Sentinel, Ranger and Reaper each appear in more than one catalog.
  - Heavy Spring appears three times.

**Consistency errors**
- The catalogs use different stat scales and sign conventions:
  - Barrels use -3 to +3.
  - Stocks use ±16 and percentages.
  - Sights use weight in kg.
  - Barrels have Rcl negative as good, while Stocks use Ctl positive as good.
- Weighted Tungsten Plate is listed as "Rec ++" while "damps recoil". Elsewhere in the magazine catalog a minus sign on Rec is good, so this is a sign error.
- The Calibers legend refers to a `Fam` tag that is never defined.
- Several stats are used without a legend entry: Dmg, Cost, Rate, Mobility, Prone, Def.
- Special Effects are said to have a Cost multiplier, but most rows list none.
- Platform tags are used but missing from the vocabulary: rail-bottom2, optic-integral, light-ready, bipod-ready, heat-gauge, integral-suppressor, fold-flag, cheekrest-slot, trick-reload.
- Harrowgate Stagger 15 is called "the baseline" but is listed as Rel +.
- Vented Ported Barrel uses `G:SUP-incompatible` where `X:SUP` is meant.
- Orlov M-Stack 7 has the typo "Dmg-calibre H".
