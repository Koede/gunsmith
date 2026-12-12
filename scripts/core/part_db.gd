class_name PartDB
extends RefCounted
## Loads part records (JSON) and builds 3D models for them. Records are data; models are produced by
## builder scripts named in each record's `asset.builder`. A glTF path can replace a builder later.

const PART_FILES_DIR := "res://data/parts"

const BUILDERS := {
	"receiver": preload("res://scripts/parts/receiver.gd"),
	"barrel": preload("res://scripts/parts/barrel.gd"),
	"handguard": preload("res://scripts/parts/handguard.gd"),
	"stock": preload("res://scripts/parts/stock.gd"),
	"grip": preload("res://scripts/parts/grip.gd"),
	"magazine": preload("res://scripts/parts/magazine.gd"),
	"optic": preload("res://scripts/parts/optic.gd"),
	"muzzle": preload("res://scripts/parts/muzzle.gd"),
	"accessory": preload("res://scripts/parts/accessory.gd"),
	"internals": preload("res://scripts/parts/internals.gd"),
}

## LOD table: quality factor and the camera distance at which the level starts (metres).
const LODS := [
	{"q": 1.0, "begin": 0.0, "end": 2.2},
	{"q": 0.45, "begin": 2.2, "end": 7.0},
	{"q": 0.2, "begin": 7.0, "end": 0.0},
]

static var parts := {}            # id -> record
static var by_slot := {}          # slot type -> [ids]
static var _loaded := false
static var _model_cache := {}     # id -> {anchors, meta, tris}

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var dir := DirAccess.open(PART_FILES_DIR)
	if dir == null:
		push_error("PartDB: cannot open " + PART_FILES_DIR)
		return
	var files := dir.get_files()
	files.sort()
	for fn in files:
		if not fn.ends_with(".json"):
			continue
		var f := FileAccess.open(PART_FILES_DIR + "/" + fn, FileAccess.READ)
		var data = JSON.parse_string(f.get_as_text())
		if not (data is Array):
			push_error("PartDB: bad file " + fn)
			continue
		for rec in data:
			if parts.has(rec["id"]):
				push_error("PartDB: duplicate id " + rec["id"])
			parts[rec["id"]] = rec
			var slot: String = rec["fits"]["slot"]
			if not by_slot.has(slot):
				by_slot[slot] = []
			by_slot[slot].append(rec["id"])

static func get_part(id: String) -> Dictionary:
	ensure_loaded()
	return parts.get(id, {})

static func candidates(slot_type: String) -> Array:
	ensure_loaded()
	return by_slot.get(slot_type, [])

static func _run_builder(rec: Dictionary, q: float) -> ModelBuilder:
	var b := ModelBuilder.new(q)
	var asset: Dictionary = rec["asset"]
	var script = BUILDERS.get(asset["builder"])
	if script == null:
		push_error("PartDB: no builder " + str(asset["builder"]))
		return b
	script.build(asset.get("variant", ""), b, asset.get("params", {}))
	return b

## Builds the visual node for a part with LODs, plus anchor Node3Ds named after its slots (":" becomes "_").
static func make_node(id: String, finish_id: String) -> Node3D:
	ensure_loaded()
	var rec: Dictionary = parts[id]
	var root := Node3D.new()
	root.name = id
	root.set_meta("part_id", id)
	var anchors := {}
	var tris := 0
	for i in LODS.size():
		var lod: Dictionary = LODS[i]
		var b := _run_builder(rec, lod["q"])
		if i == 0:
			anchors = b.anchors
			root.set_meta("model_meta", b.meta)
		tris += b.triangle_count() if i == 0 else 0
		var node := b.build_node("lod%d" % i, finish_id, lod["begin"], lod["end"], "lod%d" % i)
		# merge LOD node children into the part root (moving groups share a node by name)
		_merge_lod(root, node)
	root.set_meta("tris", tris)
	for aname in anchors:
		var a := Node3D.new()
		a.name = String(aname).replace(":", "_")
		a.transform = anchors[aname]
		a.set_meta("anchor_id", aname)
		root.add_child(a)
	return root

static func _merge_lod(root: Node3D, lod_node: Node3D) -> void:
	for c in lod_node.get_children():
		lod_node.remove_child(c)
		var existing := root.get_node_or_null(NodePath(c.name))
		if c is MeshInstance3D or existing == null:
			root.add_child(c)
		else:
			# a moving group seen at another LOD: move its meshes into the first group node
			for m in c.get_children():
				c.remove_child(m)
				existing.add_child(m)
			c.free()
	lod_node.free()

static func anchor_transform(part_node: Node3D, anchor_id: String) -> Transform3D:
	var n := part_node.get_node_or_null(NodePath(anchor_id.replace(":", "_")))
	return n.transform if n else Transform3D.IDENTITY
