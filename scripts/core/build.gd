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
var _known := {}                        # between hold() and let_go() nothing on the gun changes: what was worked out once

## True for the call that starts it; that one has to let go. A forgotten one ends with the frame.
func hold() -> bool:
	if not _known.is_empty() and _known["frame"] == Engine.get_process_frames():
		return false
	_known = {"frame": Engine.get_process_frames()}
	return true

func let_go() -> void:
	_known = {}

func once(key: String, make: Callable):
	if _known.is_empty() or _known["frame"] != Engine.get_process_frames():
		return make.call()
	if not _known.has(key):
		_known[key] = make.call()
	return _known[key]

## Optional fields of a node besides its part: `setting` (which mode a switchable part is in) and, on a fire unit,
## `caliber` and `load` (what is fed to it) and `state` (rounds, heat, dirt and stoppages, kept by GunCycle).
const EXTRA := ["setting", "caliber", "load", "state"]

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
	_seat_missing_defaults(node)
	if old != null:
		node["finish"] = old["finish"]
		var was := PartDB.get_part(old["id"])
		var now := PartDB.get_part(part_id)
		if (PartDB.is_unit(was) or PartDB.is_frame(was)) and (PartDB.is_frame(now) or PartDB.is_unit(now)):
			_move_units(old, node)
		else:
			_reseat(old, node)
			_wrap(old, node)
	_feed_units(node)
	if PartDB.get_part(part_id).get("category", "") == "magazine":        # a new magazine comes full; the gun cuts the number to size
		for u in fire_units():
			var up: Array = []
			walk(func(n, _p): up.append(n["uid"]), u["node"])
			if node["uid"] in up and u["node"].has("state"):
				u["node"]["state"]["mag"] = 1e6
				u["node"]["state"]["chamber"] = 1
				u["node"]["state"].erase("other")
	return node

## An adapter, coupler or mount goes in between: the part it is fitted over moves into the adapter's own slot when that takes it.
func _wrap(old: Dictionary, node: Dictionary) -> void:
	var was := PartDB.get_part(old["id"])
	for o in was.get("offers", []):
		if o["type"] == was.get("fits", {}).get("type", ""):
			return                                 # it was an adapter itself: one replaces the other
	for s in slots_of_node(node):
		if s["offer"]["type"] == was.get("fits", {}).get("type", "") and not node["children"].has(s["key"]) and _fits(was, s["offer"]):
			if Validator.can_install(self, node, s, old["id"], true)["ok"]:
				node["children"][s["key"]] = old
				# what the adapter had taken over from it goes back to it, and nothing stays seated twice
				for k in old["children"]:
					for k2 in node["children"].keys():
						if k2 != s["key"] and node["children"][k2]["uid"] == old["children"][k]["uid"]:
							node["children"].erase(k2)
					stash = stash.filter(func(e): return e["node"]["uid"] != old["children"][k]["uid"])
			return

## Fire units move between a plain bundle and a multi-barrel frame. Each barrel goes to a slot reserved for its ammunition.
## A frame loads at its own breeches: the gun's magazine waits on the shelf and comes back when the frame goes.
func _move_units(old: Dictionary, node: Dictionary) -> void:
	var from: Array = [old] if PartDB.is_unit(PartDB.get_part(old["id"])) else old["children"].values()
	var frame_feed: String = PartDB.get_part(old["id"]).get("unit_feed", "")
	var to_frame := PartDB.is_frame(PartDB.get_part(node["id"]))
	var free: Array = node["children"].keys() if to_frame else [""]
	for u in from:
		var feed = u["children"].get("feed")
		if feed != null and (to_frame or feed["id"] == frame_feed):
			u["children"].erase("feed")
			if feed["id"] != frame_feed:
				stash.append({"node": feed, "reason": "frame"})
		if free.is_empty():
			if not u["children"].is_empty():
				stash.append({"node": u, "reason": "orphaned"})
			continue
		var pick = free[0]
		if to_frame and u["children"].has("barrel"):
			var cals := PartDB.accepted_calibers(PartDB.get_part(u["children"]["barrel"]["id"]))
			for k in free:
				if _slot_families(node["id"], k).any(func(f): return cals.any(func(c): return c in PartDB.families.get(f, []))):
					pick = k
					break
		free.erase(pick)
		_reseat(u, node["children"][pick] if to_frame else node)
	if not to_frame and not node["children"].has("feed"):
		for i in range(stash.size() - 1, -1, -1):
			var e: Dictionary = stash[i]
			if e["reason"] == "frame" and _fits(PartDB.get_part(e["node"]["id"]), slot_for(node, "feed").get("offer", {"type": "", "standard": ""})):
				node["children"]["feed"] = e["node"]
				stash.remove_at(i)
				break

static func _slot_families(part_id: String, slot_id: String) -> Array:
	for o in PartDB.get_part(part_id).get("offers", []):
		if o["id"] == slot_id:
			return o.get("families", [])
	return []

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
	for k in ["caliber", "load"]:                  # the round chosen for a fire unit stays chosen
		if old.has(k):
			node[k] = old[k]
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
		var path := path_of(parent["uid"]) + [key]
		parent["children"].erase(key)
		stash.append({"node": old, "reason": "removed", "path": path})

## Where a seated part sits.
func path_of(uid: int) -> Array:
	var found := []
	walk(func(n, p): if n["uid"] == uid: found.append(p))
	return found[0] if not found.is_empty() else []

func walk(fn: Callable, node: Dictionary = {}, path: Array = []) -> void:
	var n := root if node.is_empty() else node
	fn.call(n, path)
	var keys: Array = n["children"].keys()
	keys.sort()
	for k in keys:
		walk(fn, n["children"][k], path + [k])

func all_nodes() -> Array:
	return once("nodes", _all_nodes)

func _all_nodes() -> Array:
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

## The shelf holds the last things that came off; the oldest leave it when it is full.
const SHELF := 40

func trim_shelf() -> void:
	if stash.size() > SHELF:
		stash = stash.slice(-SHELF)

## Tags of every seated part except the subtree rooted at `skip` (feature 02 rule 6, scope build).
func tags_without(skip: Dictionary = {}) -> Dictionary:
	return once("tags%d" % skip.get("uid", -1), _tags_without.bind(skip)).duplicate()

func _tags_without(skip: Dictionary) -> Dictionary:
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
	return once("units", _fire_units)

func _fire_units() -> Array:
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
			var fams := _slot_families(node["id"], k)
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
		if PartDB.is_unit(PartDB.get_part(unit["id"])):
			# a rifle's bundle takes boxes, a revolver's a cylinder: use the new receiver's own and keep the barrel. The same
			# bundle is seated afresh too, because the new receiver may have another magazine well
			var fresh := make_node(want, unit["finish"])
			_reseat(unit, fresh)
			if unit.has("state"):                 # the barrel stays as hot and dirty as it was
				fresh["state"] = unit["state"]
				if rec.get("tags", []).any(func(t): return t in ["layout:revolver", "layout:break_action"]):
					for k in ["stop", "causes"]:       # a cylinder cannot have a rifle's stoppage
						fresh["state"].erase(k)
			node["children"][slot_id] = fresh
	return node

## Where a shelved part would go: back where it was, or else the first empty slot that takes it. [its new parent, the slot, the path] or [].
func place_for(i: int) -> Array:
	var rec := PartDB.get_part(stash[i]["node"]["id"])
	var found := []                        # a lambda keeps no locals, but it can fill an array
	var home: Array = stash[i].get("path", [])
	walk(func(n, path):
		for s in slots_of_node(n):
			var here: Array = path + [s["key"]]
			if n["children"].has(s["key"]) or not found.is_empty() and here != home:
				continue
			if _fits(rec, s["offer"]) and Validator.can_install(self, n, s, rec["id"], true)["ok"]:
				if here == home:
					found.clear()
				if found.is_empty():
					found.append([n, s["key"], here]))
	return found[0] if not found.is_empty() else []

## Put a shelved part back, with everything on it. Returns its path, or [] when no slot takes it.
func put_back(i: int) -> Array:
	var at := place_for(i)
	if at.is_empty():
		return []
	at[0]["children"][at[1]] = stash[i]["node"]
	stash.remove_at(i)
	return at[2]

## What the last swap or removal shelved, newest last; `take_stash` hands one entry back out.
func take_stash(i: int) -> Dictionary:
	var e: Dictionary = stash[i]
	stash.remove_at(i)
	return e["node"]
