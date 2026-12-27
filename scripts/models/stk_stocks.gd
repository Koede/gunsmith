extends RefCounted
## Stocks. The front plane is x=0 and everything hangs back to -X. Butt faces are about 112 tall round y=-38,
## so any butt pad fits; a cheek rest sits on the comb.

const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]
const KICK := [[0.0, 0.0], [0.1, 1.0], [0.45, 0.0], [1.0, 0.0]]

static func _collar(d: Draw, zone := "metal", r := 21.0, back := -16.0) -> void:
	d.z(zone).cx(back, -3, r, 0, 0, 0.8)
	d.z("steel_dark").knurl("x", 0, 0, -8, 0, r + 1.4, 30, 0.8, 0.6)

static func _pad(d: Draw, x: float, y := -38.0) -> void:
	d.slot("butt_pad", x, y, 0)

static func _swivel(d: Draw, x: float, y: float) -> void:
	d.z("steel_dark").cy(x, 0, y - 6, y + 2, 3.4, 0.5).wire([Vector3(x - 1, y - 5, -9), Vector3(x - 6, y - 16, -9), Vector3(x - 6, y - 16, 9), Vector3(x - 1, y - 5, 9), Vector3(x - 1, y - 5, -9)], 1.4, 3)

# Dark hardwood with a rolled cheekpiece on the left, checkered wrist, brass butt trim.
static func stk_ironwood_settle(d: Draw) -> void:
	_collar(d, "brass", 19)
	d.z("wood").loft([[-14, -1, 0, 19, 17, 2.6], [-46, -5, 4, 19, 16, 2.6], [-86, -13, 6, 25, 16, 2.8], [-150, -21, 5, 37, 17, 3], [-230, -31, 4, 49, 18, 3.2], [-284, -37, 2, 55, 18.6, 3.4]], 1.5, 6)
	d.skin_checker(0.76, 0.95, 42, 2.8, 0.7)
	d.loft([[-104, 8, 0, 3, 3, 2.4], [-130, 3, 0, 13, 10, 2.6], [-186, 0, 0, 17, 13, 2.6], [-236, 4, 0, 9, 9, 2.4], [-256, 6, 0, 3, 3, 2.4]], 1, 5)
	d.z("brass").sec(Draw.oblong(0, -38, 114, 38.4, 90), -288, -283, 0.6)
	d.solid(Draw.oblong(-196, -34, 30, 18), -18.6, 18.6, 0.6)
	_swivel(d, -232, -78)
	_pad(d, -288)

# Round six-notch tube with a slim sliding body and a big latch lever below.
static func stk_sixfold_tube(d: Draw) -> void:
	_collar(d, "metal", 19, -14)
	d.z("alu").cx(-196, -10, 15, 0, 0, 1)
	d.box(-190, -14, -19, -12, -4, 4, 0.8)
	for i in 6:
		d.z("hole").cy(-40 - i * 14, 0, -19.4, -17, 2.8, 0)
		d.z("mark_white").text(str(i + 1), -40 - i * 14, -1, 15, 1, 5)
	d.move("slide", "slide", Vector3(1, 0, 0), 42, Vector3.ZERO, TURN)
	d.z("polymer").solid([-122, 19, 3, -272, 19, 3, -276, -92, 5, -262, -94, 6, -226, -34, 14, -122, -21, 4], -14, 14, 3.4, [[-240, -26, 6, -240, -8, 4, -262, -8, 4, -262, -62, 5]])
	d.z("rubber").side2(Draw.oblong(-168, 0, 70, 12), 13.6, 15, 0.6)
	d.z("steel_dark").solid([-128, -22, 2, -168, -26, 3, -172, -34, 2, -150, -34, 3, -126, -28, 2], -8, 8, 1.2)
	d.z("polymer").sec(Draw.oblong(0, -38, 112, 32, 90), -278, -270, 1.4)
	d.still()
	d.slot("cheek", -190, 19, 0)
	_pad(d, -278)

# One bent wire loop with a leather sling thong laced across it.
static func stk_wirebone_skeleton(d: Draw) -> void:
	_collar(d, "metal", 19, -26)
	d.z("steel_bright")
	for s in [1.0, -1.0]:
		d.wire([Vector3(-20, 8, 10 * s), Vector3(-80, 7, 12 * s), Vector3(-250, 10, 13 * s), Vector3(-276, 8, 13 * s), Vector3(-284, -8, 13 * s), Vector3(-290, -46, 13 * s), Vector3(-284, -84, 13 * s), Vector3(-272, -92, 12 * s), Vector3(-256, -82, 12 * s), Vector3(-150, -34, 11 * s), Vector3(-60, -12, 10 * s), Vector3(-20, -8, 10 * s)], 3.4, 7, 10)
	for v in [Vector2(-268, 10), Vector2(-288, -46), Vector2(-262, -86), Vector2(-150, -34), Vector2(-140, 8)]:
		d.cz(v.x, v.y, -13, 13, 2.8, 0.4)
	d.z("leather")
	for i in 5:
		var x := -164.0 - i * 9
		d.wire([Vector3(x, 12.6, 0), Vector3(x, 8, 17), Vector3(x - 2, 3.4, 0), Vector3(x, 8, -17), Vector3(x, 12.6, 0)], 3.2, 4, 8)
	d.z("rubber").wire([Vector3(-288, -24, -13.4), Vector3(-291, -46, -13.4), Vector3(-287, -68, -13.4)], 5, 4).wire([Vector3(-288, -24, 13.4), Vector3(-291, -46, 13.4), Vector3(-287, -68, 13.4)], 5, 4)

# Solid slab with bolted side weights and a hydraulic cylinder pushing the butt plate.
static func stk_slabback_block(d: Draw) -> void:
	_collar(d, "metal", 21, -18)
	d.z("metal").solid([-14, 18, 3, -248, 18, 3, -248, -92, 3, -150, -92, 6, -110, -40, 8, -14, -21, 4], -17, 17, 2.4, [Draw.oblong(-128, -30, 40, 12, 40)])
	d.z("alu").side2([-160, -6, 3, -238, -6, 3, -238, -82, 3, -168, -82, 3], 16.6, 21, 1.4)
	for x in [-172, -226]:
		for y in [-18, -70]:
			d.z("nickel").screw2(x, y, 21, 5, "hex", 1.6)
	d.move("ram", "slide", Vector3(1, 0, 0), 12, Vector3.ZERO, KICK)
	d.z("steel_bright").cx(-276, -240, 9, 2, 0, 0.6).cx(-276, -240, 9, -76, 0, 0.6)
	d.z("metal").sec(Draw.oblong(0, -38, 114, 40, 90), -284, -275, 1.6).still()
	d.z("copper").tube(-254, -247, 13, 9, 2, 0, 0.6).tube(-254, -247, 13, 9, -76, 0, 0.6)
	d.z("paint_yellow").text("40", -56, -9, 17, 1, 14, "mark_white").text("40", -56, -9, 17, -1, 14, "mark_white")
	d.slot("cheek", -170, 18, 0)
	_pad(d, -284)

# Hinge knuckle at the front, flat pierced arm behind it, closes round beside the receiver.
static func stk_sidehinge_fold(d: Draw) -> void:
	d.z("metal").box(-12, 0, -22, 22, -18, 18, 2.4)
	d.z("steel_dark").cy(-15, 19, -20, 20, 6, 0.8).z("paint_red").cz(-6, 0, -21, -17, 5, 0.8)
	d.move("fold", "rotate", Vector3(0, 1, 0), 172, Vector3(-15, 0, 19), TURN)
	d.z("metal").box(-30, -12, -17, 17, -16, 18, 2)
	d.z("alu").solid([-28, 15, 2, -236, 15, 2, -262, 12, 4, -270, -88, 6, -252, -92, 5, -200, -34, 14, -28, -15, 3], -8, 8, 1.8, [Draw.oblong(-62, 0, 40, 13), Draw.oblong(-116, 0, 48, 14), Draw.oblong(-172, -4, 44, 16), [-206, 4, 4, -248, 4, 4, -254, -66, 6, -222, -34, 8]])
	d.z("rubber").solid([-262, 16, 4, -276, 14, 5, -286, -40, 20, -280, -96, 5, -266, -94, 4, -272, -40, 16], -16, 16, 3)
	for i in 6:
		d.z("steel_dark").solid(Draw.oblong(-281.5 - (2.4 - absf(i - 2.5)) * 0.9, 2 - i * 16, 9, 3, 90), -14, 14, 0.4)
	d.still()

# Two pressed steel struts that swing under the gun, with a rocking butt cradle.
static func stk_underfold_skeleton(d: Draw) -> void:
	d.z("metal").box(-34, 0, -24, 20, -17, 17, 2.4)
	d.z("steel_dark").cz(-18, -10, -25, 25, 9, 1).z("nickel").screw2(-18, -10, 25, 5, "slot", 1)
	d.move("fold", "rotate", Vector3(0, 0, 1), 168, Vector3(-18, -10, 0), TURN)
	for s in [1.0, -1.0]:
		var a: float = 19.0 * s
		var b: float = 23.0 * s
		d.z("metal").solid([-12, -2, 6, -12, -19, 6, -240, -52, 5, -246, -38, 5], minf(a, b), maxf(a, b), 1, [Draw.oblong(-74, -18, 50, 7, 8), Draw.oblong(-136, -27, 50, 7, 8), Draw.oblong(-198, -36, 46, 7, 8)])
	d.z("steel_dark").cz(-238, -44, -24, 24, 5, 0.8)
	d.z("metal").solid([-232, -37, 3, -266, -30, 2, -266, -58, 2, -232, -51, 3], -8, 8, 1.4)
	d.z("metal").strap([-236, 6, -250, 8, -262, 0, -268, -40, -264, -86, -250, -94, -238, -90], 40, 3.4, 6)
	d.z("steel_dark")
	for i in 7:
		d.box(-270.4 + absf(i - 3.0) * 0.9, -266 + absf(i - 3.0) * 0.9, -76 + i * 12, -72 + i * 12, -18, 18, 0.5)
	d.still()

# Short strut ending in an open forearm cuff with a buckled strap.
static func stk_forearm_cuff(d: Draw) -> void:
	_collar(d, "metal", 18, -24)
	d.z("alu").solid([-20, 10, 3, -60, 10, 4, -128, 36, 5, -170, 36, 5, -170, 26, 3, -128, 24, 6, -62, -10, 6, -20, -10, 3], -8, 8, 1.6)
	d.z("polymer").sec(Draw.arc(0, 76, 50, 45.4, 154, 386, 30), -176, -94, 1.4)
	d.z("rubber").sec(Draw.arc(0, 76, 45.6, 42, 160, 380, 30), -172, -98, 1)
	for x in [-116, -154]:
		d.z("metal").sec(Draw.arc(0, 76, 52, 49, 176, 364, 26), x - 6, x + 6, 0.6)
	d.z("fabric").wire([Vector3(-135, 92, 49), Vector3(-135, 118, 38), Vector3(-135, 130, 0), Vector3(-135, 118, -38), Vector3(-135, 92, -49)], 5, 6)
	d.z("steel_dark").box(-145, -125, 126, 137, -10, 10, 1.6).z("steel_bright").box(-142, -128, 129, 138, -4, 4, 1)

# Machined spine with two big dials: one lifts the comb, one sets the length.
static func stk_combmaster(d: Draw) -> void:
	_collar(d, "metal", 20, -18)
	d.z("alu").solid([-14, 14, 3, -210, 14, 2, -210, -20, 2, -120, -20, 6, -90, -15, 5, -14, -15, 3], -12, 12, 2, [Draw.oblong(-56, 0, 40, 11), Draw.oblong(-196, -8, 8, 8)])
	d.box(-216, -196, -78, 12, -11, 11, 2)
	d.move("comb", "slide", Vector3(0, 1, 0), 12, Vector3.ZERO, TURN)
	d.z("steel_bright").cy(-110, 0, 10, 36, 4.4, 0.6).cy(-180, 0, 10, 36, 4.4, 0.6)
	d.z("polymer").loft([[-82, 38, 0, 6, 14, 3], [-100, 39, 0, 8, 16, 3], [-190, 39, 0, 8, 16, 3], [-208, 38, 0, 6, 14, 3]], 3, 4)
	d.z("rubber").loft([[-94, 45, 0, 4, 11, 2.6], [-145, 46, 0, 4.4, 12, 2.6], [-196, 45, 0, 4, 11, 2.6]], 3, 3).still()
	d.z("paint_orange").knurl("z", -145, 2, -21, -11, 14, 26, 1.4, 1).knurl("z", -145, 2, 11, 21, 14, 26, 1.4, 1)
	d.z("steel_bright").cx(-268, -210, 5.4, -2, 0, 0.4).cx(-268, -210, 5.4, -66, 0, 0.4)
	d.z("steel_dark").coil(-262, -222, 9, 1.4, 5, -34)
	d.z("paint_orange").knurl("x", -34, 0, -236, -224, 15, 26, 1.4, 1)
	d.z("alu").sec(Draw.oblong(0, -38, 114, 34, 90), -276, -266, 1.8)
	_pad(d, -276)

# Grey-and-honey laminate with a real thumbhole and a flared toe.
static func stk_thumbhole_sporter(d: Draw) -> void:
	_collar(d, "steel_dark", 19)
	var pr := [-12, 19, 5, -120, 17, 14, -276, 17, 5, -282, -40, 60, -280, -95, 6, -206, -88, 14, -150, -58, 20, -112, -96, 14, -84, -98, 9, -78, -84, 10, -62, -40, 18, -12, -19, 8]
	var hole := [-84, -8, 12, -146, -10, 14, -148, -34, 14, -116, -52, 12, -96, -40, 14]
	var z := ["wood", "leather", "wood", "leather", "wood"]
	for i in 5:
		d.z(z[i]).solid(pr, -18 + i * 7.2, -18 + (i + 1) * 7.2, 3.4 if i in [0, 4] else 0.0, [hole])
	d.z("steel_dark").side2(Draw.oblong(-214, -36, 60, 8, 18), 17.6, 18.4, 0.2)
	d.z("brass").screw2(-252, -70, 18, 5, "slot", 0.8)
	_swivel(d, -188, -80)
	d.slot("cheek", -190, 17.4, 0)
	_pad(d, -281)

# Smooth body with a clear window on a blue gel block.
static func stk_gel_core_stock(d: Draw) -> void:
	_collar(d, "metal", 20)
	d.z("polymer").solid([-12, 19, 5, -276, 19, 6, -276, -94, 6, -214, -88, 16, -110, -34, 40, -12, -19, 6], -17, 17, 4, [[-158, 6, 10, -258, 6, 10, -258, -72, 12, -214, -66, 16, -158, -34, 16]])
	d.z("paint_blue").solid([-160, 4, 9, -256, 4, 9, -256, -70, 11, -214, -64, 15, -160, -33, 15], -11, 11, 5)
	for v in [Vector2(-178, -8), Vector2(-206, -18), Vector2(-232, -8), Vector2(-240, -40), Vector2(-212, -44), Vector2(-186, -28)]:
		d.z("glow_blue").ball(v.x, v.y, 9.6, 3.6).ball(v.x, v.y, -9.6, 3.6)
	d.z("steel_dark").side2([-154, 10, 12, -262, 10, 12, -262, -77, 14, -213, -70, 16, -154, -38, 17], 16.4, 18.2, 0.6, [], 0.8, "", [[-159, 5, 10, -257, 5, 10, -257, -71, 12, -214, -65, 16, -159, -34, 16]])
	_pad(d, -276)

# Bare hydraulic tube: polished piston, bellows boot, valve block.
static func stk_piston_sleeve(d: Draw) -> void:
	_collar(d, "metal", 21, -20)
	d.z("metal").cx(-128, -16, 18, 0, 0, 1.4)
	for x in [-40, -70, -100]:
		d.z("copper").tube(x - 4, x, 19.4, 17)
	d.z("metal").box(-122, -84, -34, -14, -10, 10, 2).z("brass").cy(-103, 0, -40, -32, 5, 0.8).knurl("x", -26, 0, -84, -76, 6, 14, 0.8)
	d.move("piston", "slide", Vector3(1, 0, 0), 26, Vector3.ZERO, KICK)
	d.z("steel_bright").cx(-240, -120, 12, 0, 0, 0.6)
	d.z("metal").solid([-226, 17, 3, -262, 17, 3, -262, -92, 4, -244, -92, 4, -226, -20, 8], -14, 14, 2.4, [Draw.oblong(-248, -44, 36, 9, 78)]).still()
	d.z("rubber")
	for i in 7:
		d.turn([-128 - i * 12, 13, -134 - i * 12, 19, -140 - i * 12, 13], 0, 0, 28, 60)
	_pad(d, -262)

# Quilted soft cover laced round a slim core, thick rolled cheek pad.
static func stk_hushpad_cheek(d: Draw) -> void:
	_collar(d, "rubber", 20)
	d.z("fabric").loft([[-12, 0, 0, 19, 17, 2.6], [-60, -3, 4, 21, 17, 2.8], [-130, -14, 6, 32, 18, 3], [-210, -28, 4, 46, 18, 3.2], [-270, -37, 0, 55, 18, 3.4]], 2, 5)
	d.z("rubber").loft([[-92, 20, 0, 4, 10, 2.4], [-112, 22, 0, 13, 20, 2.5], [-220, 20, 0, 14, 21, 2.5], [-246, 18, 0, 5, 12, 2.4]], 4, 5)
	d.z("steel_dark")
	for i in 7:
		var x := -100.0 - i * 24
		d.box2(x, x + 1.2, -46 - i * 4, 8, 17, 19.4, 0)
	d.box2(-256, -84, -24, -23, 17.4, 19.2, 0)
	d.z("leather")
	for i in 6:
		d.wire([Vector3(-120 - i * 24, -50 - i * 5.4, 9), Vector3(-126 - i * 24, -56 - i * 5.4, 0), Vector3(-132 - i * 24, -53 - i * 5.4, -9)], 1.8, 3)
	_pad(d, -271)

# Club of dark wood with an iron toe and studs.
static func stk_clubfoot_butt(d: Draw) -> void:
	_collar(d, "metal", 19)
	d.z("wood").loft([[-12, 0, 0, 19, 16, 2.6], [-70, -4, 6, 20, 16, 2.6], [-150, -20, 14, 25, 17, 2.8], [-220, -42, 14, 38, 20, 3], [-256, -52, 4, 50, 22, 3]], 1, 6)
	d.z("metal").solid([-246, 6, 4, -272, 10, 8, -286, -30, 26, -292, -98, 6, -262, -120, 9, -226, -100, 10, -240, -60, 14], -25, 25, 5)
	d.z("steel_bright")
	for v in [Vector2(-262, -8), Vector2(-268, -36), Vector2(-272, -64), Vector2(-266, -96), Vector2(-244, -98)]:
		d.turn_z([24, 6, 27, 5, 30, 0], v.x, v.y, 14).at(0, 0, 0, 0, 180).turn_z([24, 6, 27, 5, 30, 0], -v.x, v.y, 14).home()
	d.z("metal")
	for x in [-90, -190]:
		d.at(x, -8.0 if x > -100 else -31.0, 0, 0, 0, 10).sec(Draw.oblong(0, 0, 46.0 if x > -100 else 66.0, 38, 90), -5, 5, 0.8, [Draw.oblong(0, 0, 40.0 if x > -100 else 60.0, 32, 90)]).home()

# Twin rods that push flush into a small housing, with a slim curved butt.
static func stk_rodline_collapse(d: Draw) -> void:
	d.z("metal").sec([-19, -19, 6, 19, -19, 6, 19, 19, 6, -19, 19, 6], -58, 0, 2)
	d.z("steel_dark").box(-50, -10, 18, 21, -8, 8, 1).z("paint_orange").cy(-30, 0, -24, -18, 6, 0.8)
	d.move("rods", "slide", Vector3(1, 0, 0), 112, Vector3.ZERO, TURN)
	d.z("steel_bright").cx(-190, -20, 4, 9, 12, 0.6).cx(-190, -20, 4, 9, -12, 0.6)
	for i in 5:
		d.z("steel_dark").tube(-172 + i * 24, -170 + i * 24, 4.2, 3, 9, 12).tube(-172 + i * 24, -170 + i * 24, 4.2, 3, 9, -12)
	d.z("metal").solid([-182, 17, 3, -194, 17, 4, -202, -20, 20, -198, -62, 4, -188, -62, 3, -190, -20, 14], -17, 17, 2)
	d.z("rubber").solid([-194, 15, 2, -199, 13, 3, -207, -20, 20, -203, -60, 3, -197, -60, 2, -201, -20, 18], -16, 16, 1.4).still()

# Box stock with a hinged side lid, tins and notes inside.
static func stk_cache_stock(d: Draw) -> void:
	_collar(d, "metal", 20)
	var pr := [-12, 18, 4, -272, 18, 4, -272, -90, 5, -140, -76, 14, -84, -22, 14, -12, -18, 4]
	var room := [-128, 8, 4, -258, 8, 4, -258, -74, 5, -146, -64, 8, -128, -48, 6]
	d.z("polymer").solid(pr, -16, 10, 2.4, [], [[room, 22.0, "steel_dark"]]).solid(pr, 10, 16, 2.4, [room])
	d.z("brass").box(-180, -140, -58, -36, -10, 8, 1.6).z("ivory").box(-190, -146, -34, -4, -10, -2, 0.4).z("paint_green").cz(-220, -50, -10, 6, 15, 1.4).z("copper").cx(-250, -204, 7, -14, 0, 1)
	d.move("lid", "rotate", Vector3(1, 0, 0), -112, Vector3(-190, 11, 17), TURN)
	d.z("alu").solid([-124, 11, 5, -262, 11, 5, -262, -78, 6, -145, -68, 9, -124, -51, 7], 16.4, 20, 1.2)
	d.z("steel_bright").cx(-250, -136, 3, 12, 18, 0.4)
	d.z("paint_orange").cz(-196, -62, 19, 23, 6, 0.8)
	for i in 4:
		d.z("alu").solid(Draw.oblong(-160 - i * 24, -20, 44, 4, 90), 19.6, 21.2, 0.5)
	d.still()
	d.z("steel_dark").sec(Draw.oblong(0, -36, 108, 32, 90), -278, -271, 1.4)

# Sloped armor plates bolted over a short stock, with a wide shoulder shield.
static func stk_rampart_plate(d: Draw) -> void:
	_collar(d, "metal", 21)
	d.z("steel_dark").solid([-12, 17, 4, -240, 14, 4, -240, -80, 4, -120, -40, 14, -12, -18, 4], -13, 13, 2)
	for s in [1.0, -1.0]:
		d.at(0, 0, 14 * s, 0, 5 * s).z("metal").solid([-34, 22, 4, -140, 22, 4, -134, -46, 5, -96, -40, 6, -34, -16, 6], minf(0, 6 * s), maxf(0, 6 * s), 1.4).home()
		d.at(0, 0, 16 * s, 0, 5 * s).solid([-130, 26, 4, -234, 26, 6, -234, -92, 6, -124, -56, 6], minf(0, 6 * s), maxf(0, 6 * s), 1.4).home()
		for v in [Vector2(-52, 10), Vector2(-120, 10), Vector2(-150, 12), Vector2(-216, 12), Vector2(-150, -48), Vector2(-216, -70)]:
			d.z("nickel").screw(v.x, v.y, 26.0 if v.x > -125 else 34.0, s, 4.4, "hex", 2.2)
		d.z("metal")
	d.sec([-40, -90, 10, 40, -90, 10, 52, -20, 12, 40, 34, 12, -40, 34, 12, -52, -20, 12], -258, -240, 3)
	d.z("rubber").sec([-32, -82, 10, 32, -82, 10, 40, -20, 12, 32, 24, 12, -32, 24, 12, -40, -20, 12], -266, -257, 2.4)
	d.z("paint_yellow").side2(Draw.oblong(-182, -18, 60, 6, -28), 32.6, 34.0, 0.1)

# Open frame with a brass weight that swings on a visible arc.
static func stk_pendulum_stock(d: Draw) -> void:
	_collar(d, "metal", 20)
	d.z("metal").solid([-12, 18, 4, -268, 18, 4, -268, -94, 5, -118, -60, 26, -60, -20, 16, -12, -18, 4], -13, 13, 2.2, [[-86, 2, 8, -250, 2, 8, -250, -74, 8, -130, -48, 20]])
	d.z("steel_dark")
	for i in 9:
		var a := deg_to_rad(-90.0 - 34 + i * 8.5)
		d.solid(Draw.oblong(-186 + cos(a) * 66, 6 + sin(a) * 66, 5, 1.6, rad_to_deg(a)), -13.4, 13.4, 0)
	d.move("swing", "rotate", Vector3(0, 0, 1), 26, Vector3(-186, 8, 0), [[0.0, 0.0], [0.15, 1.0], [0.45, -0.7], [0.7, 0.35], [1.0, 0.0]])
	d.z("steel_bright").solid(Draw.oblong(-186, -16, 52, 6, 90), -3, 3, 0.8)
	d.z("brass").cz(-186, -40, -20, 20, 17, 2.4).z("steel_dark").screw2(-186, -40, 20, 6, "slot", 0.6).still()
	d.z("nickel").cz(-186, 8, -16, 16, 6, 1)
	_pad(d, -268)

# Stacked fluid cells with a squeeze bulb and a gauge.
static func stk_adaptive_bladder(d: Draw) -> void:
	_collar(d, "metal", 20)
	d.z("polymer").solid([-12, 18, 4, -274, 18, 4, -274, -94, 5, -258, -94, 5, -250, -30, 14, -168, -22, 12, -90, -20, 10, -12, -18, 4], -14, 14, 2.6)
	d.solid([-150, -18, 4, -166, -18, 4, -178, -78, 8, -262, -88, 4, -262, -76, 4, -190, -68, 10], -12, 12, 2)
	d.z("paint_blue")
	for i in 3:
		d.loft([[-176, -32 - i * 14, 0, 5, 9, 2.2], [-190, -32 - i * 14, 0, 7.6, 17, 2.4], [-238, -33 - i * 15, 0, 7.6, 17, 2.4], [-251, -33 - i * 15, 0, 5, 9, 2.2]], 3, 4)
	d.z("rubber").wire([Vector3(-178, -38, 14), Vector3(-160, -46, 18), Vector3(-138, -34, 18), Vector3(-126, -8, 16)], 2.4, 5)
	d.z("rubber").loft([[-100, -30, 0, 6, 6, 2], [-112, -32, 0, 10, 10, 2], [-132, -36, 0, 9, 9, 2], [-140, -37, 0, 4, 4, 2]], 2, 4)
	d.z("nickel").cz(-120, 0, 13, 19, 11, 0.8).z("ivory").cz(-120, 0, 18.6, 19.4, 9, 0.1).z("paint_red").solid(Draw.oblong(-118, 2, 12, 1.6, 40), 19.2, 20, 0)
	d.slot("cheek", -196, 18, 0)
	_pad(d, -274)
