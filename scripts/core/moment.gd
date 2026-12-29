class_name Moment
extends RefCounted
## Is a live condition true right now? Parts carry modifiers with `state`, such as {"braced": true} or {"shot_in_string": {"gte": 4}}
## (handoff decision D-231). `now` says how things stand: one value for each key, or a list when several hold at once (night is
## also dim). A key that `now` does not have is never true, so nothing of this counts on the bench.

static func holds(state, now: Dictionary) -> bool:
	if not state is Dictionary or now.is_empty():
		return false
	for k in state:
		if not now.has(k):
			return false
		var have = now[k]
		var want = state[k]
		if want is Dictionary:
			for op in want:
				if not _compare(have, op, want[op]):
					return false
		elif have is Array:
			if not have.any(func(h): return _same(h, want)):
				return false
		elif not _same(have, want):
			return false
	return true

static func _same(a, b) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return is_equal_approx(float(a), float(b))
	return typeof(a) == typeof(b) and a == b

static func _compare(have, op: String, x) -> bool:
	if op == "ne":
		return not (have.any(func(h): return _same(h, x)) if have is Array else _same(have, x))
	if op == "eq":
		return _same(have, x)
	if not (have is float or have is int):
		return false
	match op:
		"gte": return float(have) >= float(x)
		"lte": return float(have) <= float(x)
		"gt": return float(have) > float(x)
		"lt": return float(have) < float(x)
	return false

## Conditions the range has no notion of yet: moving about, weather, armor and the like. A part says so on its card.
const NOT_YET := ["moving", "weather", "cover", "seated", "terrain", "backdrop", "varied_background", "smoke", "event", "battery", "action", "charged",
	"pinged", "ranged", "range_marked", "polarity_match", "zoom_changed", "turning_fast", "cam_family_match", "target", "target_size", "target_marked",
	"ladder_match", "cocked", "dual_wield", "beat_gap_s", "beat_shots", "wall_hold_s", "backup_deployed", "jammed"]

static func possible(state: Dictionary) -> bool:
	for k in state:
		if k in NOT_YET or k == "hit_class" and state[k] == "barrier" or k == "hands" and state[k] == "one" or k == "target_moving" and state[k] is String \
				or k == "range_m" and state[k] is Dictionary and float(state[k].get("lte", 100)) < 10.0:
			return false
	return true

## What is so wherever the gun is: how it is held, folded and hung with add-ons.
static func always(build: Build) -> Dictionary:
	var d := {"hands": ["two"], "fold": "open", "rail_attachments": 0, "attach_mass_kg": 0.0}
	for n in build.all_nodes():
		var rec := PartDB.get_part(n["id"])
		var cat: String = rec.get("category", "")
		if Build.setting_of(n).get("id", "") == "folded":
			d["fold"] = "folded"
		if cat == "stock":
			d["hands"].append("shouldered")
		if cat in ["optic", "optic_mount", "light", "laser", "bipod", "foregrip", "accessory", "rail_cover"]:
			d["rail_attachments"] += 1
			d["attach_mass_kg"] += float(rec.get("mass_kg", 0.0))
	return d

## Every condition on the gun, each once.
static func on_gun(build: Build) -> Array:
	var out := []
	var seen := {}
	var lists := build.all_nodes().map(func(n): return Stats.mods_of(n))
	for u in build.fire_units():
		lists.append(PartDB.loads.get(Validator.active_load(build, u["node"]), {}).get("modifiers", []))
	for mods in lists:
		for m in mods:
			if m.has("state") and not seen.has(str(m["state"])):
				seen[str(m["state"])] = true
				out.append(m["state"])
	return out
