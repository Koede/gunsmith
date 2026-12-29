class_name GunReadouts
extends RefCounted
## Everything on the gun that shows how things stand: digits on counters, rounds behind a window, needles and little lamps.
## The models draw them with an example in place (`Draw.live` for digits, named groups for the rest), which is what the part
## cards show; the bench and the range each make one of these and give it the numbers.

## What the digits of a part say, and their color.
const DIGITS := {
	"acc_ammo_counter": ["rounds", Color(1.0, 0.55, 0.08)],
	"acc_mag_digital_counter": ["rounds", Color(0.15, 1.0, 0.3)],
	"acc_mag_click_counter_plate": ["shots", Color(0.03, 0.03, 0.035)],
	"ext_smart_cassette": ["shots", Color(0.15, 1.0, 0.3)],
	"acc_combo_tracker": ["streak", Color(0.75, 0.35, 1.0)],
	"lsr_range_ping_laser": ["ping", Color(0.15, 1.0, 0.3)],
	"opt_range_readout_dot": ["range", Color(1.0, 0.15, 0.08)],
}
## Parts whose count is also shown beside the sights.
const COUNTS := ["acc_ammo_counter", "acc_mag_digital_counter", "ext_smart_cassette"]
const LOW := 3                          # from here on a counter turns red and a follower glows
const RED := Color(1.0, 0.12, 0.06)

var list: Array = []                   # [{"id", "node", "key", "kind", ...}]
var _shown := {}

## `animated` are the groups the firing cycle moves: those that show something here are taken out of it.
func gather(part_nodes: Dictionary, animated: Array) -> void:
	for key in part_nodes:
		var n: Node3D = part_nodes[key]
		var id: String = n.get_meta("part_id", "")
		for old in n.get_children().filter(func(c): return c.has_meta("readout")):       # the bench had its own digits there
			old.free()
		for c in n.get_children():
			var what := String(c.name)
			if what.begins_with("live_"):               # the example goes out of sight, digits come in its place
				var at := n.get_node_or_null("at_" + what)
				if at == null or not DIGITS.has(id):
					continue
				c.visible = false
				var mi := MeshInstance3D.new()
				mi.transform = at.transform.translated_local(Vector3(0, 0.5, 0))       # turned about their middle
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.set_meta("readout", true)              # not a piece of the part: nothing measures or picks it
				n.add_child(mi)
				# on the side of the gun or under it the screen is turned over: the digits still stand upright
				var up: Vector3 = mi.global_basis.orthonormalized().inverse() * part_nodes[""].global_basis.y.normalized()
				var turn := roundi(Vector2(up.y, -up.x).angle() / (PI * 0.5)) if Vector2(up.x, up.y).length() > 0.3 else 0
				if turn != 0:
					mi.basis = mi.basis * Basis(Vector3.BACK, turn * PI * 0.5)
					if turn % 2 != 0:
						mi.scale *= 0.72
				list.append({"id": id, "key": key, "kind": "digits", "node": mi})
			elif what.begins_with("round_") or what.begins_with("last_") or what.begins_with("heat_") or what.begins_with("unit_led_"):
				list.append({"id": id, "key": key, "kind": what.left(what.rfind("_")), "i": what.get_slice("_", what.get_slice_count("_") - 1).to_int(), "node": c})
			elif what == "gauge" or what == "tab" and id == "acc_mag_colour_band_tab" or what == "needle" and id == "opt_heat_gauge_optic":
				animated.erase(c)
				list.append({"id": id, "key": key, "kind": what, "node": c, "rest": c.get_meta("rest", c.position)})
			elif id == "mag_fol_glow" and c is MeshInstance3D and c.get_meta("zone", "") == "glow_green":
				list.append({"id": id, "key": key, "kind": "glow", "node": c, "was": c.material_override})

func has(ids: Array) -> bool:
	return list.any(func(e): return e["id"] in ids)

## `units`: [{"path": its place in the build, "rounds", "full", "shots", "heat", "load", "ready"}], the one in use first.
## `more`: "streak", "range", "ping".
func update(units: Array, more: Dictionary) -> void:
	for e in list:
		if units.is_empty() or not is_instance_valid(e["node"]):
			continue
		var u: Dictionary = units[0]
		for v in units:                             # a counter on a magazine counts that magazine
			if String(e["key"]).begins_with("|".join(v["path"]) + "|"):
				u = v
				break
		var left: float = clampf(float(u["rounds"]) / maxf(u["full"], 1.0), 0.0, 1.0)
		var n: Node3D = e["node"]
		match e["kind"]:
			"digits":
				var what: String = DIGITS[e["id"]][0]
				var col: Color = DIGITS[e["id"]][1]
				var says := ""
				match what:
					"rounds":
						says = str(u["rounds"])
						col = RED if int(u["rounds"]) <= LOW else col
					"shots": says = "%02d" % (int(u["shots"]) % (100 if e["id"] == "acc_mag_click_counter_plate" else 1000))
					"streak": says = "x%d" % mini(int(more.get("streak", 0)), 99)
					"range": says = str(more.get("range", "--"))
					"ping": says = str(more.get("ping", "--"))
				var key := says + col.to_html()
				if _shown.get(n) != key:
					_shown[n] = key
					n.mesh = digits(says)
					n.material_override = _ink(col, e["id"] == "acc_mag_click_counter_plate")
			"round":
				n.visible = e["i"] >= 6 - ceili(left * 6.0)        # the spring pushes them up: the bottom ones go first
			"last":
				n.visible = int(u["rounds"]) > e["i"]
			"heat":
				n.visible = float(u["heat"]) >= [15.0, 40.0, 70.0, 90.0][e["i"]]
			"unit_led":
				n.visible = e["i"] < units.size() and units[e["i"]]["ready"]
			"gauge":
				n.position = e["rest"] + Vector3(0, lerpf(-0.0225, 0.0225, left), 0)
			"tab":
				n.position = e["rest"] + Vector3(0, -0.0127 + 0.010 * band(u["load"]), 0)
			"needle":
				n.basis = Basis(Vector3.RIGHT, deg_to_rad(-240.0 * clampf(float(u["heat"]) / 100.0, 0.0, 1.0)))
			"glow":
				n.material_override = _ink(Color(0.2, 1.0, 0.35), false) if int(u["rounds"]) <= LOW else e["was"]

## The color band for a load: red for hot ones, yellow for special ones, green for ordinary ones, blue for quiet ones.
static func band(load: String) -> int:
	var rec: Dictionary = PartDB.loads.get(load, {})
	match String(rec.get("power", "std")):
		"hot": return 0
		"hush": return 3
	return 2 if load == "load_std" or load == "" or rec.get("effects", []).is_empty() and rec.get("modifiers", []).is_empty() else 1

static var _inks := {}
static var _meshes := {}

static func _ink(col: Color, printed: bool) -> Material:
	var key := col.to_html() + str(printed)
	if not _inks.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		if printed:
			m.roughness = 0.7
		else:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_inks[key] = m
	return _inks[key]

## A line of characters in the letters of `Draw.text`: one high, its middle at 0, facing +Z.
static func digits(s: String) -> ArrayMesh:
	if _meshes.has(s):
		return _meshes[s]
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	var x0 := (s.length() * 6.4 - 1.4) * -0.5
	for i in s.length():
		var g: String = Draw.GLYPHS.get(s[i].to_upper(), "")
		for k in g.length():
			if g[k] != "1":
				continue
			var x := x0 + i * 6.4 + k % 5
			var y := 4.0 - k / 5
			var n := v.size()
			for p: Vector2 in [Vector2(x, y), Vector2(x + 1.02, y), Vector2(x + 1.02, y + 1.02), Vector2(x, y + 1.02)]:
				v.append(Vector3(p.x, p.y - 2.5, 0) * 0.2)
			ix.append_array([n, n + 2, n + 1, n, n + 3, n + 2])
	var m := ArrayMesh.new()
	if not v.is_empty():
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		var nn := PackedVector3Array()
		nn.resize(v.size())
		nn.fill(Vector3.BACK)
		a[Mesh.ARRAY_NORMAL] = nn
		a[Mesh.ARRAY_INDEX] = ix
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	if _meshes.size() > 400:
		_meshes.clear()
	_meshes[s] = m
	return m
