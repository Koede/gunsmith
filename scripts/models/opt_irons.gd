extends RefCounted
## Iron sights: fronts (sight line 24 mm above the base), rears (16 mm) and fold-down pairs. See opt_common.gd.
## Fronts sit on a short base 22 x 16 mm; rears on 24 x 22 mm.

const O := preload("res://scripts/models/opt_common.gd")
const FOLD := [[0.0, 0.0], [0.3, 1.0], [0.8, 1.0], [1.0, 0.0]]

static func _foot(d: Draw, zone: String, x0: float, x1: float, h: float, hz: float) -> void:
	d.z(zone).solid([x0, -1.6, 0.6, x1, -1.6, 0.6, x1 - 1.4, h, 1.6, x0 + 1.4, h, 1.6], -hz, hz, 0.8)
	d.screw2((x0 + x1) * 0.5, h * 0.35, hz, 1.5, "slot", 0.4)

# --- fronts

static func opt_fat_hunter_bead(d: Draw) -> void:
	_foot(d, "metal", -14, 12, 5, 7)
	d.solid([-11, 4, 2, 8, 4, 2, 4, 14, 6, 2, 20, 1, -2, 20, 1, -4, 12, 6], -1.7, 1.7, 0.5)
	d.z("brass").ball(0, 23, 0, 3.6)

static func opt_glowvial_dot_post(d: Draw) -> void:
	_foot(d, "metal", -11, 11, 5, 8)
	d.box(-4, 4, 4, 24, -2.4, 2.4, 0.6)
	d.z("glow_green").cx(-4.5, -2, 1.5, 21.4, 0, 0.2)
	d.z("mark_white").tube(-4.4, -3.9, 2.1, 1.5, 21.4)
	d.z("glow_green").box2(-2, 2, 8, 16, 2.2, 2.7, 0.2)

static func opt_fiber_chaser(d: Draw) -> void:
	_foot(d, "alu", -16, 14, 4, 7)
	d.solid([-14, 3, 1, -8, 3, 1, -5, 24, 1, -9, 24, 1], -2, 2, 0.5).solid([6, 3, 1, 12, 3, 1, 10, 24, 1, 6, 24, 1], -2, 2, 0.5).box(-14, 12, 3, 9, -2.6, 2.6, 0.8)
	d.z("glow_red").cx(-10, 11, 1.4, 22, 0, 0.3)

static func opt_ring_ghost_front(d: Draw) -> void:
	_foot(d, "metal", -10, 10, 5, 7)
	d.solid([-5, 4, 2, 5, 4, 2, 2.4, 15, 1, -2.4, 15, 1], -2, 2, 0.5)
	d.tube(-2.4, 2.4, 9, 7.2, 23, 0, 0.5)
	d.z("steel_dark").box(-1, 1, 15, 21, -0.6, 0.6, 0.1)

static func opt_winged_guard_post(d: Draw) -> void:
	_foot(d, "metal", -13, 13, 6, 10)
	for s in [1.0, -1.0]:
		var pr := [-10, 4, 1, 10, 4, 1, 6, 18, 5, 4, 30, 3, -4, 30, 3, -6, 18, 5]
		var a: float = 6.6 * s
		var b: float = 10 * s
		d.z("metal").solid(pr, minf(a, b), maxf(a, b), 0.8, [Draw.oblong(0, 15, 9, 5, 90)])
	d.z("steel_dark").cy(0, 0, 5, 10, 3.6).cy(0, 0, 9, 24, 1.3, 0.2)

static func opt_knife_edge_match(d: Draw) -> void:
	_foot(d, "steel_dark", -20, 16, 4, 6)
	d.z("metal").solid([-18, 3, 1, 14, 3, 1, -2, 25, 0.4, -5, 25, 0.4], -0.8, 0.8, 0.3)
	d.z("brass").solid([-17, 4.6, 0, -6, 4.6, 0, -5.4, 12, 0], -1.2, 1.2, 0.2)
	d.z("steel_dark").box(-14, 8, 3, 6, -3, 3, 0.8)

static func opt_fused_post(d: Draw) -> void:
	d.z("metal").loft([[0, -1.5, 90, 13, 9, 4], [0, 4, 90, 11, 7, 3.4], [0, 10, 90, 5, 3.4, 3], [0, 18, 90, 3.4, 2, 4], [0, 24.5, 90, 3.2, 1.7, 5]], 0.8, 5)
	d.z("copper").at(0, 4.4, 0).plan([-11.6, -7.4, 4, 11.6, -7.4, 4, 11.6, 7.4, 4, -11.6, 7.4, 4], -0.6, 0.6, 0.4).home()

static func opt_insert_globe(d: Draw) -> void:
	_foot(d, "metal", -16, 16, 6, 7)
	d.box(-6, 6, 5, 12, -3.4, 3.4, 1)
	d.shell(d.circ(0, 0, 11, 28), -15, 15, 1.6, [d.win(0, 90, 14, 9), d.win(0, 0, 16, 5), d.win(0, 180, 16, 5)], 23)
	d.z("steel_dark").box(-0.7, 0.7, 13, 23, -0.7, 0.7, 0.1)
	d.z("brass").knurl("x", 23, 0, 13, 17, 12.2, 26, 0.6, 0.5)
	d.z("glass").cx(-0.4, 0.4, 9.2, 23, 0, 0)

static func opt_square_tower(d: Draw) -> void:
	_foot(d, "metal", -12, 12, 8, 9)
	d.solid([-10, 7, 1, 9, 7, 1, 4, 24, 0.6, -5, 24, 0.6], -3.4, 3.4, 0.5)
	d.z("steel_dark")
	for i in 7:
		d.box(-9.4 + i * 0.72, -8.0 + i * 0.72, 9 + i * 2, 10 + i * 2, -3.2, 3.2, 0.1)
	d.z("mark_white").box(-5.3, -4.9, 20, 23, -1.2, 1.2, 0)

static func opt_band_ramp(d: Draw) -> void:
	d.z("metal").solid([-44, -0.6, 0, 16, -0.6, 0, 16, 14, 3, 4, 15, 1, -44, 1, 0.4], -4, 4, 0.6)
	_steps(d)
	d.z("brass").tube(-4, 8, 13, 11.6, -11.4)
	d.z("metal").solid([0, 14, 0, 8, 14, 0, 5, 24, 0.6, 1.6, 24, 0.6], -1.2, 1.2, 0.3)
	d.z("ivory").cx(0.6, 2.4, 1.6, 22.6, 0, 0.3)

static func _steps(d: Draw) -> void:
	d.z("steel_dark")
	for i in 12:
		d.box(-34 + i * 3, -33 + i * 3, 2 + i * 0.9, 4.6 + i * 0.92, -3.4, 3.4, 0.1)

static func opt_hairline_pin(d: Draw) -> void:
	d.z("metal").cy(0, 0, -1.5, 3, 6.4, 1).cy(0, 0, 2, 7, 3, 0.8)
	d.z("steel_bright").turn_y([6, 0, 6, 1.4, 14, 0.9, 25, 0.7, 25, 0], 0, 0, 10)
	d.z("mark_white").ball(0, 25, 0, 1.0)

static func opt_folding_tall_front(d: Draw) -> void:
	O.base(d, -14, 14, 7, "alu", "thumb", 1)
	d.z("steel_dark").cz(6, 8, -9, 9, 3, 0.5)
	d.move("flip", "rotate", Vector3(0, 0, 1), -88, Vector3(6, 8, 0), FOLD)
	d.z("alu").solid([1, 5, 2, 10, 5, 2, 9, 20, 2, 3, 20, 2], -6, 6, 1.0).box2(2.4, 9, 18, 44, 5, 7.6, 1.0)
	d.box(2.4, 9, 41, 44, -7.6, 7.6, 1)
	d.z("steel_dark").cy(6, 0, 18, 24, 3.4, 0.4).cy(6, 0, 23, 35, 1.2, 0.1).still()

static func opt_shadow_post(d: Draw) -> void:
	_foot(d, "metal", -16, 14, 5, 8)
	d.box(-5, 4, 4, 24, -1.8, 1.8, 0.4)
	d.solid([-16, 24, 1, 12, 28, 2, 14, 31, 1, -16, 28, 1], -8, 8, 0.8)
	for s in [1.0, -1.0]:
		var a: float = 6.4 * s
		var b: float = 8 * s
		d.solid([2, 4, 1, 12, 4, 1, 12, 29, 0, 6, 28, 0], minf(a, b), maxf(a, b), 0.4)
	_louvres(d)

static func _louvres(d: Draw) -> void:
	d.z("steel_dark")
	for i in 5:
		d.box(-5.8, -4.8, 7 + i * 3.4, 8.6 + i * 3.4, -1.6, 1.6, 0.1)

# --- rears

static func _peep(d: Draw, x: float, y: float, ro: float, ri: float, t := 3.0, zone := "metal") -> void:
	d.z(zone).tube(x - t * 0.5, x + t * 0.5, ro, ri, y, 0, 0.6)

static func opt_peep_aperture(d: Draw) -> void:
	_foot(d, "metal", -12, 12, 5, 11)
	d.solid([-5, 4, 1, 5, 4, 1, 3, 10, 1, -3, 10, 1], -5, 5, 0.8)
	_peep(d, 0, 16, 7.4, 1.4, 4)
	d.z("steel_dark").turn([-4, 1.6, -2.4, 5.4, -1.9, 5.4, -1.9, 1.4], 16, 0, 24)
	d.knurl("z", 0, 8, 10, 15, 4, 14, 0.6)

static func opt_ghost_ring_wide(d: Draw) -> void:
	_foot(d, "metal", -10, 10, 4, 8)
	d.box(-2, 2, 3, 9, -2.4, 2.4, 0.6)
	_peep(d, 0, 17, 10.4, 8.6, 2.4)

static func opt_buckhorn_classic(d: Draw) -> void:
	d.z("metal").solid([-26, 0.4, 0.4, 10, -1.6, 0.4, 12, 3, 1, 4, 5, 2, -26, 3, 1], -5, 5, 0.6)
	d.sec([-12, 4, 2, 12, 4, 2, 14, 14, 5, 7, 26, 2.4, 6, 24, 1.4, 9, 16, 5, 1.6, 12, 1, 0, 13.4, 0, -1.6, 12, 1, -9, 16, 5, -6, 24, 1.4, -7, 26, 2.4, -14, 14, 5], 2, 6, 0.7)
	d.z("steel_dark").solid([-20, 3, 0, 1, 3, 0, 1, 10, 0, -3, 10, 0, -4, 8, 0, -8, 8, 0, -9, 6, 0, -13, 6, 0], -2, 2, 0.3)

static func opt_express_leaf(d: Draw) -> void:
	d.z("metal").solid([-24, -1.6, 1, 18, -1.6, 1, 16, 4, 2, -22, 4, 2], -8, 8, 0.8)
	var v := [-9, 0, 1, 9, 0, 1, 9, 12, 2, 1.6, 9, 0, 0, 7.6, 0, -1.6, 9, 0, -9, 12, 2]
	d.at(-12, 4, 0).sec(v, -1.2, 1.2, 0.4).z("mark_white").box(-1.5, -1.1, 1, 7, -0.4, 0.4, 0).home()
	d.move("leaf", "rotate", Vector3(0, 0, 1), 70, Vector3(0, 4, 0), FOLD)
	d.z("nickel").at(0, 4, 0, 0, 0, -70).sec(v, -1.2, 1.2, 0.4).home().still()
	d.z("brass").at(11, 4, 0, 0, 0, -78).sec(v, -1.2, 1.2, 0.4).home()
	d.z("steel_dark").cz(-12, 4, -9, 9, 1.4).cz(0, 4, -9, 9, 1.4).cz(11, 4, -9, 9, 1.4)
	d.text("1 2 3", -1, 0, 8, 1, 3)

static func opt_tangent_ladder(d: Draw) -> void:
	_foot(d, "metal", -30, 14, 5, 10)
	d.move("ladder", "rotate", Vector3(0, 0, 1), 82, Vector3(6, 6, 0), FOLD)
	d.z("metal").at(6, 6, 0, 0, 0, 0).sec([-10, -2, 2, 10, -2, 2, 10, 44, 3, -10, 44, 3], -1.6, 1.6, 0.5, [[-6, 4, 1, 6, 4, 1, 6, 39, 1, -6, 39, 1]])
	d.z("steel_bright").box(-3, 3, 16, 22, -12, 12, 0.8).z("steel_dark").knurl("z", 0, 19, 12, 15, 4, 14, 0.5)
	d.z("mark_white")
	for i in 9:
		d.box(-1.9, -1.5, 6 + i * 4, 6.6 + i * 4, 6.6, 9.4, 0)
	d.home().still()

static func opt_glowvial_night_notch(d: Draw) -> void:
	_foot(d, "metal", -11, 11, 5, 12)
	d.sec([-12, 4, 1, 12, 4, 1, 11, 19, 2, 2, 19, 0.3, 2, 13, 0.6, -2, 13, 0.6, -2, 19, 0.3, -11, 19, 2], -4, 6, 0.6)
	for s in [1.0, -1.0]:
		d.z("glow_green").cx(-4.6, -2, 1.5, 15.4, 6 * s, 0.2).z("mark_white").tube(-4.4, -3.9, 2.2, 1.5, 15.4, 6 * s)

static func opt_windage_micro_dial(d: Draw) -> void:
	_foot(d, "metal", -18, 14, 5, 11)
	d.box(-12, 8, 4, 10, -9, 9, 1)
	d.z("steel_dark").knurl("z", -2, 7.4, 9, 18, 5.6, 22, 0.7).knurl("y", 6, 0, 9, 14, 5, 20, 0.7)
	d.z("mark_white")
	for i in 6:
		d.box2(-7 + i * 2, -6.6 + i * 2, 3, 5, 10.9, 11.2, 0)
	d.z("metal").sec([-6, 9, 1, 6, 9, 1, 6, 19, 1, 1.4, 19, 0.2, 1.4, 14, 0.2, -1.4, 14, 0.2, -1.4, 19, 0.2, -6, 19, 1], -11, -8, 0.4)

static func opt_wedge_cut_fast(d: Draw) -> void:
	d.z("metal").solid([-18, -1.6, 0.6, 16, -1.6, 0.6, 16, 2, 1, -10, 19, 1, -18, 19, 1], -12, -5, 1.4).solid([-18, -1.6, 0.6, 16, -1.6, 0.6, 16, 2, 1, -10, 19, 1, -18, 19, 1], 5, 12, 1.4)
	d.solid([-18, -1.6, 0.6, 16, -1.6, 0.6, 16, 1, 1, -12, 10, 1, -18, 10, 1], -6, 6, 0.4)
	d.z("paint_orange").box2(-18.4, -17.8, 12, 17, 7, 10, 0.1)
	d.z("steel_dark").screw2(4, 1.6, 12, 1.8, "slot")

static func opt_armor_peep_hood(d: Draw) -> void:
	_foot(d, "metal", -15, 15, 6, 12)
	d.sec([-11, 5, 1, 11, 5, 1, 12, 18, 5, 7, 28, 5, -7, 28, 5, -12, 18, 5], -12, 12, 1.4, [d.circ(0, 17, 7.6, 24)])
	_peep(d, 0, 17, 8, 2.2, 2.4, "steel_dark")
	d.z("steel_dark").screw2(-8, 10, 11.4, 1.6).screw2(8, 10, 11.4, 1.6)

static func opt_dual_aperture_flip(d: Draw) -> void:
	_foot(d, "alu", -12, 12, 5, 11)
	d.z("alu").box2(-5, 5, 4, 14, 8, 11, 1)
	d.z("steel_dark").cz(0, 9, -12.4, 12.4, 2.4, 0.4)
	d.move("aperture", "rotate", Vector3(0, 0, 1), 90, Vector3(0, 9, 0), [[0.0, 0.0], [0.4, 1.0], [0.8, 1.0], [1.0, 0.0]])
	d.z("metal").box(-2, 2, 7, 13, -7, 7, 0.8)
	_peep(d, 0, 17, 7, 4.6, 3)
	d.at(0, 9, 0, 0, 0, 90)
	_peep(d, 0, 8, 6, 1.4, 3, "nickel")
	d.home().still()

static func opt_receiver_cheek_sight(d: Draw) -> void:
	d.z("metal").solid([-26, -3, 1, 14, -3, 1, 14, 3, 2, -4, 4, 2, -8, 9, 2, -22, 9, 2, -26, 4, 2], -8, 8, 1.0)
	d.box(-18, -11, 8, 17, -11, 11, 1.2)
	_peep(d, -14.5, 14, 8.2, 2, 5)
	d.z("wood").box2(-18.4, -10.6, 9, 16, 10.4, 15, 1.6)
	d.z("brass").screw2(4, 0, 8, 2.6, "slot")

static func opt_skeleton_notch(d: Draw) -> void:
	d.z("alu").sec([-12, -1.4, 1, 12, -1.4, 1, 12, 2, 1, 9.6, 3, 1, 9.6, 18, 1.4, 2, 18, 0.4, 2, 13, 1, -2, 13, 1, -2, 18, 0.4, -9.6, 18, 1.4, -9.6, 3, 1, -12, 2, 1], -2.6, 2.6, 0.5, [[-6.6, 2, 1, 6.6, 2, 1, 6.6, 10, 1, -6.6, 10, 1]])
	d.box2(-12, 10, -1.4, 1, 8.6, 11.6, 0.6)
	d.rod(Vector3(-11, 0, 8), Vector3(0, 11, 8.4), 1).rod(Vector3(-11, 0, -8), Vector3(0, 11, -8.4), 1)

static func opt_scope_clear_rear(d: Draw) -> void:
	O.base(d, -14, 16, 5, "alu", "bolt", 1)
	d.move("flip", "rotate", Vector3(0, 0, 1), 86, Vector3(-6, 5, 0), [[0.0, 0.0], [0.3, 1.0], [0.8, 1.0], [1.0, 0.0]])
	d.z("steel_dark").cz(-6, 5, -10, 10, 2.6, 0.4)
	d.z("alu").at(-6, 5, 0, 0, 0, 0).sec([-8, 0, 1, 8, 0, 1, 8, 14, 5, -8, 14, 5], -1.6, 1.6, 0.5, [d.circ(0, 8, 2.8)]).home().still()
	d.z("alu").box2(-2, 14, 4, 7, 9, 12, 0.8)

# --- fold-down pairs: rear at -X, front at +X, joined by a thin deck so they read as one set

static func _pair(d: Draw, zone: String, xr: float, xf: float, bolts := "bolt") -> void:
	O.base(d, xr - 13, xr + 13, 6, zone, bolts, 1)
	O.base(d, xf - 13, xf + 13, 6, zone, bolts, 1)
	d.z("steel_dark").box(xr + 12, xf - 12, 0.4, 2.0, -5, 5, 0.4)

static func _up(d: Draw, x: float, dir: float) -> void:
	d.move("flip_r" if x < 0 else "flip_f", "rotate", Vector3(0, 0, 1), 88 * dir, Vector3(x, 7, 0), FOLD)

static func opt_spring_flip_pair(d: Draw) -> void:
	_pair(d, "metal", -44, 44)
	_up(d, -44, -1)
	d.z("metal").box(-47, -41, 5, 26, -7, 7, 1.2)
	_peep(d, -44, 30, 7, 3, 4)
	d.still()
	_up(d, 44, 1)
	d.z("metal").box(41, 47, 5, 18, -6, 6, 1.2).box2(41.6, 46.4, 16, 36, 5, 7.4, 0.8)
	d.z("steel_dark").cy(44, 0, 17, 30, 1.4, 0.2).still()
	d.z("steel_bright").coil(-52, -46, 3.4, 0.8, 4, 7, 9).coil(46, 52, 3.4, 0.8, 4, 7, 9)

static func opt_glowvial_flip_pair(d: Draw) -> void:
	_pair(d, "alu", -44, 44)
	_up(d, -44, -1)
	d.z("alu").sec([-11, 5, 2, 11, 5, 2, 11, 32, 3, 3, 32, 0.4, 3, 25, 1, -3, 25, 1, -3, 32, 0.4, -11, 32, 3], -47, -42, 0.8)
	for s in [1.0, -1.0]:
		d.z("glow_green").cx(-47.6, -46, 1.8, 28, 7 * s, 0.2)
	d.still()
	_up(d, 44, 1)
	d.z("alu").solid([39, 5, 2, 49, 5, 2, 46, 31, 1, 42, 31, 1], -3, 3, 0.8)
	d.z("glow_green").cx(41, 43, 2, 28, 0, 0.2).still()
	d.z("glow_green").box2(-30, 30, 0.6, 1.6, 4.8, 5.4, 0.1)

static func opt_ultralite_polymer_flip(d: Draw) -> void:
	_pair(d, "polymer", -40, 40, "none")
	for x in [-40, 40]:
		_up(d, x, -1 if x < 0 else 1)
		d.z("polymer").sec([-9, 5, 3, 9, 5, 3, 6, 34, 6, -6, 34, 6], x - 1.8, x + 1.8, 0.6, [[-5, 9, 1, 5, 9, 1, 0, 17, 1], d.circ(0, 26, 4.6)])
		if x > 0:
			d.box(38.8, 41.2, 21, 27, -0.8, 0.8, 0.1)
		else:
			d.tube(-41, -39, 4.8, 1.6, 26)
		d.still()

static func opt_steel_duty_flip(d: Draw) -> void:
	_pair(d, "metal", -46, 46, "lever")
	for x in [-46, 46]:
		d.z("metal").box2(x - 11, x + 11, 4, 20, 8, 12.6, 1.4)
		d.z("steel_bright").cz(x, 9, -14, 14, 3.4, 0.6)
		_up(d, x, -1 if x < 0 else 1)
		d.z("metal").box(x - 3.4, x + 3.4, 6, 24, -7, 7, 1.4)
		if x < 0:
			_peep(d, x, 30, 9.4, 3, 6.8)
		else:
			d.tube(x - 3.4, x + 3.4, 9.4, 7, 30, 0, 0.6).z("steel_dark").box(x - 1.2, x + 1.2, 22, 31, -1.2, 1.2, 0.2)
		d.still()

static func opt_low_profile_fixed_backup(d: Draw) -> void:
	O.base(d, -52, -28, 5, "metal", "bolt", 1)
	O.base(d, 28, 52, 5, "metal", "bolt", 1)
	d.z("metal").sec([-9, 4, 1, 9, 4, 1, 7, 12, 1, 1.6, 12, 0.2, 1.6, 8, 0.2, -1.6, 8, 0.2, -1.6, 12, 0.2, -7, 12, 1], -46, -36, 0.8)
	d.solid([30, 4, 1, 46, 4, 1, 40, 12, 0.6, 37, 12, 0.6], -1.6, 1.6, 0.4)
	d.solid([-28, 0.4, 0, 28, 0.4, 0, 28, 3, 0, -28, 3, 0], -7, 7, 0.6, [Draw.oblong(0, 0, 0.1, 0.1)])
	d.z("mark_white").cx(36.6, 37.4, 1.0, 10.4, 0, 0)

static func opt_dual_height_backup(d: Draw) -> void:
	_pair(d, "alu", -42, 42)
	for x in [-42, 42]:
		d.z("alu").box2(x - 6, x + 6, 5, 26, 7.4, 10.4, 1)
		for i in 2:
			d.z("steel_dark").screw2(x, 11 + i * 10, 10.4, 2.0, "pin", 0.6)
		d.move("height_r" if x < 0 else "height_f", "slide", Vector3(0, 1, 0), 10, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.8, 1.0], [1.0, 0.0]])
		d.z("nickel").box(x - 2.4, x + 2.4, 7, 24, -7, 7, 0.8)
		if x < 0:
			_peep(d, x, 28, 6.4, 2.4, 4.6, "nickel")
		else:
			d.box(x - 1.4, x + 1.4, 23, 34, -1.3, 1.3, 0.2)
		d.still()

static func opt_auto_pop_release(d: Draw) -> void:
	_pair(d, "alu", -44, 44)
	d.z("polymer").box(-22, 22, 1.6, 10, -9, 9, 2)
	d.z("glow_amber").box2(-14, -6, 4.6, 7, 8.6, 9.4, 0.2)
	d.z("copper").wire([Vector3(-22, 5, 4), Vector3(-28, 9, 6), Vector3(-35, 7, 4)], 0.9, 4).wire([Vector3(22, 5, 4), Vector3(28, 9, 6), Vector3(35, 7, 4)], 0.9, 4)
	_up(d, -44, -1)
	d.z("alu").solid([-49, 5, 2, -40, 5, 2, -42, 24, 1, -46, 24, 1], -5, 5, 0.8)
	_peep(d, -44, 28, 7, 2.6, 4)
	d.still()
	_up(d, 44, 1)
	d.z("alu").solid([40, 5, 2, 49, 5, 2, 46, 24, 1, 42, 24, 1], -4, 4, 0.8).tube(42, 46, 7.6, 6, 28)
	d.z("steel_dark").box(43.4, 44.6, 21, 29, -0.7, 0.7, 0.1).still()

static func opt_silent_latch_flip(d: Draw) -> void:
	_pair(d, "polymer", -42, 42)
	for x in [-42, 42]:
		var s: float = -1.0 if x < 0 else 1.0
		d.z("rubber").box(x - 12 if x > 0 else x + 4, x - 4 if x > 0 else x + 12, 5, 8, -8, 8, 1)
		d.z("steel_bright").cy(x - 9 * s, 0, 7, 8.8, 3.6, 0.3)
		_up(d, x, s)
		d.z("polymer").sec([-8, 5, 2, 8, 5, 2, 8, 24, 4, 5, 34, 4, -5, 34, 4, -8, 24, 4], x - 2.2, x + 2.2, 0.8, [d.circ(0, 28, 3.6 if x > 0 else 2.0)])
		d.z("steel_bright").cx(x - 3 if x > 0 else x + 2, x - 2 if x > 0 else x + 3, 3.4, 15, 0, 0.2)
		if x > 0:
			d.z("steel_dark").box(x - 0.6, x + 0.6, 24, 28, -0.6, 0.6, 0)
		d.still()

static func opt_slot_hop_mini_iron(d: Draw) -> void:
	d.z("alu").box(-22, 22, 0, 4, -8, 8, 1)
	for i in 4:
		d.z("steel_dark").box(-18 + i * 10.4, -13 + i * 10.4, -2.4, 0.4, -8, 8, 0.4)
	d.z("paint_yellow").box2(-6, 6, 0.8, 3.4, 7.8, 10, 0.6)
	d.z("alu").sec([-6, 3, 1, 6, 3, 1, 6, 14, 1, 1.4, 14, 0.2, 1.4, 10, 0.2, -1.4, 10, 0.2, -1.4, 14, 0.2, -6, 14, 1], -20, -16, 0.5)
	d.solid([12, 3, 1, 21, 3, 1, 18, 14, 0.4, 16, 14, 0.4], -1.2, 1.2, 0.3)

static func opt_co_witness_twin(d: Draw) -> void:
	_pair(d, "alu", -56, 56)
	for x in [-56, 56]:
		_up(d, x, -1 if x < 0 else 1)
		d.z("alu").box(x - 3, x + 3, 5, 28, -5, 5, 1).tube(x - 3, x + 3, 8, 6, 33, 0, 0.6)
		d.z("glow_red" if x > 0 else "steel_dark").box(x - 0.6, x + 0.6, 26, 33, -0.6, 0.6, 0)
		if x < 0:
			d.z("steel_dark").tube(x - 1, x + 1, 6.2, 2.6, 33)
		d.still()
	d.z("paint_red").box(-40, 40, 1.8, 2.8, -1, 1, 0.2)
