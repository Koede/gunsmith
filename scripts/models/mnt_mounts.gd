extends RefCounted
## Optic mounts. The gun's rail plane is y=0 and the optic's rail plane is the slot height. +X is forward.

const C := preload("res://scripts/models/opt_common.gd")
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

static func _top(d: Draw, x0: float, x1: float, y: float, zone := "alu", x := NAN) -> void:
	d.z(zone).rail(x0, x1, y)
	d.slot("optic_mount", (x0 + x1) * 0.5 if is_nan(x) else x, y + 5.6, 0)

static func mnt_fixed_ring_pair(d: Draw) -> void:
	for x in [-38.0, 38.0]:
		C.base(d, x - 11, x + 11, 8, "metal", "bolt", 1)
		d.z("metal").tube(x - 8, x + 8, 10, 7, 14, 0, 0.8).box(x - 8, x + 8, 5, 24, -8, 8, 1.4)
		d.z("steel_dark").cz(x, 15, -9.6, 9.6, 2.4, 0.4)
	d.z("metal").box(-50, 50, 22, 25.4, -8, 8, 0.8)
	_top(d, -50, 50, 25, "metal")

static func mnt_quick_detach_lever(d: Draw) -> void:
	C.base(d, -46, 46, 9, "alu", "none")
	d.move("levers", "rotate", Vector3(0, 0, 1), 118, Vector3(-28, 1, 0), TURN)
	d.z("steel_bright").cz(-28, 1, 12, 19, 6, 0.8)
	d.z("paint_red").solid([-32, 5.6, 2, -20, 5.6, 2, 6, 3.4, 3, 8, -2, 3, -20, -3.6, 2, -32, -3.6, 2], 15.4, 18.6, 0.9)
	d.z("steel_dark").screw(-28, 1, 18.8, 1, 2.6, "slot").still()
	d.z("steel_bright").cz(24, 1, 12, 17, 5, 0.6).solid([20, 5, 2, 30, 5, 2, 42, 3, 2, 42, -1, 2, 30, -3, 2, 20, -3, 2], 15, 17.6, 0.6)
	d.z("steel_dark").cz(-28, 1, -17, -12, 5, 0.6).cz(24, 1, -17, -12, 5, 0.6)
	d.z("alu").box(-40, 40, 8, 13, -8.6, 8.6, 1)
	d.z("hole").side2(Draw.oblong(0, 5.4, 30, 3.4), 12, 13.2, 0)
	_top(d, -46, 46, 12.6)

static func mnt_one_piece_cantilever(d: Draw) -> void:
	C.base(d, -52, 8, 9, "alu", "bolt", 2)
	d.z("alu").body([-52, 6, 2, 6, 6, 4, 34, 17, 3, 80, 21, 2, 80, 28, 1, -44, 28, 2, -52, 22, 3], 17, 1.2, [], 1, "", [[-38, 11, 2, 2, 11, 3, 18, 18, 2, 20, 22, 1, -38, 22, 2]])
	_top(d, -48, 80, 27.6, "alu", 28)

static func mnt_low_profile_mount(d: Draw) -> void:
	d.z("metal").sec([-13, -3.6, 1, -10, -3.6, 0.4, -10.6, 0, 0, 10.6, 0, 0, 10, -3.6, 0.4, 13, -3.6, 1, 13, 1.6, 1, 11, 3, 1, -11, 3, 1, -13, 1.6, 1], -34, 34, 0.7)
	for x in [-24, 0, 24]:
		d.z("steel_dark").screw(x, -0.8, 13, 1, 2.4)
	_top(d, -34, 34, 2.6, "metal")

static func mnt_high_riser(d: Draw) -> void:
	C.base(d, -40, 40, 9, "alu", "thumb", 2)
	for x in [-28.0, 0.0, 28.0]:
		d.z("alu").solid([x - 11, 7, 1, x + 11, 7, 1, x + 6, 18, 4, x + 6, 32, 4, x + 11, 43, 1, x - 11, 43, 1, x - 6, 32, 4, x - 6, 18, 4], -8, 8, 1.2)
	d.box(-40, 40, 41, 45, -9, 9, 1)
	d.box(-36, 36, 23.4, 26.6, -3, 3, 0.8)
	_top(d, -40, 40, 44.6)

static func mnt_alloy_light_mount(d: Draw) -> void:
	C.base(d, -36, 36, 6.6, "alu", "bolt", 2)
	d.z("alu")
	for s in [1.0, -1.0]:
		for k in [[-32, 7, -18, 20], [-4, 7, -18, 20], [-4, 7, 14, 20], [30, 7, 14, 20]]:
			d.rod(Vector3(k[0], k[1], 7.4 * s), Vector3(k[2], k[3], 7.4 * s), 2.1)
	d.box(-34, 34, 18, 21.4, -8.4, 8.4, 0.9)
	for i in 4:
		d.z("hole").plan(d.circ(-24 + i * 16, 0, 4.6), 17.9, 18.1, 0)
	d.z("paint_blue").box2(-34, 34, 19, 20.4, 8.2, 8.9, 0.2)
	d.z("alu").rail(-34, 34, 21, 15.6, 4.4, 8)
	d.slot("optic_mount", 0, 25.4, 0)

static func mnt_heavy_steel_mount(d: Draw) -> void:
	C.base(d, -58, 58, 10, "metal", "bolt", 5)
	d.z("metal").sec([-13, 6, 0, 13, 6, 0, 13, 22, 3, 9, 26, 1, -9, 26, 1, -13, 22, 3], -58, 58, 1.6)
	for x in [-42, -14, 14, 42]:
		d.z("steel_dark").screw2(x, 16, 13, 4.4, "hex", 1.6)
	d.z("nickel").box2(-56, 56, 10.4, 11.4, 12.6, 13.4, 0.2)
	_top(d, -58, 58, 25.6, "metal")

static func mnt_tilt_mount(d: Draw) -> void:
	C.base(d, -46, 46, 8, "alu", "bolt", 2)
	d.z("alu").box(30, 46, 7, 18, -9, 9, 1.4)
	d.z("steel_dark").cz(38, 16, -11, 11, 4, 0.6)
	d.z("brass").solid([-42, 7, 0.4, -14, 7, 0.4, -14, 15, 0.4, -42, 21, 0.4], -7, 7, 0.6)
	d.move("wedge", "rotate", Vector3(0, 0, 1), 5, Vector3(38, 16, 0), TURN)
	d.z("steel_dark").knurl("z", -28, 17, -16, -9, 6, 20, 0.9).knurl("z", -28, 17, 9, 16, 6, 20, 0.9)
	d.at(38, 20, 0, 0, 0, -4).z("alu").box(-84, 8, -4, 1.4, -9, 9, 1).rail(-84, 8, 1).home().still()
	for i in 6:
		d.z("mark_white").side2(Draw.rect(-41 + i * 3.4, -40.4 + i * 3.4, 9, 11 + (2 if i % 5 == 0 else 0)), 6.8, 7.4, 0)
	d.slot("optic_mount", 0.4, 29.4, 0, 0, 0, -4)

static func mnt_absolute_co_witness_mount(d: Draw) -> void:
	C.base(d, -26, 26, 8, "alu", "thumb", 1)
	d.z("alu").sec([-10, 6, 0, 10, 6, 0, 8.6, 16, 2, 10, 24, 1, -10, 24, 1, -8.6, 16, 2], -26, 26, 1.2, [Draw.rect(-4.4, 4.4, 10, 21, 2)])
	d.z("paint_green").side2(Draw.oblong(-14, 15, 9, 1.6, 90), 8.4, 9.4, 0.1)
	d.z("mark_white").text("EVEN", 0, 13, 9, 1, 4).text("EVEN", 0, 13, 9, -1, 4)
	_top(d, -26, 26, 23.6)

static func mnt_lower_third_mount(d: Draw) -> void:
	C.base(d, -28, 28, 8, "metal", "lever", 1)
	for s in [1.0, -1.0]:
		d.z("metal").solid([-28, 6, 1, 28, 6, 1, 20, 18, 5, 24, 32, 1, -24, 32, 1, -20, 18, 5], minf(5.4 * s, 9.4 * s), maxf(5.4 * s, 9.4 * s), 0.9, [[-9, 11, 2, 9, 11, 2, 11, 27, 2, -11, 27, 2]])
	d.box(-24, 24, 29, 33, -9.4, 9.4, 0.8)
	d.z("paint_orange").side2(Draw.oblong(-17.6, 26, 5, 1.4, 90), 9.2, 9.9, 0.1)
	_top(d, -28, 28, 32.6, "metal")

static func mnt_magnifier_pivot_mount(d: Draw) -> void:
	C.base(d, -24, 24, 8, "alu", "lever", 1)
	d.z("alu").box(-22, 22, 6, 20, -15, -8, 1.4)
	d.move("pivot", "rotate", Vector3(1, 0, 0), 92, Vector3(0, 16, -13), TURN)
	d.z("steel_bright").cx(-28, 28, 4, 16, -13, 0.8)
	d.z("alu").sec([-13, 11, 2, 9, 11, 3, 9, 17, 2, 3, 20, 1, -13, 20, 3], -18, 18, 1)
	for x in [-13.0, 13.0]:
		d.tube(x - 5, x + 5, 19, 15.6, 37, 0, 0.8)
		d.box(x - 5, x + 5, 16, 22, -8, 8, 1)
		d.z("steel_dark").cz(x, 57, -6, 6, 2, 0.4).z("alu").box(x - 5, x + 5, 54.6, 59.6, -4.4, 4.4, 0.8)
	d.still()
	d.z("paint_red").cz(0, 13, 8, 12.4, 4, 0.8)

static func mnt_linked_zero_mount(d: Draw) -> void:
	C.base(d, -44, 44, 8, "alu", "bolt", 2)
	d.z("alu").box(-44, 44, 6, 26, -10, 10, 2)
	var z := ["glow_red", "glow_green", "glow_blue"]
	d.move("drum", "rotate", Vector3(1, 0, 0), 120, Vector3(0, 16, 14), TURN)
	for i in 3:
		d.z("steel_dark").knurl("x", 16, 14, -30 + i * 20, -14 + i * 20, 8.6, 22, 0.8, 0.8)
		d.z(z[i]).tube(-14 + i * 20, -10 + i * 20, 8, 5, 16, 14)
	d.still()
	d.z("steel_bright").cx(-36, 36, 3, 16, 14, 0.6)
	d.z("alu").box(-40, -33, 9, 23, 8, 20, 1.6).box(32, 39, 9, 23, 8, 20, 1.6)
	d.z("copper").wire([Vector3(-30, 18, -10), Vector3(-24, 12, -13), Vector3(0, 20, -13), Vector3(24, 12, -13), Vector3(30, 18, -10)], 1.4, 5)
	_top(d, -44, 44, 25.6)

static func mnt_shock_isolator_mount(d: Draw) -> void:
	C.base(d, -48, 48, 9, "alu", "bolt", 3)
	d.move("float", "slide", Vector3(-1, 0, 0), 5, Vector3.ZERO, [[0.0, 0.0], [0.12, 1.0], [0.3, -0.5], [0.5, 0.25], [1.0, 0.0]])
	d.z("alu").box(-38, 38, 24, 28, -10, 10, 1.2).box(-10, 10, 13, 25, -5, 5, 1)
	_top(d, -38, 38, 27.6)
	d.still()
	for x in [-28, 28]:
		for zz in [-7.0, 7.0]:
			d.z("rubber")
			for k in 3:
				d.turn_y([9 + k * 5, 3.4, 11.5 + k * 5, 5.4, 14 + k * 5, 3.4], x, zz, 16)
	for s in [1.0, -1.0]:
		d.z("alu").box(43 * s - 4, 43 * s + 4, 8, 22, -9, 9, 1)
		for zz in [-3.6, 3.6]:
			d.z("copper").coil(minf(10 * s, 39 * s), maxf(10 * s, 39 * s), 2.8, 0.7, 7, 17, zz)

static func mnt_slide_adjust_mount(d: Draw) -> void:
	C.base(d, -60, 60, 8, "alu", "bolt", 3)
	d.z("steel_bright").box(-58, 58, 7, 12, -6, 6, 0.6)
	for i in 12:
		d.z("steel_dark").box2(-55 + i * 10, -53 + i * 10, 8, 11, 5.4, 6.4, 0)
	d.move("carriage", "slide", Vector3(1, 0, 0), 22, Vector3.ZERO, TURN)
	d.z("alu").sec([-13, 8, 1, -7, 8, 0.4, -7, 12.6, 0, 7, 12.6, 0, 7, 8, 0.4, 13, 8, 1, 13, 17, 2, 9, 20, 1, -9, 20, 1, -13, 17, 2], -32, 32, 1)
	d.z("steel_dark").knurl("z", 0, 12.6, 12, 21, 7, 20, 0.9).z("paint_yellow").cz(0, 12.6, 20.6, 21.6, 3.4, 0.2)
	d.z("mark_white").solid([-20, 9, 0, -18, 13, 0, -22, 13, 0], 12.8, 13.3, 0)
	_top(d, -32, 32, 19.6)
	d.still()
