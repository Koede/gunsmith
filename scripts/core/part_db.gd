class_name PartDB
extends RefCounted
## Content loader and indexes (handoff feature 13). Reads every part record under res://content/base/parts and the shared
## tables under res://content/base/data. The game never names a part, caliber, slot or standard in code.
## Models: a catalog part listed in data/models.json is drawn by its own function in scripts/models; a record with an `asset`
## by its builder (scripts/parts, CAD meshes in assets/cad); one listed in data/shared_models.json borrows the model of the
## detailed part it describes; everything else gets a generated placeholder (scripts/modeling/placeholder.gd).

const CONTENT := "res://content/base"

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
	{"q": 0.45, "begin": 2.2, "end": 0.0},
]

const ON_SLIDE := ["sight_rear", "optic_cut", "sight_front"]

static var parts := {}              # id -> record
static var by_fit := {}             # "type|standard" -> Array of ids (also_fits create one key each)
static var by_category := {}        # category -> Array of ids (sorted by name)
static var calibers := {}           # id -> record
static var loads := {}
static var patterns := {}
static var effects := {}
static var families := {}           # caliber family -> Array of caliber ids
static var stats_def := {}          # stat id -> definition (data/stats.json)
static var reasons := {}            # reason key -> text
static var class_rules := {}
static var uids := {}               # id -> uid
static var shared_models := {}      # catalog part id -> detailed part id whose model it borrows
static var side_mounts := {}        # handguards without side rails: where an accessory sits on their sides (tools/side_mounts.gd)
static var models := {}             # catalog part id -> script in scripts/models that draws it (data/models.json)
static var makers := {}             # id -> house (data/makers.json); a part names its house in record["maker"]
static var variety := {}            # the bonus for having every house on one gun
static var _made_by := {}
static var renames := {}            # retired part id -> current id (data/migrations.json)
static var _tags := {}              # id -> Dictionary of derived tags
static var _loaded := false
static var _model_cache := {}

static func _read_json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return null
	return JSON.parse_string(f.get_as_text())

static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_load_tables()
	var cats := DirAccess.get_directories_at(CONTENT + "/parts")
	cats.sort()
	for cat in cats:
		var files := DirAccess.get_files_at(CONTENT + "/parts/" + cat)
		files.sort()
		for fn in files:
			if not fn.ends_with(".json"):
				continue
			var data = _read_json(CONTENT + "/parts/" + cat + "/" + fn)
			if not (data is Array):
				push_error("PartDB: bad file %s/%s" % [cat, fn])
				continue
			for rec in data:
				_add(rec)
	for cat in by_category:
		by_category[cat].sort_custom(func(a, b): return parts[a]["name"] < parts[b]["name"])

static func _add(rec: Dictionary) -> void:
	var id: String = rec["id"]
	if parts.has(id):
		push_error("PartDB: duplicate id " + id)
		return
	parts[id] = rec
	if _made_by.has(id):
		rec["maker"] = _made_by[id]
	uids[id] = int(rec.get("uid", 0))
	var cat: String = rec["category"]
	if not by_category.has(cat):
		by_category[cat] = []
	by_category[cat].append(id)
	if rec.has("fits"):
		var f: Dictionary = rec["fits"]
		var stds: Array = [f["standard"]]
		stds.append_array(f.get("also_fits", []))
		for s in stds:
			var key := "%s|%s" % [f["type"], s]
			if not by_fit.has(key):
				by_fit[key] = []
			by_fit[key].append(id)

static func _load_tables() -> void:
	for rec in _read_json(CONTENT + "/data/calibers.json"):
		calibers[rec["id"]] = rec
		var fam: String = rec.get("caliber_family", "special")
		if not families.has(fam):
			families[fam] = []
		families[fam].append(rec["id"])
	for rec in _read_json(CONTENT + "/data/loads.json"):
		loads[rec["id"]] = rec
	for rec in _read_json(CONTENT + "/data/patterns.json"):
		patterns[rec["id"]] = rec
	var fx = _read_json(CONTENT + "/data/effects.json")
	for rec in fx.get("effects", []):
		effects[rec["id"]] = rec
	var sd = _read_json(CONTENT + "/data/stats.json")
	for s in sd["stats"]:
		stats_def[s["id"]] = s
	stats_def["_family_base"] = sd.get("family_base", {})
	stats_def["_soft_steps"] = sd.get("soft_steps", {})
	reasons = _read_json(CONTENT + "/data/reasons.json")
	class_rules = _read_json(CONTENT + "/data/class_rules.json")
	shared_models = _read_json(CONTENT + "/data/shared_models.json")
	models = _read_json(CONTENT + "/data/models.json")
	side_mounts = _read_json(CONTENT + "/data/side_mounts.json")
	var mk = _read_json(CONTENT + "/data/makers.json")
	for m in mk["makers"]:
		makers[m["id"]] = m
	variety = mk["variety"]
	_made_by = mk["parts"]
	for m in _read_json(CONTENT + "/data/migrations.json"):
		if m["kind"] == "rename_id":
			renames[m["old"]] = m["new"]

static func get_part(id: String) -> Dictionary:
	ensure_loaded()
	return parts.get(id, {})

## Parts whose fit matches a slot (type plus the slot standard or any of its also_accepts), sorted by name.
static func candidates(slot_type: String, standard: String = "", also: Array = []) -> Array:
	ensure_loaded()
	var out: Array = []
	var stds: Array = [standard]
	stds.append_array(also)
	var seen := {}
	for s in stds:
		for id in by_fit.get("%s|%s" % [slot_type, s], []):
			if not seen.has(id):
				seen[id] = true
				out.append(id)
	out.sort_custom(func(a, b): return parts[a]["name"] < parts[b]["name"])
	return out

## Every caliber id a part accepts (explicit ids plus the calibers of its accepted families).
static func accepted_calibers(rec: Dictionary) -> Array:
	var ammo: Dictionary = rec.get("ammo", {})
	var out: Array = []
	for c in ammo.get("accepts", []):
		if not (c in out):
			out.append(c)
	for fam in ammo.get("accepts_families", []):
		if fam == "@barrel":                   # "whatever the barrel takes": no gate of its own
			return []
		for c in families.get(fam, []):
			if not (c in out):
				out.append(c)
	return out

static func has_ammo_gate(rec: Dictionary) -> bool:
	var a: Dictionary = rec.get("ammo", {})
	return not "@barrel" in a.get("accepts_families", []) and (not a.get("accepts", []).is_empty() or not a.get("accepts_families", []).is_empty())

## Tags a part provides: its own, cat:<category>, cal:/fam: from ammo, and barrel length bands (loader-derived, 02 rule 6).
static func tags_of(id: String) -> Dictionary:
	ensure_loaded()
	if _tags.has(id):
		return _tags[id]
	var rec: Dictionary = parts.get(id, {})
	var t := {}
	for x in rec.get("tags", []):
		t[x] = true
	if rec.is_empty():
		return t
	t["cat:" + rec["category"]] = true
	var ammo: Dictionary = rec.get("ammo", {})
	for c in ammo.get("accepts", []):
		t["cal:" + String(c).trim_prefix("cal_")] = true
		var cr: Dictionary = calibers.get(c, {})
		if cr.has("caliber_family"):
			t["fam:" + cr["caliber_family"]] = true
	for fam in ammo.get("accepts_families", []):
		t["fam:" + fam] = true
	for fam in ammo.get("also_families", []):
		t["fam:" + fam] = true
	if ammo.get("bore", "") == "rifled":
		t["rifled_bore"] = true
	if rec["category"] == "barrel" and ammo.has("length_mm"):
		var l: float = ammo["length_mm"]
		# a sidearm barrel is judged against sidearms, everything else against shoulder guns (D-244)
		var band := [100.0, 150.0] if rec["fits"]["standard"] == "shank_s" and l <= 220.0 else [300.0, 500.0]
		if ammo.get("bore", "") == "smooth" and t.has("fam:shot"):     # scatter guns run long: a 45 cm tube is a short one
			band = [450.0, 640.0]
		t["short_barrel" if l <= band[0] else ("mid_barrel" if l < band[1] else "long_barrel")] = true
	if rec["category"] == "optic":
		if float(rec.get("mass_kg", 0.0)) >= 0.8:
			t["heavy_optic"] = true
		if not t.has("iron_sight"):
			t["optic_glass"] = true
	if rec["category"] == "receiver":              # class gating tags (glossary 6.5)
		var cls: String = rec.get("class", "")
		t[{"revolver": "pistol", "smg": "pdw", "support": "heavy"}.get(cls, cls) + "_class"] = true
		if t.has("cycle:pump"):
			t["pump_class"] = true
	for o in rec.get("offers", []):
		if o["type"] in ["optic_mount", "accessory", "foregrip"] and String(o["standard"]).begins_with("rail_"):
			t["rail_any"] = true
	_tags[id] = t
	return t

static func is_connector(rec: Dictionary) -> bool:
	return rec.get("kind", "") == "extender" and rec.get("subtype", "") == "connector_adapter"

## A fire unit holds a barrel and a feed; a multi-barrel frame sits in the same slot but holds more units.
static func is_unit(rec: Dictionary) -> bool:
	return rec.get("fits", {}).get("type", "") == "fire_unit" and rec.get("offers", []).any(func(o): return o["type"] == "barrel")

static func is_frame(rec: Dictionary) -> bool:
	return rec.get("fits", {}).get("type", "") == "fire_unit" and rec.get("offers", []).any(func(o): return o["type"] == "fire_unit")

## Offered slots of a part with capacity expanded to one entry per position.
## Each entry: {key, id, pos, offer, anchor}. Capacity 1 uses the slot id as key; capacity n uses "id#pos".
static func slots_of(id: String) -> Array:
	var rec := get_part(id)
	var out: Array = []
	for o in rec.get("offers", []):
		var cap: int = int(o.get("capacity", 1))
		if cap <= 1:
			out.append({"key": o["id"], "id": o["id"], "pos": 1, "offer": o, "anchor": o["anchor"]})
		else:
			for p in range(1, cap + 1):
				out.append({"key": "%s#%d" % [o["id"], p], "id": o["id"], "pos": p, "offer": o, "anchor": "%s_%d" % [o["anchor"], p]})
	return out

## The model description a part is drawn with: its own `asset`, a borrowed one, or {} for a generated placeholder.
static func asset_of(id: String) -> Dictionary:
	ensure_loaded()
	var a: Dictionary = parts.get(id, {}).get("asset", {})
	if a.is_empty() and shared_models.has(id):
		a = parts.get(shared_models[id], {}).get("asset", {})
	return a

static func has_model(id: String) -> bool:
	return models.has(id) or not asset_of(id).is_empty()

## Catalog parts with a drawn model: data/models.json names the script, which has one static function per part id.
## The function places the slot anchors itself (Draw.slot); a slot it leaves out is listed in meta "guessed_anchors".
static func _build_drawn(id: String, q: float) -> ModelBuilder:
	var b := ModelBuilder.new(q)
	var script: GDScript = load("res://scripts/models/%s.gd" % models[id])
	script.call(id, Draw.new(b))
	_add_side_mounts(id, b)
	var guessed: Array = []
	var fallback := {}
	for s in slots_of(id):
		var a: String = s["anchor"]
		if not b.anchors.has(a):
			if fallback.is_empty():
				fallback = Placeholder.slot_anchors(parts[id])
			b.anchors[a] = fallback[a]
			guessed.append(a)
	b.meta["guessed_anchors"] = guessed
	return b

## Anchors for the two sides of a plain handguard, and the pads that go under an accessory there. A pad shows once something
## sits on it (cover_own_part).
static func _add_side_mounts(id: String, b: ModelBuilder) -> void:
	if not side_mounts.has(id):
		return
	var p: Array = side_mounts[id]
	if p.size() == 3:                          # a magazine: counters and the like lie flat on its right side
		b.anchor_at("slot_acc", Vector3(p[0], p[1], p[2]) * 0.001)
		return
	for i in 2:
		var key: String = ["rail_side_r", "rail_side_l"][i]
		var side := 1.0 - i * 2.0
		var x: float = p[i * 4]
		var y: float = p[1 + i * 4]
		var z: float = p[2 + i * 4]
		var pad: float = p[3 + i * 4] + 1.0
		b.anchor_at("slot_" + key, Vector3(x, y, z * side) * 0.001, Vector3(90.0 * side, 0, 0))
		b.begin_group("pad_" + key)
		b.mb("steel_dark").add_box(Vector3(44, 20, pad) * 0.001, 0.0008, Transform3D(Basis.IDENTITY, Vector3(x, y, (z - pad * 0.5 + 0.2) * side) * 0.001))
		b.end_group()

## Draw one part at quality q. Every slot of the record gets its anchor, looked up in this order: `asset.anchors` (slot
## anchor -> anchor the model provides), `asset.points` (slot anchor -> [x, y, z, rx, ry, rz], metres and degrees), then
## the placeholder position. Slots that needed the last step are listed in meta "guessed_anchors".
static func build_model(id: String, q: float) -> ModelBuilder:
	ensure_loaded()
	var rec: Dictionary = parts[id]
	if models.has(id):
		return _build_drawn(id, q)
	var asset := asset_of(id)
	if asset.is_empty():
		return Placeholder.build(rec, q)
	var b := ModelBuilder.new(q)
	var script = BUILDERS.get(asset["builder"])
	if script == null:
		push_error("PartDB: no builder %s for %s" % [asset["builder"], id])
		return Placeholder.build(rec, q)
	script.build(asset.get("variant", ""), b, asset.get("params", {}))
	var native: Dictionary = b.anchors
	b.anchors = {"mount": native.get("mount", Transform3D.IDENTITY)}
	for a in native:
		if String(a).get_slice("_", 0) in ["beam", "irbeam", "lamp", "irlamp"]:      # lenses, see GunLights
			b.anchors[a] = native[a]
	_add_side_mounts(id, b)
	var names: Dictionary = asset.get("anchors", {})
	var points: Dictionary = asset.get("points", {})
	var guessed: Array = []
	var fallback: Dictionary = {}
	for s in slots_of(id):
		var a: String = s["anchor"]
		if b.anchors.has(a):
			continue
		if native.has(names.get(a, "")):
			b.anchors[a] = native[names[a]]
		elif points.has(a):
			var p: Array = points[a]
			b.anchor_at(a, Vector3(p[0], p[1], p[2]), Vector3(p[3], p[4], p[5]) if p.size() > 3 else Vector3.ZERO)
		else:
			if fallback.is_empty():
				fallback = Placeholder.slot_anchors(rec)
			b.anchors[a] = fallback[a]
			guessed.append(a)
	# where parts two levels down sit (barrel and magazine live in the unit bundle, but the receiver knows where they go)
	for slot_id in asset.get("unit_anchors", {}):
		b.anchors["unit_" + slot_id] = native[asset["unit_anchors"][slot_id]]
	b.meta["guessed_anchors"] = guessed
	return b

static func make_node(id: String, finish_id: String) -> Node3D:
	ensure_loaded()
	var root := Node3D.new()
	root.name = id
	root.set_meta("part_id", id)
	var tris := 0
	var anchors := {}
	for i in LODS.size():
		var lod: Dictionary = LODS[i]
		var b := build_model(id, lod["q"])
		if i == 0:
			anchors = b.anchors
			tris = b.triangle_count()
			root.set_meta("model_meta", b.meta)
		_merge_lod(root, b.build_node("lod%d" % i, finish_id, lod["begin"], lod["end"], "lod%d" % i))
	root.set_meta("tris", tris)
	for c in root.get_children():
		if String(c.name).begins_with("pad_"):
			c.visible = false
	for aname in anchors:
		var a := Node3D.new()
		a.name = String(aname)
		a.transform = anchors[aname]
		a.set_meta("anchor_id", aname)
		root.add_child(a)
	return root

## Moving groups share one node across LODs, so the animation drives every level at once.
static func _merge_lod(root: Node3D, lod_node: Node3D) -> void:
	for c in lod_node.get_children():
		lod_node.remove_child(c)
		var existing := root.get_node_or_null(NodePath(c.name))
		if c is MeshInstance3D or existing == null:
			root.add_child(c)
		else:
			for m in c.get_children():
				c.remove_child(m)
				existing.add_child(m)
			c.free()
	lod_node.free()

## Where slot `s` of a seated part sits, in that part's space. A slot of a unit bundle uses the position its receiver
## gives (`unit_anchors`) when there is one. `unit_xf` is the bundle's transform inside the receiver.
## `unit_key` is the slot the bundle sits in: a gun with several units may place each feed on its own ("unit_feed_fu_2").
static func slot_transform(part_node: Node3D, s: Dictionary, parent_node: Node3D = null, unit_xf := Transform3D.IDENTITY, unit_key := "") -> Transform3D:
	if parent_node != null and get_part(part_node.get_meta("part_id")).get("fits", {}).get("type", "") == "fire_unit":
		var u := parent_node.get_node_or_null(NodePath("unit_%s_%s" % [s["id"], unit_key]))
		if u == null:
			u = parent_node.get_node_or_null(NodePath("unit_" + String(s["id"])))
		if u != null:
			return unit_xf.affine_inverse() * u.transform
	return anchor_transform(part_node, s["anchor"])

## Some receivers are drawn with a hammer or grip panels of their own; those go out of sight when a part takes their place.
static func cover_own_part(node: Node, slot_id: String) -> void:
	var own := node.get_node_or_null("hammer" if slot_id == "pin" else "own_" + slot_id)
	if own is Node3D:
		own.visible = false
	var pad := node.get_node_or_null("pad_" + slot_id)
	if pad is Node3D:
		pad.visible = true

## Several units that load through one opening (a rotary's chute, a frame's breech) show one feed, not copies inside each other.
static func share_feed(feed_node: Node3D, host_node: Node3D, host_tpl: Node3D, unit_key: String) -> void:
	if host_tpl.has_node(NodePath("unit_feed_" + unit_key)) or not host_tpl.has_node(^"unit_feed"):
		return
	feed_node.visible = not host_node.has_meta("shows_feed")
	host_node.set_meta("shows_feed", true)

## Sights on a pistol ride back with the slide: once a gun is put together, hang them on the receiver's moving "slide" group.
## `sights` are the seated part nodes that sit in a sight slot.
static func hitch_to_slide(receiver_node: Node3D, sights: Array) -> void:
	var slide := receiver_node.get_node_or_null("slide") as Node3D
	if slide == null:
		return
	for n: Node3D in sights:
		var xf := n.transform
		var up := n.get_parent()
		while up != receiver_node and up is Node3D:
			xf = (up as Node3D).transform * xf
			up = up.get_parent()
		if up != receiver_node:
			continue
		n.get_parent().remove_child(n)
		slide.add_child(n)
		n.transform = slide.transform.affine_inverse() * xf

static func anchor_transform(part_node: Node3D, anchor_id: String) -> Transform3D:
	var n := part_node.get_node_or_null(NodePath(anchor_id))
	return n.transform if n else Transform3D.IDENTITY
