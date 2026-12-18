class_name PartMuzzle
extends RefCounted
## Muzzle devices. Mount is the threaded rear face at x=0; device extends forward.

const CAD_SUPPRESSORS := ["can", "mz_hex", "mz_radiator", "mz_wasp"]

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	# CAD-modelled devices (tools/cad/muzzles.py) when their meshes are present
	if b.add_cad("muzzle_" + variant):
		b.anchor_at("mount", Vector3.ZERO)
		b.meta["suppressor"] = variant in CAD_SUPPRESSORS
		return
	if PartSignature.has(variant):
		PartSignature.build(variant, b)
		return
	var m := b.mb("metal")
	var dk := b.mb("hole")
	b.anchor_at("mount", Vector3.ZERO)
	match variant:
		"flash":
			# six-prong style flash hider: ring body, slots, crown
			var prof := PackedVector2Array([Vector2(-0.001, 0.0066), Vector2(-0.001, 0.0118), Vector2(0.004, 0.0124), Vector2(0.012, 0.0124),
				Vector2(0.016, 0.0113), Vector2(0.060, 0.0113), Vector2(0.063, 0.0104), Vector2(0.063, 0.0072), Vector2(0.0, 0.0072), Vector2(0.0, 0.0066)])
			m.add_lathe(prof, 40, Transform3D.IDENTITY, 55.0)
			for i in 6:
				var a := 30.0 + i * 60.0
				var xf := Kit.radial(0.0405, a, 0.0108)
				dk.add_box(Vector3(0.0425, 0.0016, 0.0034), 0.0005, xf)
			b.mb("steel_dark").add_tube(0.0072, 0.0058, -0.0005, 0.0, Transform3D.IDENTITY, 24)
			# wrench flats, timing washer and crenellated tips on the prongs
			for s in [-1.0, 1.0]:
				b.mb("steel_dark").add_box(Vector3(0.0075, 0.0004, 0.0100), 0.0001, Transform3D(Basis.IDENTITY, Vector3(0.008, 0.0, s * 0.0123)))
			b.mb("steel_dark").add_tube(0.0122, 0.0068, -0.0035, -0.0010, Transform3D.IDENTITY, 36, 0.0003)
			for i in 6:
				var a2 := i * 60.0
				m.add_box(Vector3(0.0030, 0.0022, 0.0040), 0.0005, Kit.radial(0.0640, a2, 0.0095))
			b.meta["suppressor"] = false
		"brake":
			var prof2 := PackedVector2Array([Vector2(-0.001, 0.0066), Vector2(-0.001, 0.0125), Vector2(0.003, 0.0132), Vector2(0.066, 0.0132),
				Vector2(0.071, 0.0120), Vector2(0.071, 0.0072), Vector2(0.0, 0.0072), Vector2(0.0, 0.0066)])
			m.add_lathe(prof2, 40, Transform3D.IDENTITY, 55.0)
			# ports on both sides and top for each of three chambers
			for k in 3:
				var cx := 0.025 + k * 0.014
				for a in [90.0, -90.0, 0.0]:
					var wide := 0.0075 if a != 0.0 else 0.005
					dk.add_box(Vector3(0.0072, 0.0020, wide), 0.0008, Kit.radial(cx, a, 0.0134))
			m.add_cyl(0.0136, 0.0, 0.0036, Transform3D.IDENTITY, 0.001, 36)
			# jam-nut with flats, port chamfer edges and a front tooth crown
			b.mb("steel_dark").add_cyl(0.0140, -0.0060, -0.0010, Transform3D.IDENTITY, 0.0006, 6)
			for k in 3:
				for a in [90.0, -90.0]:
					b.mb("steel_dark").add_box(Vector3(0.0080, 0.0006, 0.0084), 0.0002, Kit.radial(0.025 + k * 0.014, a, 0.0122))
			for i in 8:
				m.add_box(Vector3(0.0030, 0.0018, 0.0034), 0.0005, Kit.radial(0.0715, i * 45.0, 0.0105))
			Kit.ticks(b.mb("mark_white"), 0.008, 0.016, 0.0133, 3, 0.0, 3)
			b.meta["suppressor"] = false
		_:
			# sound suppressor "can": tube with end cap, fine ribbing and a threaded coupling
			var prof3 := PackedVector2Array([Vector2(-0.001, 0.0066), Vector2(-0.001, 0.0132), Vector2(0.018, 0.0132), Vector2(0.018, 0.0222),
				Vector2(0.021, 0.0228), Vector2(0.171, 0.0228), Vector2(0.176, 0.0222), Vector2(0.178, 0.0185), Vector2(0.178, 0.0042),
				Vector2(0.172, 0.0042), Vector2(0.172, 0.0058), Vector2(0.0, 0.0058), Vector2(0.0, 0.0066)])
			m.add_lathe(prof3, 56, Transform3D.IDENTITY, 55.0)
			var ring := b.mb("steel_dark")
			for i in 9:
				var x := 0.034 + i * 0.0145
				ring.add_cyl(0.0232, x, x + 0.0022, Transform3D.IDENTITY, 0.0008, 56)
			ring.add_tube(0.0185, 0.0042, 0.1775, 0.1795, Transform3D.IDENTITY, 40)
			Kit.thread(b.mb("steel_dark"), 0.002, 0.016, 0.0125, 0.0012, 0.0006)
			dk.add_tube(0.0042, 0.0, 0.1776, 0.1778, Transform3D.IDENTITY, 24)
			# wrench flats on the rear cap, end-cap vent ring, engraved serial band and a heat-wrap seam
			for s in [-1.0, 1.0]:
				b.mb("steel_dark").add_box(Vector3(0.012, 0.0005, 0.014), 0.0002, Transform3D(Basis.IDENTITY, Vector3(0.010, 0.0, s * 0.0132)))
			for i in 8:
				var a3 := TAU * i / 8.0
				dk.add_cyl(0.0014, 0.0, 0.0006, Transform3D(Basis.IDENTITY, Vector3(0.1795, cos(a3) * 0.0120, sin(a3) * 0.0120)), 0.0002, 10)
			var mk := b.mb("mark_white")
			for i in 10:
				mk.add_box(Vector3(0.0028 if i % 3 != 2 else 0.0014, 0.0003, 0.0022), 0.0001, Kit.radial(0.150 + i * 0.0026, 70.0, 0.0229))
			mk.add_box(Vector3(0.030, 0.0003, 0.0004), 0.0001, Kit.radial(0.1615, 76.0, 0.0229))
			b.mb("hole").add_box(Vector3(0.130, 0.0004, 0.0006), 0.0001, Kit.radial(0.096, 180.0, 0.0229))
			b.meta["suppressor"] = true
