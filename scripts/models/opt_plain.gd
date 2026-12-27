extends RefCounted
## Everyday sights that quick-fill reaches for first. See opt_common.gd and opt_irons.gd.

const O := preload("res://scripts/models/opt_common.gd")
const I := preload("res://scripts/models/opt_irons.gd")

# Post front: a sturdy A-shaped tower with rounded ears round a square post.
static func opt_post_front(d: Draw) -> void:
	I._foot(d, "metal", -15, 13, 5, 9)
	d.z("metal").solid([-13, 4, 2, 10, 4, 2, 5, 17, 3, -5, 17, 3], -5, 5, 1, [[-6, 6.6, 1, 4, 6.6, 1, 1, 13, 1, -3, 13, 1]])
	for s in [1.0, -1.0]:
		d.z("metal").at(0, 0, 0).sec([4 * s, 14, 1, 7 * s, 16, 2, 8.6 * s, 24, 3, 6.4 * s, 30, 1.4, 5 * s, 29, 1, 5.8 * s, 23, 2, 4 * s, 18, 1] if s > 0 else [-4, 18, 1, -5.8, 23, 2, -5, 29, 1, -6.4, 30, 1.4, -8.6, 24, 3, -7, 16, 2, -4, 14, 1], -4.4, 4.4, 0.8).home()
	d.z("steel_dark").cy(0, 0, 16, 19, 3, 0.4).box(-1.2, 1.2, 18, 25.4, -1.2, 1.2, 0.2)
	d.z("mark_white").box(-1.5, -1.1, 21, 25, -0.7, 0.7, 0)

# Notch flip rear: folding leaf on a spring hinge, square notch with two white dots.
static func opt_flip_rear(d: Draw) -> void:
	I._foot(d, "metal", -14, 14, 6, 12)
	d.z("steel_dark").cz(4, 6, -12.6, 12.6, 3.2, 0.5)
	d.move("leaf", "rotate", Vector3(0, 0, 1), -86, Vector3(4, 6, 0), I.FOLD)
	d.z("metal").sec([-10, 5, 1.4, 10, 5, 1.4, 11, 14, 2, 10, 22, 2, 3, 22, 0.6, 2, 15.4, 0.6, -2, 15.4, 0.6, -3, 22, 0.6, -10, 22, 2, -11, 14, 2], 1.6, 6.4, 0.8)
	d.z("mark_white").cx(1.2, 1.7, 1.5, 17.4, 6.4).cx(1.2, 1.7, 1.5, 17.4, -6.4)
	d.still().z("steel_dark").knurl("z", -7, 5, 11, 16, 4, 16, 0.6, 0.5)

# Plain U-notch fixed block with stepped anti-glare face.
static func opt_notch_rear(d: Draw) -> void:
	I._foot(d, "metal", -13, 12, 5, 11)
	d.z("metal").solid([-11, 4, 1, 10, 4, 1, 3, 11, 5, 1, 19, 1, -5, 19, 1, -7, 10, 2], -10, 10, 1, [], [])
	d.z("hole").cx(-7.4, 3, 2.6, 17, 0, 0).box(-7.4, 3, 17, 19.3, -2.6, 2.6, 0)
	for i in 5:
		d.z("steel_dark").box(-8.2 + i * 0.5, -6.6 + i * 0.5, 7 + i * 1.8, 7.8 + i * 1.8, -8.6, 8.6, 0.1)

# Plain thin post on a sloped ramp.
static func opt_blade_post(d: Draw) -> void:
	I._foot(d, "metal", -16, 12, 4, 7)
	d.z("metal").solid([-15, 3.4, 1, 10, 3.4, 1, 8, 10, 2, 1, 11, 2], -4, 4, 0.8)
	d.z("nickel").solid([0, 9, 0.4, 7, 9, 0.4, 4.4, 24, 0.5, 1.6, 24, 0.5], -1.3, 1.3, 0.3)
	for i in 5:
		d.z("steel_dark").box(-11 + i * 2.6, -9.6 + i * 2.6, 4.4 + i * 1.2, 5.8 + i * 1.2, -3.4, 3.4, 0.1)

# Marathon tube dot: long smooth unity tube, a big cell cap on the side, blue lens band.
static func opt_brightview_tube_dot(d: Draw) -> void:
	var h := 32.0
	O.base(d, -20, 20, 8, "alu", "thumb", 1)
	O.tube(d, "metal", h, [-46, 18, -38, 18, -36, 16, 30, 16, 33, 18.4, 46, 18.4], 2)
	O.ring(d, 0, h, 16, 26, "alu", "slab")
	d.z("rubber").tube(-50, -42, 19, 16, h, 0, 1).tube(42, 50, 19.4, 16.4, h, 0, 1)
	O.dial(d, 0, h, 18, "up", 6.4, 6, "cap"); O.dial(d, -22, h, 16, "up", 5, 4, "low")
	d.at(24, h, 0, -90).z("brass").cy(0, 0, 12, 24, 8.4, 1).z("steel_dark").knurl("y", 0, 0, 22, 27, 9, 24, 0.8, 0.8).home()
	d.z("paint_blue").tube(35, 38, 18.9, 17, h)
	O.dot(d, 0, h)
	O.sockets(d, [0, h, 1.3], [50, h, 18.4], [-50, h, 18])

# True-one variable: straight 34 mm tube, no bell at all, bright "1X" ring and a flat-topped cantilever.
static func opt_true_one_variable(d: Draw) -> void:
	var h := 38.0
	O.base(d, -34, 30, 9, "alu", "lever", 2)
	d.z("alu").solid([-34, 7, 1, 30, 7, 1, 72, 13, 3, 72, 20, 2, -34, 20, 2], -11, 11, 1.4, [Draw.oblong(-2, 13.6, 34, 5), Draw.oblong(44, 14.6, 22, 4, 4)])
	O.tube(d, "metal", h, [-118, 21, -92, 21, -84, 17.4, 112, 17.4, 114, 18.4, 122, 18.4], 2.2)
	O.ring(d, -24, h, 17.4, 16, "alu", "split"); O.ring(d, 58, h, 17.4, 16, "alu", "split")
	O.zoom(d, -84, 18, h, 19.6, 16, 40)
	d.z("mark_white").text("1X", -108, h - 5, 21, 1, 10).text("1X", -108, h - 5, 21, -1, 10)
	O.dial(d, 16, h, 17.4, "up", 9, 12, "marked"); O.dial(d, 16, h, 17.4, "right", 9, 12, "marked")
	O.dial(d, 16, h, 17.4, "left", 10, 8, "knurl")
	d.z("nickel").tube(98, 102, 18, 16.6, h)
	O.sockets(d, [-60, h, 1.2], [122, h, 18.4], [-118, h, 21], [86, h + 17.4])

# Steady tube: honest medium scope with fat rings and a rubber-armoured middle.
static func opt_steady_tube(d: Draw) -> void:
	var h := 36.0
	O.base(d, -56, -32, 8, "metal"); O.base(d, 28, 52, 8, "metal")
	O.tube(d, "metal", h, [-108, 19, -78, 19, -68, 14, 56, 14, 74, 21, 108, 21], 2.4)
	O.ring(d, -44, h, 14, 18, "metal", "split"); O.ring(d, 40, h, 14, 18, "metal", "split")
	d.z("rubber").sec(Draw.gon(0, h, 19, 8, 22.5, 3), -26, 22, 3, [d.circ(0, h, 13.6, 20)])
	O.dial(d, -2, h, 18, "up", 9, 9, "cap", "nickel"); O.dial(d, -2, h, 18, "right", 9, 9, "cap", "nickel")
	d.z("paint_green").tube(78, 82, 21.6, 20, h).tube(-86, -82, 19.6, 18, h)
	O.sockets(d, [-60, h, 1.0], [108, h, 21], [-108, h, 19], [62, h + 17])
