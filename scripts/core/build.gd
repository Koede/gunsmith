class_name Build
extends RefCounted
## A build is a tree of seated parts (handoff feature 01). Node: {id, children{slot_key -> node}, finish, uid}.
## Slot keys: the slot id for capacity 1, "id#pos" for multi-capacity slots. The root is the receiver.
## Nothing is ever deleted silently: parts that lose their slot go to `stash` (with their subtrees).

var root: Dictionary = {}
var default_finish := "black_oxide"
var stash: Array = []                   # [{node, reason}]
var dormant := {}                       # path text -> true (kept flagged parts)
static var _uid := 0

static func make_node(part_id: String, finish: String = "") -> Dictionary:
	_uid += 1
	return {"id": part_id, "children": {}, "finish": finish, "uid": _uid}

## A fresh build on a receiver with its defaults seated (feature 01 rule 23).
static func for_receiver(receiver_id: String) -> Build:
	var b := Build.new()
	b.root = make_node(receiver_id)
	b._seat_defaults(b.root)
	return b

func _seat_defaults(node: Dictionary) -> void:
	var rec := PartDB.get_part(node["id"])
	for slot_id in rec.get("defaults", {}):
		if PartDB.get_part(rec["defaults"][slot_id]).is_empty():
			continue
		var c := make_node(rec["defaults"][slot_id])
		node["children"][slot_id] = c

## Slots a seated part offers right now (offer conditions evaluated against the whole build's tags).
func slots_of_node(node: Dictionary) -> Array:
	var out: Array = []
	var tags: Dictionary = {}
	var have_tags := false
	for s in PartDB.slots_of(node["id"]):
		var cond = s["offer"].get("condition")
		if cond != null:
			if not have_tags:
				tags = tags_without({})
				have_tags = true
			var ok := true
			for t in cond.get("requires", []):
				if not tags.has(t):
					ok = false
			if not ok:
				continue
		out.append(s)
	return out

func slot_for(node: Dictionary, key: String) -> Dictionary:
	for s in slots_of_node(node):
		if s["key"] == key:
			return s
	return {}

## Install `part_id` at `key` of `parent`. Children of the part being replaced move to the new part when a slot of the
## same id (or the same role) fits them; the rest go to the stash. Returns the new node.
func install(parent: Dictionary, key: String, part_id: String) -> Dictionary:
	var node := make_node(part_id)
	var old = parent["children"].get(key)
	if old != null:
		node["finish"] = old["finish"]
		_reseat(old, node)
	parent["children"][key] = node
	return node

func _reseat(old: Dictionary, node: Dictionary) -> void:
	var new_slots := PartDB.slots_of(node["id"])
	var taken := {}
	for k in old["children"]:
		var child: Dictionary = old["children"][k]
		var target := ""
		var crec := PartDB.get_part(child["id"])
		for s in new_slots:
			if s["key"] == k and not taken.has(s["key"]) and _fits(crec, s["offer"]):
				target = s["key"]
				break
		if target == "":
			var old_role := ""
			for s in PartDB.slots_of(old["id"]):
				if s["key"] == k:
					old_role = s["offer"].get("role", "")
			for s in new_slots:
				if not taken.has(s["key"]) and s["offer"].get("role", "") == old_role and old_role != "" and _fits(crec, s["offer"]):
					target = s["key"]
					break
		if target == "":
			stash.append({"node": child, "reason": "orphaned"})
		else:
			taken[target] = true
			node["children"][target] = child

static func _fits(crec: Dictionary, offer: Dictionary) -> bool:
	var f: Dictionary = crec.get("fits", {})
	if f.is_empty() or f["type"] != offer["type"]:
		return false
	var stds: Array = [f["standard"]]
	stds.append_array(f.get("also_fits", []))
	var accepted: Array = [offer["standard"]]
	accepted.append_array(offer.get("also_accepts", []))
	for s in stds:
		if s in accepted:
			return true
	return false

func remove(parent: Dictionary, key: String) -> void:
	var old = parent["children"].get(key)
	if old != null:
		parent["children"].erase(key)
		stash.append({"node": old, "reason": "removed"})

func walk(fn: Callable, node: Dictionary = {}, path: Array = []) -> void:
	var n := root if node.is_empty() else node
	fn.call(n, path)
	var keys: Array = n["children"].keys()
	keys.sort()
	for k in keys:
		walk(fn, n["children"][k], path + [k])

func all_nodes() -> Array:
	var out := []
	walk(func(n, _p): out.append(n))
	return out

func node_at(path: Array) -> Dictionary:
	var n := root
	for k in path:
		if not n["children"].has(k):
			return {}
		n = n["children"][k]
	return n

## Tags of every seated part except the subtree rooted at `skip` (feature 02 rule 6, scope build).
func tags_without(skip: Dictionary = {}) -> Dictionary:
	var tags := {}
	var skip_ids := {}
	if not skip.is_empty():
		_collect(skip, skip_ids)
	for n in all_nodes():
		if skip_ids.has(n["uid"]):
			continue
		for t in PartDB.tags_of(n["id"]):
			tags[t] = true
	return tags

func _collect(n: Dictionary, into: Dictionary) -> void:
	into[n["uid"]] = true
	for c in n["children"].values():
		_collect(c, into)

func total_weight() -> float:
	var w := 0.0
	for n in all_nodes():
		w += float(PartDB.get_part(n["id"]).get("mass_kg", 0.0))
	return w

func to_dict(node: Dictionary = {}) -> Dictionary:
	var n := root if node.is_empty() else node
	var kids := {}
	for k in n["children"]:
		kids[k] = to_dict(n["children"][k])
	return {"id": n["id"], "finish": n["finish"], "children": kids}

func from_dict(d: Dictionary) -> Dictionary:
	PartDB.ensure_loaded()
	var n := make_node(PartDB.renames.get(d["id"], d["id"]), d.get("finish", ""))
	for k in d.get("children", {}):
		n["children"][k] = from_dict(d["children"][k])
	return n

## Fire units: the seated nodes under receiver slots of type fire_unit (feature 04). Returns [{id, key, node}].
func fire_units() -> Array:
	var out := []
	var keys: Array = root["children"].keys()
	keys.sort()
	for k in keys:
		var c: Dictionary = root["children"][k]
		var f: Dictionary = PartDB.get_part(c["id"]).get("fits", {})
		if f.get("type", "") == "fire_unit":
			out.append({"id": k, "key": k, "node": c})
	return out

## Swap the receiver (feature 01 rule 11). Children that still fit stay on, the rest go to the stash, and defaults seat in
## any empty slot they belong to. Returns the new root.
func swap_receiver(part_id: String) -> Dictionary:
	var old := root
	var node := make_node(part_id, old.get("finish", ""))
	_reseat(old, node)
	root = node
	var rec := PartDB.get_part(part_id)
	for slot_id in rec.get("defaults", {}):
		if not node["children"].has(slot_id) and not PartDB.get_part(rec["defaults"][slot_id]).is_empty():
			node["children"][slot_id] = make_node(rec["defaults"][slot_id])
	return node
