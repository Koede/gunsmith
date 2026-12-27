extends RefCounted
## The Ridge triggers. Same layout as trg_triggers.gd: pivot at the origin, blade down, finger on the +X side.

const T := preload("res://scripts/models/trg_triggers.gd")

static func trg_ridge_curve(d: Draw) -> void:
	T._hub(d, "steel_bright", 8.4)
	d.z("steel_bright").solid(T._sw(39, 11, 5, 9, 4.4), -4, 4, 1.8)
	d.z("metal").side2([-2.4, -10, 2, 1.4, -10, 2, 0.4, -22, 2, -2.6, -22, 2], 3.6, 4.4, 0.3).still()

static func trg_ridge_flat(d: Draw) -> void:
	T._hub(d, "metal", 8.4)
	d.z("metal").solid([-6, -2, 0, 4, -2, 0, 6, -38, 1.4, 0, -38, 1.4, -5, -14, 5], -3.4, 3.4, 1)
	d.z("nickel").solid([4, -6, 0.4, 7, -6, 0.4, 9, -39, 0.6, 5.6, -39, 0.6], -5.6, 5.6, 0.9).still()

static func trg_talon_hook(d: Draw) -> void:
	T._hub(d, "steel_dark", 9)
	d.z("steel_dark").solid([-8, -2, 0, 5, -2, 0, 2, -14, 8, 4, -26, 10, 14, -32, 6, 27, -22, 0.4, 20, -36, 9, 8, -41, 9, -4, -30, 12, -7, -14, 8], -4, 4, 1.8)
	d.z("nickel").wire([Vector3(3.6, -12, 0), Vector3(4, -24, 0), Vector3(13, -32, 0), Vector3(25, -23.4, 0)], 1.3, 6, 8).still()

static func trg_saddle_wide(d: Draw) -> void:
	T._hub(d, "metal", 8)
	d.z("metal").solid(T._sw(37, 8, 3, 8, 4, 2), -2.6, 2.6, 0.8)
	d.z("leather").loft([[3.4, -6, -96, 2, 7, 3], [2, -14, -96, 3.4, 10.6, 3], [3, -24, -80, 3.6, 11, 3], [8, -34, -58, 3, 9.6, 3], [10.4, -38, -54, 1.6, 6, 3]], 1, 5)
	for y in [-14.0, -26.0]:
		for s in [1.0, -1.0]:
			d.z("brass").ball(4.6 if y > -20 else 6.6, y, 8.6 * s, 1.5)
	d.still()

static func trg_lattice_skel(d: Draw) -> void:
	T._hub(d, "alu", 9, 3)
	d.z("alu").solid([-8, -2, 0, 5, -2, 0, 8, -40, 1.4, -3, -40, 3, -8, -16, 6], -3, 3, 0.8, [[-5, -9, 1, 3, -9, 1, -4, -18, 1], [4, -13, 1, 4.8, -24, 1, -3, -22, 1], [-2, -26, 1, 5, -28, 1, 5.6, -36, 1, 0, -36, 1.4]])
	d.z("paint_blue").solid([4.6, -7, 0, 6, -7, 0, 9, -39.6, 0.4, 7.4, -39.6, 0], -3.6, 3.6, 0.5).still()

static func trg_grater_serr(d: Draw) -> void:
	T._hub(d, "steel_bright", 8)
	d.z("steel_bright").solid(T._sw(38, 9, 4, 8, 5), -3.6, 3.6, 1)
	for i in 9:
		var s := 0.16 + i * 0.095
		var x := 4.0 + 9.0 * s * s - 16.0 * s * (1.0 - s)
		d.z("steel_dark").at(x, -3 - s * 35, 0, 0, 0, 4 + s * 22).solid([-1, 1.3, 0, 2.2, 0, 0.2, -1, -1.3, 0], -5, 5, 0.3).home()
	d.still()

static func trg_latchface(d: Draw) -> void:
	T._hub(d, "polymer", 8.4)
	d.z("polymer").solid([-6, -2, 0, 5, -2, 0, 8, -39, 1.6, 1, -39, 1.6, -5, -16, 5], -5, 5, 1.6)
	d.still().move("tab", "rotate", Vector3(0, 0, 1), -10, Vector3(3, -8, 0), T.PULL)
	d.z("paint_red").solid([4, -8, 1, 8.4, -11, 1, 10.6, -33, 2, 6, -34, 1], -1.7, 1.7, 0.6)
	d.z("nickel").cz(3.6, -8.4, -5.6, 5.6, 1.6, 0.3).still()

static func trg_longbow(d: Draw) -> void:
	T._hub(d, "metal", 7.4)
	d.z("wood").solid(T._sw(45, 21, 8, 8, 3), -3.4, 3.4, 1.4)
	d.z("nickel").wire([Vector3(3, -5, 0), Vector3(-1.6, -16, 0), Vector3(1.4, -30, 0), Vector3(12, -40, 0), Vector3(24, -45, 0)], 0.8, 6, 8)
	d.z("brass").ball(24.4, -45.2, 0, 2.2).still()

static func trg_drop_toe(d: Draw) -> void:
	T._hub(d, "nickel", 8)
	d.z("nickel").solid([-5, -2, 0, 4, -2, 0, 4, -28, 2, 0, -38, 2, -4, -28, 4], -3, 3, 0.9)
	d.loft([[2.4, -24, -90, 3, 3, 4], [5, -34, -80, 4.4, 5, 4], [7, -40.6, -80, 6, 8, 4]], 0.8, 3).still()

static func trg_tuner_adj(d: Draw) -> void:
	T._hub(d, "metal", 8.4)
	d.z("metal").solid([-7, -2, 0, 2, -2, 0, 2, -36, 1, -4, -36, 1], -3, 3, 0.8)
	d.z("hole").side2(Draw.oblong(-1.4, -20, 20, 3, 88), 2.8, 3.3, 0)
	d.z("paint_orange").solid([3, -7, 0.6, 7, -7, 0.6, 9, -39, 0.8, 5, -39, 0.8], -5, 5, 0.9)
	for y in [-14, -28]:
		d.z("brass").cx(-8, 5, 1.6, y, 0, 0.2).knurl("x", y, 0, -9, -5.6, 3, 12, 0.7, 0.3)
	d.still()

static func trg_wedge_comp(d: Draw) -> void:
	T._hub(d, "alu", 8)
	d.z("paint_red").loft([[0, -3, -90, 4.4, 2.2, 6], [2, -20, -86, 4.4, 5, 6], [4.4, -39, -84, 4.6, 9, 6]], 0.8, 4)
	for i in 4:
		var w := 2.8 + i * 1.5
		d.z("steel_dark").at(5.6 + i * 0.7, -15 - i * 6.2, 0).box(-1, 1.6, -1.2, 1.2, -w, w, 0.4).home()
	d.still()

static func trg_channel_flute(d: Draw) -> void:
	T._hub(d, "nickel", 8.4)
	for s in [1.0, -1.0]:
		var a: float = 1.4 * s
		var b: float = 5.0 * s
		d.z("nickel").solid(T._sw(39, 10, 4, 9, 5), minf(a, b), maxf(a, b), 1.1)
	d.z("copper").solid(T._sw(36, 8, 4, 6, 3, 1.6), -1.6, 1.6, 0.2).still()

static func trg_grippad(d: Draw) -> void:
	T._hub(d, "metal", 8)
	d.z("metal").solid(T._sw(40, 10, 4, 7, 4, 3), -2.8, 2.8, 0.8)
	d.z("rubber").solid(T._sw(36, 9, 4, 6, 6, 6, 8), -5, 5, 2)
	for i in 4:
		for s in [1.0, -1.0]:
			d.z("paint_green").ball(1.0 + i * i * 0.6, -13 - i * 6, 4.8 * s, 1.2)
	d.still()

static func trg_gilt_match(d: Draw) -> void:
	T._hub(d, "brass", 7.4, 3)
	d.z("steel_dark").solid(T._sw(38, 9, 4, 6, 2.6, 2), -1.7, 1.7, 0.5)
	d.z("brass").solid(T._sw(39, 10, 4, 2.4, 2, 5, 7), -4.4, 4.4, 0.8)
	for s in [1.0, -1.0]:
		d.z("brass").at(-1.6, -13, 1.6 * s).cz(0, 0, -0.5, 0.5, 2.4, 0.3).home()
	d.still()

static func trg_twostep(d: Draw) -> void:
	T._hub(d, "metal", 8.4)
	d.z("metal").solid([-6, -2, 0, 4, -2, 0, 5, -18, 0.6, 11, -20, 1.4, 13, -40, 1.4, 4, -40, 2, -4, -18, 4], -4, 4, 1.2)
	d.z("paint_blue").solid([3.8, -5, 0, 5.4, -5, 0, 6.4, -17.6, 0.4, 4.6, -17.6, 0], -4.6, 4.6, 0.5)
	d.z("paint_orange").solid([10.8, -21.6, 0, 12.4, -21.6, 0.4, 14.4, -39, 0.4, 12.6, -39, 0], -4.6, 4.6, 0.5).still()
