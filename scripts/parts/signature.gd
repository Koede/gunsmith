class_name PartSignature
extends RefCounted
## Signature parts: distinct-looking alternatives (helix flutes, cooling jacket, cage and hex devices, walnut furniture,
## skeleton and honeycomb shapes, quad-stack and clear magazines). Each builder keeps the same anchors and mount
## conventions as the regular part of its category, so they swap freely. Dispatched from the category builders.

const BORE := 0.0029

static func has(variant: String) -> bool:
	return variant in ["b14_helix", "b12_jacket", "mz_kraken", "mz_lantern", "mz_hex", "st_thumb", "st_spine",
		"g_walnut", "g_lattice", "hg_walnut", "hg_hive", "m_coffin", "m_clear"]

static func build(variant: String, b: ModelBuilder) -> void:
	match variant:
		"b14_helix": _helix_barrel(b)
		"b12_jacket": _jacket_barrel(b)
		"mz_kraken": _kraken(b)
		"mz_lantern": _lantern(b)
		"mz_hex": _hex_can(b)
		"st_thumb": _thumbhole_stock(b)
		"st_spine": _spine_stock(b)
		"g_walnut": _walnut_grip(b)
		"g_lattice": _lattice_grip(b)
		"hg_walnut": _walnut_guard(b)
		"hg_hive": _hive_guard(b)
		"m_coffin": _coffin_mag(b)
		"m_clear": _clear_mag(b)

# ---------------------------------------------------------------- barrels

static func _barrel_core(b: ModelBuilder, prof: Array, L: float, gas_x: float, gas_r: float) -> void:
	var m := b.mb("metal")
	var pts := PackedVector2Array()
	for a in prof:
		pts.append(Vector2(a[0], a[1]))
	pts.append(Vector2(L, BORE))
	pts.append(Vector2(-0.022, BORE))
	m.add_lathe(pts, 44, Transform3D.IDENTITY, 50.0)
	var st := b.mb("steel_dark")
	for i in 8:
		st.add_box(Vector3(0.0075, 0.0024, 0.0050), 0.0006, Kit.radial(-0.0115, 45.0 * i, 0.0108))
	for i in 12:
		st.add_box(Vector3(0.0026, 0.0010, 0.0034), 0.0003, Kit.radial(0.0085, 30.0 * i, 0.0150))
	st.add_cyl(0.0152, -0.004, 0.0, Transform3D.IDENTITY, 0.0008, 36)
	st.add_cyl(gas_r + 0.0042, gas_x - 0.011, gas_x + 0.011, Transform3D.IDENTITY, 0.0015, 32)
	st.add_cyl(0.0023, 0.012, gas_x - 0.008, Kit.at(Vector3(0, gas_r + 0.0012, 0)), 0.0005, 14)
	for i in 2:
		Kit.hex_bolt(st, Vector3(gas_x + (i - 0.5) * 0.010, 0.0, gas_r + 0.0046), Vector3(0, 1, 0), 0.0016)
	Kit.thread(m, L - 0.024, L - 0.002, 0.0066, 0.0012, 0.0005)
	b.mb("steel_bright").add_tube(0.0066, BORE + 0.0004, L - 0.0010, L, Transform3D.IDENTITY, 40, 0.0003)
	for i in 6:
		st.add_box(Vector3(0.020, 0.0006, 0.0013), 0.0002, Kit.radial(L - 0.0105, 60.0 * i, BORE - 0.0001))
	b.anchor_at("mount", Vector3.ZERO)
	b.anchor_at("slot:muzzle", Vector3(L, 0, 0))
	b.meta["length"] = L

static func _helix_barrel(b: ModelBuilder) -> void:
	# 14-inch barrel with six spiral flutes running a half turn along the exposed length
	var L := 0.356
	var r := 0.0118
	_barrel_core(b, [[-0.022, 0.0105], [-0.0005, 0.0105], [0.0, 0.0148], [0.017, 0.0148], [0.017, 0.0132], [0.10, 0.0132], [0.12, r], [0.330, r], [0.334, 0.0066], [L, 0.0066]], L, 0.24, r)
	var st := b.mb("steel_dark")
	var segs := int(lerpf(10.0, 44.0, b.q))
	var x0 := 0.128
	var x1 := 0.326
	var turn := 180.0
	for f in 6:
		for k in segs:
			var t := (k + 0.5) / segs
			var x := lerpf(x0, x1, t)
			if absf(x - 0.24) < 0.013:
				continue
			var ang := f * 60.0 + t * turn
			var seg_len := (x1 - x0) / segs * 1.08
			var twist := atan2(deg_to_rad(turn) * r, x1 - x0)
			var xf := Kit.radial(x, ang, r) * Transform3D(Basis(Vector3.UP, twist), Vector3.ZERO)
			st.add_box(Vector3(seg_len / cos(twist), 0.0007, 0.0030), 0.0002, xf)
	# polished crown band and a laser-etched legend near the shoulder
	b.mb("steel_bright").add_cyl(0.0120, 0.330, 0.3315, Transform3D.IDENTITY, 0.0003, 40)
	Kit.ticks(b.mb("mark_white"), 0.022, 0.07, 0.0132, 8, -35.0, 4)

static func _jacket_barrel(b: ModelBuilder) -> void:
	# 12-inch barrel wearing a perforated cooling jacket over its forward third
	var L := 0.305
	var r := 0.0105
	_barrel_core(b, [[-0.022, 0.0105], [-0.0005, 0.0105], [0.0, 0.0148], [0.017, 0.0148], [0.017, 0.0128], [0.09, 0.0128], [0.105, r], [0.282, r], [0.282, 0.0066], [L, 0.0066]], L, 0.17, r)
	var jx0 := 0.205
	var jx1 := 0.280
	b.mb("metal").add_tube(0.0168, 0.0152, jx0, jx1, Transform3D.IDENTITY, 48, 0.0004)
	var st := b.mb("steel_dark")
	st.add_tube(0.0176, 0.0106, jx0 - 0.006, jx0 + 0.002, Transform3D.IDENTITY, 48, 0.0006)
	st.add_tube(0.0176, 0.0106, jx1 - 0.002, jx1 + 0.006, Transform3D.IDENTITY, 48, 0.0006)
	for i in 2:
		Kit.hex_bolt(st, Vector3(jx0 - 0.002 + i * (jx1 - jx0 + 0.004), 0.0, 0.0176), Vector3(0, 0, 1), 0.0016)
	# rows of round vent holes, staggered
	var hole := b.mb("hole")
	var cols := 8
	for row in 3:
		for c in 12:
			var ang := c * 30.0 + (15.0 if row % 2 == 1 else 0.0)
			var x := jx0 + 0.012 + row * 0.022
			var xf := Kit.radial(x, ang, 0.01675) * Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3.ZERO)
			hole.add_cyl(0.0034, -0.0002, 0.0004, xf, 0.0002, cols + 4)
	b.mb("steel_bright").add_torus(0.0172, 0.0005, jx1 + 0.006, Transform3D.IDENTITY, 48, 6)

# ---------------------------------------------------------------- muzzle devices

static func _kraken(b: ModelBuilder) -> void:
	# three-chamber compensator with big side windows, top jets and a six-tooth breaching crown
	b.anchor_at("mount", Vector3.ZERO)
	var m := b.mb("metal")
	var dk := b.mb("hole")
	m.add_lathe(PackedVector2Array([Vector2(-0.001, 0.0066), Vector2(-0.001, 0.0130), Vector2(0.004, 0.0145), Vector2(0.060, 0.0145),
		Vector2(0.064, 0.0135), Vector2(0.064, 0.0072), Vector2(0.0, 0.0072), Vector2(0.0, 0.0066)]), 48, Transform3D.IDENTITY, 50.0)
	for k in 3:
		var cx := 0.019 + k * 0.0145
		for s in [90.0, -90.0]:
			dk.add_box(Vector3(0.0105, 0.0014, 0.0150), 0.0030, Kit.radial(cx, s, 0.0143))
		for j in 2:
			dk.add_cyl(0.0016, -0.0002, 0.0006, Kit.radial(cx + (j - 0.5) * 0.006, 0.0, 0.0143) * Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3.ZERO), 0.0002, 10)
	# windows reveal baffles inside
	var st := b.mb("steel_dark")
	for k in 3:
		st.add_tube(0.0125, 0.0045, 0.0125 + k * 0.0145, 0.0140 + k * 0.0145, Transform3D.IDENTITY, 32)
	for i in 6:
		var a := i * 60.0
		m.add_box(Vector3(0.0070, 0.0040, 0.0052), 0.0008, Kit.radial(0.0665, a, 0.0108))
	st.add_cyl(0.0150, -0.0065, -0.0010, Transform3D.IDENTITY, 0.0006, 6)
	Kit.ticks(b.mb("mark_white"), 0.004, 0.010, 0.0146, 3, 0.0, 3)
	b.meta["suppressor"] = false

static func _lantern(b: ModelBuilder) -> void:
	# open cage flash hider: rear collar, four thin tines and a front ring, with the bore cone visible through the cage
	b.anchor_at("mount", Vector3.ZERO)
	var m := b.mb("metal")
	m.add_lathe(PackedVector2Array([Vector2(-0.001, 0.0066), Vector2(-0.001, 0.0118), Vector2(0.003, 0.0124), Vector2(0.016, 0.0124),
		Vector2(0.018, 0.0110), Vector2(0.018, 0.0072), Vector2(0.0, 0.0072), Vector2(0.0, 0.0066)]), 40, Transform3D.IDENTITY, 50.0)
	m.add_tube(0.0128, 0.0102, 0.056, 0.064, Transform3D.IDENTITY, 40, 0.0006)
	for i in 4:
		var a := 45.0 + i * 90.0
		m.add_box(Vector3(0.040, 0.0026, 0.0034), 0.0008, Kit.radial(0.037, a, 0.0114))
	b.mb("steel_dark").add_cyl(0.0068, 0.018, 0.030, Transform3D.IDENTITY, 0.0004, 28, 0.0042)
	b.mb("hole").add_cyl(0.0040, 0.0295, 0.0300, Transform3D.IDENTITY, 0.0, 20)
	for s in [-1.0, 1.0]:
		b.mb("steel_dark").add_box(Vector3(0.0075, 0.0004, 0.010), 0.0001, Transform3D(Basis.IDENTITY, Vector3(0.008, 0.0, s * 0.0123)))
	b.meta["suppressor"] = false

static func _hex_can(b: ModelBuilder) -> void:
	# hexagonal-section suppressor with machined flats, pocket rows and a ported end cap
	b.anchor_at("mount", Vector3.ZERO)
	var m := b.mb("metal")
	var L := 0.165
	var hexp := MeshBuilder.rounded_poly(Kit.ngon(0.0245, 6, 30.0), 0.0035, 4)
	m.add_extrude(hexp, L - 0.024, 0.0018, Kit.extrude_along_x(0.020 + (L - 0.024) * 0.5), 3)
	var st := b.mb("steel_dark")
	st.add_cyl(0.0140, -0.001, 0.020, Transform3D.IDENTITY, 0.0008, 6)
	Kit.thread(st, 0.002, 0.016, 0.0125, 0.0012, 0.0006)
	st.add_cyl(0.0200, L - 0.004, L, Transform3D.IDENTITY, 0.0012, 6)
	var dk := b.mb("hole")
	dk.add_cyl(0.0042, L, L + 0.0002, Transform3D.IDENTITY, 0.0, 20)
	for i in 6:
		var a := TAU * (i + 0.5) / 6.0
		dk.add_cyl(0.0016, L, L + 0.0003, Transform3D(Basis.IDENTITY, Vector3(0, cos(a) * 0.0120, sin(a) * 0.0120)), 0.0, 10)
	# each flat: two long pockets and a serial strip on one face
	var apothem := 0.0245 * cos(PI / 6.0)
	for f in 6:
		var ang := f * 60.0
		for k in 2:
			dk.add_box(Vector3(0.050, 0.0005, 0.0070), 0.0020, Kit.radial(0.052 + k * 0.060, ang, apothem + 0.00005))
	var mk := b.mb("mark_white")
	for i in 9:
		mk.add_box(Vector3(0.0026 if i % 3 != 2 else 0.0012, 0.0003, 0.0020), 0.0001, Kit.radial(0.110 + i * 0.0026, 60.0, apothem + 0.0002))
	b.meta["suppressor"] = true

# ---------------------------------------------------------------- stocks

static func _tube(b: ModelBuilder, x0: float, x1: float, r: float = 0.0188) -> void:
	b.mb("alu").add_tube(r, r - 0.0028, x1, x0, Transform3D.IDENTITY, 44, 0.0008)
	b.mb("steel_dark").add_cyl(r + 0.0022, x0 - 0.0155, x0 - 0.0015, Transform3D.IDENTITY, 0.0012, 44)
	Kit.ribs(b.mb("steel_dark"), x0 - 0.014, x0 - 0.0025, 6, r + 0.0022, 0.0009, 0.0007)

static func _thumbhole_stock(b: ModelBuilder) -> void:
	# walnut thumbhole stock: a comb beam on top, a toe beam below, joined by a front web and the butt,
	# leaving an open thumbhole. Checkered panels, a brass inlay and a ventilated recoil pad.
	b.anchor_at("mount", Vector3.ZERO)
	_tube(b, 0.0, -0.040)
	var wood := b.mb("wood")
	var comb: Array = [Vector3(-0.030, 0.004, 0), Vector3(-0.10, 0.010, 0), Vector3(-0.20, 0.012, 0), Vector3(-0.30, 0.006, 0)]
	var sc := func(t: float) -> Vector3: return Vector3(1.0, lerpf(1.0, 1.15, t), lerpf(0.85, 1.0, t))
	wood.add_sweep(MeshBuilder.rounded_rect(0.030, 0.040, 0.012, 5), MeshBuilder.path_frames(comb, 7, sc), true)
	var toe: Array = [Vector3(-0.034, -0.032, 0), Vector3(-0.07, -0.058, 0), Vector3(-0.15, -0.066, 0), Vector3(-0.24, -0.070, 0), Vector3(-0.30, -0.074, 0)]
	var sc2 := func(t: float) -> Vector3: return Vector3(1.0, lerpf(1.25, 0.95, t), lerpf(1.0, 0.95, t))
	wood.add_sweep(MeshBuilder.rounded_rect(0.024, 0.036, 0.010, 5), MeshBuilder.path_frames(toe, 7, sc2), true)
	# front web (around the tube end) and rear web joining both beams
	wood.add_box(Vector3(0.034, 0.050, 0.038), 0.012, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-20.0)), Vector3(-0.040, -0.014, 0)))
	wood.add_box(Vector3(0.090, 0.090, 0.036), 0.016, Transform3D(Basis.IDENTITY, Vector3(-0.262, -0.032, 0)))
	for s in [-1.0, 1.0]:
		Kit.stipple(b.mb("wood"), Vector3(-0.075, -0.050, s * 0.0185), 0.030, 0.020, 0.0026, 12.0, s < 0.0, 0.0008)
		b.mb("brass").add_box(Vector3(0.016, 0.006, 0.0008), 0.0012, Transform3D(Basis.IDENTITY, Vector3(-0.235, -0.010, s * 0.0185)))
		Kit.screw(b.mb("steel_dark"), Vector3(-0.300, -0.020, s * 0.0170), Vector3(0, 0, s), 0.0018)
	# recoil pad with spacer line and vent slots
	b.mb("steel_dark").add_box(Vector3(0.0018, 0.125, 0.037), 0.0008, Transform3D(Basis.IDENTITY, Vector3(-0.3075, -0.034, 0)))
	b.mb("rubber").add_box(Vector3(0.016, 0.127, 0.039), 0.0045, Transform3D(Basis.IDENTITY, Vector3(-0.3165, -0.034, 0)))
	for i in 5:
		for s in [-1.0, 1.0]:
			b.mb("hole").add_box(Vector3(0.010, 0.010, 0.0008), 0.0025, Transform3D(Basis.IDENTITY, Vector3(-0.3165, -0.084 + i * 0.025, s * 0.0196)))
	b.mb("steel_dark").add_torus(0.0055, 0.0012, 0.0, Kit.along_z(Vector3(-0.25, -0.092, 0.0)), 24, 8)

static func _spine_stock(b: ModelBuilder) -> void:
	# precision "spine" stock: a single flat bar off the tube, an adjustable cheek piece on twin posts,
	# a height-adjustable butt plate on a rail, and a knurled monopod leg under the toe.
	b.anchor_at("mount", Vector3.ZERO)
	_tube(b, 0.0, -0.090)
	var alu := b.mb("alu")
	var st := b.mb("steel_dark")
	alu.add_box(Vector3(0.230, 0.024, 0.014), 0.0040, Transform3D(Basis.IDENTITY, Vector3(-0.170, -0.006, 0)))
	for i in 5:
		b.mb("hole").add_box(Vector3(0.026, 0.012, 0.0005), 0.0040, Transform3D(Basis.IDENTITY, Vector3(-0.100 - i * 0.034, -0.006, 0.0071)))
		b.mb("hole").add_box(Vector3(0.026, 0.012, 0.0005), 0.0040, Transform3D(Basis.IDENTITY, Vector3(-0.100 - i * 0.034, -0.006, -0.0071)))
	# cheek piece on two posts with a locking knob
	for px in [-0.135, -0.205]:
		st.add_cyl(0.0032, 0.0, 0.030, Kit.along_y(Vector3(px, 0.006, 0)), 0.0005, 14)
	alu.add_box(Vector3(0.120, 0.012, 0.030), 0.0050, Transform3D(Basis.IDENTITY, Vector3(-0.170, 0.040, 0)))
	b.mb("rubber").add_box(Vector3(0.100, 0.0025, 0.024), 0.0010, Transform3D(Basis.IDENTITY, Vector3(-0.170, 0.0465, 0)))
	st.add_cyl(0.0062, 0.0, 0.0050, Kit.along_z(Vector3(-0.170, 0.016, 0.0072)), 0.0010, 20)
	Kit.ribs(st, 0.0004, 0.0046, 5, 0.0062, 0.0008, 0.0005, Kit.along_z(Vector3(-0.170, 0.016, 0.0072)))
	# butt plate on a vertical rail
	alu.add_box(Vector3(0.012, 0.110, 0.016), 0.0030, Transform3D(Basis.IDENTITY, Vector3(-0.290, -0.012, 0)))
	for i in 9:
		st.add_box(Vector3(0.0030, 0.0040, 0.018), 0.0008, Transform3D(Basis.IDENTITY, Vector3(-0.2855, -0.060 + i * 0.012, 0)))
	alu.add_box(Vector3(0.016, 0.120, 0.040), 0.0035, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-3.0)), Vector3(-0.300, -0.010, 0)))
	b.mb("rubber").add_box(Vector3(0.010, 0.116, 0.038), 0.0030, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-3.0)), Vector3(-0.311, -0.010, 0)))
	# monopod leg: collar, knurled screw leg and a rubber foot
	st.add_cyl(0.0085, 0.0, 0.012, Kit.along_y(Vector3(-0.245, -0.017, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0010, 24)
	st.add_cyl(0.0050, 0.0, 0.034, Kit.along_y(Vector3(-0.245, -0.029, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0005, 18)
	Kit.ribs(st, 0.002, 0.030, 10, 0.0050, 0.0010, 0.0005, Kit.along_y(Vector3(-0.245, -0.029, 0)).rotated_local(Vector3(0, 0, 1), PI))
	b.mb("rubber").add_cyl(0.0080, 0.0, 0.0060, Kit.along_y(Vector3(-0.245, -0.063, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0025, 24)
	for s in [-1.0, 1.0]:
		Kit.hex_bolt(st, Vector3(-0.080, -0.006, s * 0.0071), Vector3(0, 0, s), 0.0018)

# ---------------------------------------------------------------- grips

static func _grip_top(b: ModelBuilder) -> void:
	b.anchor_at("mount", Vector3.ZERO)
	b.mb("polymer").add_box(Vector3(0.036, 0.008, 0.034), 0.0026, Transform3D(Basis.IDENTITY, Vector3(-0.0005, -0.004, 0)))
	b.mb("steel_dark").add_cyl(0.0028, 0.0, 0.0012, Kit.along_y(Vector3(-0.002, 0.0, 0.0)), 0.0003, 12)

static func _walnut_grip(b: ModelBuilder) -> void:
	# walnut target grip: fuller palm swell, a palm shelf at the heel and fine checkering on both sides
	_grip_top(b)
	var path: Array = [Vector3(0.0, -0.002, 0), Vector3(-0.010, -0.040, 0), Vector3(-0.022, -0.086, 0), Vector3(-0.030, -0.116, 0)]
	var sc := func(t: float) -> Vector3: return Vector3(1.0, 1.0 + 0.16 * sin(t * PI * 0.9), 1.0 + 0.16 * sin(t * PI))
	b.mb("wood").add_sweep(MeshBuilder.rounded_rect(0.034, 0.031, 0.012, 5), MeshBuilder.path_frames(path, 8, sc), true)
	# palm shelf
	b.mb("wood").add_box(Vector3(0.056, 0.008, 0.044), 0.0035, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-12.0)), Vector3(-0.036, -0.120, 0)))
	for s in [-1.0, 1.0]:
		var c := Vector3(-0.018, -0.066, s * 0.0185)
		Kit.stipple(b.mb("wood"), c, 0.016, 0.046, 0.0022, -14.0, s < 0.0, 0.0007)
		# checkering border
		for e in [-1.0, 1.0]:
			b.mb("hole").add_box(Vector3(0.0006, 0.050, 0.0003), 0.0001, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-14.0)), c + Basis(Vector3(0, 0, 1), deg_to_rad(-14.0)) * Vector3(e * 0.0095, 0, 0)))
		b.mb("brass").add_cyl(0.0036, 0.0, 0.0008, Transform3D(Basis(Vector3.UP, -PI * 0.5 * s), Vector3(-0.026, -0.098, s * 0.0185)), 0.0003, 20)
	b.mb("steel_dark").add_cyl(0.0032, 0.0, 0.0014, Kit.along_y(Vector3(-0.036, -0.1245, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0004, 14)

static func _lattice_grip(b: ModelBuilder) -> void:
	# skeleton grip: open frame of front strap, back strap and three cross webs, with a rubber backstrap insert
	_grip_top(b)
	var m := b.mb("metal")
	var prof := MeshBuilder.rounded_rect(0.0075, 0.026, 0.0030, 4)
	var front: Array = [Vector3(0.010, -0.004, 0), Vector3(0.002, -0.045, 0), Vector3(-0.012, -0.090, 0), Vector3(-0.020, -0.116, 0)]
	var back: Array = [Vector3(-0.016, -0.004, 0), Vector3(-0.026, -0.040, 0), Vector3(-0.042, -0.086, 0), Vector3(-0.052, -0.112, 0)]
	m.add_sweep(prof, MeshBuilder.path_frames(front, 7), true)
	m.add_sweep(prof, MeshBuilder.path_frames(back, 7), true)
	for t in [0.32, 0.62, 0.98]:
		var pf := _lerp_path(front, t)
		var pb := _lerp_path(back, t)
		var mid := (pf + pb) * 0.5
		var ang := atan2(pf.y - pb.y, pf.x - pb.x)
		m.add_box(Vector3(pf.distance_to(pb), 0.0060, 0.024), 0.0022, Transform3D(Basis(Vector3(0, 0, 1), ang), mid))
	b.mb("rubber").add_sweep(MeshBuilder.rounded_rect(0.0030, 0.020, 0.0012, 3), MeshBuilder.path_frames([Vector3(-0.0205, -0.010, 0), Vector3(-0.030, -0.045, 0), Vector3(-0.046, -0.090, 0)], 6), true)
	for i in 3:
		Kit.hex_bolt(b.mb("steel_dark"), _lerp_path(front, 0.2 + i * 0.3) + Vector3(0, 0, 0.0130), Vector3(0, 0, 1), 0.0016)

static func _lerp_path(path: Array, t: float) -> Vector3:
	var f := t * (path.size() - 1)
	var i := clampi(int(floor(f)), 0, path.size() - 2)
	return (path[i] as Vector3).lerp(path[i + 1], f - i)

# ---------------------------------------------------------------- handguards

static func _guard_slots(b: ModelBuilder, L: float, r_out: float, bottom: bool, top_y: float) -> void:
	b.anchor_at("mount", Vector3.ZERO)
	if bottom:
		b.anchor("slot:underbarrel", Transform3D(Basis(Vector3.RIGHT, PI), Vector3(L * 0.62, -r_out - 0.0042, 0)))
	b.anchor_at("slot:front_sight", Vector3(L - 0.022, top_y, 0))
	b.meta["length"] = L

static func _walnut_guard(b: ModelBuilder) -> void:
	# classic walnut guard: two half-shells split at the sides, steel bands front and rear, vent holes on top
	var L := 0.180
	var r := 0.0225
	var st := b.mb("steel_dark")
	st.add_cyl(0.0258, 0.0, 0.0050, Transform3D.IDENTITY, 0.001, 48)
	b.mb("wood").add_lathe(PackedVector2Array([Vector2(0.004, 0.0), Vector2(0.004, 0.0200), Vector2(0.010, r), Vector2(L - 0.016, r),
		Vector2(L - 0.006, 0.0200), Vector2(L - 0.006, 0.0)]), 56, Transform3D.IDENTITY, 50.0)
	for s in [-1.0, 1.0]:
		b.mb("hole").add_box(Vector3(L - 0.022, 0.0005, 0.0008), 0.0002, Transform3D(Basis.IDENTITY, Vector3(L * 0.5, 0.0, s * (r + 0.0001))))
	st.add_tube(0.0236, 0.0200, 0.040, 0.050, Transform3D.IDENTITY, 48, 0.0006)
	st.add_tube(0.0236, 0.0170, L - 0.012, L, Transform3D.IDENTITY, 48, 0.0006)
	Kit.screw(st, Vector3(0.045, -0.0236, 0.0), Vector3(0, -1, 0), 0.0018)
	for i in 6:
		for row in 2:
			var a := (row - 0.5) * 34.0
			b.mb("hole").add_cyl(0.0024, -0.0002, 0.0004, Kit.radial(0.065 + i * 0.016, a, r) * Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3.ZERO), 0.0002, 12)
	# sling swivel stud underneath
	st.add_cyl(0.0035, 0.0, 0.006, Kit.along_y(Vector3(L * 0.6, -r - 0.004, 0)), 0.0006, 14)
	st.add_torus(0.0060, 0.0011, 0.0, Kit.along_z(Vector3(L * 0.6, -r - 0.012, 0)), 24, 6)
	_guard_slots(b, L, r, false, 0.0225)

static func _hive_guard(b: ModelBuilder) -> void:
	# free-float guard with a honeycomb cut pattern: dark hex windows with raised hex rims, top rail continues the receiver's
	var L := 0.250
	var ro := 0.0250
	var m := b.mb("alu")
	var shell := MeshBuilder.rounded_poly(Kit.ngon(ro / cos(PI / 8.0), 8, 22.5), 0.0028, 4)
	m.add_extrude(shell, L, 0.0022, Kit.extrude_along_x(L * 0.5 + 0.006), 3)
	m.add_cyl(0.0262, 0.0, 0.012, Transform3D.IDENTITY, 0.0014, 44)
	Kit.rail_top(m, 0.0, L + 0.012, 0.0255, 0.0215)
	var dk := b.mb("hole")
	var st := b.mb("steel_dark")
	var apothem := ro
	var hexw := 0.0090
	for face in [-90.0, -45.0, 45.0, 90.0, 135.0, -135.0, 180.0]:
		for i in 11:
			for j in 2:
				var x := 0.030 + i * 0.019 + (0.0095 if j == 1 else 0.0)
				if x > L - 0.012:
					continue
				var off := (j - 0.5) * 0.0060
				var basis := Basis(Vector3.RIGHT, deg_to_rad(face))
				var pos := basis * Vector3(x, apothem + 0.0001, off)
				pos.x = x
				var hx := MeshBuilder.rounded_poly(Kit.ngon(hexw * 0.5, 6, 0.0), 0.0006, 2)
				dk.add_extrude(hx, 0.0006, 0.0001, Transform3D(basis * Basis(Vector3.RIGHT, -PI * 0.5), pos), 1)
	st.add_cyl(0.0273, L + 0.001, L + 0.012, Transform3D.IDENTITY, 0.0012, 44)
	for i in 6:
		var a := i * 60.0 + 30.0
		Kit.hex_bolt(st, Kit.radial(L + 0.0065, a, 0.0273).origin, Kit.radial(L, a, 1.0).origin - Vector3(L, 0, 0), 0.0015)
	_guard_slots(b, L + 0.012, ro, true, 0.0297)

# ---------------------------------------------------------------- magazines

static func _coffin_mag(b: ModelBuilder) -> void:
	# quad-stack 50: the body swells sideways below the magwell into a wide "coffin" section
	b.anchor_at("mount", Vector3.ZERO)
	var W := 0.0335
	var D := 0.032
	var path: Array = [Vector3(0, 0.062, 0), Vector3(0, 0.0, 0), Vector3(0.002, -0.06, 0), Vector3(0.006, -0.130, 0)]
	var sc := func(t: float) -> Vector3:
		var swell := smoothstep(0.28, 0.48, t)
		return Vector3(1.0, 1.0 + 0.05 * swell, 1.0 + 0.62 * swell)
	b.mb("polymer").add_sweep(MeshBuilder.rounded_rect(D, W, 0.0042, 4), MeshBuilder.path_frames(path, 8, sc), true)
	b.mb("steel_dark").add_box(Vector3(D + 0.0016, 0.012, W + 0.0016), 0.0014, Transform3D(Basis.IDENTITY, Vector3(0, 0.058, 0)))
	b.mb("polymer").add_box(Vector3(D + 0.006, 0.007, W * 1.62 + 0.004), 0.0025, Transform3D(Basis.IDENTITY, Vector3(0.006, -0.1335, 0)))
	Kit.stipple(b.mb("rubber"), Vector3(0.006, -0.1371, 0.0), D, W * 1.5, 0.0032)
	# side ribs on the swell and paint ticks
	for i in 7:
		for s in [-1.0, 1.0]:
			b.mb("polymer").add_box(Vector3(D * 0.55, 0.0022, 0.0012), 0.0006, Transform3D(Basis.IDENTITY, Vector3(0.004, -0.050 - i * 0.011, s * (W * 0.81 + 0.0004))))
	for i in 5:
		b.mb("mark_white").add_box(Vector3(0.0036 if i % 2 == 0 else 0.0022, 0.0006, 0.0003), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-D * 0.28, -0.012 - i * 0.008, W * 0.5 + 0.0012)))
	b.mb("brass").add_lathe(PackedVector2Array([Vector2(0, 0), Vector2(0, 0.0049), Vector2(0.027, 0.0046), Vector2(0.0315, 0.0033), Vector2(0.0345, 0.0029), Vector2(0.0345, 0.0)]), 16, Transform3D(Basis.IDENTITY, Vector3(-0.0165, 0.040, -0.0045)), 50.0)
	b.mb("steel_bright").add_lathe(PackedVector2Array([Vector2(0.0345, 0.0), Vector2(0.0345, 0.0029), Vector2(0.043, 0.0029), Vector2(0.0485, 0.0019), Vector2(0.0525, 0.0)]), 16, Transform3D(Basis.IDENTITY, Vector3(-0.0165, 0.040, -0.0045)), 50.0)
	b.meta["rounds"] = 50

static func _clear_mag(b: ModelBuilder) -> void:
	# clear-body 30: a smoked transparent shell over a visible column of staggered rounds, polymer spine and baseplate
	b.anchor_at("mount", Vector3.ZERO)
	var W := 0.0335
	var D := 0.032
	var path: Array = [Vector3(-0.001, 0.062, 0), Vector3(-0.001, 0.0, 0), Vector3(0.004, -0.060, 0), Vector3(0.017, -0.118, 0), Vector3(0.030, -0.150, 0)]
	b.mb("glass").add_sweep(MeshBuilder.rounded_rect(D, W, 0.0042, 4), MeshBuilder.path_frames(path, 8), true)
	b.mb("steel_dark").add_box(Vector3(D + 0.0016, 0.012, W + 0.0016), 0.0014, Transform3D(Basis.IDENTITY, Vector3(0, 0.058, 0)))
	# polymer front and rear spines
	for e in [-1.0, 1.0]:
		var sp: Array = []
		for v in path:
			sp.append(v + Vector3(e * (D * 0.5 - 0.0012), 0, 0))
		b.mb("polymer").add_sweep(MeshBuilder.rounded_rect(0.0032, W + 0.0008, 0.0012, 3), MeshBuilder.path_frames(sp, 8), true)
	var end: Vector3 = path[path.size() - 1]
	b.mb("polymer").add_box(Vector3(D + 0.004, 0.006, W + 0.003), 0.002, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-22.0)), Vector3(end.x + 0.0016, end.y - 0.001, 0)))
	# the round column: 14 visible rounds staggered left/right along the curve
	for k in 14:
		var t := 0.06 + k * 0.058
		var f := t * (path.size() - 1)
		var i := clampi(int(floor(f)), 0, path.size() - 2)
		var pos: Vector3 = (path[i] as Vector3).lerp(path[i + 1], f - i)
		var d: Vector3 = path[i + 1] - path[i]
		var ang := atan2(d.x, -d.y)
		# game-scale rounds shortened to sit inside the clear shell
		var xf := Transform3D(Basis(Vector3(0, 0, 1), ang) * Basis.from_scale(Vector3(0.56, 1.0, 1.0)), pos + Basis(Vector3(0, 0, 1), ang) * Vector3(-0.0145, 0.0, 0.0) + Vector3(0, 0, (-0.0045 if k % 2 == 0 else 0.0045)))
		b.mb("brass").add_lathe(PackedVector2Array([Vector2(0, 0), Vector2(0, 0.0049), Vector2(0.027, 0.0046), Vector2(0.0315, 0.0033), Vector2(0.0345, 0.0029), Vector2(0.0345, 0.0)]), 12, xf, 50.0)
		b.mb("steel_bright").add_lathe(PackedVector2Array([Vector2(0.0345, 0.0), Vector2(0.0345, 0.0029), Vector2(0.043, 0.0029), Vector2(0.0485, 0.0019), Vector2(0.0525, 0.0)]), 12, xf, 50.0)
	# follower at the bottom of the stack
	b.mb("polymer").add_box(Vector3(D - 0.007, 0.004, W - 0.009), 0.0012, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-18.0)), Vector3(0.016, -0.118, 0)))
	b.meta["rounds"] = 30
