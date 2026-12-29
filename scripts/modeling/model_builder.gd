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

## Pull CAD-modelled geometry (tools/cad/*.py -> assets/cad/<part_id>/<group>__<zone>_lod<i>.glb) into this builder.
## The LOD file is picked from the quality factor. Files named "<group>__<zone>" go into that moving group, which must
## already be declared with begin_group() so its pivot and animation are set. Returns false when no CAD files exist.
func add_cad(part_id: String) -> bool:
	var dir := "res://assets/cad/%s/" % part_id
	var lod := 0 if q >= 0.9 else (1 if q >= 0.4 else 2)
	var found := false
	for key in _cad_keys(dir):
		# the web build leaves out the finest level, so fall back to the next one that exists
		var scene: PackedScene = null
		for l in range(lod, 3):
			var path := "%s%s_lod%d.glb" % [dir, key, l]
			if ResourceLoader.exists(path):
				scene = load(path)
				break
		if scene == null:
			continue
		var parts: PackedStringArray = key.split("__")
		var group := "_static" if parts.size() == 1 else parts[0]
		var zone: String = parts[parts.size() - 1]
		if not groups.has(group):
			groups[group] = {"pivot": Vector3.ZERO, "anim": {}, "zones": {}}
		var prev := _cur
		_cur = group
		var dst := mb(zone)
		_cur = prev
		var inst := scene.instantiate()
		_cad_collect(inst, Transform3D.IDENTITY, dst)
		inst.free()
		found = true
	return found

static var _cad_key_cache := {}

static func _cad_keys(dir: String) -> PackedStringArray:
	if _cad_key_cache.has(dir):
		return _cad_key_cache[dir]
	var keys := PackedStringArray()
	# exported builds list imported files with a .import (or .remap) suffix, so strip those
	for f in DirAccess.get_files_at(dir):
		var name := String(f).replace(".import", "").replace(".remap", "")
		for l in 3:
			var suffix := "_lod%d.glb" % l
			if name.ends_with(suffix):
				var k := name.trim_suffix(suffix)
				if not k in keys:
					keys.append(k)
	_cad_key_cache[dir] = keys
	return keys

static func _cad_collect(n: Node, parent_xf: Transform3D, dst: MeshBuilder) -> void:
	var xf := parent_xf
	if n is Node3D:
		xf = parent_xf * (n as Node3D).transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		var mesh: Mesh = (n as MeshInstance3D).mesh
		var nb := xf.basis.inverse().transposed()
		for s in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var base := dst.verts.size()
			# whole arrays at a time: vertex by vertex takes three times as long
			dst.verts.append_array(xf * v)
			if nr.size() == v.size():
				var turned := Transform3D(nb, Vector3.ZERO) * nr
				if not nb.is_equal_approx(Basis.IDENTITY):
					for i in turned.size():
						turned[i] = turned[i].normalized()
				dst.norms.append_array(turned)
			else:
				var up := PackedVector3Array()
				up.resize(v.size())
				up.fill(Vector3.UP)
				dst.norms.append_array(up)
			dst.uvs.resize(dst.verts.size())
			if ix.is_empty():
				for i in v.size():
					ix.append(i)
			# keep Godot's winding (imported meshes already use it); flip only if the transform mirrors
			var mirrored := xf.basis.determinant() < 0.0
			if base == 0 and not mirrored:
				dst.idx.append_array(ix)
				continue
			for t in range(0, ix.size(), 3):
				if mirrored:
					dst.idx.append_array([base + ix[t], base + ix[t + 2], base + ix[t + 1]])
				else:
					dst.idx.append_array([base + ix[t], base + ix[t + 1], base + ix[t + 2]])
	for c in n.get_children():
		_cad_collect(c, xf, dst)
