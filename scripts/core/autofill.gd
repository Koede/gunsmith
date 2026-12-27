class_name Autofill
extends RefCounted
## Fills a build with the first parts that validate: every required slot plus a few common optional ones.
## Candidate order: no caliber warning, lowest rarity, parts with a detailed model, lowest price, then name. Used by presets and the "Quick build" button.

const COMMON := ["handguard", "stock", "grip", "rail_top", "sight_front", "sight_rear", "muzzle", "selector", "charging_handle", "bolt_release"]

static func pick(build: Build, parent: Dictionary, slot: Dictionary) -> String:
	var offer: Dictionary = slot["offer"]
	var best := ""
	var best_key := []
	for pid in PartDB.candidates(offer["type"], offer["standard"], offer.get("also_accepts", [])):
		var r := Validator.can_install(build, parent, slot, pid)
		if not r["ok"]:
			continue
		var rec := PartDB.get_part(pid)
		if rec.get("kind", "") == "extender" and offer["type"] != "fire_unit":
			continue
		var key := [r["warnings"].size(), int(rec.get("rarity", 0)), 0 if PartDB.has_model(pid) else 1, float(rec.get("price", 0)), rec["name"]]
		if best == "" or _less(key, best_key):
			best = pid
			best_key = key
	return best

static func _less(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] != b[i]:
			return a[i] < b[i]
	return false

static func fill(build: Build, optional_ids: Array = COMMON, depth := 0) -> void:
	if depth > 6:
		return
	_fill_node(build, build.root, optional_ids, 0)

static func _fill_node(build: Build, node: Dictionary, optional_ids: Array, depth: int) -> void:
	if depth > 7:
		return
	for slot in build.slots_of_node(node):
		if slot["pos"] != 1:
			continue
		var want: bool = slot["offer"].get("rule", "optional") == "required" or (slot["id"] in optional_ids)
		if want and not node["children"].has(slot["key"]):
			var pid := pick(build, node, slot)
			if pid != "":
				build.install(node, slot["key"], pid)
		if node["children"].has(slot["key"]):
			_fill_node(build, node["children"][slot["key"]], optional_ids, depth + 1)
