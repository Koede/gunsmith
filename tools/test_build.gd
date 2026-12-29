extends SceneTree
## Headless rules test: godot --headless --path . -s tools/test_build.gd
var fails := 0

## Numbers that count only in some situations: never on the bench, and at the range exactly while the situation holds.
func _moments() -> void:
	check(Moment.holds({"shot_in_string": {"gte": 4}}, {"shot_in_string": 4}) and not Moment.holds({"shot_in_string": {"gte": 4}}, {"shot_in_string": 3}), "a count is compared")
	check(Moment.holds({"light_level": "dim"}, {"light_level": ["night", "dim"]}) and not Moment.holds({"braced": true}, {}), "one of several, and nothing on the bench")
	check(not Moment.holds({"range_band": {"ne": "long"}}, {"range_band": "long"}) and not Moment.holds({"weather": "wet"}, {"braced": true}), "not equal, and an unknown word")
	check(not Moment.holds({"braced": true}, {"braced": "yes"}), "words and truths are not mixed up")
	var g := Build.for_receiver("rcv_ridge_r1")
	Autofill.fill(g)
	for s in g.slots_of_node(g.root):
		if s["offer"]["type"] == "trigger_group":
			g.install(g.root, s["key"], "trg_rolling_pull")
	var cold: float = Stats.compute(g)["build"]["fire_rate"]
	var warm := Stats.compute(g, {"shot_in_string": 6})
	check(warm["build"]["fire_rate"] > cold * 1.05 and warm["active"].size() == 6, "the Rolling Pull warms up: %d to %d" % [cold, warm["build"]["fire_rate"]])
	var odd := []
	for id in PartDB.parts:
		var all: Array = PartDB.parts[id].get("modifiers", []).duplicate()
		for s in PartDB.parts[id].get("settings", []):
			all.append_array(s.get("modifiers", []))
		for m in all:
			if m.has("state") and m["state"] is Dictionary:
				for k in m["state"]:
					if not k in Moment.NOT_YET and not k in KNOWN:
						odd.append("%s: %s" % [id, k])
	check(odd.is_empty(), "every condition is one the range knows or says it does not (%s)" % [odd])

const KNOWN := ["shot_in_string", "shot_even", "string_s", "since_shot_s", "first_after", "burst_chain", "mode", "hip", "ads_s", "target_held_s", "sight", "zoom",
	"warm_s", "range_band", "range_m", "braced", "cover_rest", "deployed", "stance", "still_s", "indoors", "heat", "mag_fill", "foul_band", "part_shots",
	"part_reloads", "hit_streak", "hit_class", "target_moving", "target_switch", "hands", "light_level", "nv", "load_power", "cal_family", "link", "linked_fire",
	"fold", "rail_attachments", "attach_mass_kg", "charged", "lamp", "ir_lamp", "target_marked", "pinged", "ranged", "smoke"]

func check(cond: bool, msg: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + msg)
	if not cond:
		fails += 1

func _count_stash(b: Build) -> int:
	var n := 0
	for e in b.stash:
		var tmp := Build.new()
		tmp.root = e["node"]
		n += tmp.all_nodes().size()
	return n

func _init() -> void:
	PartDB.ensure_loaded()
	# --- data and indexes
	check(PartDB.parts.size() > 900, "catalog loaded: %d parts" % PartDB.parts.size())
	check(PartDB.calibers.size() > 80 and PartDB.families.has("inter"), "calibers loaded: %d" % PartDB.calibers.size())
	var cands := PartDB.candidates("barrel", "shank_l", ["shank_m", "shank_s"])
	check(cands.size() >= 40, "barrel candidates by fit: %d" % cands.size())
	# --- a rifle on the first platform
	var b := Build.for_receiver("rcv_harrow_standard")
	check(b.root["children"].has("fu_1") and b.root["children"]["fu_1"]["id"] == "ext_bundle_std", "receiver defaults seat the unit bundle")
	Autofill.fill(b)
	var bad := Validator.audit(b).filter(func(i): return i["severity"] == "flag")
	check(bad.is_empty(), "autofilled Harrow rifle has no flagged parts: %s" % str(bad))
	var units := b.fire_units()
	check(units.size() == 1, "one fire unit")
	var ch := Validator.unit_chain(b, units[0]["node"])
	check(ch["state"] in ["ok", "narrowed"] and ch["usable"].size() > 0, "unit has usable ammo: %s" % str(ch["usable"].slice(0, 3)))
	# --- slot type and standard refusal with reasons
	var fu: Dictionary = b.root["children"]["fu_1"]
	var barrel_slot := b.slot_for(fu, "barrel")
	var mag_pid := "mag_banana_curve"
	var r := Validator.can_install(b, fu, barrel_slot, mag_pid)
	check(not r["ok"] and r["codes"][0] == "TYPE_MISMATCH", "magazine refused in barrel slot: %s" % str(r["reasons"]))
	var grip_slot := b.slot_for(b.root, "grip")
	var grip_p := PartDB.candidates("grip", "grip_p")
	check(grip_p.size() > 0, "pistol grips exist")
	r = Validator.can_install(b, b.root, grip_slot, grip_p[0])
	check(not r["ok"] and r["codes"][0] == "STD_MISMATCH", "pistol grip refused on rifle grip slot: %s" % str(r["reasons"]))
	# --- requires: a lever-only part is refused on a gas rifle, with the missing tag named
	var lever_part := ""
	for pid in PartDB.parts:
		var rec := PartDB.get_part(pid)
		for e in rec.get("requires", []):
			if (e is String and e == "cycle:lever") or (e is Dictionary and e["tag"] == "cycle:lever"):
				lever_part = pid
		if lever_part != "":
			break
	check(lever_part != "", "found a part that requires cycle:lever")
	if lever_part != "":
		var lf: Dictionary = PartDB.get_part(lever_part)["fits"]
		var slot := {}
		for n in b.all_nodes():
			for s in b.slots_of_node(n):
				if s["offer"]["type"] == lf["type"] and s["offer"]["standard"] == lf["standard"] and slot.is_empty():
					slot = s
					r = Validator.can_install(b, n, s, lever_part)
		if not slot.is_empty():
			check(not r["ok"] and "cycle:lever" in r["reasons"][0], "lever part refused with reason: %s" % str(r["reasons"]))
	# --- swap keeps what still fits and stashes the rest, nothing is lost
	var before := b.all_nodes().size()
	var new_barrel := ""
	for pid in PartDB.candidates("barrel", "shank_l", ["shank_m", "shank_s"]):
		if pid != fu["children"]["barrel"]["id"] and Validator.can_install(b, fu, barrel_slot, pid)["ok"] and PartDB.get_part(pid).get("offers", []).any(func(o): return o["id"] == "muzzle"):
			new_barrel = pid
			break
	b.install(fu, "barrel", new_barrel)
	check(fu["children"]["barrel"]["children"].has("muzzle") or _count_stash(b) > 0, "barrel swap keeps the muzzle device or stashes it")
	check(b.all_nodes().size() + _count_stash(b) >= before - 1, "swap loses no parts (%d seated, %d stashed)" % [b.all_nodes().size(), _count_stash(b)])
	# --- the receiver sets the class: rifle -> pistol keeps what fits, stashes the rest
	var total_before := b.all_nodes().size()
	b.stash.clear()
	_moments()
	b.swap_receiver("rcv_fleet_sidearm")
	var total_after := b.all_nodes().size() + _count_stash(b)
	check(total_after == total_before, "receiver swap loses nothing: %d before, %d seated + stashed" % [total_before, total_after])
	check(_count_stash(b) > 0, "pistol frame stashes rifle-only parts (%d stashed)" % _count_stash(b))
	check(PartDB.get_part(b.root["id"])["class"] == "pistol", "class comes from the receiver")
	# --- every receiver builds a gun
	var clean := 0
	for rid in PartDB.by_category["receiver"]:
		var rb := Build.for_receiver(rid)
		Autofill.fill(rb)
		if Validator.audit(rb).filter(func(i): return i["severity"] == "flag").is_empty():
			clean += 1
	check(clean == PartDB.by_category["receiver"].size(), "all %d receivers fill without flags (%d clean)" % [PartDB.by_category["receiver"].size(), clean])
	# --- stats
	var rb := Build.for_receiver("rcv_harrow_standard")
	Autofill.fill(rb)
	var st := Stats.compute(rb)
	check(absf(st["build"]["weight"] - rb.total_weight()) < 0.001, "weight stat equals the sum of part masses")
	check(st["build"]["magazine_size"] > 0 and st["build"]["damage"] > 0, "unit stats present (CAP %d, DMG %d)" % [st["build"]["magazine_size"], st["build"]["damage"]])
	var d := Stats.delta(rb, ["fu_1"], "barrel", "brl_longwalk_service")
	check(d.has("velocity") and d["velocity"] > 0, "long barrel raises velocity in the preview delta: %s" % str(d.get("velocity")))
	_test_detailed()
	_test_ammo_and_units()
	# --- round trip
	var rt := Build.new()
	rt.root = rt.from_dict(rb.to_dict())
	check(rt.to_dict() == rb.to_dict(), "build round-trips through its dictionary form")
	# one bore for slugs and shells: both rounds work, and an ordinary cylinder leaves only the slug
	var pie := Build.for_receiver("rcv_magpie_twobore")
	Autofill.fill(pie)
	var pu: Dictionary = pie.fire_units()[0]["node"]
	var both: Array = Validator.unit_chain(pie, pu)["usable"]
	check("cal_dray" in both and "cal_stdbore" in both, "the Magpie takes slugs and shells (%s)" % [both])
	for cal in ["cal_dray", "cal_stdbore"]:
		pu["caliber"] = cal
		check(Validator.active_caliber(pie, pu) == cal, "and %s can be loaded" % cal)
	pu["caliber"] = "cal_dray"
	var slug: Dictionary = Stats.compute(pie)["units"][0]["stats"]
	pu["caliber"] = "cal_stdbore"
	var shell: Dictionary = Stats.compute(pie)["units"][0]["stats"]
	check(shell["spread"] > slug["spread"] * 2.0 and shell["range"] < slug["range"] and shell["damage"] > slug["damage"] and shell["recoil_v"] > slug["recoil_v"], "the slug reaches, the shell hits wide and hard")
	check(not "cal_stdbore" in PartDB.accepted_calibers(PartDB.get_part("mag_revolving_cylinder")), "shells do not go into an ordinary cylinder")
	print("failures: %d" % fails)
	quit(1 if fails > 0 else 0)

func _preset(id: String) -> Build:
	for p in JSON.parse_string(FileAccess.get_file_as_string(PartDB.CONTENT + "/data/presets.json")):
		if p["id"] == id:
			var b := Build.new()
			b.root = b.from_dict(p["tree"])
			return b
	return null

func _flags(b: Build) -> Array:
	return Validator.audit(b).filter(func(i): return i["severity"] != "info").map(func(i): return i["text"])

## The detailed parts (content/base/parts/*/detailed_*.json) inside the catalog's rules.
func _test_detailed() -> void:
	var own := []
	for cat in DirAccess.get_directories_at(PartDB.CONTENT + "/parts"):
		for f in DirAccess.get_files_at("%s/parts/%s" % [PartDB.CONTENT, cat]):
			if f.begins_with("detailed_"):
				own.append_array(JSON.parse_string(FileAccess.get_file_as_string("%s/parts/%s/%s" % [PartDB.CONTENT, cat, f])).map(func(r): return r["id"]))
	check(own.size() >= 112 and own.all(func(id): return PartDB.parts.has(id) and PartDB.has_model(id)), "detailed parts loaded, each with a model: %d" % own.size())
	# --- presets
	for id in ["carbine", "marksman", "compact", "heavy", "grove", "hive"]:
		var pb := _preset(id)
		var st: Dictionary = Stats.compute(pb)["build"]
		check(_flags(pb).is_empty(), "preset %s has no problems: %s" % [id, str(_flags(pb))])
		check(Validator.usable_calibers(pb, null).size() > 0 and st["magazine_size"] > 0, "preset %s has ammo and capacity (%s, CAP %d)" % [id, str(Validator.usable_calibers(pb, null)), st["magazine_size"]])
	check(_preset("bare").all_nodes().size() == 2, "bare preset is a receiver with an empty unit")
	# --- old ids still load
	var old := Build.new()
	old.root = old.from_dict({"id": "rx_ridge_r1", "children": {"grip": {"id": "gr_ridge_classic"}}})
	check(old.root["id"] == "rcv_ridge_r1" and old.root["children"]["grip"]["id"] == "grp_ridge_classic", "retired part ids load under their new names")
	# --- rules that came with the parts
	var c := _preset("compact")
	var fu: Dictionary = c.root["children"]["fu_1"]
	var hg := c.slot_for(c.root, "handguard")
	var feed := c.slot_for(fu, "feed")
	check(not Validator.can_install(c, c.root, hg, "hg_ridge_quad14")["ok"], "long quad rail refused on a detailed short barrel")
	c.install(fu, "barrel", "brl_alleycat_short")
	check(not Validator.can_install(c, c.root, hg, "hg_ridge_quad14")["ok"], "long quad rail refused on a catalog short barrel too")
	check(not Validator.can_install(c, fu, feed, "mag_hopper_60")["ok"], "drum refused on the light-frame receiver")
	c.swap_receiver("rcv_ridge_r1")
	check(Validator.can_install(c, c.root["children"]["fu_1"], feed, "mag_hopper_60")["ok"], "drum accepted on the standard receiver")
	# --- the bolt is part of the ammo chain
	var m := _preset("carbine")
	m.install(m.root["children"]["fu_1"], "barrel", "brl_ridge_10")
	m.swap_receiver("rcv_ridge_r1s")
	m.install(m.root["children"]["fu_1"], "feed", "mag_kestrel_20")
	check(Validator.usable_calibers(m, null) == ["cal_ridge", "cal_plover"], "short barrel, slim receiver, straight magazine and standard carrier take two calibers")
	m.install(m.root, "bolt", "bolt_ridge_skel")
	check(Validator.usable_calibers(m, null) == ["cal_ridge"], "the skeleton carrier narrows that to one")
	# --- swaps go both ways between detailed and catalog parts
	var mix := _preset("carbine")
	var mfu: Dictionary = mix.root["children"]["fu_1"]
	for sw in [[mfu, "barrel", "brl_longwalk_service"], [mix.root, "stock", "stk_rampart_plate"], [mix.root, "handguard", "hg_rail_cam_transformer"], [mix.root, "trigger_group", "trg_roller_match"], [mfu, "feed", "mag_squad_mid_stack"]]:
		var rr := Validator.can_install(mix, sw[0], mix.slot_for(sw[0], sw[1]), sw[2])
		check(rr["ok"], "catalog part %s fits the detailed receiver %s" % [sw[2], str(rr["reasons"])])
	var seated := mix.all_nodes().size()
	mix.stash.clear()
	mix.swap_receiver("rcv_harrow_standard")
	check(mix.all_nodes().size() + _count_stash(mix) == seated, "detailed build on a catalog receiver loses nothing (%d stashed)" % _count_stash(mix))
	check(_flags(mix).is_empty(), "and has no problems: %s" % str(_flags(mix)))
	# --- the receiver says where the magazine goes, whatever bundle carries it
	var rn := PartDB.make_node("rcv_ridge_r1", "black_oxide")
	var bn := PartDB.make_node("ext_bundle_std", "black_oxide")
	var at := PartDB.anchor_transform(rn, "slot_fu_1")
	for s in PartDB.slots_of("ext_bundle_std"):
		if s["id"] == "feed":
			var y := (at * PartDB.slot_transform(bn, s, rn, at)).origin.y
			check(absf(y + 0.1087) < 0.0001, "magazine seats at the mouth of the magwell (y %.4f)" % y)
	rn.free()
	bn.free()

func _filled(rid: String) -> Build:
	var b := Build.for_receiver(rid)
	Autofill.fill(b)
	return b

## Ammo, settings, several units on one gun, and which modifiers count.
func _test_ammo_and_units() -> void:
	# --- the round and its load change the numbers
	var b := _filled("rcv_marshal_wheelgun")
	var u: Dictionary = b.fire_units()[0]["node"]
	var cals: Array = Validator.unit_chain(b, u)["usable"]
	check(cals.size() >= 2, "the wheelgun takes several calibers: %s" % str(cals))
	var seen := {}
	for c in cals:
		u["caliber"] = c
		check(Validator.active_caliber(b, u) == c, "%s can be chosen" % c)
		seen[int(Stats.compute(b)["build"]["damage"] * 10.0)] = true
	check(seen.size() >= 2, "calibers give different damage")
	var loads := Validator.loads_for(b, u)
	check(loads.size() >= 3, "%d loads suit it" % loads.size())
	var plain: float = Stats.compute(b)["build"]["damage"]
	var changed := false
	for l in loads:
		u["load"] = l
		changed = changed or absf(Stats.compute(b)["build"]["damage"] - plain) > 0.01
	check(changed, "a load changes the damage")
	u["caliber"] = "cal_ridge"
	check(Validator.active_caliber(b, u) != "cal_ridge", "a caliber the gun cannot take is not used")
	# --- choices survive saving
	u["caliber"] = cals[1]
	var copy := Build.new()
	copy.root = copy.from_dict(b.to_dict())
	check(copy.fire_units()[0]["node"].get("caliber", "") == cals[1], "the chosen caliber is saved with the build")
	# --- a frame turns one unit into several, each with its own barrel
	var p := _filled("rcv_barrow_pump")
	p.install(p.root, "fu_1", "ext_stacked_pair")
	Autofill.fill(p)
	check(p.fire_units().size() == 2, "a stacked pair gives two units")
	check(_flags(p).is_empty(), "and has no problems: %s" % str(_flags(p)))
	check(Stats.compute(p)["build"]["magazine_size"] == 2.0, "one round per barrel")
	p.install(p.root, "fu_1", "ext_bundle_tube")
	check(p.fire_units().size() == 1 and p.root["children"]["fu_1"]["children"].has("barrel"), "taking the frame off keeps one barrel")
	check(_flags(p).is_empty() and Stats.compute(p)["build"]["magazine_size"] > 2.0, "and the tube magazine comes back: %s" % str(_flags(p)))
	# --- a barrel goes to the slot kept for its ammunition
	var tri := _filled("rcv_harrow_standard")
	tri.remove(tri.root, "handguard")
	var rifle: String = tri.root["children"]["fu_1"]["children"]["barrel"]["id"]
	tri.install(tri.root, "fu_1", "ext_triple_cluster")
	check(tri.root["children"]["fu_1"]["children"]["unit_c"]["children"].get("barrel", {}).get("id", "") == rifle, "a rifle barrel goes to the rifle bore of a triple cluster")
	# --- an adapter goes between the gun and its magazine
	var ad := _filled("rcv_harrow_standard")
	var afu: Dictionary = ad.root["children"]["fu_1"]
	var mag: String = afu["children"]["feed"]["id"]
	ad.install(afu, "feed", "mag_locking_well_collar")
	check(afu["children"]["feed"]["children"].get("magazine_well", {}).get("id", "") == mag, "fitting a collar keeps the magazine")
	ad.remove(afu["children"]["feed"], "magazine_well")
	check(Stats.compute(ad)["build"]["magazine_size"] == 0.0, "an adapter alone holds no rounds")
	# --- refused parts do not fire
	var no := _filled("rcv_long_wheel")
	no.swap_receiver("rcv_snub_wheel")
	check(_flags(no).is_empty() or Stats.compute(no)["build"].has("_dormant"), "a gun with a refused barrel cannot fire")
	# --- a new receiver looks at the magazine again, also when both use the same bundle
	var sw2 := _filled("rcv_harrow_standard")
	sw2.swap_receiver("rcv_bolt_hawk_pistol_carbine")
	check(not _flags(sw2).any(func(t): return "connector" in t), "a rifle magazine does not stay in a pistol well")
	# --- the shuttle uses one device at a time
	var sh := _preset("carbine")
	var brl: Dictionary = sh.root["children"]["fu_1"]["children"]["barrel"]
	sh.install(brl, "muzzle", "ext_rapid_swap_shuttle")
	var node: Dictionary = brl["children"]["muzzle"]
	sh.install(node, "muzzle_b", "mz_port_brake")
	var idle: float = Stats.compute(sh)["build"]["recoil_v"]
	node["setting"] = "slot_b"
	check(Stats.compute(sh)["build"]["recoil_v"] < idle, "the second device counts once it is switched in")
	# --- hammer and pump: parts of the unit and of the gun
	var c := _preset("carbine")
	check(c.root["children"]["fu_1"]["children"].has("pin"), "the hammer sits in the fire unit")
	# --- folding: the first `set` wins and repeated bonuses fade
	var m := func(op, v): return {"m": {"stat": "handling", "op": op, "value": v}, "kind": "extender"}
	check(is_equal_approx(Stats.fold(50.0, [m.call("set", 10), m.call("set", 20)], "handling"), 10.0), "the part nearest the receiver decides a set value")
	var one := 100.0 - Stats.fold(100.0, [m.call("mul_pct", -20)], "recoil_v")
	var three := 100.0 - Stats.fold(100.0, [m.call("mul_pct", -20), m.call("mul_pct", -20), m.call("mul_pct", -20)], "recoil_v")
	check(three > one and three < one * 3.0, "three equal bonuses give more than one and less than triple (%.1f, %.1f)" % [one, three])
	# --- an empty gun has no capacity
	var e := _preset("carbine")
	e.remove(e.root["children"]["fu_1"], "feed")
	check(Stats.compute(e)["build"]["magazine_size"] == 0.0, "no magazine, no rounds")
	# --- knobs and pumps
	var bolt := _filled("rcv_willow_hunter")
	check(Validator.can_install(bolt, bolt.root, bolt.slot_for(bolt.root, "charging_handle"), "chg_acorn_knob")["ok"], "a knob goes on a bolt gun")
	check(not Validator.can_install(bolt, bolt.root, bolt.slot_for(bolt.root, "charging_handle"), "chg_standard_t_latch")["ok"], "a rifle latch does not")
	# --- the shelf: a part goes back to the very place it came from
	var shelf := _filled("rcv_longwatch_sniper")
	var moved := []
	for n in shelf.all_nodes().slice(1):
		var home := shelf.path_of(n["uid"])
		shelf.remove(shelf.node_at(home.slice(0, -1)), home[-1])
		if shelf.put_back(shelf.stash.size() - 1) != home:
			moved.append(home)
	check(moved.is_empty() and shelf.stash.is_empty(), "parts taken off go back where they were %s" % [moved])
	# --- the shelf keeps the newest, and a save reads back in the same order
	for i in 50:
		shelf.stash.append({"node": shelf.make_node("chg_acorn_knob" if i < 49 else "mz_standard_rifle_can"), "reason": "removed", "path": []})
	shelf.trim_shelf()
	var again := Saves.unpack(Saves.pack(shelf))
	check(shelf.stash.size() == Build.SHELF and again.stash.size() == Build.SHELF and again.stash[-1]["node"]["id"] == "mz_standard_rifle_can" and again.stash[0]["node"]["id"] == "chg_acorn_knob", "a full shelf keeps the newest, in order")
	# --- what is worked out once while a gun is only read is what would be worked out each time
	var held := _filled("rcv_harrow_standard")
	var each := [Stats.compute(held), Validator.audit(held), held.fire_units().size()]
	held.hold()
	check(var_to_str([Stats.compute(held), Validator.audit(held), held.fire_units().size()]) == var_to_str(each) and var_to_str(Stats.compute(held)) == var_to_str(each[0]), "held and not held read the same")
	held.let_go()
	held.remove(held.root["children"]["fu_1"], "feed")
	check(Stats.compute(held)["build"]["magazine_size"] == 0.0, "nothing old is left after letting go")
	# --- balance: good changes fade as they pile up, bad ones never do, and more of a good thing is still more
	var part := func(op, v): return {"m": {"stat": "recoil_v", "op": op, "value": v}, "kind": "part"}
	var cut := []
	for n in [1, 2, 4, 8, 40]:
		cut.append(100.0 - Stats.fold(100.0, range(n).map(func(_i): return part.call("mul_pct", -20)), "recoil_v"))
	check(is_equal_approx(cut[0], 20.0) and cut[1] < 40.0 and cut[1] > 30.0 and cut[3] > cut[2] and cut[4] < 76.0, "recoil cuts fade: %s" % [cut])
	check(is_equal_approx(Stats.fold(100.0, range(4).map(func(_i): return part.call("mul_pct", 20)), "recoil_v"), 180.0), "added recoil counts in full")
	# --- heat and dirt stay with the barrel, heat goes with time, and a new magazine is full
	var worn := _filled("rcv_harrow_standard")
	var fired := GunCycle.for_unit(worn, Stats.compute(worn)["units"][0])
	fired.state.merge({"heat": 80.0, "foul": 40.0, "mag": 3, "stop": "stovepipe", "at": Time.get_unix_time_from_system() - 14.0}, true)
	var colder := GunCycle.for_unit(worn, Stats.compute(worn)["units"][0])
	check(colder.state["heat"] > 30.0 and colder.state["heat"] < 48.0 and colder.state["foul"] == 40.0, "a gun left alone cools (%.1f)" % colder.state["heat"])
	worn = Saves.unpack(Saves.pack(worn))
	check(worn.root["children"]["fu_1"]["state"].has("at"), "a save knows when the gun was hot")
	worn.swap_receiver("rcv_ridge_r1")
	check(worn.root["children"]["fu_1"]["state"]["foul"] == 40.0 and worn.root["children"]["fu_1"]["state"]["stop"] == "stovepipe", "another receiver does not clean the barrel")
	worn.install(worn.root["children"]["fu_1"], "feed", worn.root["children"]["fu_1"]["children"]["feed"]["id"])
	var filled := GunCycle.for_unit(worn, Stats.compute(worn)["units"][0])
	check(int(filled.state["mag"]) == filled.full_mag(), "a new magazine comes full (%d of %d)" % [filled.state["mag"], filled.full_mag()])
	filled.state["heat"] = 75.0
	check(filled.heat_spread() > 1.0, "a hot barrel shoots wider")
	for id in ["rcv_barrow_pump", "rcv_dry_creek_lever"]:
		var tube := _filled(id)
		var t := GunCycle.for_unit(tube, Stats.compute(tube)["units"][0])
		check(t.loose() and absf(t.reload_time() * t.full_mag() - 2.2 * float(t.stats["reload_time"]) * t.handling_scale()) < 0.6, "%s: a whole tube takes 2.2 times the reload time" % id)
	# --- you look through one glass: a second one helps a quarter as much
	var glass := func(v, kind): return {"m": {"stat": "spread", "op": "mul_pct", "value": v}, "kind": kind}
	var single := 100.0 - Stats.fold(100.0, [glass.call(-16, "glass:optic")], "spread")
	var pair := 100.0 - Stats.fold(100.0, [glass.call(-16, "glass:optic"), glass.call(-16, "glass:optic")], "spread")
	check(pair > single and pair < single * 1.3, "a second scope helps a little (%.1f, %.1f)" % [single, pair])
	# --- a suppressor makes a gun clearly quieter
	var loud := _filled("rcv_harrow_standard")
	var quiet := _filled("rcv_harrow_standard")
	quiet.install(quiet.root["children"]["fu_1"]["children"]["barrel"], "muzzle", "mz_standard_rifle_can")
	check(Stats.compute(loud)["build"]["noise"] - Stats.compute(quiet)["build"]["noise"] > 20.0, "a can takes over 20 off the noise")
	# --- prices follow what a part does
	var flat := PartDB.parts.values().filter(func(x): return x.get("price", 0) == 100).size()
	check(flat < 40, "parts do not all cost the same (%d cost 100)" % flat)
	check(is_equal_approx(Stats.fold(10.0, [{"m": {"stat": "magazine_size", "op": "mul_pct", "value": 100}, "kind": "part"}], "magazine_size"), 20.0), "a part that doubles the capacity doubles it")
	var chain := _filled("rcv_harrow_standard")
	var tube: Dictionary = chain.root["children"]["fu_1"]["children"]["barrel"]
	tube["children"].erase("muzzle")
	chain.install(tube, "muzzle", "mz_comp_can_mount")
	var mount: Dictionary = tube["children"]["muzzle"]
	check(not Validator.can_install(chain, mount, chain.slots_of_node(mount)[0], "mz_comp_can_mount")["ok"] and Validator.can_install(chain, mount, chain.slots_of_node(mount)[0], "mz_wasp_can")["ok"], "an adapter does not chain into itself, but still carries a can")
	_test_cycle()
	_test_makers()

## Parts of one house help each other, from the fourth on; a part that counts for nothing does not.
func _test_makers() -> void:
	var b := _filled("rcv_harrow_standard")
	var made := func(h: String, k: int):
		var i := 0
		for n in b.all_nodes():
			var rec: Dictionary = PartDB.get_part(n["id"])
			rec.erase("maker")
			if h != "" and i < k:
				rec["maker"] = h
			i += 1
	made.call("", 0)
	var plain: Dictionary = Stats.compute(b)["build"]
	made.call("halvorn", 3)
	check(is_equal_approx(Stats.compute(b)["build"]["durability"], plain["durability"]), "three parts of a house bring nothing")
	made.call("halvorn", 4)
	var three: Dictionary = Stats.compute(b)["build"]
	check(is_equal_approx(three["durability"], minf(100.0, plain["durability"] + 8.0)) and is_equal_approx(three["recoil_v"], plain["recoil_v"]), "four make it last longer")
	made.call("halvorn", 6)
	check(Stats.compute(b)["build"]["recoil_v"] < plain["recoil_v"] - 1.0, "six also cut the recoil")
	made.call("kestrel", 4)
	var more: float = Stats.compute(b)["build"]["handling"] - plain["handling"]
	check(more > 2.0 and more < 4.01, "handling is counted once for the gun (+%.2f)" % more)      # up to 4: good changes fade as they pile up
	var m := Stats.makers_of(b, {b.root["uid"]: true})
	check(m["count"]["kestrel"] == 3 and m["modifiers"].is_empty(), "a refused part does not count")
	for id in PartDB._made_by:
		if PartDB.parts.has(id):
			PartDB.parts[id]["maker"] = PartDB._made_by[id]

## What the range fires with: rounds are never made or lost, jams come as often as forecast, and the state is kept.
func _test_cycle() -> void:
	var b := _filled("rcv_harrow_standard")
	var u := GunCycle.for_unit(b, Stats.compute(b)["units"][0])
	var cap := u.capacity
	check(u.rounds() == cap and cap > 10, "a gun comes to the range loaded (%d)" % cap)
	var fired := 0
	while u.rounds() > 0 and fired < 500:
		if u.pull()["shot"]:
			fired += 1
		if u.jammed():
			break
	check(fired == cap and not u.jammed(), "a clean gun empties its magazine without a stoppage (%d of %d)" % [fired, cap])
	check(u.pull()["dry"], "and then it is empty")
	u.reload()
	check(u.rounds() == cap and u.can_reload(), "an empty gun gets a magazine, and one goes in the chamber")
	u.reload()
	check(u.rounds() == cap + 1 and not u.can_reload(), "a loaded gun gets one more")
	check(b.root["children"]["fu_1"]["state"]["mag"] == cap, "the state is in the build")
	# as dirty and hot as it gets, the forecast is what happens
	var stops := 0
	var said := 0.0
	var causes := {}
	for i in 4000:
		u.state.merge({"foul": 80.0, "heat": 80.0, "mag": 10, "chamber": 1, "stop": ""}, true)
		said += u.forecast() / 4000.0
		if u.pull()["stop"] != "":
			stops += 1
			causes[u.state["causes"][0][0]] = true
			check(GunCycle.STOPPAGES.has(u.state["stop"]), "a known stoppage") if stops == 1 else null
			u.clear()
	check(absf(stops / 4000.0 - said) < 0.03 and said > 0.05, "jams come as often as the forecast says (%.3f, %.3f)" % [stops / 4000.0, said])
	check(causes.has("dirt in the action"), "and dirt is named as the cause: %s" % [causes.keys()])
	u.clean()
	check(u.forecast() == 0.0, "cleaning takes the risk away")
	# every way a stoppage ends leaves a gun that fires or is empty
	for id in GunCycle.STOPPAGES:
		u.state.merge({"mag": 3, "chamber": 0 if id != "no_fire" else 1, "stop": id}, true)
		u.clear()
		check(not u.jammed() and int(u.state["chamber"]) == 1 and int(u.state["mag"]) == 2, "%s is cleared" % id)
	# tubes fill one by one, cylinders have no round on top
	var tube := _filled("rcv_barrow_pump")
	var t := GunCycle.for_unit(tube, Stats.compute(tube)["units"][0])
	t.pull(); t.pull()
	var n := t.rounds()
	t.load_one()
	check(t.loose() and t.rounds() == n + 1, "a tube takes one round at a time")
	var wheel := _filled("rcv_snub_wheel")
	var w := GunCycle.for_unit(wheel, Stats.compute(wheel)["units"][0])
	w.reload()
	check(w.rounds() == w.capacity, "a cylinder holds what it holds (%d)" % w.rounds())
	check(GunCycle.modes_of(tube) == ["manual"] and "auto" in GunCycle.modes_of(_preset("carbine")), "a pump is worked by hand, a carbine has automatic")
	# saved with the build, left out of a code
	u.state["shots"] = 77
	var again := Saves.from_code(Saves.to_code(b))
	check(not again.root["children"]["fu_1"].has("state"), "a shared gun arrives clean")
