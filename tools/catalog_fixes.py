"""Hand decisions on top of the HANDOFF tables, applied by tools/import_catalog.py after a row is parsed.

FIXES: part id -> patch. Keys of a patch:
  tags+ / tags-            add or drop tags
  requires / requires_any / forbids / fits / ammo / desc / special / modifiers / settings   replace the field
  modifiers+               add modifiers
  offers+                  add slots (same id: change the given fields of the slot)
  offers-                  drop slots by id
  wells                    receivers: magazine well standards the feed slot takes
  set                      any other fields
Why each group exists is said in docs/BUILD_NOTES.md, "Catalog repairs".
"""


def mod(stat, op, value, **kw):
    return {"stat": stat, "op": op, "value": value, **kw}


def req(tag, scope):
    return {"tag": tag, "scope": scope}


def unit_slots(*families):
    """Slots of a multi-barrel frame: unit_a, unit_b, ... each open to the given caliber families."""
    return [{"id": "unit_" + "abcd"[i], "type": "fire_unit", "standard": "fu_a", "rule": "required" if i == 0 else "optional",
             "capacity": 1, "anchor": "slot_unit_" + "abcd"[i], "role": "unit", "families": f} for i, f in enumerate(families)]


def frame(families, *slots, feed="feed:break", guard=False):
    """A frame carries its own breeches, so its units ask the frame, not the receiver, which families may be chambered."""
    n = len(slots)
    return {
        "tags+": ["multi_unit", feed],
        "requires_any": [req("fam:" + f, "host") for f in families],
        "forbids": [req("multi_unit", "host")] + (["cat:handguard"] if guard else []),
        "offers+": unit_slots(*slots),
        "modifiers+": [mod("magazine_size", "set", 1, label="One round per barrel")],
        "set": {"defaults": {"unit_" + "abcd"[i]: "ext_bundle_breech" for i in range(n)},
                "unit_feed": "mag_break_action_pair" if feed == "feed:break" else "mag_multi_barrel_cluster"},
    }


FIXES = {
    # --- multi-barrel frames: the table says "offers N fire_unit slots" in words
    "ext_stacked_pair": frame(["shot"], ["shot"], ["shot"]),
    "ext_parallel_pair": frame(["shot"], ["shot"], ["shot"]),
    "ext_coach_pair": frame(["shot"], ["shot"], ["shot"]),
    "ext_triple_cluster": frame(["shot", "inter"], ["shot"], ["shot"], ["inter"], guard=True),
    "ext_hunter_break_pair": frame(["shot", "inter"], ["inter"], ["shot"], guard=True),
    "ext_pepperbox_cluster": frame(["pistol"], *[["pistol"]] * 4, feed="feed:cluster", guard=True),
    "ext_rimfire_duet": frame(["rim"], ["rim"], ["rim"], guard=True),
    "fgp_flip_grip": {"settings": [         # angled was only worse on the bench: it is the quicker of the two
        {"id": "vertical", "label": "Vertical", "default": True, "modifiers": [mod("recoil_v", "mul_pct", -12, label="Flip Grip"), mod("recoil_h", "mul_pct", -12, label="Flip Grip")]},
        {"id": "angled", "label": "Angled", "modifiers": [mod("handling", "add", 4, label="Flip Grip")], "deferred": ["handling.ads_mult 0.94"]}]},
    "ext_rapid_swap_shuttle": {
        "offers+": [
            {"id": "muzzle_a", "type": "muzzle", "standard": "thr_m", "rule": "optional", "capacity": 1, "anchor": "slot_muzzle_a", "role": "muzzle"},
            {"id": "muzzle_b", "type": "muzzle", "standard": "thr_m", "rule": "optional", "capacity": 1, "anchor": "slot_muzzle_b", "role": "muzzle_spare"}],
        "forbids": [req("shuttle", "ancestors")], "tags+": ["shuttle"],
        "settings": [{"id": "slot_a", "label": "Device A", "default": True, "active_slot": "muzzle_a"},
                     {"id": "slot_b", "label": "Device B", "active_slot": "muzzle_b"}]},
    "ext_piston_lock_booster_mount": {"modifiers": [
        mod("recoil_v", "mul_pct", -6, label="Piston-Lock Booster Mount", when={"has": "suppressor", "scope": "children"}),
        mod("recoil_h", "mul_pct", -6, label="Piston-Lock Booster Mount", when={"has": "suppressor", "scope": "children"})]},

    # --- special-caliber guns: one caliber each (D-259); their barrels and feeds are in the detailed files
    "rcv_solstice_arc": {"ammo": {"accepts": ["cal_cell"]}},
    "rcv_coilrail_prototype": {"ammo": {"accepts": ["cal_coil"]}},
    "rcv_seeker_pistol": {"ammo": {"accepts": ["cal_marker", "cal_dartcap"]}},
    "rcv_tag_dart_gun": {"ammo": {"accepts": ["cal_dartcap", "cal_marker"]}},
    "rcv_ember_signal_pistol": {"ammo": {"accepts": ["cal_flarecart"]}, "tags+": ["feed:break"], "modifiers+": [mod("magazine_size", "set", 1, label="Single shot")]},

    # --- wells: which magazines a receiver's feed takes besides its class standard
    "rcv_silken_pdw": {"wells": ["well_p", "well_r"]},
    "rcv_morph_chassis": {"wells": ["well_s", "well_r"]},
    "rcv_split_fire_rig": {"wells": ["well_s", "well_h"]},
    "rcv_scrap_rig": {"wells": ["well_s", "well_p", "well_r", "well_h"]},
    "rcv_gravity_lobber": {"wells": ["well_r"]},
    "rcv_titan_anvil": {"wells": ["well_h", "well_r"]},
    "rcv_obelisk_heavy_rifle": {"wells": ["well_h", "well_r"]},
    "rcv_bastion_gun": {"wells": ["well_h", "well_r"]},
    "rcv_boxhold_light_support": {"wells": ["well_h", "well_r"]},
    "rcv_linked_pair": {"wells": ["well_h", "well_r"]},
    "rcv_pacer_light_support": {"wells": ["well_h", "well_r"]},
    "rcv_swing_receiver": {"wells": ["well_r", "well_p"]},

    # --- feeds that no gun could hold
    "rcv_twin_gorge": {"tags+": ["feed:break"]},
    "rcv_pocket_twin": {"tags+": ["feed:break"]},
    "rcv_gale_dual_barrel": {"tags+": ["feed:break"]},
    "rcv_choir_cylinder": {"tags+": ["feed:cylinder"]},
    "rcv_tripod_heavy": {"tags+": ["mounted"]},
    "bpd_tripod_mount": {"tags+": ["mounted"]},
    "rcv_heirloom_bolt": {"tags+": ["clip_bridge"]},
    "rcv_hollow_ridge_scout": {"tags+": ["clip_bridge"]},
    "rcv_willow_hunter": {"tags+": ["clip_bridge"]},
    "rcv_frontier_short_bolt": {"tags+": ["clip_bridge"]},
    "rcv_mule_battle_rifle": {"tags+": ["clip_bridge", "feed:enbloc", "hammer_fired"]},
    "rcv_arbiter_marksman": {"tags+": ["feed:enbloc", "hammer_fired"]},
    "rcv_riverbend_trapper": {"tags+": ["feed:enbloc", "hammer_fired"]},
    "mag_pan_cassette": {"requires": []},
    "mag_hush_pan": {"requires": []},
    "mag_sealed_trench_box": {"modifiers+": [mod("magazine_size", "set", 20, label="Sealed Trench Box")]},
    "mag_match_lip_single": {"requires": [], "modifiers+": [mod("magazine_size", "set", 8, label="Match-Lip Single")]},
    "mag_strip_loader": {"requires": [req("tube_under", "ancestors")]},
    "mag_forearm_shell_sleeve": {"requires": [req("tube_under", "ancestors")]},
    "mag_loader_belt": {"requires": [req("feed:cylinder", "ancestors")]},
    "acc_mag_digital_counter": {"requires": []},
    "acc_mag_tracer_counter": {"requires": []},
    "mag_universal_well_plate": {"modifiers": [mod("reliability", "add", -4, label="Universal Well Plate"),
                                               mod("reliability", "add", 4, label="Magazine made for this gun", when={"has": "own_well", "scope": "children"})],
                                 "fits": {"type": "magazine_well", "standard": "well_r", "also_fits": ["well_s", "well_p", "well_h"]},
                                 "offers+": [{"id": "magazine_well", "also_accepts": ["well_s", "well_p", "well_h"]}]},

    # --- shotgun shells and calibers without a gun
    "brl_magnum_chamber": {"ammo_accepts+": ["cal_twinbore"]},
    "brl_colossus_tube": {"ammo": {"accepts": ["cal_rampart", "cal_titan", "cal_tusk", "cal_riven"], "length_mm": 740, "pressure_rating": "heavy", "bore": "rifled"}},
    "brl_pistol_caliber_carbine_tube": {"ammo_families+": ["smg"]},
    "brl_threaded_tactical": {"ammo_families+": ["smg"]},

    # --- hammers: guns with an outside hammer in their model or an old-style lock
    **{r: {"tags+": ["hammer_fired"]} for r in (
        "rcv_harrow_standard", "rcv_dustwalker", "rcv_stalwart_plate", "rcv_cedar_hunter", "rcv_hammerfall_auto", "rcv_citadel_heavy",
        "rcv_dry_creek_lever", "rcv_copperhead_short", "rcv_highland_long_lever", "rcv_brimstone_magnum_lever", "rcv_gunslinger_twin_action",
        "rcv_sidewinder_rail_lever", "rcv_dustdevil_pistol_lever", "rcv_saltlick_ladder_sight", "rcv_twin_tube_lever", "rcv_gambler_lever_scatter",
        "rcv_marshal_wheelgun", "rcv_snub_wheel", "rcv_long_wheel", "rcv_fan_hammer_duelist", "rcv_top_break_quickload", "rcv_thunder_wheel",
        "rcv_carousel_revolver", "rcv_convertible_wheel", "rcv_hammerhand")},
    "rcv_barrow_pump": {"tags+": ["tube_stock"]},

    # --- tags that conditions ask for
    **{t: {"tags+": ["match_trigger"]} for t in (
        "trg_glass_break_match", "trg_feather_match", "trg_zero_creep_match", "trg_roller_match", "trg_benchrest_match", "trg_field_match",
        "trg_cadence_match", "trg_competition_tandem", "trg_hair_pull_competition")},
    **{b: {"tags+": ["heavy_barrel"]} for b in (
        "brl_match_bull", "brl_underlug_heavy", "brl_target_bull_rimfire", "brl_thickwall_magnum", "brl_lever_bigbore",
        "brl_overwatch_tube", "brl_cannonade_long", "brl_hand_cannon_bore")},
    "opt_ghost_ring_wide": {"tags+": ["aperture_rear"]},
    "fgp_cradle_curve": {"requires": ["rail_under"]},
    "mz_shroud_can_handguard": {"offers+": [{"id": "rail_under", "standard": "rail_m", "role": "rail_under"}]},
    "brl_lancer_tube": {"offers+": [{"id": "gas", "also_accepts": ["gas_m"]}]},
    "brl_longwalk_service": {"offers+": [{"id": "gas", "also_accepts": ["gas_m"]}]},
    "mz_colossus_thunder_can": {"requires": [], "requires_any": [req("fam:full", "fire_unit"), req("fam:mag", "fire_unit")]},
    "mz_colossus_jumbo": {"requires": [], "requires_any": [req("fam:full", "fire_unit"), req("fam:mag", "fire_unit")]},
    "stk_thumbhole_sporter": {"forbids": ["cat:foregrip"]},
    "stk_forearm_cuff": {"fits": {"type": "stock", "standard": "stk_brace", "also_fits": ["stk_a"]}},
    "chg_side_charge": {"requires": []},
    "opt_side_focus_scope": {"modifiers": []},      # its -16% is the "tuned" setting

    # --- handguards whose text lists an underside slot
    **{h: {"tags+": ["rail_under"], "offers+": [{"id": "rail_under", "type": "accessory", "standard": "rail_m", "rule": "optional", "capacity": 1,
                                                 "anchor": "slot_rail_under", "role": "rail_under"}]}
       for h in ("hg_quad_rail_block", "hg_slim_round_guard", "hg_carbine_short_guard")},

}

# A condition on something only a shooting range knows is a state, not a tag.
STATE_TAGS = {"support_rest": ("braced", True), "polarity_match": ("polarity_match", True), "varied_background": ("varied_background", True)}

# Shorthand of the design tables, spelled out for the player.
WORDS = {"Acc": "accuracy", "Ctl": "control", "Rcl": "recoil", "Rec": "recoil", "Hnd": "handling", "Rel": "reliability", "ROF": "fire rate",
         "Rate": "fire rate", "Rld": "reload speed", "Cap": "capacity", "Nse": "noise", "Noi": "noise", "Wgt": "weight", "Wt": "weight",
         "Rng": "range", "Dmg": "damage", "Spr": "spread", "Pen": "penetration", "Fls": "muzzle flash", "Hvy": "heat", "ADS": "aiming",
         "Stb": "steadiness", "Dur": "durability", "Prlx": "parallax", "Hat": "heat", "Vel": "velocity", "Hgt": "sight height",
         "Sig": "glow", "Vis": "visibility", "Con": "concealment", "ER": "eye relief", "Hot": "heat", "Fam Mag": "the magnum family", "Fam Inter": "the intermediate family", "Fam Full": "the full-power family"}

# How far each guard reaches forward of the receiver (mm), measured on its model; quick-fill keeps guards shorter than the barrel.
GUARD_MM = {
    "hg_armored_ballistic_guard": 229,
    "hg_carbine_short_guard": 154,
    "hg_counterweight_guard": 240,
    "hg_free_float_tube": 308,
    "hg_insulated_wrap": 208,
    "hg_lattice_slot_l_mod": 296,
    "hg_long_rifle_guard": 378,
    "hg_quad_rail_block": 236,
    "hg_rail_cam_transformer": 238,
    "hg_skeletal_cutaway": 222,
    "hg_slim_round_guard": 182,
    "hg_storm_skirt": 225,
    "hg_tool_less_swap_guard": 218,
    "hg_vented_heat_shield": 216,
    "hg_wood_slab_forend": 232,
}
for _id, _mm in GUARD_MM.items():
    FIXES.setdefault(_id, {}).setdefault("set", {})["length_mm"] = _mm


def add(pid, **patch):
    """Merge a patch into FIXES: lists are joined, everything else replaced."""
    have = FIXES.setdefault(pid, {})
    for k, v in patch.items():
        k = k.replace("_plus", "+").replace("_minus", "-")
        have[k] = have[k] + v if isinstance(v, list) and k in have else v


def slot(sid, stype, std, role):
    return {"id": sid, "type": stype, "standard": std, "rule": "optional", "capacity": 1, "anchor": "slot_" + sid, "role": role}


# Lights, lasers and gadgets went on side rails only, which two handguards have: now they go under a barrel as well, and every
# handguard takes one on each side (where exactly is measured on its model, tools/side_mounts.gd).
def side_slots():
    return [{"id": "rail_side_" + s, "type": "accessory", "standard": "rail_m", "rule": "optional", "capacity": 1, "anchor": "slot_rail_side_" + s,
             "role": "rail_side", "explode": [0, 0, z]} for s, z in (("l", -1), ("r", 1))]


SIDE_ROLES = ["rail_side", "rail_under", "light_socket"]


def open_up(rec):
    """Called by the importer for every finished record."""
    fits = rec.get("fits") or {}
    if fits.get("type") == "novelty":            # their own socket is on two guns only
        fits.update({"type": "accessory", "standard": "rail_m", "roles": SIDE_ROLES + ["novelty"]})
    if rec.get("category") in ("light", "laser", "accessory") and fits.get("standard") == "rail_m" and fits.get("roles"):
        fits["roles"] = SIDE_ROLES + [r for r in fits["roles"] if r not in SIDE_ROLES]
    offers = rec.get("offers") or []
    for o in offers:
        if o["type"] == "novelty":
            o.update({"type": "accessory", "standard": "rail_m"})
    if rec.get("category") == "handguard" and fits.get("standard") != "hg_p" and not any(o.get("role") in ("rail_side", "rail_lattice") for o in offers):
        rec["offers"] = offers + side_slots()        # not on a pump: what hangs there would have to slide along


# Bolt guns: the knob on the bolt handle and the bolt stop are parts. Pump guns: the forend you rack is a part.
for _r in ["longwatch_sniper", "hollow_ridge_scout", "titan_anvil", "willow_hunter", "obelisk_heavy_rifle", "split_frame_packer",
           "ledger_target", "frontier_short_bolt", "hush_bolt", "heirloom_bolt", "twin_barrel_bolt"]:
    add("rcv_" + _r, offers_plus=[slot("charging_handle", "charging_handle", "chg_k", "charging"), slot("bolt_release", "bolt_release", "rel_b", "release")])
for _r in ["barrow_pump", "close_quarters_blaster", "breacher_pump", "basalt_slug"]:
    add("rcv_" + _r, offers_plus=[slot("handguard", "handguard", "hg_p", "handguard")])
add("chg_bolt_knob_match", fits={"type": "charging_handle", "standard": "chg_k", "also_fits": []}, requires=[])
add("rel_bolt_stop_lever", fits={"type": "bolt_release", "standard": "rel_b", "also_fits": []}, requires=[])
for _r in ["rel_extended_paddle", "rel_slim_flush_release", "rel_fail_safe_latch"]:
    add(_r, fits={"type": "bolt_release", "standard": "rel_a", "also_fits": ["rel_b"]})
add("hg_pump_slide_forend", fits={"type": "handguard", "standard": "hg_p", "also_fits": []}, requires=[])
add("chg_pump_cycle_handle", fits={"type": "handguard", "standard": "hg_p", "also_fits": []}, requires=[])
# the one magnum receiver with room for a drop-in module, so the Magnum Cassette has a home
add("rcv_obelisk_heavy_rifle", tags_plus=["fu_bay"], offers_plus=[slot("module", "behavior_module", "bm_a", "module")])
add("brl_handguard_integrated_barrel", offers_plus=[{"id": "rail_under", "standard": "rail_m"}])
add("chg_pump_cycle_handle", tags_plus=["cat:handguard"])
add("brl_ported_integral_can", tags_plus=["suppressor"])
for _r in ["chk_prone_wedge", "chk_wick_leather_wrap"]:
    add(_r, tags_plus=["cheek_low"])
# feeds the table describes only by what they change: as the gun's feed they need rounds of their own
for _r, _n in {"mag_linked_secondary_feed": 10, "mag_unit_toggle_feed": 6, "mag_shell_feed_throat": 6, "mag_tube_extension_sleeve": 6,
               "mag_twin_rail_guide": 10}.items():
    add(_r, modifiers_plus=[mod("magazine_size", "set", _n, label="Rounds held")])

# --- wording: rows whose text still quotes the data
add("opt_carbine_variable", special="Short-range match: +1 range with pistol ammo.")
for _id in ("acc_mag_rail_sleeve", "mag_rail_plate"):
    add(_id, special="Adds a short rail to the magazine for one more accessory.")
add("chb_series_p_carbine_fit", special="Shared crate: a pistol and a submachine gun can draw from the same box of ammo.")

# --- balance: see docs/BUILD_NOTES.md
add("mz_overwatch_long_silencer", special="The first shot after a pause of 3 seconds is quieter still.")
add("mz_dew_wet_can", modifiers=[mod("noise", "add", -8, label="Dew Wet-Can"), mod("noise", "add", -8, label="Dew Wet-Can", state={"part_shots": {"lte": 3}})])
add("trg_charge_release", set={"cycle": {"charge_shot": {"hold_s": 1.0}, "modes_add": ["semi"]}})      # an automatic-only gun has to have a mode for it
add("trg_charge_burst", forbids=[req("cycle:manual", "build"), req("cycle:lever", "build"), req("cycle:pump", "build")])
add("brl_wrap_around_integral_can", tags_plus=["suppressor"])
for _id in ("ext_reach_extender", "mz_comp_can_mount", "ext_ratchet_dial_mount"):      # one of each in a row: chained into themselves they made any gun
    add(_id, tags_plus=["chain:" + _id], forbids=[req("chain:" + _id, "subtree")])
# The shield's own rail takes covers, and covers ask for a rail. The two brace pistols take a folding stock as well as the cuff.
add("hg_vented_heat_shield", tags_plus=["rail_any"])
for _r in ("rcv_morrow_brace_pistol", "rcv_spool_sidearm"):
    add(_r, tags_plus=["fold_hinge"], offers_plus=[{"id": "stock", "also_accepts": ["stk_fold"]}])

# --- balance: parts nobody had a reason to pick, and parts that were the answer everywhere. Hand-made parts of the same
# pass were changed in their own detailed_*.json; rifles and levers in CLASS_BASE of tools/import_catalog.py.
def _bal(pid, name, *mods, **kw):
    """The whole list of modifiers of a part anew: (stat, op, value) or (stat, op, value, {"state": ...})."""
    add(pid, modifiers=[mod(m[0], m[1], m[2], label=name, **(m[3] if len(m) > 3 else {})) for m in mods], **kw)


def _kick(v, extra=None):          # recoil both ways
    return [("recoil_v", "mul_pct", v, extra or {}), ("recoil_h", "mul_pct", v, extra or {})]


def _st(**s):
    return {"state": s}


ADD, PCT = "add", "mul_pct"
DIM, DIRTY = _st(light_level="dim"), _st(foul_band={"ne": "clean"})

# 1. Parts nobody had a reason to pick: each is now best or second best at one thing in its slot.
# triggers
_bal("trg_glove_shoe", "Glove Shoe", ("fire_rate", PCT, -4), ("handling", ADD, 3))
_bal("trg_rhythm_chain", "Rhythm Chain", *_kick(3), ("damage", PCT, 15, _st(shot_in_string={"eq": 3})), special="Timed Pull: the third shot of a string does damage +15%")
_bal("trg_metronome_pull", "Metronome Pull", ("steadiness", ADD, 3), *_kick(-12, _st(mode="semi", shot_in_string={"gte": 2})), special="Even Cadence: recoil -12% from the second shot of a string in semi auto")
_bal("trg_cadence_match", "Cadence Match", ("steadiness", ADD, 9), ("fire_rate", PCT, 2), ("steadiness", ADD, 9, _st(mode="semi", shot_in_string={"gte": 3})), special="Steady Cadence: the steadiness bonus doubles from the third shot of a string in semi auto")
_bal("trg_roller_match", "Roller Match", ("steadiness", ADD, 8), ("fire_rate", PCT, 6), ("spread", PCT, -6, _st(mode="semi", shot_in_string={"gte": 2})), special="Roll Through: rapid semi shots group tighter")
_bal("trg_reset_click_tactile", "Reset-Click Tactile", ("noise", ADD, 1), ("steadiness", ADD, 17, _st(shot_in_string={"eq": 2})), special="Cue Click: second shot steadiness +17 after a tactile reset")
_bal("trg_rangefinder_wall", "Rangefinder Wall", ("steadiness", ADD, 6), ("range", ADD, 10))
_bal("trg_hybrid_burst_semi", "Hybrid Burst-Semi", ("handling", ADD, 2))
# springs
_bal("spr_cold_weather_spring", "Cold-Weather Spring", ("reliability", ADD, 10, _st(heat={"lt": 20})), special="Frost-Ready: a cold gun runs best")
_bal("spr_overcharge_spring", "Overcharge Spring", ("fire_rate", PCT, -4), ("reliability", ADD, 5, _st(load_power="hot")), *_kick(-12, _st(load_power="hot")))
_bal("spr_wear_tolerant_spring", "Wear-Tolerant Spring", ("reliability", ADD, 3), ("reliability", ADD, 9, DIRTY), special="Long Life: dirt hardly slows it down")
_bal("spr_silent_return_spring", "Silent Return Spring", ("noise", ADD, -6), ("fire_rate", PCT, -3))
# buffers, butt pads
_bal("buf_adaptive_sleeve_buffer", "Adaptive Sleeve Buffer", *_kick(-6), ("handling", ADD, 3))
_bal("btp_rubber_slab_pad", "Rubber Slab Pad", ("recoil_v", PCT, -3), ("recoil_h", PCT, -12))
_bal("btp_spring_cell_pad", "Spring-Cell Pad", *_kick(3, _st(shot_in_string={"lte": 1})), *_kick(-10, _st(shot_in_string={"gte": 2})), special="Recoil Return: recoil -10% from the second shot of a string")
_bal("btp_slick_skid_pad", "Slick Skid Pad", *_kick(7.5), ("handling", ADD, 3.75))
# charging handles, bolt releases
_bal("chg_oversized_gripper", "Oversized Gripper", ("reload_time", PCT, -6))
_bal("chg_fixed_fold_handle", "Fixed-Fold Handle", ("reliability", ADD, 4), ("steadiness", ADD, 3))
_bal("chg_mirror_lever", "Mirror Lever", ("fire_rate", PCT, 4))
_bal("chg_quiet_charge", "Quiet-Charge", ("noise", ADD, -8), ("fire_rate", PCT, -2))
_bal("chg_compact_nub", "Compact Nub", ("handling", ADD, 4), ("reload_time", PCT, 6))
_bal("rel_triangle_pad", "Triangle Pad", ("reload_time", PCT, -3), ("handling", ADD, 2), special="Gloved Thumb: reload time -3%, gloves or not")
_bal("rel_slim_flush_release", "Slim Flush Release", ("handling", ADD, 3), ("reload_time", PCT, 4))
_bal("rel_hold_open_plus", "Hold-Open Plus", ("reliability", ADD, 3), ("reload_time", PCT, -3))
# safeties: twelve of fifteen did nothing a player can see
_bal("saf_short_throw_selector", "Short-Throw Selector", ("fire_rate", PCT, 2))
_bal("saf_paddle_selector", "Paddle Selector", ("steadiness", ADD, 3))
_bal("saf_tang_safety", "Tang Safety", ("handling", ADD, 4))
_bal("saf_grip_safety", "Grip Safety", ("steadiness", ADD, 4))
_bal("saf_illuminated_safe", "Illuminated Safe", ("steadiness", ADD, 6, DIM))
# ports, firing pins
_bal("ejp_scrap_magnet_port", "Scrap Magnet Port", ("noise", ADD, -2), ("reliability", ADD, 2))
_bal("pin_dead_blow_hammer", "Dead-Blow Hammer", ("reliability", ADD, 7), ("fire_rate", PCT, -4))
_bal("pin_double_action_pull", "Double-Action Pull", ("fire_rate", PCT, -8, _st(shot_in_string={"lte": 1})), ("handling", ADD, 3))
_bal("pin_striker_block", "Striker Block", ("reliability", ADD, 2), ("steadiness", ADD, 3))
# foregrips
_bal("fgp_vertical_grip", "Vertical Grip", ("recoil_v", PCT, -15), ("recoil_h", PCT, -3))
_bal("fgp_angled_grip", "Angled Grip", ("handling", ADD, 4), *_kick(3))
_bal("fgp_insulated_grip", "Insulated Grip", ("heat_gain", PCT, -10))
_bal("fgp_hand_stop_wedge", "Hand-Stop Wedge", *_kick(-6), ("steadiness", ADD, 5))
_bal("fgp_heated_hold", "Heated Hold", *_kick(-4.5), *_kick(-10, _st(heat={"lt": 20})), special="Cold Hands: holds best while the gun is cold")
# slings, rail covers
_bal("sln_two_point_sling", "Two-Point Sling", ("steadiness", ADD, 4), ("steadiness", ADD, 10, _st(braced=True)), special="Braced Hold: steadiness +10 more when braced")
_bal("sln_silent_sling", "Silent Sling", ("noise", ADD, -4))
_bal("sln_bungee_sling", "Bungee Sling", ("handling", ADD, 3))
_bal("sln_haul_sling", "Haul Sling", *_kick(-6))
_bal("rcov_low_anti_snag_cover", "Low Anti-Snag Cover", ("handling", ADD, 1), ("noise", ADD, -1))
# muzzle devices
_bal("mz_horizontal_slot", "Horizontal Slot", ("recoil_h", PCT, -30), special="Horizontal drift -30%; vertical unchanged")
_bal("mz_jetport_dual_axis", "Jetport Dual-Axis", *_kick(-16), ("steadiness", ADD, 3), ("noise", ADD, 8))
_bal("mz_raceway_carbon", "Raceway Carbon", *_kick(-6), ("handling", ADD, 3.5), ("durability", ADD, -15))
_bal("mz_cinder_bladed", "Cinder Bladed", ("noise", ADD, 4), ("spread", PCT, -12, DIM), special="No glare for the shooter: accuracy +1.5 in dim light")
_bal("mz_spark_veil", "Spark Veil", *_kick(6), ("heat_gain", PCT, -12))
_bal("mz_choke_open_bore", "Open Bore", ("spread", PCT, 24), ("range", ADD, -10), ("damage", PCT, 8, _st(range_band="close")), special="Damage +1 up close")
_bal("mz_shell_brake_ring", "Shell Brake Ring", ("recoil_v", PCT, -18), ("recoil_h", PCT, -6), ("spread", PCT, 8))
# magazine parts
_bal("mag_spg_rest_safe", "Rest-Safe Spring", ("durability", ADD, 5), ("reliability", ADD, 12, _st(first_after="pause")), special="A gun that has rested feeds without a hitch")
_bal("mag_spg_coated", "Coated Spring", ("reliability", ADD, 4), ("reliability", ADD, 8, DIRTY))
_bal("mag_fol_weighted", "Weighted Follower", ("reliability", ADD, 4), ("steadiness", ADD, 3))
_bal("mag_gate_loaded_rotary", "Gate-Loaded Rotary", ("magazine_size", "set", 7), ("reload_time", PCT, 10), ("reliability", ADD, 8))
# mounts, reticle, lasers, sights
_bal("mnt_low_profile_mount", "Low Profile Mount", ("steadiness", ADD, 4))
_bal("mnt_high_riser", "High Riser", ("handling", ADD, 3))
_bal("mnt_quick_detach_lever", "Quick-Detach Lever", ("reliability", ADD, -4), ("handling", ADD, 4.5))
_bal("ret_dot_ladder", "Dot Ladder", ("spread", PCT, -16), ("range", ADD, 5))
_bal("lsr_pulse_beam", "Pulse Beam", ("handling", ADD, 9, _st(hip=True)), ("spread", PCT, 8, _st(hip=True)))
_bal("opt_heat_soak_holo", "Heat-Soak Holo", ("spread", PCT, 8, _st(warm_s={"lt": 10})), ("spread", PCT, -24, _st(warm_s={"gte": 10})), special="Warm-up: accuracy -1 for the first 10 s, then accuracy +3 for the rest.")

# 2. Parts that were the answer on nearly every gun: one correction each.
_bal("buf_dual_mass_buffer", "Dual-Mass Buffer", *_kick(-9), *_kick(-6, _st(shot_in_string={"lte": 1})))                    # was -13.5 with reliability +4
_bal("trg_pause_reset_burst", "Pause-Reset Burst", *_kick(-6), ("fire_rate", PCT, -6), *_kick(-15, _st(mode="burst")))      # was -21 in every mode
_bal("trg_overdrive_trigger", "Overdrive Trigger", ("fire_rate", PCT, 22), ("steadiness", ADD, -6), ("heat_gain", PCT, 30), ("heat_gain", PCT, 100, _st(heat={"gte": 60})))  # was +30
_bal("trg_silent_break", "Silent-Break", ("steadiness", ADD, 2), ("noise", ADD, -2), ("noise", PCT, -10), special="Hush Break: the shot itself is 10% quieter")
_bal("ejp_kicker_ejector", "Kicker Ejector", ("fire_rate", PCT, 5))
_bal("mag_weighted_tungsten_plate", "Weighted Tungsten Plate", *_kick(-12), ("handling", ADD, -3))                               # its price counted only on the move, never at the range
_bal("mag_grip_extension_plate", "Grip Extension Plate", *_kick(-6))                                                           # handling +3 is the flush plate's
_bal("mag_tanker_drum", "Tanker Drum", ("magazine_size", "set", 100), ("durability", ADD, 15), ("handling", ADD, -6))
_bal("mag_banana_curve", "Banana Curve", ("magazine_size", "set", 30), ("reliability", ADD, 8), ("handling", ADD, -3, _st(stance="prone")))
_bal("mnt_one_piece_cantilever", "One-Piece Cantilever", ("reliability", ADD, 8), ("steadiness", ADD, 2))
_bal("mnt_heavy_steel_mount", "Heavy Steel Mount", ("reliability", ADD, 16), ("handling", ADD, -3))
_bal("hg_carbine_short_guard", "Carbine Short Guard", ("handling", ADD, 6), ("range", ADD, -5), ("handling", ADD, 4, _st(indoors=True)))   # the range counts as indoors: it was +16.5 there
_bal("grp_steepback", "Steepback", ("handling", ADD, 6), *_kick(4.5))
_bal("spr_overbuilt_coil", "Overbuilt Coil", ("reliability", ADD, 8), ("durability", PCT, 30), ("fire_rate", PCT, -3), special="Service Life: durability +30%")
_bal("opt_knife_edge_match", "Knife-Edge Match", ("spread", PCT, -24), ("spread", PCT, 8, DIM), ("spread", PCT, -8, _st(braced=True)))
_bal("opt_insert_globe", "Insert Globe", ("spread", PCT, -16), ("spread", PCT, -4, DIM), settings=[       # was -24 before its insert, and the fast one kept all of it
    {"id": "precision", "label": "Precision", "default": True, "modifiers": [mod("spread", PCT, -8, label="Insert Globe")]},
    {"id": "bright", "label": "Bright", "modifiers": [mod("spread", PCT, -4, label="Insert Globe", state={"light_level": "dim"})]},
    {"id": "fast", "label": "Fast", "modifiers": [mod("handling", ADD, 3, label="Insert Globe"), mod("spread", PCT, 8, label="Insert Globe")]}])
_bal("stk_gel_core_stock", "Gel-Core Stock", *_kick(-18), ("handling", ADD, -4.5), *_kick(-9, {"when": {"has": "fam:mag", "scope": "fire_unit"}}))
_bal("mag_cat_bolt_catch_release", "Bolt-Catch Release", ("reload_time", PCT, -10), ("handling", ADD, 1.5))
_bal("mag_spg_light_load", "Light-Load Spring", ("reload_time", PCT, -10), ("reliability", ADD, -6, DIRTY), special="Worse reliability when dirty")   # rain and mud do not exist here: it had no price
_bal("opt_grand_stack", "Grand Stack", ("spread", PCT, -24), ("range", ADD, 30), ("spread", PCT, 16, _st(braced=False, zoom={"gte": 18})))
add("opt_dual_aperture_flip", settings=[
    {"id": "large", "label": "Large", "default": True, "modifiers": [mod("handling", ADD, 4, label="Dual-Aperture Flip")]},
    {"id": "small", "label": "Small", "modifiers": [mod("spread", PCT, -16, label="Dual-Aperture Flip")]}])
add("mz_choke_adjustable_dial_choke", settings=[        # it did all that the fixed chokes do, for less: now it covers the middle
    {"id": i, "label": i.capitalize(), **({"default": True} if v == 0 else {}), "modifiers": [mod("spread", PCT, v, label="Adjustable Dial Choke")] if v else []}
    for i, v in (("open", 24), ("wide", 16), ("loose", 8), ("modified", 0), ("improved", -4), ("tight", -8), ("full", -12))])

# 3. Receivers. Rifles and levers led in no drill and in no number of their own (see CLASS_BASE); these eight lost to a sibling.
_bal("rcv_saltlick_ladder_sight", "Saltlick Ladder-Sight", ("handling", ADD, -3), ("range", ADD, 10), ("spread", PCT, -12, _st(braced=True)), special="Ladder Set: reaches far, and shoots tighter when braced")
_bal("rcv_twin_tube_lever", "Twin-Tube Lever", ("reload_time", PCT, 10), ("magazine_size", PCT, 30))
_bal("rcv_split_frame_packer", "Split-Frame Packer", ("spread", PCT, 8), ("handling", ADD, 8))
_bal("rcv_gale_dual_barrel", "Gale Dual-Barrel", ("reload_time", PCT, 20), ("damage", PCT, 8))
_bal("rcv_breacher_pump", "Breacher Pump", ("range", ADD, -5), ("damage", PCT, 16), ("spread", PCT, 8), special="Breach Round: a wide, heavy hit")
_bal("rcv_gambler_lever_scatter", "Gambler Lever Scatter", ("fire_rate", PCT, -8), ("damage", PCT, 24, _st(first_after="reload")), special="Flip-Cock: the first shell after a reload hits a quarter harder")
_bal("rcv_bastion_gun", "Bastion Gun", ("handling", ADD, -9), ("steadiness", ADD, 5), *_kick(-15), ("reliability", ADD, 6))
_bal("rcv_pacer_light_support", "Pacer Light Support", ("handling", ADD, 8))

# 4. Prices out of line with what the part does (its shelf's middle price in brackets).
for _p, _c in {"trg_sniper_hair_wall": 190, "trg_cadence_match": 200, "trg_custom_tuned_elite": 640, "hg_tool_less_swap_guard": 95, "hg_armored_ballistic_guard": 110, "trg_charge_burst": 150,
               "mz_single_baffle_cap": 30, "mz_pepperpot": 40, "buf_tungsten_core_buffer": 130}.items():
    add(_p, set={"price": _c})

# Shells need the long cylinder of the Magpie Two-Bore; the ordinary one is for the short rounds revolvers fire.
add("mag_revolving_cylinder", ammo={"accepts_families": ["pistol", "mag"]})

# These work now; the notes that put them off are out of date.
for _p in ("trg_cadence_match", "trg_roller_match", "rel_triangle_pad", "rcv_gambler_lever_scatter"):
    add(_p, set={"deferred": []})
add("opt_dual_aperture_flip", set={"special": "Toggle: large gives aiming +2, small gives accuracy +2"})
add("hg_carbine_short_guard", set={"special": "Corner-Cut: handles even better indoors"})
add("mag_grip_extension_plate", set={"special": "A fuller grip: less recoil"})
_bal("saf_paddle_selector", "Paddle Selector", ("steadiness", ADD, 2.5), ("handling", ADD, 1.5))    # the grip safety beat it outright

# 5. Parts that shared every number with a neighbour and differed only in looks: each now does a little of what its card describes.
_bal("mz_smoke_dispersal_cone", "Smoke Dispersal Cone", ("noise", ADD, -3))
_bal("mz_breacher_knocker", "Breacher Knocker", ("steadiness", ADD, 4), ("handling", ADD, -2))
_bal("mz_muzzle_hook", "Muzzle Hook", ("steadiness", ADD, 3), ("recoil_v", PCT, -4), ("handling", ADD, -3))
_bal("mz_tanto_bayonet", "Tanto Bayonet", ("steadiness", ADD, 2), ("handling", ADD, -1))
_bal("mz_saw_back_bayonet", "Saw-Back Bayonet", ("steadiness", ADD, 3), ("handling", ADD, -2))
_bal("mz_wirecutter_bayonet", "Wirecutter Bayonet", ("recoil_v", PCT, -3), ("handling", ADD, -1))
_bal("mz_entrenching_blade_lug", "Entrenching Blade Lug", ("steadiness", ADD, 4), ("handling", ADD, -3))
_bal("lgt_solar_lamp", "Solar Lamp", ("durability", ADD, 3))
_bal("acc_mag_digital_counter", "Digital Counter", ("reload_time", PCT, -4))
_bal("acc_mag_notch_gauge", "Notch Gauge", ("reload_time", PCT, -2), ("handling", ADD, 0.5))
_bal("acc_mag_colour_band_tab", "Colour-Band Tab", ("reliability", ADD, 1))
_bal("acc_ammo_counter", "Ammo Counter", ("reload_time", PCT, -5))
_bal("acc_cleaning_pod", "Cleaning Pod", ("reliability", ADD, 4))
_bal("ext_ratchet_dial_mount", "Ratchet Dial Mount", ("spread", PCT, -10), ("handling", ADD, -1.5))
_bal("ext_torque_lock_ring", "Torque-Lock Ring", ("spread", PCT, -6), ("reliability", ADD, 3))
_bal("mag_moon_clip", "Moon Clip", ("reload_time", PCT, -18), ("handling", ADD, 1))
_bal("mag_loader_block", "Loader Block", ("reload_time", PCT, -22))
_bal("mag_loader_belt", "Loader Belt", ("reload_time", PCT, -28), ("handling", ADD, -2.5))
_bal("mag_half_moon_clip", "Half-Moon Clip", ("reload_time", PCT, -12))
_bal("mag_mag_fill_tool", "Mag Fill Tool", ("reload_time", PCT, -8), ("reliability", ADD, 3))
_bal("mag_funnel_dump_pouch", "Funnel Dump Pouch", ("reload_time", PCT, -16), ("handling", ADD, -1.5))
_bal("bpd_spring_legs", "Spring Legs", ("handling", ADD, 2))
_bal("bpd_stub_stand", "Stub Stand", ("handling", ADD, 3.5), ("steadiness", ADD, -1.5))
_bal("bpd_swivel_bipod", "Swivel Bipod", ("steadiness", ADD, 3))
_bal("ret_ring_dot", "Ring-Dot", ("handling", ADD, 1))
_bal("ret_plain_crosshair", "Plain Crosshair", ("spread", PCT, -2))
_bal("sln_single_point_sling", "Single-Point Sling", ("handling", ADD, 2))
_bal("sln_pack_link_sling", "Pack-Link Sling", ("steadiness", ADD, 2))
_bal("opt_silent_latch_flip", "Silent Latch Flip", ("handling", ADD, 1))
_bal("opt_co_witness_twin", "Co-Witness Twin", ("spread", PCT, -2))
_bal("ext_strap_link", "Strap Link", ("reload_time", PCT, -16), ("reliability", ADD, -3))
_bal("ext_auto_cycle_coupler", "Auto-Cycle Coupler", ("reload_time", PCT, -24), ("reliability", ADD, -4))
_bal("ext_swing_coupler", "Swing-Coupler", ("reload_time", PCT, -22), ("handling", ADD, -3.5))
_bal("ext_magwell_funnel", "Magwell Funnel", ("reload_time", PCT, -16), ("handling", ADD, -1.5))
_bal("mz_brake_flash_combo", "Brake-Flash Combo", ("recoil_v", PCT, -5), ("recoil_h", PCT, -5), ("noise", ADD, 1))
_bal("mz_spiral_vortex", "Spiral Vortex", ("recoil_v", PCT, -14), ("recoil_h", PCT, -8), ("noise", ADD, 8))
_bal("mz_choke_breach_standoff_choke", "Breach Standoff Choke", ("spread", PCT, 8), ("recoil_v", PCT, -5))
_bal("mag_pull_tab_plate", "Pull-Tab Plate", ("reload_time", PCT, -12))
_bal("mag_magnetic_seat_plate", "Magnetic Seat Plate", ("reload_time", PCT, -8), ("handling", ADD, 1))
_bal("mag_fol_glow", "Glow Follower", ("reload_time", PCT, -3))
_bal("mnt_absolute_co_witness_mount", "Absolute Co-Witness Mount", ("spread", PCT, -2))
_bal("mnt_lower_third_mount", "Lower-Third Mount", ("handling", ADD, 1))
add("ret_plain_crosshair", set={"special": "Honest cross: nothing in the way of the aim"})
add("opt_ir_lamp_nv", set={"light": {"range_m": 28, "cone_deg": 30, "ir": True}})

# What a light is for: it helps in the dark while it is on (`lamp`), infrared only behind a night sight (`ir_lamp`).
DARK = {"state": {"light_level": "dim", "lamp": True}}
_bal("lgt_pinpoint_torch", "Pinpoint Torch", ("spread", PCT, -10, DARK), special="Spot Beam: a long, narrow cone")
_bal("lgt_floodlamp", "Floodlamp", ("handling", ADD, 6, DARK), special="Wide Wash: lights the whole hall")
_bal("lgt_strobe_light", "Strobe Light", ("handling", ADD, 4, DARK), special="Flicker: a moving target slows down while the light is on it")
_bal("lgt_ir_illuminator", "IR Illuminator", ("spread", PCT, -14, {"state": {"light_level": "dim", "ir_lamp": True}}),
     special="Dark Glow: lights the hall for a night sight, and nobody else sees it")
_bal("lgt_micro_light", "Micro-Light", ("handling", ADD, 3, DARK), special="Small Frame: hardly weighs anything")
_bal("lgt_red_filter_light", "Red-Filter Light", ("spread", PCT, -5, DARK), special="Soft Glow: a low red light")
_bal("lgt_pressure_switch_light", "Pressure-Switch Light", ("handling", ADD, 3), ("spread", PCT, -8, DARK), special="Hold-On: lit for as long as you hold the switch")
_bal("lgt_beacon_light", "Beacon Light", ("spread", PCT, -4, DARK), special="Painted Target: marks the target for parts that look for a mark",
     set={"light": {"range_m": 20, "cone_deg": 30, "color": "red"}})
_bal("lgt_solar_lamp", "Solar Lamp", ("durability", ADD, 3), ("handling", ADD, 3, DARK), special="Daylight Recharge: never runs down")
add("lsr_pulse_beam", special="Pulse: a blinking blue dot that is easy to find")
add("lsr_rainbow_laser", special="Disco Beam: six colors that meet on the target")
add("lsr_dual_spectrum_laser", special="Toggle: the light switch goes from red to infrared")
add("lsr_spread_fan_laser", special="Fan marker: five dots as wide as the pattern")

# The toys do what they say at the range (RangeGadgets), in the words of what is there to be seen.
for _id, _says in {
    "acc_paint_splat_gun": "Splat: paint that stays and marks the target",
    "acc_foam_rocket_tube": "Soft Hit: topples things and stops a moving target for a moment",
    "acc_gel_blob_launcher": "Sticky Gel: a moving target slows down for a while",
    "acc_glitter_grenade_pod": "Sparkle: a moving target turns to the glitter",
    "acc_smoke_puff_mortar": "Smoke Cloud: eight seconds of smoke that only a thermal sight sees through",
    "acc_bubble_cannon": "Bubble Block: drifting bubbles, and each one stops a bullet",
    "acc_sound_whistle_pod": "Lure: a moving target comes to the middle",
    "acc_ping_scanner": "Ping: rings everything there is to hit for 2 s, every 15 s",
    "acc_confetti_launcher": "Party Pop: confetti at the press of a button, and after a good result",
    "acc_owner_lock": "Locked: it reads your hand for a second before the first shot",
    "acc_cleaning_pod": "Auto Clean: brushes the dirt out while you do not fire",
}.items():
    add(_id, special=_says)

# Parts that got their effect at the range last: more than one kind of round in the gun, shots off the wall, and small habits.
for _id, _says in {
    "rcv_ricochet_gun": "Bounce: shots bounce once off the walls, and a ring shows where they end up",
    "rcv_twin_tube_lever": "Dual Tube: a load of its own in each tube, and 1 s to switch",
    "mag_split_dual_feed": "Two Lanes: half of it for one load, half for another; half a second to switch",
    "mag_dual_belt_switcher": "Two Belts: a load of its own on each, and half a second to switch",
    "mag_over_under_duo": "Two Tubes: a load of its own in each, and half a second to switch",
    "rcv_choir_cylinder": "Mixed Chambers: pick the shell for each chamber; they fire in that order",
    "gas_burst_timer_gas": "Timed Cycle: the wait between bursts is a fifth shorter",
    "grp_steepback": "Snap-Aim: after a hit the gun is on the next target 15% sooner",
    "saf_dead_man_safety": "Auto-Safe: goes on after 5 s without a hand on the gun; the next pull takes it off",
}.items():
    add(_id, special=_says)
add("gas_burst_timer_gas", set={"requires": [], "requires_any": ["mode:burst", "burst_ok"]})       # a burst trigger makes bursts as well
