class_name PartGrip
extends RefCounted
## Pistol grips. Mount is the top seat at the receiver; the grip hangs down (-Y) and rakes rearward.

static func _body(b: ModelBuilder, path: Array, w0: float, h0: float, sc: Callable, zone: String = "polymer") -> void:
	var prof := MeshBuilder.rounded_rect(h0, w0, minf(h0, w0) * 0.42, 5)
	b.mb(zone).add_sweep(prof, MeshBuilder.path_frames(path, 8, sc), true)

## CAD-modelled grips (tools/cad/grips.py); meshes come from assets/cad/<variant>/.
const CAD := ["g_classic", "g_slim", "g_palm", "g_walnut", "g_lattice", "g_vertical", "g_beaver", "g_hook", "g_wrap",
	"g_block", "g_billet", "g_fin", "g_soft", "g_bird", "g_flute"]

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	if variant in CAD and b.add_cad(variant):
		b.anchor_at("mount", Vector3.ZERO)
		# tang screw seated in the top plate
		b.mb("steel_dark").add_cyl(0.0028, 0.0, 0.0012, Kit.along_y(Vector3(-0.002, 0.0, 0.0)), 0.0003, 12)
		return
	if PartSignature.has(variant):
		PartSignature.build(variant, b)
		return
	b.anchor_at("mount", Vector3.ZERO)
	var steel := b.mb("steel_dark")
	# tang and top plate (all variants)
	b.mb("polymer").add_box(Vector3(0.036, 0.008, 0.034), 0.0026, Transform3D(Basis.IDENTITY, Vector3(-0.0005, -0.004, 0)))
	match variant:
		"g_classic":
			var path: Array = [Vector3(0.0, -0.002, 0), Vector3(-0.008, -0.04, 0), Vector3(-0.022, -0.085, 0), Vector3(-0.034, -0.118, 0)]
			# finger grooves: three scallops along the front, swell at the palm
			var sc := func(t: float) -> Vector3:
				var groove := 1.0 - 0.07 * (pow(sin(t * PI * 3.0 - 0.4), 2.0) if t > 0.08 and t < 0.78 else 0.0)
				return Vector3(1.0, lerpf(1.0, 1.12, t) * groove, lerpf(1.0, 1.0, t) * (1.0 + 0.06 * sin(t * PI)))
			_body(b, path, 0.032, 0.0345, sc)
			steel.add_cyl(0.0032, 0.0, 0.0014, Kit.along_y(Vector3(-0.0335, -0.1188, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0004, 14)
			b.mb("polymer").add_box(Vector3(0.0425, 0.006, 0.0345), 0.0028, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-16.0)), Vector3(-0.0342, -0.1205, 0)))
			# stipple pads: raised rounded panels left and right
			for s in [-1.0, 1.0]:
				b.mb("rubber").add_box(Vector3(0.0125, 0.058, 0.0012), 0.0014, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-16.0)), Vector3(-0.0195, -0.07, s * 0.0171)))
		"g_slim":
			var path2: Array = [Vector3(0.0, -0.002, 0), Vector3(-0.014, -0.036, 0), Vector3(-0.034, -0.078, 0), Vector3(-0.052, -0.112, 0)]
			var sc2 := func(t: float) -> Vector3: return Vector3(1.0, lerpf(1.0, 0.95, t), lerpf(1.0, 0.84, t))
			_body(b, path2, 0.0295, 0.030, sc2)
			# flat backstrap with horizontal ribs
			for i in 11:
				var t := (i + 0.5) / 11.0
				var ph: Vector3 = path2[0].lerp(path2[3], t)
				b.mb("polymer").add_box(Vector3(0.0018, 0.0022, 0.0195), 0.0006, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-30.0)), Vector3(ph.x - 0.0125 + (-0.0045 * t), ph.y - 0.002, 0.0)))
			steel.add_cyl(0.0030, 0.0, 0.0014, Kit.along_y(Vector3(-0.054, -0.1135, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0004, 14)
			b.mb("polymer").add_box(Vector3(0.036, 0.005, 0.029), 0.0025, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-30.0)), Vector3(-0.053, -0.115, 0)))
		_:
			# g_palm: tall rubber-overmold grip with a palm shelf
			var path3: Array = [Vector3(0.0, -0.002, 0), Vector3(-0.006, -0.04, 0), Vector3(-0.016, -0.086, 0), Vector3(-0.024, -0.122, 0)]
			var sc3 := func(t: float) -> Vector3: return Vector3(1.0, lerpf(1.02, 1.22, sin(t * PI * 0.8)), 1.0 + 0.2 * sin(t * PI * 0.9))
			_body(b, path3, 0.032, 0.036, sc3)
			for s in [-1.0, 1.0]:
				b.mb("rubber").add_box(Vector3(0.0236, 0.078, 0.0014), 0.0026, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-11.0)), Vector3(-0.0155, -0.066, s * 0.0198)))
				for i in 6:
					b.mb("polymer").add_box(Vector3(0.0235, 0.0012, 0.0010), 0.0003, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-11.0)), Vector3(-0.0155 - i * 0.0012, -0.04 - i * 0.012, s * 0.0206)))
			b.mb("polymer").add_box(Vector3(0.050, 0.008, 0.044), 0.0035, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-11.0)), Vector3(-0.0255, -0.1255, 0)))
			steel.add_cyl(0.0032, 0.0, 0.0014, Kit.along_y(Vector3(-0.0255, -0.1298, 0)).rotated_local(Vector3(0, 0, 1), PI), 0.0004, 14)
	# detail pass: stippled panels, seam lines, tang hardware
	var rub := b.mb("rubber")
	var seam := b.mb("hole")
	match variant:
		"g_classic":
			for s in [-1.0, 1.0]:
				Kit.stipple(rub, Vector3(-0.0195, -0.07, s * 0.0178), 0.011, 0.054, 0.0030, -16.0, s < 0.0)
				seam.add_box(Vector3(0.0009, 0.092, 0.0004), 0.0002, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-16.0)), Vector3(-0.0285, -0.07, s * 0.0166)))
			for i in 4:
				b.mb("polymer").add_box(Vector3(0.0050, 0.0030, 0.0300), 0.0012, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-16.0)), Vector3(0.0035 - i * 0.0024 - 0.0, -0.030 - i * 0.0128, 0.0)))
		"g_slim":
			for s in [-1.0, 1.0]:
				Kit.stipple(rub, Vector3(-0.0285, -0.068, s * 0.0141), 0.014, 0.050, 0.0032, -30.0, s < 0.0)
				seam.add_box(Vector3(0.0009, 0.088, 0.0004), 0.0002, Transform3D(Basis(Vector3(0, 0, 1), deg_to_rad(-30.0)), Vector3(-0.0215, -0.066, s * 0.0132)))
		_:
			for s in [-1.0, 1.0]:
				for k in 3:
					Kit.stipple(rub, Vector3(-0.0140 - k * 0.0003, -0.050 - k * 0.026, s * 0.0214), 0.019, 0.020, 0.0030, -11.0, s < 0.0)
			for i in 5:
				b.mb("steel_dark").add_cyl(0.0014, 0.0, 0.0012, Kit.along_z(Vector3(-0.0095 - i * 0.0052, -0.042 - i * 0.021, 0.0213)), 0.0003, 8)
	Kit.hex_bolt(steel, Vector3(-0.004, -0.004, 0.0172), Vector3(0, 0, 1), 0.0022)
	Kit.hex_bolt(steel, Vector3(-0.004, -0.004, -0.0172), Vector3(0, 0, -1), 0.0022)
	# retaining screw up in the tang
	steel.add_cyl(0.0028, 0.0, 0.0012, Kit.along_y(Vector3(-0.002, 0.0, 0.0)), 0.0003, 12)
