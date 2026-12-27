extends RefCounted
## Rifle magazines: the Ridge family and the plain catalog ones. See mag_common.gd for the frame they share.

const M := preload("res://scripts/models/mag_common.gd")
const HX := 17.6
const HZ := 15.6

## Point on a body that drops 16 mm straight and then bends forward: [x, y, tilt] at distance s of a body `ln` long.
static func _on(s: float, ln: float, bend: float) -> Vector3:
	if s <= 16.0 or bend < 0.1:
		return Vector3(0, -s, 0)
	var r := (ln - 16.0) / deg_to_rad(bend)
	var a := (s - 16.0) / r
	return Vector3(r * (1.0 - cos(a)), -16.0 - r * sin(a), rad_to_deg(a))

static func _body(d: Draw, zone: String, ln: float, bend: float, hx := HX, hz := HZ, sq := 6.0, from := -1.0) -> void:
	var st := []
	var n := 8
	for i in n + 1:
		var p := _on(lerpf(from, ln, float(i) / n), ln, bend)
		st.append([p.x, p.y, -90.0 + p.z, hx, hz, sq])
	d.z(zone).loft(st, 1.6, 2, 30)

## Moves the pen onto the body at distance s, so local -Y runs down the magazine.
static func _go(d: Draw, s: float, ln: float, bend: float, zz := 0.0) -> Draw:
	var p := _on(s, ln, bend)
	return d.at(p.x, p.y, zz, 0, 0, p.z)

## Long strip that follows the bend on both flanks: x offset, from/to along the body, width, inner and outer z.
static func _strip(d: Draw, zone: String, ln: float, bend: float, x: float, s0: float, s1: float, w: float, z0: float, z1: float) -> void:
	var l := []
	var r := []
	for i in 9:
		var p := _on(lerpf(s0, s1, i / 8.0), ln, bend)
		var u := Vector2.from_angle(deg_to_rad(p.z))
		var a := Vector2(p.x, p.y) + u * (x - w * 0.5)
		var b := Vector2(p.x, p.y) + u * (x + w * 0.5)
		l.append_array([a.x, a.y, 0])
		r = [b.x, b.y, 0] + r
	d.z(zone).side2(l + r, z0, z1, 0.5)

static func _foot(d: Draw, zone: String, ln: float, bend: float, pr: Array, hz: float, ch := 1.4) -> void:
	_go(d, ln, ln, bend).z(zone).solid(pr, -hz, hz, ch).home()

# ---------------------------------------------------------------- Ridge family

static func mag_kestrel_20(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	_body(d, "polymer", 104, 0)
	d.z("hole").side2(Draw.oblong(8, -48, 64, 4, 90), 15.2, 15.8, 0)
	for i in 8:
		d.z("brass").side2(Draw.oblong(8, -22 - i * 7.6, 3.4, 5.4), 15.5, 16.1, 0.3)
	for i in 6:
		d.z("polymer").side2(Draw.oblong(-6, -58 - i * 7, 15, 3), 15, 16.8, 0.6)
	d.text("20", -6, -34, 15.8, 1, 12).text("20", -6, -34, 15.8, -1, 12)
	_foot(d, "steel_dark", 104, 0, [-20, 1, 1, 20, 1, 1, 24, -8, 3, 20, -12, 3, -18, -10, 3], 17.4)

static func mag_kestrel_30(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	_body(d, "polymer", 158, 26)
	for x in [-9.0, 0.0, 9.0]:
		_strip(d, "polymer", 158, 26, x, 22, 132, 4.4, 14.6, 17.2)
	for i in 5:
		_go(d, 40 + i * 20, 158, 26).z("hole").side2(d.circ(4.5, 0, 1.5), 15.2, 15.8, 0).z("brass").side2(d.circ(4.5, 0, 1), 15.5, 16.0, 0).home()
	_go(d, 146, 158, 26).text("30", 0, -3, 15.8, 1, 8).text("30", 0, -3, 15.8, -1, 8).home()
	_foot(d, "steel_dark", 158, 26, [-20, 2, 1, 20, 2, 1, 23, -6, 3, 18, -13, 4, -16, -13, 4, -21, -6, 3], 17.6, 2)

static func mag_hopper_60(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	_body(d, "polymer", 74, 0)
	d.at(2, -124, 0).z("polymer").turn_z([-36, 0, -36, 54, -30, 62, -14, 62, -12, 64, 12, 64, 14, 62, 30, 62, 36, 54, 36, 0], 0, 0, 12)
	for s in [1.0, -1.0]:
		d.at(2, -124, 0, 0, 0 if s > 0 else 180)
		d.z("metal").cz(0, 0, 35, 38.4, 46, 1.2)
		for i in 6:
			d.z("polymer").solid(Draw.oblong(cos(i * TAU / 6) * 29, sin(i * TAU / 6) * 29, 24, 8, i * 60.0), 37, 40.4, 1)
		d.z("steel_dark").cz(0, 0, 38, 43, 14, 1.4).z("paint_orange").cz(0, 0, 42.6, 44, 8, 0.6)
		d.home()
	d.z("hole").at(2, -124, 0).box(-10, 10, 63, 64.6, -4, 4, 0.2).home()
	d.text("60", -2, -52, 15.8, 1, 16).text("60", -2, -52, 15.8, -1, 16)

static func mag_kestrel_coffin50(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 22, 0)
	d.z("metal").sec([-15.6, -14, 1, 15.6, -14, 1, 26, -44, 3, 21, -140, 3, -21, -140, 3, -26, -44, 3], -19, 19, 2.6)
	for s in [1.0, -1.0]:
		d.at(0, -46, 25.6 * s, 3.0 * s, 0 if s > 0 else 180).z("wood").solid([-8, 0, 1, 8, 0, 1, 13, -20, 1, 7, -84, 1, -7, -84, 1, -13, -20, 1], -1.4, 1.6, 0.8)
		d.z("nickel").solid([-1.4, -10, 0, 1.4, -10, 0, 1.4, -20, 0, 6, -20, 0, 6, -23, 0, 1.4, -23, 0, 1.4, -50, 0, -1.4, -50, 0, -1.4, -23, 0, -6, -23, 0, -6, -20, 0, -1.4, -20, 0], 1.4, 2.6, 0.2).home()
	for x in [-14, 14]:
		for zz in [-17, 17]:
			d.z("brass").cy(x, zz, -143, -139, 2.6, 0.6)
	d.z("steel_dark").box(-20.4, 22, -148, -139, -22.4, 22.4, 1.8)

static func mag_kestrel_clear30(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "steel_dark", "r", 5.2)
	for i in 15:
		var p := _on(6 + i * 9.6, 158, 26)
		d.at(p.x, p.y, 0, 0, 0, p.z)
		M.shot(d, -14.4, 0, 3.6 if i % 2 else -3.6, 29.5, 4.9)
		d.home()
	_body(d, "glass", 154, 26, 17.4, 15.2)
	for x in [-16.6, 16.6]:
		var pts := []
		for i in 9:
			var p := _on(i * 19.0, 158, 26)
			var u: Vector2 = Vector2.from_angle(deg_to_rad(p.z)) * float(x)
			pts.append(Vector3(p.x + u.x, p.y + u.y, 0))
		d.z("polymer").wire(pts, 2.6, 2, 6)
	for s in [52.0, 104.0]:
		_go(d, s, 158, 26).z("polymer").plan(Draw.rect(-18.6, 18.6, -16.6, 16.6, 4), -2, 2, 0.6, [Draw.rect(-17, 17, -15, 15, 3)]).home()
	_foot(d, "paint_orange", 158, 26, [-20, 4, 1, 20, 4, 1, 21, -7, 3, -20, -7, 3], 17.6, 1.6)

static func mag_ironside_30(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "steel_bright", "r", 5.2)
	_body(d, "steel_bright", 160, 28, 17.4, 14.6, 9)
	_strip(d, "steel_bright", 160, 28, 0, 8, 146, 13, 13.8, 16.8)
	_strip(d, "metal", 160, 28, 0, 14, 140, 5, 16, 17.2)
	for i in 7:
		for x in [-13.0, 13.0]:
			_go(d, 14 + i * 21, 160, 28).z("nickel").screw2(x, 0, 14.4, 1.3, "pin", 0.7).home()
	_go(d, 6, 160, 28).z("metal").box(-19, 19, -5, 0, -16.4, 16.4, 0.8).home()
	_foot(d, "metal", 160, 28, [-20, 3, 1, 20, 3, 1, 20, -4, 1, -20, -4, 1], 17)
	_go(d, 160, 160, 28).z("steel_dark").box(-8, 8, -5.4, -3, -8, 8, 1).home()

static func mag_grid_30(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	_body(d, "polymer", 156, 24, 17, 14.2)
	for i in 10:
		_go(d, 30 + i * 11.4, 156, 24).z("polymer")
		for j in 3:
			d.side2(Draw.rect(-15.6 + j * 10.8, -6.0 + j * 10.8, -4.4, 4.4, 1), 13.4, 16.6, 1.2)
		d.home()
	d.z("paint_blue").plan(Draw.rect(-20.6, 20.6, -18.6, 18.6, 4), -13, -5, 1.2)
	_foot(d, "rubber", 156, 24, [-20, 2, 2, 20, 2, 2, 22, -9, 4, 0, -12, 4, -20, -9, 4], 18, 2.4)

static func mag_slimline_10(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 34, 0)
	for i in 3:
		d.z("hole").side2(d.circ(-8 + i * 8, -14, 2), 15.2, 15.8, 0).z("brass").side2(d.circ(-8 + i * 8, -14, 1.3), 15.5, 16, 0)
	d.z("polymer").solid([-19, -22, 1, 19, -22, 1, 34, -38, 4, 32, -46, 3, 22, -44, 6, 10, -52, 5, -22, -52, 4, -26, -44, 3], -18, 18, 2.6)
	d.z("rubber")
	for i in 5:
		d.box(-18 + i * 7, -15 + i * 7, -54, -50, -13, 13, 0.6)
	d.text("10", 0, -42, 18, 1, 8).text("10", 0, -42, 18, -1, 8)

static func mag_jungle_pair60(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 150, 24)
	_strip(d, "metal", 150, 24, 0, 14, 40, 14, 15, 16.6)
	# the spare rides alongside, a little lower
	var st := []
	for i in 9:
		var p := _on(i * 18.0, 150, 24)
		st.append([p.x, p.y - 6.0, -90.0 + p.z, HX, HZ, 6.0])
	d.at(0, 0, 36).z("metal").loft(st, 1.6, 2, 30)
	d.plan(Draw.rect(-16.4, 12, -14, 14, 3), -8, -1, 0.6)
	M.shot(d, -13, 0, 2, 28, 5)
	d.home()
	for s in [58.0, 104.0]:
		var p := _on(s, 150, 24)
		d.at(p.x, p.y, 18, 0, 0, p.z).z("paint_orange").plan(Draw.rect(-21, 21, -37, 37, 6), -7, 7, 1.4)
		d.z("steel_dark").cx(-26, 26, 3.4, 0, 0, 0.6).home()
	_foot(d, "steel_dark", 150, 24, [-20, 2, 1, 20, 2, 1, 21, -7, 3, -20, -7, 3], 17)
	var q := _on(144, 150, 24)
	d.at(q.x, q.y - 6, 36, 0, 0, q.z).z("steel_dark").solid([-20, 2, 1, 20, 2, 1, 21, -7, 3, -20, -7, 3], -17, 17, 1.4).home()

static func mag_snail_32(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	_body(d, "polymer", 44, 0)
	d.z("polymer").solid([-17, -20, 2, 17, -20, 2, 17, -72, 6, -17, -72, 6], -24, 15, 2)
	d.at(4, -70, 0).z("metal").turn_z([-66, 0, -66, 32, -61, 38, -26, 38, -21, 32, -21, 0], 0, 0, 40)
	var pts := []
	for i in 40:
		var a := i * 0.42
		pts.append(Vector3(cos(a) * (3 + i * 0.74), sin(a) * (3 + i * 0.74), -66.4))
	d.z("brass").wire(pts, 1.5, 2, 6)
	d.home()
	d.move("crank", "rotate", Vector3(0, 0, 1), -160, Vector3(4, -70, 0), M.RISE).at(4, -70, 0)
	d.z("steel_dark").cz(0, 0, -72, -65, 5, 0.8).solid([-4, 4, 2, 4, 4, 2, 3, -24, 3, -3, -24, 3], -73.4, -70, 0.8).z("paint_red").cz(0, -21, -84, -73, 4, 1).home().still()

static func mag_gripsleeve_40(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	_body(d, "polymer", 186, 30)
	for i in 12:
		_go(d, 62 + i * 7.6, 186, 30).z("rubber").loft([[0, 3, -90, 19, 17.4, 5], [0, -3, -90, 19, 17.4, 5]], 1.6, 1, 24).home()
	_go(d, 40, 186, 30).text("40", 0, -5, 15.8, 1, 12).text("40", 0, -5, 15.8, -1, 12).home()
	_foot(d, "steel_dark", 186, 30, [-20, 2, 1, 20, 2, 1, 21, -8, 3, -20, -8, 3], 17.4)
	_go(d, 186, 186, 30).z("paint_orange").strap([-10, -6, -13, -22, 0, -30, 13, -22, 10, -6], 12, 2.4, 6).home()

static func mag_saddlebag_100(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 128, 0)
	for s in [1.0, -1.0]:
		d.at(0, -98, 0, 0, 0 if s > 0 else 180)
		d.z("metal").turn_z([16, 0, 16, 40, 19, 46, 52, 46, 57, 40, 57, 0], 0, 0, 44)
		d.z("leather").turn_z([24, 45, 24, 47.6, 48, 47.6, 48, 45], 0, 0, 44)
		d.z("leather").solid([-17, -30, 8, 17, -30, 8, 20, 26, 6, -20, 26, 6], 56, 59.4, 1.2)
		d.z("brass").solid(Draw.rect(-7, 7, -21, -9, 2), 59, 61, 0.6, [Draw.rect(-4, 4, -18, -12, 1)])
		for i in 5:
			d.cz(-14 + i * 7, 20, 59, 60.4, 1.6, 0.4)
		d.home()
	d.z("leather").plan(Draw.rect(-19.6, 19.6, -17.6, 17.6, 4), -48, -36, 0.8)
	for x in [-11.0, 11.0]:
		d.box(x - 4, x + 4, -56, -40, -40, 40, 0.8)
	d.z("steel_dark").box(-19, 19, -136, -127, -17, 17, 2)

static func mag_ladder_25(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "alu", "r", 5.2)
	_body(d, "alu", 126, 0, 17.6, 15, 9)
	for i in 5:
		d.z("hole").side2(Draw.oblong(0, -18 - i * 21, 27, 11), 14.6, 15.2, 0)
		for k in 2:
			d.z("brass").side2(Draw.oblong(-3, -15.4 - i * 21 - k * 5.2, 16, 4), 14.8, 16.0, 0.6).z("copper").side2(Draw.oblong(8.6, -15.4 - i * 21 - k * 5.2, 6, 2.8), 14.8, 15.8, 0.4)
	d.z("alu").side2([-17.4, 0, 0, -14.6, 0, 0, -14.6, -124, 0, -17.4, -124, 0], 14.6, 16.4, 0.4).side2([14.6, 0, 0, 17.4, 0, 0, 17.4, -124, 0, 14.6, -124, 0], 14.6, 16.4, 0.4)
	d.z("paint_blue").box(-20, 20, -138, -125, -18, 18, 2)
	for i in 9:
		d.z("steel_dark").side2(Draw.oblong(-16 + i * 4, -131.5, 9, 1.4, 90), 17.4, 18.8, 0.3)

static func mag_crescent_45(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 214, 62, 16.4, 14.6)
	for x in [-17.6, 17.6]:
		_strip(d, "nickel", 214, 62, x, 14, 208, 4, -3, 3)
	_strip(d, "metal", 214, 62, 0, 20, 196, 10, 14, 16)
	_go(d, 58, 214, 62).z("brass").side2([0, 9, 0, 5, 7.4, 0, 8, 3, 0, 8, -3, 0, 5, -7.4, 0, 0, -9, 0, 3, -5, 0, 4, 0, 0, 3, 5, 0], 15.6, 17, 0.3).home()
	_foot(d, "steel_dark", 214, 62, [-20, 2, 1, 20, 2, 1, 17, -9, 4, -16, -9, 4], 16.4, 2)

static func mag_bulkhead_30(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	d.z("metal").plan([-18, -9, 0, -12, -16, 0, 12, -16, 0, 18, -9, 0, 18, 9, 0, 12, 16, 0, -12, 16, 0, -18, 9, 0], -138, 1, 1)
	for i in 5:
		d.z("steel_dark").side2([-12, -24 - i * 21, 0.4, 12, -14 - i * 21, 0.4, 12, -27 - i * 21, 0.4, -12, -37 - i * 21, 0.4], 15.6, 18.2, 1)
		d.z("nickel").screw2(8, -22.4 - i * 21, 18.2, 1.6, "pin", 0.6)
	d.z("steel_dark").solid([-20, -136, 1, 20, -136, 1, 27, -146, 2, 22, -160, 3, -20, -146, 3], -18, 18, 3)
	d.z("paint_yellow").side2(Draw.oblong(-10, -8, 10, 3, 24), 15.4, 16.4, 0.2)

# ---------------------------------------------------------------- catalog

static func mag_banana_curve(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "paint_yellow", 176, 44, 17.2, 15.2, 3.4)
	for x in [-10.0, 9.0]:
		_strip(d, "steel_dark", 176, 44, x, 16, 160, 1.6, 13.4, 15.8)
	_body(d, "metal", 14, 0, 18.2, 16.2, 6)
	_foot(d, "wood", 176, 44, [-15, 3, 2, 15, 3, 2, 9, -16, 4, -7, -17, 4], 12, 3)
	var p := _on(176, 176, 44)
	M.sockets(d, 16, 15, 62, [p.x + 9, p.y - 10, 44], [5, -70])

static func mag_straight_rifle_stick(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "alu", "r", 5.2)
	_body(d, "alu", 136, 0, 17.6, 15, 7)
	d.z("alu").side2([-14, -8, 2, 14, -8, 2, 14, -52, 2, 8, -60, 2, -14, -60, 2], 14.6, 16.4, 0.8)
	for s in [1.0, -1.0]:
		d.checker([-13, -66, 0, 13, -66, 0, 13, -124, 0, -13, -124, 0], 14.8, s, 4.0, 1.4)
	d.z("steel_dark").side2(Draw.oblong(0, -34, 40, 5, 90), 16, 17, 0.4)
	d.z("mark_white")
	for i in 5:
		d.side2(Draw.oblong(8, -18 - i * 8, 5, 1.2), 16.2, 16.7, 0)
	d.z("polymer").solid([-20, -134, 1, 20, -134, 1, 23, -144, 3, -21, -144, 3], -17.4, 17.4, 1.6)
	M.sockets(d, 17.6, 15.6, 62, [0, -144], [0, -90])

static func mag_carbine_short_stack(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	d.z("polymer").solid([-17.6, 1, 1, 17.6, 1, 1, 17.6, -58, 7, 8, -66, 5, -17.6, -56, 5], -15.8, 15.8, 3)
	for i in 4:
		d.z("polymer").at(0, -18 - i * 9.4, 0, 0, 0, 12).side2(Draw.oblong(0, 0, 26 - i * 2, 4), 15, 17.6, 0.8).home()
	d.z("rubber").solid([-19, -48, 3, 19, -52, 3, 19, -61, 8, 8, -69, 6, -19, -59, 6], -17, 17, 2.6)
	M.sockets(d, 17.6, 15.8, 62, [-2, -66, -14], [0, -30])

static func mag_barrel_drum(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 40, 0)
	d.at(0, -98, 0).z("wood").turn_z([-40, 0, -40, 50, -20, 60, 0, 62, 20, 60, 40, 50, 40, 0], 0, 0, 20)
	for zz in [-36.0, -18.0, 18.0, 36.0]:
		var r := 52.4 if absf(zz) > 30 else 61.0
		d.z("steel_dark").turn_z([zz - 4, r - 5, zz - 4, r + 0.6, zz + 4, r + 0.6, zz + 4, r - 5], 0, 0, 32)
	d.home()
	for s in [1.0, -1.0]:
		d.at(0, -98, 0, 0, 0 if s > 0 else 180).z("brass").cz(0, 0, 39, 45, 11, 1.4).z("steel_dark").solid([-20, 3, 2, 20, 3, 2, 20, -3, 2, -20, -3, 2], 44, 48, 1).home()
	M.sockets(d, 17.6, 15.6, 62, [0, -160], [0, -24], false)

static func mag_twin_pod_drum(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	_body(d, "metal", 60, 0)
	d.z("metal").solid([-34, -50, 8, 34, -50, 8, 46, -76, 8, 34, -96, 8, -34, -96, 8, -46, -76, 8], -14, 14, 3)
	for s in [1.0, -1.0]:
		d.at(47.0 * s, -84, 0).z("alu").turn_z([-30, 0, -30, 34, -26, 40, 26, 40, 30, 34, 30, 0], 0, 0, 40)
		for f in [1.0, -1.0]:
			d.at(47.0 * s, -84, 0, 0, 0 if f > 0 else 180).z("steel_dark").cz(0, 0, 29, 32, 28, 1)
			for i in 5:
				var a := i * TAU / 5 + PI / 2
				d.z("hole").cz(cos(a) * 17, sin(a) * 17, 31.4, 32.3, 6, 0).z("brass").cz(cos(a) * 17, sin(a) * 17, 31.8, 33, 4.6, 0.5)
			d.z("paint_green" if s > 0 else "paint_red").cz(0, 0, 31.6, 34, 6, 0.8)
		d.home()
	for f in [1.0, -1.0]:
		d.z("mark_white").text("L-R", 0, -76, 14, f, 7)
	M.sockets(d, 17.6, 15.6, 62, [0, -100], [0, -34], false)
