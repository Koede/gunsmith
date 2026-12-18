class_name PartInternals
extends RefCounted
## Fire-control and bolt group parts, with the moving pieces that react during the firing cycle.
## Cycle (0..1): trigger breaks ~0.1-0.2, hammer falls ~0.2, carrier recoils 0.25-0.6 and returns by ~0.85, hammer re-cocks.

const CYCLE_SLIDE := [[0.0, 0.0], [0.24, 0.0], [0.42, 1.0], [0.52, 1.0], [0.82, 0.0], [1.0, 0.0]]

static func _bolt_head(b: ModelBuilder) -> void:
	var s := b.mb("steel_bright")
	b.begin_group("bolt_head", Vector3.ZERO, {"type": "slide", "axis": Vector3(-1, 0, 0), "amount": 0.075, "keys": CYCLE_SLIDE})
	s.add_cyl(0.0076, -0.030, 0.0, Transform3D.IDENTITY, 0.0006, 36)
	# locking lugs ring, extractor claw and cam pin
	for i in 7:
		s.add_box(Vector3(0.0085, 0.0024, 0.0052), 0.0006, Kit.radial(-0.0062, 25.7 * i + 6.0, 0.0086))
	b.mb("hole").add_cyl(0.0034, -0.0001, 0.0006, Transform3D.IDENTITY, 0.0002, 18)
	b.mb("steel_dark").add_box(Vector3(0.0075, 0.0035, 0.0040), 0.0008, Kit.radial(-0.0045, 90.0, 0.0090))
	b.mb("brass").add_cyl(0.0018, 0.0, 0.0140, Kit.along_y(Vector3(-0.0262, -0.0046, 0.0)), 0.0004, 12)
	b.end_group()

static func _carrier(b: ModelBuilder, skeleton: bool) -> void:
	b.begin_group("carrier", Vector3.ZERO, {"type": "slide", "axis": Vector3(-1, 0, 0), "amount": 0.075, "keys": CYCLE_SLIDE})
	var m := b.mb("steel_dark")
	var prof := PackedVector2Array([Vector2(-0.0335, 0.0), Vector2(-0.0335, 0.0102), Vector2(-0.0328, 0.0108), Vector2(-0.150, 0.0108), Vector2(-0.151, 0.0100), Vector2(-0.151, 0.0)])
	var m_ = b.mb("metal")
	m_.add_lathe(prof, 40, Transform3D.IDENTITY, 55.0)
	# gas key on top, with two retaining screws, and the cam-slot window
	var gk := b.mb("steel_bright")
	gk.add_box(Vector3(0.019, 0.0078, 0.0118), 0.0016, Transform3D(Basis.IDENTITY, Vector3(-0.128, 0.0128, 0)))
	for s in [-1.0, 1.0]:
		Kit.screw(m, Vector3(-0.128, 0.0170, s * 0.0036), Vector3.UP, 0.0022)
	b.mb("hole").add_box(Vector3(0.012, 0.0016, 0.0072), 0.0008, Transform3D(Basis.IDENTITY, Vector3(-0.075, 0.0108, 0)))
	# bearing ring bands and a dark chamfer where the bolt exits
	for i in 3:
		b.mb("steel_bright").add_cyl(0.0110, -0.040 - i * 0.0042, -0.0428 - i * 0.0042, Transform3D.IDENTITY, 0.0004, 40)
	if skeleton:
		# lightening windows along the sides and underside
		for i in 4:
			for a in [60.0, 120.0, 240.0, 300.0]:
				b.mb("hole").add_box(Vector3(0.0155, 0.0010, 0.0056), 0.0024, Kit.radial(-0.062 - i * 0.021, a, 0.0108))
	else:
		# phosphate-style grip flats and an engraved marking panel
		b.mb("steel_bright").add_box(Vector3(0.018, 0.0008, 0.0052), 0.0003, Kit.radial(-0.058, 0.0, 0.0108))
	# rear tail cap
	b.mb("steel_bright").add_cyl(0.0094, -0.158, -0.150, Transform3D.IDENTITY, 0.0012, 28)
	b.end_group()

static func _lever_poly(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for a in pts:
		out.append(Vector2(a[0], a[1]))
	return out

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	b.anchor_at("mount", Vector3.ZERO)
	# triggers modelled in CAD (tools/cad/triggers.py): the whole blade rotates about the pin at the origin
	if variant.begins_with("trg_"):
		b.begin_group("trigger", Vector3.ZERO, {"type": "rotate", "axis": Vector3(0, 0, 1), "amount": -13.0, "keys": [[0.0, 0.0], [0.08, 0.0], [0.17, 1.0], [0.30, 1.0], [0.45, 0.0], [1.0, 0.0]]})
		var ok := b.add_cad(variant)
		b.end_group()
		if ok:
			b.mb("steel_bright").add_box(Vector3(0.0032, 0.0048, 0.0036), 0.0007, Transform3D(Basis.IDENTITY, Vector3(-0.0085, 0.0090, 0)))
			return
	match variant:
		"bcg_std":
			_bolt_head(b)
			_carrier(b, false)
		"bcg_skel":
			_bolt_head(b)
			_carrier(b, true)
		"trg_std", "trg_flat":
			# pivot at the origin; blade hangs below. Pull rotates the whole trigger about the pin.
			var flat := variant == "trg_flat"
			b.begin_group("trigger", Vector3.ZERO, {"type": "rotate", "axis": Vector3(0, 0, 1), "amount": -13.0, "keys": [[0.0, 0.0], [0.08, 0.0], [0.17, 1.0], [0.30, 1.0], [0.45, 0.0], [1.0, 0.0]]})
			var pts: Array
			if flat:
				pts = [[-0.006, 0.006], [0.0075, 0.007], [0.0105, 0.0], [0.0108, -0.020], [0.0095, -0.034], [-0.002, -0.0385], [-0.0095, -0.0365], [-0.0085, -0.016], [-0.0070, -0.004]]
			else:
				pts = [[-0.0055, 0.0068], [0.0070, 0.0076], [0.0095, 0.0], [0.0105, -0.012], [0.0135, -0.028], [0.0120, -0.0370], [0.0080, -0.0375], [0.0005, -0.0300], [-0.0050, -0.0140], [-0.0072, -0.002]]
			var poly := MeshBuilder.rounded_poly(_lever_poly(pts), 0.0014, 4)
			b.mb("steel_dark").add_extrude(poly, 0.0044, 0.0007, Transform3D.IDENTITY, 2)
			# trigger shoe: curved or flat bar across the blade tip
			if flat:
				b.mb("alu").add_box(Vector3(0.0024, 0.0200, 0.0090), 0.0010, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-4.0)), Vector3(0.0108, -0.0270, 0)))
			else:
				b.mb("steel_bright").add_cyl(0.0023, -0.0042, 0.0042, Kit.along_z(Vector3(0.0125, -0.0250, 0.0)), 0.0005, 16)
			b.mb("steel_bright").add_cyl(0.0023, -0.0035, 0.0035, Kit.along_z(Vector3.ZERO), 0.0004, 16)
			b.end_group()
			# disconnector/sear hook sits just above (static look)
			b.mb("steel_bright").add_box(Vector3(0.0032, 0.0048, 0.0036), 0.0007, Transform3D(Basis.IDENTITY, Vector3(-0.0085, 0.0090, 0)))
		"hm_std":
			# hammer pivots about the pin at the origin; strike face points forward at the top
			b.begin_group("hammer", Vector3.ZERO, {"type": "rotate", "axis": Vector3(0, 0, 1), "amount": -34.0, "keys": [[0.0, 0.0], [0.16, 0.0], [0.20, 1.0], [0.40, 1.0], [0.52, 0.0], [1.0, 0.0]]})
			var hp: Array = [[-0.0095, 0.0], [-0.0070, 0.0090], [-0.0020, 0.0160], [0.0090, 0.0178], [0.0155, 0.0160], [0.0158, 0.0115], [0.0085, 0.0098], [0.0075, 0.0018], [0.0070, -0.0045], [0.0010, -0.0090], [-0.0050, -0.0065]]
			b.mb("steel_dark").add_extrude(MeshBuilder.rounded_poly(_lever_poly(hp), 0.0013, 4), 0.0058, 0.0008, Transform3D.IDENTITY, 2)
			b.mb("steel_bright").add_box(Vector3(0.0022, 0.0075, 0.0056), 0.0008, Transform3D(Basis.IDENTITY, Vector3(0.0160, 0.0135, 0)))
			b.mb("steel_bright").add_cyl(0.0023, -0.0040, 0.0040, Kit.along_z(Vector3.ZERO), 0.0004, 16)
			b.end_group()
			# hammer spring coils
			var sp := b.mb("steel_bright")
			for i in 6:
				sp.add_cyl(0.0042, -0.0028 + 0.0, 0.0028, Transform3D(Basis.IDENTITY, Vector3(-0.0035, -0.0005, 0)).translated_local(Vector3(0, 0, -0.0044 + i * 0.0018)).rotated_local(Vector3(0, 1, 0), -PI / 2.0), 0.0004, 16)
		"sel_std":
			# selector: shaft through the receiver boss, lever on the outside (-Z). Flips between safe and semi.
			b.begin_group("selector", Vector3.ZERO, {"type": "rotate", "axis": Vector3(0, 0, 1), "amount": 90.0, "keys": [[0.0, 0.0], [0.04, 0.0], [0.10, 1.0], [1.0, 1.0]]})
			b.mb("steel_dark").add_cyl(0.0046, -0.0420, 0.0010, Transform3D(Basis(Vector3.UP, deg_to_rad(90.0)), Vector3.ZERO), 0.0006, 22)
			var lp: Array = [[-0.0040, 0.0], [-0.0030, 0.0085], [0.0, 0.0125], [0.0030, 0.0085], [0.0040, 0.0], [0.0030, -0.0030], [-0.0030, -0.0030]]
			var lever := Transform3D(Basis(Vector3(0, 1, 0), 0.0), Vector3(0, 0, -0.0034))
			b.mb("steel_bright").add_extrude(MeshBuilder.rounded_poly(_lever_poly(lp), 0.0008, 3), 0.0044, 0.0006, lever, 2)
			# index tab and the shaft's detent pin
			b.mb("mark_white").add_box(Vector3(0.0016, 0.0016, 0.0003), 0.0001, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0095, -0.0058)))
			b.end_group()
		"ch_std", "ch_tac":
			# charging handle: rails run inside the top channel (+X), latch hangs out the rear (-X)
			var tac := variant == "ch_tac"
			var m := b.mb("steel_dark")
			m.add_box(Vector3(0.064, 0.0058, 0.0215), 0.0012, Transform3D(Basis.IDENTITY, Vector3(0.0360, -0.0012, 0)))
			m.add_box(Vector3(0.022, 0.0090, 0.0160), 0.0016, Transform3D(Basis.IDENTITY, Vector3(-0.0042, 0.0006, 0)))
			var latch := b.mb("alu")
			if tac:
				for s in [-1.0, 1.0]:
					latch.add_box(Vector3(0.020, 0.0070, 0.020), 0.0028, Transform3D(Basis(Vector3(0, 1, 0), s * deg_to_rad(8.0)), Vector3(-0.0150, 0.0010, s * 0.0124)))
					latch.add_box(Vector3(0.012, 0.0085, 0.0095), 0.0024, Transform3D(Basis.IDENTITY, Vector3(-0.0245, -0.0004, s * 0.0170)))
				latch.add_box(Vector3(0.030, 0.0096, 0.0200), 0.0030, Transform3D(Basis.IDENTITY, Vector3(-0.0120, 0.0010, 0.0)))
			else:
				latch.add_box(Vector3(0.032, 0.0092, 0.0145), 0.0030, Transform3D(Basis.IDENTITY, Vector3(-0.0150, 0.0008, 0.0)))
				for s in [-1.0, 1.0]:
					latch.add_box(Vector3(0.019, 0.0058, 0.0068), 0.0022, Transform3D(Basis(Vector3(0, 1, 0), s * deg_to_rad(10.0)), Vector3(-0.0190, -0.0006, s * 0.0132)))
			# latch release lever on top, pivot pin
			b.mb("steel_bright").add_box(Vector3(0.0165, 0.0040, 0.0100), 0.0014, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-10.0)), Vector3(-0.0100, 0.0062, 0.0)))
			Kit.pin(b.mb("steel_dark"), Vector3(-0.004, 0.0020, 0.0), 0.0016, 0.012, false)
		_:
			pass
