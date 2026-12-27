extends RefCounted
## Compensators, flash hiders, brakes, hybrids and shell chokes. The device seats on the barrel's shoulder at x=0 and points +X.
## The bore stays open all the way through. Side vents are real openings.

const B := preload("res://scripts/models/brl_common.gd")
const PULSE := [[0.0, 0.0], [0.08, 1.0], [0.4, 0.0], [1.0, 0.0]]
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

static func _collar(d: Draw, r := 11.0, zone := "metal", flats := true) -> void:
	B.tube(d.z(zone), [-6, r - 0.8, -5.2, r, 8, r, 8, r - 0.6], 6.4, 28)
	if flats:
		d.z(zone).sec(Draw.gon(0, 0, r + 1.0, 6, 30, 1), -3, 5, 0.6, [d.circ(0, 0, r - 2, 16)])

static func _baffle(d: Draw, zone: String, x: float, r: float, bore := 4.6, w := 2.4) -> void:
	d.z(zone).tube(x, x + w, r, bore, 0, 0, 0.3)

# ---------------------------------------------------------------- compensators

static func mz_single_baffle_cap(d: Draw) -> void:
	_collar(d, 11.4)
	d.z("metal").shell(d.circ(0, 0, 12, 30), 6, 34, 2.6, [d.win(20, 90, 14, 12, 3), d.win(20, 40, 14, 5, 2), d.win(20, 140, 14, 5, 2)])
	_baffle(d, "metal", 30, 11.6, 4.6, 4)

static func mz_two_chamber_klaxon(d: Draw) -> void:
	_collar(d, 11.4)
	d.z("metal").shell(d.circ(0, 0, 12, 30), 6, 40, 2.4, [d.win(17, 90, 12, 13, 2), d.win(32, 90, 10, 13, 2)])
	for x in [23, 38]:
		_baffle(d, "metal", x, 11.6, 4.6, 3)
	B.tube(d.z("brass"), [40, 11, 44, 11.6, 54, 16, 60, 17.4, 62, 17], 4.6, 32)
	d.z("hole").tube(61.4, 61.8, 15, 4.8)

static func mz_slant_cut_ramp(d: Draw) -> void:
	_collar(d, 11)
	d.z("metal").shell(d.circ(0, 0, 11.6, 32), 6, 34, 4.4, [])
	d.solid([33, -11.6, 0.4, 66, -11.6, 0.4, 66, -8, 0.4, 33, 9, 0.4], 7, 9.6, 0.4).solid([33, -11.6, 0.4, 66, -11.6, 0.4, 66, -8, 0.4, 33, 9, 0.4], -9.6, -7, 0.4)
	d.solid([33, -12, 0.6, 67, -12, 1, 67, -9, 0.6, 33, -7, 0.6], -9, 9, 1)
	for i in 4:
		d.z("steel_dark").box2(38 + i * 6, 39.4 + i * 6, -11, 2 - i * 3.4, 9.3, 9.9, 0)

static func mz_horizontal_slot(d: Draw) -> void:
	_collar(d, 11)
	d.z("metal").shell([-13, -8, 3, 13, -8, 3, 13, 8, 3, -13, 8, 3], 6, 60, 2.6, [d.win(18, 0, 7, 9, 2), d.win(30, 0, 7, 9, 2), d.win(42, 0, 7, 9, 2), d.win(18, 180, 7, 9, 2), d.win(30, 180, 7, 9, 2), d.win(42, 180, 7, 9, 2)])
	for x in [23, 35, 47, 57]:
		d.z("metal").sec([-11.4, -6.4, 2, 11.4, -6.4, 2, 11.4, 6.4, 2, -11.4, 6.4, 2], x, x + 2.4, 0.2, [d.circ(0, 0, 4.6, 14)])

static func mz_jetport_dual_axis(d: Draw) -> void:
	_collar(d, 11)
	var w := []
	for x in [16, 32, 48]:
		for a in [45, 135]:
			w.append(d.win(x, a, 9, 6, 3))
		for a in [0, 180]:
			w.append(d.win(x + 8, a, 5, 5, 2.5))
	d.z("metal").shell(d.circ(0, 0, 12.4, 32), 6, 62, 3, w)
	for x in [16, 32, 48]:
		for s in [1.0, -1.0]:
			d.z("nickel").at(x, 9.4, 9.4 * s, 45 * s).turn_y([0, 3, 0, 5, 3, 4.6, 4, 3.4, 4, 2.6, 0, 2.6], 0, 0, 16).home()
	_baffle(d, "metal", 58, 12, 4.6, 5)

static func mz_pistol_slide_comp(d: Draw) -> void:
	d.z("metal").solid([-2, -9, 2, 34, -9, 2, 34, 6, 3, 28, 13, 2, -2, 13, 2], -12, -4.6, 1.2).solid([-2, -9, 2, 34, -9, 2, 34, 6, 3, 28, 13, 2, -2, 13, 2], 4.6, 12, 1.2)
	d.solid([-2, -9, 1, 34, -9, 2, 34, -4.6, 0, -2, -4.6, 0], -5, 5, 0.6).solid([-2, 4.6, 0, 4, 4.6, 0, 4, 13, 0.6, -2, 13, 1], -5, 5, 0.4).solid([14, 4.6, 0, 19, 4.6, 0, 19, 13, 0.6, 14, 13, 0.6], -5, 5, 0.4).solid([28, 4.6, 0, 33, 4.6, 0, 33, 8, 0.6, 28, 13, 0.6], -5, 5, 0.4)
	for i in 4:
		d.z("steel_dark").side2(Draw.oblong(4 + i * 5, 3, 12, 1.6, 75), 11.4, 12.3, 0)

static func mz_bleed_valve_switchable(d: Draw) -> void:
	_collar(d, 11)
	d.z("metal").shell(d.circ(0, 0, 11.4, 30), 6, 56, 3, [d.win(24, 90, 20, 7, 3), d.win(24, 30, 20, 5, 2), d.win(24, 150, 20, 5, 2)])
	d.move("valve", "rotate", Vector3(1, 0, 0), 45, Vector3.ZERO, TURN)
	d.z("copper").shell(d.circ(0, 0, 14, 32), 12, 38, 2.2, [d.win(25, 90, 16, 8, 3), d.win(25, 0, 16, 8, 3), d.win(25, 180, 16, 8, 3)])
	d.at(25, 0, 0, -50).cy(0, 0, 13, 21, 2.4, 0.6).ball(0, 21, 0, 3.4).home().still()
	d.z("paint_green").box2(40, 44, -2, 2, 11, 11.8, 0).z("paint_red").box2(46, 50, -2, 2, 11, 11.8, 0)
	_baffle(d, "metal", 52, 11, 4.6, 4)

static func mz_mini_flip_pocket(d: Draw) -> void:
	B.tube(d.z("alu"), [-5, 9.6, 0, 10, 18, 10, 20, 9], 5, 28)
	d.move("flip", "rotate", Vector3(0, 0, 1), 74, Vector3(4, 10.4, 0), TURN)
	d.z("steel_bright").cz(4, 10.4, -6, 6, 1.8, 0.3).solid([4, 9.8, 0.4, 20, 9.8, 0.4, 24, 14, 1, 4, 13, 1], -5, 5, 0.6).still()
	d.z("hole").solid(Draw.oblong(13, 10, 9, 3), -2.5, 2.5, 0)

static func mz_cyclone_spiral(d: Draw) -> void:
	_collar(d, 11)
	for k in 4:
		var pts := []
		for i in 18:
			var a := i * 0.26 + k * PI / 2
			pts.append(Vector3(7 + i * 3.0, sin(a) * 10, cos(a) * 10))
		d.z("nickel" if k % 2 else "metal").wire(pts, 2.6, 2, 10)
	B.tube(d.z("metal"), [54, 12, 55, 13, 63, 13, 64, 12], 4.6, 32)
	d.z("steel_dark").tube(6, 56, 6.6, 4.6)

static func mz_heavy_weighted_comp(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 13, -5, 14, 10, 14, 12, 18, 40, 18, 42, 15], 6.4, 36)
	for i in 8:
		d.z("steel_dark").at(0, 0, 0, i * 45.0).box(15, 37, 16.4, 18.8, -1.6, 1.6, 0.4).home()
	d.z("metal").shell(d.circ(0, 0, 14.6, 32), 40, 72, 3.4, [d.win(52, 90, 14, 12, 3), d.win(52, 25, 14, 8, 3), d.win(52, 155, 14, 8, 3)])
	_baffle(d, "metal", 62, 14, 5.4, 8)

static func mz_raceway_carbon(d: Draw) -> void:
	_collar(d, 10.6, "nickel")
	d.z("carbon").shell([-10, -10, 4, 10, -10, 4, 12, 2, 4, 7, 12, 4, -7, 12, 4, -12, 2, 4], 8, 60, 2, [d.win(22, 90, 9, 8, 2, 20), d.win(35, 90, 9, 8, 2, 20), d.win(48, 90, 9, 8, 2, 20)])
	for x in [27, 40, 53]:
		_baffle(d, "nickel", x, 9.4, 4.6, 1.8)
	d.z("paint_red").shell([-10.4, -10.4, 4, 10.4, -10.4, 4, 12.4, 2, 4, 7.4, 12.4, 4, -7.4, 12.4, 4, -12.4, 2, 4], 9, 12, 1, [])

static func mz_reflex_mirror_port(d: Draw) -> void:
	_collar(d, 11)
	B.tube(d.z("metal"), [8, 10, 40, 8, 44, 8], 4.6, 28)
	d.z("steel_bright")
	for i in 3:
		var x := 26.0 + i * 13
		d.turn([x, 4.6, x + 3, 9, x + 10, 17 - i * 2, x + 11.4, 17 - i * 2, x + 5, 8.6, x + 3.4, 4.6, x, 4.6], 0, 0, 36)

static func mz_shell_vent_comp(d: Draw) -> void:
	var w := []
	for x in [22, 34, 46, 58]:
		for a in [35, 62, 118, 145]:
			w.append(d.win(x, a, 7, 4.6, 2.3))
	B.tube(d.z("steel_bright"), [-28, 9.4, -2, 9.4, -2, 10, 0, 10], 8.2, 28)
	d.z("metal").shell(d.circ(0, 0, 13, 34), 0, 74, 3.4, w)
	d.z("steel_dark").knurl("x", 0, 0, 2, 12, 13.8, 34, 0.7, 0.6)

# ---------------------------------------------------------------- flash hiders

static func mz_cinder_bladed(d: Draw) -> void:
	_collar(d, 11)
	for i in 4:
		d.at(0, 0, 0, i * 90.0 + 45).z("metal").solid([6, 5, 0, 54, 5.4, 0, 66, 12, 0.6, 60, 13.4, 1, 20, 11.4, 2, 6, 11, 0], -2.4, 2.4, 0.7).home()
	d.z("paint_orange").tube(8, 10, 11.2, 9)

static func mz_closed_tine_tube(d: Draw) -> void:
	_collar(d, 11)
	var w := []
	for i in 5:
		w.append(d.win(32, 90 + i * 72.0, 40, 5.4, 2.7))
	d.z("metal").shell(d.circ(0, 0, 11.4, 30), 6, 60, 3.4, w)
	B.tube(d.z("metal"), [55, 11.4, 56, 12.6, 63, 12.6, 64, 11.8], 5, 30)

static func mz_dusk_ring(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 11, -5, 12, 6, 13, 9, 12.4, 10, 11], 6.4, 32)
	for i in 12:
		d.z("hole").at(0, 0, 0, i * 30.0).cy(4, 0, 12, 13.1, 1.3, 0).home()
	d.z("glow_violet").tube(-3, -1.6, 12.4, 11)

static func mz_spark_veil(d: Draw) -> void:
	_collar(d, 11)
	d.z("nickel")
	for i in 16:
		var a := i * TAU / 16
		d.rod(Vector3(7, sin(a) * 9.4, cos(a) * 9.4), Vector3(56, sin(a + 0.6) * 15, cos(a + 0.6) * 15), 0.7).rod(Vector3(7, sin(a) * 9.4, cos(a) * 9.4), Vector3(56, sin(a - 0.6) * 15, cos(a - 0.6) * 15), 0.7)
	d.z("metal").tube(30, 32, 13.2, 11.6).tube(54, 58, 16, 13.8)

static func mz_torch_splitter(d: Draw) -> void:
	_collar(d, 11)
	for s in [1.0, -1.0]:
		var pr := [6, -9, 2, 30, -9, 2, 62, -11, 1, 62, 11, 1, 30, 9, 2, 6, 9, 2]
		var a: float = 6 * s
		var b: float = 9 * s
		d.z("metal").at(0, 0, 0, 0, -8 * s).solid(pr, minf(a, b), maxf(a, b), 0.8, [Draw.oblong(44, 0, 26, 5)]).home()
	d.z("metal").box(8, 26, -9, -6, -8, 8, 0.6).box(8, 26, 6, 9, -8, 8, 0.6)

static func mz_pistol_mini_tines(d: Draw) -> void:
	B.tube(d.z("metal"), [-5, 9, -4, 10, 8, 10, 9, 9.4], 5, 28)
	for i in 6:
		d.at(0, 0, 0, i * 60.0).z("metal").solid([7, 6, 0, 24, 6.4, 0, 27, 9, 1, 24, 10, 1, 7, 9.6, 0], -1.7, 1.7, 0.5).home()

static func mz_heavy_cage_magnum(d: Draw) -> void:
	_collar(d, 14, "metal")
	for i in 6:
		d.at(0, 0, 0, i * 60.0).z("metal").box(6, 66, 10.6, 16, -3, 3, 1).home()
	for x in [24, 44, 64]:
		B.tube(d.z("metal"), [x, 16.4, x + 0.6, 17, x + 7.4, 17, x + 8, 16.4], 9, 36)
	d.z("steel_dark").tube(6, 24, 9, 5.4)

static func mz_muzzle_shroud_hide(d: Draw) -> void:
	_collar(d, 12)
	B.tube(d.z("metal"), [2, 12, 6, 19, 10, 20, 78, 20, 80, 19], 16.8, 40)
	for i in 5:
		d.z("steel_dark").tube(18 + i * 12, 20 + i * 12, 20.6, 19)
	d.z("steel_dark").tube(6, 60, 8, 5.4)
	d.z("rubber").tube(72, 80, 20.8, 19.6, 0, 0, 0.6)

static func mz_shell_cup_hider(d: Draw) -> void:
	B.tube(d.z("steel_bright"), [-28, 9.4, -2, 9.4], 8.2, 28)
	B.tube(d.z("metal"), [-2, 12, 0, 13, 14, 13, 24, 17, 46, 20, 50, 19.4], 16, 38)
	for i in 6:
		d.z("hole").at(0, 0, 0, i * 60.0).cy(36, 0, 17.6, 19.3, 3.4, 0).home()
	d.z("steel_dark").tube(10, 13, 13.8, 12)

static func mz_mirage_breaker(d: Draw) -> void:
	_collar(d, 11)
	B.tube(d.z("metal"), [6, 11, 60, 11, 62, 10], 4.8, 30)
	d.z("alu").solid([-6, 14, 1, 58, 14, 1, 66, 20, 2, -14, 20, 2], -9, 9, 0.8, [Draw.oblong(4, 17, 10, 2.4), Draw.oblong(20, 17, 10, 2.4), Draw.oblong(36, 17, 10, 2.4), Draw.oblong(52, 17, 8, 2.4)])
	for x in [6, 46]:
		d.box(x - 3, x + 3, 8, 15, -4, 4, 0.8)
	for i in 5:
		d.z("steel_dark").box(-6 + i * 14, -1 + i * 14, 19.8, 20.3, -6, 6, 0)

# ---------------------------------------------------------------- brakes

static func mz_pepperpot(d: Draw) -> void:
	var w := []
	for r in 5:
		for k in 8:
			w.append(d.win(14 + r * 9.4, k * 45.0 + (22.5 if r % 2 else 0.0), 5.4, 5.4, 2.7))
	_collar(d, 11.6)
	d.z("metal").shell(d.circ(0, 0, 12.4, 32), 6, 62, 3.4, w)
	d.z("steel_dark").tube(6, 60, 7.4, 4.8)

static func mz_double_baffle_thunder(d: Draw) -> void:
	_collar(d, 13)
	B.tube(d.z("metal"), [6, 11, 64, 11], 5.4, 30)
	for x in [18, 42]:
		for s in [1.0, -1.0]:
			d.z("metal").at(x, 0, 0, 0, -24 * s).box(0, 6, -13, 13, minf(6 * s, 26 * s), maxf(6 * s, 26 * s), 1.2).home()
		d.z("hole").box2(x + 6, x + 14, -7, 7, 10.4, 11.3, 0)
	d.z("metal").box(60, 68, -13, 13, -14, 14, 2)
	d.z("hole").cx(67.8, 68.2, 5.4, 0, 0, 0)

static func mz_cutaway_radial(d: Draw) -> void:
	_collar(d, 13.4)
	for i in 4:
		d.at(0, 0, 0, i * 90.0 + 45).z("metal").box(6, 72, 9, 15.6, -2.4, 2.4, 0.8).home()
	for i in 4:
		B.tube(d.z("metal"), [14 + i * 16, 15.4, 15 + i * 16, 16, 21 + i * 16, 16, 22 + i * 16, 15.4], 5.4, 36)

static func mz_rear_port_thunderfin(d: Draw) -> void:
	_collar(d, 13)
	B.tube(d.z("metal"), [6, 11, 70, 11, 72, 10], 5.4, 30)
	for i in 3:
		for s in [1.0, -1.0]:
			var x := 62.0 - i * 19
			d.z("metal").plan([x, 8 * s, 0, x + 6, 8 * s, 0, x - 10, 27 * s, 2, x - 19, 28 * s, 1] if s < 0 else [x - 19, 28, 1, x - 10, 27, 2, x + 6, 8, 0, x, 8, 0], -11 + i, 11 - i, 1)
			d.z("hole").box2(x - 9, x - 1, -6, 6, 10.4, 11.3, 0)

static func mz_dual_direction_crown(d: Draw) -> void:
	_collar(d, 11)
	d.z("metal").shell(d.circ(0, 0, 12, 32), 6, 46, 3, [d.win(18, 90, 10, 8, 3), d.win(34, 90, 10, 8, 3), d.win(18, 0, 10, 8, 3), d.win(34, 0, 10, 8, 3), d.win(18, 180, 10, 8, 3), d.win(34, 180, 10, 8, 3)])
	_baffle(d, "metal", 25, 11.4, 4.6, 3)
	B.tube(d.z("metal"), [44, 12, 46, 13, 52, 13, 53, 12], 4.8, 32)
	for i in 8:
		d.at(0, 0, 0, i * 45.0).z("brass").solid([51, 9, 0, 54, 9, 0, 62, 13.6, 0, 54, 13, 0, 51, 13, 0], -2.6, 2.6, 0.4).home()

static func mz_muzzle_anchor(d: Draw) -> void:
	_collar(d, 14)
	for i in 5:
		d.z("metal").sec([-19, -13, 5, 19, -13, 5, 19, 11, 5, -19, 11, 5], 12 + i * 13, 18 + i * 13, 1, [d.circ(0, 0, 5.4, 16)])
	d.box(8, 72, -15, -10, -12, 12, 1.4).box(8, 72, 9, 12.6, -5, 5, 1)
	d.z("steel_dark").solid([62, -15, 1, 72, -15, 1, 68, -26, 4, 54, -29, 1, 58, -22, 3], -4, 4, 1)

static func mz_dragonfly_light(d: Draw) -> void:
	_collar(d, 10, "alu")
	B.tube(d.z("alu"), [6, 8.6, 60, 8, 66, 9, 68, 8], 4.8, 26)
	for i in 2:
		for s in [1.0, -1.0]:
			d.z("alu").at(26 + i * 22, 2, 0, -26.0 * s).plan([-7, 5 * s, 2, 7, 5 * s, 2, 11, 24 * s, 6, 2, 29 * s, 5, -4, 22 * s, 5] if s > 0 else [-4, -22, 5, 2, -29, 5, 11, -24, 6, 7, -5, 2, -7, -5, 2], -0.9, 0.9, 0.4, [Draw.oblong(2, 18 * s, 13, 4, 80)]).home()
	d.z("paint_blue").tube(60, 63, 9.4, 7.8)

static func mz_dust_guard_desert(d: Draw) -> void:
	_collar(d, 11.4)
	d.z("fabric").shell([-12, -12, 2, 12, -12, 2, 12, 4, 4, 6, 12, 4, -6, 12, 4, -12, 4, 4], 6, 62, 3, [d.win(18, 90, 8, 8, 2), d.win(32, 90, 8, 8, 2), d.win(46, 90, 8, 8, 2), d.win(18, 45, 8, 6, 2), d.win(32, 45, 8, 6, 2), d.win(46, 45, 8, 6, 2), d.win(18, 135, 8, 6, 2), d.win(32, 135, 8, 6, 2), d.win(46, 135, 8, 6, 2)])
	for x in [24, 38, 56]:
		_baffle(d, "metal", x, 10.4, 4.6, 2.6)
	d.z("metal").box(4, 64, -14, -11, -14, 14, 1)

static func mz_magnum_rated_brake(d: Draw) -> void:
	_collar(d, 14)
	d.z("nickel").shell([-15, -13, 3, 15, -13, 3, 15, 13, 3, -15, 13, 3], 6, 74, 3.4, [d.win(20, 0, 11, 16, 2), d.win(38, 0, 11, 16, 2), d.win(56, 0, 11, 16, 2), d.win(20, 180, 11, 16, 2), d.win(38, 180, 11, 16, 2), d.win(56, 180, 11, 16, 2)])
	for x in [27, 45, 63, 70]:
		d.z("nickel").sec([-12.6, -10.6, 2, 12.6, -10.6, 2, 12.6, 10.6, 2, -12.6, 10.6, 2], x, x + 4, 0.4, [d.circ(0, 0, 5.6, 16)])
	d.at(40, 13, 0, -90).text("MAG", 0, -4, 0, 1, 8, "steel_dark").home()

static func mz_colossus_jumbo(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 14, -4, 16, 14, 16, 18, 14], 6.4, 36)
	for i in 2:
		var x := 18.0 + i * 38
		d.z("metal").sec([-30, -16, 6, 30, -16, 6, 30, 16, 6, -30, 16, 6], x + 24, x + 32, 2, [d.circ(0, 0, 7, 20)])
		d.box(x - 4, x + 26, 12, 17, -26, 26, 1.6).box(x - 4, x + 26, -17, -12, -26, 26, 1.6)
		d.sec([-12, -13, 2, 12, -13, 2, 12, 13, 2, -12, 13, 2], x - 6, x + 2, 1, [d.circ(0, 0, 7, 20)])
		d.screw2(x + 6, 14.4, 25.8, 1.8)
	d.z("paint_red").sec([-30.4, -16.4, 6, 30.4, -16.4, 6, 30.4, 16.4, 6, -30.4, 16.4, 6], 82, 85, 0.4, [d.circ(0, 0, 7, 20)])

static func mz_brake_mount_integral(d: Draw) -> void:
	B.tube(d.z("metal"), [-10, 9, -6, 10, 0, 11, 58, 13, 64, 13, 66, 11], 5, 34)
	for i in 5:
		d.z("hole").at(12 + i * 10, 0, 0).side2(Draw.oblong(0, 0, 15, 4.6, 65), 9, 12.6, 0).home()
	for x in [-2, 3]:
		d.z("copper").tube(x, x + 2, 11.8, 10)

static func mz_shell_brake_ring(d: Draw) -> void:
	B.tube(d.z("steel_bright"), [-28, 9.4, -2, 9.4], 8.2, 28)
	d.z("metal").shell(d.circ(0, 0, 14.4, 36), -1, 30, 3.6, [d.win(14, 0, 16, 12, 5), d.win(14, 180, 16, 12, 5)])
	d.z("steel_dark").tube(2, 4, 15.2, 13).tube(25, 27, 15.2, 13)

# ---------------------------------------------------------------- hybrids and tools

static func mz_brake_flash_combo(d: Draw) -> void:
	_collar(d, 11)
	d.z("metal").shell(d.circ(0, 0, 12.4, 32), 6, 34, 3, [d.win(19, 0, 14, 11, 2), d.win(19, 180, 14, 11, 2)])
	_baffle(d, "metal", 30, 11.8, 4.6, 5)
	for i in 3:
		d.at(0, 0, 0, i * 120.0 + 90).z("metal").solid([33, 5, 0, 70, 6.6, 0.4, 72, 10, 1, 68, 12, 1, 33, 11.8, 0], -3, 3, 0.8).home()
	d.z("paint_orange").tube(34, 36, 12.8, 11)

static func mz_comp_can_mount(d: Draw) -> void:
	_collar(d, 11.4)
	d.z("metal").shell(d.circ(0, 0, 12, 32), 6, 36, 3, [d.win(20, 90, 16, 9, 3), d.win(20, 45, 16, 5, 2), d.win(20, 135, 16, 5, 2)])
	_baffle(d, "metal", 32, 11.4, 4.6, 5)
	for i in 6:
		d.at(0, 0, 0, i * 60.0).z("steel_bright").solid([37, 8, 0, 44, 8, 0, 44, 12, 0, 40, 13, 0.6, 37, 11, 0], -3, 3, 0.4).home()
	B.nose(d, 62, 4.6, 7.4)
	d.z("metal").tube(36, 46, 9, 4.6)

static func mz_training_adapter(d: Draw) -> void:
	_collar(d, 10.6, "metal", false)
	d.z("paint_yellow").sec([-13, -13, 3, 13, -13, 3, 13, 13, 3, -13, 13, 3], 6, 38, 2.4, [d.circ(0, 0, 3, 14)])
	d.z("steel_dark").screw2(22, 0, 13, 4, "slot", 1.2)
	d.text("BLANK", 22, 7, 13, 1, 3.6, "steel_dark").text("BLANK", 22, 7, 13, -1, 3.6, "steel_dark")
	d.z("steel_bright").wire([Vector3(26, 12, 0), Vector3(28, 22, 0), Vector3(38, 23, 0), Vector3(40, 12, 0)], 1.6, 4)

static func mz_muzzle_dust_cover(d: Draw) -> void:
	d.z("rubber").turn([-8, 10, -9, 12, -5, 13, 0, 12.4, 16, 12.4, 26, 10.6, 32, 5, 33, 0], 0, 0, 34)
	d.z("paint_red").tube(4, 9, 12.8, 11.6)
	d.z("rubber").wire([Vector3(-6, -11, 0), Vector3(-14, -20, 0), Vector3(-8, -26, 0), Vector3(2, -22, 0), Vector3(2, -12, 0)], 1.4, 5)

static func mz_barrel_weight_sleeve(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 11, -4, 13, 6, 13, 8, 16.6, 76, 16.6, 78, 14], 6, 40)
	for i in 3:
		d.z("nickel").tube(14 + i * 20, 28 + i * 20, 17.4, 16, 0, 0, 0.6)
		for k in 3:
			d.z("steel_dark").at(21 + i * 20, 0, 0, 90 + k * 120.0).cy(0, 0, 17, 18, 2.2, 0.3).home()

static func mz_harmonic_tuner(d: Draw) -> void:
	_collar(d, 10.6)
	B.tube(d.z("steel_bright"), [6, 9, 60, 9, 62, 8], 5, 28)
	d.move("weight", "slide", Vector3(1, 0, 0), 14, Vector3.ZERO, TURN)
	B.tube(d.z("brass"), [20, 13.4, 21, 14.4, 38, 14.4, 39, 13.4], 9, 36)
	d.knurl("x", 0, 0, 24, 35, 15.4, 36, 0.8, 0.8).still()
	d.z("mark_white")
	for i in 12:
		d.box2(10 + i * 4, 10.5 + i * 4, -(3 if i % 4 == 0 else 1.6), (3 if i % 4 == 0 else 1.6), 8.6, 9.3, 0)

static func mz_barrel_damper_ring(d: Draw) -> void:
	B.tube(d.z("metal"), [-5, 10.6, 26, 10.6], 6, 28)
	for i in 4:
		d.z("rubber").at(0, 0, 0).turn([-2 + i * 7, 10, -1 + i * 7, 15, 1 + i * 7, 16.6, 3 + i * 7, 15, 4 + i * 7, 10], 0, 0, 34, 60)
	d.z("nickel").tube(25, 28, 13, 6)

static func mz_hydraulic_muzzle_damper(d: Draw) -> void:
	_collar(d, 11)
	B.tube(d.z("metal"), [6, 10, 66, 10, 68, 9], 5, 28)
	d.z("metal").tube(8, 14, 21, 9.4, 0, 0, 1).tube(56, 62, 21, 9.4, 0, 0, 1)
	d.move("piston", "slide", Vector3(-1, 0, 0), 10, Vector3.ZERO, PULSE)
	d.z("copper").tube(34, 40, 19.6, 10.2, 0, 0, 0.8).still()
	for i in 4:
		var a := i * PI / 2 + PI / 4
		d.z("glass").cx(14, 56, 4.4, sin(a) * 15, cos(a) * 15, 0.6).z("steel_bright").cx(12, 58, 1.7, sin(a) * 15, cos(a) * 15, 0.3).z("paint_blue").cx(15, 32, 3.4, sin(a) * 15, cos(a) * 15, 0.4)

static func mz_switch_cap_device(d: Draw) -> void:
	_collar(d, 11)
	d.z("steel_dark").cz(18, -15, -15, 15, 4, 0.6)
	d.move("cap", "rotate", Vector3(1, 0, 0), 180, Vector3(0, -15, 0), TURN)
	d.z("metal").sec(Draw.oblong(0, -15, 58, 28, 90), 10, 18, 1.4, [d.circ(0, 0, 5, 16), d.circ(0, -30, 5, 16)])
	d.shell(d.circ(0, 0, 11.6, 28), 18, 50, 3, [d.win(34, 0, 18, 9, 3), d.win(34, 180, 18, 9, 3)])
	_baffle(d, "metal", 45, 11, 5, 5)
	for i in 4:
		d.z("nickel").at(0, -30, 0, i * 90.0).solid([18, 5, 0, 46, 6, 0, 48, 10, 1, 44, 11.4, 1, 18, 11, 0], -2.4, 2.4, 0.6).home()
	d.still()
	d.z("paint_orange").cx(18, 21, 4, -15, 0, 0.6)

static func mz_venturi_gas_assist(d: Draw) -> void:
	_collar(d, 11)
	B.tube(d.z("nickel"), [6, 11, 20, 8, 32, 7.4, 46, 11, 62, 16, 64, 16, 65, 15], 5, 34)
	for s in [1.0, -1.0]:
		d.z("copper").wire([Vector3(24, 0, 7 * s), Vector3(20, 0, 17 * s), Vector3(8, 0, 20 * s), Vector3(-4, 0, 18 * s), Vector3(-6, 0, 11 * s)], 2.2, 5)
		d.z("brass").cx(4, 12, 3.6, 0, 20 * s, 0.6)

static func mz_proof_cap_protector(d: Draw) -> void:
	B.tube(d.z("steel_dark"), [-5, 9, -4, 10, 4, 10, 4, 9], 6.4, 28)
	d.knurl("x", 0, 0, -3, 13, 11, 28, 0.9, 1)
	B.tube(d.z("steel_dark"), [13, 10, 15, 9, 16.5, 7], 4.8, 28)
	d.z("mark_white").tube(15.4, 15.9, 8.4, 7.6)

# ---------------------------------------------------------------- choke tubes: the skirt goes into the barrel, the rim shows

static func _skirt(d: Draw, zone := "steel_bright") -> void:
	d.z(zone)
	var p := [-34, 8.9]
	for i in 5:
		p.append_array([-12 + i * 2, 9.4, -11.2 + i * 2, 9.4, -10.8 + i * 2, 8.9])
	p.append_array([-1, 8.9, -1, 9.6, 0, 9.6])
	B.tube(d, p, 7.8, 28)

static func mz_choke_open_bore(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 11.4, 1, 12, 7, 12, 8, 11], 9.6, 34)
	d.z("hole")
	for i in 4:
		d.at(0, 0, 0, i * 90.0).box(5, 8.4, 9, 12.4, -1.4, 1.4, 0).home()

static func mz_choke_tight_turkey(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 11.6, 2, 12.4, 26, 12, 46, 9, 50, 9, 51, 8], 5.4, 34)
	for i in 3:
		d.z("paint_red").tube(8 + i * 5, 10 + i * 5, 12.8, 11.6)
	for i in 6:
		d.z("steel_dark").at(0, 0, 0, i * 60.0).box(28, 44, 9.4, 11, -0.8, 0.8, 0.2).home()

static func mz_choke_adjustable_dial_choke(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 12, 1, 13, 8, 13], 9, 34)
	d.move("dial", "rotate", Vector3(1, 0, 0), 150, Vector3.ZERO, TURN)
	d.z("steel_dark").knurl("x", 0, 0, 9, 26, 16, 30, 1.2, 1.2)
	for i in 7:
		d.z("mark_white").at(0, 0, 0, 90 + i * 34.0).box(10, 14 + (i % 2) * 2, 15.6, 16.2, -0.5, 0.5, 0).home()
	d.still()
	for i in 7:
		d.at(0, 0, 0, i * 360.0 / 7).z("nickel").solid([26, 6.6, 0, 46, 6.2, 0, 48, 8.4, 0.6, 44, 10.4, 1, 26, 12, 0], -3.6, 3.6, 0.6).home()
	d.z("paint_red").at(0, 0, 0, 0).box(2, 8, 12.8, 14, -1, 1, 0.2).home()

static func mz_choke_steel_safe_waterfowl(d: Draw) -> void:
	_skirt(d, "nickel")
	B.tube(d.z("paint_blue"), [0, 11.6, 1, 12.6, 30, 12.6, 32, 11], 7.8, 34)
	for i in 3:
		var pts := []
		for k in 20:
			var a := k * TAU / 19
			pts.append(Vector3(8 + i * 8 + sin(a * 4) * 1.8, sin(a) * 12.8, cos(a) * 12.8))
		d.z("mark_white").wire(pts, 0.6, 2, 5)

static func mz_choke_ported_choke(d: Draw) -> void:
	_skirt(d)
	var w := []
	for x in [8, 16, 24, 32]:
		for a in [50, 78, 102, 130]:
			w.append(d.win(x, a, 4.6, 3.6, 1.8))
	d.z("metal").shell(d.circ(0, 0, 12, 32), 0, 42, 3.4, w)

static func mz_choke_extended_choke(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 11.4, 2, 12, 60, 12, 61, 13.4, 78, 13.4, 80, 12.4], 8, 34)
	for i in 6:
		d.z("steel_dark").at(0, 0, 0, i * 60.0).box(8, 56, 11.4, 12.7, -1.2, 1.2, 0.3).home()
	d.z("steel_dark").knurl("x", 0, 0, 63, 76, 14.2, 34, 0.8, 0.6)

static func mz_choke_rifled_slug_choke(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 12, 40, 12, 42, 11], 9, 34)
	for k in 6:
		var pts := []
		for i in 12:
			var a := k * TAU / 6 + i * 0.16
			pts.append(Vector3(-2 + i * 4.0, sin(a) * 8.4, cos(a) * 8.4))
		d.z("copper").wire(pts, 1.1, 2, 6)
		pts = []
		for i in 9:
			var a := k * TAU / 6 + i * 0.2
			pts.append(Vector3(4 + i * 4.0, sin(a) * 12.0, cos(a) * 12.0))
		d.z("copper").wire(pts, 0.9, 2, 6)

static func mz_choke_duckbill_spreader(d: Draw) -> void:
	_skirt(d)
	d.z("metal")
	B.tube(d, [0, 12, 12, 12, 13, 11], 9, 32)
	d.solid([10, 4, 0, 24, 5, 3, 58, 7, 1, 58, 4, 1, 24, 1.6, 0, 10, 1, 0], -17, 17, 1.4).solid([10, -4, 0, 10, -1, 0, 24, -1.6, 0, 58, -4, 1, 58, -7, 1, 24, -5, 3], -17, 17, 1.4)
	d.plan([10, -11, 2, 56, -19, 2, 56, -16, 1, 10, -8, 1], -5, 5, 0.6).plan([10, 8, 1, 56, 16, 1, 56, 19, 2, 10, 11, 2], -5, 5, 0.6)
	d.box(10, 18, -9, 9, -11, 11, 2)
	d.z("hole").sec(Draw.rect(-15, 15, -3.4, 3.4, 1), 40, 40.4, 0)

static func mz_choke_cross_cut_diffuser(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 12, 1, 13, 14, 13, 15, 12], 8.6, 34)
	for i in 4:
		d.at(0, 0, 0, i * 90.0 + 45).z("metal").solid([14, 6, 0, 36, 7, 0, 38, 12, 1, 34, 14, 2, 14, 12.6, 0], -6.4, 6.4, 1).home()
	d.z("steel_dark").box(20, 24, -0.9, 0.9, -8, 8, 0).box(20, 24, -8, 8, -0.9, 0.9, 0)

static func mz_choke_hi_vis_tube(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("paint_orange"), [0, 11.6, 1, 12.6, 38, 12.6, 40, 11], 8, 34)
	d.z("glow_green").box(6, 34, 12.4, 14.4, -1.3, 1.3, 0.5)
	d.z("metal").box(4, 8, 12, 15.4, -2.4, 2.4, 0.5).box(32, 36, 12, 15.4, -2.4, 2.4, 0.5)

static func mz_choke_tungsten_rated_heavy_shot(d: Draw) -> void:
	_skirt(d, "nickel")
	d.z("nickel").sec(Draw.gon(0, 0, 14.4, 12, 15, 0.8), 0, 24, 1.4, [d.circ(0, 0, 7.4, 20)])
	B.tube(d.z("steel_dark"), [24, 13, 25, 14, 34, 14, 36, 12], 7.4, 34)
	d.text("74", 12, -4, 13.9, 1, 8, "steel_dark").text("74", 12, -4, 13.9, -1, 8, "steel_dark")

static func mz_choke_can_ready_choke(d: Draw) -> void:
	_skirt(d)
	B.tube(d.z("metal"), [0, 12, 1, 13, 10, 13, 18, 10, 24, 9.4], 7, 32)
	d.z("steel_dark").knurl("x", 0, 0, 2, 9, 13.6, 30, 0.7, 0.4)
	B.nose(d, 40, 6.0, 9.4)

static func mz_choke_flash_choke(d: Draw) -> void:
	_skirt(d)
	for i in 8:
		d.at(0, 0, 0, i * 45.0).z("metal").solid([0, 8.4, 0, 16, 9.4, 0, 18, 12, 0.6, 14, 13, 1, 0, 12.4, 0], -2.8, 2.8, 0.6).home()
	B.tube(d.z("metal"), [-1, 11.8, 0, 12.6, 5, 12.6, 6, 12], 8.4, 32)

static func mz_choke_breach_standoff_choke(d: Draw) -> void:
	_skirt(d)
	d.z("metal").shell(d.circ(0, 0, 13, 32), 0, 40, 3.6, [d.win(24, 0, 20, 8, 4), d.win(24, 90, 20, 8, 4), d.win(24, 180, 20, 8, 4), d.win(24, 270, 20, 8, 4)])
	for i in 6:
		d.at(0, 0, 0, i * 60.0 + 30).z("steel_bright").solid([38, 9.4, 0, 42, 9.4, 0, 52, 11.4, 0, 42, 13, 0, 38, 13, 0], -4, 4, 0.4).home()
	d.z("paint_yellow").tube(2, 6, 13.6, 12)
