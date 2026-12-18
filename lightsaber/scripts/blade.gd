class_name BladeRig
extends Node3D
## Draws the energy blades: layered additive tubes (white-hot core + coloured glow), a light, extension animation,
## whip ripple and the unstable crackle. Everything is unshaded so it works in the web Compatibility renderer.

const GLOW_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back;
uniform vec3 tint : source_color = vec3(1.0);
uniform float intensity = 1.0;
uniform float power = 1.5;
void fragment() {
	float f = pow(clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), power);
	ALBEDO = tint * intensity;
	ALPHA = clamp(f, 0.0, 1.0);
}
"""
const DARK_SHADER := """
shader_type spatial;
render_mode unshaded, cull_back;
void fragment() { ALBEDO = vec3(0.0); }
"""

# layer: radius (m), power, intensity, is_core
const LAYERS := [
	[0.0062, 0.35, 1.25, true],
	[0.0105, 1.0, 1.6, false],
	[0.0185, 1.8, 0.85, false],
	[0.033, 2.6, 0.5, false],
]

var defs: Array = []           # [{o, d, L, r, mode}]
var color := Color(0.2, 0.5, 1.0)
var core_color := Color.WHITE
var dark_core := false
var glow := 1.0
var ext := 1.0                 # 0..1 extension
var len_scale := 1.0
var unstable := false
var flicker := 1.0
var time := 0.0
var light: OmniLight3D
var _items: Array = []         # per def: Array[MeshInstance3D]
var _mats: Array = []
var _shader_glow: Shader
var _shader_dark: Shader
var _dirty := true
var _jit_seed := 0
var base_light := 1.6
var boost := 0.0

func _init() -> void:
	_shader_glow = Shader.new()
	_shader_glow.code = GLOW_SHADER
	_shader_dark = Shader.new()
	_shader_dark.code = DARK_SHADER
	for i in range(LAYERS.size()):
		var m := ShaderMaterial.new()
		m.shader = _shader_glow
		_mats.append(m)
	light = OmniLight3D.new()
	light.omni_range = 2.4
	light.light_energy = 0.0
	light.shadow_enabled = false
	add_child(light)

func configure(new_defs: Array) -> void:
	defs = new_defs
	for arr in _items:
		for mi in arr:
			(mi as MeshInstance3D).queue_free()
	_items.clear()
	for d in defs:
		var arr: Array = []
		for i in range(LAYERS.size()):
			var mi := MeshInstance3D.new()
			mi.material_override = _mats[i]
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			arr.append(mi)
		_items.append(arr)
	_dirty = true
	_apply_materials()

func set_look(c: Color, core: Color, dark: bool, unst: bool) -> void:
	color = c
	core_color = core
	dark_core = dark
	unstable = unst
	_apply_materials()

func set_glow(g: float) -> void:
	glow = g
	_apply_materials()
	_dirty = true

func set_extension(e: float) -> void:
	if absf(e - ext) > 0.0001:
		ext = e
		_dirty = true

func set_length_scale(s: float) -> void:
	len_scale = s
	_dirty = true

func _apply_materials() -> void:
	for i in range(_mats.size()):
		var m: ShaderMaterial = _mats[i]
		var layer: Array = LAYERS[i]
		var is_core: bool = layer[3]
		if is_core and dark_core:
			m.shader = _shader_dark
			continue
		m.shader = _shader_glow
		var inten: float = layer[2]
		if not is_core:
			inten *= (0.55 + 0.45 * glow)
		m.set_shader_parameter("tint", Vector3(core_color.r, core_color.g, core_color.b) if is_core else Vector3(color.r, color.g, color.b))
		m.set_shader_parameter("intensity", inten * flicker)
		m.set_shader_parameter("power", layer[1])

func _path_point(d: Dictionary, s: float, full: float) -> Vector3:
	var o: Vector3 = d["o"]
	var dir: Vector3 = d["d"]
	match d["mode"]:
		"arc":
			var R := 1.5
			var a := s / R
			var b := dir.cross(Vector3.BACK).normalized() * -1.0
			return o + dir * (R * sin(a)) + b * (R * (1.0 - cos(a)))
		"wave":
			var b1 := dir.cross(Vector3.BACK).normalized()
			var b2 := Vector3.BACK
			var k := s / maxf(full, 0.01)
			var amp := 0.085 * k * clampf(ext * 1.2, 0.0, 1.0)
			return o + dir * s + b1 * (amp * sin(s * 9.0 - time * 7.0)) + b2 * (amp * 0.7 * cos(s * 7.0 - time * 5.5))
	return o + dir * s

func _blade_mesh(d: Dictionary, rad: float, length: float, sides: int) -> Mesh:
	if length < 0.012:
		return null
	var cap := minf(rad, length * 0.5)
	var pts: Array = []
	var radii: Array = []
	var full: float = float(d["L"]) * len_scale
	var jitter := unstable
	var mode: String = d["mode"]
	var mids := 2 if mode == "straight" and not jitter else maxi(4, int(length / 0.04))
	for k in range(5):
		var a := float(k) / 5.0 * PI * 0.5
		pts.append(_path_point(d, cap * (1.0 - cos(a)), full))
		radii.append(rad * sin(a))
	for i in range(mids + 1):
		var s := cap + (length - 2.0 * cap) * float(i) / mids
		pts.append(_path_point(d, s, full))
		radii.append(rad)
	for k in range(4, -1, -1):
		var a2 := float(k) / 5.0 * PI * 0.5
		pts.append(_path_point(d, length - cap * (1.0 - cos(a2)), full))
		radii.append(rad * sin(a2))
	if jitter:
		var rng := RandomNumberGenerator.new()
		rng.seed = _jit_seed
		for i in range(pts.size()):
			var j := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.3), rng.randf_range(-1, 1)) * 0.0042
			if i > 0 and i < pts.size() - 1:
				pts[i] = (pts[i] as Vector3) + j
	return Lathe.tube(pts, radii, sides)

func _rebuild() -> void:
	var gscale := 0.7 + 0.3 * glow
	for di in range(defs.size()):
		var d: Dictionary = defs[di]
		var length: float = float(d["L"]) * len_scale * ext
		var thick: float = d["r"]
		for li in range(LAYERS.size()):
			var layer: Array = LAYERS[li]
			var rad: float = layer[0]
			rad *= thick
			if not layer[3] and li >= 2:
				rad *= gscale
			(_items[di][li] as MeshInstance3D).mesh = _blade_mesh(d, rad, length, 10 if layer[3] else 14)
	# light follows the main blade
	if not defs.is_empty():
		var d0: Dictionary = defs[0]
		var l0: float = float(d0["L"]) * len_scale * ext
		light.position = (d0["o"] as Vector3) + (d0["d"] as Vector3) * (l0 * 0.5)
	light.omni_range = 1.2 + 1.2 * glow
	_dirty = false

func _process(delta: float) -> void:
	time += delta
	var need := _dirty
	var f := 1.0 + sin(time * 53.0) * 0.025 + sin(time * 17.0) * 0.02
	if unstable:
		f += randf_range(-0.25, 0.2)
		var js := int(time * 22.0)
		if js != _jit_seed:
			_jit_seed = js
			need = true
	if defs.size() > 0 and defs[0]["mode"] == "wave" and ext > 0.0:
		need = true
	flicker = f
	if need:
		_rebuild()
	_apply_materials()
	light.light_color = color if not dark_core else color * 0.7
	light.light_energy = base_light * glow * ext * f + boost

func tip_position() -> Vector3:
	if defs.is_empty():
		return Vector3.ZERO
	var d0: Dictionary = defs[0]
	return _path_point(d0, float(d0["L"]) * len_scale * ext, float(d0["L"]) * len_scale)

static func defs_for(blade: String, info: Dictionary) -> Array:
	var top := Vector3(0, float(info["bo_top"]), 0)
	var up := Vector3.UP
	var out: Array = []
	match blade:
		"single": out = [{"o": top, "d": up, "L": 1.0, "r": 1.0, "mode": "straight"}]
		"shoto": out = [{"o": top, "d": up, "L": 0.65, "r": 0.95, "mode": "straight"}]
		"great": out = [{"o": top, "d": up, "L": 1.4, "r": 1.25, "mode": "straight"}]
		"dagger": out = [{"o": top, "d": up, "L": 0.30, "r": 0.9, "mode": "straight"}]
		"double":
			out = [{"o": top, "d": up, "L": 0.9, "r": 1.0, "mode": "straight"},
				{"o": Vector3(0, float(info["bo_bottom"]), 0), "d": Vector3.DOWN, "L": 0.9, "r": 1.0, "mode": "straight"}]
		"cross":
			out = [{"o": top, "d": up, "L": 0.95, "r": 1.0, "mode": "straight"}]
			for q in info["quill"]:
				out.append({"o": q["p"], "d": (q["d"] as Vector3).normalized(), "L": 0.24, "r": 0.7, "mode": "straight"})
		"fork":
			out = [{"o": top + Vector3(-0.007, 0, 0), "d": Vector3(-0.07, 1, 0).normalized(), "L": 0.95, "r": 0.85, "mode": "straight"},
				{"o": top + Vector3(0.007, 0, 0), "d": Vector3(0.07, 1, 0).normalized(), "L": 0.95, "r": 0.85, "mode": "straight"}]
		"arc": out = [{"o": top, "d": up, "L": 1.05, "r": 1.0, "mode": "arc"}]
		"whip": out = [{"o": top, "d": up, "L": 1.35, "r": 0.7, "mode": "wave"}]
	return out
