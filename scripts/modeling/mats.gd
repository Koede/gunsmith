class_name Mats
extends RefCounted
## PBR material library. Zones are named material regions on a part; finishes recolour the finishable ones.
## Textures are procedural and triplanar-mapped, so generated meshes need no UV unwrap. Hand-painted PBR maps
## (e.g. made in ComfyUI) can later replace them per finish by setting "albedo_tex"/"normal_tex"/"orm_tex" paths.

const FINISHABLE := ["metal", "alu", "polymer", "wood"]

static var _cache := {}
static var _tex := {}
static var finishes := {}

static func load_finishes(path: String = "res://data/finishes.json") -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var arr: Array = JSON.parse_string(f.get_as_text())
	for d in arr:
		finishes[d["id"]] = d

# --- procedural textures -------------------------------------------------------

static var _noises := {}                 # each kind serves several textures

static func _noise_image(kind: String, size: int) -> Image:
	if not _noises.has(kind):
		_noises[kind] = _draw_noise(kind, size)
	return _noises[kind].duplicate()

static func _draw_noise(kind: String, size: int) -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_L8)
	var n := FastNoiseLite.new()
	n.seed = 7
	match kind:
		"fine":
			n.noise_type = FastNoiseLite.TYPE_PERLIN
			n.frequency = 0.35
			n.fractal_type = FastNoiseLite.FRACTAL_FBM
			n.fractal_octaves = 3
		"stipple":
			n.noise_type = FastNoiseLite.TYPE_CELLULAR
			n.frequency = 0.12
			n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE
		"brushed":
			n.noise_type = FastNoiseLite.TYPE_PERLIN
			n.frequency = 0.5
		"wood":
			n.noise_type = FastNoiseLite.TYPE_PERLIN
			n.frequency = 0.02
			n.fractal_octaves = 4
		_:
			n.noise_type = FastNoiseLite.TYPE_SIMPLEX
			n.frequency = 0.05
	if not kind in ["brushed", "wood"]:
		return n.get_image(size, size, false, false, false)
	for y in size:
		for x in size:
			var v := 0.0
			if kind == "brushed":
				# long streaks along one axis: low frequency in x, high in y
				v = n.get_noise_2d(x * 0.04, y * 1.2) * 0.18 + 0.5
			elif kind == "wood":
				v = n.get_noise_2d(x * 0.25, y * 3.0) * 0.5 + 0.5
			else:
				v = n.get_noise_2d(x, y) * 0.5 + 0.5
			img.set_pixel(x, y, Color(v, v, v))
	return img

static func _weave_image(size: int, tows: int) -> Image:
	# 2x2 twill carbon weave: tows alternate direction on a diagonal, each tow bulges across its width
	var img := Image.create(size, size, false, Image.FORMAT_L8)
	var tw := size / tows
	for y in size:
		for x in size:
			var i := x / tw
			var j := y / tw
			var along_x := posmod(i - j, 4) < 2
			var u := float((y if along_x else x) % tw) / tw
			var v := float((x if along_x else y) % tw) / tw
			var bulge := sin(PI * u)
			var fibre := 0.06 * sin(u * PI * 18.0) + 0.04 * sin(v * PI * 2.0)
			var lum := (0.30 + 0.50 * bulge + fibre) * (1.0 if along_x else 0.62)
			img.set_pixel(x, y, Color(lum, lum, lum))
	return img

static func _weave_tex(normal: bool) -> ImageTexture:
	var key := "weave_n" if normal else "weave_a"
	if _tex.has(key):
		return _tex[key]
	var img := _weave_image(256, 8)
	img.convert(Image.FORMAT_RGB8)
	if normal:
		img.bump_map_to_normal_map(3.0)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t

static func _normal_tex(kind: String, strength: float) -> ImageTexture:
	var key := "n_%s_%.2f" % [kind, strength]
	if _tex.has(key):
		return _tex[key]
	var img := _noise_image(kind, 256)
	img.convert(Image.FORMAT_RGB8)
	img.bump_map_to_normal_map(strength)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t

static func _rough_tex(kind: String) -> ImageTexture:
	var key := "r_" + kind
	if _tex.has(key):
		return _tex[key]
	var img := _noise_image(kind, 256)
	img.generate_mipmaps()
	var t := ImageTexture.create_from_image(img)
	_tex[key] = t
	return t

# --- materials -----------------------------------------------------------------

static func _base(albedo: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = albedo
	m.metallic = metallic
	m.roughness = roughness
	m.metallic_specular = 0.5
	return m

static func _grain(m: StandardMaterial3D, kind: String, strength: float, scale: float) -> void:
	m.normal_enabled = true
	m.normal_texture = _normal_tex(kind, strength)
	m.normal_scale = 1.0
	m.roughness_texture = _rough_tex(kind)
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

static func get_material(zone: String, finish_id: String = "") -> Material:
	if finishes.is_empty():
		load_finishes()
	var key := zone + "|" + (finish_id if zone in FINISHABLE else "")
	if _cache.has(key):
		return _cache[key]
	var m: StandardMaterial3D
	var fin: Dictionary = finishes.get(finish_id, finishes.get("black_oxide", {}))
	var fz: Dictionary = fin.get("zones", {}).get(zone, {})
	match zone:
		"metal":
			m = _base(Color(fz.get("albedo", "#2a2c2e")), fz.get("metallic", 0.9), fz.get("roughness", 0.5))
			# fine, even tooth like a parkerised or nitrided finish (coarser read as cast or rubber-coated)
			_grain(m, "fine", fz.get("grain", 3.0) * 0.4, 70.0)
		"alu":
			m = _base(Color(fz.get("albedo", "#26282b")), fz.get("metallic", 0.75), fz.get("roughness", 0.5))
			# anodised aluminium reads as bead-blasted (fine, even tooth), not brushed
			_grain(m, "fine", fz.get("grain", 1.5) * 0.5, 40.0)
			m.clearcoat = fz.get("clearcoat", 0.15)
			m.clearcoat_roughness = 0.35
		"polymer":
			m = _base(Color(fz.get("albedo", "#1d1e20")), 0.0, fz.get("roughness", 0.62))
			# moulded polymer: fine, even texture; no roughness map (it halves roughness and makes plastic look wet)
			_grain(m, "stipple", fz.get("grain", 4.0) * 0.45, 70.0)
			m.roughness_texture = null
		"wood":
			m = _base(Color(fz.get("albedo", "#6b4528")), 0.0, fz.get("roughness", 0.5))
			_grain(m, "wood", 2.0, 9.0)
			m.clearcoat = 0.4
			m.clearcoat_roughness = 0.3
		"carbon":       # carbon-fibre composite: twill weave under a glossy resin coat
			m = _base(Color("#3a3d42"), 0.15, 0.32)
			m.albedo_texture = _weave_tex(false)
			m.normal_enabled = true
			m.normal_texture = _weave_tex(true)
			m.normal_scale = 0.6
			m.uv1_triplanar = true
			m.uv1_scale = Vector3.ONE * 40.0
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			m.clearcoat = 1.0
			m.clearcoat_roughness = 0.12
		"steel_dark":   # springs, pins, internals
			m = _base(Color("#3a3f46"), 0.6, 0.42)
			_grain(m, "fine", 0.8, 70.0)
		"steel_bright": # bolt, polished wear surfaces
			m = _base(Color("#aaaeb4"), 0.85, 0.26)
			_grain(m, "brushed", 1.0, 30.0)
		"brass":
			m = _base(Color("#b88a3a"), 1.0, 0.28)
		"rubber":
			m = _base(Color("#1b1b1d"), 0.0, 0.86)
			_grain(m, "stipple", 4.0, 60.0)
			m.roughness_texture = null
		"glass":
			m = _base(Color(0.55, 0.75, 0.85, 0.16), 0.0, 0.03)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.metallic_specular = 1.0
			m.refraction_enabled = false
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"lens_coat":     # coated objective/eyepiece glass: dark with a green/purple sheen
			m = _base(Color(0.04, 0.07, 0.08, 0.9), 0.3, 0.05)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.clearcoat = 1.0
			m.clearcoat_roughness = 0.02
			m.rim_enabled = true
			m.rim = 0.6
			m.rim_tint = 0.5
		"emissive_red":
			m = _base(Color(1, 0.1, 0.05), 0.0, 0.3)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.08, 0.04)
			m.emission_energy_multiplier = 4.0
		"emissive_white":
			m = _base(Color(1, 1, 0.95), 0.0, 0.2)
			m.emission_enabled = true
			m.emission = Color(1.0, 0.97, 0.85)
			m.emission_energy_multiplier = 3.0
		"glow_red", "glow_amber", "glow_green", "glow_blue", "glow_violet":   # lit marks that keep their colour in daylight
			var gc: Color = {"glow_red": Color(1.0, 0.07, 0.03), "glow_amber": Color(1.0, 0.45, 0.04), "glow_green": Color(0.12, 1.0, 0.25),
				"glow_blue": Color(0.08, 0.45, 1.0), "glow_violet": Color(0.55, 0.15, 1.0)}[zone]
			m = _base(gc, 0.0, 0.4)
			m.emission_enabled = true
			m.emission = gc
			m.emission_energy_multiplier = 0.9
		"paint_red", "paint_orange", "paint_yellow", "paint_green", "paint_blue":
			m = _base({"paint_red": Color("#a3211a"), "paint_orange": Color("#c8571a"), "paint_yellow": Color("#c99a1e"),
				"paint_green": Color("#3f6b3a"), "paint_blue": Color("#2a5688")}[zone], 0.0, 0.5)
			_grain(m, "fine", 0.6, 60.0)
			m.roughness_texture = null
		"nickel":        # satin nickel plate for large bright surfaces
			m = _base(Color("#9a978f"), 0.95, 0.4)
			_grain(m, "fine", 0.5, 70.0)
		"copper":
			m = _base(Color("#b0643a"), 1.0, 0.32)
		"ivory":         # bone, horn and pearl
			m = _base(Color("#a89a78"), 0.0, 0.42)
			m.clearcoat = 0.3
			_grain(m, "wood", 0.6, 14.0)
			m.roughness_texture = null
		"fabric":        # webbing, cord and pads
			m = _base(Color("#4a4a3c"), 0.0, 0.95)
			_grain(m, "stipple", 5.0, 110.0)
			m.roughness_texture = null
		"leather":
			m = _base(Color("#5a3820"), 0.0, 0.62)
			_grain(m, "stipple", 3.0, 45.0)
			m.roughness_texture = null
		"screen":        # small display glass
			m = _base(Color(0.02, 0.05, 0.05), 0.2, 0.08)
			m.emission_enabled = true
			m.emission = Color(0.05, 0.35, 0.3)
			m.emission_energy_multiplier = 0.25
		"mark_white":    # painted index marks
			m = _base(Color("#d8d8d0"), 0.0, 0.7)
		"hole":          # dark recess
			m = _base(Color("#020203"), 0.0, 1.0)
			m.metallic_specular = 0.05
		_:
			m = _base(Color("#ff00ff"), 0.0, 0.5)
	_cache[key] = m
	return m

static func clear_cache() -> void:
	_cache.clear()
