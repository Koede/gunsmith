extends RefCounted
## Bolts, charging handles and hammers, drawn as chunky game pieces: what shows through the port or above the receiver.
## A bolt runs from x=-158 to 0 with its face at 0, about 11 round, a key on top up to y=20.

const CYCLE := [[0.0, 0.0], [0.12, 0.0], [0.3, 1.0], [0.42, 1.0], [0.6, 0.0], [1.0, 0.0]]
const PULL := [[0.0, 0.0], [0.3, 1.0], [0.5, 1.0], [0.75, 0.0], [1.0, 0.0]]

static func _go(d: Draw, amount := 62.0) -> void:
	d.move("bolt", "slide", Vector3(-1, 0, 0), amount, Vector3.ZERO, CYCLE)

## Bolt head: a collar and a ring of rounded teeth.
static func _head(d: Draw, zone := "nickel", teeth := 7) -> void:
	d.z(zone).cx(-26, -8, 7, 0, 0, 0.6)
	for i in teeth:
		d.at(0, 0, 0, i * 360.0 / teeth).box(-8, -1, 4, 9.4, -2.2, 2.2, 0.9).home()
	d.cx(-9, 0, 6.6, 0, 0, 0.8)

static func _key(d: Draw, zone := "metal", x := -118.0) -> void:
	d.z(zone).solid([x - 14, 9, 0, x + 14, 9, 0, x + 12, 17, 2, x + 22, 17, 2, x + 22, 20, 1, x - 12, 20, 2], -4, 4, 0.8)
	d.z("steel_dark").cy(x - 6, 0, 19.6, 20.6, 1.8, 0.2).cy(x + 4, 0, 19.6, 20.6, 1.8, 0.2)

static func bolt_standard_carrier(d: Draw) -> void:
	_go(d)
	_head(d)
	d.z("metal").turn([-158, 0, -158, 9.6, -156, 11, -60, 11, -58, 10.4, -40, 10.4, -38, 11, -24, 11, -22, 9.6, -22, 0], 0, 0, 36)
	d.z("nickel").box2(-104, -68, -4, 4, 10.2, 11.2, 0.4)
	for i in 5:
		d.z("steel_dark").box2(-52 + i * 5, -50 + i * 5, -5, 5, 9.6, 10.8, 0)
	_key(d)
	d.still()

static func bolt_skeleton_carrier(d: Draw) -> void:
	_go(d)
	_head(d, "nickel", 6)
	var w := []
	for i in 4:
		for a in [0, 90, 180, 270]:
			w.append(d.win(-134 + i * 28, a, 22, 10, 4))
	d.z("alu").shell(d.circ(0, 0, 11, 32), -156, -22, 1.8, w)
	d.z("paint_red").cx(-150, -26, 4, 0, 0, 0.4)
	d.z("alu").cx(-158, -150, 10.6, 0, 0, 0.6)
	_key(d, "alu")
	d.still()

static func bolt_tungsten_carrier(d: Draw) -> void:
	_go(d)
	_head(d, "metal")
	d.z("metal").cx(-158, -22, 9, 0, 0, 0.6)
	for i in 5:
		d.z("steel_dark" if i % 2 else "nickel").cx(-154 + i * 25.4, -131 + i * 25.4, 11, 0, 0, 1.6)
	d.z("mark_white").text("74", -91, -3.4, 11, 1, 7, "mark_white").text("74", -91, -3.4, 11, -1, 7, "mark_white")
	_key(d, "nickel")
	d.still()

static func bolt_glaze_lined_sleeve(d: Draw) -> void:
	_go(d)
	_head(d, "ivory")
	d.z("ivory").turn([-158, 0, -158, 9, -154, 11, -26, 11, -22, 9, -22, 0], 0, 0, 40)
	for x in [-140, -90, -40]:
		d.z("paint_blue").tube(x, x + 3, 11.2, 10)
	_key(d, "ivory")
	d.still()

static func bolt_hush_slider(d: Draw) -> void:
	_go(d)
	_head(d, "steel_dark")
	d.z("steel_dark").cx(-150, -22, 9.4, 0, 0, 0.6)
	for i in 6:
		d.z("rubber").turn([-148 + i * 20, 9, -146 + i * 20, 11, -138 + i * 20, 11, -136 + i * 20, 9], 0, 0, 30)
	d.z("rubber").turn([-158, 0, -158, 6, -155, 9.6, -150, 9.6, -150, 0], 0, 0, 30)
	_key(d, "rubber")
	d.still()

static func bolt_rotating_cam_bolt(d: Draw) -> void:
	_go(d)
	d.z("metal").turn([-158, 0, -158, 11, -48, 11, -46, 9, -46, 0], 0, 0, 36)
	for k in 2:
		var pts := []
		for i in 14:
			var a := i * 0.24 + k * PI
			pts.append(Vector3(-112 + i * 4, sin(a) * 10.6, cos(a) * 10.6))
		d.z("steel_dark").wire(pts, 1.8, 2, 8)
	d.move("head", "rotate", Vector3(1, 0, 0), 45, Vector3.ZERO, CYCLE)
	d.z("nickel").cx(-50, -10, 8, 0, 0, 0.6)
	for i in 3:
		d.at(0, 0, 0, i * 120.0 + 90).box(-26, -10, 6, 11, -4, 4, 1.4).home()
	d.cx(-11, 0, 6.6, 0, 0, 0.8).still()
	_go(d)
	_key(d)
	d.still()

static func bolt_quick_throw_bolt(d: Draw) -> void:
	_go(d, 78)
	_head(d, "nickel", 3)
	d.z("steel_bright").turn([-158, 0, -158, 8, -156, 9, -22, 9, -22, 0], 0, 0, 36)
	for i in 4:
		d.z("paint_orange").tube(-128 + i * 6, -125 + i * 6, 9.3, 8)
	d.z("steel_bright").wire([Vector3(-140, 0, 6), Vector3(-141, -3, 16), Vector3(-145, -10, 24), Vector3(-150, -20, 28)], 3, 5, 10)
	d.z("paint_orange").ball(-151.4, -24, 29, 6.6)
	d.z("metal").cx(-158, -148, 10.6, 0, 0, 1).still()

static func bolt_rapid_strip_bolt(d: Draw) -> void:
	_go(d)
	_head(d)
	d.z("metal").cx(-158, -22, 9.6, 0, 0, 0.8)
	for x in [-130.0, -84.0, -42.0]:
		d.z("paint_yellow").tube(x, x + 8, 11, 9).box(x + 1, x + 7, 10, 14, -3, 3, 0.8)
	d.z("steel_bright").solid([-120, 9, 0, -46, 9, 0, -46, 13, 1, -56, 15, 2, -110, 15, 2, -120, 13, 1], -1.6, 1.6, 0.4)
	_key(d, "metal", -140)
	d.still()

static func bolt_floating_carrier(d: Draw) -> void:
	_go(d)
	_head(d)
	d.z("steel_bright").cx(-156, -22, 4.4, 0, 0, 0.4)
	d.z("metal").cx(-158, -146, 10.8, 0, 0, 1).cx(-40, -22, 10.8, 0, 0, 1)
	d.z("copper").coil(-146, -126, 7.6, 1.3, 4).coil(-60, -40, 7.6, 1.3, 4)
	d.move("float", "slide", Vector3(1, 0, 0), 7, Vector3.ZERO, [[0.0, 0.0], [0.2, 1.0], [0.5, -1.0], [1.0, 0.0]])
	d.z("nickel").turn([-126, 5, -126, 9.6, -124, 11, -62, 11, -60, 9.6, -60, 5], 0, 0, 36).still()
	_go(d)
	_key(d, "metal", -92)
	d.still()

static func bolt_overclock_bolt(d: Draw) -> void:
	_go(d)
	_head(d, "copper", 7)
	d.z("paint_red").cx(-158, -22, 7.6, 0, 0, 0.6)
	for i in 14:
		d.z("copper").tube(-152 + i * 9, -149 + i * 9, 11, 7)
	d.z("glow_amber").box2(-150, -30, -0.8, 0.8, 7.2, 8.2, 0.2)
	_key(d, "paint_red")
	d.still()

static func bolt_match_bolt(d: Draw) -> void:
	_go(d)
	_head(d, "steel_bright", 8)
	d.z("nickel").turn([-158, 0, -158, 10, -156, 11, -132, 11, -130, 9.8, -50, 9.8, -48, 11, -24, 11, -22, 10, -22, 0], 0, 0, 44)
	for i in 6:
		d.z("steel_dark").at(0, 0, 0, i * 60.0 + 30).box(-124, -56, 9.2, 10.4, -1.3, 1.3, 0.2).home()
	d.z("brass").tube(-132, -129, 11.2, 9).tube(-51, -48, 11.2, 9)
	_key(d, "nickel", -144)
	d.still()

static func bolt_dual_mass_carrier(d: Draw) -> void:
	_go(d)
	_head(d)
	d.z("metal").cx(-90, -22, 11, 0, 0, 1).z("steel_bright").cx(-128, -88, 6, 0, 0, 0.4)
	d.move("mass", "slide", Vector3(1, 0, 0), 20, Vector3.ZERO, PULL)
	d.z("brass").cx(-158, -116, 11, 0, 0, 1.6)
	d.z("steel_dark").knurl("x", 0, 0, -150, -140, 11.4, 28, 0.8, 0.6).still()
	_go(d)
	d.z("mark_white").text("L", -72, -3, 11, 1, 6).text("H", -52, -3, 11, 1, 6).text("L", -72, -3, 11, -1, 6).text("H", -52, -3, 11, -1, 6)
	_key(d, "metal", -60)
	d.still()

# ---------------------------------------------------------------- charging handles: a bar along the top, the grip behind it

static func _bar(d: Draw, zone := "metal", x1 := 68.0, back := -8.0) -> void:
	d.move("handle", "slide", Vector3(-1, 0, 0), 46, Vector3.ZERO, PULL)
	d.z(zone).sec([-6, 0, 1, 6, 0, 1, 7, 3, 1, 4.6, 5, 1, -4.6, 5, 1, -7, 3, 1], back, x1, 0.6)

static func chg_standard_t_latch(d: Draw) -> void:
	_bar(d)
	d.z("metal").plan([-8, -17, 2, 2, -14, 3, 6, -7, 1, 6, 7, 1, 2, 14, 3, -8, 17, 2, -14, 12, 3, -14, -12, 3], 0, 6, 1)
	for i in 4:
		d.z("steel_dark").box(-12 + i * 0.1, 0, 5.6, 6.6, -13 + i * 8.4, -11 + i * 8.4, 0.2)
	d.z("nickel").plan([-12, -20, 1.4, 4, -20, 1.4, 6, -14, 1.4, -10, -13, 1.4], 1, 5, 0.8).still()

static func chg_ambi_dual_latch(d: Draw) -> void:
	_bar(d)
	d.z("metal").box(-14, 6, 0, 7, -10, 10, 1.4)
	for s in [1.0, -1.0]:
		d.z("paint_blue").plan([-26, 24, 3, -4, 24, 3, 8, 9, 2, -10, 8, 1] if s > 0 else [-10, -8, 1, 8, -9, 2, -4, -24, 3, -26, -24, 3], 0.6, 6, 1)
		for i in 4:
			d.z("steel_dark").box(-22 + i * 5, -20 + i * 5, 5.8, 7, minf(13 * s, 22 * s), maxf(13 * s, 22 * s), 0.3)
	d.still()

static func chg_oversized_gripper(d: Draw) -> void:
	_bar(d, "metal", 68, -14)
	d.z("rubber").plan([-31, -15, 5, -31, 15, 5, -12, 23, 5, -2, 19, 3, -4, 0, 12, -2, -19, 3, -12, -23, 5], -3, 8.6, 2.4, [Draw.oblong(-18, 0, 18, 10, 90)])
	for s in [1.0, -1.0]:
		for i in 3:
			d.z("rubber").box(-15 + i * 4, -13 + i * 4, 8, 10, minf(10 * s, 19 * s), maxf(10 * s, 19 * s), 0.6)
	d.still()

static func chg_compact_nub(d: Draw) -> void:
	_bar(d, "alu", 60, -4)
	d.z("alu").turn([-15, 0, -15, 4, -12, 6, -8, 6, -4, 4.4, -3, 0], 2.6, 0, 26)
	d.z("steel_dark").knurl("x", 2.6, 0, -13, -8, 6.6, 20, 0.7, 0.6).still()

static func chg_side_charge(d: Draw) -> void:
	_bar(d, "metal", 60, 0)
	d.z("steel_bright").cz(30, 2, 5, 32, 3.2, 0.4)
	d.z("polymer").turn_z([18, 3.4, 20, 6, 26, 5, 34, 6.6, 38, 6.6, 40, 4, 40, 0], 30, 2, 26)
	d.z("metal").box(22, 38, -2, 7, 4, 8, 1).still()

static func chg_fixed_fold_handle(d: Draw) -> void:
	_bar(d, "metal", 66, -6)
	d.z("metal").box(-12, 0, 0, 7, -9, 9, 1.2)
	d.z("steel_dark").cy(-6, 0, 6, 8.6, 4, 0.5)
	d.still().move("fold", "rotate", Vector3(0, 1, 0), 82, Vector3(-6, 0, 7), PULL)
	d.z("nickel").solid(Draw.oblong(16, 3, 46, 5.4), 7, 10.6, 1, [Draw.oblong(20, 3, 24, 2)]).z("steel_dark").screw(-4, 3, 10.6, 1, 2, "slot").still()

static func chg_seat_press_handle(d: Draw) -> void:
	_bar(d, "metal", 68, -10)
	d.z("metal").box(-24, -4, 0, 7, -14, 14, 2)
	d.z("steel_dark").cy(-14, 0, 6, 8, 9, 0.6)
	d.still().move("press", "slide", Vector3(0, -1, 0), 5, Vector3.ZERO, PULL)
	d.z("paint_red").turn_y([7, 6, 13, 6, 14, 8, 16, 8, 18, 6, 18.4, 0], -14, 0, 28).still()

static func chg_hold_open_latch(d: Draw) -> void:
	_bar(d, "metal", 68, -8)
	d.z("metal").plan([-16, -14, 3, 4, -10, 2, 4, 10, 2, -16, 14, 3], 0, 6, 1)
	d.z("nickel").solid([-14, 5, 0.6, -6, 5, 0.6, 24, 7, 1, 30, 4, 1, 32, 9, 1, 24, 11, 2, -10, 9, 2], -3.4, 3.4, 0.8)
	d.z("paint_orange").cz(-4, 7, -5, 5, 2.2, 0.4).still()

static func chg_quiet_charge(d: Draw) -> void:
	_bar(d, "steel_dark", 68, -6)
	d.z("fabric").loft([[-26, 3, 0, 4, 9, 2.6], [-22, 3, 0, 6, 14, 2.6], [-8, 3, 0, 6, 14, 2.6], [-4, 3, 0, 4, 9, 2.6]], 2, 3)
	for i in 3:
		d.z("rubber").at(20 + i * 16, 2.4, 0).turn([0, 4, 1, 8, 4, 8, 5, 4], 0, 0, 22).home()
	d.still()

static func chg_weighted_knob(d: Draw) -> void:
	_bar(d, "metal", 62, -6)
	d.z("steel_bright").cx(-14, -4, 4, 2.6, 0, 0.3)
	d.z("brass").ball(-21, 2.6, 0, 11).z("steel_dark").tube(-23, -19, 11.2, 9, 2.6, 0, 0.4).still()

static func chg_mirror_lever(d: Draw) -> void:
	_bar(d, "nickel", 66, -10)
	d.z("nickel").plan([-10, -4, 1, 2, -4, 1, 6, -16, 6, -6, -34, 4, -18, -34, 4, -8, -18, 6], 0, 6, 1.2)
	d.z("wood").at(-12, 3, -31).turn([-9, 0, -9, 4, -6, 6, 6, 6, 9, 4, 9, 0], 0, 0, 24).home().still()

static func chg_pump_cycle_handle(d: Draw) -> void:
	_bar(d, "steel_bright", 68, -14)
	d.z("wood").turn([-31, 0, -31, 8, -29, 10, -25, 8.6, -21, 10, -17, 8.6, -13, 10, -10, 8, -10, 0], 3, 0, 28)
	d.z("steel_dark").tube(-11, -8, 9, 4, 3, 0, 0.6).still()

static func chg_bolt_knob_match(d: Draw) -> void:
	_bar(d, "nickel", 58, 0)
	d.z("nickel").wire([Vector3(4, 3, 4), Vector3(0, 3, 14), Vector3(-6, 0, 24), Vector3(-10, -8, 32)], 3, 5, 12)
	d.z("carbon").ball(-11, -12, 35, 8.4).z("brass").at(-11, -12, 35).tube(-1, 1, 8.8, 7).home().still()

static func chg_ratchet_handle(d: Draw) -> void:
	_bar(d, "metal", 68, -8)
	d.z("steel_dark")
	for i in 9:
		d.solid([6 + i * 6, 4.6, 0, 11 + i * 6, 4.6, 0, 6.6 + i * 6, 8.4, 0.3], -3, 3, 0.3)
	d.z("paint_yellow").plan([-20, -16, 3, 0, -10, 2, 0, 10, 2, -20, 16, 3], 0, 6, 1.2, [d.circ(-12, 0, 4)])
	d.z("mark_white").at(0, 0, 0, -90).text("1/2", -3, -2, 6, 1, 4, "steel_dark").home().still()

# ---------------------------------------------------------------- hammers

static func _swing(d: Draw, zone := "metal", w := 5.0) -> void:
	d.move("hammer", "rotate", Vector3(0, 0, 1), 58, Vector3.ZERO, [[0.0, 1.0], [0.1, 0.0], [0.3, 0.0], [0.5, 1.0], [1.0, 1.0]])
	d.z(zone).cz(0, 0, -w, w, 7.6, 0.8)
	d.z("nickel").cz(0, 0, -w - 1.4, w + 1.4, 3, 0.4)

static func pin_standard_hammer(d: Draw) -> void:
	_swing(d)
	d.z("metal").solid([-6, 2, 1, 6, 2, 1, 8, 16, 2, 14, 18, 2, 14, 24, 1.4, -2, 22, 4], -4, 4, 1)
	d.z("nickel").box(13, 16, 18.6, 23, -3, 3, 0.6).still()

static func pin_weighted_hammer(d: Draw) -> void:
	_swing(d)
	d.z("metal").solid([-5, 2, 1, 5, 2, 1, 7, 24, 2, -5, 24, 2], -3, 3, 0.8)
	for s in [1.0, -1.0]:
		d.z("brass").cz(1, 19, minf(3 * s, 8 * s), maxf(3 * s, 8 * s), 6.6, 0.8).z("steel_dark").screw(1, 19, 8, s, 2.6, "slot")
	d.still()

static func pin_dead_blow_hammer(d: Draw) -> void:
	_swing(d, "paint_orange")
	d.z("paint_orange").solid([-4, 2, 1, 5, 2, 1, 6, 13, 2, -4, 13, 2], -3.4, 3.4, 1)
	d.cx(-9, 15, 7, 19, 0, 1.6).z("steel_dark").cx(-10, -8, 5, 19, 0, 0.4).cx(14, 16, 5, 19, 0, 0.4)
	for i in 3:
		d.z("nickel").ball(-3 + i * 6, 19, 6.0, 2).ball(-3 + i * 6, 19, -6.0, 2)
	d.still()

static func pin_cock_and_fire_hammer(d: Draw) -> void:
	_swing(d)
	d.z("metal").solid([-6, 1, 1, 6, 1, 1, 9, 15, 2, 14, 17, 1.4, 14, 22, 1.4, 2, 24, 3, -14, 31, 2, -20, 28, 2, -8, 18, 6], -4, 4, 1.1)
	for i in 4:
		d.z("steel_dark").solid(Draw.oblong(-16 + i * 3.0, 29.6 - i * 1.5, 3, 1.6, 62), -4.4, 4.4, 0.3)
	d.still()

static func pin_double_action_pull(d: Draw) -> void:
	_swing(d, "nickel", 4)
	d.z("nickel").solid([-6, 1, 1, 6, 1, 1, 8, 20, 6, 13, 21, 1, 12, 26, 2, -3, 24, 5], -3.4, 3.4, 1)
	d.still().move("strut", "rotate", Vector3(0, 0, 1), 24, Vector3(-4, -4, 0), [[0.0, 1.0], [0.1, 0.0], [0.3, 0.0], [0.5, 1.0], [1.0, 1.0]])
	d.z("steel_dark").solid(Draw.oblong(-14, -7, 24, 4, 16), -2, 2, 0.6).z("copper").cz(-24, -10, -3, 3, 3, 0.5).still()

static func pin_spurless_hammer(d: Draw) -> void:
	_swing(d, "steel_bright")
	d.z("nickel").solid([-7, 0, 2, 7, 0, 2, 12, 14, 5, 12, 22, 3, 2, 25, 8, -8, 14, 9], -4.4, 4.4, 2).still()

static func pin_floating_striker(d: Draw) -> void:
	d.z("metal").tube(-20, 14, 8, 6, 6, 0, 0.8).box(-20, 14, -7, 0, -4, 4, 1)
	d.move("striker", "slide", Vector3(1, 0, 0), 12, Vector3.ZERO, [[0.0, 0.0], [0.08, 1.0], [0.3, 1.0], [0.5, 0.0], [1.0, 0.0]])
	d.z("steel_bright").cx(-30, 10, 3.2, 6, 0, 0.5).z("copper").cx(-32, -26, 6, 6, 0, 0.8).coil(-25, -10, 4.8, 0.8, 4, 6).still()

static func pin_striker_block(d: Draw) -> void:
	d.z("metal").box(-18, 14, -8, 12, -6, 6, 1.6)
	d.move("striker", "slide", Vector3(1, 0, 0), 9, Vector3.ZERO, [[0.0, 0.0], [0.08, 1.0], [0.3, 1.0], [0.5, 0.0], [1.0, 0.0]])
	d.z("steel_bright").cx(-28, 20, 3.4, 3, 0, 0.6).still()
	d.move("block", "slide", Vector3(0, 1, 0), 6, Vector3.ZERO, [[0.0, 0.0], [0.05, 1.0], [0.4, 1.0], [0.6, 0.0], [1.0, 0.0]])
	d.z("paint_red").box(-5, 3, 4, 18, -7, 7, 1).still()
