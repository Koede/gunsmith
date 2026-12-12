class_name ModelBuilder
extends RefCounted
## Collects the geometry of one part: meshes per material zone, optional moving groups, and named anchors.
## Part scripts draw into it; `build_node` turns it into a Node3D with LOD MeshInstance3Ds.

var q := 1.0
var anchors := {}                    # name -> Transform3D (part space)
var groups := {}                     # name -> {pivot, anim, zones{zone->MeshBuilder}}
var _cur := "_static"
var meta := {}                       # free-form per part (e.g. optic reticle info)

func _init(quality: float = 1.0) -> void:
	q = quality
	groups["_static"] = {"pivot": Vector3.ZERO, "anim": {}, "zones": {}}

## MeshBuilder for a material zone in the active group.
func mb(zone: String) -> MeshBuilder:
	var zones: Dictionary = groups[_cur]["zones"]
	if not zones.has(zone):
		var m := MeshBuilder.new()
		m.q = q
		zones[zone] = m
	return zones[zone]

func anchor(anchor_name: String, xf: Transform3D) -> void:
	anchors[anchor_name] = xf

func anchor_at(anchor_name: String, pos: Vector3, rot_deg := Vector3.ZERO) -> void:
	anchors[anchor_name] = Transform3D(Basis.from_euler(Vector3(deg_to_rad(rot_deg.x), deg_to_rad(rot_deg.y), deg_to_rad(rot_deg.z))), pos)

## Start a moving group. Geometry is still given in part space; `pivot` is where the group rotates.
## anim: {"type":"slide"|"rotate", "axis":Vector3, "amount":metres|degrees, "keys":[[t,value],...]} over a 0..1 cycle.
func begin_group(group_name: String, pivot := Vector3.ZERO, anim := {}) -> void:
	if not groups.has(group_name):
		groups[group_name] = {"pivot": pivot, "anim": anim, "zones": {}}
	_cur = group_name

func end_group() -> void:
	_cur = "_static"

func triangle_count() -> int:
	var n := 0
	for g in groups.values():
		for m in g["zones"].values():
			n += m.idx.size() / 3
	return n

## LOD distances: instances fade out beyond `range_end` (0 = never).
func build_node(node_name: String, finish_id: String, range_begin: float, range_end: float, tag: String) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	for gname in groups:
		var g: Dictionary = groups[gname]
		var parent: Node3D = root
		if gname != "_static":
			parent = Node3D.new()
			parent.name = gname
			parent.position = g["pivot"]
			parent.set_meta("anim", g["anim"])
			parent.set_meta("rest", g["pivot"])
			root.add_child(parent)
		for zone in g["zones"]:
			var m: MeshBuilder = g["zones"][zone]
			if m.is_empty():
				continue
			var mi := MeshInstance3D.new()
			mi.name = "%s_%s" % [zone, tag]
			mi.mesh = m.to_mesh(g["pivot"] if gname != "_static" else Vector3.ZERO)
			mi.set_meta("zone", zone)
			mi.material_override = Mats.get_material(zone, finish_id)
			mi.visibility_range_begin = range_begin
			mi.visibility_range_end = range_end
			mi.visibility_range_begin_margin = 0.15 if range_begin > 0.0 else 0.0
			mi.visibility_range_end_margin = 0.15 if range_end > 0.0 else 0.0
			mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if (range_begin > 0.0 or range_end > 0.0) else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
			parent.add_child(mi)
	return root
