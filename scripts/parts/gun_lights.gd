class_name GunLights
extends Node3D
## The lasers and lamps of the gun as light that can be seen: a beam from each lens to where it ends, the dot there, the haze
## and the glare of a lamp, and on the range the light itself. The lenses are anchors in the models: `beam_0` for a laser one
## can see, `irbeam_0` for an infrared one, `lamp_0` and `irlamp_0`. The bench and the range each make one of these for the
## gun they show, and call `shine` every frame. Infrared shows only to an eye behind a night sight.

const COLORS := {"lsr_green_beam": Color(0.2, 1.0, 0.3), "lsr_pulse_beam": Color(0.25, 0.55, 1.0)}
const RED := Color(1.0, 0.12, 0.08)
const INFRA := Color(0.75, 1.0, 0.8)              # what a night sight makes of infrared
const UNSEEN := Color(0.45, 0.12, 0.85)          # the same on the bench: there to be found, not to light anything
const RAINBOW := [Color(1.0, 0.1, 0.06), Color(1.0, 0.45, 0.05), Color(1.0, 0.85, 0.1), Color(0.15, 1.0, 0.25), Color(0.15, 0.5, 1.0), Color(0.65, 0.2, 1.0)]
const LENSES := ["glow_amber", "glow_red", "glow_green", "glow_blue", "glow_violet", "emissive_red", "emissive_white"]
const LAYER := 2                                   # apart from the gun: the picture of a saved build has no beams

var beams: Array = []                  # [{"id", "node", "at", "i", "ir", "color", "beam", "mat", "dot", "dmat"}]
var lamps: Array = []                  # [{"id", "node", "at", "ir", "held", "flash", "strobe", "color", "cone", "cmat", "glare", "gmat", "spot", "energy", "until"}]
var modes: Array = []                  # what the switch goes through, "Off" last; empty when there is nothing to switch
var mode := ""
var held := false                      # the pressure switch is squeezed
var _glass: Array = []                 # [mesh, its own material, lamp or beam entry]
var _was := {}
var _gun: Node3D

## Find every lens on the gun. `spots` is the gun at the range, where the light is real, or null on the bench.
func gather(part_nodes: Dictionary, spots: Node3D = null, nose := Vector3.ZERO) -> void:
	_gun = spots
	for key in part_nodes:
		var n: Node3D = part_nodes[key]
		var rec := PartDB.get_part(n.get_meta("part_id", ""))
		var mine := []
		for c in n.get_children():
			if not c.has_meta("anchor_id"):
				continue
			var what := String(c.get_meta("anchor_id"))
			var kind := what.get_slice("_", 0)
			if kind in ["beam", "irbeam"]:
				mine.append(_beam(rec, c, what.get_slice("_", 1).to_int(), kind == "irbeam", spots == null))
			elif kind in ["lamp", "irlamp"]:
				mine.append(_lamp(rec, c, kind == "irlamp", spots, nose))
		if not mine.is_empty() and rec["category"] in ["light", "laser"]:
			_collect_glass(n, mine)
	var kinds := []
	if beams.any(func(b): return not b["ir"]):
		kinds.append("Laser")
	if lamps.any(func(l): return not l["ir"] and not l["held"] and not l["flash"]):
		kinds.append("Light")
	if infrared():
		kinds.append("Infrared")
	modes = []
	if kinds.size() > 1:
		if not (kinds.size() == 2 and beams.any(func(b): return b["id"] == "lsr_dual_spectrum_laser") and beams.size() == 2 and lamps.is_empty()):
			modes.append("All on")                 # one laser that is either, never both
		modes.append_array(kinds)
	elif kinds.size() == 1:
		modes = ["On"]
	if not modes.is_empty():
		modes.append("Off")
	mode = modes[0] if not modes.is_empty() else ""

## The middle of all the lenses of the part this beam comes from.
func middle(b: Dictionary) -> Vector3:
	var sum := Vector3.ZERO
	var mine := beams.filter(func(o): return o["node"] == b["node"])
	for o in mine:
		sum += o["at"].global_position
	return sum / mine.size()

func infrared() -> bool:
	return beams.any(func(b): return b["ir"]) or lamps.any(func(l): return l["ir"])

func squeezed() -> bool:
	return lamps.any(func(l): return l["held"])

## Is there anything for a switch to do? A lamp that only comes on with a shot has none.
func switched() -> bool:
	return not modes.is_empty() or squeezed()

func any() -> bool:
	return not beams.is_empty() or not lamps.is_empty()

func set_mode(m: String) -> void:
	if m in modes:
		mode = m

func next_mode() -> void:
	if not modes.is_empty():
		mode = modes[(modes.find(mode) + 1) % modes.size()]

## Does the switch give this one power?
func on(e: Dictionary) -> bool:
	if e.get("held", false):
		return held
	if e.get("flash", false):
		return true
	match mode:
		"On", "All on": return true
		"Laser": return e.has("beam") and not e["ir"]
		"Light": return e.has("cone") and not e["ir"]
		"Infrared": return e["ir"]
	return false

## Is there white light on the target?
func lit() -> bool:
	return lamps.any(func(l): return not l["ir"] and not l["flash"] and on(l))

func lit_infrared() -> bool:
	return lamps.any(func(l): return l["ir"] and on(l))

## Every frame. `to` gives a laser its end ([where, is there something to see a dot on]); `nv`: the eye is behind a night sight;
## `strong`: 1 in the dark, less by day; `seen`: false while the gun itself is out of the picture.
func shine(clock: float, to: Callable, nv := false, strong := 1.0, seen := true, dot := 0.03) -> void:
	for b in beams:
		var show: bool = on(b) and (not b["ir"] or nv)
		if b["id"] == "lsr_pulse_beam":
			show = show and fmod(clock, 0.8) < 0.5
		_switch(b, show or on(b) and not b["ir"])
		b["beam"].visible = show and seen
		b["dot"].visible = show
		if not show:
			continue
		var from: Vector3 = b["at"].global_position
		var end: Array = to.call(b)
		b["mat"].set_shader_parameter("a", from)
		b["mat"].set_shader_parameter("b", end[0])
		b["mat"].set_shader_parameter("power", strong * (1.5 if b["id"] == "lsr_green_beam" else 0.6 if b["i"] > 0 or b["id"] in ["lsr_spread_fan_laser", "lsr_rainbow_laser"] else 1.0))
		b["dot"].visible = end[1]
		b["dot"].position = end[0]
		b["dot"].scale = Vector3.ONE * (end[2] if end.size() > 2 else dot)
	for l in lamps:
		var show: bool = on(l) and (not l["ir"] or nv)
		if l["flash"]:
			show = clock < l["until"]
		if l["strobe"] > 0.0:
			show = show and fmod(clock * minf(l["strobe"], 1.5), 1.0) < 0.6       # slow: fast flashing is dangerous for some people
		_switch(l, show)
		var xf: Transform3D = l["at"].global_transform
		l["cone"].visible = show and seen
		l["glare"].visible = show and seen
		if l["spot"] != null:
			l["spot"].visible = show
			l["spot"].global_transform = _gun.global_transform * l["spot"].get_meta("on_gun")
			l["spot"].light_energy = l["energy"] * lerpf(1.6, 1.0, strong)
		if not show:
			continue
		l["cmat"].set_shader_parameter("a", xf.origin)
		l["cmat"].set_shader_parameter("way", xf.basis.x.normalized())
		l["cmat"].set_shader_parameter("power", strong)
		l["glare"].global_position = xf.origin + xf.basis.x.normalized() * 0.004

## A shot: the lamp on the muzzle lights up for a moment. A string of shots makes a steady light, no flicker.
func flash(clock: float) -> void:
	for l in lamps:
		if l["flash"]:
			l["until"] = clock + 0.4

# ---------------------------------------------------------------- what they are made of

func _beam(rec: Dictionary, at: Node3D, i: int, ir: bool, bench: bool) -> Dictionary:
	var col: Color = UNSEEN if ir and bench else INFRA if ir else RAINBOW[i % RAINBOW.size()] if rec["id"] == "lsr_rainbow_laser" else COLORS.get(rec["id"], RED)
	var mi := MeshInstance3D.new()
	mi.mesh = _ribbon()
	var m := ShaderMaterial.new()
	m.shader = _shader("beam", BEAM)
	m.set_shader_parameter("tint", col)
	_put(mi, m)
	mi.custom_aabb = AABB(Vector3(-200, -200, -200), Vector3(400, 400, 400))      # its ends are set in the shader
	var d := MeshInstance3D.new()
	d.mesh = QuadMesh.new()
	var dm := _glow_mat(col, glow())
	_put(d, dm)
	beams.append({"id": rec["id"], "node": at.get_parent(), "at": at, "i": i, "ir": ir, "color": col, "beam": mi, "mat": m, "dot": d, "dmat": dm})
	return beams[-1]

func _lamp(rec: Dictionary, at: Node3D, ir: bool, spots: Node3D, nose: Vector3) -> Dictionary:
	var l: Dictionary = rec.get("light", {})
	var col := UNSEEN if ir and spots == null else INFRA if ir else Color(1.0, 0.25, 0.18) if l.get("color", "") == "red" else Color(1.0, 0.98, 0.92)
	var half := clampf(float(l.get("cone_deg", 30.0)) * 0.5, 5.0, 40.0)
	var r := at.scale.y                          # the anchor is as large as the lens, in metres
	var mi := MeshInstance3D.new()
	mi.mesh = _ribbon()
	var m := ShaderMaterial.new()
	m.shader = _shader("shaft", SHAFT)
	m.set_shader_parameter("tint", col)
	m.set_shader_parameter("r", r)
	m.set_shader_parameter("slope", tan(deg_to_rad(half)))
	m.set_shader_parameter("long", 1.0 if spots == null else 14.0)
	m.set_shader_parameter("dense", 1.0 if spots == null else 0.55)
	_put(mi, m)
	mi.custom_aabb = AABB(Vector3(-200, -200, -200), Vector3(400, 400, 400))
	var g := MeshInstance3D.new()
	g.mesh = QuadMesh.new()
	g.scale = Vector3.ONE * clampf(r * 9.0, 0.05, 0.2)
	var gm := _glow_mat(col, glow())
	gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	gm.albedo_color = Color(col, 0.8)
	_put(g, gm)
	var spot: SpotLight3D = null
	var energy := 0.0
	if spots != null:
		spot = SpotLight3D.new()
		spot.spot_range = float(l.get("range_m", 14.0)) * 2.2
		spot.spot_angle = half
		spot.spot_attenuation = 0.6
		spot.spot_angle_attenuation = 0.5
		energy = clampf(300.0 / half, 8.0, 40.0)
		spot.light_energy = energy
		spot.light_color = Color(1.0, 0.98, 0.92) if ir else col
		add_child(spot)                      # not on the gun: that goes out of sight behind a scope, and the light with it
		var here: Vector3 = spots.global_transform.affine_inverse() * at.global_position
		spot.position = Vector3(maxf(nose.x, here.x) + 0.02, here.y, here.z)        # from behind the muzzle it would only light up the barrel
		spot.rotation = Vector3(0, -PI * 0.5, 0)            # a lamp shines along its -Z, the gun points along +X
		spot.set_meta("on_gun", spot.transform)
	lamps.append({"id": rec["id"], "node": at.get_parent(), "at": at, "ir": ir, "held": bool(l.get("momentary", false)), "flash": l.has("muzzle_flash_s"),
		"strobe": float(l.get("strobe_hz", 0.0)), "color": col, "cone": mi, "cmat": m, "glare": g, "gmat": gm, "spot": spot, "energy": energy, "until": 0.0})
	return lamps[-1]

func _put(mi: MeshInstance3D, m: Material) -> void:
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = LAYER
	mi.visible = false
	add_child(mi)

## The glass of a lens is bright when it is on and dark when it is off. A part with both keeps amber glass for the lamp.
func _collect_glass(n: Node3D, mine: Array) -> void:
	var lamp = mine.filter(func(e): return e.has("cone"))
	var laser = mine.filter(func(e): return e.has("beam"))
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var z: String = mi.get_meta("zone", "")
		if not z in LENSES:
			continue
		var own: Array = lamp if not lamp.is_empty() and (laser.is_empty() or z == "glow_amber") else laser if not laser.is_empty() else lamp
		var two: Array = own.filter(func(e): return e["ir"] == (z == "glow_violet"))
		if own.size() > two.size() and not two.is_empty() and own.any(func(e): return e["ir"]) and own.any(func(e): return not e["ir"]):
			own = two                            # a red lens and a violet one: each has its own
		_glass.append([mi, mi.material_override, own])

static var _lens_mats := {}

func _switch(e: Dictionary, yes: bool) -> void:
	if _was.get(e["at"], null) == yes:
		return
	_was[e["at"]] = yes
	for g in _glass:
		if not e in g[2] or not is_instance_valid(g[0]):
			continue
		var bright: bool = g[2].any(func(x): return _was.get(x["at"], false))
		if not bright:
			g[0].material_override = _lens("off", Color(0.05, 0.05, 0.055))
		elif e.has("cone"):
			g[0].material_override = _lens("on", e["color"])
		else:
			g[0].material_override = g[1]

static func _lens(what: String, col: Color) -> Material:
	var key := what + col.to_html()
	if not _lens_mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = 0.15
		if what == "on":
			m.emission_enabled = true
			m.emission = col
			m.emission_energy_multiplier = 4.0
		_lens_mats[key] = m
	return _lens_mats[key]

## Before the gun goes to somebody else: every lens gets its own glass back.
func put_out() -> void:
	for g in _glass:
		if is_instance_valid(g[0]):
			g[0].material_override = g[1]
	_glass.clear()
	for c in get_children():
		c.queue_free()
	beams.clear()
	lamps.clear()

static func _glow_mat(col: Color, tex: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.disable_fog = true
	m.albedo_texture = tex
	m.albedo_color = col
	return m

static var _glow_tex: ImageTexture
static var _ring_tex: ImageTexture

static func glow() -> ImageTexture:
	if _glow_tex == null:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var r := Vector2(x - 15.5, y - 15.5).length() / 16.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.2 - r * 2.6, 0.0, 1.0) + 0.35 * pow(clampf(1.0 - r, 0.0, 1.0), 2.0)))
		img.generate_mipmaps()                 # seen small from far off: without them it is not drawn at all
		_glow_tex = ImageTexture.create_from_image(img)
	return _glow_tex

static func ring() -> ImageTexture:
	if _ring_tex == null:
		var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var r := Vector2(x - 31.5, y - 31.5).length() / 32.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - absf(r - 0.9) * 14.0, 0.0, 1.0)))
		img.generate_mipmaps()
		_ring_tex = ImageTexture.create_from_image(img)
	return _ring_tex

static var _ribbon_mesh: ArrayMesh

## A strip from 0 to 1, finer near the gun; the shader lays it between the two ends and turns it to the eye.
static func _ribbon() -> ArrayMesh:
	if _ribbon_mesh == null:
		var v := PackedVector3Array()
		var uv := PackedVector2Array()
		var ix := PackedInt32Array()
		for i in 25:
			var t := pow(i / 24.0, 2.0)
			for s in [-1.0, 1.0]:
				v.append(Vector3(s, t, 0))
				uv.append(Vector2(s, t))
			if i > 0:
				var k := i * 2
				ix.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_TEX_UV] = uv
		a[Mesh.ARRAY_INDEX] = ix
		_ribbon_mesh = ArrayMesh.new()
		_ribbon_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return _ribbon_mesh

static var _shaders := {}

static func _shader(key: String, code: String) -> Shader:
	if not _shaders.has(key):
		_shaders[key] = Shader.new()
		_shaders[key].code = code
	return _shaders[key]

const BEAM := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform vec3 a;
uniform vec3 b;
uniform vec3 tint : source_color = vec3(1.0, 0.1, 0.05);
uniform float power = 1.0;
varying float run;
varying float at;
void vertex() {
	vec3 p = (VIEW_MATRIX * vec4(a, 1.0)).xyz;
	vec3 q = (VIEW_MATRIX * vec4(b, 1.0)).xyz;
	float near = -0.05;                      // nothing behind the eye
	if (p.z > near && q.z < near) { p = mix(p, q, (p.z - near) / (p.z - q.z)); }
	else if (q.z > near && p.z < near) { q = mix(q, p, (q.z - near) / (q.z - p.z)); }
	vec3 v = mix(p, q, UV.y);
	vec3 side = normalize(cross(q - p, v) + vec3(1e-6, 0.0, 0.0));
	float pixel = 2.0 * max(-v.z, 0.05) / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	VERTEX = v + side * UV.x * max(0.0035, pixel * 4.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	at = UV.y;
	run = UV.y * distance(a, b);
}
void fragment() {
	float x = UV.x * UV.x;
	float core = exp(-x * 22.0) + 0.22 * exp(-x * 4.0) * (1.0 - x);
	float dust = 0.82 + 0.18 * sin(run * 9.0 - TIME * 1.7) * sin(run * 23.0 + TIME * 0.9);
	ALBEDO = mix(tint, vec3(1.0), 0.25 * exp(-x * 60.0)) * core * dust * power;
	ALPHA = 1.0;
}
"""

## The haze in front of a lamp: a wedge that turns to the eye, bright at the lens and thinner as it widens.
const SHAFT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
uniform vec3 a;
uniform vec3 way = vec3(1.0, 0.0, 0.0);
uniform vec3 tint : source_color = vec3(1.0);
uniform float power = 1.0;
uniform float dense = 1.0;
uniform float long = 1.0;
uniform float r = 0.01;
uniform float slope = 0.2;
varying float run;
varying float deep;
void vertex() {
	vec3 p = (VIEW_MATRIX * vec4(a, 1.0)).xyz;
	vec3 q = (VIEW_MATRIX * vec4(a + way * long, 1.0)).xyz;
	float near = -0.05;
	if (p.z > near && q.z < near) { p = mix(p, q, (p.z - near) / (p.z - q.z)); }
	else if (q.z > near && p.z < near) { q = mix(q, p, (q.z - near) / (q.z - p.z)); }
	vec3 v = mix(p, q, UV.y);
	vec3 side = normalize(cross(q - p, v) + vec3(1e-6, 0.0, 0.0));
	run = UV.y * long;
	VERTEX = v + side * UV.x * (r + slope * run) * 1.15;
	NORMAL = vec3(0.0, 0.0, 1.0);
	deep = -v.z;
}
void fragment() {
	float x = UV.x * UV.x;
	float across = exp(-x * 3.2) * smoothstep(1.0, 0.7, abs(UV.x));
	float along = pow(max(1.0 - UV.y, 0.0), 1.5) * pow(r / (r + slope * run), 0.55);
	ALBEDO = tint * across * along * dense * power * smoothstep(0.05, 0.3, deep);
	ALPHA = 1.0;
}
"""
