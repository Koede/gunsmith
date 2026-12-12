class_name PartHandguard
extends RefCounted
## Handguards. Mount is the rear face at x=0 (barrel-nut seat). They wrap the barrel and offer rail slots.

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

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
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
			_slots(b, L3 + 0.012, r3 + 0.0, true, true, true, 0.0297)
			b.meta["length"] = L3 + 0.012
