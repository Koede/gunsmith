extends RefCounted
## Butt pads (front plane x=0, they grow to -X, face about 112 x 36 round the middle) and cheek rests
## (stand on the comb at y=0, about 100 long, their skirts hang down both sides).

const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]
const KICK := [[0.0, 0.0], [0.1, 1.0], [0.45, 0.0], [1.0, 0.0]]

static func _face(w := 36.0, h := 112.0) -> Array:
	return Draw.rect(-w * 0.5, w * 0.5, -h * 0.5, h * 0.5, minf(w * 0.44, 15))

static func _plate(d: Draw, zone := "steel_dark", t := 3.0) -> void:
	d.z(zone).sec(_face(35, 111), -t, 0, 0.4)

static func btp_rubber_slab_pad(d: Draw) -> void:
	_plate(d)
	d.z("rubber").sec(_face(), -20, -2, 2.4)
	for i in 9:
		d.sec(Draw.rect(-15, 15, -46 + i * 11, -41 + i * 11, 1.4), -22.4, -19, 0.8)

static func btp_tilt_pivot_pad(d: Draw) -> void:
	_plate(d, "alu", 5)
	d.z("steel_bright").ball(-13, 0, 0, 13).z("alu").turn([-4, 18, -8, 17, -9, 13], 0, 0, 28)
	d.move("tilt", "rotate", Vector3(0, 0, 1), 12, Vector3(-13, 0, 0), TURN)
	d.z("alu").sec(_face(38, 114), -26, -20, 1.2)
	d.z("rubber").solid([-25, 56, 5, -33, 54, 8, -30, 0, 60, -33, -54, 8, -25, -56, 5], -18, 18, 3).still()

static func btp_spring_cell_pad(d: Draw) -> void:
	_plate(d, "metal", 4)
	d.move("press", "slide", Vector3(1, 0, 0), 9, Vector3.ZERO, KICK)
	d.z("metal").sec(_face(37, 113), -29, -24, 0.8)
	d.z("rubber").sec(_face(36, 112), -34, -28.6, 1.8).still()
	for i in 5:
		for s in [1.0, -1.0]:
			d.z("copper").coil(-25, -3, 6, 1.3, 4, -44 + i * 22, 9 * s)

static func btp_hard_cap_plate(d: Draw) -> void:
	d.z("metal").solid([0, 57, 1, -8, 57, 5, -13, 0, 80, -8, -57, 5, 0, -57, 1], -19, 19, 3)
	for y in [-36, 36]:
		d.z("nickel").cx(-13.4, -8, 5.4, y, 0, 0.6).z("hole").box(-13.8, -13, y - 0.8, y + 0.8, -4.4, 4.4, 0)
	d.z("metal")
	for i in 5:
		for k in 3:
			d.cx(-14.4, -9, 2.6, -20 + i * 10, -10 + k * 10, 1)

static func btp_hook_plate(d: Draw) -> void:
	d.z("metal").solid([0, 55, 1, -6, 56, 2, -26, 78, 6, -78, 82, 5, -84, 72, 5, -40, 66, 10, -16, 44, 16, -14, 0, 60, -16, -44, 14, -36, -60, 8, -52, -58, 4, -48, -72, 6, -16, -66, 8, -5, -55, 2, 0, -55, 1], -9, 9, 2.4)
	d.z("rubber").solid([-6, 44, 6, -18, 40, 6, -17, 0, 50, -18, -40, 6, -6, -44, 6], -17, 17, 2.4)
	d.z("steel_dark").screw2(-60, 75, 9, 3, "hex").screw2(-34, -65, 9, 3, "hex")
	_plate(d, "metal", 4)

static func btp_slick_skid_pad(d: Draw) -> void:
	_plate(d, "alu")
	d.z("nickel").loft([[0, 0, 0, 55, 17, 3], [-6, 0, 0, 56, 18, 2.8], [-15, 0, 0, 50, 15, 2.6], [-20, 0, 0, 34, 9, 2.4]], 3, 6, 36)
	d.z("paint_orange").sec(_face(38, 114), -5, -2, 0.6, [_face(33, 109)])

static func btp_dense_foam_pad(d: Draw) -> void:
	_plate(d)
	d.z("fabric").loft([[-1, 0, 0, 54, 16, 3.4], [-6, 0, 0, 58, 20, 3], [-26, -1, 0, 58, 20, 3], [-36, -2, 0, 50, 15, 2.8]], 5, 6, 36)
	for i in 3:
		d.z("rubber").cx(-37.6, -30, 5, -26 + i * 26, 0, 1.6)
	d.z("steel_dark").sec(_face(42, 118), -17, -15, 0.4, [_face(38, 114)])

static func btp_dual_density_pad(d: Draw) -> void:
	_plate(d)
	d.z("rubber").solid([-2, 56, 3, -16, 56, 5, -12, 28, 14, -18, 0, 14, -12, -28, 14, -16, -56, 5, -2, -56, 3], -18, 18, 1.2)
	d.z("paint_red").solid([-15.6, 56, 4, -26, 54, 9, -28, 0, 70, -26, -54, 9, -15.6, -56, 4, -11.4, -28, 14, -17.4, 0, 14, -11.4, 28, 14], -18, 18, 1.8)
	for i in 4:
		d.z("hole").solid(Draw.oblong(-22, -36 + i * 24, 12, 4, 90), -18.4, 18.4, 0)

static func btp_counterweight_pad(d: Draw) -> void:
	d.z("metal").sec(_face(40, 116), -34, 0, 3)
	for y in [-34, 0, 34]:
		d.z("brass").cx(-37, -30, 12.5, y, 0, 1.4).z("steel_dark").cx(-37.6, -36, 5, y, 0, 0.2)
	d.z("steel_dark").sec(_face(41.4, 117.4), -20, -16, 0.4)

# ---------------------------------------------------------------- cheek rests

static func _saddle(d: Draw, zone: String, x0 := -50.0, x1 := 50.0, drop := 14.0, hw := 17.0, top := 6.0, t := 3.0) -> void:
	d.z(zone).sec([-hw, -drop, 1, -hw + t, -drop, 1, -hw + t, -1, 4, hw - t, -1, 4, hw - t, -drop, 1, hw, -drop, 1, hw, top - 4, 6, hw * 0.6, top, 5, -hw * 0.6, top, 5, -hw, top - 4, 6], x0, x1, 1)

static func chk_foam_riser(d: Draw) -> void:
	_saddle(d, "fabric", -48, 48, 18)
	d.z("fabric").loft([[-50, 9, 0, 6, 12, 2.6], [-40, 12, 0, 11, 17, 2.6], [0, 13, 0, 13, 18, 2.6], [40, 12, 0, 11, 17, 2.6], [50, 9, 0, 6, 12, 2.6]], 4, 5)
	for x in [-30.0, 30.0]:
		d.z("steel_dark").box(x - 7, x + 7, -19, -4, -19, -17, 0.6).box(x - 7, x + 7, -19, -4, 17, 19, 0.6)

static func chk_hard_polymer_riser(d: Draw) -> void:
	_saddle(d, "polymer", -52, 52, 20)
	d.z("polymer").solid([-52, 4, 1, 52, 4, 1, 46, 30, 6, -46, 30, 6], -11, 11, 3.4, [Draw.oblong(-24, 14, 30, 11), Draw.oblong(16, 14, 34, 11)])
	d.loft([[-50, 30, 0, 4, 12, 3], [0, 31, 0, 5, 15, 3], [50, 30, 0, 4, 12, 3]], 3, 4)
	d.z("steel_dark").screw2(-34, -12, 17, 3.4).screw2(34, -12, 17, 3.4)

static func chk_ratchet_comb(d: Draw) -> void:
	_saddle(d, "metal", -46, 46, 16)
	d.move("comb", "slide", Vector3(0, 1, 0), 14, Vector3.ZERO, TURN)
	d.z("steel_bright")
	for x in [-26.0, 26.0]:
		d.box(x - 5, x + 5, -8, 26, -3, 3, 0.6)
		for i in 5:
			d.box(x + 4.6, x + 7, 6 + i * 4, 8 + i * 4, -3, 3, 0.3)
	d.z("polymer").loft([[-50, 27, 0, 4, 12, 3], [-36, 28, 0, 6, 16, 3], [36, 28, 0, 6, 16, 3], [50, 27, 0, 4, 12, 3]], 3, 4).still()
	d.z("steel_dark").knurl("z", 0, 0, 16, 25, 11, 22, 1.2, 1).z("paint_red").solid([-3, 10, 1, 3, 10, 1, 12, 24, 2, 7, 26, 2], 17, 20, 0.6)

static func chk_wick_leather_wrap(d: Draw) -> void:
	_saddle(d, "leather", -54, 54, 30, 18, 6, 3)
	d.z("leather").loft([[-46, 6, 0, 2, 10, 2.4], [0, 7, 0, 5, 16, 2.4], [46, 6, 0, 2, 10, 2.4]], 2, 4)
	for i in 7:
		var x := -42.0 + i * 14
		d.z("brass").screw2(x, -24, 18, 2.4, "pin", 0.6)
		d.z("fabric").wire([Vector3(x, -24, 19), Vector3(x + 4, -31, 10), Vector3(x + 8, -33, 0), Vector3(x + 11, -31, -10), Vector3(x + 14, -24, -19)], 1.5, 3)

static func chk_gel_face_pad(d: Draw) -> void:
	_saddle(d, "steel_dark", -46, 46, 12)
	for i in 5:
		for k in 3:
			d.z("paint_blue").at(-34 + i * 17, 7, -11 + k * 11).turn_y([-3, 8.4, 2, 8.4, 6, 6, 7.6, 0], 0, 0, 6).home()
	d.z("steel_dark").box(-46, 46, 3, 7, -18.4, -16.4, 0.6).box(-46, 46, 3, 7, 16.4, 18.4, 0.6)

static func chk_heated_pad(d: Draw) -> void:
	_saddle(d, "rubber", -50, 50, 16, 17, 8)
	d.z("glow_red")
	var pts := []
	for i in 9:
		pts.append(Vector3(-40 + i * 10, 8.4, 9 if i % 2 else -9))
	d.wire(pts, 1.4, 5)
	d.z("polymer").box(-16, 16, -12, 2, 16, 25, 2).z("glow_amber").cz(-7, -5, 25, 25.8, 2.6, 0.2).z("paint_red").cz(6, -5, 24, 27, 4, 0.6)
	d.z("rubber").wire([Vector3(16, -6, 21), Vector3(32, -10, 22), Vector3(44, 0, 19), Vector3(42, 7, 12)], 1.6, 5)

static func chk_swing_cheek_arc(d: Draw) -> void:
	d.z("metal").box(-44, -34, -10, 4, -17, 17, 2).box(34, 44, -10, 4, -17, 17, 2)
	d.z("steel_bright").cx(-42, 42, 4, 6, 0, 0.6)
	d.move("swing", "rotate", Vector3(1, 0, 0), 96, Vector3(0, 6, 0), TURN)
	d.at(0, 6, 0, 48)
	d.z("alu").box(-30, -22, -3, 16, -3, 3, 1).box(22, 30, -3, 16, -3, 3, 1)
	d.z("polymer").loft([[-44, 16, 0, 3, 11, 2.6], [-30, 19, 0, 5, 16, 2.6], [30, 19, 0, 5, 16, 2.6], [44, 16, 0, 3, 11, 2.6]], 3, 4).home().still()

static func chk_strap_rest(d: Draw) -> void:
	d.z("metal").box(-50, -40, -12, 18, -17, 17, 2.4).box(40, 50, -12, 18, -17, 17, 2.4)
	d.z("fabric").solid([-46, 15, 1, -46, 19, 1, 0, 14, 60, 46, 19, 1, 46, 15, 1, 0, 10, 60], -13, 13, 0.6)
	d.z("steel_dark").strap([10, 17, 14, 19, 24, 18.6, 28, 16], 30, 2).z("steel_bright").screw2(-45, 0, 17, 3).screw2(45, 0, 17, 3)

static func chk_weighted_block(d: Draw) -> void:
	_saddle(d, "metal", -44, 44, 18)
	d.z("metal").box(-44, 44, 4, 21, -15, 15, 4)
	for i in 3:
		d.z("brass").cz(-26 + i * 26, 11, -16.4, 16.4, 7.4, 1).z("steel_dark").screw2(-26 + i * 26, 11, 16.4, 3, "hex", 0.4)
	d.z("rubber").box(-40, 40, 20.4, 23.6, -13, 13, 1.4)

static func chk_prone_wedge(d: Draw) -> void:
	_saddle(d, "polymer", -52, 52, 14)
	d.z("polymer").solid([-52, 3, 1, 52, 3, 1, 50, 8, 3, -44, 28, 6, -52, 26, 5], -16, 16, 4)
	d.z("rubber").at(0, 17.4, 0, 0, 0, -12).box(-44, 46, -1, 3, -13, 13, 1.4)
	for i in 6:
		d.z("steel_dark").box(-36 + i * 14, -34 + i * 14, 2.6, 3.4, -11, 11, 0)
	d.home()
