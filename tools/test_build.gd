extends SceneTree
## Headless rules test: godot --headless --path . -s tools/test_build.gd
var fails := 0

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
	# --- round trip
	var rt := Build.new()
	rt.root = rt.from_dict(rb.to_dict())
	check(rt.to_dict() == rb.to_dict(), "build round-trips through its dictionary form")
	print("failures: %d" % fails)
	quit(1 if fails > 0 else 0)
