class_name PartHandguard
extends RefCounted
## Handguards. Mount is the rear face at x=0 (barrel-nut seat). They wrap the barrel and offer rail slots.

## CAD-modelled guards (tools/cad/handguards.py): [length, outer radius under the bottom rail, bottom rail, side rails,
## front-sight seat height]. Anchors stay here; the meshes come from assets/cad/<variant>/.
const CAD := {
	"hg_short": [0.172, 0.0242, true, false, 0.0242],
	"hg_mid": [0.253, 0.0251, true, false, 0.0291],
	"hg_long": [0.363, 0.0250, true, true, 0.0291],
	"hg_walnut": [0.180, 0.0225, false, false, 0.0225],
	"hg_hive": [0.267, 0.0250, true, false, 0.0291],
	"hg_slick": [0.305, 0.0240, false, false, 0.0291],
	"hg_delta": [0.275, 0.0250, false, false, 0.0291],
	"hg_weave": [0.285, 0.0249, true, false, 0.0291],
	"hg_ribcage": [0.264, 0.0255, false, false, 0.0291],
	"hg_shroud": [0.220, 0.0245, false, false, 0.0215],
	"hg_keel": [0.285, 0.0340, false, false, 0.0291],
	"hg_cooler": [0.210, 0.0262, false, false, 0.0262],
	"hg_sled": [0.204, 0.0320, false, false, 0.0220],
	"hg_lattice": [0.298, 0.0249, true, false, 0.0291],
	"hg_slab": [0.334, 0.0285, true, false, 0.0291],
}

static func _slots(b: ModelBuilder, L: float, r_out: float, bottom: bool, sides: bool, front_sight: bool, top_y: float) -> void:
	b.anchor_at("mount", Vector3.ZERO)
	if bottom:
		b.anchor("slot:underbarrel", Transform3D(Basis(Vector3.RIGHT, PI), Vector3(L * 0.62, -r_out - 0.0042, 0)))
	if sides:
		b.anchor("slot:side_left", Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(L * 0.72, 0, -r_out - 0.0042)))
		b.anchor("slot:side_right", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(L * 0.72, 0, r_out + 0.0042)))
	if front_sight:
		b.anchor_at("slot:front_sight", Vector3(L - 0.022, top_y, 0))

static func _nut(b: ModelBuilder, r: float) -> void:
	# barrel nut and end cap rings, common to all guards
	var m := b.mb("alu")
	m.add_cyl(r, -0.0, 0.012, Transform3D.IDENTITY, 0.0014, 44)
	Kit.ribs(b.mb("steel_dark"), 0.002, 0.010, 3, r, 0.0014, 0.0006)

static func _qd(b: ModelBuilder, x: float, r: float, ang: float) -> void:
	# QD sling socket boss on the guard surface
	b.mb("steel_dark").add_cyl(0.0058, 0.0, 0.0022, Kit.radial(x, ang, r) * Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3.ZERO), 0.0005, 20)
	b.mb("hole").add_cyl(0.0034, 0.0, 0.0024, Kit.radial(x, ang, r) * Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3.ZERO), 0.0002, 14)

static func _clamp_bolts(b: ModelBuilder, x: float, r: float) -> void:
	# pinch-clamp bolts on the underside of the guard's rear
	for i in 2:
		Kit.hex_bolt(b.mb("steel_dark"), Vector3(x + i * 0.012, -r - 0.0002, 0.0055), Vector3(0, -1, 0), 0.0019)
		Kit.hex_bolt(b.mb("steel_dark"), Vector3(x + i * 0.012, -r - 0.0002, -0.0055), Vector3(0, -1, 0), 0.0019)
	b.mb("hole").add_box(Vector3(0.030, 0.0005, 0.0010), 0.0002, Transform3D(Basis.IDENTITY, Vector3(x + 0.006, -r - 0.0001, 0.0)))

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	if CAD.has(variant) and b.add_cad(variant):
		var c: Array = CAD[variant]
		_slots(b, c[0], c[1], c[2], c[3], true, c[4])
		b.meta["length"] = c[0]
		return
	if PartSignature.has(variant):
		PartSignature.build(variant, b)
		return
	var m := b.mb("alu")
	var poly := b.mb("polymer")
	var dk := b.mb("hole")
	var steel := b.mb("steel_dark")
	match variant:
		"hg_short":
			# round carbine guard with vent slots, polymer-lined; 0.17 long, outer radius 0.0215
			var L := 0.172
			var r := 0.0215
			var prof := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0, 0.0245), Vector2(0.004, 0.0245), Vector2(0.012, r), Vector2(L - 0.006, r), Vector2(L - 0.004, 0.0235), Vector2(L, 0.0235), Vector2(L, 0.0135), Vector2(0.012, 0.0135), Vector2(0.012, 0.0)])
			m.add_lathe(prof, 56, Transform3D.IDENTITY, 50.0)
			# polymer two-piece shell over the alu sleeve
			var sh := PackedVector2Array([Vector2(0.016, r), Vector2(0.016, r + 0.0026), Vector2(L - 0.012, r + 0.0026), Vector2(L - 0.012, r)])
			poly.add_lathe(sh, 56, Transform3D.IDENTITY, 50.0)
			# vent slots on four sides (rows of dark slots)
			for a in [0.0, 90.0, 180.0, 270.0]:
				for i in 8:
					var x := 0.032 + i * 0.0155
					dk.add_box(Vector3(0.0105, 0.0012, 0.0036), 0.0006, Kit.radial(x, a, r + 0.0026))
			# heat shield step and delta ring
			steel.add_cyl(0.0258, 0.0, 0.0045, Transform3D.IDENTITY, 0.001, 48)
			Kit.ribs(steel, 0.0005, 0.004, 3, 0.0258, 0.0012, 0.0006)
			Kit.rail_side(m, L * 0.62 - 0.03, L * 0.62 + 0.03, Vector3(L * 0.62, -r - 0.0016, 0), Vector3.DOWN)
			# slot lips (dark slot floors framed by a darker liner) and a polymer seam
			for a in [45.0, 135.0, 225.0, 315.0]:
				poly.add_box(Vector3(L - 0.040, 0.0008, 0.0012), 0.0003, Kit.radial(L * 0.5 + 0.004, a, r + 0.0026))
			_qd(b, 0.030, r + 0.0026, 90.0)
			_qd(b, 0.030, r + 0.0026, -90.0)
			_slots(b, L, r + 0.0006, true, false, true, r + 0.0026)
			b.meta["length"] = L
		"hg_mid":
			# free-float 9-inch octagonal rail handguard with side pockets, flush with the receiver rail
			var L2 := 0.236
			var ro := 0.0251
			var shell := Kit.ngon(ro / cos(PI / 8.0), 8, 22.5)
			var rp := MeshBuilder.rounded_poly(shell, 0.0028, 4)
			m.add_extrude(rp, L2, 0.0022, Kit.extrude_along_x(L2 * 0.5 + 0.006), 3)
			_nut(b, 0.0262)
			# top rail continues the receiver rail
			Kit.rail_top(m, 0.0, L2 + 0.012, 0.0255, 0.0215)
			# keyhole-style pockets along the lower flats and sides
			for a in [-45.0, 45.0, -90.0, 90.0, 135.0, -135.0]:
				for i in 7:
					var x := 0.036 + i * 0.027
					dk.add_box(Vector3(0.0205, 0.0016, 0.0042), 0.0012, Kit.radial(x, a, ro - 0.0003))
			Kit.rail_side(m, 0.115, 0.185, Vector3(0.15, -ro + 0.0012, 0), Vector3.DOWN)
			# end cap with a bevel ring
			steel.add_cyl(0.0273, L2 + 0.001, L2 + 0.012, Transform3D.IDENTITY, 0.0012, 44)
			# slot liners, anti-rotation tabs, clamp bolts, QD sockets and index numbers
			for a in [-45.0, 45.0, -90.0, 90.0, 135.0, -135.0]:
				for i in 7:
					steel.add_box(Vector3(0.0185, 0.0004, 0.0026), 0.0002, Kit.radial(0.036 + i * 0.027, a, ro - 0.00005))
			for s in [-1.0, 1.0]:
				m.add_box(Vector3(0.010, 0.004, 0.0040), 0.001, Transform3D(Basis.IDENTITY, Vector3(-0.003, 0.0225, s * 0.0158)))
			_clamp_bolts(b, 0.010, ro)
			_qd(b, 0.022, ro / cos(PI / 8.0) * 0.96, 90.0)
			_qd(b, 0.022, ro / cos(PI / 8.0) * 0.96, -90.0)
			var mk2 := b.mb("mark_white")
			for i in range(0, int((L2 + 0.012) / 0.010), 2):
				mk2.add_box(Vector3(0.0014, 0.0002, 0.0010), 0.0001, Transform3D(Basis.IDENTITY, Vector3(0.005 + i * 0.010, 0.0255 + 0.0047, 0.0083)))
			_slots(b, L2 + 0.012, ro, true, false, true, 0.0297)
			b.meta["length"] = L2 + 0.012
		_:
			# hg_long: 13.5-inch quad-rail free-float tube with rails on all four sides
			var L3 := 0.346
			var r3 := 0.0255
			var body := MeshBuilder.rounded_poly(Kit.ngon(r3 / cos(PI / 4.0) * 0.98, 4, 45.0), 0.0045, 5)
			m.add_extrude(body, L3, 0.0028, Kit.extrude_along_x(L3 * 0.5 + 0.006), 3)
			_nut(b, 0.0262)
			Kit.rail_top(m, 0.0, L3 + 0.012, 0.0255, 0.0215)
			Kit.rail_side(m, 0.03, L3 - 0.02, Vector3((L3 + 0.012) * 0.5, -r3 + 0.0, 0), Vector3.DOWN)
			Kit.rail_side(m, 0.05, L3 - 0.03, Vector3((L3 + 0.012) * 0.5, 0, r3 - 0.0), Vector3.BACK)
			Kit.rail_side(m, 0.05, L3 - 0.03, Vector3((L3 + 0.012) * 0.5, 0, -r3 + 0.0), Vector3.FORWARD)
			# slotted index numbers: tiny white marks on the side rail
			var mk := b.mb("mark_white")
			for i in 8:
				mk.add_box(Vector3(0.0008, 0.0002, 0.0018), 0.0001, Transform3D(Basis.IDENTITY, Vector3(0.07 + i * 0.03, 0.0255 + 0.0043, 0.0)))
			steel.add_cyl(0.0273, L3 + 0.001, L3 + 0.012, Transform3D.IDENTITY, 0.0012, 44)
			# rail bolts at the corners, clamp bolts and heat vents between the rails
			for xx in [0.020, L3 * 0.5, L3 - 0.010]:
				for a in [45.0, 135.0, -45.0, -135.0]:
					Kit.hex_bolt(steel, Kit.radial(xx, a, r3 * 1.30).origin, Kit.radial(xx, a, 1.0).origin.normalized(), 0.0018)
			for a in [45.0, 135.0, -45.0, -135.0]:
				for i in 9:
					dk.add_box(Vector3(0.0140, 0.0008, 0.0030), 0.0006, Kit.radial(0.040 + i * 0.033, a, r3 * 1.33))
			_clamp_bolts(b, 0.008, r3 + 0.0045)
			_slots(b, L3 + 0.012, r3 + 0.0, true, true, true, 0.0297)
			b.meta["length"] = L3 + 0.012
