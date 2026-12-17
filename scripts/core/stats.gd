class_name Stats
extends RefCounted
## Stat calculator (handoff feature 06). Per fire unit: receiver base stats and the caliber, then every modifier of the
## unit's parts plus the shared parts, folded as set, add, mul_pct (summed, floor 0.10), clamp, then the final clamp to the
## stat limits. Build rollups follow glossary section 4. Modifiers with a runtime `state` are listed, not applied.

const EXT_FACTOR := 0.6
const GROUP_FACTOR := 0.8

static func total(build: Build, stat: String) -> float:
	var t := 0.0
	for n in build.all_nodes():
		var rec := PartDB.get_part(n["id"])
		match stat:
			"complexity": t += float(rec.get("complexity", 0))
			"price": t += float(rec.get("price", 0))
			"weight": t += float(rec.get("mass_kg", 0.0))
	return t

static func _when_ok(m: Dictionary, tags: Dictionary) -> bool:
	if not m.has("when"):
		return true
	var w = m["when"]
	if not (w is Dictionary):
		return true
	var has = w.get("has", [])
	if has is String:
		has = [has]
	for t in has:
		if not tags.has(t):
			return false
	var none = w.get("none", [])
	if none is String:
		none = [none]
	for t in none:
		if tags.has(t):
			return false
	var any: Array = w.get("any", [])
	if not any.is_empty():
		var hit := false
		for t in any:
			if tags.has(t):
				hit = true
		if not hit:
			return false
	return true

static func _collect(node: Dictionary, out: Array, skip_units: Dictionary = {}) -> void:
	if skip_units.has(node["uid"]):
		return
	out.append(node)
	for c in node["children"].values():
		_collect(c, out, skip_units)

## Fold the modifiers for one stat. `mods` = [{m, kind}] where kind is "part" or "extender".
static func fold(base: float, mods: Array, stat: String) -> float:
	var def: Dictionary = PartDB.stats_def.get(stat, {})
	var v := base
	var sets: Array = []
	var adds := 0.0
	var pct := 0.0
	var clamp_lo = null
	var clamp_hi = null
	var group_seen := {}
	for e in mods:
		var m: Dictionary = e["m"]
		var group: String = m.get("stack_group", "ext:" + stat if e["kind"] == "extender" else "")
		var factor := 1.0
		var good_up: bool = def.get("good", "up") == "up"
		if group != "":
			var beneficial: bool = (float(m["value"]) > 0) == good_up if m["op"] != "set" else true
			if beneficial:
				var k: int = group_seen.get(group, 0)
				group_seen[group] = k + 1
				var f := EXT_FACTOR if group.begins_with("ext:") else GROUP_FACTOR
				factor = maxf(pow(f, k), 0.2)
		match m["op"]:
			"set": sets.append(float(m["value"]))
			"add": adds += float(m["value"]) * factor
			"mul_pct": pct += float(m["value"]) * factor
			"clamp":
				if m.has("min"):
					clamp_lo = float(m["min"])
				if m.has("max"):
					clamp_hi = float(m["max"])
	if not sets.is_empty():
		v = sets[sets.size() - 1]
	v += adds
	v *= maxf(1.0 + pct / 100.0, 0.10)
	if clamp_lo != null:
		v = maxf(v, clamp_lo)
	if clamp_hi != null:
		v = minf(v, clamp_hi)
	return v

static func _limit(stat: String, v: float) -> float:
	var def: Dictionary = PartDB.stats_def.get(stat, {})
	if def.is_empty():
		return v
	return clampf(v, float(def["min"]), float(def["max"]))

## Full computation. Returns {build:{stat:value}, units:[{id, caliber, stats, state}], conditional: n}.
static func compute(build: Build) -> Dictionary:
	PartDB.ensure_loaded()
	var out := {"build": {}, "units": [], "conditional": 0}
	if build.root.is_empty():
		return out
	var rrec := PartDB.get_part(build.root["id"])
	var base: Dictionary = rrec.get("base_stats", {}).duplicate()
	var tags := build.tags_without({})
	var units := build.fire_units()
	var unit_uids := {}
	for u in units:
		unit_uids[u["node"]["uid"]] = true
	# shared parts: everything outside the unit subtrees
	var shared: Array = []
	_collect(build.root, shared, unit_uids)
	var rel_list: Array = []
	var any_unit := false
	for u in units:
		var nodes: Array = shared.duplicate()
		_collect(u["node"], nodes)
		var ch := Validator.unit_chain(build, u["node"])
		var cal_id: String = ch["usable"][0] if not ch["usable"].is_empty() else (ch["barrel"][0] if not ch["barrel"].is_empty() else "")
		var ub := base.duplicate()
		var fam: String = PartDB.calibers.get(cal_id, {}).get("caliber_family", "")
		var fb: Dictionary = PartDB.stats_def["_family_base"].get(fam, {})
		ub["damage"] = fb.get("damage", 30)
		ub["velocity"] = fb.get("velocity", 780)
		ub["penetration"] = PartDB.calibers.get(cal_id, {}).get("ballistic", {}).get("pen", 20)
		ub["magazine_size"] = 0
		for m in PartDB.calibers.get(cal_id, {}).get("modifiers", []):
			pass
		var by_stat := {}
		for n in nodes:
			var rec := PartDB.get_part(n["id"])
			for m in rec.get("modifiers", []):
				if m.has("state"):
					out["conditional"] += 1
					continue
				if not _when_ok(m, tags):
					continue
				if not by_stat.has(m["stat"]):
					by_stat[m["stat"]] = []
				by_stat[m["stat"]].append({"m": m, "kind": "extender" if rec.get("kind", "") == "extender" and rec["id"].begins_with("ext_") and not rec["id"].begins_with("ext_bundle") else "part"})
		var us := {}
		for stat in ub:
			us[stat] = ub[stat]
		for stat in by_stat:
			us[stat] = fold(float(us.get(stat, 0.0)), by_stat[stat], stat)
		# penalties pass: extra units and complexity
		var over_units := maxi(0, units.size() - int(rrec.get("fire_unit_slots", 1)))
		var cpx := total(build, "complexity")
		var budget: float = float(rrec.get("complexity_budget", 100))
		var rel: float = float(us.get("reliability", 78)) - 10.0 * over_units - 0.5 * maxf(0.0, cpx - budget)
		us["reliability"] = rel
		for stat in us:
			us[stat] = _limit(stat, float(us[stat]))
		if ch["state"] in ["empty", "no_barrel"]:
			us["_dormant"] = true
		out["units"].append({"id": u["id"], "caliber": cal_id, "stats": us, "state": ch["state"]})
		rel_list.append(us["reliability"])
		any_unit = true
	# build level
	var b := {}
	var weight := total(build, "weight")
	b["weight"] = weight
	b["price"] = total(build, "price")
	b["complexity"] = total(build, "complexity")
	var hand_mods: Array = []
	var stb_mods: Array = []
	var all_nodes: Array = []
	_collect(build.root, all_nodes)
	for n in all_nodes:
		var rec := PartDB.get_part(n["id"])
		for m in rec.get("modifiers", []):
			if m.has("state") or not _when_ok(m, tags):
				continue
			var kind := "extender" if rec.get("kind", "") == "extender" and not rec["id"].begins_with("ext_bundle") else "part"
			if m["stat"] == "handling":
				hand_mods.append({"m": m, "kind": kind})
			elif m["stat"] == "steadiness":
				stb_mods.append({"m": m, "kind": kind})
	var wref: float = float(rrec.get("weight_ref", 3.0))
	var hnd := fold(float(base.get("handling", 70)), hand_mods, "handling") - 5.0 * maxf(0.0, weight - wref)
	hnd *= 1.0 - 0.10 * maxi(0, units.size() - int(rrec.get("fire_unit_slots", 1)))
	b["handling"] = hnd
	b["steadiness"] = fold(float(base.get("steadiness", 50)), stb_mods, "steadiness")
	if any_unit:
		var us: Array = out["units"].map(func(u): return u["stats"])
		var live: Array = us.filter(func(s): return not s.has("_dormant"))
		if live.is_empty():
			live = us
		b["damage"] = _sum(live, "damage")
		b["fire_rate"] = _max(live, "fire_rate")
		b["velocity"] = _max(live, "velocity")
		b["spread"] = _max(live, "spread")
		b["recoil_v"] = _sum(live, "recoil_v") * (0.9 if live.size() > 1 else 1.0)
		b["recoil_h"] = _sum(live, "recoil_h") * (0.9 if live.size() > 1 else 1.0)
		b["range"] = _max(live, "range")
		b["penetration"] = _max(live, "penetration")
		b["noise"] = minf(100.0, _max(live, "noise") + 3.0 * (live.size() - 1))
		b["heat_gain"] = _max(live, "heat_gain")
		b["durability"] = _min(live, "durability")
		var mn := 1000.0
		var mean := 0.0
		for s in live:
			mn = minf(mn, float(s["reliability"]))
			mean += float(s["reliability"])
		mean /= live.size()
		b["reliability"] = 0.8 * mn + 0.2 * mean
		b["magazine_size"] = _sum(live, "magazine_size")
		b["reload_time"] = _max(live, "reload_time")
	for stat in b:
		b[stat] = _limit(stat, float(b[stat]))
	out["build"] = b
	return out

static func _sum(l: Array, k: String) -> float:
	var t := 0.0
	for s in l:
		t += float(s.get(k, 0))
	return t

static func _max(l: Array, k: String) -> float:
	var t := -1e9
	for s in l:
		t = maxf(t, float(s.get(k, 0)))
	return t

static func _min(l: Array, k: String) -> float:
	var t := 1e9
	for s in l:
		t = minf(t, float(s.get(k, 0)))
	return t

## Stat changes from seating `part_id` at `key` of `parent` (computed on a scratch copy of the build).
static func delta(build: Build, parent_path: Array, key: String, part_id: String) -> Dictionary:
	var before: Dictionary = compute(build)["build"]
	var scratch := Build.new()
	scratch.root = scratch.from_dict(build.to_dict())
	var parent := scratch.node_at(parent_path)
	if parent.is_empty():
		return {}
	scratch.install(parent, key, part_id)
	var after: Dictionary = compute(scratch)["build"]
	var out := {}
	for s in after:
		var d: float = float(after[s]) - float(before.get(s, 0.0))
		if absf(d) > 0.0001:
			out[s] = d
	return out
