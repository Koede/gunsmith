class_name MagCommon
extends RefCounted
## Pieces shared by the magazines. Mount is the mouth of the well at y=0: the tower goes up into the gun, the body hangs down,
## +X is the bullet end. Sidearm grips hide everything down to y=-70. Every body shape is drawn in the part's own function.
## Sockets are sized for a 36 x 24 mm floor plate and scaled to the magazine.

const RISE := [[0.0, 0.0], [0.3, 0.0], [0.5, 1.0], [0.6, 1.0], [0.7, 0.0], [1.0, 0.0]]

## One cartridge pointing +X from its rim at x0. kind: "r" bottleneck, "p" straight and blunt, "s" shell.
static func shot(d: Draw, x0: float, y: float, zz: float, ln: float, r: float, kind := "r", tip := "copper", hull := "brass") -> void:
	match kind:
		"r":
			d.z(hull).turn([x0, 0, x0, r, x0 + 1, r, x0 + 1.4, r * 0.84, x0 + 2.2, r * 0.84, x0 + 2.6, r, x0 + ln * 0.6, r * 0.94, x0 + ln * 0.68, r * 0.62, x0 + ln * 0.76, r * 0.6, x0 + ln * 0.76, 0], y, zz, 10)
			d.z(tip).turn([x0 + ln * 0.75, r * 0.56, x0 + ln * 0.88, r * 0.42, x0 + ln, 0.3], y, zz, 9)
		"p":
			d.z(hull).turn([x0, 0, x0, r, x0 + 1, r, x0 + 1.4, r * 0.84, x0 + 2.2, r * 0.84, x0 + 2.6, r, x0 + ln * 0.68, r * 0.98, x0 + ln * 0.68, 0], y, zz, 10)
			d.z(tip).turn([x0 + ln * 0.66, r * 0.94, x0 + ln * 0.84, r * 0.8, x0 + ln * 0.96, r * 0.4, x0 + ln, 0], y, zz, 9)
		_:
			d.z("brass").turn([x0, 0, x0, r * 1.08, x0 + 1.6, r * 1.08, x0 + 1.8, r, x0 + ln * 0.24, r, x0 + ln * 0.24, 0], y, zz, 11)
			d.z(tip).turn([x0 + ln * 0.23, r * 0.97, x0 + ln * 0.97, r * 0.97, x0 + ln, r * 0.7, x0 + ln - 1, 0], y, zz, 11)

## Neck that goes up the well, with feed lips and the top rounds, which rise as the action takes them.
static func tower(d: Draw, hx: float, hz: float, top: float, zone := "metal", kind := "r", r := 4.6, columns := 2) -> void:
	d.z(zone).plan([-hx, -hz, 3, hx, -hz, 4, hx, hz, 4, -hx, hz, 3], -3, top - 7, 0.6)
	d.z("hole").box(-hx + 2, hx - 2, top - 7.4, top - 6.6, -hz + 2, hz - 2, 0)
	d.z(zone)
	for s in [1.0, -1.0]:
		var a: float = hz * s
		var b: float = (hz - 1.8) * s
		d.box(-hx + 0.4, hx - 6, top - 8, top - 1.4, minf(a, b), maxf(a, b), 0.4)
		var c: float = (hz - 0.4) * s
		var e: float = (hz - 4.4) * s
		d.box(-hx + 0.4, hx * 0.3, top - 2.4, top - 0.8, minf(c, e), maxf(c, e), 0.4)
	d.box(-hx, -hx + 2, top - 8, top - 3, -hz + 0.6, hz - 0.6, 0.4)
	d.move("rounds", "slide", Vector3(0, 1, 0), 5, Vector3.ZERO, RISE)
	var ln := hx * 2 - 4.6
	if columns == 1:
		shot(d, -hx + 2.2, top - 4.4, 0, ln, minf(r, hz - 2.4), kind)
	else:
		shot(d, -hx + 2.2, top - 4.0, r * 0.62, ln, r, kind)
		shot(d, -hx + 2.2, top - 7.6, -r * 0.7, ln, r, kind)
	d.still()

## Straight or curved shell going down: stations are [x, y, dir, half length, half width, squareness].
static func shell(d: Draw, zone: String, st: Array, ends := 1.6, sub := 4, segs := 30) -> void:
	d.z(zone).loft(st, ends, sub, segs)

static func straight(d: Draw, zone: String, hx: float, hz: float, y1: float, sq := 5.0, y0 := 1.0) -> void:
	d.z(zone).loft([[0, y0, -90, hx, hz, sq], [0, y1, -90, hx, hz, sq]], 1.4, 1, 32)

## o: hx, hz, top, floor [x, y, tilt], and optionally side [x, y] for the clip-on accessory.
static func sockets(d: Draw, hx: float, hz: float, top: float, fl: Array, side: Array = [0, -30], base := true) -> void:
	if base:
		d.slot("base", fl[0], fl[1], 0, 0, 0, fl[2] if fl.size() > 2 else 0.0, Vector3((hx + 1.2) / 18.0, 1, (hz + 1.0) / 12.0))
	d.slot("follower", 0, top - 11, 0, 0, 0, 0, Vector3((hx - 2.0) / 15.0, 1, (hz - 1.6) / 10.0))
	d.slot("spring", 0, top - 24, 0, 0, 0, 0, Vector3((hx - 3.0) / 13.0, clampf((top - 24 - float(fl[1])) / 80.0, 0.4, 2.0), (hz - 2.0) / 8.0))
	d.slot("catch", -hx, -9, 0)
	d.slot("acc", side[0], side[1], hz)

## Fire-unit feeds have no such sockets; a loader sits at the back of a cylinder (axis along X, pushing forward).
static func loader(d: Draw, x: float, y: float, rz := 0.0, scale := 1.0) -> void:
	d.slot("loader", x, y, 0, 0, 0, rz, Vector3.ONE * scale)

## A row of small ribs or slots (from Draw.grooves), optionally on both flanks.
static func ribs(d: Draw, zone: String, list: Array, z0: float, z1: float, both := true) -> Draw:
	d.z(zone)
	for g in list:
		if both:
			d.side2(g, z0, z1, 0.2)
		else:
			d.solid(g, z0, z1, 0.1)
	return d
