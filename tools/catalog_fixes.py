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
