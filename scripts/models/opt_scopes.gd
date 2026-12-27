extends RefCounted
## Tube scopes: fixed, field variable, long range and close variable. See opt_common.gd.
## Profiles run from the eyepiece (-X) to the front glass. Every scope has its own body, mount and controls.

const O := preload("res://scripts/models/opt_common.gd")

static func _s(d: Draw, h: float, eye: Array, front: Array, piggy: Array, ret_x := -60.0, ret_r := 9.0) -> void:
	O.sockets(d, [ret_x, h, ret_r / 10.0], [front[0], h, front[1]], [eye[0], h, eye[1]], piggy)

# ---------------------------------------------------------------- fixed power

# Slim walnut-banded hunter's tube with low rings.
static func opt_pinewood_light_scope(d: Draw) -> void:
	var h := 30.0
	O.base(d, -44, -30, 6, "metal"); O.base(d, 24, 38, 6, "metal")
	O.tube(d, "metal", h, [-112, 17, -84, 17, -72, 12.4, 104, 12.4, 108, 13.6, 116, 13.6], 1.8)
	O.ring(d, -37, h, 12.4, 10, "metal", "cap"); O.ring(d, 31, h, 12.4, 10, "metal", "cap")
	d.z("wood").turn([-26, 12, -24, 14.4, -4, 14.8, 16, 14.4, 18, 12], h, 0, 28)
	O.dial(d, -4, h, 14.4, "up", 5.6, 6, "cap", "metal"); O.dial(d, -4, h, 14.4, "right", 5.6, 6, "cap", "metal")
	d.z("brass").tube(-86, -83, 17.4, 16, h).tube(100, 103, 13, 12, h)
	_s(d, h, [-112, 17], [116, 13.6], [54, h + 12.4])

# Beefy square-shouldered tube inside bolted armour half-shells.
static func opt_brickhouse_tube(d: Draw) -> void:
	var h := 38.0
	O.base(d, -60, 60, 9, "metal", "bolt", 3)
	O.tube(d, "metal", h, [-104, 22, -70, 22, -66, 18, 62, 18, 68, 23, 104, 23], 3)
	d.z("metal").sec([-21, 8, 2, 21, 8, 2, 23, 30, 3, 23, 48, 6, 14, 60, 4, -14, 60, 4, -23, 48, 6, -23, 30, 3], -58, -30, 2).sec([-21, 8, 2, 21, 8, 2, 23, 30, 3, 23, 48, 6, 14, 60, 4, -14, 60, 4, -23, 48, 6, -23, 30, 3], 30, 58, 2)
	d.box(-32, 32, 8, 20, -10, 10, 1)
	for x in [-52, -36, 36, 52]:
		d.screw2(x, 36, 23, 2.8).screw2(x, 16, 21.4, 2.2)
	O.dial(d, 0, h, 18, "up", 9, 8, "low"); O.dial(d, 0, h, 18, "right", 9, 8, "low")
	d.z("rubber").tube(-106, -98, 23.6, 20, h, 0, 1).tube(98, 106, 24.6, 21, h, 0, 1)
	_s(d, h, [-104, 22], [104, 23], [-16, h + 18])

# Forward scout: sits far ahead of the eye on a long bridge, stubby pistol-scope body.
static func opt_forward_scout(d: Draw) -> void:
	var h := 31.0
	O.base(d, 0, 70, 7, "alu", "lever", 1)
	d.z("alu").solid([-30, 2, 2, 66, 2, 2, 66, 8, 2, 0, 10, 2, -30, 6, 2], -6, 6, 1, [Draw.oblong(-14, 4, 14, 2)])
	O.tube(d, "alu", h, [-46, 15, -20, 15, -10, 12.7, 72, 12.7, 88, 17, 118, 17], 1.8)
	O.ring(d, 10, h, 12.7, 12, "alu", "slab"); O.ring(d, 58, h, 12.7, 12, "alu", "slab")
	O.dial(d, 34, h, 12.7, "up", 7, 7, "cap"); O.dial(d, 34, h, 12.7, "left", 7, 7, "cap")
	d.z("paint_orange").tube(-22, -18, 15.6, 13, h)
	_s(d, h, [-46, 15], [118, 17], [-2, h + 12.7], 0)

# Needle: very long, very thin, big sharp cone at the front and external micrometer mounts.
static func opt_needle_scope(d: Draw) -> void:
	var h := 34.0
	O.base(d, -70, -52, 6, "metal"); O.base(d, 60, 78, 6, "metal")
	O.tube(d, "metal", h, [-150, 13, -128, 13, -122, 9.6, 96, 9.6, 146, 18, 160, 18], 1.4)
	for x in [-61, 69]:
		d.z("metal").sec([-14, 5, 2, 14, 5, 2, 14, h + 6, 5, 8, h + 13, 3, -8, h + 13, 3, -14, h + 6, 5], x - 5, x + 5, 1, [d.circ(0, h, 11, 20)])
		O.dial(d, x, h, 13, "up", 4.4, 13, "marked", "steel_bright"); O.dial(d, x, h, 13.6, "right", 4.4, 13, "marked", "steel_bright")
	d.z("steel_bright").coil(84, 96, 11, 1.2, 5, h).tube(80, 84, 12.4, 9.6, h)
	d.z("brass").tube(-126, -122, 13.4, 9.6, h)
	_s(d, h, [-150, 13], [160, 18], [10, h + 9.6], -70, 7)

# Ranging scope: a bridge finder with a second little lens on top and a wide range wheel.
static func opt_ranging_fixed_scope(d: Draw) -> void:
	var h := 36.0
	O.base(d, -46, 46, 8, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-116, 20, -84, 20, -74, 15, 48, 15, 66, 22, 108, 22], 2.4)
	O.ring(d, -38, h, 15, 12, "metal"); O.ring(d, 36, h, 15, 12, "metal")
	d.z("metal").solid([-18, h + 6, 2, 22, h + 6, 2, 22, h + 30, 5, -6, h + 30, 5, -18, h + 18, 4], -11, 11, 2)
	O.lens(d, 22.4, h + 20, 7, 1); d.z("steel_dark").tube(21, 25, 8.6, 7, h + 20)
	d.z("steel_dark").knurl("z", 2, h, 14, 27, 17, 44, 0.9, 1)
	d.z("mark_white")
	for i in 12:
		d.solid(Draw.oblong(2 + cos(i * TAU / 12) * 12, h + sin(i * TAU / 12) * 12, 4, 0.7, i * 30.0), 26.8, 27.2, 0)
	_s(d, h, [-116, 20], [108, 22], [-56, h + 15])

# Speed scope: short fat drum-like barrel with a flared trumpet eyepiece.
static func opt_speed_scope(d: Draw) -> void:
	var h := 35.0
	O.base(d, -26, 26, 7, "alu", "lever", 1)
	O.tube(d, "alu", h, [-82, 24, -76, 24, -44, 16, -30, 15, 24, 15, 30, 19, 58, 19], 2)
	d.z("alu").solid([-24, 6, 2, 24, 6, 2, 16, 24, 6, -16, 24, 6], -10, 10, 1.6, [d.circ(0, 13, 4)])
	d.z("paint_yellow").solid([-60, h + 20, 1, 40, h + 17.4, 1, 48, h + 20, 1, 40, h + 21, 1, -40, h + 22, 1], -1.4, 1.4, 0.4)
	O.dial(d, 4, h, 15, "right", 6, 5, "low")
	_s(d, h, [-82, 24], [58, 19], [10, h + 17.4], -36, 10)

# Handgun scope: long relief, tiny eyepiece, saddle clamped straight on with three wide straps.
static func opt_handgun_long_relief_scope(d: Draw) -> void:
	var h := 27.0
	O.base(d, -40, 40, 8, "nickel", "bolt", 3)
	O.tube(d, "nickel", h, [-74, 14, -56, 14, -50, 12.7, 66, 12.7, 76, 15.6, 104, 15.6], 1.8)
	for x in [-32, 0, 32]:
		d.z("nickel").box(x - 7, x + 7, 6, h, -13, 13, 1.6).tube(x - 7, x + 7, 15.6, 12.6, h, 0, 0.8)
		d.screw2(x - 3.6, 14, 13, 1.6).screw2(x + 3.6, 14, 13, 1.6)
	O.dial(d, 16, h, 12.7, "up", 6, 6, "cap", "nickel"); O.dial(d, 16, h, 12.7, "right", 6, 6, "cap", "nickel")
	_s(d, h, [-74, 14], [104, 15.6], [-16, h + 12.7], -30)

# Antique: polished brass draw-tube telescope with leather wrap and wing-screw clamps.
static func opt_brass_antique_tube(d: Draw) -> void:
	var h := 31.0
	O.base(d, -48, -34, 6, "brass", "none"); O.base(d, 44, 58, 6, "brass", "none")
	O.tube(d, "brass", h, [-138, 13, -134, 15, -128, 13, -124, 9.6, -84, 9.6, -83, 11.6, -30, 11.6, -29, 13.4, 104, 13.4, 106, 15.6, 114, 15.6, 118, 14], 1.8, 4)
	d.z("leather").tube(-24, 30, 14.6, 13.2, h, 0, 0.6)
	d.z("fabric").coil(-20, 26, 14.8, 0.5, 9, h)
	for x in [-41, 51]:
		d.z("brass").tube(x - 5, x + 5, 16.4, 12, h, 0, 0.8).box(x - 5, x + 5, 5, h - 11, -4, 4, 1)
		d.solid([x - 9, h + 26, 3, x - 2, h + 20, 1, x - 1.6, h + 15, 0, x + 1.6, h + 15, 0, x + 2, h + 20, 1, x + 9, h + 26, 3, x + 3, h + 18, 1, x - 3, h + 18, 1], -1.4, 1.4, 0.4)
	_s(d, h, [-138, 12], [118, 14], [78, h + 13.4], -60, 7)

# Bullseye: heavy leaded barrel with a deep stepped sun-tunnel at the front.
static func opt_lead_glass_bullseye(d: Draw) -> void:
	var h := 39.0
	O.base(d, -44, 44, 8, "steel_dark", "bolt", 2)
	O.tube(d, "metal", h, [-108, 19, -80, 19, -74, 15, 30, 15, 40, 20, 62, 20, 63, 23, 92, 23, 93, 26, 128, 26], 2.4, 30)
	O.ring(d, -32, h, 15, 14, "steel_dark", "slab"); O.ring(d, 18, h, 15, 14, "steel_dark", "slab")
	O.dial(d, -8, h, 15, "up", 8, 13, "marked"); O.dial(d, -8, h, 15, "right", 8, 13, "marked")
	for i in 3:
		d.z(["paint_red", "mark_white", "paint_blue"][i]).tube(98 + i * 5, 101 + i * 5, 26.5, 25, h)
	_s(d, h, [-108, 19], [128, 26], [-52, h + 15])

# Rimfire tiny: pencil tube with a plain tip-off clamp and coin-slot screws.
static func opt_rimfire_tiny_scope(d: Draw) -> void:
	var h := 24.0
	O.tube(d, "metal", h, [-86, 11, -70, 11, -64, 9, 84, 9, 86, 10, 92, 10], 1.4)
	for x in [-28, 26]:
		d.z("metal").sec([-11, -3, 1, 11, -3, 1, 11, 4, 2, 4, 10, 2, 4, 14, 1, -4, 14, 1, -4, 10, 2, -11, 4, 2], x - 5, x + 5, 0.8).tube(x - 5, x + 5, 11.4, 9, h, 0, 0.5)
		d.screw2(x, 1, 11, 3, "slot", 1.2, "steel_bright")
	O.dial(d, 0, h, 9, "up", 4, 3, "low", "metal"); O.dial(d, 0, h, 9, "right", 4, 3, "low", "metal")
	_s(d, h, [-86, 11], [92, 10], [48, h + 9], -44, 6)
	d.z("paint_red").tube(80, 84, 9.8, 8, h).tube(-68, -65, 10.4, 8, h)

# Dovetail hunter: scope and mount forged as one swan-neck piece.
static func opt_dovetail_fixed_hunter(d: Draw) -> void:
	var h := 33.0
	d.z("metal").solid([-50, -3, 1, 50, -3, 1, 52, 4, 3, 26, 9, 10, 22, 20, 6, 40, 28, 3, -40, 28, 3, -22, 20, 6, -26, 9, 10, -52, 4, 3], -8, 8, 2.4)
	d.box2(-50, 50, -3.4, 2, 6, 11, 0.8)
	O.tube(d, "metal", h, [-114, 18, -86, 18, -76, 13.4, 58, 13.4, 74, 20, 112, 20], 2)
	d.z("copper").box2(-30, 30, 3.4, 5, 7, 8, 0.2)
	O.dial(d, 0, h, 13.4, "up", 7, 6, "cap", "metal"); O.dial(d, 0, h, 13.4, "left", 7, 6, "cap", "metal")
	_s(d, h, [-114, 18], [112, 20], [36, h + 13.4])
	d.z("copper").tube(-92, -89, 18.4, 16, h).tube(96, 99, 20.4, 18, h)
	d.z("steel_dark").side2(Draw.oblong(0, 14.6, 26, 5), 7.4, 8.4, 0.2)

# Cam marked: a big three-colour cam drum on top with a pointer arm.
static func opt_cam_marked_scope(d: Draw) -> void:
	var h := 35.0
	O.base(d, -48, 44, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-110, 19, -82, 19, -72, 15, 46, 15, 60, 21, 100, 21], 2.2)
	O.ring(d, -40, h, 15, 11, "alu"); O.ring(d, 34, h, 15, 11, "alu")
	d.z("alu").cy(-2, 0, h + 8, h + 18, 12, 1)
	for i in 3:
		d.z(["paint_red", "paint_yellow", "paint_blue"][i]).turn_y([h + 18 + i * 4.4, 0, h + 18 + i * 4.4, 15 - i * 2, h + 22 + i * 4.4, 15 - i * 2, h + 22 + i * 4.4, 0], -2, 0, 30)
	d.z("steel_dark").knurl("y", -2, 0, h + 31, h + 37, 7.4, 20, 0.8, 0.8)
	d.z("steel_bright").wire([Vector3(18, h + 12, 0), Vector3(20, h + 24, 0), Vector3(14, h + 26, 0)], 1.2, 4)
	O.dial(d, -2, h, 15, "right", 7, 6, "cap")
	_s(d, h, [-110, 19], [100, 21], [-60, h + 15])

# ---------------------------------------------------------------- field variables

# Brush scope: camo green with bark-like bands and a wide low bell.
static func opt_woodsman_brush_scope(d: Draw) -> void:
	var h := 34.0
	O.base(d, -44, 44, 7, "metal", "bolt", 2)
	O.tube(d, "paint_green", h, [-110, 19, -82, 21, -78, 21, -68, 14, 60, 14, 70, 17, 98, 17], 2)
	O.ring(d, -36, h, 14, 11, "metal"); O.ring(d, 34, h, 14, 11, "metal")
	O.zoom(d, -84, 12, h, 21.8, 0)
	d.z("fabric").tube(-20, -12, 15.4, 13.8, h).tube(14, 24, 15.4, 13.8, h).tube(46, 58, 15.4, 13.8, h)
	O.dial(d, 2, h, 14, "up", 7, 6, "cap", "metal"); O.dial(d, 2, h, 14, "right", 7, 6, "cap", "metal")
	_s(d, h, [-110, 19], [98, 17], [-56, h + 14])

# Quick ring: huge ribbed zoom collar with two finger cups.
static func opt_quick_ring_hunter(d: Draw) -> void:
	var h := 36.0
	O.base(d, -34, 50, 7, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-118, 19, -96, 19, -92, 16, -40, 14, 62, 14, 82, 22, 116, 22], 2.2)
	O.ring(d, -28, h, 14, 11, "metal", "cap"); O.ring(d, 42, h, 14, 11, "metal", "cap")
	O.zoom(d, -90, 34, h, 22, 0)
	for s in [0, 180]:
		d.at(0, h, 0, s + 40).z("rubber").solid([-86, 20, 0, -60, 20, 0, -62, 33, 5, -73, 27, 6, -84, 33, 5], -5, 5, 1.6).home()
	O.dial(d, 6, h, 14, "up", 7.4, 7, "cap"); O.dial(d, 6, h, 14, "right", 7.4, 7, "cap")
	_s(d, h, [-118, 19], [116, 22], [24, h + 14])
	d.z("wood").turn([-22, 14, -20, 15.6, 34, 15.6, 36, 14], h, 0, 30)
	d.z("brass").tube(108, 112, 22.5, 20, h).tube(-114, -110, 19.5, 18, h)

# High glass: glossy black, gold trim ring and an engraved shield plate.
static func opt_high_glass_marshal(d: Draw) -> void:
	var h := 38.0
	O.base(d, -46, -26, 8, "metal", "lever", 1); O.base(d, 30, 50, 8, "metal", "lever", 1)
	O.tube(d, "metal", h, [-124, 21, -88, 21, -76, 15, 50, 15, 72, 26, 80, 27, 128, 27], 2.6)
	O.ring(d, -36, h, 15, 14, "metal"); O.ring(d, 40, h, 15, 14, "metal")
	d.z("brass").tube(122, 125, 27.5, 26, h).tube(-90, -87, 21.5, 19, h)
	O.zoom(d, -86, 12, h, 21, 6, 70)
	d.z("metal").cz(4, h, -18, 18, 11, 1.4).cy(4, 0, h, h + 18, 11, 1.4)
	d.z("brass").solid([4, h - 8, 2, 11, h - 1, 3, 10, h + 7, 1, 4, h + 5.6, 0, -2, h + 7, 1, -3, h - 1, 3], -18.8, -17.8, 0.3)
	O.dial(d, 4, h, 18, "up", 8, 8, "knurl"); O.dial(d, 4, h, 18, "right", 8, 8, "knurl")
	_s(d, h, [-124, 21], [128, 27], [-58, h + 15])

# Side focus: an oversize parallax wheel on the left, spoked like a valve handle.
static func opt_side_focus_scope(d: Draw) -> void:
	var h := 38.0
	O.base(d, -48, 48, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-120, 20, -90, 20, -80, 15, 54, 15, 74, 23, 122, 23], 2.2)
	O.ring(d, -40, h, 15, 12, "alu"); O.ring(d, 38, h, 15, 12, "alu")
	d.z("alu").box(-14, 14, h - 12, h + 16, -14, 14, 4)
	O.dial(d, 0, h, 16, "up", 8.4, 9, "marked"); O.dial(d, 0, h, 14, "right", 8.4, 9, "marked")
	d.move("wheel", "rotate", Vector3(0, 0, 1), 70, Vector3(0, h, 0), [[0.0, 0.0], [0.5, 1.0], [1.0, 0.0]])
	d.z("steel_dark").cz(0, h, -28, -13, 7, 1).solid(d.circ(0, h, 28, 48), -27, -21, 1, [d.circ(0, h, 23.4, 40)])
	for i in 5:
		d.solid(Draw.oblong(cos(i * TAU / 5) * 14, h + sin(i * TAU / 5) * 14, 22, 4, i * 72.0), -26, -22, 0.6)
	d.z("paint_yellow").cz(0, h + 25.6, -28, -20.4, 1.6, 0.2).still()
	_s(d, h, [-120, 20], [122, 23], [-62, h + 15])
	d.z("mark_white")
	for i in 12:
		d.at(0, h, 0).solid(Draw.oblong(cos(i * TAU / 12) * 25.6, sin(i * TAU / 12) * 25.6, 3, 1, i * 30.0), -27.6, -27, 0).home()

# Rimfire variable: thin satin silver tube, stamped steel rings, stubby plastic zoom ring.
static func opt_rimfire_variable(d: Draw) -> void:
	var h := 27.0
	O.tube(d, "nickel", h, [-100, 16, -78, 16, -70, 11, 62, 11, 72, 14.6, 92, 14.6], 1.8)
	for x in [-34, 30]:
		d.z("metal").sec([-12, -3, 1, 12, -3, 1, 12, 3, 1, 3, 12, 3, -3, 12, 3, -12, 3, 1], x - 7, x + 7, 0.8, [])
		d.tube(x - 2.6, x + 2.6, 13, 11, h, 0, 0.4).box(x - 2.6, x + 2.6, 9, h - 9, -2, 2, 0.4)
		d.screw2(x, 0, 12, 2.4, "slot", 0.8, "steel_bright")
	d.z("polymer").knurl("x", h, 0, -78, -70, 14.6, 16, 1.2, 0.8)
	O.dial(d, 0, h, 11, "up", 5, 4, "low", "nickel"); O.dial(d, 0, h, 11, "right", 5, 4, "low", "nickel")
	d.text("22", -88, h - 2, 16, 1, 5, "steel_dark")
	_s(d, h, [-100, 16], [92, 14.6], [14, h + 11], -50, 7)

# Wide-low: a TV-shaped oblong eyepiece and objective on a round waist.
static func opt_wide_low_variable(d: Draw) -> void:
	var h := 32.0
	O.base(d, -36, 36, 7, "alu", "bolt", 2)
	d.z("alu").tube(-66, 66, 14, 12, h)
	for s in [1.0, -1.0]:
		var pr := [-26, h - 13, 9, 26, h - 13, 9, 26, h + 13, 9, -26, h + 13, 9]
		var inn := [-22.6, h - 9.6, 7, 22.6, h - 9.6, 7, 22.6, h + 9.6, 7, -22.6, h + 9.6, 7]
		var xa: float = 62 * s
		var xb: float = 96 * s
		d.z("alu").sec(pr, minf(xa, xb), maxf(xa, xb), 2, [inn])
		d.z("hole").sec(inn, 60 * s - 1, 60 * s + 1, 0)
		d.z("lens_coat").sec(inn, 90 * s - 0.6, 90 * s + 0.6, 0)
		d.z("alu").sec([-15, h - 13, 4, 15, h - 13, 4, 15, h + 13, 4, -15, h + 13, 4], minf(46 * s, 63 * s), maxf(46 * s, 63 * s), 3)
	O.ring(d, -26, h, 14, 12, "alu"); O.ring(d, 26, h, 14, 12, "alu")
	O.zoom(d, -44, 9, h, 16.4, 7, 50)
	O.dial(d, 0, h, 14, "up", 7, 6, "cap"); O.dial(d, 0, h, 14, "left", 7, 6, "cap")
	_s(d, h, [-96, 21], [96, 21], [12, h + 14], -80, 12)

# Turret variable: three tall screw-capped turrets on chains, caps with crosses.
static func opt_turret_variable(d: Draw) -> void:
	var h := 37.0
	O.base(d, -50, 50, 7, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-118, 19, -88, 19, -78, 15, 56, 15, 74, 22, 114, 22], 2.2)
	O.ring(d, -42, h, 15, 12, "metal"); O.ring(d, 42, h, 15, 12, "metal")
	d.z("metal").cx(-14, 18, 18, h, 0, 3)
	for k in 3:
		var rx: float = [0.0, 90.0, -90.0][k]
		d.at(2, h, 0, rx).z("steel_dark").cy(0, 0, 15, 22, 10, 0.8).knurl("y", 0, 0, 22, 36, 9, 14, 1.4, 1.6)
		d.z("steel_bright").box(-6, 6, 35.6, 36.6, -1, 1, 0.2).box(-1, 1, 35.6, 36.6, -6, 6, 0.2)
		d.wire([Vector3(9, 20, 0), Vector3(15, 18, 2), Vector3(17, 25, 3), Vector3(12, 32, 1), Vector3(8, 34, 0)], 0.6, 4, 6).home()
	O.zoom(d, -86, 10, h, 19.8, 0)
	_s(d, h, [-118, 19], [114, 22], [-62, h + 15])
	d.z("copper").tube(-12, -9, 18.4, 15, h).tube(13, 16, 18.4, 15, h).tube(102, 105, 22.5, 20, h)

# Carbine variable: stout, one-piece cantilever, orange pistol stripe.
static func opt_carbine_variable(d: Draw) -> void:
	var h := 35.0
	O.base(d, -30, 24, 7, "alu", "lever", 1)
	d.z("alu").solid([-30, 6, 2, 24, 6, 2, 34, 18, 2, 34, 24, 2, -30, 24, 2], -8, 8, 1.4, [Draw.oblong(-3, 14, 34, 7)])
	O.tube(d, "alu", h, [-88, 20, -62, 20, -54, 15, 40, 15, 46, 16.4, 72, 16.4], 2.2)
	O.ring(d, -24, h, 15, 11, "alu"); O.ring(d, 28, h, 15, 11, "alu")
	d.z("paint_orange").tube(56, 61, 17, 15.6, h).tube(64, 66, 17, 15.6, h)
	O.zoom(d, -60, 11, h, 19, 9, 90)
	O.dial(d, 2, h, 15, "up", 7, 5, "low"); O.dial(d, 2, h, 15, "right", 7, 5, "low")
	_s(d, h, [-88, 20], [72, 16.4], [14, h + 15], -50)

# Dual cam: a side gearbox with two meshing cam plates, one blue, one yellow.
static func opt_dual_cam_variable(d: Draw) -> void:
	var h := 38.0
	O.base(d, -46, 50, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-116, 20, -86, 20, -76, 15, 56, 15, 72, 22, 108, 22], 2.2)
	O.ring(d, -38, h, 15, 12, "alu"); O.ring(d, 42, h, 15, 12, "alu")
	d.z("alu").solid([-20, h - 13, 5, 26, h - 13, 5, 26, h + 14, 5, -20, h + 14, 5], 10, 22, 2)
	d.move("cam_a", "rotate", Vector3(0, 0, 1), 60, Vector3(-6, h, 0), [[0.0, 0.0], [0.5, 1.0], [1.0, 0.0]]).z("paint_blue").knurl("z", -6, h, 22, 26, 12, 24, 1.4, 0.3).z("steel_dark").cz(-6, h, 25, 28, 4, 0.5).still()
	d.move("cam_b", "rotate", Vector3(0, 0, 1), -80, Vector3(14.6, h, 0), [[0.0, 0.0], [0.5, 1.0], [1.0, 0.0]]).z("paint_yellow").knurl("z", 14.6, h, 22, 26, 9.4, 19, 1.4, 0.3).z("steel_dark").cz(14.6, h, 25, 28, 3, 0.5).still()
	O.zoom(d, -84, 10, h, 20.6, 0)
	O.dial(d, 2, h, 15, "up", 9, 11, "marked")
	_s(d, h, [-116, 20], [108, 22], [-60, h + 15])

# Big bell: enormous front bell that nearly touches the rail, deep funnel mouth.
static func opt_big_bell_low_light(d: Draw) -> void:
	var h := 44.0
	O.base(d, -58, -40, 7, "metal"); O.base(d, 14, 32, 7, "metal")
	O.tube(d, "metal", h, [-116, 20, -90, 21, -80, 15, 30, 15, 44, 19, 66, 33, 78, 36, 124, 36], 2.6)
	O.ring(d, -49, h, 15, 13, "metal", "slab"); O.ring(d, 23, h, 15, 13, "metal", "slab")
	O.zoom(d, -88, 10, h, 21.4, 0)
	O.dial(d, -12, h, 15, "up", 8, 7, "cap"); O.dial(d, -12, h, 15, "right", 8, 7, "cap")
	d.z("rubber").tube(116, 126, 37.4, 33, h, 0, 1.4)
	_s(d, h, [-116, 20], [126, 36], [6, h + 15])

# Recoil reset: spring sleeve round the tube with a sliding hammer weight.
static func opt_recoil_reset_variable(d: Draw) -> void:
	var h := 36.0
	O.base(d, -46, 56, 7, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-112, 20, -84, 20, -74, 13.4, 66, 13.4, 78, 20, 110, 20], 2.2)
	O.ring(d, -40, h, 13.4, 10, "metal"); O.ring(d, 50, h, 13.4, 10, "metal")
	d.move("weight", "slide", Vector3(-1, 0, 0), 16, Vector3.ZERO, [[0.0, 0.0], [0.08, 1.0], [0.5, 0.2], [0.8, 0.0], [1.0, 0.0]]).z("paint_red").tube(20, 38, 18.6, 13.6, h, 0, 1.6).still()
	d.z("steel_bright").coil(-12, 20, 15.8, 1.5, 7, h)
	O.dial(d, -22, h, 13.4, "up", 7, 7, "cap"); O.dial(d, -22, h, 13.4, "right", 7, 7, "cap")
	O.zoom(d, -82, 10, h, 20.6, 7, 110)
	_s(d, h, [-112, 20], [110, 20], [-60, h + 13.4])

# ---------------------------------------------------------------- long range

# Longarm precision: big exposed turrets, chassis rail cradle, sunshade threads.
static func opt_longarm_precision(d: Draw) -> void:
	var h := 42.0
	O.base(d, -60, 60, 9, "alu", "bolt", 3)
	O.tube(d, "metal", h, [-146, 22, -108, 22, -98, 17, 66, 17, 92, 29, 160, 29], 2.6)
	O.ring(d, -48, h, 17, 16, "alu"); O.ring(d, 48, h, 17, 16, "alu")
	d.z("metal").cx(-18, 22, 20, h, 0, 3)
	O.dial(d, 2, h, 20, "up", 13, 20, "marked"); O.dial(d, 2, h, 20, "right", 13, 18, "marked"); O.dial(d, 2, h, 20, "left", 11, 10, "knurl")
	O.zoom(d, -106, 14, h, 22.6, 7, 80)
	d.z("steel_dark").coil(146, 159, 28.6, 0.7, 6, h)
	_s(d, h, [-146, 22], [160, 29], [-74, h + 17])
	for i in 6:
		d.z("alu").tube(-94 + i * 6, -91 + i * 6, 18.6, 16, h, 0, 0.5)
	d.z("paint_blue").tube(140, 144, 29.6, 27, h)
	d.z("alu").solid([-60, 8, 1, -30, 8, 1, -30, h - 16, 3, -60, h - 16, 3], -9, 9, 1.4)

# Grand stack: three nested barrels stepping up like a spyglass, each with its own collar.
static func opt_grand_stack(d: Draw) -> void:
	var h := 42.0
	O.base(d, -56, 56, 9, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-160, 17, -122, 17, -121, 20, -84, 20, -83, 17, 40, 17, 44, 22, 84, 22, 86, 27, 130, 27, 132, 31, 172, 31], 2.4)
	for a in [[-124, 17.6], [-86, 21], [82, 23.4], [128, 28.4]]:
		d.z("nickel").knurl("x", h, 0, a[0], a[0] + 7, a[1] + 1.4, 40, 0.6, 0.8)
	O.ring(d, -44, h, 17, 14, "metal"); O.ring(d, 28, h, 17, 14, "metal")
	O.dial(d, -8, h, 17, "up", 11, 14, "knurl"); O.dial(d, -8, h, 17, "right", 11, 14, "knurl")
	_s(d, h, [-160, 17], [172, 31], [-66, h + 17])
	d.z("paint_yellow").tube(-116, -112, 20.4, 18, h).tube(98, 102, 27.4, 25, h).tube(150, 154, 31.4, 29, h)
	d.text("GRAND", 64, h - 3, 22, 1, 6).text("GRAND", 64, h - 3, 22, -1, 6)

# Colossus: observatory-sized; ribbed main barrel, carry handle and twin support struts.
static func opt_colossus_glass(d: Draw) -> void:
	var h := 52.0
	O.base(d, -70, 70, 10, "metal", "lever", 3)
	O.tube(d, "metal", h, [-160, 25, -120, 25, -106, 22, 30, 22, 60, 38, 190, 38, 194, 40, 206, 40], 3.4, 8, 40)
	for i in 7:
		d.z("metal").tube(72 + i * 15, 76 + i * 15, 40.4, 37.6, h)
	O.ring(d, -54, h, 22, 18, "metal", "slab"); O.ring(d, 18, h, 22, 18, "metal", "slab")
	for s in [1.0, -1.0]:
		d.z("steel_dark").rod(Vector3(60, 8, 10 * s), Vector3(96, 24, 26 * s), 3)
	d.z("rubber").wire([Vector3(-74, h + 20, 0), Vector3(-68, h + 42, 0), Vector3(-30, h + 46, 0), Vector3(8, h + 42, 0), Vector3(14, h + 20, 0)], 5, 6, 12)
	O.dial(d, -18, h, 22, "right", 13, 16, "marked"); O.dial(d, -18, h, 22, "left", 13, 12, "marked")
	O.zoom(d, -118, 14, h, 25.8, 0)
	_s(d, h, [-160, 25], [206, 40], [44, h + 26])

# Walk-light: carbon-fibre tube, titanium ends, skeleton rings.
static func opt_walk_light_long(d: Draw) -> void:
	var h := 38.0
	O.base(d, -52, -36, 7, "nickel"); O.base(d, 36, 52, 7, "nickel")
	O.tube(d, "nickel", h, [-136, 19, -112, 19, -104, 15, -92, 15, 74, 15, 98, 24, 148, 24], 2)
	d.z("carbon").tube(-92, 72, 15.8, 14.6, h, 0, 0.3).tube(104, 142, 24.8, 23.4, h, 0, 0.3)
	for x in [-44, 44]:
		d.z("nickel").sec([-12, 5, 1, 12, 5, 1, 19, h, 8, 12, h + 17, 6, -12, h + 17, 6, -19, h, 8], x - 4, x + 4, 0.8, [d.circ(0, h, 16, 28), [-7, 9, 2, 7, 9, 2, 5, h - 19, 2, -5, h - 19, 2]])
	O.dial(d, 0, h, 15.6, "up", 8, 9, "knurl", "nickel"); O.dial(d, 0, h, 15.6, "right", 8, 9, "knurl", "nickel")
	_s(d, h, [-136, 19], [148, 24], [-70, h + 15.8])

# Scaling mil: measuring-tape ruler along the tube and a transparent scale window.
static func opt_scaling_mil_scope(d: Draw) -> void:
	var h := 41.0
	O.base(d, -56, 56, 9, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-140, 21, -104, 21, -94, 17, 62, 17, 88, 27, 144, 27], 2.4)
	O.ring(d, -46, h, 17, 13, "alu"); O.ring(d, 44, h, 17, 13, "alu")
	d.z("paint_yellow").box2(-88, -58, h - 3.4, h + 3.4, 16.4, 17.8, 0.2).box2(92, 140, h - 4, h + 4, 26, 27.8, 0.2)
	d.z("steel_dark")
	for i in 15:
		d.box2(94 + i * 3.1, 94.7 + i * 3.1, h - 3.6, h - (3.6 - (4.4 if i % 5 == 0 else 2.4)), 27.6, 28.1, 0)
	for i in 9:
		d.box2(-86 + i * 3.1, -85.3 + i * 3.1, h - 3, h - (1.0 if i % 4 else -1.0), 17.6, 18.1, 0)
	d.z("alu").cx(-20, 18, 20, h, 0, 3)
	O.dial(d, -1, h, 20, "up", 12, 16, "marked"); O.dial(d, -1, h, 20, "right", 12, 16, "marked")
	O.zoom(d, -103, 13, h, 21.6, 8, 65)
	_s(d, h, [-140, 21], [144, 27], [30, h + 17])

# Fixed-size hunter: classic glossy, wood-tone turret caps and a leather lens-cap strap.
static func opt_fixed_size_hunter(d: Draw) -> void:
	var h := 38.0
	O.base(d, -52, -32, 7, "metal"); O.base(d, 32, 52, 7, "metal")
	O.tube(d, "metal", h, [-130, 20, -98, 20, -88, 15, 60, 15, 84, 25, 136, 25], 2.2)
	O.ring(d, -42, h, 15, 12, "metal", "cap"); O.ring(d, 42, h, 15, 12, "metal", "cap")
	O.dial(d, 0, h, 15, "up", 8, 10, "cap", "wood"); O.dial(d, 0, h, 15, "right", 8, 10, "cap", "wood")
	d.z("leather").strap([-126, h + 21, -90, h + 23, -30, h + 32, 20, h + 34, 80, h + 34, 132, h + 26], 6, 1.6, 5).tube(-128, -121, 21.4, 19.6, h).tube(128, 135, 26.4, 24.6, h)
	O.zoom(d, -97, 10, h, 20.6, 0, 60, "metal")
	_s(d, h, [-130, 20], [136, 25], [-66, h + 15])

# Ballistic computer: a keypad screen pod riding on the tube, cable to the elevation motor.
static func opt_ballistic_computer_scope(d: Draw) -> void:
	var h := 42.0
	O.base(d, -58, 58, 9, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-138, 21, -104, 21, -94, 17, 62, 17, 86, 27, 142, 27], 2.4)
	O.ring(d, -50, h, 17, 13, "metal"); O.ring(d, 48, h, 17, 13, "metal")
	d.z("polymer").solid([-36, h + 12, 3, 32, h + 12, 3, 32, h + 34, 4, -24, h + 40, 4, -36, h + 30, 4], -17, 17, 2.4)
	d.at(-30, h + 35, 0, 0, 0, 40).z("screen").box(-7, 7, -0.6, 0.9, -13, 13, 0.6).z("glow_green")
	for i in 3:
		d.box(-4 + i * 3, -3 + i * 3, 0.8, 1.2, -10, -10 + [16, 9, 13][i], 0)
	d.home()
	for i in 3:
		for k in 2:
			d.z("rubber").box2(-12 + i * 10, -5 + i * 10, h + 16 + k * 8, h + 22 + k * 8, 16.6, 18.2, 0.5)
	d.z("steel_dark").wire([Vector3(30, h + 24, -14), Vector3(44, h + 26, -16), Vector3(48, h + 10, -20), Vector3(34, h, -22)], 1.8, 5)
	d.cz(24, h, -28, -14, 10, 1.4)
	O.dial(d, 0, h, 17, "right", 9, 9, "knurl")
	_s(d, h, [-138, 21], [142, 27], [74, h + 20])

# Ultra-wide: fish-bowl front glass bulging out of a short flared horn.
static func opt_ultra_wide_long(d: Draw) -> void:
	var h := 44.0
	O.base(d, -54, 54, 9, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-134, 27, -126, 28, -100, 24, -84, 17, 40, 17, 66, 22, 100, 34, 112, 37, 118, 37], 2.4, 3)
	d.z("lens_coat").turn([115, 34, 122, 29, 128, 18, 130, 8, 130.4, 0], h, 0, 32)
	O.ring(d, -44, h, 17, 13, "alu"); O.ring(d, 26, h, 17, 13, "alu")
	d.z("nickel").tube(108, 113, 38.6, 36, h, 0, 0.6)
	O.dial(d, -10, h, 17, "up", 10, 12, "knurl"); O.dial(d, -10, h, 17, "right", 10, 12, "knurl")
	O.zoom(d, -82, 12, h, 20, 7, 75)
	_s(d, h, [-134, 27], [118, 37], [46, h + 18])

# Zero stop: stacked hockey-puck turret with a red stop pin and lock lever.
static func opt_zero_stop_turret_scope(d: Draw) -> void:
	var h := 41.0
	O.base(d, -56, 56, 9, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-138, 21, -106, 21, -96, 17, 60, 17, 84, 26, 146, 26], 2.4)
	O.ring(d, -46, h, 17, 13, "metal"); O.ring(d, 46, h, 17, 13, "metal")
	d.z("metal").cy(0, 0, h, h + 22, 15, 1.4)
	d.move("turret", "rotate", Vector3(0, 1, 0), 120, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [0.8, 0.0], [1.0, 0.0]])
	d.z("steel_dark").knurl("y", 0, 0, h + 22.4, h + 33, 17, 40, 0.8, 0.8).knurl("y", 0, 0, h + 33.6, h + 41, 14, 34, 0.8, 0.8)
	d.z("paint_red").cy(12.4, 0, h + 32, h + 37, 1.8, 0.4).still()
	d.z("paint_red").box(15, 21, h + 14, h + 24, -3, 3, 1)
	d.z("steel_bright").solid([-15, h + 17, 1, -32, h + 20, 2, -33, h + 24, 2, -15, h + 22, 1], -2, 2, 0.6)
	O.dial(d, 0, h, 17, "right", 10, 10, "cap")
	O.zoom(d, -104, 12, h, 21.6, 0)
	_s(d, h, [-138, 21], [146, 26], [-70, h + 17])

# Illuminated long: lit collar round the body and a battery saddle with a dimmer slider.
static func opt_illuminated_long(d: Draw) -> void:
	var h := 40.0
	O.base(d, -54, 54, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-134, 21, -102, 21, -92, 17, 58, 17, 82, 26, 140, 26], 2.4, 5, 32)
	O.ring(d, -44, h, 17, 13, "alu"); O.ring(d, 42, h, 17, 13, "alu")
	d.z("glow_red").tube(-76, -73, 17.8, 16.6, h).tube(86, 89, 27, 25.6, h)
	d.z("steel_dark").cx(-70, -60, 19, h, 0, 1)
	d.z("alu").box(-24, 20, h + 14, h + 24, -9, 9, 2.4)
	d.z("hole").box(-18, 14, h + 23.9, h + 24.2, -2, 2, 0)
	d.move("slider", "slide", Vector3(1, 0, 0), 20, Vector3.ZERO, [[0.0, 0.0], [0.5, 1.0], [1.0, 0.0]]).z("paint_red").box(-16, -9, h + 23.6, h + 27.4, -4.4, 4.4, 1).still()
	O.dial(d, 0, h, 17, "right", 10, 11, "marked"); O.dial(d, 0, h, 17, "left", 10, 11, "marked")
	_s(d, h, [-134, 21], [140, 26], [68, h + 20])

# Shimmer reader: wind-tunnel ribs under the bell and a small side vane.
static func opt_shimmer_reader_scope(d: Draw) -> void:
	var h := 43.0
	O.base(d, -56, 56, 9, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-138, 21, -104, 21, -94, 17, 56, 17, 82, 28, 150, 28], 2.4)
	O.ring(d, -46, h, 17, 13, "metal"); O.ring(d, 40, h, 17, 13, "metal")
	for i in 8:
		var pr := []
		for k in 13:
			pr.append(Vector3(88 + k * 4.8, h + sin(deg_to_rad(i * 45.0 + sin(k * 0.8) * 9)) * 28.4, cos(deg_to_rad(i * 45.0 + sin(k * 0.8) * 9)) * 28.4))
		d.z("copper").wire(pr, 0.9, 2, 6)
	d.z("steel_dark").rod(Vector3(-16, h + 14, -14), Vector3(-16, h + 38, -14), 1.6)
	d.move("vane", "rotate", Vector3(0, 1, 0), 50, Vector3(-16, 0, -14), [[0.0, 0.0], [0.3, 1.0], [0.6, -0.6], [1.0, 0.0]]).z("paint_orange").solid([-22, h + 34, 0, -4, h + 32, 0, -2, h + 42, 1, -22, h + 38, 0], -14.6, -13.4, 0.2).still()
	O.dial(d, 0, h, 17, "up", 11, 13, "marked"); O.dial(d, 0, h, 17, "right", 11, 13, "marked")
	_s(d, h, [-138, 21], [150, 28], [-72, h + 17])

# Twin zero: two complete turret towers in tandem, marked 1 and 2.
static func opt_twin_zero_scope(d: Draw) -> void:
	var h := 41.0
	O.base(d, -62, 62, 9, "alu", "bolt", 3)
	O.tube(d, "alu", h, [-140, 21, -108, 21, -98, 17, 66, 17, 88, 26, 142, 26], 2.4)
	O.ring(d, -54, h, 17, 12, "alu"); O.ring(d, 54, h, 17, 12, "alu")
	for k in 2:
		var x := -22.0 + k * 44.0
		d.z("alu").cx(x - 14, x + 14, 20, h, 0, 3)
		O.dial(d, x, h, 20, "up", 11, 15, "marked", ["paint_blue", "paint_orange"][k]); O.dial(d, x, h, 20, "right", 11, 12, "marked", ["paint_blue", "paint_orange"][k])
		d.text(str(k + 1), x, h - 4, 20, -1, 9)
	d.z("steel_bright").box(-12, 12, h + 26, h + 29, -2, 2, 0.6)
	_s(d, h, [-140, 21], [142, 26], [-78, h + 17])

# ---------------------------------------------------------------- close-range variables

# Throw lever: a long cat-tail lever sweeping off a slim body.
static func opt_throw_lever_variable(d: Draw) -> void:
	var h := 36.0
	O.base(d, -28, 24, 7, "alu", "lever", 1)
	d.z("alu").solid([-28, 6, 2, 24, 6, 2, 38, 20, 2, 38, 25, 2, -26, 25, 2], -7, 7, 1.4)
	O.tube(d, "alu", h, [-108, 20, -80, 20, -70, 14, 88, 14, 92, 15, 100, 15], 2.2)
	O.ring(d, -20, h, 14, 11, "alu"); O.ring(d, 32, h, 14, 11, "alu")
	d.move("lever", "rotate", Vector3(1, 0, 0), 90, Vector3(0, h, 0), [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("steel_dark").knurl("x", h, 0, -70, -58, 18.6, 30, 0.8, 1)
	d.wire([Vector3(-64, h + 16, 0), Vector3(-63, h + 30, 0), Vector3(-66, h + 42, 2), Vector3(-74, h + 52, 5)], 2.6, 5).ball(-74, h + 52, 5, 4.4).still()
	O.dial(d, 6, h, 14, "up", 7, 6, "cap"); O.dial(d, 6, h, 14, "right", 7, 6, "cap")
	_s(d, h, [-108, 20], [100, 15], [56, h + 14])
	d.z("paint_red").ball(-74, h + 52, 5, 4.9).tube(-58, -55, 16.4, 14, h)

# Wide-range heavy: oversized eyepiece, thick 34 mm tube, twin zoom fins and tank tread mount.
static func opt_wide_range_heavy(d: Draw) -> void:
	var h := 40.0
	O.base(d, -50, 50, 10, "metal", "lever", 2)
	O.tube(d, "metal", h, [-122, 26, -84, 26, -74, 19, 66, 19, 72, 21, 100, 21], 3)
	O.ring(d, -40, h, 19, 16, "metal", "slab"); O.ring(d, 40, h, 19, 16, "metal", "slab")
	for i in 9:
		d.z("rubber").box2(-28 + i * 6.4, -24 + i * 6.4, 8, 14, 9, 13.6, 0.8)
	O.zoom(d, -72, 16, h, 23.4, 9, 45); O.zoom(d, -72, 16, h, 23.4, 9, -45)
	O.dial(d, 0, h, 19, "up", 11, 9, "knurl"); O.dial(d, 0, h, 19, "right", 11, 9, "knurl")
	_s(d, h, [-122, 26], [100, 21], [18, h + 19])

# Scaling reticle: hexagon-section body with graded chevrons.
static func opt_scaling_reticle_variable(d: Draw) -> void:
	var h := 37.0
	O.base(d, -34, 34, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-112, 20, -82, 20, -74, 15, 84, 15, 86, 16.4, 98, 16.4], 2.2)
	d.sec(Draw.gon(0, h, 18.6, 6, 0, 2), -40, 44, 2)
	d.box(-34, 34, 7, h - 13, -7, 7, 1.4)
	d.z("mark_white")
	for i in 5:
		var s := 2.0 + i * 1.3
		d.solid([-26 + i * 12, h - s, 0, -26 + i * 12 + s, h, 0, -26 + i * 12, h + s, 0, -27.6 + i * 12, h + s, 0, -27.6 + i * 12 + s, h, 0, -27.6 + i * 12, h - s, 0], 15.9, 16.4, 0).solid([-26 + i * 12, h - s, 0, -26 + i * 12 + s, h, 0, -26 + i * 12, h + s, 0, -27.6 + i * 12, h + s, 0, -27.6 + i * 12 + s, h, 0, -27.6 + i * 12, h - s, 0], -16.4, -15.9, 0)
	O.zoom(d, -72, 12, h, 20, 9, 90)
	O.dial(d, 4, h, 16, "up", 8, 7, "marked")
	_s(d, h, [-112, 20], [98, 16.4], [66, h + 15])

# Daylight etch: bright sun-collector rods along the top feed the reticle.
static func opt_daylight_etch_variable(d: Draw) -> void:
	var h := 36.0
	O.base(d, -34, 34, 7, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-106, 20, -78, 20, -68, 15, 80, 15, 84, 17, 96, 17], 2.2)
	O.ring(d, -28, h, 15, 11, "alu"); O.ring(d, 28, h, 15, 11, "alu")
	for k in 3:
		d.z("glow_amber").wire([Vector3(-58, h + 12, -5 + k * 5), Vector3(-46, h + 18, -5 + k * 5), Vector3(40, h + 18, -5 + k * 5), Vector3(58, h + 12, -5 + k * 5)], 1.6, 4)
	d.z("alu").box(-44, -38, h + 13, h + 21, -9, 9, 1.4).box(32, 38, h + 13, h + 21, -9, 9, 1.4)
	O.zoom(d, -66, 11, h, 19.4, 7, 60)
	O.dial(d, 4, h, 15, "right", 8, 7, "cap"); O.dial(d, 4, h, 15, "left", 8, 7, "cap")
	_s(d, h, [-106, 20], [96, 17], [70, h + 15])

# Hardshell: polymer clamshell armour with moulded grooves and rubber corners.
static func opt_hardshell_variable(d: Draw) -> void:
	var h := 38.0
	O.base(d, -36, 36, 8, "metal", "lever", 1)
	O.tube(d, "metal", h, [-108, 21, -78, 21, -70, 17, 80, 17, 82, 20, 100, 20], 2.4)
	d.z("polymer").loft([[-52, h - 1, 0, 19, 17, 4], [-40, h - 2, 0, 23, 21, 4.4], [44, h - 2, 0, 23, 21, 4.4], [58, h - 1, 0, 19, 17, 4]], 3, 4)
	for i in 6:
		d.z("steel_dark").side2(Draw.oblong(-28 + i * 12, h, 24, 3, 75), 20.4, 21.6, 0.3)
	d.z("rubber").tube(-110, -100, 23, 19, h, 0, 1.6).tube(92, 103, 22, 18, h, 0, 1.6)
	d.z("polymer").box(-30, 30, 7, h - 18, -8, 8, 1.6)
	O.dial(d, 0, h, 19.6, "up", 8, 5, "low")
	O.zoom(d, -68, 12, h, 20, 0)
	_s(d, h, [-108, 21], [100, 20], [70, h + 17])

# Handy short: a soup-can of a scope with a wrist-loop lug.
static func opt_handy_short_variable(d: Draw) -> void:
	var h := 32.0
	O.base(d, -18, 18, 7, "alu", "thumb", 1)
	O.tube(d, "alu", h, [-62, 20, -34, 20, -28, 17.6, 28, 17.6, 32, 19, 50, 19], 2.2)
	d.box(-16, 16, 6, h - 14, -8, 8, 1.8)
	O.zoom(d, -34, 14, h, 20.6, 5, 45)
	O.dial(d, 4, h, 17.6, "up", 6, 4, "low"); O.dial(d, 4, h, 17.6, "right", 6, 4, "low")
	d.z("steel_bright").wire([Vector3(30, h - 18, 0), Vector3(32, h - 26, 0), Vector3(40, h - 27, 0), Vector3(43, h - 20, 0), Vector3(40, h - 18, 0)], 1.4, 4)
	_s(d, h, [-62, 20], [50, 19], [20, h + 17.6], -30)
	d.z("paint_green").tube(40, 44, 19.4, 17, h)
	for i in 4:
		d.z("rubber").tube(-20 + i * 5, -17 + i * 5, 18.6, 16, h, 0, 0.6)

# Wide eyebox: deep soft bellows eyecup and an oval housing.
static func opt_wide_eyebox_variable(d: Draw) -> void:
	var h := 38.0
	O.base(d, -32, 36, 7, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-96, 26, -78, 25, -62, 15, 78, 15, 82, 17, 94, 17], 2.4)
	d.z("rubber").turn([-96, 22, -124, 24, -126, 26, -122, 29, -118, 26.6, -114, 29, -110, 26.6, -106, 29, -102, 26.6, -98, 28.6, -92, 27], h, 0, 32, 60)
	O.ring(d, -24, h, 15, 12, "alu"); O.ring(d, 28, h, 15, 12, "alu")
	O.zoom(d, -60, 11, h, 18.6, 8, 90)
	O.dial(d, 2, h, 15, "up", 7.4, 7, "cap"); O.dial(d, 2, h, 15, "right", 7.4, 7, "cap")
	_s(d, h, [-118, 26], [94, 17], [56, h + 15])

# Match stretch: long thin target body on a tall monobloc with cut-outs.
static func opt_match_stretch_variable(d: Draw) -> void:
	var h := 44.0
	O.base(d, -36, 36, 8, "paint_red", "bolt", 2)
	d.z("paint_red").solid([-36, 7, 2, 36, 7, 2, 44, 24, 3, 44, h - 8, 2, -44, h - 8, 2, -44, 24, 3], -7, 7, 1.4, [[-26, 13, 3, -4, 13, 3, -4, 27, 3, -32, 27, 3], [4, 13, 3, 26, 13, 3, 32, 27, 3, 4, 27, 3]])
	O.tube(d, "alu", h, [-124, 18, -96, 18, -88, 13.6, 110, 13.6, 114, 15, 130, 15], 2)
	O.ring(d, -36, h, 13.6, 12, "paint_red", "split"); O.ring(d, 36, h, 13.6, 12, "paint_red", "split")
	O.dial(d, 0, h, 13.6, "up", 9, 14, "marked"); O.dial(d, 0, h, 13.6, "right", 9, 14, "marked")
	O.zoom(d, -86, 10, h, 17.4, 0)
	_s(d, h, [-124, 18], [130, 15], [74, h + 13.6])

# Flip cap: spring caps standing open at both ends.
static func opt_flip_cap_variable(d: Draw) -> void:
	var h := 36.0
	O.base(d, -34, 34, 7, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-104, 20, -76, 20, -66, 15, 76, 15, 80, 18, 98, 18], 2.2)
	O.ring(d, -26, h, 15, 11, "metal"); O.ring(d, 26, h, 15, 11, "metal")
	for s in [1.0, -1.0]:
		var x: float = 98.0 if s > 0 else -104.0
		var r: float = 19.6 if s > 0 else 21.6
		d.z("rubber").tube(minf(x - 8 * s, x + 1 * s), maxf(x - 8 * s, x + 1 * s), r + 1, r - 2, h, 0, 0.6)
		d.move("cap_f" if s > 0 else "cap_r", "rotate", Vector3(0, 0, 1), -110 * s, Vector3(x, h + r + 1, 0), [[0.0, 0.0], [0.4, 0.0], [0.5, 1.0], [0.8, 1.0], [1.0, 0.0]])
		d.at(x, h + r + 1, 0, 0, 0, 20 * s).z("polymer").tube(-1.4, 1.4, 3, 1.4, 0, 0).cx(-1.6, 1.6, r, r + 1, 0, 0.8).z("paint_orange" if s > 0 else "steel_dark").cx(-2, 2, r * 0.42, r + 1, 0, 0.4)
		d.z("polymer").box(-2.2, 2.2, r * 2, r * 2 + 6, -3, 3, 0.8).home().still()
	O.zoom(d, -64, 11, h, 19, 7, 60)
	O.dial(d, 2, h, 15, "up", 7, 6, "cap"); O.dial(d, 2, h, 15, "right", 7, 6, "cap")
	_s(d, h, [-105, 20], [99, 18], [52, h + 15])

# Detent: a triangular-lobed selector collar with three stops and roller spring.
static func opt_detent_variable(d: Draw) -> void:
	var h := 37.0
	O.base(d, -32, 36, 7, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-106, 20, -80, 20, -70, 15, 78, 15, 82, 17, 96, 17], 2.2)
	O.ring(d, -24, h, 15, 11, "alu"); O.ring(d, 28, h, 15, 11, "alu")
	d.move("detent", "rotate", Vector3(1, 0, 0), 120, Vector3(0, h, 0), [[0.0, 0.0], [0.3, 1.0], [0.6, 1.0], [0.8, 0.0], [1.0, 0.0]])
	var pr := []
	for i in 48:
		var a := i * TAU / 48
		var r := 21.0 + 3.6 * cos(a * 3)
		pr.append_array([cos(a) * r, h + sin(a) * r, 0])
	d.z("steel_dark").sec(pr, -66, -50, 1.6)
	for i in 3:
		d.z(["mark_white", "paint_yellow", "paint_red"][i]).at(-58, h, 0, 90 + i * 120.0).cy(0, 0, 23.6, 25, 3, 0.3).home()
	d.still()
	d.z("steel_bright").solid([-64, h - 28, 1, -36, h - 18, 1, -36, h - 15, 1, -58, h - 23.4, 1], -3, 3, 0.4)
	O.dial(d, 2, h, 15, "up", 7, 6, "cap"); O.dial(d, 2, h, 15, "right", 7, 6, "cap")
	_s(d, h, [-106, 20], [96, 17], [54, h + 15])
