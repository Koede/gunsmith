class_name PartBarrel
extends RefCounted
## Barrels. Mount is the shoulder at x=0 (flush with the receiver front). Muzzle slot sits at the threaded end.
## Hollow bore is modelled so the muzzle looks right when no device is fitted.

const BORE := 0.0029

## CAD-modelled barrels (tools/cad/barrels.py): variant -> length to the muzzle face. Meshes come from
## assets/cad/<variant>/; the procedural builders below stay as the fallback.
const CAD := {
	"b10": 0.254, "b16": 0.406, "b20": 0.508, "b14_helix": 0.356, "b12_jacket": 0.305, "b18_bull": 0.457,
	"b11_ported": 0.279, "b15_dimple": 0.381, "b16_carbon": 0.406, "b20_rib": 0.508, "b8_stub": 0.203,
	"b14_octa": 0.356, "b16_pencil": 0.406, "b18_sink": 0.457, "b13_scallop": 0.330,
}

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	if CAD.has(variant) and b.add_cad(variant):
		var L: float = CAD[variant]
		b.anchor_at("mount", Vector3.ZERO)
		b.anchor_at("slot:muzzle", Vector3(L, 0, 0))
		b.meta["length"] = L
		return
	if PartSignature.has(variant):
		PartSignature.build(variant, b)
		return
	var m := b.mb("metal")
	var L := 0.0
	var gas_x := 0.0
	var rear_r := 0.0135
	var prof: Array = []     # [x, r] outer profile from breech to muzzle
	match variant:
		"b10":
			L = 0.254
			gas_x = 0.184
			prof = [[-0.022, 0.0105], [-0.0005, 0.0105], [0.0, 0.0148], [0.017, 0.0148], [0.017, 0.0128], [0.075, 0.0128], [0.095, 0.0106], [0.2335, 0.0106], [0.2335, 0.0066], [L, 0.0066]]
		"b16":
			L = 0.406
			gas_x = 0.30
			prof = [[-0.022, 0.0105], [-0.0005, 0.0105], [0.0, 0.0148], [0.017, 0.0148], [0.017, 0.0132], [0.12, 0.0132], [0.145, 0.0108], [0.30, 0.0108], [0.30, 0.0108], [0.386, 0.0108], [0.386, 0.0066], [L, 0.0066]]
		_:   # b20 heavy match
			L = 0.508
			gas_x = 0.385
			prof = [[-0.022, 0.0105], [-0.0005, 0.0105], [0.0, 0.0148], [0.017, 0.0148], [0.017, 0.0138], [0.43, 0.0138], [0.43, 0.0150], [0.486, 0.0150], [0.486, 0.0066], [L, 0.0066]]
	var pts := PackedVector2Array()
	for a in prof:
		pts.append(Vector2(a[0], a[1]))
	# close the profile through the bore (outer forward, bore back) so the muzzle shows a real hole
	pts.append(Vector2(L, BORE))
	pts.append(Vector2(-0.022, BORE))
	m.add_lathe(pts, 40, Transform3D.IDENTITY, 50.0)
	# muzzle threads and a crown chamfer ring
	Kit.thread(m, L - 0.024, L - 0.002, 0.0066, 0.0012, 0.0005)
	if variant == "b20":
		# cooling grooves and a crown collar on the heavy barrel
		for i in 4:
			var x := 0.30 + i * 0.03
			b.mb("steel_dark").add_cyl(0.0141, x, x + 0.0045, Transform3D.IDENTITY, 0.0008, 40)
		for i in 5:
			b.mb("steel_dark").add_cyl(0.0141, 0.115 + i * 0.012, 0.118 + i * 0.012, Transform3D.IDENTITY, 0.0005, 40)
	# gas block, gas tube and its retaining pin
	var gb := b.mb("steel_dark")
	var gr: float = float(prof[6][1]) if variant != "b20" else 0.0138
	gb.add_cyl(gr + 0.0042, gas_x - 0.011, gas_x + 0.011, Transform3D.IDENTITY, 0.0015, 32)
	gb.add_cyl(0.0023, 0.012, gas_x - 0.008, Kit.at(Vector3(0, gr + 0.0012, 0)), 0.0005, 14)
	gb.add_cyl(0.0033, 0.0, 0.0090, Kit.along_y(Vector3(gas_x - 0.002, gr + 0.0038, 0)), 0.001, 14)
	# --- detail pass: chamber extension with locking lugs, barrel-nut notches, proof marks, rifled muzzle, crown, flutes
	var steel_b := b.mb("steel_dark")
	for i in 8:
		var ang := 45.0 * i
		steel_b.add_box(Vector3(0.0075, 0.0024, 0.0050), 0.0006, Kit.radial(-0.0115, ang, 0.0108))
	for i in 12:
		var ang2 := 30.0 * i
		steel_b.add_box(Vector3(0.0026, 0.0010, 0.0034), 0.0003, Kit.radial(0.0085, ang2, 0.0150))
	# proof marks and caliber legend on the shoulder
	var mk := b.mb("mark_white")
	for i in 3:
		mk.add_box(Vector3(0.0016, 0.0003, 0.0028), 0.0001, Kit.radial(i * 0.0025, 20.0 + i * 3.0, 0.0149))
	Kit.ticks(mk, 0.022, 0.060, 0.0128 if variant != "b16" else 0.0132, 6, -40.0, 3)
	# muzzle: crown ring, recessed crown face and six rifling lands inside the bore
	b.mb("steel_bright").add_tube(0.0066, BORE + 0.0004, L - 0.0010, L, Transform3D.IDENTITY, 40, 0.0003)
	for i in 6:
		var a := 60.0 * i
		steel_b.add_box(Vector3(0.020, 0.0006, 0.0013), 0.0002, Kit.radial(L - 0.0105, a, BORE - 0.0001))
	# thread relief and a knurled thread-protector groove
	steel_b.add_cyl(0.0069, L - 0.027, L - 0.0245, Transform3D.IDENTITY, 0.0004, 32)
	if variant == "b16":
		Kit.flutes(b.mb("steel_dark"), 0.155, 0.285, 0.0108, 6)
		Kit.flutes(b.mb("steel_dark"), 0.305, 0.375, 0.0108, 6, 0.0026)
	elif variant == "b10":
		Kit.flutes(b.mb("steel_dark"), 0.100, 0.176, 0.0106, 4, 0.0030)
	else:
		Kit.flutes(b.mb("steel_dark"), 0.050, 0.420, 0.0138, 8, 0.0042, 0.0008)
		for i in 8:
			steel_b.add_cyl(0.0006, 0.0, 0.0026, Kit.radial(0.436, 45.0 * i, 0.0150), 0.0002, 8)
	# gas block set screws and port ring
	for i in 2:
		Kit.hex_bolt(steel_b, Vector3(gas_x + (i - 0.5) * 0.010, 0.0, gr + 0.0046), Vector3(0, 1, 0), 0.0016)
	steel_b.add_torus(gr + 0.0022, 0.0006, gas_x + 0.0125, Transform3D.IDENTITY, 36, 6)
	steel_b.add_torus(gr + 0.0022, 0.0006, gas_x - 0.0125, Transform3D.IDENTITY, 36, 6)
	# index/crush washer behind the shoulder
	b.mb("steel_dark").add_cyl(0.0152, -0.004, 0.0, Transform3D.IDENTITY, 0.0008, 36)
	b.anchor_at("mount", Vector3.ZERO)
	b.anchor_at("slot:muzzle", Vector3(L, 0, 0))
	b.meta["length"] = L
