extends RefCounted
## Handguards. The rear face is x=0, the barrel runs down the middle, so everything here is hollow. A top rail sits at the
## height of the receiver's rail (29). Rail covers clip to flat lands on the sides.

const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]
const RACK := [[0.0, 0.0], [0.3, 1.0], [0.45, 1.0], [0.85, 0.0], [1.0, 0.0]]
const B := preload("res://scripts/models/brl_common.gd")

## Four sockets for clip-on covers: two on each side at x0 and x1, y up, zf out.
static func _covers(d: Draw, x0: float, x1: float, zf: float, y := 0.0) -> void:
	d.slot("rail_cover_1", x0, y, zf, 90).slot("rail_cover_2", x1, y, zf, 90)
	d.slot("rail_cover_3", x0, y, -zf, -90).slot("rail_cover_4", x1, y, -zf, -90)

static func _tops(d: Draw, x0: float, x1: float, y := 29.0) -> void:
	for i in 3:
		d.slot("rail_top_%d" % (i + 1), lerpf(x0, x1, i / 2.0), y, 0)

static func _ring(d: Draw, zone: String, x0: float, x1: float, r: float, ri := 18.0) -> void:
	d.z(zone).tube(x0, x1, r, ri, 0, 0, 0.8)

# Flat-bottomed hardwood with a finger groove and a pale tip.
static func hg_wood_slab_forend(d: Draw) -> void:
	var s := [-23, -25, 8, 23, -25, 8, 26, 0, 14, 19, 15, 5, -19, 15, 5, -26, 0, 14]
	d.z("wood").shell(s, 3, 206, 8, [d.win(104, 0, 150, 5, 2.4), d.win(104, 180, 150, 5, 2.4)])
	d.z("ivory").shell([-22, -24, 8, 22, -24, 8, 25, 0, 14, 18, 14, 5, -18, 14, 5, -25, 0, 14], 206, 211, 6)
	d.z("steel_dark").shell([-21, -23, 8, 21, -23, 8, 24, 0, 14, 17, 13, 5, -17, 13, 5, -24, 0, 14], 211, 232, 5.4)
	_ring(d, "metal", 0, 5, 24)
	d.z("metal").box(120, 186, -28, -23.6, -10, 10, 1).z("brass").cy(40, 0, -26.4, -24, 5, 0.6).cy(176, 0, -29, -27, 3.4, 0.4)
	d.z("wood").checker([44, -8, 0, 120, -8, 0, 110, -19, 0, 54, -19, 0], 24.0, 1, 3, 0.8).checker([44, -8, 0, 120, -8, 0, 110, -19, 0, 54, -19, 0], 24.0, -1, 3, 0.8)
	d.slot("rail_under", 152, -28, 0, 180)
	_covers(d, 62, 150, 26)

# Thin pencil tube with fine rings and one small rail under the nose.
static func hg_slim_round_guard(d: Draw) -> void:
	d.z("polymer").shell(d.circ(0, 0, 21.4, 36), 4, 178, 2.8, [d.win(60, 90, 40, 5), d.win(120, 90, 40, 5)])
	for i in 9:
		d.tube(20 + i * 8, 24 + i * 8, 22.6, 20.6, 0, 0, 0.8)
	_ring(d, "metal", 0, 6, 23)
	_ring(d, "metal", 172, 182, 22.6)
	d.z("metal").at(0, 0, 0, 180).box(112, 168, 19, 23, -9, 9, 1).rail(112, 168, 22.6).home()
	d.slot("foregrip", 140, -28.2, 0, 180)
	_covers(d, 52, 132, 22.4)

# Long round alloy tube, knurled grip section, one flat rail on top.
static func hg_free_float_tube(d: Draw) -> void:
	var w := []
	for i in 6:
		for a in [20, 160, 200, 340]:
			w.append(d.win(150 + i * 25, a, 17, 8))
	d.z("alu").shell(d.circ(0, 0, 25, 40), 14, 304, 2.6, w)
	d.z("steel_dark").knurl("x", 0, 0, 0, 15, 26.4, 40, 0.9, 1)
	for i in 14:
		d.z("alu").tube(30 + i * 7, 33.6 + i * 7, 25.8, 24, 0, 0, 0.6)
	_ring(d, "metal", 296, 308, 25.8)
	d.z("alu").box(14, 304, 20, 24.6, -6, 6, 0.6).rail(14, 304, 23.4)
	_tops(d, 60, 260)
	_covers(d, 72, 220, 26)

# Square core with a full rail on every face.
static func hg_quad_rail_block(d: Draw) -> void:
	var w := []
	for i in 7:
		for a in [45, 135, 225, 315]:
			w.append(d.win(28 + i * 30, a, 18, 7))
	d.z("metal").shell(Draw.rect(-22, 22, -22, 22, 9), 6, 236, 3, w)
	_ring(d, "steel_dark", 0, 8, 25)
	for a in [0.0, 90.0, 180.0, 270.0]:
		d.at(0, 0, 0, a).z("metal").box(8, 234, 20.6, 24, -8, 8, 0.4).rail(8, 234, 23.4).home()
	d.z("paint_yellow")
	for i in 5:
		d.box(32 + i * 40, 33 + i * 40, 28.6, 29.3, -4, 4, 0)
	_tops(d, 50, 196)
	d.slot("rail_side_l", 200, 0, -29, -90).slot("rail_side_r", 200, 0, 29, 90)
	d.slot("foregrip", 150, -29, 0, 180)
	_covers(d, 60, 130, 29)

# Six-sided tube cut into an open diamond lattice.
static func hg_lattice_slot_l_mod(d: Draw) -> void:
	var w := []
	for f in 6:
		for i in 12:
			var dia := [-9.5, 0, 1, 0, -6.6, 1, 9.5, 0, 1, 0, 6.6, 1]
			w.append(d.win_poly(26 + i * 22 + (11 if f % 2 else 0), 30 + f * 60, dia))
	d.z("alu").shell(Draw.gon(0, 0, 28, 6, 0, 3), 6, 292, 2.4, w)
	_ring(d, "metal", 0, 8, 25.6)
	d.z("metal").shell(Draw.gon(0, 0, 29, 6, 0, 3), 284, 296, 3)
	d.z("paint_orange").shell(Draw.gon(0, 0, 28.6, 6, 0, 3), 8, 11, 2)
	d.slot("rail_lattice_1", 230, 0, 27, 90).slot("rail_lattice_2", 230, 0, -27, -90).slot("rail_lattice_3", 200, -24, 0, 180)
	_covers(d, 60, 140, 27)

# Punched barrel jacket under a louvred upper shield.
static func hg_vented_heat_shield(d: Draw) -> void:
	var w := []
	for i in 8:
		for a in [0, 45, 135, 180, 225, 270, 315]:
			w.append(d.win(24 + i * 22 + (11 if a % 90 else 0), a, 11, 11))
	d.z("metal").shell(d.circ(0, 0, 22, 36), 4, 214, 2, w)
	_ring(d, "steel_dark", 0, 8, 25)
	_ring(d, "steel_dark", 206, 216, 24)
	d.z("steel_bright").sec(Draw.arc(0, 0, 27.4, 25.4, -20, 200, 30), 14, 200, 0.4)
	for i in 9:
		d.z("steel_dark").at(30 + i * 19, 27.4, 0, 0, 0, 26).box(-6, 6, -0.4, 1.4, -11, 11, 0.4).home()
	for x in [22, 192]:
		d.z("copper").tube(x - 3, x + 3, 28, 26.4)
	_covers(d, 58, 146, 27.6)

# Short chunky polymer cone with deep finger ribs.
static func hg_carbine_short_guard(d: Draw) -> void:
	d.z("polymer")
	B.tube(d, [2, 25, 14, 25, 30, 23, 118, 23, 134, 27, 150, 27.6, 154, 26], 19, 40)
	for i in 6:
		B.tube(d, [30 + i * 14, 22.4, 32 + i * 14, 26, 38 + i * 14, 26, 40 + i * 14, 22.4], 20, 40)
	_ring(d, "metal", 0, 6, 26.4)
	for i in 4:
		d.z("hole").at(0, 0, 0, i * 36.0 - 54).plan(Draw.oblong(143, 0, 9, 5), 27.4, 27.8, 0).home()
	d.z("metal").at(0, 0, 0, 180).box(56, 118, 21, 24, -9, 9, 1).rail(56, 118, 23.4).home()
	d.slot("foregrip", 87, -29, 0, 180)
	_covers(d, 42, 112, 26.2)

# Long tapering guard with a full rail and stepped slots.
static func hg_long_rifle_guard(d: Draw) -> void:
	var w := []
	for i in 9:
		for a in [0, 180]:
			w.append(d.win(40 + i * 36, a, 25 - i * 1.4, 9 - i * 0.4))
		w.append(d.win(40 + i * 36, 270, 20, 6))
	d.z("alu").shell([-19, -26, 7, 19, -26, 7, 25, -8, 8, 21, 21, 6, -21, 21, 6, -25, -8, 8], 6, 372, 2.6, w)
	_ring(d, "metal", 0, 8, 25)
	d.z("steel_dark").shell([-20, -27, 7, 20, -27, 7, 26, -8, 8, 22, 22, 6, -22, 22, 6, -26, -8, 8], 362, 378, 3.4)
	d.z("alu").box(6, 370, 19, 24, -8, 8, 0.6).rail(6, 370, 23.4)
	_tops(d, 60, 330)
	_covers(d, 80, 220, 25)

# Bolted armor plates standing off a round core.
static func hg_armored_ballistic_guard(d: Draw) -> void:
	_ring(d, "steel_dark", 0, 10, 26)
	d.z("steel_dark").tube(4, 226, 21, 18)
	for i in 3:
		var x := 12.0 + i * 72
		for s in [1.0, -1.0]:
			d.z("metal").at(0, 0, 0, -8 * s).solid([x, -20, 5, x + 66, -20, 5, x + 68, 18, 8, x + 6, 20, 8], minf(24 * s, 30 * s), maxf(24 * s, 30 * s), 1.8).home()
			for v in [Vector2(x + 9, -13), Vector2(x + 59, -13), Vector2(x + 14, 12), Vector2(x + 60, 11)]:
				d.z("nickel").at(0, 0, 0, -8 * s).screw(v.x, v.y, 30, s, 3.2, "hex", 1.6).home()
		d.z("metal").at(0, 0, 0, 180).box(x, x + 68, 24, 29, -15, 15, 2).home()
	d.z("metal").solid([0, 24, 2, 220, 24, 2, 232, 18, 4, 226, 29, 2, 8, 30, 2], -14, 14, 1.4)
	d.z("paint_yellow").side2(Draw.oblong(118, 0, 40, 5, -30), 29.6, 30.6, 0.1)
	_covers(d, 48, 192, 30.6)

# Spiral of rubber tape over a slim tube, clamped at both ends.
static func hg_insulated_wrap(d: Draw) -> void:
	d.z("metal").tube(2, 208, 20, 17.6)
	d.z("rubber")
	for i in 11:
		d.turn([10 + i * 17, 19.4, 11 + i * 17, 24, 14 + i * 17, 25.4, 23 + i * 17, 24.6, 26 + i * 17, 19.4], 0, 0, 40)
	for x in [8.0, 104.0, 196.0]:
		d.z("steel_bright").tube(x, x + 7, 26.2, 23.6).box(x, x + 7, 24, 31, -4, 4, 1).z("steel_dark").cz(x + 3.5, 29, -7, 7, 2, 0.4)
	_ring(d, "metal", 0, 5, 24)
	_covers(d, 56, 154, 25)

# Two crossed-bar side frames tied by thin hoops.
static func hg_skeletal_cutaway(d: Draw) -> void:
	_ring(d, "metal", 0, 9, 25)
	_ring(d, "metal", 214, 222, 23)
	for s in [1.0, -1.0]:
		var a: float = minf(19.4 * s, 23 * s)
		var b: float = maxf(19.4 * s, 23 * s)
		d.z("metal").box(6, 218, 13, 17, a, b, 0.7).box(6, 218, -17, -13, a, b, 0.7)
		for i in 4:
			for k in [1.0, -1.0]:
				d.z("nickel" if k > 0 else "metal").solid(Draw.oblong(36 + i * 50, 0, 58, 5, 33 * k), a + (0.5 if k > 0 else 0.0), b - (0.0 if k > 0 else 0.6), 0.8)
			d.z("steel_dark").screw(36 + i * 50, 0, 23, s, 3, "hex", 0.8)
	d.z("metal")
	for x in [61, 161]:
		d.tube(x - 3, x + 3, 24, 20.6)
	d.box(6, 216, 20, 23.4, -4, 4, 0.8).box(6, 216, -23.4, -20, -4, 4, 0.8)
	_covers(d, 60, 160, 23.6)

# Slim tube whose rail wings swing out on numbered cams.
static func hg_rail_cam_transformer(d: Draw) -> void:
	d.z("alu").tube(2, 236, 20.6, 18)
	_ring(d, "metal", 0, 10, 25)
	_ring(d, "metal", 226, 238, 24)
	for x in [58.0, 118.0, 178.0]:
		d.z("copper").tube(x - 6, x + 6, 23.6, 20, 0, 0, 1)
		for i in 6:
			d.z("steel_dark").at(0, 0, 0, i * 60.0 + 30).cy(x, 0, 23, 24.4, 2, 0.2).home()
	for s in [1.0, -1.0]:
		d.move("wing_r" if s > 0 else "wing_l", "rotate", Vector3(1, 0, 0), 38 * s, Vector3(0, 18, 14 * s), TURN)
		d.z("metal").solid([16, -10, 2, 220, -10, 2, 220, 16, 3, 16, 16, 3], minf(22.4 * s, 26 * s), maxf(22.4 * s, 26 * s), 0.8, [Draw.oblong(58, 3, 34, 9), Draw.oblong(178, 3, 34, 9)])
		d.at(0, 0, 0, 90 * s).rail(76, 160, 25.4).home()
		d.z("steel_bright").cx(14, 222, 2.6, 18, 20 * s, 0.4).still()
	d.z("paint_orange").at(0, 0, 0, 90).knurl("x", 0, 0, 12, 20, 24, 30, 1.2, 0.8).home()
	d.slot("rail_lattice_1", 118, 0, 31, 90).slot("rail_lattice_2", 118, 0, -31, -90)
	_covers(d, 50, 186, 26.6)

# Fat ribbed wooden slide on twin action bars.
static func hg_pump_slide_forend(d: Draw) -> void:
	_ring(d, "metal", 0, 12, 24.6)
	d.z("metal").tube(4, 244, 18.4, 16.6)
	_ring(d, "metal", 238, 248, 21)
	d.z("steel_bright").box2(6, 230, -4, 4, 18.6, 20.4, 0.4)
	d.move("pump", "slide", Vector3(-1, 0, 0), 56, Vector3.ZERO, RACK)
	d.z("wood")
	B.tube(d, [74, 21, 78, 25, 86, 27.4, 206, 27.4, 214, 25, 218, 21], 19, 44)
	for i in 13:
		B.tube(d, [90 + i * 9, 26.8, 91.4 + i * 9, 29, 94.6 + i * 9, 29, 96 + i * 9, 26.8], 24, 44)
	d.z("steel_dark").tube(70, 75, 23, 19).tube(217, 222, 23, 19).still()
	_covers(d, 114, 180, 28.6)

# Two halves held by a big latch, with a dovetailed collar behind.
static func hg_tool_less_swap_guard(d: Draw) -> void:
	_ring(d, "metal", 0, 10, 26)
	for i in 6:
		d.z("metal").at(0, 0, 0, i * 60.0).box(8, 20, 21, 26.4, -6, 6, 0.8).home()
	var w := []
	for i in 5:
		for a in [35, 145, 215, 325]:
			w.append(d.win(76 + i * 28, a, 17, 10, 3))
	d.z("polymer").shell(Draw.gon(0, 0, 27, 8, 22.5, 6), 16, 214, 3, w)
	d.z("steel_dark").box2(20, 212, -0.6, 0.6, 24, 25.4, 0)
	d.move("latch", "rotate", Vector3(0, 0, 1), 64, Vector3(24, -26, 0), TURN)
	d.z("paint_orange").solid([20, -23, 2, 30, -23, 3, 66, -27, 4, 70, -33, 3, 30, -33, 4, 20, -31, 3], -10, 10, 1.6)
	d.z("steel_bright").cz(24, -27, -12, 12, 3, 0.6).still()
	d.z("paint_green").side2([34, 6, 0, 46, 0, 0, 34, -6, 0], 24.6, 25.8, 0.1)
	_ring(d, "metal", 206, 218, 26)
	_covers(d, 84, 160, 25.4)

# Closed shell with rubber lips and a skirt that throws water clear.
static func hg_storm_skirt(d: Draw) -> void:
	d.z("polymer").shell([-20, -22, 6, 20, -22, 6, 25, 4, 10, 15, 24, 9, -15, 24, 9, -25, 4, 10], 8, 218, 3)
	for s in [1.0, -1.0]:
		d.z("rubber").at(0, -8, 23.4 * s, -24 * s).box(12, 214, -20, 2, -1.4, 1.4, 1).home()
		for i in 4:
			d.z("nickel").box2(36 + i * 48, 48 + i * 48, 6, 14, 22, 25.6, 1)
	d.z("rubber")
	for x in [0.0, 214.0]:
		B.tube(d, [x, 22, x + 2, 27, x + 8, 28.4, x + 11, 26], 15, 40)
	for i in 5:
		d.z("hole").at(0, 0, 0, 180).plan(Draw.oblong(36 + i * 38, 0, 14, 4), 21.9, 22.1, 0).home()
	d.z("rubber").box(20, 206, 23, 26.4, -5, 5, 1.4)
	_covers(d, 72, 154, 25.6)

# Plain tube that ends in a stack of heavy discs under the muzzle.
static func hg_counterweight_guard(d: Draw) -> void:
	_ring(d, "metal", 0, 10, 26)
	var w := []
	for i in 4:
		for a in [0, 180, 90]:
			w.append(d.win(38 + i * 28, a, 18, 8))
	d.z("metal").shell(d.circ(0, 0, 24, 40), 6, 226, 3, w)
	d.z("steel_bright").cx(130, 232, 6, -34, 0, 0.6)
	for i in 4:
		d.z("brass" if i % 2 else "metal").cx(146 + i * 19, 163 + i * 19, 14, -34, 0, 1.6)
	d.z("metal").sec([-10, -46, 5, 10, -46, 5, 14, -14, 3, -14, -14, 3], 134, 142, 1).sec([-10, -46, 5, 10, -46, 5, 14, -14, 3, -14, -14, 3], 224, 232, 1)
	d.z("steel_dark").knurl("x", -34, 0, 232, 240, 8, 16, 0.9, 0.8)
	_covers(d, 48, 124, 25)
