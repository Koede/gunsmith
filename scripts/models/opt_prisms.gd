extends RefCounted
## Prism sights and magnifiers. See opt_common.gd.

const O := preload("res://scripts/models/opt_common.gd")
const SWING := [[0.0, 0.0], [0.35, 1.0], [0.7, 1.0], [1.0, 0.0]]

static func _s(d: Draw, h: float, eye: Array, front: Array, ret_x := -20.0, r := 9.0) -> void:
	O.sockets(d, [ret_x, h, r / 10.0], [front[0], h, front[1]], [eye[0], h, eye[1]])

static func _m(d: Draw, h: float, eye: Array, front: Array, side := 0.0) -> void:
	d.slot("opt_acc_1", front[0], h, side, 0, 0, 0, Vector3.ONE * (float(front[1]) / 20.0))
	d.slot("opt_acc_2", eye[0], h, side, 0, 180, 0, Vector3.ONE * (float(eye[1]) / 20.0))

# ---------------------------------------------------------------- prisms

# Low squashed bar with a sliver-thin etched window line round it.
static func opt_etched_glass_low(d: Draw) -> void:
	var h := 27.0
	O.base(d, -26, 26, 6, "alu", "bolt", 1)
	d.z("alu").solid([-34, 5, 3, 34, 5, 3, 34, 38, 4, 14, 42, 4, -14, 42, 4, -34, 38, 4], -17, 17, 3)
	O.tube(d, "alu", h, [-46, 15, -30, 15, 30, 15, 44, 15], 2)
	d.z("mark_white").side2([-28, 14, 0, 28, 14, 0, 28, 14.8, 0, -28, 14.8, 0], 16.6, 17.2, 0).side2([-28, 33, 0, 28, 33, 0, 28, 33.8, 0, -28, 33.8, 0], 16.6, 17.2, 0)
	d.solid(Draw.oblong(0, 24, 16, 0.8), 17, 17.2, 0).solid(Draw.oblong(0, 24, 16, 0.8, 90), 17, 17.2, 0)
	_s(d, h, [-46, 15], [44, 15])

# Brick: blunt cast block with a masonry pattern cut in the flanks.
static func opt_prism_brick_mid(d: Draw) -> void:
	var h := 33.0
	O.base(d, -36, 36, 9, "metal", "lever", 1)
	d.z("copper").solid([-44, 8, 1, 40, 8, 1, 40, 54, 1, -44, 54, 1], -21, 21, 1.6)
	d.z("steel_dark")
	for r in 4:
		d.side2([-42, 17.5 + r * 9.2, 0, 38, 17.5 + r * 9.2, 0, 38, 18.5 + r * 9.2, 0, -42, 18.5 + r * 9.2, 0], 20.5, 21.2, 0)
	for r in 5:
		for c in 4:
			var x := -34.0 + c * 21 + (10 if r % 2 else 0)
			if x < 37:
				d.side2([x, 9 + r * 9.2, 0, x + 1, 9 + r * 9.2, 0, x + 1, 17.8 + r * 9.2, 0, x, 17.8 + r * 9.2, 0], 20.5, 21.2, 0)
	O.tube(d, "metal", h, [-62, 17, -44, 18, 40, 18, 54, 18], 2.4)
	O.dial(d, 4, h, 21, "up", 8, 6, "low")
	_s(d, h, [-62, 17], [54, 18])

# Near-one: thin ring-shaped sight you could look straight past.
static func opt_slim_near_one(d: Draw) -> void:
	var h := 33.0
	O.base(d, -14, 14, 6, "alu", "thumb", 1)
	d.z("alu").solid([-9, 5, 2, 9, 5, 2, 6, h - 14, 4, -6, h - 14, 4], -6, 6, 1)
	d.turn([-14, 13.4, -14, 17, 0, 18.4, 14, 17, 14, 13.4, 0, 14.6, -14, 13.4], h, 0, 36)
	d.z("glass").cx(-9, -8, 13.6, h, 0, 0).cx(8, 9, 13.6, h, 0, 0)
	O.dot(d, 0, h, 0.7); O.ring_mark(d, 0, h, 4, 0.4)
	O.dial(d, 0, h, 18, "up", 4.4, 4, "low")
	_s(d, h, [-14, 15], [14, 15], 0, 12)

# Drop ladder: rungs climbing the front housing like a little staircase.
static func opt_drop_ladder_prism(d: Draw) -> void:
	var h := 34.0
	O.base(d, -34, 34, 8, "alu", "bolt", 2)
	d.z("alu").solid([-34, 7, 2, 38, 7, 2, 38, 28, 1, 32, 28, 1, 32, 36, 1, 24, 36, 1, 24, 44, 1, 16, 44, 1, 16, 52, 2, -34, 52, 4], -18, 18, 2)
	O.tube(d, "alu", h, [-64, 17, -48, 17, -36, 14, 40, 15, 44, 17, 60, 17], 2.2)
	d.z("mark_white")
	for i in 6:
		var w := 14.0 - i * 2.0
		d.side2([-10 - w * 0.5, 46 - i * 6.4, 0, -10 + w * 0.5, 46 - i * 6.4, 0, -10 + w * 0.5, 47 - i * 6.4, 0, -10 - w * 0.5, 47 - i * 6.4, 0], 17.8, 18.2, 0)
	d.side2([-10.4, 13, 0, -9.6, 13, 0, -9.6, 49, 0, -10.4, 49, 0], 17.8, 18.2, 0)
	_s(d, h, [-64, 17], [60, 17])

# Dusk prism: midnight body with a violet light bar and faceted jewel front.
static func opt_dusk_prism(d: Draw) -> void:
	var h := 33.0
	O.base(d, -30, 30, 7, "metal", "bolt", 1)
	d.z("metal").sec([-13, 6, 2, 13, 6, 2, 20, 18, 3, 20, 44, 3, 11, 54, 3, -11, 54, 3, -20, 44, 3, -20, 18, 3], -36, 32, 3)
	d.z("glow_violet").side2(Draw.oblong(-2, 24, 46, 2.4), 19.6, 20.6, 0.3)
	d.box(-24, 18, 53.4, 54.6, -1.2, 1.2, 0.2)
	O.tube(d, "metal", h, [-60, 18, -50, 16, -34, 16, 32, 18, 36, 20, 56, 20], 2.4)
	d.z("glow_violet").tube(48, 50, 20.5, 19, h)
	_s(d, h, [-60, 18], [56, 20])

# Tank prism: rolled armour, periscope step and a row of rivets.
static func opt_tank_prism_high(d: Draw) -> void:
	var h := 40.0
	O.base(d, -46, 46, 10, "metal", "lever", 2)
	d.z("paint_green").solid([-52, 9, 3, 48, 9, 3, 54, 24, 3, 54, 58, 5, 20, 66, 4, -20, 66, 4, -52, 54, 5], -23, 23, 3.4)
	for x in [-44, -26, -8, 10, 28, 46]:
		d.z("steel_dark").screw2(x, 14, 22.8, 2.2, "plain", 1.2).screw2(x, 53, 22.8, 2.2, "plain", 1.2)
	d.z("paint_green").box2(-30, 32, 20, 46, 22, 27, 1.6)
	d.z("mark_white").text("7", 0, 25, 27, 1, 16).text("7", 0, 25, 27, -1, 16)
	O.tube(d, "metal", h, [-78, 19, -54, 20, 54, 21, 72, 21], 3)
	d.z("rubber").tube(-82, -70, 21, 17, h, 0, 1.6)
	_s(d, h, [-80, 19], [72, 21])

# Carbine prism: short cube on a slim neck, open handle on top.
static func opt_carbine_prism(d: Draw) -> void:
	var h := 29.0
	O.base(d, -17, 17, 6, "alu", "bolt", 1)
	d.z("alu").box(-20, 20, 14, 43, -14, 14, 3).box(-13, 13, 5, 16, -7, 7, 1.4)
	O.tube(d, "alu", h, [-34, 13.4, -20, 13.4, 20, 13.4, 30, 13.4], 1.8)
	d.solid([-16, 42, 0, 16, 42, 0, 12, 51, 3, -12, 51, 3], -2.4, 2.4, 0.6, [[-10, 43.6, 1, 10, 43.6, 1, 8, 48.4, 1.6, -8, 48.4, 1.6]])
	d.z("paint_orange").side2(Draw.oblong(0, 29, 22, 5), 13.6, 14.6, 0.4)
	_s(d, h, [-34, 13.4], [30, 13.4], -4, 8)

# Triple reticle: three-position barrel selector with etched mark plates.
static func opt_triple_reticle_prism(d: Draw) -> void:
	var h := 34.0
	O.base(d, -34, 34, 8, "alu", "bolt", 2)
	d.z("alu").solid([-38, 7, 3, 36, 7, 3, 36, 46, 5, -38, 46, 5], -17, 17, 3)
	O.tube(d, "alu", h - 4, [-62, 17, -46, 17, -38, 15, 36, 15, 42, 17, 56, 17], 2.2)
	d.move("selector", "rotate", Vector3(1, 0, 0), 120, Vector3(0, 50, 0), SWING)
	d.z("steel_dark").cx(-22, 20, 9, 50, 0, 1.4)
	for i in 3:
		d.at(0, 50, 0, 90 - i * 120.0).z(["glow_red", "glow_green", "glow_amber"][i]).box(-10, 8, 8.8, 9.6, -1, 1, 0.1).box(-2, 0, 8.8, 9.6, -5, 5, 0.1).home()
	d.z("nickel").knurl("x", 50, 0, 18, 27, 9.6, 20, 0.8, 0.8).still()
	_s(d, h - 4, [-62, 17], [56, 17])

# Fisheye: a big bubble lens on a small round body.
static func opt_fisheye_prism(d: Draw) -> void:
	var h := 34.0
	O.base(d, -28, 28, 7, "alu", "bolt", 1)
	d.z("alu").loft([[-36, h, 0, 14, 14, 2], [-20, h - 1, 0, 18, 17, 2.6], [10, h, 0, 20, 20, 2.4], [28, h, 0, 24, 24, 2]], 2, 5)
	d.box(-20, 20, 6, h - 14, -8, 8, 2)
	d.z("nickel").tube(24, 33, 26, 22, h, 0, 1)
	d.z("hole").cx(28, 29, 22, h, 0, 0)
	d.z("lens_coat").turn([30, 22, 38, 19, 44, 13, 47, 6, 48, 0], h, 0, 30)
	O.tube(d, "alu", h, [-54, 17, -44, 16, -34, 13, -24, 13], 2)
	O.dial(d, -8, h, 18, "up", 6, 4, "low")
	_s(d, h, [-54, 17], [34, 25])

# Loose eye: broad oval eye end in soft rubber on a sloping body.
static func opt_loose_eye_prism(d: Draw) -> void:
	var h := 33.0
	O.base(d, -28, 30, 7, "polymer", "bolt", 1)
	d.z("polymer").loft([[-46, h, 0, 20, 27, 2.6], [-28, h, 0, 18, 22, 2.8], [0, h - 1, 0, 17, 17, 3], [30, h - 1, 0, 16, 15, 3]], 2.4, 5)
	d.box(-18, 22, 6, h - 12, -9, 9, 2)
	d.z("rubber").loft([[-58, h, 0, 22, 30, 2.4], [-50, h, 0, 20, 27, 2.6], [-44, h, 0, 20.6, 27.6, 2.6]], 3, 4)
	d.z("hole").sec(Draw.oblong(0, h, 50, 34), -61.4, -61, 0)
	d.z("lens_coat").sec(Draw.oblong(0, h, 48, 32), -61.8, -61.2, 0)
	O.tube(d, "polymer", h, [20, 14, 34, 16, 50, 16], 2)
	_s(d, h, [-61, 22], [50, 16])

# ---------------------------------------------------------------- magnifiers

# Swing arm: tube on a long hinged arm that drops to the right.
static func opt_swing_arm_magnifier(d: Draw) -> void:
	var h := 34.0
	O.base(d, -20, 20, 8, "alu", "lever", 1)
	d.z("steel_dark").cx(-20, 20, 4.6, 6, 17, 0.6)
	d.move("arm", "rotate", Vector3(1, 0, 0), 86, Vector3(0, 6, 17), SWING)
	d.z("alu").sec([-6, 10, 1, 15, 3, 3, 21, 6, 3, 19, 11, 2, 12, 13, 2, 10, 24, 4, -6, 24, 4], -16, 16, 1.4)
	O.tube(d, "alu", h, [-48, 18, -30, 18, -24, 16, 24, 16, 30, 17.4, 48, 17.4], 2.2)
	O.zoom(d, -44, 12, h, 18.6)
	d.still()
	_m(d, h, [-48, 18], [48, 17.4])
	d.z("paint_orange").tube(38, 42, 18, 16, h)
	d.text("3X", 6, h - 4, 16, 1, 8).text("3X", 6, h - 4, 16, -1, 8)

# Locked behind: one welded chunk, no levers, warning stripe and tamper seal.
static func opt_locked_behind_magnifier(d: Draw) -> void:
	var h := 33.0
	O.base(d, -26, 26, 8, "metal", "none", 0)
	d.z("metal").solid([-28, 7, 2, 28, 7, 2, 24, 50, 7, -24, 50, 7], -18, 18, 4)
	O.tube(d, "metal", h, [-46, 17, -24, 17, 24, 17, 42, 17], 2.4)
	for x in [-18, 18]:
		d.z("copper").screw2(x, 13, 18, 4, "plain", 1.6)
	d.z("paint_red").side2(d.circ(0, 26, 6, 20), 17.4, 19, 0.5)
	d.z("steel_dark").side2(Draw.oblong(0, 24.4, 6, 4.6), 18.8, 19.6, 0.3)
	_m(d, h, [-46, 17], [42, 17])

# Quick-detach low: slim tube with one huge sprung lever and a finger hook.
static func opt_quick_detach_low(d: Draw) -> void:
	var h := 28.0
	O.base(d, -20, 20, 7, "alu", "none", 0)
	O.tube(d, "alu", h, [-40, 15, -26, 15, -22, 13.4, 22, 13.4, 26, 15, 40, 15], 2)
	O.ring(d, -10, h, 13.4, 9, "alu"); O.ring(d, 10, h, 13.4, 9, "alu")
	d.move("lever", "rotate", Vector3(0, 1, 0), -70, Vector3(14, 0, 16), SWING)
	d.z("paint_orange").solid([-24, -1, 3, -12, 5, 4, 16, 6, 3, 18, -2, 3, -10, -4, 4, -20, -8, 3], 13.4, 17, 0.9)
	d.z("steel_dark").cy(14, 15, -4, 8, 3, 0.4).still()
	_m(d, h, [-40, 15], [40, 15])

# Short body: a hockey-puck stack hardly longer than it is wide.
static func opt_short_body_mid(d: Draw) -> void:
	var h := 32.0
	O.base(d, -13, 13, 7, "alu", "thumb", 1)
	d.z("alu").box(-12, 12, 6, 18, -8, 8, 1.6)
	O.tube(d, "alu", h, [-22, 19, 22, 19], 2.4, 4)
	d.z("steel_dark").knurl("x", h, 0, -9, 9, 20.4, 36, 1, 1.4)
	d.z("paint_yellow").tube(12, 14, 19.5, 18, h)
	_m(d, h, [-22, 19], [22, 19])

# Reach magnifier: stretched tube with a tapered snout and two-stage extension.
static func opt_reach_magnifier_high(d: Draw) -> void:
	var h := 35.0
	O.base(d, -26, 26, 8, "metal", "lever", 1)
	O.tube(d, "metal", h, [-72, 18, -44, 18, -36, 15, 30, 15, 31, 17.4, 58, 17.4, 59, 20, 84, 20], 2.4)
	O.ring(d, -16, h, 15, 13, "metal", "slab"); O.ring(d, 16, h, 15, 13, "metal", "slab")
	d.z("nickel").knurl("x", h, 0, 30, 36, 18.6, 34, 0.7, 0.7).knurl("x", h, 0, 58, 64, 21.2, 38, 0.7, 0.7)
	d.z("mark_white").text("6X", -56, h - 3, 18, 1, 6)
	_m(d, h, [-72, 18], [84, 20])

# Wide view: flat rectangular magnifier like a welding visor.
static func opt_wide_view_mid(d: Draw) -> void:
	var h := 33.0
	O.base(d, -22, 22, 7, "alu", "bolt", 1)
	d.z("alu").box(-16, 16, 6, h - 12, -9, 9, 1.6)
	var o := [-28, h - 16, 5, 28, h - 16, 5, 28, h + 16, 5, -28, h + 16, 5]
	var i := [-24.6, h - 12.6, 3.4, 24.6, h - 12.6, 3.4, 24.6, h + 12.6, 3.4, -24.6, h + 12.6, 3.4]
	d.sec(o, -30, 30, 2.4, [i])
	d.z("glass").sec(i, -24, -23, 0).sec(i, 23, 24, 0).sec(i, -1, 1, 0)
	d.z("rubber").sec([-30, h - 18, 6, 30, h - 18, 6, 30, h + 18, 6, -30, h + 18, 6], -36, -28, 1.4, [i])
	_m(d, h, [-36, 20], [30, 20])

# Pivot: round turntable under the tube with a stop peg and detent holes.
static func opt_pivot_magnifier(d: Draw) -> void:
	var h := 36.0
	O.base(d, -20, 20, 7, "alu", "bolt", 1)
	d.z("nickel").cy(0, 0, 6.6, 10, 18, 0.8)
	for i in 8:
		d.z("hole").cy(cos(i * TAU / 8) * 14.6, sin(i * TAU / 8) * 14.6, 9.8, 10.2, 1.4, 0)
	d.move("pivot", "rotate", Vector3(0, 1, 0), 90, Vector3.ZERO, SWING)
	d.z("alu").cy(0, 0, 10, 14, 15, 1).box(-10, 10, 13, h - 14, -7, 7, 1.4)
	O.tube(d, "alu", h, [-44, 17, -28, 17, -22, 15.4, 22, 15.4, 28, 17, 44, 17], 2.2)
	d.z("paint_yellow").cy(12, 10, 13, 20, 2.2, 0.5).still()
	_m(d, h, [-44, 17], [44, 17])

# Night magnifier: matt black with green tritium collar and folded blackout shutters.
static func opt_night_magnifier(d: Draw) -> void:
	var h := 34.0
	O.base(d, -22, 22, 7, "metal", "bolt", 1)
	d.z("polymer").sec(Draw.gon(0, h, 19, 8, 22.5, 2), -26, 26, 2)
	d.box(-16, 16, 6, h - 15, -8, 8, 1.6)
	O.tube(d, "metal", h, [-46, 17, -26, 17, 26, 17, 40, 17], 2.2)
	d.z("glow_green").tube(27, 29.4, 17.6, 16.4, h).tube(-30, -27.6, 17.6, 16.4, h)
	for s in [1.0, -1.0]:
		d.z("polymer").at(38, h, 17.6 * s, 0, -24 * s).box(-1, 18, -13, 13, -1, 1, 0.5).home()
		d.z("steel_dark").cy(38, 17.6 * s, h - 14, h + 14, 1.8, 0.4)
	_m(d, h, [-46, 17], [40, 17])

# Auto flip: exposed coil spring hinge with a recoil catch.
static func opt_auto_flip_magnifier(d: Draw) -> void:
	var h := 35.0
	O.base(d, -24, 24, 8, "metal", "lever", 1)
	d.z("steel_dark").cx(-24, 24, 2.4, 9, 17, 0.4)
	d.z("steel_bright").coil(-20, -4, 4.6, 1.2, 6, 9, 17).coil(4, 20, 4.6, 1.2, 6, 9, 17)
	d.move("flip", "rotate", Vector3(1, 0, 0), 95, Vector3(0, 9, 17), [[0.0, 0.0], [0.1, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("metal").sec([-4, 12, 1, 13, 6, 2, 20, 6, 2, 20, 13, 2, 14, 16, 2, 12, 26, 4, -10, 26, 4], -4, 4, 1)
	O.tube(d, "metal", h, [-46, 17, -30, 17, -24, 15.4, 24, 15.4, 30, 18, 46, 18], 2.2)
	d.still()
	d.z("paint_red").solid([-30, 5, 1, -22, 5, 1, -22, 16, 2, -27, 19, 2, -26, 12, 1], -5, 5, 0.8)
	_m(d, h, [-46, 17], [46, 18])
	for i in 5:
		d.z("rubber").tube(-20 + i * 8, -16 + i * 8, 16.8, 14, h, 0, 1)

# Dial magnifier: a big photographic zoom ring with numbers and a focus scale window.
static func opt_dial_magnifier(d: Draw) -> void:
	var h := 36.0
	O.base(d, -22, 22, 8, "alu", "bolt", 2)
	d.z("alu").box(-14, 14, 7, h - 14, -8, 8, 1.6)
	O.tube(d, "alu", h, [-52, 18, -34, 18, -30, 16, 30, 16, 34, 19, 52, 19], 2.2)
	d.move("zoom", "rotate", Vector3(1, 0, 0), 140, Vector3(0, h, 0), SWING)
	d.z("rubber").knurl("x", h, 0, -18, 0, 20.6, 26, 1.4, 1).z("alu").cx(0, 16, 19.6, h, 0, 0.8)
	d.text("2", 8, h - 3, 19.4, 1, 6).text("4", 8, h - 3, 19.4, -1, 6)
	d.z("paint_yellow").tube(16, 18, 20.2, 16, h).still()
	d.z("mark_white").box(19, 26, h + 15.6, h + 16.4, -0.6, 0.6, 0)
	_m(d, h, [-52, 18], [52, 19])
