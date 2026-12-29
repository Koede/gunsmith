class_name AmmoLanes
extends RefCounted
## Guns that hold more than one kind of round at once. Two lanes (a split magazine, two belts, two tubes): the switch says
## which one feeds the barrel. Mixed chambers (a revolving shotgun): each chamber has its own load and they come up in turn.
## What is fed right now is always the fire unit's own `load`, so stats and rules need to know nothing of this. The rest is
## kept on the part that holds it: its `load` is the other lane's load, or the loads of all chambers with commas between.
## How many rounds the other lane holds (`other`) and which chamber is up (`up`) are in the unit's `state`.

static func two_lanes(id: String) -> bool:
	var rec := PartDB.get_part(id)
	return "dual_ammo" in rec.get("tags", []) and rec.get("settings", []).size() == 2

## The part with the two lanes that feed this barrel, or {}.
static func holder(build: Build, unit: Dictionary) -> Dictionary:
	var feed: Dictionary = unit["children"].get("feed", {})
	if not feed.is_empty() and two_lanes(feed["id"]):
		return feed
	return build.root if two_lanes(build.root["id"]) and _first(build, unit) else {}

static func _first(build: Build, unit: Dictionary) -> bool:
	var all := build.fire_units()
	return not all.is_empty() and all[0]["node"]["uid"] == unit["uid"]

## The barrel that the lanes of this part feed, or {}.
static func unit_of(build: Build, node: Dictionary) -> Dictionary:
	if node.is_empty() or not two_lanes(node["id"]):
		return {}
	for u in build.fire_units():
		if holder(build, u["node"]).get("uid", -1) == node["uid"]:
			return u["node"]
	return {}

## The load in the lane that does not feed. Until somebody picks one it is something else than what feeds: that is what two lanes are for.
static func other_load(build: Build, unit: Dictionary) -> String:
	var kept = holder(build, unit).get("load", "?")
	return _another(build, unit) if kept == "?" or "," in kept else kept

static func _another(build: Build, unit: Dictionary) -> String:
	var fits := Validator.loads_for(build, unit)
	var mine := Validator.active_load(build, unit)
	for l in ["load_slug", "load_tracer"]:
		if l in fits and l != mine:
			return l
	return ""

## The names of the lanes: [the one that feeds, the other].
static func names(build: Build, unit: Dictionary) -> Array:
	var h := holder(build, unit)
	var on: String = Build.setting_of(h).get("id", "")
	var all: Array = PartDB.get_part(h["id"])["settings"]
	return [all[0]["label"], all[1]["label"]] if all[0]["id"] == on else [all[1]["label"], all[0]["label"]]

static func switch_time(build: Build, unit: Dictionary) -> float:
	var h: Dictionary = PartDB.get_part(holder(build, unit)["id"]).get("handling", {})
	return float(h.get("toggle_time_s", h.get("swap_s", 0.5)))

## The other lane feeds from here on. The round in the chamber goes back to its own lane. `each` is what a lane holds.
static func swap(build: Build, unit: Dictionary, each: int) -> void:
	var h := holder(build, unit)
	var theirs := other_load(build, unit)
	h["load"] = unit.get("load", "")
	unit["load"] = theirs
	for s in PartDB.get_part(h["id"])["settings"]:
		if s["id"] != Build.setting_of(h)["id"]:
			h["setting"] = s["id"]
			break
	if unit.get("state") is Dictionary and unit["state"].has("mag"):
		cross(unit["state"], each)

static func cross(state: Dictionary, each: int) -> void:
	var mine := int(state["mag"]) + int(state["chamber"])
	var got := int(state.get("other", each))
	state["other"] = mine
	state["chamber"] = 1 if got > 0 else 0
	state["mag"] = maxi(0, got - 1)

# ---------------------------------------------------------------- a cylinder with a load of its own in each chamber

static func mixed(build: Build, unit: Dictionary) -> bool:
	return PartDB.get_part(build.root["id"]).get("ammo", {}).get("per_round_loads", false) and _first(build, unit)

## The loads of all chambers. Until somebody picks them, every second one holds something else.
static func chambers(build: Build, unit: Dictionary, n: int) -> Array:
	var kept: String = build.root.get("load", "")
	var list: Array = Array(kept.split(",")) if "," in kept else [unit.get("load", ""), _another(build, unit)]
	return range(n).map(func(i): return list[i % list.size()])

static func set_chambers(build: Build, unit: Dictionary, list: Array) -> void:
	build.root["load"] = ",".join(list) + ("," if list.size() == 1 else "")
	bring_up(build, unit, list)

## The chamber in front of the barrel says what the next shot is.
static func bring_up(_build: Build, unit: Dictionary, list: Array) -> void:
	var s = unit.get("state")
	unit["load"] = list[int(s.get("up", 0)) % list.size() if s is Dictionary else 0]
