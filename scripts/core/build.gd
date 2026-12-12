class_name Build
extends RefCounted
## A build is a tree of installed parts. Each node: {id, children{anchor_id -> node}, finish}.
## The root node is the receiver. Pure data; the Assembly node turns it into 3D.

var root: Dictionary = {}
var default_finish := "black_oxide"
static var _uid := 0

static func make_node(part_id: String, finish: String = "") -> Dictionary:
	_uid += 1
	return {"id": part_id, "children": {}, "finish": finish, "uid": _uid}

func install(parent: Dictionary, anchor_id: String, part_id: String) -> Dictionary:
	var node := make_node(part_id)
	# keep compatible children of the part being replaced
	var old = parent["children"].get(anchor_id)
	if old != null:
		var offers := _offer_map(part_id)
		for aid in old["children"]:
			if offers.has(aid):
				node["children"][aid] = old["children"][aid]
		node["finish"] = old["finish"]
	parent["children"][anchor_id] = node
	return node

func remove(parent: Dictionary, anchor_id: String) -> void:
	parent["children"].erase(anchor_id)

static func _offer_map(part_id: String) -> Dictionary:
	var out := {}
	for o in PartDB.get_part(part_id).get("offers", []):
		out[o["anchor"]] = o
	return out

func walk(fn: Callable, node: Dictionary = {}, path: Array = []) -> void:
	var n := root if node.is_empty() else node
	fn.call(n, path)
	for aid in n["children"]:
		walk(fn, n["children"][aid], path + [aid])

func all_nodes() -> Array:
	var out := []
	walk(func(n, _p): out.append(n))
	return out

func tags_without(skip: Dictionary = {}) -> Dictionary:
	var tags := {}
	var skip_ids := {}
	if not skip.is_empty():
		_collect(skip, skip_ids)
	for n in all_nodes():
		if skip_ids.has(n["uid"]):
			continue
		for t in PartDB.get_part(n["id"]).get("tags", []):
			tags[t] = true
	return tags

func _collect(n: Dictionary, into: Dictionary) -> void:
	into[n["uid"]] = true
	for c in n["children"].values():
		_collect(c, into)

func total_weight() -> float:
	var w := 0.0
	for n in all_nodes():
		w += float(PartDB.get_part(n["id"]).get("weight", 0.0))
	return w

func to_dict(node: Dictionary = {}) -> Dictionary:
	var n := root if node.is_empty() else node
	var kids := {}
	for aid in n["children"]:
		kids[aid] = to_dict(n["children"][aid])
	return {"id": n["id"], "finish": n["finish"], "children": kids}

func from_dict(d: Dictionary) -> Dictionary:
	var n := make_node(d["id"], d.get("finish", ""))
	for aid in d.get("children", {}):
		n["children"][aid] = from_dict(d["children"][aid])
	return n
