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

## Optional fields of a node besides its part: `setting` (which mode a switchable part is in) and, on a fire unit,
## `caliber` and `load` (what is fed to it).
const EXTRA := ["setting", "caliber", "load"]

## The active setting of a switchable part, or {} for a plain one.
static func setting_of(node: Dictionary) -> Dictionary:
	var first := {}
	for s in PartDB.get_part(node["id"]).get("settings", []):
		if s["id"] == node.get("setting", ""):
			return s
		if s.get("default", false):
			first = s
	return first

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
		_seat_defaults(c)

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
		if s["offer"]["type"] == "magazine_well" and PartDB.is_unit(PartDB.get_part(node["id"])):
			var wells: Array = PartDB.get_part(root["id"]).get("wells", [])
			if not wells.is_empty():              # the unit bundle is generic: the receiver decides which magazines go in
				s = s.duplicate()
				s["offer"] = s["offer"].duplicate()
				s["offer"]["standard"] = wells[0]
				s["offer"]["also_accepts"] = wells.slice(1)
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
	parent["children"][key] = node
	if old != null:
		node["finish"] = old["finish"]
		var was := PartDB.get_part(old["id"])
		var now := PartDB.get_part(part_id)
		_seat_missing_defaults(node)
		if PartDB.is_unit(was) and PartDB.is_frame(now):          # the barrel moves into the frame's first unit
			var feed = old["children"].get("feed")                 # the frame loads at its own breeches
			old["children"].erase("feed")
			if feed != null:
				stash.append({"node": feed, "reason": "orphaned"})
			_reseat(old, node["children"][node["children"].keys()[0]])
			_feed_units(node)
			return node
		if PartDB.is_frame(was) and PartDB.is_unit(now) and not old["children"].is_empty():
			var first: String = old["children"].keys()[0]
			for k in old["children"]:
				if k != first:
					stash.append({"node": old["children"][k], "reason": "orphaned"})
			old = old["children"][first]
		_reseat(old, node)
	else:
		_seat_missing_defaults(node)
	_feed_units(node)
	return node

## A multi-barrel frame comes with the feed its units use.
func _feed_units(frame: Dictionary) -> void:
	var feed: String = PartDB.get_part(frame["id"]).get("unit_feed", "")
	if feed == "":
		return
	for u in frame["children"].values():
		if not u["children"].has("feed"):
			u["children"]["feed"] = make_node(feed)

func _seat_missing_defaults(node: Dictionary) -> void:
	var rec := PartDB.get_part(node["id"])
	for slot_id in rec.get("defaults", {}):
		if not node["children"].has(slot_id) and not PartDB.get_part(rec["defaults"][slot_id]).is_empty():
			node["children"][slot_id] = make_node(rec["defaults"][slot_id])

func _reseat(old: Dictionary, node: Dictionary) -> void:
	var new_slots := slots_of_node(node)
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
			if node["children"].has(target):       # a default that was seated ahead of the player's own part
				node["children"].erase(target)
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
	var roles: Array = f.get("roles", [])
	if not roles.is_empty() and not offer.get("role", "") in roles and offer.get("role", "") != "rail_lattice":
		return false
	return stds.any(func(s): return s in accepted)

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
	var d := {"id": n["id"], "finish": n["finish"], "children": kids}
	for k in EXTRA:
		if n.has(k):
			d[k] = n[k].duplicate(true) if n[k] is Dictionary else n[k]
	return d

func from_dict(d: Dictionary) -> Dictionary:
	PartDB.ensure_loaded()
	var n := make_node(PartDB.renames.get(d["id"], d["id"]), d.get("finish", ""))
	for k in EXTRA:
		if d.has(k):
			n[k] = d[k].duplicate(true) if d[k] is Dictionary else d[k]
	for k in d.get("children", {}):
		n["children"][k] = from_dict(d["children"][k])
	return n

## Fire units (feature 04): every seated bundle, on the receiver or inside a multi-barrel frame.
## Returns [{id, key, node, path, frames: nodes of the frames around it, families: what its slot is reserved for}].
func fire_units() -> Array:
	var out := []
	_units_in(root, [], [], out)
	return out

func _units_in(node: Dictionary, path: Array, frames: Array, out: Array) -> void:
	var keys: Array = node["children"].keys()
	keys.sort()
	for k in keys:
		var c: Dictionary = node["children"][k]
		var rec := PartDB.get_part(c["id"])
		if PartDB.is_unit(rec):
			var fams := []
			for o in PartDB.get_part(node["id"]).get("offers", []):
				if o["id"] == k:
					fams = o.get("families", [])
			out.append({"id": "|".join(path + [k]), "key": k, "node": c, "path": path + [k], "frames": frames, "families": fams})
		elif PartDB.is_frame(rec):
			_units_in(c, path + [k], frames + [c], out)

## Swap the receiver (feature 01 rule 11). Children that still fit stay on, the rest go to the stash, and defaults seat in
## any empty slot they belong to. Returns the new root.
func swap_receiver(part_id: String) -> Dictionary:
	var old := root
	var node := make_node(part_id, old.get("finish", ""))
	root = node                               # first, so the wells of the new receiver count while parts are re-seated
	_reseat(old, node)
	var rec := PartDB.get_part(part_id)
	for slot_id in rec.get("defaults", {}):
		var want: String = rec["defaults"][slot_id]
		if PartDB.get_part(want).is_empty():
			continue
		if not node["children"].has(slot_id):
			node["children"][slot_id] = make_node(want)
			_seat_defaults(node["children"][slot_id])
			continue
		var unit: Dictionary = node["children"][slot_id]
		if unit["id"] != want and PartDB.is_unit(PartDB.get_part(unit["id"])):
			# a rifle's bundle takes boxes, a revolver's a cylinder: use the new receiver's own and keep the barrel
			var fresh := make_node(want, unit["finish"])
			_reseat(unit, fresh)
			node["children"][slot_id] = fresh
	return node

## What the last swap or removal shelved, newest last; `take_stash` hands one entry back out.
func take_stash(i: int) -> Dictionary:
	var e: Dictionary = stash[i]
	stash.remove_at(i)
	return e["node"]
