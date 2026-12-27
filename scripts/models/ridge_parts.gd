extends RefCounted
## The Ridge line's own bolts, handles, hammer, selector, stocks and grips. Same layouts as act_bolts.gd, act_controls.gd,
## stk_stocks.gd and grp_grips.gd.

const A := preload("res://scripts/models/act_bolts.gd")
const S := preload("res://scripts/models/act_controls.gd")
const K := preload("res://scripts/models/stk_stocks.gd")
const G := preload("res://scripts/models/grp_grips.gd")

# ---------------------------------------------------------------- bolts and handles

static func bolt_ridge_std(d: Draw) -> void:
	A._go(d)
	A._head(d, "steel_bright", 8)
	d.z("metal").turn([-158, 0, -158, 9.4, -155, 11, -112, 11, -110, 9, -92, 9, -90, 11, -34, 11, -31, 9.4, -22, 9.4, -22, 0], 0, 0, 40)
	d.z("nickel").box2(-84, -40, -2.6, 2.6, 10, 11.6, 0.6)
	for i in 6:
		d.z("steel_dark").solid(Draw.oblong(-78 + i * 6, 7, 6, 1.8, 60), -9.6, 9.6, 0.3)
	d.z("steel_bright").cy(-30, 0, 8, 14, 3.6, 0.8).tube(-104, -98, 10, 8)
	A._key(d, "steel_bright", -124)
	d.still()

static func bolt_ridge_skel(d: Draw) -> void:
	A._go(d)
	A._head(d, "nickel", 6)
	var w := []
	for i in 3:
		for s in [0, 180]:
			w.append(d.win(-132 + i * 38, s + 20, 30, 7, 3))
			w.append(d.win(-132 + i * 38, s - 24, 30, 7, 3))
	d.z("nickel").shell(d.circ(0, 0, 11, 32), -152, -30, 2, w)
	d.z("paint_orange").cx(-148, -28, 5, 0, 0, 0.4)
	d.z("metal").turn([-158, 0, -158, 9, -155, 11, -150, 11, -150, 0], 0, 0, 32).turn([-32, 0, -32, 11, -26, 9, -22, 8, -22, 0], 0, 0, 32)
	A._key(d, "metal", -124)
	d.still()

static func chg_ridge_std(d: Draw) -> void:
	A._bar(d, "metal", 68, -10)
	d.z("metal").plan([-24, -18, 3, -14, -18, 3, -4, -9, 2, 4, -7, 1, 4, 7, 1, -4, 9, 2, -14, 18, 3, -24, 18, 3, -28, 10, 3, -28, -10, 3], 0, 7, 1.4)
	for s in [1.0, -1.0]:
		for i in 4:
			d.z("steel_dark").box(-24, -14, 6.6, 7.8, minf((7 + i * 2.6) * s, (8.4 + i * 2.6) * s), maxf((7 + i * 2.6) * s, (8.4 + i * 2.6) * s), 0.2)
	d.z("steel_bright").plan([-27, -22, 1.4, -16, -22, 1.4, -4, -11, 1, -10, -10, 1, -18, -17, 1, -27, -18, 1], 1.4, 5.4, 0.8)
	d.z("steel_dark").cy(-6, -8, 6.6, 8, 1.8, 0.3).cy(20, 0, 4.6, 5.8, 1.8, 0.3).still()

static func chg_ridge_tac(d: Draw) -> void:
	A._bar(d, "metal", 68, -10)
	d.z("metal").plan([-20, -9, 2, 6, -8, 1, 6, 8, 1, -20, 9, 2], 0, 7.4, 1.2)
	for s in [1.0, -1.0]:
		var pr := [-6, 7, 1, 4, 7, 1, 0, 15, 3, -14, 26, 3, -30, 24, 3, -30, 18, 3, -18, 14, 4] if s > 0 else [-18, -14, 4, -30, -18, 3, -30, -24, 3, -14, -26, 3, 0, -15, 3, 4, -7, 1, -6, -7, 1]
		d.z("alu").plan(pr, 0.8, 8.4, 1.4)
		for i in 4:
			d.z("rubber").at(-10 - i * 4.4, 8.2, (17 + i * 1.4) * s, 0, -30 * s).box(-1, 1, 0, 1.4, -4, 4, 0.4).home()
	d.z("paint_orange").box(-18, -8, 7, 8.2, -4, 4, 0.5).still()

static func pin_ridge_hammer(d: Draw) -> void:
	A._swing(d, "steel_bright", 5)
	d.z("steel_bright").solid([-6, 1, 1, 6, 1, 1, 7, 12, 3, 16, 17, 1.4, 16, 25, 1.4, 6, 26, 3, -9, 20, 3, -12, 24, 1, -13, 17, 2, -8, 10, 4], -4.4, 4.4, 1.2, [d.circ(0.6, 14, 2.4)])
	d.z("steel_dark").box(15.4, 17, 18.4, 24, -3.4, 3.4, 0.4).still()

static func saf_ridge_selector(d: Draw) -> void:
	S._shaft(d)
	S._lever(d, "steel_bright", [-5, -4, 3, 4, -4, 2, 17, -3, 1.4, 19, 2, 1.4, 14, 5, 2, 5, 4, 2, -5, 4, 3])
	for i in 4:
		d.z("steel_dark").solid(Draw.oblong(8 + i * 2.6, 0.6, 6, 1, 90), -5.6, -4.2, 0.2)
	d.still()
	d.z("steel_dark").solid(Draw.arc(0, 0, 21, 14, -38, 72, 12), -0.8, 0.2, 0.2)
	d.z("mark_white").solid(d.circ(15.4, -8.4, 1.6, 10), -1.4, -0.6, 0).z("paint_red").solid(d.circ(8.6, 15.4, 1.6, 10), -1.4, -0.6, 0)

# ---------------------------------------------------------------- stocks

# Solid A-shaped polymer stock: smooth comb, sling window, a round door in the butt.
static func stk_ridge_fixed(d: Draw) -> void:
	K._collar(d, "metal", 20, -14)
	d.z("polymer").solid([-12, 17, 4, -120, 14, 20, -284, 14, 5, -286, -90, 6, -258, -94, 8, -150, -44, 30, -60, -24, 14, -12, -20, 4], -16, 16, 4.4, [[-168, -26, 6, -240, -26, 6, -240, -66, 6]])
	d.z("polymer").side2([-34, 8, 3, -112, 5, 3, -112, -20, 6, -60, -14, 6, -34, -10, 3], 15.4, 17.6, 1.2)
	for s in [1.0, -1.0]:
		d.checker([-44, 4, 0, -104, 1, 0, -104, -14, 0, -60, -9, 0, -44, -6, 0], 17.4, s, 3.4, 0.8)
	for i in 5:
		d.z("steel_dark").side2(Draw.oblong(-196 - i * 14, 3, 12, 3, 70), 15.6, 16.6, 0.2)
	d.z("polymer").sec(Draw.oblong(0, -38, 112, 36, 90), -288, -280, 1.6)
	d.z("nickel").screw2(-268, -4, 16, 3, "slot", 0.6).screw2(-268, -78, 16, 3, "slot", 0.6)
	K._swivel(d, -230, -76)

# Six-notch tube with a boxy sliding body, twin storage tubes and a toe hook.
static func stk_ridge_slide(d: Draw) -> void:
	K._collar(d, "metal", 20, -14)
	d.z("alu").cx(-190, -10, 14.6, 0, 0, 1).box(-186, -14, -20, -12, -4.6, 4.6, 1)
	for i in 6:
		d.z("hole").cy(-34 - i * 13, 0, -20.4, -18, 2.8, 0)
	d.move("slide", "slide", Vector3(1, 0, 0), 26, Vector3.ZERO, K.KICK)
	d.z("polymer").solid([-112, 18, 4, -262, 20, 4, -268, 16, 3, -268, -88, 5, -250, -92, 6, -206, -40, 16, -112, -24, 5], -13, 13, 3, [[-226, -22, 5, -252, -22, 5, -252, -62, 6]])
	for s in [1.0, -1.0]:
		d.z("polymer").at(0, 6, 15.0 * s).cx(-262, -120, 9, 0, 0, 2).home()
		d.z("steel_dark").knurl("x", 6, 15.0 * s, -121, -114, 9.4, 20, 0.8, 0.8)
	d.z("steel_dark").solid([-116, -22, 2, -170, -28, 3, -176, -38, 3, -140, -34, 3, -116, -30, 2], -7, 7, 1.4)
	d.z("paint_orange").box(-172, -160, -33, -29, -7.6, 7.6, 0.8)
	d.z("rubber").sec(Draw.oblong(0, -37, 112, 32, 90), -278, -266, 2)
	for i in 7:
		d.z("rubber").box(-280, -276, -82 + i * 14, -76 + i * 14, -13, 13, 1)
	d.still()

# Light wire frame: two bent rods each side, clamped in a short tube at the front and a ribbed butt plate at the back.
static func stk_ridge_skel(d: Draw) -> void:
	K._collar(d, "metal", 20, -14)
	d.z("metal").cx(-96, -12, 15.6, -2, 0, 1.4)
	d.z("steel_dark").cx(-104, -84, 17.4, -2, 0, 1.6).box(-100, -88, -36, -8, -13, 13, 2)
	for s in [1.0, -1.0]:
		d.z("steel_bright").wire([Vector3(-92, 6, 11.4 * s), Vector3(-150, 4, 12 * s), Vector3(-230, 2, 13 * s), Vector3(-270, 2, 13 * s), Vector3(-281, 2, 13 * s)], 3.2, 5, 10)
		d.wire([Vector3(-92, -28, 11.4 * s), Vector3(-140, -34, 12 * s), Vector3(-220, -66, 13 * s), Vector3(-262, -80, 13 * s), Vector3(-281, -82, 13 * s)], 3.2, 6, 10)
		for x in [-156.0, -212.0]:
			var k: float = (-x - 156.0) / 56.0
			d.z("steel_dark").cy(x, 12.4 * s, -40 - k * 24, 5, 2.4, 0.4)
	for v in [Vector2(-156, 4), Vector2(-156, -39), Vector2(-212, 3), Vector2(-212, -62)]:
		d.z("nickel").cz(v.x, v.y, -13, 13, 2.6, 0.4)
	d.z("fabric").box(-228, -150, 0, 8, -16, 16, 3)
	d.z("polymer").sec(Draw.oblong(0, -38, 112, 34, 90), -286, -276, 1.6)
	for i in 7:
		d.z("rubber").box(-291, -285, -84 + i * 14, -76 + i * 14, -14, 14, 1.4)

# ---------------------------------------------------------------- grips

static func grp_ridge_classic(d: Draw) -> void:
	G._top(d)
	G._lean(d).z("polymer").solid([0, -20, 3, 0, 18, 3, 16, 17, 8, 30, 21, 5, 44, 15, 8, 58, 20, 5, 74, 15, 8, 112, 18, 6, 118, 22, 3, 120, -21, 4, 60, -18, 20], -14.6, 14.6, 5)
	for s in [1.0, -1.0]:
		d.z("rubber").solid([16, -13, 6, 18, 8, 6, 104, 8, 6, 106, -14, 6], minf(13.8 * s, 16 * s), maxf(13.8 * s, 16 * s), 1.2)
		d.checker([20, -10, 0, 22, 5, 0, 100, 5, 0, 102, -11, 0], 15.8, s, 3.4, 0.8)
	d.z("steel_dark").box(118, 121, -20, 20, -13, 13, 1).home()

static func grp_ridge_slim(d: Draw) -> void:
	G._top(d, "alu")
	G._lean(d, 26).z("polymer").loft([[0, 0, 0, 18, 13, 3], [30, 1, 0, 14, 11.4, 3], [80, 1, 0, 14, 11.4, 3], [112, 0, 0, 17, 13, 3]], 2, 5)
	for i in 14:
		d.z("rubber").box(12 + i * 7, 15 + i * 7, -17.4, -8, -9, 9, 1)
	d.z("paint_orange").box(108, 114, -17.6, 18, -13.6, 13.6, 1.4).home()

static func grp_ridge_palm(d: Draw) -> void:
	G._top(d)
	G._lean(d).z("polymer").loft([[0, 0, 0, 20, 14, 3], [22, -1, 0, 18, 15, 2.8], [56, -4, 0, 24, 20, 2.4], [92, -1, 0, 20, 16, 2.6], [116, 1, 0, 21, 16, 2.8]], 2, 7)
	d.z("rubber").loft([[14, -9, 0, 12, 15, 2.6], [30, -10, 0, 16, 18.6, 2.5], [56, -12, 0, 19, 21.6, 2.4], [84, -9, 0, 16, 18.4, 2.5], [100, -8, 0, 12, 15, 2.6]], 3, 6)
	for i in 5:
		d.z("rubber").solid(Draw.oblong(28 + i * 13, 10, 20, 4, 74), -17.6, 17.6, 1.4)
	d.home()

static func grp_lattice_skel(d: Draw) -> void:
	G._top(d, "alu")
	G._lean(d).z("alu")
	d.solid([0, 14, 1, 0, 20, 1, 114, 21, 3, 114, 15, 1], -9, 9, 1.4).solid([0, -18, 1, 0, -12, 1, 114, -14, 1, 114, -20, 3], -9, 9, 1.4).box(108, 117, -20, 21, -11, 11, 2)
	for i in 4:
		var x := i * 27.0
		d.solid([x, 16, 0, x + 6, 16, 0, x + 28, -14, 0, x + 22, -14, 0], -4.4, 4.4, 1).solid([x, -14, 0, x + 6, -14, 0, x + 28, 16, 0, x + 22, 16, 0], -4.4, 4.4, 1)
		d.z("paint_blue").cz(x + 14, 1, -6, 6, 5, 1).z("alu")
	d.z("rubber").box(10, 104, -23, -17, -8, 8, 2).home()

static func grp_upright_90(d: Draw) -> void:
	G._top(d, "metal")
	d.at(-4, -4, 0, 0, 0, -92).z("polymer").cx(0, 112, 17, 0, 0, 2)
	for i in 9:
		d.z("rubber").tube(12 + i * 10.6, 19 + i * 10.6, 19.4, 15, 0, 0, 1.6)
	d.z("steel_dark").sec(Draw.gon(0, 0, 20.4, 6, 0, 1.4), 108, 119, 1.6).home()

static func grp_beavertail_pro(d: Draw) -> void:
	G._top(d)
	d.z("polymer").solid([-54, 3, 3, -34, -2, 8, -14, -2, 2, -12, -40, 4, -34, -44, 16, -42, -16, 14, -56, -3, 3], -12, 12, 4)
	G._lean(d).z("polymer").loft([[0, 0, 0, 20, 14, 3], [28, 0, 0, 19, 14.6, 2.8], [90, 0, 0, 20, 15, 2.8], [114, 2, 0, 25, 18, 3]], 1.8, 6)
	for s in [1.0, -1.0]:
		d.checker([16, -13, 0, 16, 12, 0, 96, 12, 0, 96, -13, 0], 14.2, s, 3.6, 1.2)
	d.z("nickel").box(112, 117, -24, 27, -17, 17, 1.4)
	d.screw2(6, 4, 14, 3, "slot", 0.8).home()

static func grp_hook_shelf(d: Draw) -> void:
	G._top(d)
	G._lean(d).z("polymer").loft([[0, 0, 0, 20, 14, 4], [40, 0, 0, 19, 14, 4], [110, 1, 0, 21, 15, 4]], 1.4, 5)
	d.solid([-2, 14, 1, 4, 36, 3, 10, 38, 3, 18, 20, 6, 24, 14, 1], -8, 8, 2.2)
	d.z("rubber").side2([22, -13, 4, 22, 10, 4, 96, 10, 4, 96, -13, 4], 13.4, 15.4, 0.9)
	d.move("door", "rotate", Vector3(0, 0, 1), 70, Vector3(112, -20, 0), G.TURN)
	d.z("paint_yellow").box(110, 116, -20, 22, -15.6, 15.6, 1.6).z("steel_dark").cz(113, -20, -12, 12, 3, 0.5).still().home()

static func grp_monolith_block(d: Draw) -> void:
	G._top(d, "metal")
	G._lean(d).z("metal").solid([0, -20, 1, 0, 20, 1, 118, 20, 1, 118, -20, 1], -15, 15, 2)
	for i in 8:
		d.z("steel_dark").box(14 + i * 12, 19 + i * 12, 18, 21, -13, 13, 0.4)
	d.z("nickel").side2([24, -12, 0, 24, 10, 0, 94, 10, 0, 94, -12, 0], 14.6, 15.8, 0.5)
	d.at(-4, -4, 0, 0, 0, -106).z("steel_dark")
	for x in [30, 88]:
		d.screw2(x, -1, 15.8, 4, "hex", 1.2)
	d.home()

static func grp_shark_fin(d: Draw) -> void:
	G._top(d)
	G._lean(d, 24).z("polymer").loft([[0, 0, 0, 19, 13, 3], [34, 0, 0, 16, 12, 2.8], [80, 0, 0, 16, 12, 2.8], [108, 3, 0, 20, 13, 2.8]], 2, 6)
	d.z("rubber").solid([10, -12, 1, 56, -34, 2, 66, -34, 3, 60, -22, 6, 78, -12, 1], -3.4, 3.4, 1.4)
	d.z("polymer").solid([96, 14, 2, 102, 34, 3, 112, 36, 3, 116, 14, 2], -9, 9, 2.6)
	for i in 3:
		d.z("steel_dark").solid(Draw.oblong(30 + i * 10, 3 - i, 18, 2.4, 70), -12.6, 12.6, 0.5)
	d.home()

static func grp_flute_line(d: Draw) -> void:
	G._top(d, "nickel")
	var pr := []
	for i in 10:
		var a := i * TAU / 10
		pr.append_array([cos(a) * 14.6, sin(a) * 20, 1.4, cos(a + TAU / 20) * 11.4, sin(a + TAU / 20) * 16.4, 2.4])
	G._lean(d).z("polymer").sec(pr, 0, 112, 1.4)
	d.z("nickel").sec(Draw.oblong(0, 0, 44, 33, 90), 110, 117, 1.4).sec(Draw.oblong(0, 0, 44, 33, 90), 0, 5, 1.2).home()

# Waisted vertical foregrip with finger ridges and a screw cap.
static func fgp_ridge_vertical(d: Draw) -> void:
	d.z("metal").sec([-13, -3, 1, -10.6, -3, 0.4, -10.6, 0, 0.2, 10.6, 0, 0.2, 10.6, -3, 0.4, 13, -3, 1, 13, 6, 2, 9, 10, 2, -9, 10, 2, -13, 6, 2], -21, 21, 1)
	d.z("steel_dark").cz(-10, 1, 12, 15, 3.6, 0.6).cz(10, 1, 12, 15, 3.6, 0.6)
	d.z("polymer").turn_y([9, 0, 9, 17, 14, 17.4, 22, 14, 26, 15.4, 31, 14, 36, 15.8, 41, 14.2, 46, 16, 51, 14.4, 56, 16.2, 61, 14.8, 70, 17, 74, 17.6, 74, 0], 0, 0, 32)
	d.z("steel_dark").knurl("y", 0, 0, 74, 83, 17.4, 26, 1, 1.2)
	d.z("paint_orange").cy(0, 0, 82, 84, 9, 0.6)
