class_name PartAccessory
extends RefCounted
## Rail accessories. Mount is the rail contact plane at y=0; the body extends along local +Y (away from the host rail),
## so the same model works on bottom and side rails (the slot anchor rotates it).

static func _clamp(b: ModelBuilder, x0: float, x1: float, w: float = 0.0262) -> void:
	var m := b.mb("alu")
	m.add_box(Vector3(x1 - x0, 0.0075, w), 0.0016, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, 0.0038, 0)))
	for s in [-1.0, 1.0]:
		m.add_box(Vector3(x1 - x0 - 0.004, 0.0035, 0.0032), 0.0007, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, -0.0006, s * 0.0116)))
	Kit.pin(b.mb("steel_dark"), Vector3((x0 + x1) * 0.5, 0.0030, 0.0), 0.0022, w + 0.002)

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	b.anchor_at("mount", Vector3.ZERO)
	var steel := b.mb("steel_dark")
	match variant:
		"light":
			_clamp(b, -0.020, 0.020)
			var yc := 0.0185
			# body, bezel with reflector, lens and tail cap with a pressure switch
			var body := PackedVector2Array([Vector2(-0.046, 0.0), Vector2(-0.046, 0.0108), Vector2(-0.040, 0.0112), Vector2(0.030, 0.0112), Vector2(0.034, 0.0132), Vector2(0.056, 0.0158),
				Vector2(0.058, 0.0140), Vector2(0.058, 0.0106), Vector2(0.040, 0.0094), Vector2(0.034, 0.0094), Vector2(0.034, 0.0)])
			b.mb("alu").add_lathe(body, 48, Transform3D(Basis.IDENTITY, Vector3(0, yc, 0)), 50.0)
			Kit.ribs(b.mb("steel_dark"), -0.034, 0.020, 9, 0.0112, 0.0012, 0.0007, Transform3D(Basis.IDENTITY, Vector3(0, yc, 0)))
			# reflector cone, bulb disc, lens
			var refl := PackedVector2Array([Vector2(0.0575, 0.0140), Vector2(0.050, 0.0098), Vector2(0.040, 0.0042), Vector2(0.040, 0.0)])
			b.mb("steel_bright").add_lathe(refl, 40, Transform3D(Basis.IDENTITY, Vector3(0, yc, 0)), 80.0)
			b.mb("emissive_white").add_cyl(0.0034, 0.0405, 0.0428, Transform3D(Basis.IDENTITY, Vector3(0, yc, 0)), 0.0004, 18)
			b.mb("glass").add_cyl(0.0143, 0.0568, 0.0576, Transform3D(Basis.IDENTITY, Vector3(0, yc, 0)), 0.0003, 36)
			b.mb("rubber").add_cyl(0.0090, -0.058, -0.046, Transform3D(Basis.IDENTITY, Vector3(0, yc, 0)), 0.0016, 28)
			b.mb("rubber").add_box(Vector3(0.016, 0.0062, 0.0074), 0.0026, Transform3D(Basis.IDENTITY, Vector3(0.002, yc + 0.0128, 0)))
			b.mb("alu").add_box(Vector3(0.024, 0.0100, 0.0200), 0.003, Transform3D(Basis.IDENTITY, Vector3(-0.004, 0.0105, 0)))
			b.anchor("lamp_0", Transform3D(Basis.from_scale(Vector3.ONE * 0.013), Vector3(0.058, yc, 0)))
		"laser":
			_clamp(b, -0.020, 0.020)
			var yc2 := 0.0160
			b.mb("alu").add_box(Vector3(0.062, 0.0235, 0.0235), 0.0058, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0075 + 0.0118, 0)))
			# two apertures: visible laser (red) and a lens for the infrared emitter, plus windage/elevation screws
			b.mb("hole").add_cyl(0.0058, 0.0, 0.0010, Transform3D(Basis.IDENTITY, Vector3(0.0304, 0.0215, -0.0060)), 0.0003, 24)
			b.mb("emissive_red").add_sphere(0.0021, Transform3D(Basis.IDENTITY, Vector3(0.0314, 0.0215, -0.0060)), 10)
			b.mb("hole").add_cyl(0.0058, 0.0, 0.0010, Transform3D(Basis.IDENTITY, Vector3(0.0304, 0.0215, 0.0060)), 0.0003, 24)
			b.mb("lens_coat").add_cyl(0.0046, 0.0, 0.0010, Transform3D(Basis.IDENTITY, Vector3(0.0314, 0.0215, 0.0060)), 0.0003, 24)
			b.anchor("beam_0", Transform3D(Basis.from_scale(Vector3.ONE * 0.002), Vector3(0.0335, 0.0215, -0.0060)))
			b.anchor("irlamp_0", Transform3D(Basis.from_scale(Vector3.ONE * 0.0046), Vector3(0.0330, 0.0215, 0.0060)))
			steel.add_cyl(0.0025, 0.0, 0.0026, Kit.along_y(Vector3(0.012, 0.0310, 0.0)), 0.0005, 14)
			steel.add_cyl(0.0025, 0.0, 0.0026, Kit.along_z(Vector3(0.012, 0.0215, 0.0118)), 0.0005, 14)
			b.mb("rubber").add_box(Vector3(0.0165, 0.0075, 0.0058), 0.0025, Transform3D(Basis.IDENTITY, Vector3(-0.018, 0.0318, 0.0)))
			Kit.rail_top(b.mb("alu"), -0.020, 0.024, 0.0316 + 0.0, 0.0135, 0.0032, 0.0075, 0.0045)
		_:
			# vertical foregrip: waisted polymer grip on a rail clamp
			_clamp(b, -0.020, 0.020)
			# simple and explicit: x = height above the rail clamp, r = radius
			var hp := PackedVector2Array([Vector2(0.0075, 0.0), Vector2(0.0075, 0.0100), Vector2(0.0125, 0.0108), Vector2(0.0200, 0.0128), Vector2(0.0330, 0.0128), Vector2(0.0480, 0.0116),
				Vector2(0.0600, 0.0112), Vector2(0.0720, 0.0132), Vector2(0.0780, 0.0138), Vector2(0.0830, 0.0112), Vector2(0.0838, 0.0)])
			b.mb("polymer").add_lathe(hp, 40, Kit.along_y(Vector3.ZERO), 55.0)
			# finger ridges
			for i in 5:
				b.mb("rubber").add_cyl(0.0132, 0.0245 + i * 0.0085, 0.0245 + i * 0.0085 + 0.0034, Kit.along_y(Vector3.ZERO), 0.0010, 36)
			b.mb("alu").add_cyl(0.0095, 0.0838, 0.0850, Kit.along_y(Vector3.ZERO), 0.0006, 28)
