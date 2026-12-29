extends RefCounted
## Night vision, thermal, smart and offset sights. See opt_common.gd.

const O := preload("res://scripts/models/opt_common.gd")

## Accessory sockets, plus a reticle one for the thermals (ret = [x, scale]).
static func _s(d: Draw, h: float, eye: Array, front: Array, ret: Array = []) -> void:
	if ret.size() > 0:
		d.slot("reticle", ret[0], h, 0, 0, 0, 0, Vector3(1, ret[1], ret[1]))
	d.slot("opt_acc_1", front[0], h, 0, 0, 0, 0, Vector3.ONE * (float(front[1]) / 20.0))
	d.slot("opt_acc_2", eye[0], h, 0, 0, 180, 0, Vector3.ONE * (float(eye[1]) / 20.0))

## Little lit screen facing the eye.
static func _screen(d: Draw, x: float, hw: float, y0: float, y1: float, lit := "glow_green", lines := 4) -> void:
	d.z("screen").sec([-hw, y0, 1, hw, y0, 1, hw, y1, 1, -hw, y1, 1], x - 0.5, x + 0.4, 0.1)
	d.z(lit)
	for i in lines:
		var w: float = hw * [1.3, 0.8, 1.5, 0.6, 1.1][i % 5]
		var y := lerpf(y1, y0, (i + 0.7) / (lines + 0.4))
		d.box(x - 0.8, x - 0.4, y - 0.35, y + 0.35, -hw * 0.8, -hw * 0.8 + w, 0)

# ---------------------------------------------------------------- night vision

# Classic: fat olive cylinder with a bulging battery hump and green glow in the eyepiece.
static func opt_green_phosphor_scope(d: Draw) -> void:
	var h := 40.0
	O.base(d, -46, 46, 8, "metal", "lever", 2)
	d.z("paint_green").box(-40, 40, 7, h - 18, -10, 10, 2)
	O.tube(d, "paint_green", h, [-92, 20, -70, 20, -58, 26, 34, 26, 48, 30, 88, 30], 3, 7, 36, "lens_coat")
	d.z("glow_green").cx(-88.2, -87.6, 14, h, 0, 0)
	d.z("paint_green").cx(-46, 20, 12, h + 26, 0, 3)
	d.z("steel_dark").knurl("x", h + 26, 0, 18, 30, 11, 18, 0.9, 1)
	d.z("rubber").tube(-98, -86, 23, 18, h, 0, 1.4)
	_s(d, h, [-96, 20], [88, 30])

# White phosphor: clean pale shell, pin-sharp bezel, cooling slots.
static func opt_white_phosphor_scope(d: Draw) -> void:
	var h := 38.0
	O.base(d, -44, 44, 8, "alu", "bolt", 2)
	d.z("ivory").solid([-64, h - 20, 6, 40, h - 24, 6, 56, h - 20, 6, 56, h + 22, 6, -20, h + 24, 8, -64, h + 16, 8], -20, 20, 5)
	d.z("alu").box(-38, 38, 7, h - 18, -9, 9, 2)
	for i in 5:
		d.z("steel_dark").side2(Draw.oblong(-34 + i * 8, h + 2, 22, 3, 90), 19.4, 20.6, 0.2)
	O.tube(d, "alu", h, [-90, 18, -76, 18, -62, 17, 52, 17, 57, 22, 80, 24], 2.6)
	d.z("mark_white").cx(-85.8, -85.2, 13, h, 0, 0)
	d.z("glow_blue").side2(d.circ(36, h + 12, 2), 19.8, 20.6, 0)
	_s(d, h, [-90, 18], [80, 24])

# Clip-on: short box with a clamp collar at the back that grips a scope bell.
static func opt_clip_on_nv(d: Draw) -> void:
	var h := 38.0
	O.base(d, -14, 36, 8, "metal", "lever", 1)
	d.z("metal").sec([-22, 7, 4, 22, 7, 4, 26, h - 4, 6, 20, h + 26, 8, -20, h + 26, 8, -26, h - 4, 6], -20, 42, 3)
	O.tube(d, "metal", h, [-24, 21, -20, 23, 42, 24, 62, 26], 2.6)
	d.z("steel_dark").tube(-44, -24, 28, 25, h, 0, 0.8)
	d.box2(-42, -26, h - 4, h + 4, 26, 35, 1.2)
	d.z("steel_bright").cy(-34, 31, h - 12, h + 12, 2.2, 0.4)
	d.z("steel_dark").knurl("y", -34, 31, h + 8, h + 17, 6, 16, 0.8)
	_s(d, h, [-24, 21], [62, 26])

# Dot assist: scope with a small emitter tube strapped alongside.
static func opt_dot_assist_nv(d: Draw) -> void:
	var h := 37.0
	O.base(d, -44, 44, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-86, 19, -64, 19, -54, 17, -50, 21, 30, 21, 44, 25, 80, 25], 2.6)
	O.ring(d, -30, h, 21, 13, "alu", "slab"); O.ring(d, 18, h, 21, 13, "alu", "slab")
	d.z("metal").cx(-20, 58, 9, h + 6, 32, 1.6).z("hole").cx(57.8, 58.2, 6.4, h + 6, 32, 0).z("glow_red").cx(58, 58.8, 3, h + 6, 32, 0.2).lens("irbeam", 59, h + 6, 32, 2)
	d.z("steel_dark").box(-4, 6, h - 4, h + 16, 18, 38, 2).box(36, 44, h - 2, h + 14, 20, 38, 2)
	d.wire([Vector3(-20, h + 6, 32), Vector3(-34, h + 8, 32), Vector3(-42, h + 6, 24), Vector3(-44, h, 18)], 1.8, 4)
	O.dial(d, -6, h, 21, "up", 8, 7, "knurl")
	_s(d, h, [-86, 19], [80, 25])

# Grain: cheap welded box, mismatched panels, exposed ribbon cable and duct tape.
static func opt_grain_nv(d: Draw) -> void:
	var h := 36.0
	O.base(d, -36, 36, 7, "metal", "bolt", 1)
	d.z("metal").box(-52, 46, 7, h + 22, -20, 20, 0.6)
	d.z("nickel").box2(-46, -6, 16, h + 14, 19.6, 21, 0.3)
	d.z("copper").box2(2, 40, 12, h + 6, 19.6, 20.8, 0.3)
	for p in [[-43, 19], [-9, 19], [-43, h + 11], [-9, h + 11]]:
		d.z("steel_dark").screw2(p[0], p[1], 21, 1.8, "slot")
	d.z("fabric").box(12, 24, h + 21, h + 23, -21, 21, 0.4).box2(12, 24, 30, h + 22.8, 19.6, 21.6, 0.3)
	d.z("paint_yellow").box(-40, -10, h + 21.8, h + 23, -4, 4, 0.2).z("steel_dark").box(-30, -18, h + 22, h + 27, -7, 7, 1)
	O.tube(d, "metal", h, [-74, 17, -52, 17, 46, 21, 64, 21], 2.6)
	d.z("glow_green").cx(-69.8, -69.2, 12, h, 0, 0)
	_s(d, h, [-74, 17], [64, 21])

# Prime grade: machined twin-chamber body with gold contact rings.
static func opt_prime_grade_nv(d: Draw) -> void:
	var h := 40.0
	O.base(d, -46, 46, 9, "alu", "lever", 2)
	O.tube(d, "alu", h, [-96, 19, -74, 19, -66, 16, -58, 22, -16, 25, -8, 20, 2, 20, 10, 27, 60, 30, 92, 30], 2.8, 6, 36)
	d.z("brass").tube(-10, -6, 21, 19, h).tube(0, 4, 21.4, 19, h).tube(86, 89, 30.6, 29, h)
	O.ring(d, -34, h, 24, 14, "alu", "slab"); O.ring(d, 30, h, 28, 14, "alu", "slab")
	d.z("alu").sec([-6, h + 18, 2, 6, h + 18, 2, 5, h + 34, 3, -5, h + 34, 3], -44, 46, 2)
	d.z("steel_dark").box(-30, 32, h + 33.4, h + 35, -2, 2, 0.4)
	_s(d, h, [-96, 19], [92, 30])

# Wide FOV: two side-by-side front lenses feeding one eyepiece, like an owl.
static func opt_wide_fov_nv(d: Draw) -> void:
	var h := 38.0
	O.base(d, -40, 40, 8, "metal", "bolt", 2)
	d.z("metal").plan([-44, -16, 6, -10, -20, 6, 34, -38, 8, 34, 38, 8, -10, 20, 6, -44, 16, 6], h - 20, h + 18, 4)
	d.box(-34, 30, 7, h - 18, -9, 9, 2)
	for s in [1.0, -1.0]:
		d.at(0, 0, 20 * s, 0, -10 * s)
		O.tube(d, "metal", h, [26, 18, 34, 20, 66, 20], 2.4)
		d.home()
	O.tube(d, "metal", h, [-78, 19, -58, 19, -44, 15, -30, 15], 2.4)
	d.z("paint_orange").solid([6, h + 17, 0, 16, h + 17, 0, 11, h + 24, 0], -2, 2, 0.4)
	_s(d, h, [-78, 19], [66, 24])

# IR lamp: a torch-sized lamp with a violet lens under the barrel of the scope.
static func opt_ir_lamp_nv(d: Draw) -> void:
	var h := 46.0
	O.base(d, -46, 26, 8, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-88, 19, -68, 19, -60, 17, -54, 21, 30, 21, 42, 24, 74, 24], 2.6)
	d.z("metal").box(-40, 20, 7, h - 18, -9, 9, 2)
	d.z("nickel").turn([4, 0, 4, 9, 28, 9, 40, 14, 62, 14, 62, 12, 58, 11.4, 58, 0], h - 32 + 2, 24, 30)
	d.z("hole").cx(57.6, 58.2, 11.4, h - 30, 24, 0).z("glow_violet").cx(58, 58.8, 8, h - 30, 24, 0.2).lens("irlamp", 59, h - 30, 24, 8)
	d.z("steel_dark").box(8, 22, h - 38, h - 18, 8, 20, 2)
	d.z("steel_dark").knurl("x", h - 30, 24, 0, 6, 9.6, 16, 0.8, 0.6)
	_s(d, h, [-88, 19], [74, 24])

# Daylight safe: iris shutters closed over the front like a camera, sun badge.
static func opt_daylight_safe_nv(d: Draw) -> void:
	var h := 39.0
	O.base(d, -44, 44, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-88, 19, -68, 19, -60, 17, -54, 22, 40, 22, 50, 28, 78, 28], 2.4, 9)
	d.z("alu").box(-36, 36, 7, h - 18, -9, 9, 2)
	d.move("iris", "rotate", Vector3(1, 0, 0), 40, Vector3(0, h, 0), [[0.0, 0.0], [0.4, 1.0], [0.7, 1.0], [1.0, 0.0]])
	for i in 7:
		var a := i * TAU / 7
		d.z("nickel").sec([cos(a) * 24, h + sin(a) * 24, 0, cos(a + 0.9) * 24, h + sin(a + 0.9) * 24, 0, cos(a + 1.5) * 8, h + sin(a + 1.5) * 8, 0, cos(a + 0.7) * 8, h + sin(a + 0.7) * 8, 0], 71 + i * 0.5, 71.7 + i * 0.5, 0.1)
	d.still()
	d.z("paint_yellow").cz(-8, h, 21, 23.4, 5, 0.4)
	for i in 8:
		d.solid(Draw.oblong(-8 + cos(i * TAU / 8) * 9, h + sin(i * TAU / 8) * 9, 4.4, 1.6, i * 45.0), 19, 21.6, 0.1)
	_s(d, h, [-88, 19], [78, 28])

# Tube swap: open cradle with a glowing intensifier cartridge you could pull out.
static func opt_tube_swap_nv(d: Draw) -> void:
	var h := 38.0
	O.base(d, -44, 44, 8, "metal", "bolt", 2)
	O.tube(d, "metal", h, [-88, 19, -68, 19, -58, 17, -46, 22, -34, 22], 2.4)
	O.tube(d, "metal", h, [28, 22, 40, 26, 74, 26], 2.4)
	d.z("metal").solid([-46, 7, 2, 44, 7, 2, 44, h - 10, 2, 30, h - 17, 3, -34, h - 17, 3, -46, h - 10, 2], -18, 18, 2)
	for s in [1.0, -1.0]:
		d.rod(Vector3(-40, h + 16, 13 * s), Vector3(36, h + 16, 13 * s), 2)
	d.move("tube", "slide", Vector3(0, 1, 0), 26, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("glass").cx(-30, 24, 14, h, 0, 1).z("glow_green").cx(-26, 20, 8, h, 0, 2)
	d.z("copper").tube(-32, -27, 15, 6, h, 0, 0.5).tube(21, 26, 15, 6, h, 0, 0.5)
	d.z("steel_dark").wire([Vector3(-14, h + 13, 0), Vector3(-12, h + 21, 0), Vector3(6, h + 21, 0), Vector3(8, h + 13, 0)], 1.6, 4).still()
	_s(d, h, [-88, 19], [74, 26])

# Sealed eyecup: long accordion eyecup with a shaped brow flap.
static func opt_sealed_eyecup_nv(d: Draw) -> void:
	var h := 38.0
	O.base(d, -36, 46, 8, "polymer", "bolt", 2)
	d.z("polymer").loft([[-50, h, 0, 18, 18, 2.4], [-30, h - 2, 0, 23, 21, 3], [30, h - 2, 0, 24, 22, 3], [52, h, 0, 22, 22, 2.4]], 3, 5)
	d.box(-28, 38, 7, h - 18, -9, 9, 2)
	d.z("rubber").turn([-50, 16, -58, 21, -63, 18, -68, 22, -73, 19, -78, 23.6, -83, 20, -90, 26, -98, 28, -100, 26, -94, 22, -84, 17, -84, 0], h, 0, 30, 60)
	d.at(-97, h + 14, 0, 0, 0, 14).box(-9, 3, 0, 18, -24, 24, 2).home()
	O.tube(d, "polymer", h, [44, 22, 56, 25, 80, 25], 2.6)
	O.dial(d, 0, h, 21, "up", 9, 7, "knurl")
	_s(d, h, [-98, 26], [80, 25])

# ---------------------------------------------------------------- thermal

# Heat lens close: chunky camera with a stubby grey germanium eye.
static func opt_heat_lens_close(d: Draw) -> void:
	var h := 36.0
	O.base(d, -32, 32, 7, "alu", "bolt", 1)
	d.z("alu").solid([-46, 7, 3, 34, 7, 3, 34, h + 20, 6, -30, h + 20, 6, -46, h + 10, 5], -21, 21, 3)
	O.tube(d, "alu", h, [30, 18, 36, 20, 54, 20], 3, 6, 32, "nickel")
	O.tube(d, "alu", h, [-66, 16, -44, 16, -40, 16], 2.4)
	for i in 3:
		d.z("rubber").cy(-14 + i * 12, 0, h + 19.6, h + 22.4, 4, 0.8)
	d.z("glow_amber").side2(Draw.oblong(-26, h - 10, 12, 4), 20.6, 21.6, 0.2)
	_s(d, h, [-66, 16], [54, 20], [-50, 0.8])

# Reach thermal: long telephoto with finned cooler and a big orange-ringed front.
static func opt_reach_thermal(d: Draw) -> void:
	var h := 42.0
	O.base(d, -50, 46, 9, "metal", "lever", 2)
	O.tube(d, "metal", h, [-96, 18, -74, 18, -66, 22, -10, 22, 4, 18, 30, 18, 64, 32, 112, 32], 3, 7, 36, "nickel")
	for i in 8:
		d.z("alu").tube(-60 + i * 6, -58 + i * 6, 27, 21.8, h, 0, 0.3)
	d.z("paint_orange").tube(104, 109, 32.8, 31, h)
	d.z("metal").box(-44, 40, 8, h - 16, -9, 9, 2)
	O.dial(d, 16, h, 18, "up", 8, 9, "knurl")
	_s(d, h, [-96, 18], [112, 32], [-80, 0.8])

# Warm body: rounded friendly pod with a glowing hand-shaped outline.
static func opt_warm_body_thermal(d: Draw) -> void:
	var h := 38.0
	O.base(d, -36, 36, 8, "polymer", "bolt", 1)
	d.z("polymer").loft([[-54, h, 0, 16, 16, 2.4], [-34, h, 0, 23, 21, 2.6], [22, h, 0, 26, 24, 2.6], [46, h, 0, 24, 24, 2.2]], 3, 6)
	d.box(-26, 28, 7, h - 18, -9, 9, 2)
	d.z("glow_amber").side2(d.circ(-6, h + 8, 3.6), 22, 24.8, 0.4).side2([-13, h - 14, 2, 1, h - 14, 2, 3, h + 2, 4, -15, h + 2, 4], 21, 24.6, 0.4)
	O.tube(d, "polymer", h, [42, 22, 48, 25, 64, 25], 3, 6, 32, "nickel")
	O.tube(d, "polymer", h, [-74, 17, -56, 17, -48, 15], 2.4)
	_s(d, h, [-74, 17], [64, 25], [-60, 0.8])

# Clip-on thermal: slim disc on a folding bracket with cable port.
static func opt_clip_on_thermal(d: Draw) -> void:
	var h := 40.0
	O.base(d, -14, 26, 8, "alu", "lever", 1)
	d.z("alu").solid([-12, 7, 2, 24, 7, 2, 18, 22, 4, -4, 22, 4], -12, 12, 2, [d.circ(6, 14, 4)])
	O.tube(d, "alu", h, [-24, 24, -14, 28, 18, 28, 24, 31, 38, 31], 3.4, 6, 40, "nickel")
	d.z("steel_dark").knurl("x", h, 0, -6, 12, 29.4, 44, 0.9, 1)
	d.z("alu").box(-12, 16, h + 26, h + 36, -10, 10, 3)
	d.z("copper").cx(-18, -10, 4, h + 31, 0, 0.6)
	d.z("rubber").box(-4, 6, h + 35.6, h + 38, -5, 5, 0.8)
	_s(d, h, [-24, 24], [38, 31], [0, 1.2])

# Pocket monocular: hand-strapped little scope sitting in a spring clip.
static func opt_pocket_monocular(d: Draw) -> void:
	var h := 24.0
	O.base(d, -18, 18, 6, "alu", "thumb", 1)
	for s in [1.0, -1.0]:
		d.z("steel_bright").sec([2 * s, 5, 0, 15 * s, 12, 3, 17 * s, 26, 3, 14 * s, 34, 1, 12.6 * s, 33.4, 0, 15 * s, 25.6, 3, 13.4 * s, 13, 3, 2 * s, 6.6, 0] if s > 0 else [2 * s, 6.6, 0, 13.4 * s, 13, 3, 15 * s, 25.6, 3, 12.6 * s, 33.4, 0, 14 * s, 34, 1, 17 * s, 26, 3, 15 * s, 12, 3, 2 * s, 5, 0], -10, 10, 0.4)
	d.z("polymer").loft([[-46, h, 0, 12, 12, 2], [-30, h, 0, 14.4, 14, 2.4], [20, h, 0, 14.6, 14.6, 2.6], [36, h, 0, 14, 14, 2]], 2.4, 5)
	O.tube(d, "polymer", h, [30, 13, 36, 15, 46, 15], 2.2, 5, 28, "nickel")
	d.z("rubber").tube(-52, -42, 13, 9.6, h, 0, 1.4)
	O.lens(d, -48, h, 9.6, -1)
	d.z("leather").strap([-40, h - 10, -42, h - 22, -20, h - 26, 16, h - 24, 30, h - 12], 7, 1.8, 5)
	d.z("paint_orange").cy(6, 0, h + 13.6, h + 16.4, 5, 0.9)
	_s(d, h, [-52, 12], [46, 15], [-44, 0.7])

# Fog cutter: ship-prow visor and an amber fog lamp pair.
static func opt_fog_cutter(d: Draw) -> void:
	var h := 38.0
	O.base(d, -40, 40, 8, "metal", "bolt", 2)
	d.z("metal").solid([-52, 7, 3, 36, 7, 3, 60, h - 2, 3, 74, h + 26, 1, 20, h + 26, 4, -52, h + 18, 5], -23, 23, 4)
	d.z("hole").box(48, 56, h - 14, h + 12, -17, 17, 0)
	d.z("nickel").at(0, 0, 0).tube(50, 60, 17, 13, h)
	O.lens(d, 58, h, 13, 1, "nickel")
	for s in [1.0, -1.0]:
		d.z("steel_dark").cx(30, 50, 7, 16, 28 * s, 1.4).z("glow_amber").cx(49.6, 51, 5.4, 16, 28 * s, 0.4)
		d.z("steel_dark").box(34, 42, 12, 20, minf(20 * s, 26 * s), maxf(20 * s, 26 * s), 1)
	O.tube(d, "metal", h, [-76, 17, -56, 17, -50, 16], 2.4)
	_s(d, h, [-76, 17], [62, 17], [-60, 0.8])

# Polarity: split black and white body with a yin-yang swap knob.
static func opt_polarity_thermal(d: Draw) -> void:
	var h := 38.0
	O.base(d, -36, 36, 8, "metal", "bolt", 2)
	d.z("ivory").solid([-48, h - 20, 5, 40, h - 20, 5, 40, h + 20, 6, -48, h + 20, 6], 0, 22, 4)
	d.z("rubber").solid([-48, h - 20, 5, 40, h - 20, 5, 40, h + 20, 6, -48, h + 20, 6], -22, 0, 4)
	d.z("metal").box(-30, 30, 7, h - 18, -9, 9, 2)
	d.move("swap", "rotate", Vector3(0, 0, 1), 180, Vector3(-6, h, 22), [[0.0, 0.0], [0.45, 1.0], [0.55, 1.0], [1.0, 0.0]])
	d.z("mark_white").solid(d.circ(-6, h, 12, 32), 21, 25, 0.8)
	var half := []
	for i in 17:
		half.append_array([-6 + cos(PI / 2 + i * PI / 16) * 11, h + sin(PI / 2 + i * PI / 16) * 11, 0])
	d.z("hole").solid(half, 24.8, 25.3, 0).solid(d.circ(-6, h + 5.5, 5.5, 20), 24.8, 25.35, 0).z("mark_white").solid(d.circ(-6, h - 5.5, 5.5, 20), 24.9, 25.4, 0).still()
	O.tube(d, "metal", h, [36, 20, 44, 24, 66, 24], 3, 6, 32, "nickel")
	O.tube(d, "metal", h, [-72, 17, -52, 17, -46, 16], 2.4)
	_s(d, h, [-72, 17], [66, 24], [-56, 0.8])

# Budget bolometer: grey project box with a pinhole lens, dip switches and stickers.
static func opt_budget_bolometer(d: Draw) -> void:
	var h := 33.0
	O.base(d, -28, 28, 7, "alu", "bolt", 1)
	d.z("polymer").box(-40, 34, 7, h + 20, -19, 19, 2)
	d.z("steel_dark").box2(-40.4, 34.4, h - 5, h - 4, 18.6, 19.3, 0)
	for p in [[-35, 12], [29, 12], [-35, h + 15], [29, h + 15]]:
		d.screw2(p[0], p[1], 19, 2, "slot")
	d.z("paint_red").box(-14, 10, h + 19.6, h + 21, -5, 5, 0.3)
	for i in 4:
		d.z("mark_white").box(-12 + i * 5.6, -8.6 + i * 5.6, h + 20.8, h + 22.4, -2 - (i % 2) * 2, 1 + (i % 2) * 1, 0.2)
	d.z("paint_yellow").side2(Draw.rect(-20, 8, h, h + 12, 1), 18.8, 19.5, 0)
	d.text("LO-RES", -6, h + 4, 19.5, 1, 3.6, "steel_dark").text("LO-RES", -6, h + 4, 19.5, -1, 3.6, "steel_dark")
	O.tube(d, "metal", h, [30, 11, 36, 12, 48, 12], 5, 4, 24, "nickel")
	_screen(d, -40.6, 13, h - 9, h + 11, "glow_amber", 5)
	_s(d, h, [-42, 14], [48, 12], [-42, 1.0])

# Dual sensor: two stacked fronts, glass above and metal-grey below, with a mode drum.
static func opt_dual_sensor_thermal(d: Draw) -> void:
	var h := 42.0
	O.base(d, -42, 42, 8, "alu", "lever", 1)
	d.z("alu").solid([-50, 7, 3, 44, 7, 3, 44, h + 24, 6, -20, h + 24, 6, -50, h + 14, 6], -20, 20, 4)
	O.tube(d, "alu", h + 9, [40, 15, 46, 17, 70, 17], 2.4)
	O.tube(d, "alu", h - 20, [40, 12, 46, 13.4, 60, 13.4], 2.2, 5, 28, "nickel")
	d.move("mode", "rotate", Vector3(0, 0, 1), 90, Vector3(-10, h, 20), [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("steel_dark").knurl("z", -10, h, 19, 27, 10, 26, 0.8, 1).z("paint_orange").solid(Draw.oblong(-10, h + 4, 9, 2.4, 90), 26.8, 27.6, 0.2).still()
	d.z("paint_orange").side2(d.circ(-10, h + 15, 1.8), 19.6, 20.4, 0).z("paint_blue").side2(d.circ(5, h, 1.8), 19.6, 20.4, 0)
	O.tube(d, "alu", h, [-76, 17, -56, 17, -48, 16], 2.4)
	_s(d, h, [-76, 17], [70, 18], [-60, 0.8])

# Cold screen: side-hinged hooded screen, frosted blue panel.
static func opt_cold_screen_thermal(d: Draw) -> void:
	var h := 38.0
	O.base(d, -36, 36, 8, "metal", "bolt", 2)
	d.z("metal").solid([-34, 7, 3, 40, 7, 3, 40, h + 20, 6, -34, h + 20, 4], -19, 19, 3)
	d.z("paint_blue").side2(Draw.oblong(4, h + 4, 40, 10), 18.4, 19.8, 0.5)
	d.z("polymer").sec([-24, h - 20, 3, 24, h - 20, 3, 24, h + 20, 3, -24, h + 20, 3], -58, -34, 1.4, [[-21, h - 17, 2, 21, h - 17, 2, 21, h + 17, 2, -21, h + 17, 2]])
	_screen(d, -37, 20, h - 16, h + 16, "glow_blue", 5)
	O.tube(d, "metal", h, [36, 20, 44, 23, 62, 23], 3, 6, 32, "nickel")
	_s(d, h, [-58, 24], [62, 23], [-40, 1.6])

# Calibration pulse: exposed clockwork shutter disc on the side.
static func opt_calibration_pulse_thermal(d: Draw) -> void:
	var h := 38.0
	O.base(d, -36, 40, 8, "alu", "bolt", 2)
	d.z("alu").solid([-46, 7, 3, 40, 7, 3, 40, h + 18, 5, -46, h + 18, 5], -18, 18, 3)
	d.z("steel_dark").solid(d.circ(4, h, 21, 36), 17, 20, 0.8)
	d.move("shutter", "rotate", Vector3(0, 0, 1), 180, Vector3(4, h, 20), [[0.0, 0.0], [0.45, 0.0], [0.5, 1.0], [1.0, 1.0]])
	d.z("brass").solid(d.circ(4, h, 18, 36), 20, 21.6, 0.3, [[4 + 4, h - 3, 1, 4 + 14, h - 7, 1, 4 + 14, h + 7, 1, 4 + 4, h + 3, 1], [4 - 4, h - 3, 1, 4 - 4, h + 3, 1, 4 - 14, h + 7, 1, 4 - 14, h - 7, 1]])
	d.knurl("z", 4, h, 21, 24, 6, 14, 1.2, 0.3).still()
	d.z("copper").coil(-34, -18, 5, 1, 6, h + 23)
	d.z("alu").box(-38, -34, h + 17, h + 29, -5, 5, 1).box(-18, -14, h + 17, h + 29, -5, 5, 1)
	O.tube(d, "alu", h, [36, 19, 44, 22, 62, 22], 3, 6, 32, "nickel")
	O.tube(d, "alu", h, [-70, 17, -52, 17, -44, 16], 2.4)
	_s(d, h, [-70, 17], [62, 22], [-56, 0.8])

# ---------------------------------------------------------------- smart

# Screen peek: articulated camera stalk and a tilting tablet.
static func opt_screen_peek_sight(d: Draw) -> void:
	O.base(d, -26, 26, 7, "alu", "bolt", 1)
	d.z("alu").box(-24, 24, 6, 13, -11, 11, 2)
	d.at(-22, 13, 0, 0, 0, 14).z("polymer").box(-4, 3, 0, 42, -30, 30, 2.4)
	_screen(d, -4.2, 27, 4, 38, "glow_green", 5)
	d.home()
	d.z("steel_dark").wire([Vector3(14, 12, 0), Vector3(22, 26, 0), Vector3(34, 34, 4), Vector3(48, 36, 10)], 3.4, 6, 12)
	d.z("polymer").at(58, 37, 14, 0, -30).cx(-12, 10, 10, 0, 0, 2)
	O.lens(d, 10.4, 0, 7, 1); d.home()
	_s(d, 34, [-34, 22], [68, 9])

# Track lock: square brackets framing the front lens, twin tracker eyes.
static func opt_track_lock_sight(d: Draw) -> void:
	var h := 36.0
	O.base(d, -32, 32, 7, "metal", "bolt", 1)
	d.z("metal").box(-38, 30, 7, h + 18, -18, 18, 3)
	O.tube(d, "metal", h, [26, 15, 32, 16, 44, 16], 2.4)
	d.z("paint_red")
	for sy in [1.0, -1.0]:
		for sz in [1.0, -1.0]:
			d.box(40, 46, minf(h + 18 * sy, h + 9 * sy), maxf(h + 18 * sy, h + 9 * sy), minf(20 * sz, 17 * sz), maxf(20 * sz, 17 * sz), 0.5).box(40, 46, minf(h + 20 * sy, h + 17 * sy), maxf(h + 20 * sy, h + 17 * sy), minf(20 * sz, 9 * sz), maxf(20 * sz, 9 * sz), 0.5)
	for s in [1.0, -1.0]:
		d.z("metal").cx(-6, 38, 7, h + 14, 22 * s, 1.4)
		_eye(d, 38, h + 14, 22 * s)
	d.z("steel_dark").rod(Vector3(30, h - 14, 14), Vector3(42, h - 18, 17), 1.6).rod(Vector3(30, h - 14, -14), Vector3(42, h - 18, -17), 1.6).rod(Vector3(30, h + 14, 14), Vector3(42, h + 18, 17), 1.6).rod(Vector3(30, h + 14, -14), Vector3(42, h + 18, -17), 1.6)
	_screen(d, -38.6, 13, h - 11, h + 13, "glow_red", 4)
	_s(d, h, [-40, 15], [46, 17])

static func _eye(d: Draw, x: float, y: float, zz: float) -> void:
	d.z("hole").cx(x - 0.2, x + 0.2, 5, y, zz, 0).z("glow_red").cx(x, x + 0.8, 2.2, y, zz, 0.2)

# Smart hold: slab with a glass heads-up plate standing at 45 degrees.
static func opt_smart_hold_sight(d: Draw) -> void:
	var h := 32.0
	O.base(d, -30, 30, 7, "alu", "bolt", 2)
	d.z("alu").solid([-36, 6, 2, 34, 6, 2, 34, 13, 2, 10, 16, 3, -36, 16, 3], -17, 17, 2.4)
	d.at(4, 16, 0, 0, 0, -24).z("glass").box(-0.8, 0.8, 0, 36, -16, 16, 0.4)
	d.z("glow_green").box(-1.2, -0.9, 16, 16.5, -9, 9, 0).box(-1.2, -0.9, 9, 25, -0.25, 0.25, 0).box(-1.2, -0.9, 12, 12.4, -4, 4, 0).box(-1.2, -0.9, 8, 8.4, -2.4, 2.4, 0)
	d.z("alu").box(-2, 2, 0, 38, -18.4, -15.4, 1).box(-2, 2, 0, 38, 15.4, 18.4, 1).home()
	d.z("hole").box(-30, -8, 15.6, 16.2, -12, 12, 0).z("glow_blue").box(-28, -10, 16, 16.6, -0.8, 0.8, 0)
	d.z("steel_dark").side2(Draw.oblong(-20, 11, 14, 4), 16.6, 18, 0.4)
	_s(d, h, [-10, 16], [14, 16])

# Range readout: twin rangefinder barrels under a dot window, digits on a side panel.
static func opt_range_readout_dot(d: Draw) -> void:
	var h := 42.0
	O.base(d, -28, 28, 7, "metal", "bolt", 1)
	d.z("metal").box(-32, 28, 6, 24, -20, 20, 2.4)
	for s in [1.0, -1.0]:
		d.z("steel_dark").cx(26, 38, 7.4, 15, 11 * s, 1)
		d.z("lens_coat").cx(37.6, 38.6, 5.6, 15, 11 * s, 0.4)
	O.frame(d, "metal", 0, 12, [-16, 22, 2, 16, 22, 2, 16, 56, 6, -16, 56, 6], [-13, 28, 2, 13, 28, 2, 13, 53, 4, -13, 53, 4])
	O.dot(d, 6.8, h, 1)
	d.z("screen").at(-20, 24, 0, 0, 0, 30).box(-9, 9, -1, 1, -15, 15, 0.4).home()
	d.live("350", -4, 11, 20, 1, 8, "glow_red").live("350", -4, 11, 20, -1, 8, "glow_red")
	_s(d, h, [0, 15], [12, 15])

# Wind meter: spinning anemometer cups on a mast over a neat scope.
static func opt_wind_meter_scope(d: Draw) -> void:
	var h := 36.0
	O.base(d, -36, 36, 8, "alu", "bolt", 2)
	O.tube(d, "alu", h, [-84, 18, -62, 18, -54, 15, 44, 15, 56, 20, 84, 20], 2.4)
	O.ring(d, -26, h, 15, 12, "alu"); O.ring(d, 26, h, 15, 12, "alu")
	d.z("alu").box(-12, 12, h + 12, h + 24, -9, 9, 2)
	d.z("steel_bright").cy(0, 0, h + 22, h + 44, 2, 0.4)
	d.move("cups", "rotate", Vector3(0, 1, 0), 360, Vector3.ZERO, [[0.0, 0.0], [1.0, 1.0]])
	d.z("steel_dark").cy(0, 0, h + 42, h + 48, 4, 1)
	for i in 3:
		d.at(0, h + 45, 0, 0, i * 120.0).z("steel_bright").rod(Vector3(2, 0, 0), Vector3(18, 0, 0), 0.9).z("paint_orange").at(0, h + 45, 0, 0, i * 120.0)
		d.ball(22, 0, 0, 5)
	d.home().still()
	O.dial(d, 0, h, 15, "right", 8, 8, "knurl")
	_s(d, h, [-84, 18], [84, 20])

# Profile memory: three memory cards in a rack over a tube sight.
static func opt_profile_memory_dot(d: Draw) -> void:
	var h := 30.0
	O.base(d, -26, 26, 7, "alu", "lever", 1)
	d.z("alu").shell([-15, 10, 5, 15, 10, 5, 15, 46, 6, -15, 46, 6], -28, 28, 2.2, [])
	d.z("glass").sec([-13, 12, 3, 13, 12, 3, 13, 44, 4, -13, 44, 4], 24, 25, 0).sec([-13, 12, 3, 13, 12, 3, 13, 44, 4, -13, 44, 4], -25, -24, 0)
	d.z("alu").box(-22, 22, 45, 50, -11, 11, 1.4)
	for i in 3:
		d.z(["paint_red", "paint_yellow", "paint_blue"][i]).box(-17 + i * 13, -9 + i * 13, 48, 58 - i * 0, -9, 9, 0.6)
		d.z("brass").box(-16 + i * 13, -10 + i * 13, 57.6, 58.4, -7, 7, 0.1)
	O.dot(d, 10, h, 1.0)
	_s(d, h, [-28, 16], [28, 16])

# Fire-unit readout: dashboard with four big status lamps and a small window behind.
static func opt_fire_unit_readout_dot(d: Draw) -> void:
	var h := 42.0
	O.base(d, -30, 30, 7, "metal", "bolt", 2)
	d.z("metal").solid([-34, 6, 2, 32, 6, 2, 32, 20, 2, -18, 20, 2, -34, 10, 2], -24, 24, 2)
	d.at(-26, 15.4, 0, 0, 0, 32)
	for i in 4:
		d.z("steel_dark").cy(0, -16.5 + i * 11, -0.6, 1.6, 4.6, 0.5)
		d.own_group("unit_led_%d" % i).z(["glow_green", "glow_green", "glow_amber", "glow_red"][i]).cy(0, -16.5 + i * 11, 1.2, 2.4, 3.2, 0.6).still()
	d.home()
	O.frame(d, "metal", 4, 16, Draw.gon(0, h, 21, 8, 22.5, 2), Draw.gon(0, h, 17.6, 8, 22.5, 1.4))
	d.box(4, 16, 19, 24, -10, 10, 1)
	O.dot(d, 10.8, h, 1); O.ring_mark(d, 10.8, h, 7, 0.5)
	_s(d, h, [4, 19], [16, 19])

# Lag cam: toy action camera on a ball joint with a blinking tally light.
static func opt_lag_cam_scope(d: Draw) -> void:
	var h := 38.0
	O.base(d, -20, 20, 7, "polymer", "thumb", 1)
	d.z("steel_dark").cy(0, 0, 6, 16, 5, 0.8).ball(0, 18, 0, 7)
	d.z("polymer").box(-22, 20, 22, 56, -24, 24, 4)
	d.z("steel_dark").cx(18, 28, 13, h + 3, -6, 1.4).z("hole").cx(27.8, 28.2, 10, h + 3, -6, 0).z("lens_coat").turn([28, 10, 30, 6, 31, 0], h + 3, -6, 22)
	d.z("nickel").box(19.6, 20.8, 27, 50, 11, 21, 0.4)
	d.z("glow_red").cx(20, 21.4, 1.8, 52, 18, 0.3)
	d.z("paint_red").cy(-4, 14, 55.6, 58.4, 4.4, 0.8)
	_screen(d, -22.6, 19, 27, 51, "glow_blue", 4)
	_s(d, h + 3, [-24, 18], [28, 13])

# Wake on grip: sleeping-eye lid over the window, touch pad on the side.
static func opt_wake_on_grip_sight(d: Draw) -> void:
	var h := 32.0
	O.base(d, -26, 26, 7, "polymer", "bolt", 1)
	d.z("polymer").loft([[-32, 14, 0, 7, 14, 3], [-14, 16, 0, 10, 17, 3], [16, 16, 0, 10, 17, 3], [28, 14, 0, 8, 15, 3]], 3, 5)
	O.frame(d, "polymer", -2, 14, [-19, 16, 6, 19, 16, 6, 19, 50, 16, -19, 50, 16], [-15.6, 21, 5, 15.6, 21, 5, 15.6, 46.6, 12.6, -15.6, 46.6, 12.6])
	d.move("lid", "slide", Vector3(0, 1, 0), 11, Vector3.ZERO, [[0.0, 0.0], [0.2, 1.0], [0.8, 1.0], [1.0, 0.0]]).z("steel_dark").sec([-15, 36, 1, 15, 36, 1, 14, 46, 9, -14, 46, 9], 9, 10.4, 0.3).still()
	for i in 3:
		d.z("copper").side2(Draw.oblong(-18 + i * 8, 15, 12, 3.4, 90), 16.6, 18, 0.5)
	O.dot(d, 6, 30, 0.9, "glow_blue")
	_s(d, h, [-2, 17], [14, 17])

# Heat gauge: brass thermometer dial with a needle and a probe cable to the barrel.
static func opt_heat_gauge_optic(d: Draw) -> void:
	var h := 40.0
	O.base(d, -30, 30, 7, "metal", "bolt", 2)
	d.z("metal").box(-32, 28, 6, 20, -15, 15, 2.4)
	O.frame(d, "metal", 6, 18, O.pane(16, 18, 56, 2, 7), O.pane(13, 24, 53, 1.6, 5))
	d.at(-14, 34, 0, 0, 0, 0).z("brass").cx(-6, 4, 15, 0, 0, 1.6).z("ivory").cx(-6.6, -5.8, 13, 0, 0, 0)
	for i in 9:
		var a := deg_to_rad(-30 + i * 30.0)
		d.z("paint_red" if i > 6 else "steel_dark").box(-7, -6.4, sin(a) * 11 - 0.7, sin(a) * 11 + 0.7, cos(a) * 11 - 0.7, cos(a) * 11 + 0.7, 0)
	d.home()
	d.move("needle", "rotate", Vector3(1, 0, 0), -120, Vector3(-14, 34, 0), [[0.0, 0.0], [0.7, 1.0], [1.0, 0.0]]).z("paint_red").rod(Vector3(-21.4, 34, 0), Vector3(-21.4, 41, -7), 0.7).cx(-22, -20, 2, 34, 0, 0.3).still()
	d.z("metal").box(-18, -10, 18, 24, -5, 5, 1)
	d.z("copper").wire([Vector3(26, 12, 8), Vector3(38, 14, 12), Vector3(48, 6, 14), Vector3(60, 2, 10)], 1.6, 5).cx(58, 70, 2.6, 1.6, 9.6, 0.6)
	O.dot(d, 12, h + 4, 1, "glow_amber")
	_s(d, h, [6, 16], [18, 16])

# ---------------------------------------------------------------- offset

## 45-degree stage to the right: what follows is drawn upright in a frame leaning over by `lean`.
static func _lean(d: Draw, lean := 45.0, up := 6.0) -> void:
	d.at(0, up, 6, lean)

static func opt_canted_mini_dot(d: Draw) -> void:
	O.base(d, -16, 16, 6, "alu", "bolt", 1)
	_lean(d)
	d.z("alu").box(-15, 15, -3, 11, -10, 10, 1.6)
	O.frame(d, "alu", 2, 9, [-12, 9, 2, 12, 9, 2, 12, 34, 8, -12, 34, 8], [-9.8, 14, 1.4, 9.8, 14, 1.4, 9.8, 31.8, 6.4, -9.8, 31.8, 6.4])
	O.dot(d, 5.8, 23, 0.9)
	d.z("steel_dark").screw2(-9, 6, 10, 2)
	d.home()

static func opt_canted_iron_pair(d: Draw) -> void:
	O.base(d, -44, -24, 6, "metal", "bolt", 1); O.base(d, 24, 44, 6, "metal", "bolt", 1)
	_lean(d)
	d.z("metal").box(-41, -27, -3, 12, -8, 8, 1.2).box(27, 41, -3, 12, -6, 6, 1.2)
	d.tube(-36, -32, 8, 2.4, 20, 0, 0.6)
	d.tube(32, 36, 8.4, 7, 20, 0, 0.5).z("glow_green").box(33.4, 34.6, 11, 20.4, -0.7, 0.7, 0.1)
	d.home()
	d.z("steel_dark").rod(Vector3(-28, 4, 8), Vector3(28, 4, 8), 2)

static func opt_side_rail_micro(d: Draw) -> void:
	O.base(d, -15, 15, 6, "alu", "thumb", 1)
	d.z("alu").sec([-8, 5, 1, 12, 5, 1, 34, 9, 3, 34, 15, 2, 10, 12, 3, -8, 10, 1], -12, 12, 1.2)
	d.at(0, 14, 25).shell(d.circ(0, 0, 11, 28), -14, 14, 1.8, [], 12)
	d.z("glass").cx(10.6, 11.4, 9.4, 12, 0, 0).cx(-11.4, -10.6, 9.4, 12, 0, 0)
	d.z("alu").box(-8, 8, -1, 3, -5, 5, 0.8)
	O.dot(d, 6, 12, 0.9)
	d.z("steel_dark").cy(0, 0, 22, 26, 5, 0.8).home()

static func opt_rotating_offset_mount(d: Draw) -> void:
	O.base(d, -20, 20, 7, "metal", "lever", 1)
	d.z("steel_dark").cx(-20, -12, 11, 14, 0, 1).cx(12, 20, 11, 14, 0, 1)
	d.move("turn", "rotate", Vector3(1, 0, 0), 45, Vector3(0, 14, 0), [[0.0, 0.0], [0.4, 1.0], [0.7, 1.0], [1.0, 0.0]])
	d.z("nickel").cx(-12, 12, 12, 14, 0, 1.4)
	d.z("alu").box(-14, 14, 24, 30, -11, 11, 1.4)
	O.frame(d, "alu", 2, 9, O.pane(12, 29, 52, 1.6, 3), O.pane(9.6, 33, 49.6, 1.2, 2))
	O.dot(d, 5.8, 41, 0.9)
	d.z("paint_yellow").at(0, 14, 0, 40).box(-3, 3, 11, 16, -2, 2, 0.6).home().still()

static func opt_fold_down_offset(d: Draw) -> void:
	O.base(d, -18, 18, 6, "alu", "bolt", 1)
	d.z("alu").box(-16, 16, 5, 12, 6, 20, 1.4)
	d.z("steel_bright").cx(-18, 18, 2.6, 12, 19, 0.4)
	d.move("fold", "rotate", Vector3(1, 0, 0), 52, Vector3(0, 12, 19), [[0.0, 0.0], [0.35, 1.0], [0.75, 1.0], [1.0, 0.0]])
	d.at(0, 12, 19, 45).z("alu").box(-12, 12, 0, 6, -5, 5, 1)
	O.frame(d, "alu", -4, 4, Draw.gon(0, 18, 14, 6, 30, 2), Draw.gon(0, 18, 11.4, 6, 30, 1.4))
	O.dot(d, 0.8, 18, 0.9)
	d.home().still()

static func opt_risen_offset_dot(d: Draw) -> void:
	O.base(d, -18, 18, 7, "metal", "bolt", 2)
	d.at(0, 5, 4, 35).z("metal").solid([-15, 0, 1, 15, 0, 1, 10, 30, 2, 14, 38, 2, -14, 38, 2, -10, 30, 2], -5, 5, 1, [[-8, 6, 2, 8, 6, 2, 5, 28, 2, -5, 28, 2]])
	d.z("alu").box(-16, 16, 37, 44, -11, 11, 1.6)
	O.frame(d, "alu", 3, 10, O.pane(12.4, 42, 66, 2, 9), O.pane(10, 46.6, 63.6, 1.6, 7))
	O.dot(d, 6.8, 55, 0.9)
	d.home()

static func opt_switch_side_offset(d: Draw) -> void:
	O.base(d, -20, 20, 7, "alu", "bolt", 2)
	d.z("alu").sec([-8, 6, 1, 8, 6, 1, 26, 22, 3, 21, 29, 3, 0, 14, 4, -21, 29, 3, -26, 22, 3], -12, 12, 1.4)
	for s in [1.0, -1.0]:
		d.z("brass").at(0, 25.4, 23.4 * s, 45 * s).cy(0, 0, -1, 2.4, 5, 0.6).home()
	d.at(0, 25.4, 23.4, 45).z("polymer").box(-14, 14, 2, 9, -10, 10, 1.6)
	O.frame(d, "polymer", 0, 8, [-11, 8, 2, 11, 8, 2, 13, 20, 4, 8, 32, 4, -8, 32, 4, -13, 20, 4], [-8.6, 12, 1.6, 8.6, 12, 1.6, 10.4, 20, 3, 6.4, 29.6, 3, -6.4, 29.6, 3, -10.4, 20, 3])
	O.dot(d, 4.8, 21, 0.9)
	d.home()

static func opt_cant_wake_dot(d: Draw) -> void:
	O.base(d, -17, 17, 6, "polymer", "bolt", 1)
	_lean(d)
	d.z("polymer").loft([[-18, 5, 0, 7, 10, 3], [0, 6, 0, 8, 12, 3], [16, 5, 0, 7, 11, 3]], 2.4, 5)
	O.frame(d, "polymer", 0, 9, [-13, 10, 3, 13, 10, 3, 13, 35, 11, -13, 35, 11], [-10.4, 15, 2, 10.4, 15, 2, 10.4, 32.4, 8.4, -10.4, 32.4, 8.4])
	d.z("glass").side2(Draw.oblong(-9, 5.4, 14, 5), 10.6, 12.4, 0.5)
	d.move("bubble", "slide", Vector3(1, 0, 0), 8, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.8, 0.2], [1.0, 0.0]]).z("glow_amber").side2(d.circ(-13, 5.4, 1.7), 11, 12.8, 0.3).home().still()
	_lean(d)
	O.dot(d, 5, 24, 0.9)
	d.home()

# Piggyback: strap ring that hugs a scope tube below, dot leaning off its shoulder.
static func opt_piggyback_offset(d: Draw) -> void:
	d.z("alu").shell(d.circ(0, 0, 18.6, 32), -8, 8, 3, [], -15)
	d.box(-8, 8, 2, 9, -8, 8, 1.4)
	d.box2(-7, 7, -18, -12, 17, 25, 1).z("steel_dark").cy(0, 21, -11.6, -8, 2.4, 0.4).cy(0, -21, -11.6, -8, 2.4, 0.4)
	d.at(0, 4, 6, 40).z("alu").box(-13, 13, 0, 9, -9, 9, 1.4)
	O.frame(d, "alu", 0, 7, O.pane(11, 8, 30, 1.6, 10), O.pane(8.8, 12, 27.8, 1.4, 8))
	O.dot(d, 3.8, 20, 0.9)
	d.home()
