extends RefCounted
## Bipods stand on an under rail at y=0, so +Y is down once fitted; the big ones hang from an aux socket and are drawn
## the right way up (legs to -Y). Slings hang from the aux socket.

const C := preload("res://scripts/models/opt_common.gd")
const DROP := [[0.0, 0.0], [0.1, 1.0], [0.4, 0.0], [1.0, 0.0]]

## One leg from (x, y, z) to a foot `reach` away, splayed by `out` and raked by `fwd`.
static func _foot(d: Draw, p: Vector3, zone := "rubber") -> void:
	d.z(zone).ball(p.x, p.y, p.z, 5.4)

static func bpd_folding_bipod(d: Draw) -> void:
	C.base(d, -20, 20, 9, "alu", "bolt", 2)
	d.z("alu").box(-12, 12, 8, 20, -20, 20, 2)
	d.z("steel_dark").cx(-14, 14, 4, 15, 17, 0.6).cx(-14, 14, 4, 15, -17, 0.6)
	for s in [1.0, -1.0]:
		d.z("alu").rod(Vector3(0, 16, 17 * s), Vector3(0, 86, 42 * s), 5)
		d.z("steel_bright").rod(Vector3(0, 80, 40 * s), Vector3(0, 146, 63 * s), 3.4)
		d.z("steel_dark").rod(Vector3(0, 80, 39.8 * s), Vector3(0, 88, 42.6 * s), 6.4)
		_foot(d, Vector3(0, 148, 64 * s))

static func bpd_spring_legs(d: Draw) -> void:
	C.base(d, -20, 20, 8, "metal", "bolt", 2)
	d.z("metal").cx(-16, 16, 10, 16, 0, 1.4)
	for s in [1.0, -1.0]:
		var a := Vector3(0, 18, 8 * s)
		var b := Vector3(0, 132, 58 * s)
		d.z("steel_bright").rod(a, b, 3)
		var ang := rad_to_deg(atan2(50.0 * s, 114.0))
		d.z("copper")
		for i in 9:
			var p := a.lerp(b, 0.12 + i * 0.07)
			d.at(p.x, p.y, p.z, ang).turn_y([-1.6, 4.6, 0, 6.4, 1.6, 4.6], 0, 0, 14).home()
		_foot(d, b)

static func bpd_tall_reach_bipod(d: Draw) -> void:
	C.base(d, -22, 22, 9, "metal", "lever", 1)
	d.z("metal").solid([-14, 8, 2, 14, 8, 2, 10, 28, 4, -10, 28, 4], -18, 18, 2)
	for s in [1.0, -1.0]:
		for i in 3:
			var t := i * 0.34
			var a := Vector3(0, 22, 15 * s).lerp(Vector3(-24, 232, 82 * s), t)
			var b := Vector3(0, 22, 15 * s).lerp(Vector3(-24, 232, 82 * s), minf(t + 0.36, 1.0))
			d.z(["metal", "alu", "nickel"][i]).rod(a, b, 5.4 - i * 1.2)
			d.z("paint_orange").rod(b.lerp(a, 0.08), b.lerp(a, 0.0), 6.6 - i * 1.2)
		_foot(d, Vector3(-24, 234, 82.6 * s))
	d.z("fabric").strap([-4, 90, -3, 94, 0, 96], 82, 2, 2)

static func bpd_stub_stand(d: Draw) -> void:
	C.base(d, -26, 26, 8, "polymer", "bolt", 2)
	d.z("polymer").solid([-24, 7, 2, 24, 7, 2, 34, 40, 5, 22, 42, 4, 0, 26, 18, -22, 42, 4, -34, 40, 5], -13, 13, 3)
	d.z("rubber").box(20, 36, 38, 46, -17, 17, 2.4).box(-36, -20, 38, 46, -17, 17, 2.4)

static func bpd_tripod_mount(d: Draw) -> void:
	d.z("metal").box(-22, 22, -10, 0, -16, 16, 2)
	d.z("steel_dark").cy(0, 0, -34, -9, 11, 1).knurl("y", 0, 0, -26, -16, 14, 24, 1, 0.8)
	d.z("metal").turn_y([-50, 14, -48, 20, -38, 20, -34, 13], 0, 0, 30)
	for i in 3:
		var a := deg_to_rad(i * 120.0)
		var f := Vector3(cos(a) * 128, -206, sin(a) * 128)
		var t := Vector3(cos(a) * 14, -42, sin(a) * 14)
		d.z("metal").rod(t, t.lerp(f, 0.6), 7).z("alu").rod(t.lerp(f, 0.55), f, 5)
		d.z("paint_yellow").rod(t.lerp(f, 0.56), t.lerp(f, 0.61), 8.6)
		d.z("steel_bright").rod(Vector3(0, -110, 0), t.lerp(f, 0.42), 2.4)
		d.z("rubber").turn_y([-212, 14, -208, 14, -202, 7], f.x, f.z, 22)
	d.z("steel_bright").cy(0, 0, -122, -48, 4, 0.6).z("steel_dark").ball(0, -112, 0, 8)

static func bpd_swivel_bipod(d: Draw) -> void:
	C.base(d, -20, 20, 8, "metal", "bolt", 2)
	d.z("metal").turn_y([7, 18, 12, 19, 13, 17], 0, 0, 32)
	for i in 13:
		d.z("mark_white").at(0, 0, 0, 0, -60 + i * 10.0).box(17.4, 19.3, 9, 11, -0.4, 0.4, 0).home()
	d.move("pan", "rotate", Vector3(0, 1, 0), 15, Vector3.ZERO, [[0.0, 0.0], [0.25, 1.0], [0.75, -1.0], [1.0, 0.0]])
	d.z("alu").turn_y([13, 17, 22, 17, 25, 13], 0, 0, 30).box(-9, 9, 20, 36, -21, 21, 3)
	for s in [1.0, -1.0]:
		d.z("alu").solid([-7, 26, 3, 7, 26, 3, 5, 96, 2, -5, 96, 2], minf(20 * s, 25 * s), maxf(20 * s, 25 * s), 1)
		d.z("steel_bright").rod(Vector3(0, 60, 23 * s), Vector3(0, 134, 40 * s), 3.6)
		_foot(d, Vector3(0, 136, 40.6 * s))
	d.still()

static func bpd_shield_bipod(d: Draw) -> void:
	d.z("metal").box(-18, 18, -12, 0, -14, 14, 2)
	d.z("metal").solid([14, 26, 2, 19, 26, 2, 24, -60, 1, 19, -62, 1], -10, 10, 1)
	d.at(21, -30, 0, 0, 90, 0).z("metal").solid([-74, -46, 10, 74, -46, 10, 84, 10, 10, 58, 64, 14, 14, 64, 6, 14, 26, 4, -14, 26, 4, -14, 64, 6, -58, 64, 14, -84, 10, 10], -2.6, 2.6, 1.2)
	for v in [Vector2(-60, -32), Vector2(60, -32), Vector2(-66, 8), Vector2(66, 8), Vector2(-46, 50), Vector2(46, 50)]:
		d.z("nickel").screw(v.x, v.y, 2.6, 1, 4, "hex", 2).screw(v.x, v.y, 2.6, -1, 4, "hex", 2)
	d.z("paint_yellow").solid(Draw.oblong(0, -38, 110, 5), 2.5, 3.1, 0).home()
	for s in [1.0, -1.0]:
		d.z("steel_dark").rod(Vector3(0, -8, 10 * s), Vector3(-30, -138, 52 * s), 5)
		_foot(d, Vector3(-30, -140, 52 * s))

static func bpd_canted_bipod(d: Draw) -> void:
	C.base(d, -20, 20, 8, "alu", "bolt", 2)
	d.z("alu").tube(-12, 12, 15, 7, 20, 0, 1.4)
	d.move("cant", "rotate", Vector3(1, 0, 0), 14, Vector3(0, 20, 0), [[0.0, 0.0], [0.25, 1.0], [0.75, -1.0], [1.0, 0.0]])
	d.z("copper").cx(-15, 15, 8, 20, 0, 1)
	d.z("steel_dark").knurl("x", 20, 0, 14, 22, 10, 18, 1, 0.8)
	d.z("metal").box(-8, 8, 28, 40, -24, 24, 3)
	d.rod(Vector3(0, 36, 20), Vector3(0, 116, 52), 4.6).rod(Vector3(0, 36, -20), Vector3(0, 142, -52), 4.6)
	d.z("paint_orange").rod(Vector3(0, 70, 33.6), Vector3(0, 76, 36), 6.4).rod(Vector3(0, 90, -36.4), Vector3(0, 96, -38.2), 6.4)
	d.z("rubber").at(0, 118, 53, -22).box(-14, 14, 0, 5, -9, 9, 1.6).home().at(0, 144, -52.6, 18).box(-14, 14, 0, 5, -9, 9, 1.6).home()
	d.still()

# ---------------------------------------------------------------- slings: hang from y=0

static func _hook(d: Draw, x := 0.0, zone := "steel_bright") -> void:
	d.z("steel_dark").cy(x, 0, -8, 0, 5, 0.8)
	d.z(zone).wire([Vector3(x, -6, 0), Vector3(x - 7, -12, 0), Vector3(x - 7, -22, 0), Vector3(x, -27, 0), Vector3(x + 7, -22, 0), Vector3(x + 7, -12, 0), Vector3(x, -6, 0)], 1.9, 4)

## Webbing along a side-view path, w wide.
static func _web(d: Draw, zone: String, path: Array, w: float, t := 2.4, sub := 7) -> void:
	d.z(zone).strap(path, w, t, sub)

static func sln_single_point_sling(d: Draw) -> void:
	_hook(d)
	_web(d, "fabric", [0, -24, -14, -60, -52, -108, -30, -168, 28, -172, 44, -116, 12, -62, 2, -24], 20)
	d.z("steel_dark").box(-9, 9, -58, -46, -12, 12, 2)

static func sln_two_point_sling(d: Draw) -> void:
	_hook(d)
	_web(d, "fabric", [0, -24, 18, -44, 80, -74, 170, -78, 250, -50, 268, -30], 26)
	d.z("steel_bright").box(96, 108, -79, -74, -16, 16, 1).box(196, 208, -72, -66, -16, 16, 1)
	d.z("steel_dark").wire([Vector3(268, -32, -12), Vector3(272, -18, -12), Vector3(272, -18, 12), Vector3(268, -32, 12)], 2, 3)

static func sln_haul_sling(d: Draw) -> void:
	_hook(d, 0, "brass")
	_web(d, "leather", [0, -24, 16, -50, 60, -82], 22, 3)
	d.z("leather").loft([[46, -74, -32, 5, 18, 3], [80, -92, -18, 8, 34, 2.8], [140, -100, 0, 9, 38, 2.8], [200, -92, 18, 8, 34, 2.8], [234, -74, 32, 5, 18, 3]], 4, 6)
	_web(d, "leather", [220, -82, 262, -52, 276, -28], 22, 3)
	d.z("brass").box(250, 262, -58, -50, -14, 14, 1)

static func sln_bungee_sling(d: Draw) -> void:
	_hook(d, 0, "paint_orange")
	var pts := []
	for i in 40:
		var f := i / 39.0
		var a := i * 1.5
		pts.append(Vector3(f * 20 - sin(f * PI) * 50 + cos(a) * 7, -26 - f * 118, sin(a) * 7))
	d.z("paint_orange").wire(pts, 2.4, 2, 7)
	_web(d, "fabric", [20, -142, -6, -168, 18, -204, 58, -196, 62, -160, 34, -140, 20, -142], 18)
	d.z("steel_dark").box(10, 32, -148, -136, -11, 11, 2)

static func sln_battle_sling(d: Draw) -> void:
	_hook(d, 0, "steel_dark")
	_web(d, "steel_dark", [0, -24, 22, -58, 96, -92, 188, -86, 250, -44, 262, -26], 34, 3.6)
	d.z("metal")
	for i in 5:
		d.box(70 + i * 26, 74 + i * 26, -96, -86 + absf(i - 2), -19, 19, 1)
	d.z("fabric").box(108, 150, -116, -94, -15, 15, 3).z("paint_red").box(124, 134, -112, -100, 14.6, 16.4, 0.6)

static func sln_competition_sling(d: Draw) -> void:
	_hook(d, 0, "nickel")
	_web(d, "paint_blue", [0, -24, 24, -48, 96, -70, 150, -68], 24)
	_web(d, "paint_blue", [150, -68, 178, -52, 214, -56, 222, -96, 196, -124, 160, -112, 150, -68], 30, 3)
	d.z("nickel").box(142, 156, -76, -60, -17, 17, 1.4)
	d.z("nickel").box(52, 64, -66, -56, -15, 15, 1.4)

static func sln_silent_sling(d: Draw) -> void:
	d.z("rubber").loft([[0, 0, -90, 5, 5, 2], [0, -10, -90, 8, 8, 2], [0, -22, -90, 8, 8, 2], [0, -30, -90, 5, 5, 2]], 2, 3)
	var pts := []
	for i in 9:
		var a := i * TAU / 8
		pts.append(Vector3(sin(a) * 46 + 6, -96 + cos(a) * 68, 0))
	d.z("rubber").wire(pts, 5.4, 6, 14)
	d.z("fabric").wire([pts[2] + Vector3(1, 0, 0), pts[3] + Vector3(1, 0, 0), pts[4], pts[5]], 8.4, 6, 16)

static func sln_pack_link_sling(d: Draw) -> void:
	d.z("metal").box(-16, 16, -6, 0, -12, 12, 1.4)
	d.z("steel_dark").plan([-22, -16, 4, 22, -16, 4, 22, 16, 4, -22, 16, 4], -12, -6, 1.4)
	d.z("paint_orange").box(-26, -20, -11, -7, -9, 9, 1)
	for s in [1.0, -1.0]:
		d.at(0, 0, 12 * s)
		_web(d, "fabric", [-14, -11, -22, -44, -16, -100, 0, -148], 11)
		d.home()
	d.z("alu").solid([-10, -140, 4, 14, -140, 4, 18, -176, 6, -14, -176, 6], -24, 24, 2, [Draw.oblong(2, -160, 14, 8)])
	d.z("steel_dark").box(-22, -10, -70, -58, -20, 20, 2)
