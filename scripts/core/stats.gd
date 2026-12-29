class_name Stats
extends RefCounted
## Stat calculator (handoff feature 06). Per fire unit: receiver base stats and the caliber, then every modifier of the
## unit's parts plus the shared parts, folded as set, add, mul_pct (summed, floor 0.10), clamp, then the final clamp to the
## stat limits. Build rollups follow glossary section 4. Modifiers with a runtime `state` are listed, not applied.

const EXT_FACTOR := 0.6
const GROUP_FACTOR := 0.8
const SIGHT_FACTOR := 0.25          # you look through one glass: a second scope on the rail helps little

static func total(build: Build, stat: String) -> float:
	var t := 0.0
	for n in build.all_nodes():
		var rec := PartDB.get_part(n["id"])
		match stat:
			"complexity": t += float(rec.get("complexity", 0))
			"price": t += float(rec.get("price", 0))
			"weight": t += float(rec.get("mass_kg", 0.0))
	return t

## "With magnum ammo" asks what is loaded, not what the parts could take: on a gun for two families only one counts at a time.
static func _with_ammo(tags: Dictionary, when, loaded: Dictionary) -> Dictionary:
	if loaded.is_empty() or not "fam:" in str(when) or when is Dictionary and when.get("scope", "build") == "self":
		return tags
	var t := loaded.duplicate()
	for k in tags:
		if not String(k).begins_with("fam:"):
			t[k] = true
	return t

static func _when_ok(m: Dictionary, tags: Dictionary) -> bool:
	if not m.has("when"):
		return true
	var w = m["when"]
	if not (w is Dictionary):
		return false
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

## Fold the modifiers for one stat. `mods` = [{m, kind, share}] where kind is "part" or "extender" and `share` divides an
## add between the fire units of the gun. Parts come before what sits on them, so the first `set` is the shallowest and wins.
static func fold(base: float, mods: Array, stat: String) -> float:
	var good_up: bool = PartDB.stats_def.get(stat, {}).get("good", "up") == "up"
	var v := base
	var set_v = null
	var adds := 0.0                                    # the bad changes; the good ones fade as they pile up
	var pct := 0.0
	var good_adds := 0.0
	var good_pct := 0.0
	var clamp_lo = null
	var clamp_hi = null
	var groups := {}                                   # group -> [{gain, add, pct}], best first below
	for e in mods:
		var m: Dictionary = e["m"]
		var x := float(m.get("value", 0.0))
		match m["op"]:
			"set":
				if set_v == null:
					set_v = x
				continue
			"clamp":
				if m.has("min"):
					clamp_lo = float(m["min"])
				if m.has("max"):
					clamp_hi = float(m["max"])
				continue
		var is_add: bool = m["op"] == "add"
		if is_add:
			x /= maxf(float(e.get("share", 1)), 1.0)
		var group: String = m.get("stack_group", "ext:" + stat if e["kind"] == "extender" else e["kind"] + stat if String(e["kind"]).begins_with("glass:") else "")
		if group != "" and (x > 0.0) == good_up:
			if not groups.has(group):
				groups[group] = []
			groups[group].append({"gain": absf(x) if not is_add else absf(x) * 100.0 / maxf(absf(base), 1.0), "x": x, "add": is_add})
		elif (x > 0.0) == good_up:
			if is_add:
				good_adds += x
			else:
				good_pct += x
		elif is_add:
			adds += x
		else:
			pct += x
	for g in groups:
		var f := EXT_FACTOR if String(g).begins_with("ext:") else SIGHT_FACTOR if String(g).begins_with("glass:") else GROUP_FACTOR
		var list: Array = groups[g]
		list.sort_custom(func(a, b): return a["gain"] > b["gain"])
		for k in list.size():
			var part: float = list[k]["x"] * maxf(pow(f, k), 0.2)
			if list[k]["add"]:
				good_adds += part
			else:
				good_pct += part
	var soft: Dictionary = PartDB.stats_def.get("_soft_steps", {})
	adds += _fade(good_adds, soft.get("add", {}).get(stat, []))
	pct += _fade(good_pct, soft.get("pct", []) if stat in soft.get("pct_stats", []) else [])
	if set_v != null:
		v = set_v
	v += adds
	v *= maxf(1.0 + pct / 100.0, 0.10)
	if clamp_lo != null:
		v = maxf(v, clamp_lo)
	if clamp_hi != null:
		v = minf(v, clamp_hi)
	return v

## Good changes of one stat fade as they pile up: in full up to the first step, half up to the second, a quarter and less beyond
## (docs/BUILD_NOTES.md "Balance"). Without it five parts take the recoil or the spread off any gun.
static func _fade(x: float, steps: Array) -> float:
	if steps.size() < 2:
		return x
	var a := absf(x)
	var rest := maxf(a - steps[1], 0.0)
	return signf(x) * (minf(a, steps[0]) + 0.5 * clampf(a - steps[0], 0.0, steps[1] - steps[0]) + steps[0] * (1.0 - exp(-0.25 * rest / steps[0])))

static func _limit(stat: String, v: float) -> float:
	var def: Dictionary = PartDB.stats_def.get(stat, {})
	if def.is_empty():
		return v
	return clampf(v, float(def["min"]), float(def["max"]))

const DEAD := ["empty", "no_barrel", "refused"]                            # unit states that cannot fire
const SUMMED := ["damage", "recoil_v", "recoil_h", "magazine_size"]      # added up over the units of a gun

## Everything a seated part changes: its own modifiers and those of the setting it is in.
static func mods_of(node: Dictionary) -> Array:
	var out: Array = PartDB.get_part(node["id"]).get("modifiers", [])
	var set_mods: Array = Build.setting_of(node).get("modifiers", [])
	return out if set_mods.is_empty() else out + set_mods

const HELD := ["handling", "steadiness"]          # worked out for the whole gun, not for each barrel

## Parts of one house help each other (handoff feature 15, rule 16): {"count": {house: n}, "modifiers": [...], "variety": bool,
## "tiers": [[house, index], ...]}.
static func makers_of(build: Build, off: Dictionary) -> Dictionary:
	var count := {}
	for n in build.all_nodes():
		var h: String = PartDB.get_part(n["id"]).get("maker", "")
		if h != "" and not off.has(n["uid"]):
			count[h] = count.get(h, 0) + 1
	var mods := []
	var tiers := []                        # [house, which tier] for each one reached
	for h in count:
		for i in PartDB.makers[h]["tiers"].size():
			var t: Dictionary = PartDB.makers[h]["tiers"][i]
			if count[h] >= int(t["count"]):
				mods.append_array(t["modifiers"])
				tiers.append([h, i])
	var all: bool = count.size() >= int(PartDB.variety["makers"])
	if all:
		mods.append_array(PartDB.variety["modifiers"])
		tiers.append(["variety", 0])
	return {"count": count, "modifiers": mods, "variety": all, "tiers": tiers}

## Full computation. Returns {build:{stat:value}, units:[{id, caliber, stats, state}], conditional: n, idle: n, active: [...]}.
## `now` is how things stand at the range (see Moment): modifiers with a `state` count while it holds, and `active` lists them.
## `build` holds "_dormant": true when no unit can fire. Refused parts keep their weight and count for nothing else.
static func compute(build: Build, now := {}) -> Dictionary:
	var mine := build.hold()                   # reading only: the parts stay where they are meanwhile
	var out: Dictionary = build.once("stats", _compute.bind(build, now)) if now.is_empty() else _compute(build, now)
	if mine:
		build.let_go()
	return out

static func _compute(build: Build, now: Dictionary) -> Dictionary:
	PartDB.ensure_loaded()
	var out := {"build": {}, "units": [], "conditional": 0, "idle": 0, "active": []}
	if build.root.is_empty() or PartDB.get_part(build.root["id"]).is_empty():
		return out
	var rrec := PartDB.get_part(build.root["id"])
	var base: Dictionary = rrec.get("base_stats", {}).duplicate()
	var tags := build.tags_without({})
	var pm := Validator._parent_map(build)
	var off := Validator.not_counted(build)
	var units := build.fire_units()
	now = Moment.always(build).merged(now, true)
	# parts every unit shares: everything outside the fire-unit slots, extenders and frames included
	var unit_uids := {}
	for u in units:
		unit_uids[u["node"]["uid"]] = true
		for f in u["frames"]:
			unit_uids[f["uid"]] = true
	_drop_idle_devices(build, off)
	var shared: Array = []
	_collect(build.root, shared, unit_uids)
	var live_units := 0
	var chains := []
	for u in units:
		var ch := Validator.unit_chain(build, u["node"])
		if Validator.unit_refused(u, off):
			ch["state"] = "refused"
			ch["usable"] = []
		chains.append(ch)
		if not ch["state"] in DEAD:
			live_units += 1
	var loaded := {}                                      # uid -> families of the rounds in its fire unit; 0: of the whole gun
	for i in units.size():
		var cal := Validator.active_caliber(build, units[i]["node"])
		var fam: String = PartDB.calibers.get(cal, {}).get("caliber_family", "")
		if fam != "":
			var inside: Array = []
			_collect(units[i]["node"], inside)
			for x in inside:
				loaded[x["uid"]] = {"fam:" + fam: true}
			loaded[0] = loaded.get(0, {}).merged({"fam:" + fam: true})
	var applies := {}                                  # uid -> modifiers that hold on this gun
	for n in build.all_nodes():
		var list := []
		if not off.has(n["uid"]):
			var rec := PartDB.get_part(n["id"])
			var kind := "extender" if rec.get("kind", "") == "extender" and not String(rec["id"]).begins_with("ext_bundle") else "part"
			if rec.get("category", "") in ["optic", "reticle"] and not String(rec["fits"]["standard"]).begins_with("iron_"):
				kind = "glass:" + rec["category"]
			for m in mods_of(n):
				var live := true
				if m.has("state"):
					out["conditional"] += 1
					live = Moment.holds(m["state"], Moment.for_part(now, n) if Moment.counts_use(m) else now)
				if not live:
					continue
				if m.has("when") and not _when_ok(m, _with_ammo(Validator.tags_in_scope(build, pm, n, m["when"].get("scope", "build") if m["when"] is Dictionary else "build", tags), m["when"], loaded.get(n["uid"], loaded.get(0, {})))):
					out["idle"] += 1
				else:
					list.append({"m": m, "kind": kind})
					if m.has("state"):
						out["active"].append({"id": n["id"], "m": m})
		applies[n["uid"]] = list
	out["makers"] = makers_of(build, off)
	var house_mods: Array = out["makers"]["modifiers"].map(func(m): return {"m": m, "kind": "part"})
	var any_unit := false
	var hand_ammo: Array = []
	for i in units.size():
		var u: Dictionary = units[i]
		var ch: Dictionary = chains[i]
		var nodes: Array = shared + u["frames"]
		var shared_n := nodes.size()
		_collect(u["node"], nodes)
		var cal_id: String = Validator.active_caliber(build, u["node"])
		if cal_id == "" and not ch["barrel"].is_empty():
			cal_id = ch["barrel"][0]
		var ub := base.duplicate()
		var cal: Dictionary = PartDB.calibers.get(cal_id, {})
		var fb: Dictionary = PartDB.stats_def["_family_base"].get(cal.get("caliber_family", ""), {})
		ub["damage"] = fb.get("damage", 30)
		ub["velocity"] = fb.get("velocity", 780)
		ub["penetration"] = cal.get("ballistic", {}).get("pen", 20)
		ub["magazine_size"] = 0
		var by_stat := {}
		for k in nodes.size():
			for e in applies[nodes[k]["uid"]]:
				var st: String = e["m"]["stat"]
				if k < shared_n and st in SUMMED and live_units > 1:
					e = {"m": e["m"], "kind": e["kind"], "share": live_units}
				if not by_stat.has(st):
					by_stat[st] = []
				by_stat[st].append(e)
		for e in house_mods:                           # what matching makers bring, once for the gun
			var hs: String = e["m"]["stat"]
			if hs in HELD:
				continue
			if not by_stat.has(hs):
				by_stat[hs] = []
			by_stat[hs].append({"m": e["m"], "kind": e["kind"], "share": live_units} if hs in SUMMED and live_units > 1 else e)
		var us := {}
		for stat in ub:
			us[stat] = ub[stat]
		for stat in by_stat:
			us[stat] = fold(float(us.get(stat, 0.0)), by_stat[stat], stat)
		# ammo pass (rule 8.4): the round and its load fold on top of the finished gun
		var ammo := {}
		for src in [cal, PartDB.loads.get(Validator.active_load(build, u["node"]), {})]:
			for m in src.get("modifiers", []):
				if m.has("when") or m.has("state") and not Moment.holds(m["state"], now):
					continue
				if m["stat"] == "handling":        # felt once, however many barrels fire it
					if not ch["state"] in DEAD:
						hand_ammo.append({"m": m, "kind": "part", "share": live_units})
					continue
				if not ammo.has(m["stat"]):
					ammo[m["stat"]] = []
				ammo[m["stat"]].append({"m": m, "kind": "part"})
		for stat in ammo:
			us[stat] = fold(float(us.get(stat, 0.0)), ammo[stat], stat)
		# penalties pass: extra units and complexity
		var over_units := maxi(0, units.size() - Validator.unit_limit(build))
		var cpx := total(build, "complexity")
		var budget: float = float(rrec.get("complexity_budget", 100))
		us["reliability"] = float(us.get("reliability", 78)) - 10.0 * over_units - 0.5 * maxf(0.0, cpx - budget)
		var fed: bool = u["node"]["children"].has("feed") and _holds_rounds(u["node"]["children"]["feed"], off)
		for stat in us:
			us[stat] = _limit(stat, float(us[stat]))
		us["magazine_size"] = maxf(1.0, floorf(float(us["magazine_size"]) + 0.5)) if fed else 0.0
		if ch["state"] in DEAD:
			us["_dormant"] = true
		out["units"].append({"id": u["id"], "path": u["path"], "caliber": cal_id, "load": Validator.active_load(build, u["node"]), "stats": us, "state": ch["state"], "usable": ch["usable"]})
		any_unit = true
	# build level
	var b := {}
	var weight := total(build, "weight")
	b["weight"] = weight
	b["price"] = total(build, "price")
	b["complexity"] = total(build, "complexity")
	var hand_mods: Array = []
	var stb_mods: Array = []
	for n in build.all_nodes():
		for e in applies[n["uid"]]:
			if e["m"]["stat"] == "handling":
				hand_mods.append(e)
			elif e["m"]["stat"] == "steadiness":
				stb_mods.append(e)
	hand_mods.append_array(hand_ammo)
	hand_mods.append_array(house_mods.filter(func(e): return e["m"]["stat"] == "handling"))
	stb_mods.append_array(house_mods.filter(func(e): return e["m"]["stat"] == "steadiness"))
	var wref: float = float(rrec.get("weight_ref", 3.0))
	var hnd := fold(float(base.get("handling", 70)), hand_mods, "handling") - 5.0 * maxf(0.0, weight - wref)
	hnd *= 1.0 - 0.10 * maxi(0, units.size() - Validator.unit_limit(build))
	b["handling"] = hnd
	b["steadiness"] = fold(float(base.get("steadiness", 50)), stb_mods, "steadiness")
	if any_unit:
		var us: Array = out["units"].map(func(u): return u["stats"])
		var live: Array = us.filter(func(s): return not s.has("_dormant"))
		if live.is_empty():
			live = us
			b["_dormant"] = true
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
	else:
		b["_dormant"] = true
	for stat in b:
		if stat != "_dormant" and stat != "magazine_size":
			b[stat] = _limit(stat, float(b[stat]))
	out["build"] = b
	return out

## An adapter or coupler is no magazine: somewhere on the feed there has to be a part that says how many rounds it holds.
static func _holds_rounds(node: Dictionary, off: Dictionary) -> bool:
	if off.has(node["uid"]):
		return false
	if PartDB.get_part(node["id"]).get("modifiers", []).any(func(m): return m["stat"] == "magazine_size" and m["op"] == "set"):
		return true
	return node["children"].values().any(func(c): return _holds_rounds(c, off))

## A shuttle holds two muzzle devices and uses one: the spare counts for its weight only.
static func _drop_idle_devices(build: Build, off: Dictionary) -> void:
	for n in build.all_nodes():
		var s := Build.setting_of(n)
		if not s.has("active_slot"):
			continue
		for k in n["children"]:
			if k != s["active_slot"]:
				var idle := []
				_collect(n["children"][k], idle)
				for x in idle:
					off[x["uid"]] = true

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
		if s == "_dormant" or before.has("_dormant") or after.has("_dormant") and not s in ["weight", "price", "complexity", "handling", "steadiness"]:
			continue
		var d: float = float(after[s]) - float(before.get(s, 0.0))
		if absf(d) > 0.0001:
			out[s] = d
	return out
