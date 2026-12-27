extends RefCounted
## Front grips. The rail plane is y=0 and the grip stands on it along +Y (it hangs down once it is on the gun). +X is forward.

const C := preload("res://scripts/models/opt_common.gd")
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]
const KICK := [[0.0, 0.0], [0.1, 1.0], [0.45, 0.0], [1.0, 0.0]]

static func fgp_vertical_grip(d: Draw) -> void:
	C.base(d, -20, 20, 8, "polymer", "bolt", 1)
	d.z("polymer").turn_y([6, 13, 14, 14, 22, 12.6, 78, 13.6, 88, 15.4, 94, 14, 95, 0], 0, 0, 30)
	for i in 10:
		d.z("polymer").at(0, 0, 0, 0, i * 36.0).box(12, 14.8, 24, 78, -1.5, 1.5, 0.6)
	d.home().z("steel_dark").knurl("y", 0, 0, 88, 93, 15.8, 22, 0.8, 0.6)

static func fgp_angled_grip(d: Draw) -> void:
	C.base(d, -46, 40, 7, "polymer", "bolt", 2)
	d.z("polymer").solid([-46, 5, 1, 44, 5, 2, 48, 12, 3, 10, 26, 16, -34, 52, 8, -50, 46, 6, -48, 22, 8], -13, 13, 5, [[-36, 14, 5, 2, 14, 6, -10, 20, 6, -36, 34, 5]])
	for i in 5:
		d.z("rubber").at(4 - i * 9.4, 28 + i * 5.4, 0, 0, 0, -30).box(-2, 2, -2.4, 2.6, -10, 10, 0.8)
	d.home()

static func fgp_stub_grip(d: Draw) -> void:
	C.base(d, -16, 16, 7, "alu", "bolt", 1)
	d.z("alu").turn_y([5, 14, 9, 15, 14, 12, 26, 12, 32, 16, 38, 16, 41, 13, 41.4, 0], 0, 0, 30)
	d.z("steel_dark").knurl("y", 0, 0, 15, 26, 13.4, 24, 0.9, 0.6)

static func fgp_thumb_rest_stop(d: Draw) -> void:
	C.base(d, -30, 24, 6, "alu", "bolt", 2, 13)
	d.z("alu").solid([10, 4, 1, 24, 4, 1, 26, 26, 6, 18, 28, 5, 12, 12, 8], -10, 10, 2.4)
	d.plan([-28, 10, 2, 14, 10, 2, 8, 27, 6, -20, 27, 6], 2, 6, 1).plan([-28, -10, 2, -20, -27, 6, 8, -27, 6, 14, -10, 2], 2, 6, 1)
	for i in 4:
		d.z("rubber").box2(-18 + i * 7, -15 + i * 7, 5.6, 7, 14, 24, 0.4)

static func fgp_folding_grip(d: Draw) -> void:
	C.base(d, -24, 24, 8, "metal", "bolt", 2)
	d.z("metal").solid([-14, 6, 1, 14, 6, 1, 10, 20, 7, -10, 20, 7], -13, -8, 1).solid([-14, 6, 1, 14, 6, 1, 10, 20, 7, -10, 20, 7], 8, 13, 1)
	d.z("steel_bright").cz(0, 13, -15, 15, 4, 0.6)
	d.move("fold", "rotate", Vector3(0, 0, 1), 90, Vector3(0, 13, 0), TURN)
	d.z("metal").cz(0, 13, -7.6, 7.6, 8, 0.8)
	d.at(0, 13, 0, 0, 0, 90).z("polymer").loft([[6, 0, 0, 9, 8, 3], [18, 0, 0, 13, 11, 3], [70, 0, 0, 12, 11, 3], [84, 0, 0, 14, 12, 3]], 2, 5)
	d.skin_checker(0.2, 0.85, 50, 2.6, 0.5).home()
	d.still().z("paint_red").cz(-16, 11, 12, 17, 3.4, 0.6)

static func fgp_insulated_grip(d: Draw) -> void:
	C.base(d, -20, 20, 8, "metal", "bolt", 1)
	d.z("metal").cy(0, 0, 6, 84, 7, 0.6)
	d.z("ivory").turn_y([14, 8, 15, 15.4, 18, 16, 19, 8], 0, 0, 30)
	for i in 6:
		d.z("ivory" if i % 2 else "rubber").turn_y([20 + i * 10, 8, 20.6 + i * 10, 14, 22 + i * 10, 15, 28 + i * 10, 15, 29.4 + i * 10, 14, 30 + i * 10, 8], 0, 0, 30)
	d.z("metal").turn_y([80, 9, 82, 14, 88, 14, 90, 11, 90.4, 0], 0, 0, 30)

static func fgp_pivot_grip(d: Draw) -> void:
	C.base(d, -26, 26, 8, "alu", "bolt", 2)
	d.z("alu").side2([-20, 6, 1, 20, 6, 1, 20, 16, 4, 9, 30, 8, -9, 30, 8, -20, 16, 4], 11, 15, 1)
	for i in 5:
		var a := deg_to_rad(40.0 + i * 25)
		d.z("hole").cz(cos(a) * 11, 17 + sin(a) * 10, -15.3, 15.3, 1.6, 0)
	d.move("pivot", "rotate", Vector3(0, 0, 1), 42, Vector3(0, 17, 0), TURN)
	d.z("steel_bright").cz(0, 17, -17, 17, 5, 0.8)
	d.z("polymer").solid([-11, 8, 5, 11, 8, 5, 13, 40, 6, 11, 86, 5, -14, 86, 5, -12, 40, 8], -10.6, 10.6, 3.6, [Draw.oblong(0, 62, 26, 8, 90)])
	d.z("rubber").box(11.4, 14.4, 40, 80, -8, 8, 1).still()

static func fgp_barricade_grip(d: Draw) -> void:
	C.base(d, -26, 26, 8, "metal", "bolt", 2)
	d.z("metal").solid([-20, 6, 2, 26, 6, 2, 34, 30, 3, 34, 70, 3, 26, 78, 5, 14, 70, 5, 14, 40, 10, -16, 34, 8], -9, 9, 2)
	for i in 5:
		d.z("steel_bright").solid([33, 32 + i * 8, 0, 41, 35 + i * 8, 0.3, 33, 38.6 + i * 8, 0], -8, 8, 0.4)
	d.z("rubber").solid([-15, 30, 4, 12, 36, 6, 14, 68, 4, 6, 74, 5, -10, 60, 14], -11, 11, 3)

static func fgp_stubby_vertical(d: Draw) -> void:
	C.base(d, -20, 20, 7, "polymer", "bolt", 1)
	d.z("polymer").at(0, 4, 0, 0, 0, 90).loft([[0, 0, 0, 15, 12, 3.4], [12, 0, 0, 12, 11, 3], [30, 0, 0, 13, 12, 3], [46, 0, 0, 16, 13, 3]], 3, 5).home()
	for i in 4:
		d.z("rubber").at(0, 13 + i * 9, 0, 0, 0, 90).loft([[0, 0, 0, 14, 13, 3], [4, 0, 0, 14, 13, 3]], 1, 1).home()

static func fgp_angled_forward(d: Draw) -> void:
	C.base(d, -40, 40, 6, "alu", "lever", 1)
	d.z("alu").solid([-40, 4, 1, 40, 4, 1, 44, 40, 5, 34, 46, 4, 26, 24, 14, -6, 12, 30, -40, 9, 3], -11, 11, 2.4, [Draw.oblong(33, 22, 18, 6, 80)])
	d.z("rubber").at(30, 30, 0, 0, 0, 74).box(-15, 14, 1, 6, -10, 10, 1.6).home()
	for i in 4:
		d.z("paint_orange").side2(Draw.oblong(-28 + i * 10, 6, 5, 1.6, 60), 10.6, 11.6, 0.1)

static func fgp_hand_stop_wedge(d: Draw) -> void:
	C.base(d, -22, 22, 5, "metal", "bolt", 2)
	d.z("metal").solid([-22, 3, 1, 22, 3, 1, 22, 24, 5, 14, 26, 4, -22, 7, 3], -12, 12, 2.4)
	d.z("ivory").at(-3, 14.4, 0, 0, 0, 27).box(-18, 18, 0, 4, -10, 10, 1).home()
	for i in 4:
		d.z("hole").at(-3, 14.4, 0, 0, 0, 27).plan(d.circ(-12 + i * 8, 0, 2.2), 3.9, 4.1, 0).home()

static func fgp_fold_away_pistol(d: Draw) -> void:
	C.base(d, -30, 30, 9, "polymer", "bolt", 2)
	d.z("polymer").box(-30, 30, 7, 13, -11, 11, 2)
	d.z("steel_dark").cz(14, 15, -13, 13, 5, 0.6)
	d.move("fold", "rotate", Vector3(0, 0, 1), 82, Vector3(14, 15, 0), TURN)
	d.z("polymer").solid([4, 12, 3, 22, 12, 4, 20, 34, 9, 8, 60, 10, 4, 92, 5, -22, 90, 6, -14, 52, 14, 0, 30, 9], -11, 11, 4)
	d.z("rubber").side2([-2, 40, 6, 8, 44, 6, -2, 82, 5, -15, 80, 5], 10.6, 12.6, 0.8).still()
	d.z("paint_red").box(-26, -18, 12, 16, -5, 5, 0.8)

static func fgp_cradle_curve(d: Draw) -> void:
	C.base(d, -34, 34, 8, "metal", "bolt", 2)
	d.z("wood").sec(Draw.arc(0, 45, 37, 30, 158, 382, 26), -38, 38, 1.6)
	d.z("metal").box(-30, 30, 6, 13, -9, 9, 1.4)
	d.z("brass").plan(d.circ(-20, 0, 4), 14, 16, 0.6).plan(d.circ(20, 0, 4), 14, 16, 0.6)
	d.box(-39, -35, 9, 12, -12, 12, 0.6).box(35, 39, 9, 12, -12, 12, 0.6)

static func fgp_slideway_grip(d: Draw) -> void:
	C.base(d, -58, 58, 6, "alu", "bolt", 3)
	d.z("steel_bright").box(-56, 56, 5, 11, -6, 6, 0.6)
	for x in [-40, 0, 40]:
		d.z("paint_yellow").box2(x - 1, x + 1, 6, 10, 5.8, 6.6, 0)
	d.move("slide", "slide", Vector3(1, 0, 0), 36, Vector3.ZERO, TURN)
	d.z("alu").box(-18, 18, 8, 19, -12, 12, 2)
	d.z("polymer").turn_y([18, 11, 22, 13, 40, 11.6, 60, 13, 74, 12, 80, 14, 84, 12, 84.4, 0], 0, 0, 28)
	d.z("paint_red").box(-22, -17, 10, 17, -5, 5, 1).still()

static func fgp_pivot_ball(d: Draw) -> void:
	C.base(d, -18, 18, 8, "metal", "bolt", 1)
	d.z("metal").turn_y([6, 14, 10, 14, 18, 8, 24, 7, 28, 10, 30, 10], 0, 0, 28)
	d.move("roll", "rotate", Vector3(1, 0, 0), 24, Vector3(0, 48, 0), [[0.0, 0.0], [0.25, 1.0], [0.75, -1.0], [1.0, 0.0]])
	d.z("rubber").ball(0, 48, 0, 23)
	d.z("steel_dark")
	for a in [0.0, 60.0, 120.0]:
		d.at(0, 48, 0, 0, a).tube(-1.4, 1.4, 23.8, 21, 0, 0, 0.4)
	d.home().still().z("copper").turn_y([27, 11, 28, 15, 31, 16, 32, 12], 0, 0, 28)

static func fgp_wrist_loop(d: Draw) -> void:
	C.base(d, -26, 26, 8, "metal", "bolt", 2)
	d.z("metal").box(-26, -18, 6, 16, -10, 10, 1.4).box(18, 26, 6, 16, -10, 10, 1.4)
	d.z("fabric").strap([-22, 12, -34, 30, -34, 58, -14, 82, 14, 82, 34, 58, 34, 30, 22, 12], 22, 3.4, 7)
	d.z("rubber").strap([-20, 78.6, 0, 84.4, 20, 78.6], 25, 6, 5)
	d.z("steel_bright").strap([30, 28, 34.4, 40, 34.4, 50], 27, 4.6, 3)
	d.z("steel_dark").cz(-22, 12, -12, 12, 2.6, 0.4).cz(22, 12, -12, 12, 2.6, 0.4)

static func fgp_shock_hold(d: Draw) -> void:
	C.base(d, -22, 22, 8, "metal", "bolt", 2)
	d.z("steel_bright").cy(-9, 0, 6, 36, 4, 0.4).cy(9, 0, 6, 36, 4, 0.4)
	d.move("bounce", "slide", Vector3(0, -1, 0), 8, Vector3.ZERO, KICK)
	d.z("metal").box(-18, 18, 31, 37, -11, 11, 1.6)
	d.z("polymer").at(0, 36, 0, 0, 0, 90).loft([[0, 0, 0, 13, 11, 3], [24, 0, 0, 12, 11, 2.6], [50, 0, 0, 14, 12, 2.6]], 3, 5).home().still()
	for x in [-9.0, 9.0]:
		for i in 4:
			d.z("copper").at(0, 0, 0, 0, 0, 90).tube(9.5 + i * 5.4, 11.8 + i * 5.4, 7.6, 5, -x, 0, 0.6).home()

static func fgp_heated_hold(d: Draw) -> void:
	C.base(d, -20, 20, 8, "metal", "bolt", 1)
	d.z("rubber").turn_y([6, 13, 12, 15, 74, 15, 82, 12, 83, 0], 0, 0, 30)
	var pts := []
	for i in 40:
		var a := i * 0.62
		pts.append(Vector3(sin(a) * 15.2, 16 + i * 1.4, cos(a) * 15.2))
	d.z("glow_amber").wire(pts, 1.2, 2, 6)
	d.z("steel_dark").cy(0, 0, 80, 88, 9, 1).z("paint_red").cy(0, 0, 87, 90, 5, 0.6)

static func fgp_weighted_fore_block(d: Draw) -> void:
	C.base(d, -34, 34, 9, "metal", "bolt", 3)
	d.z("metal").box(-34, 34, 7, 44, -17, 17, 5)
	for i in 2:
		d.z("brass").cz(-16 + i * 32, 25, -18.6, 18.6, 11, 1.4).z("steel_dark").screw2(-16 + i * 32, 25, 18.6, 4.4, "hex", 0.6)
	d.z("steel_dark").box(-35, 35, 24, 26, -17.6, -16.6, 0.2).box(-30, 30, 43, 46, -13, 13, 1.2)

static func fgp_flip_grip(d: Draw) -> void:
	C.base(d, -24, 24, 8, "alu", "bolt", 2)
	d.z("alu").tube(-10, 10, 14, 6, 20, 0, 1).box(-10, 10, 6, 14, -9, 9, 1)
	d.move("flip", "rotate", Vector3(0, 0, 1), 55, Vector3(0, 20, 0), TURN)
	d.z("steel_dark").cz(0, 20, -17, 17, 6, 0.8)
	d.z("polymer").side2([-9, 14, 5, 9, 14, 5, 13, 44, 5, -13, 44, 5], 14.6, 18.6, 1.2)
	d.solid([-14, 40, 4, 14, 40, 4, 10, 88, 6, -10, 88, 6], -18.6, 18.6, 4.4, [Draw.oblong(0, 62, 24, 8, 90)]).still()
	d.z("paint_orange").screw2(0, 20, 18.8, 5, "slot", 0.8)

static func fgp_fist_cup(d: Draw) -> void:
	C.base(d, -22, 22, 8, "metal", "bolt", 2)
	d.z("metal").cy(0, 0, 6, 30, 8, 0.6)
	d.z("polymer").turn_y([24, 8, 28, 26, 40, 36, 62, 41, 64, 39, 62, 37, 44, 31, 34, 20, 32, 0], 0, 0, 36)
	d.z("rubber").turn_y([60, 40, 63, 43, 66, 40, 63, 37, 60, 40], 0, 0, 36)
	d.z("fabric").turn_y([32.4, 0, 34.4, 19, 38, 24, 36, 0], 0, 0, 30)
	for i in 4:
		d.z("steel_dark").at(0, 0, 0, 0, i * 90.0 + 45).solid([8, 12, 1, 24, 28, 1, 20, 28, 1, 8, 18, 1], -1.6, 1.6, 0.4).home()
