class_name PartOptic
extends RefCounted
## Optics and iron sights. Mount is the rail contact plane at y=0 (centred on the rail). Optical axis is along +X.

static func _clamp_base(b: ModelBuilder, x0: float, x1: float, height: float = 0.008, w: float = 0.0262) -> void:
	var m := b.mb("alu")
	m.add_box(Vector3(x1 - x0, height, w), 0.0016, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, height * 0.5, 0)))
	# clamp jaws below the base grip the rail flanks; cross bolt and nut
	for s in [-1.0, 1.0]:
		m.add_box(Vector3(x1 - x0 - 0.004, 0.0035, 0.0032), 0.0007, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, -0.0006, s * 0.0116)))
	Kit.pin(b.mb("steel_dark"), Vector3((x0 + x1) * 0.5, 0.0035, 0.0), 0.0023, w + 0.002)

static func _knurled_cap(b: ModelBuilder, pos: Vector3, r: float, h: float, dir_up: bool = true, rot_z90: bool = false) -> void:
	# turret cap on top (up) or on the side (+Z)
	var xf := Kit.along_y(pos) if not rot_z90 else Kit.along_z(pos)
	b.mb("steel_dark").add_cyl(r, 0.0, h, xf, 0.0008, 28)
	var ribs := 16
	for i in ribs:
		var a := TAU * float(i) / ribs
		var basis := xf.basis * Basis(Vector3.RIGHT, a)
		b.mb("steel_dark").add_box(Vector3(h * 0.7, 0.0011, 0.0011), 0.0003, Transform3D(basis, xf.origin + basis * Vector3(h * 0.42, r + 0.0004, 0)))

static func _cap_ticks(b: ModelBuilder, pos: Vector3, r: float, side: bool) -> void:
	# click-value ticks around a turret's skirt
	var mk := b.mb("mark_white")
	for i in 20:
		var a := TAU * i / 20.0
		var ln := 0.0026 if i % 5 == 0 else 0.0015
		var local := Vector3(cos(a) * (r + 0.00025), ln * 0.5 + 0.0006, sin(a) * (r + 0.00025))
		var bs := Basis(Vector3.UP, -a)
		if side:
			local = Vector3(local.x, local.z, local.y)
			bs = Basis(Vector3(0, 0, 1), a) * Basis(Vector3.RIGHT, PI * 0.5)
		mk.add_box(Vector3(0.0003, ln, 0.0005), 0.0001, Transform3D(bs, pos + local))

static func _bezel(b: ModelBuilder, x: float, y: float, r: float) -> void:
	# thin bright ring around a lens edge
	b.mb("steel_bright").add_torus(r, 0.0005, 0.0, Transform3D(Basis.IDENTITY, Vector3(x, y, 0)), 40, 6)

static func _flip_cap(b: ModelBuilder, x: float, y: float, r: float, facing: float) -> void:
	# flip-up lens cover, shown open (hinged up and out of the sight line)
	var bs := Basis(Vector3(0, 0, 1), deg_to_rad(-80.0 * facing))
	var hinge := Vector3(x, y + r + 0.003, 0)
	b.mb("polymer").add_tube(r + 0.0030, r + 0.0006, x - 0.004 * facing, x + 0.001 * facing, Transform3D(Basis.IDENTITY, Vector3(0, y, 0)), 36, 0.0004)
	b.mb("polymer").add_cyl(r + 0.0030, 0.0, 0.0022 * facing, Transform3D(bs, hinge + bs * Vector3(0, -(r + 0.003), 0)), 0.0006, 32)
	b.mb("polymer").add_box(Vector3(0.0040, 0.0040, 0.010), 0.001, Transform3D(Basis.IDENTITY, hinge))

static func _lens(b: ModelBuilder, x: float, y: float, r: float, facing: float, zone: String = "lens_coat") -> void:
	# disc lens; facing +1 means it faces forward (+X)
	var basis := Basis.IDENTITY if facing > 0.0 else Basis(Vector3.UP, PI)
	b.mb(zone).add_cyl(r, 0.0, 0.0009, Transform3D(basis, Vector3(x, y, 0)), 0.0003, 36)

static func _tube(b: ModelBuilder, y: float, prof: Array, zone: String = "alu", segs: int = 56) -> void:
	var pts := PackedVector2Array()
	for a in prof:
		pts.append(Vector2(a[0], a[1]))
	b.mb(zone).add_lathe(pts, segs, Transform3D(Basis.IDENTITY, Vector3(0, y, 0)), 52.0)

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	b.anchor_at("mount", Vector3.ZERO)
	var steel := b.mb("steel_dark")
	match variant:
		"reddot":
			var y := 0.0285
			_clamp_base(b, -0.026, 0.026)
			b.mb("alu").add_box(Vector3(0.040, 0.0125, 0.026), 0.003, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0125, 0)))
			# main tube with a flared hood at each end
			_tube(b, y, [[-0.034, 0.0], [-0.034, 0.0186], [-0.030, 0.0194], [-0.022, 0.0162], [0.022, 0.0162], [0.030, 0.0194], [0.034, 0.0186], [0.034, 0.0158], [-0.034, 0.0158]])
			_lens(b, 0.0325, y, 0.0158, 1.0)
			_lens(b, -0.0334, y, 0.0156, -1.0, "glass")
			# the dot: a small emissive disc seen through the rear glass
			b.mb("emissive_red").add_sphere(0.0012, Transform3D(Basis.IDENTITY, Vector3(-0.0338, y + 0.0, 0.0)), 8)
			# turrets, battery cap and brightness buttons
			_knurled_cap(b, Vector3(0.002, y + 0.0155, 0.0), 0.0062, 0.0075)
			_knurled_cap(b, Vector3(0.002, y, 0.0155), 0.0062, 0.0075, true, true)
			steel.add_cyl(0.0048, 0.0, 0.0030, Transform3D(Basis(Vector3.UP, PI), Vector3(-0.012, y, -0.0158)), 0.0006, 20)
			b.mb("mark_white").add_box(Vector3(0.0028, 0.0002, 0.0007), 0.0001, Transform3D(Basis.IDENTITY, Vector3(0.0, y + 0.0165 + 0.0073, 0.0)))
			_cap_ticks(b, Vector3(0.002, y + 0.0155, 0.0), 0.0062, false)
			_bezel(b, 0.0334, y, 0.0170)
			# battery compartment door on the left and the ambient-light sensor on top
			steel.add_box(Vector3(0.016, 0.010, 0.0012), 0.002, Transform3D(Basis.IDENTITY, Vector3(0.010, y - 0.004, -0.0168)))
			Kit.screw(steel, Vector3(0.016, y - 0.004, -0.0175), Vector3(0, 0, -1), 0.0014)
			b.mb("glass").add_cyl(0.0018, 0.0, 0.0008, Kit.along_y(Vector3(-0.016, y + 0.0160, 0.0)), 0.0002, 12)
			b.meta["reticle"] = {"type": "dot", "zoom": 1.0}
		"prism":
			var y3 := 0.0335
			_clamp_base(b, -0.034, 0.034)
			b.mb("alu").add_box(Vector3(0.060, 0.0165, 0.030), 0.004, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0165 * 0.5 + 0.004, 0)))
			# prism body: chamfered shape swept along X
			var prof := MeshBuilder.rounded_poly(PackedVector2Array([Vector2(-0.031, y3 - 0.011), Vector2(0.034, y3 - 0.016), Vector2(0.034, y3 + 0.016), Vector2(-0.031, y3 + 0.012)]), 0.004, 4)
			b.mb("alu").add_extrude(prof, 0.034, 0.0045, Transform3D.IDENTITY, 3)
			# objective barrel and rubber eyecup
			_tube(b, y3, [[0.028, 0.0], [0.028, 0.0188], [0.056, 0.0188], [0.058, 0.0172], [0.058, 0.0154], [0.028, 0.0154]])
			_lens(b, 0.0567, y3, 0.0154, 1.0)
			_tube(b, y3, [[-0.056, 0.0], [-0.056, 0.0158], [-0.050, 0.0168], [-0.031, 0.0145], [-0.031, 0.0], ], "rubber", 40)
			_lens(b, -0.0558, y3, 0.0148, -1.0, "lens_coat")
			_knurled_cap(b, Vector3(0.006, y3 + 0.0155, 0.0), 0.0062, 0.0085)
			_knurled_cap(b, Vector3(0.006, y3, 0.0165), 0.0062, 0.0085, true, true)
			# etched chevron reticle seen through the eyecup
			b.mb("emissive_red").add_box(Vector3(0.0006, 0.0050, 0.0007), 0.0002, Transform3D(Basis.IDENTITY, Vector3(-0.0548, y3 + 0.0012, 0.0)))
			_cap_ticks(b, Vector3(0.006, y3 + 0.0155, 0.0), 0.0062, false)
			_bezel(b, 0.0570, y3, 0.0170)
			_flip_cap(b, 0.058, y3, 0.0188, 1.0)
			# illumination dial and housing screws
			b.mb("steel_dark").add_cyl(0.0068, 0.0, 0.0050, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.010, y3 + 0.004, -0.0170)), 0.0008, 24)
			for i in 4:
				Kit.screw(steel, Vector3(-0.024 + i * 0.016, y3 - 0.010, 0.0172), Vector3(0, 0, 1), 0.0013)
			b.meta["reticle"] = {"type": "chevron", "zoom": 3.0}
		"scope4":
			var y4 := 0.0385
			# one-piece base with two rings
			_clamp_base(b, -0.050, 0.050, 0.009)
			for rx in [-0.038, 0.038]:
				b.mb("alu").add_box(Vector3(0.016, 0.0165, 0.026), 0.0022, Transform3D(Basis.IDENTITY, Vector3(rx, 0.0135, 0)))
				b.mb("alu").add_tube(0.0172, 0.0124, rx - 0.0065, rx + 0.0065, Transform3D(Basis.IDENTITY, Vector3(0, y4, 0)), 44, 0.0008)
				for s in [-1.0, 1.0]:
					Kit.pin(steel, Vector3(rx, y4 + 0.0155, s * 0.0158), 0.0018, 0.0, false)
					steel.add_cyl(0.0028, 0.0, 0.0034, Kit.along_y(Vector3(rx, y4 + 0.0165, s * 0.0158)), 0.0006, 14)
			_tube(b, y4, [[-0.088, 0.0], [-0.088, 0.0098], [-0.083, 0.0106], [-0.060, 0.0124], [-0.052, 0.0127], [0.030, 0.0127], [0.034, 0.0135], [0.046, 0.0188], [0.078, 0.0212], [0.080, 0.0212], [0.080, 0.0, ]], "metal")
			# eyepiece bell + rubber eyecup
			_tube(b, y4, [[-0.100, 0.0], [-0.100, 0.0180], [-0.092, 0.0188], [-0.070, 0.0170], [-0.060, 0.0136], [-0.060, 0.0, ]], "metal")
			_tube(b, y4, [[-0.1006, 0.0], [-0.1006, 0.0170], [-0.094, 0.0178], [-0.094, 0.0, ]], "rubber", 36)
			_lens(b, -0.0998, y4, 0.0156, -1.0)
			_lens(b, 0.0795, y4, 0.0194, 1.0)
			# turret housing and the two turrets with caps
			b.mb("metal").add_cyl(0.0156, -0.013, 0.013, Kit.at(Vector3(0.0, y4, 0.0)), 0.003, 36)
			_knurled_cap(b, Vector3(0.0, y4 + 0.0130, 0.0), 0.0085, 0.0125)
			_knurled_cap(b, Vector3(0.0, y4, 0.0130), 0.0085, 0.0125, true, true)
			# eyepiece diopter ring with index marks
			for i in 12:
				var a := TAU * i / 12.0
				b.mb("mark_white").add_box(Vector3(0.0016, 0.0004, 0.0008), 0.0002, Transform3D(Basis(Vector3.RIGHT, a), Vector3(-0.082, y4 + cos(a) * 0.0190, sin(a) * 0.0190)))
			b.mb("emissive_red").add_sphere(0.0008, Transform3D(Basis.IDENTITY, Vector3(-0.0994, y4, 0.0)), 6)
			_cap_ticks(b, Vector3(0.0, y4 + 0.0130, 0.0), 0.0085, false)
			_bezel(b, 0.0798, y4, 0.0205)
			_flip_cap(b, 0.080, y4, 0.0212, 1.0)
			_flip_cap(b, -0.1006, y4, 0.0172, -1.0)
			# parallax ring knurl on the objective bell
			Kit.ribs(b.mb("steel_dark"), 0.052, 0.074, 9, 0.0200, 0.0010, 0.0006, Kit.at(Vector3(0, y4, 0)))
			b.meta["reticle"] = {"type": "duplex", "zoom": 4.0}
		"lpvo":
			var y6 := 0.0415
			_clamp_base(b, -0.075, 0.075, 0.010)
			b.mb("alu").add_box(Vector3(0.150, 0.0052, 0.024), 0.0018, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0125, 0)))
			for rx in [-0.052, 0.052]:
				b.mb("alu").add_box(Vector3(0.018, 0.0165, 0.026), 0.0024, Transform3D(Basis.IDENTITY, Vector3(rx, 0.0165, 0)))
				b.mb("alu").add_tube(0.0189, 0.0134, rx - 0.0072, rx + 0.0072, Transform3D(Basis.IDENTITY, Vector3(0, y6, 0)), 48, 0.001)
				for s in [-1.0, 1.0]:
					steel.add_cyl(0.0031, 0.0, 0.0036, Kit.along_y(Vector3(rx, y6 + 0.0172, s * 0.0170)), 0.0007, 14)
			_tube(b, y6, [[-0.135, 0.0], [-0.135, 0.0105], [-0.128, 0.0116], [-0.105, 0.0140], [-0.07, 0.0141], [0.040, 0.0141], [0.050, 0.0152], [0.078, 0.0188], [0.112, 0.0196], [0.118, 0.0196], [0.118, 0.0, ]], "metal")
			_tube(b, y6, [[-0.160, 0.0], [-0.160, 0.0215], [-0.150, 0.0225], [-0.122, 0.0205], [-0.110, 0.0148], [-0.110, 0.0, ]], "metal")
			_tube(b, y6, [[-0.1608, 0.0], [-0.1608, 0.0204], [-0.150, 0.0214], [-0.150, 0.0, ]], "rubber", 40)
			_lens(b, -0.1596, y6, 0.0178, -1.0)
			_lens(b, 0.1172, y6, 0.0182, 1.0)
			# magnification ring with grip ribs and number marks, illumination dial
			b.mb("steel_dark").add_cyl(0.0204, -0.118, -0.097, Kit.at(Vector3(0, y6, 0)), 0.001, 48)
			Kit.ribs(b.mb("steel_dark"), -0.116, -0.099, 7, 0.0198, 0.0014, 0.001, Kit.at(Vector3(0, y6, 0)))
			for i in 6:
				b.mb("mark_white").add_box(Vector3(0.0022, 0.0004, 0.0010), 0.0002, Transform3D(Basis.IDENTITY, Vector3(-0.1075 + 0.0, y6 + 0.0212, -0.0058 + i * 0.0023)))
			b.mb("metal").add_cyl(0.0172, -0.017, 0.017, Kit.at(Vector3(0.0, y6, 0.0)), 0.003, 40)
			_knurled_cap(b, Vector3(0.0, y6 + 0.0165, 0.0), 0.0090, 0.0135)
			_knurled_cap(b, Vector3(0.0, y6, 0.0165), 0.0090, 0.0135, true, true)
			_knurled_cap(b, Vector3(-0.030, y6, -0.0158 + 0.0), 0.0062, 0.0075, true, true)
			b.mb("emissive_red").add_sphere(0.0008, Transform3D(Basis.IDENTITY, Vector3(-0.1588, y6, 0.0)), 6)
			_cap_ticks(b, Vector3(0.0, y6 + 0.0165, 0.0), 0.0090, false)
			_bezel(b, 0.1175, y6, 0.0192)
			_flip_cap(b, 0.118, y6, 0.0196, 1.0)
			# throw lever on the magnification ring and ring-cap screws
			b.mb("steel_dark").add_box(Vector3(0.0070, 0.0120, 0.0050), 0.0016, Transform3D(Basis.IDENTITY, Vector3(-0.1075, y6 + 0.0262, 0.0)))
			for rx in [-0.052, 0.052]:
				for s in [-1.0, 1.0]:
					Kit.hex_bolt(steel, Vector3(rx + s * 0.0045, y6 + 0.0189, 0.0), Vector3(0, 1, 0), 0.0015)
			b.meta["reticle"] = {"type": "bdc", "zoom": 6.0}
		"rear_flip":
			_clamp_base(b, -0.012, 0.012, 0.0055, 0.0250)
			b.mb("alu").add_box(Vector3(0.016, 0.0052, 0.0235), 0.0014, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.007, 0)))
			b.begin_group("flip", Vector3(-0.005, 0.0105, 0.0), {"type": "rotate", "axis": Vector3(0, 0, 1), "amount": 82.0, "keys": [[0.0, 0.0], [0.45, 0.0], [0.58, 1.0], [0.78, 1.0], [0.9, 0.0], [1.0, 0.0]]})
			b.mb("metal").add_box(Vector3(0.007, 0.018, 0.020), 0.0016, Transform3D(Basis.IDENTITY, Vector3(-0.005, 0.0195, 0)))
			for s in [-1.0, 1.0]:
				b.mb("metal").add_box(Vector3(0.012, 0.022, 0.0032), 0.0012, Transform3D(Basis.IDENTITY, Vector3(-0.004, 0.0235, s * 0.0092)))
			b.mb("steel_dark").add_tube(0.0052, 0.0020, -0.0085, -0.0015, Kit.at(Vector3(0.0, 0.0245, 0.0)), 28, 0.0004)
			b.end_group()
			Kit.pin(steel, Vector3(-0.005, 0.0105, 0.0), 0.0019, 0.0235)
			b.meta["height"] = 0.0245
		_:
			# front_post: tower with protective ears and a round post
			_clamp_base(b, -0.014, 0.014, 0.0055, 0.0250)
			b.mb("alu").add_box(Vector3(0.012, 0.020, 0.0125), 0.0018, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0155, 0)))
			for s in [-1.0, 1.0]:
				b.mb("metal").add_box(Vector3(0.0035, 0.030, 0.0026), 0.001, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0300, s * 0.0070)))
			b.mb("steel_dark").add_cyl(0.0013, 0.0, 0.032, Kit.along_y(Vector3(0.0, 0.015, 0.0)), 0.0007, 14)
			b.mb("steel_dark").add_cyl(0.0042, 0.0, 0.0030, Kit.along_y(Vector3(0.0, 0.0243, 0.0)), 0.0007, 18)
			b.meta["height"] = 0.047
