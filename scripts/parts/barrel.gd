class_name PartBarrel
extends RefCounted
## Barrels. Mount is the shoulder at x=0 (flush with the receiver front). Muzzle slot sits at the threaded end.
## Hollow bore is modelled so the muzzle looks right when no device is fitted.

const BORE := 0.0029

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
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
	# index/crush washer behind the shoulder
	b.mb("steel_dark").add_cyl(0.0152, -0.004, 0.0, Transform3D.IDENTITY, 0.0008, 36)
	b.anchor_at("mount", Vector3.ZERO)
	b.anchor_at("slot:muzzle", Vector3(L, 0, 0))
	b.meta["length"] = L
