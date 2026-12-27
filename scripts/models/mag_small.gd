extends RefCounted
## Floor plates, followers, springs, catches, loaders and well adapters. See mag_common.gd for the sockets.
## Plates hang from y=0 (a 36 x 24 mm floor). Followers and springs hang from y=0 inside the body. Catches sit on the back wall and
## reach out to -X. Loaders stand on their dock along +Y. Adapters fill the mouth of a well and offer a new one below.

const M := preload("res://scripts/models/mag_common.gd")

static func _pl(x0: float, x1: float, zz: float, r := 4.0) -> Array:
	return [x0, -zz, r, x1, -zz, r, x1, zz, r, x0, zz, r]

# ---------------------------------------------------------------- floor plates

static func mag_flush_plate(d: Draw) -> void:
	d.z("metal").plan(_pl(-18.4, 18.4, 12.4), -3.6, 0.4, 1.0)
	d.z("steel_dark").at(0, -3.6, 0).plan([-12, -7, 3, 12, -7, 3, 12, 7, 3, -12, 7, 3], -0.8, 0, 0.3).home()
	d.z("steel_bright").cy(0, 0, -5.2, -4, 2.4, 0.4)

static func mag_extender_plate(d: Draw) -> void:
	d.z("metal").loft([[0, 1, -90, 18.6, 12.6, 6], [0, -8, -90, 18.6, 12.6, 6], [2, -30, -84, 20, 13.4, 5], [4, -40, -80, 20, 13.4, 5]], 2.4, 4)
	d.z("paint_orange").box(-19, 19, -4.4, -2, -13, 13, 0.4)
	d.z("steel_dark")
	for i in 4:
		d.side2(Draw.oblong(-9 + i * 7.4, -24, 18, 2.6, 96), 12.6, 14, 0.5)
	d.text("+2", 0, -11, 12.7, 1, 4).text("+2", 0, -11, 12.7, -1, 4)

static func mag_fold_out_extender(d: Draw) -> void:
	d.z("metal").plan(_pl(-18.4, 18.4, 12.4), -7, 0.4, 1.0)
	d.z("steel_bright").cz(19, -8, -11, 11, 3.6, 0.6)
	d.move("flap", "rotate", Vector3(0, 0, 1), -30, Vector3(19, -8, 0), M.RISE)
	d.at(19, -8, 0, 0, 0, 26).z("alu").solid([-40, -14, 5, -4, -14, 5, 2, -3, 2, -2, 0, 1, -40, 0, 1], -11.6, 11.6, 1.6, [], [[Draw.oblong(-22, -7, 24, 5), 1.2, ""]], [[Draw.oblong(-22, -7, 24, 5), 1.2, ""]])
	d.home().z("steel_dark").wire([Vector3(-12, -7, 0), Vector3(-14, -13, 0), Vector3(-10, -16, 0), Vector3(-16, -22, 0)], 1.2, 3).still()

static func mag_grip_extension_plate(d: Draw) -> void:
	d.z("polymer").loft([[0, 1, -90, 18.6, 12.6, 5], [1, -8, -88, 18, 13, 4], [6, -20, -70, 17, 13, 3], [18, -30, -44, 12, 11, 2.4], [28, -34, -14, 6, 8, 2]], 2.4, 5)
	d.z("rubber")
	for i in 4:
		d.at(20 + i * 1.6 - 4, -9 - i * 5, 0, 0, 0, 20 + i * 12).box(-2, 2.6, -1.4, 1.4, -11, 11, 0.9).home()

static func mag_rubber_bumper_plate(d: Draw) -> void:
	d.z("metal").plan(_pl(-18.4, 18.4, 12.4), -2.4, 0.4, 0.6)
	d.z("rubber").loft([[1, -2, -90, 21, 15, 4], [1, -10, -90, 23, 17, 3.4], [1, -17, -90, 21, 15, 3.4]], 3.4, 3)
	d.z("steel_dark")
	for i in 3:
		d.side2(Draw.oblong(-11 + i * 12, -10, 9, 3.4, 90), 15.6, 17.2, 0.5)

static func mag_quick_release_plate(d: Draw) -> void:
	d.z("alu").plan(_pl(-18.4, 18.4, 12.4), -7, 0.4, 1.0)
	d.z("steel_dark").box(-16, 16, -9, -6, -13.4, 13.4, 1)
	d.move("tabs", "slide", Vector3(0, -1, 0), 3, Vector3.ZERO, M.RISE).z("paint_red")
	d.solid([-8, -2, 2, 8, -2, 2, 11, -12, 3, -11, -12, 3], 12.6, 16.6, 1.2).solid([-8, -2, 2, 8, -2, 2, 11, -12, 3, -11, -12, 3], -16.6, -12.6, 1.2).still()
	d.z("mark_white").side2([-4, -5, 0, 4, -5, 0, 0, -10, 0], 16.4, 17, 0)

static func mag_spring_ejector_plate(d: Draw) -> void:
	d.z("metal").plan(_pl(-18.4, 18.4, 12.4), -3, 0.4, 0.8).plan(_pl(-18.4, 18.4, 12.4), -21, -17, 1)
	for x in [-10, 10]:
		var pts := []
		for i in 31:
			var a := i * TAU / 6.0
			pts.append(Vector3(x + cos(a) * 6, -3 - i * 0.47, sin(a) * 6))
		d.z("steel_bright").wire(pts, 1.1, 2, 7)
		d.z("steel_dark").cy(x, 0, -17, -3, 2.4)

static func mag_weighted_tungsten_plate(d: Draw) -> void:
	d.z("nickel").solid([-19, 0.4, 1, 19, 0.4, 1, 24, -14, 3, 18, -26, 5, -14, -26, 5, -21, -14, 3], -14, 14, 3)
	d.z("steel_dark").text("W", 0, -19, 14, 1, 11, "steel_dark").text("W", 0, -19, 14, -1, 11, "steel_dark")
	d.z("brass").cy(-9, 0, -28, -25, 4.4, 0.6).cy(10, 0, -28, -25, 4.4, 0.6)

static func mag_pull_tab_plate(d: Draw) -> void:
	d.z("polymer").plan(_pl(-18.4, 18.4, 12.4), -7, 0.4, 1.4)
	d.z("fabric").strap([-9, -5, -12, -22, -5, -40, 5, -40, 12, -22, 9, -5], 15, 3, 5)
	d.z("paint_orange").box(-5, 5, -43, -37, -8.6, 8.6, 1.4)
	d.z("steel_bright").rod(Vector3(-10, -7, -9), Vector3(-10, -7, 9), 1.8).rod(Vector3(10, -7, -9), Vector3(10, -7, 9), 1.8)

static func mag_rail_plate(d: Draw) -> void:
	d.z("alu").plan(_pl(-18.4, 18.4, 12.4), -7, 0.4, 1.0)
	d.at(0, 0, 0, 180).z("metal").rail(-20, 20, 6.8).home()
	d.slot("rail_mag", 0, -12.4, 0, 180)
	d.z("steel_dark").screw2(-12, -3, 12.4, 1.8).screw2(12, -3, 12.4, 1.8)

static func mag_hex_plate(d: Draw) -> void:
	d.z("polymer").plan(_pl(-18.4, 18.4, 12.4), -3, 0.4, 0.8)
	d.plan(Draw.gon(0, 0, 21, 6, 0, 3), -13, -2, 3.4)
	d.z("steel_dark").plan(Draw.gon(0, 0, 11, 6, 0, 1), -14.2, -12, 0.6)
	d.z("brass").cy(0, 0, -15, -13, 3.4, 0.5)

static func mag_magnetic_seat_plate(d: Draw) -> void:
	d.z("metal").plan(_pl(-18.4, 18.4, 12.4), -5, 0.4, 1.0)
	for x in [-9.4, 9.4]:
		d.z("steel_bright").cy(x, 0, -11, -4, 8, 1).z("paint_red" if x < 0 else "paint_blue").cy(x, 0, -12, -10.4, 5.4, 0.5)
	d.z("steel_dark").box(-2.4, 2.4, -9, -4, -12, 12, 0.8)

# ---------------------------------------------------------------- followers

static func _fol(d: Draw, zone: String, slope := 2.0, skirt := 14.0) -> void:
	d.z(zone).solid([-14.6, 0, 2, 14.6, slope, 3, 14.6, -skirt, 2, 9, -skirt, 1, 7, -6, 3, -7, -6, 3, -9, -skirt, 1, -14.6, -skirt, 2], -9.6, 9.6, 1.0)

static func mag_fol_standard(d: Draw) -> void:
	_fol(d, "paint_orange")
	d.z("paint_orange").cx(-12, 13, 4.4, 0.4, -3, 1)

static func mag_fol_tilt_resist(d: Draw) -> void:
	d.z("paint_green").solid([-14.6, 0, 2, 14.6, 2, 3, 14.6, -30, 3, 10, -30, 2, 9, -8, 4, -9, -8, 4, -10, -30, 2, -14.6, -30, 3], -9.6, 9.6, 1.0)
	d.z("steel_dark")
	for y in [-14, -22]:
		d.box(-15.2, -9, y - 1.4, y + 1.4, -7, 7, 0.4).box(9, 15.2, y - 1.4, y + 1.4, -7, 7, 0.4)

static func mag_fol_roller(d: Draw) -> void:
	_fol(d, "nickel", 1.0, 16)
	d.z("steel_bright")
	for x in [-14.6, 14.6]:
		for y in [-4, -12]:
			d.cz(x, y, -7, 7, 2.6, 0.5)
	d.z("steel_dark").cz(0, -1, -10.4, 10.4, 3.2, 0.5)

static func mag_fol_self_lubricating(d: Draw) -> void:
	_fol(d, "copper", 2.0, 14)
	for i in 5:
		d.z("steel_dark").side2(d.circ(-10 + i * 5, -2.4, 1.4), 9.2, 9.9, 0)
	d.z("paint_yellow").box(-10, 10, 1, 2.6, -4, 4, 0.7)

static func mag_fol_hold_open(d: Draw) -> void:
	_fol(d, "metal", 0.0, 14)
	d.z("paint_red").solid([-14.6, -4, 1, -14.6, 9, 2, -8, 9, 2, -4, 0, 2, -4, -4, 1], 3, 9.6, 0.8)
	d.z("steel_bright").box(-14, -8, 8.4, 9.4, 3.6, 9, 0.2)

static func mag_fol_silent(d: Draw) -> void:
	_fol(d, "steel_dark", 1.0, 14)
	d.z("rubber").loft([[-13, 2, 0, 3, 8, 2.4], [0, 2.6, 0, 3.4, 8.6, 2.4], [13, 3, 0, 3, 8, 2.4]], 2, 4)
	d.box(-15.2, 15.2, -13, -10, -10.2, 10.2, 1.2)

static func mag_fol_weighted(d: Draw) -> void:
	d.z("nickel").solid([-14.6, 0, 2, 14.6, 2, 3, 14.6, -20, 5, -14.6, -20, 5], -9.6, 9.6, 1.6)
	d.z("steel_dark").cz(-6, -9, -10, 10, 4.4, 0.4).cz(6, -9, -10, 10, 4.4, 0.4)

static func mag_fol_glow(d: Draw) -> void:
	_fol(d, "polymer", 1.0, 14)
	d.z("glow_green").solid([-14, 0.6, 1, 14, 1.6, 2, 13, 4.4, 2, -13, 3.4, 1.6], -8.6, 8.6, 1)
	d.side2(Draw.oblong(0, -3, 20, 2.4), 9.2, 10, 0.2)

# ---------------------------------------------------------------- springs

## Rounded-rectangle coil hanging from y=0. rise(t) gives the depth for t 0..1.
static func _spring(d: Draw, zone: String, ln: float, turns: int, r: float, hx := 12.0, hz := 7.4, rise := Callable(), grow := 0.0) -> void:
	var pts := []
	var n := turns * 8
	for i in n + 1:
		var t := float(i) / n
		var a := i * TAU / 8.0
		var g := 1.0 + grow * t
		var y: float = -ln * (rise.call(t) if rise.is_valid() else t)
		pts.append(Vector3(signf(cos(a)) * pow(absf(cos(a)), 0.55) * hx * g, y, signf(sin(a)) * pow(absf(sin(a)), 0.55) * hz * g))
	d.z(zone).wire(pts, r, 2, 7)

static func mag_spg_strong_push(d: Draw) -> void:
	_spring(d, "steel_bright", 78, 8, 1.9)
	d.z("paint_red").box(-13, 13, -80, -78, -8, 8, 0.6)

static func mag_spg_light_load(d: Draw) -> void:
	_spring(d, "nickel", 80, 11, 0.8)
	d.z("paint_green").box(-12, 12, -1, 1, -7, 7, 0.4)

static func mag_spg_variable_rate(d: Draw) -> void:
	_spring(d, "steel_bright", 80, 11, 1.2, 12, 7.4, func(t): return t * t * 0.72 + t * 0.28)
	d.z("paint_blue").box(-13, 13, -82, -80, -8, 8, 0.6)

static func mag_spg_wide_coil(d: Draw) -> void:
	_spring(d, "steel_bright", 78, 6, 1.5, 11, 7.0, Callable(), 0.3)
	d.z("copper").cy(0, 0, -78, -4, 1.6)

static func mag_spg_rest_safe(d: Draw) -> void:
	_spring(d, "copper", 72, 8, 1.3)
	d.z("polymer").plan(_pl(-13, 13, 8, 3), -76, -71, 1).plan(_pl(-13, 13, 8, 3), -2, 1, 0.8)
	d.z("steel_dark").cy(0, 0, -72, -1, 2.6)

static func mag_spg_coated(d: Draw) -> void:
	_spring(d, "paint_blue", 80, 9, 1.4)
	d.z("paint_blue").box(-12, 12, -1, 1, -7, 7, 0.4)

static func mag_spg_chime(d: Draw) -> void:
	_spring(d, "brass", 70, 8, 1.2)
	d.z("brass").turn_y([-88, 0, -88, 8, -86, 9, -80, 6, -74, 4.4, -71, 2, -71, 0], 0, 0, 22)
	d.z("steel_bright").ball(0, -89, 0, 2.4)

# ---------------------------------------------------------------- catches

static func mag_cat_thumb_release(d: Draw) -> void:
	d.z("metal").box(-8, 1, -8, 8, -7, 7, 1.4)
	d.move("button", "slide", Vector3(0, 0, -1), 2.4, Vector3.ZERO, M.RISE).z("steel_bright").at(-4, 0, 0).cz(0, 0, 6, 10.4, 5.4, 0.8)
	M.ribs(d, "steel_dark", Draw.grooves(-4, 4, 5, -3.6, 3.6, 0.8), 10.2, 10.8, false).home().still()

static func mag_cat_paddle_release(d: Draw) -> void:
	d.z("metal").box(-6, 1, -5, 7, -8, 8, 1.2)
	d.move("paddle", "rotate", Vector3(0, 0, 1), -14, Vector3(-4, 2, 0), M.RISE).z("steel_dark").solid([-7, 5, 2, -2, 5, 2, -3, -12, 3, -9, -24, 3, -13, -23, 2, -8, -10, 4], -7.6, 7.6, 1.2)
	d.z("steel_bright").cz(-4, 2, -9.4, 9.4, 2.2).still()

static func mag_cat_heel_release(d: Draw) -> void:
	d.move("heel", "rotate", Vector3(0, 0, 1), 16, Vector3(-3, 6, 0), M.RISE).z("metal").solid([-6, 8, 2, 1, 8, 1, 1, -12, 1, -5, -16, 3, -16, -17, 2, -16, -13, 1, -8, -11, 4], -6, 6, 1)
	M.ribs(d, "steel_dark", Draw.grooves(-15, -8, 5, -14, -11, 0.7), -6.4, 6.4, false).z("steel_bright").cz(-3, 4, -7, 7, 1.8).still()

static func mag_cat_twin_side(d: Draw) -> void:
	d.z("metal").box(-9, 1, -7, 7, -8, 8, 1.4)
	d.move("bar", "slide", Vector3(0, 0, 1), 2, Vector3.ZERO, M.RISE).z("steel_bright").side2(Draw.gon(-4, 0, 6.4, 6, 0, 1.4), 7, 12.4, 1.2)
	d.z("paint_red").side2(d.circ(-4, 0, 2), 12, 13, 0.2).still()

static func mag_cat_auto_drop(d: Draw) -> void:
	d.z("metal").solid([-12, 9, 3, 1, 9, 1, 1, -13, 1, -12, -13, 3], -7, 7, 1.4, [], [[Draw.oblong(-6, -2, 16, 6, 90), 2, "hole"]])
	d.move("sear", "slide", Vector3(0, -1, 0), 4, Vector3.ZERO, M.RISE).z("paint_orange").side2(Draw.oblong(-6, 2, 7, 4.4, 90), 6, 8.6, 0.6).still()
	d.z("steel_bright").coil(-13, -5, 3, 0.7, 4, -10, 0)

static func mag_cat_lock_out_release(d: Draw) -> void:
	d.z("metal").box(-10, 1, -8, 8, -7, 7, 1.4)
	d.move("lock", "rotate", Vector3(0, 0, 1), 60, Vector3(-5, 0, 8), M.RISE).z("steel_bright").cz(-5, 0, 6, 10, 5.6, 0.8).solid([-6.6, 0, 0, -3.4, 0, 0, -3.6, -12, 2, -6.4, -12, 2], 8, 10.6, 0.6).still()
	d.z("paint_red").side2(d.circ(-5, 6.4, 1.2), 6.6, 7.4, 0).z("paint_green").side2(d.circ(-8.6, -4, 1.2), 6.6, 7.4, 0)

static func mag_cat_bolt_catch_release(d: Draw) -> void:
	d.z("metal").box(-7, 1, -7, 7, -6, 6, 1.2)
	d.move("lever", "rotate", Vector3(0, 0, 1), -10, Vector3(-3, -4, -8), M.RISE).z("steel_dark").solid([-7, -8, 3, 1, -8, 3, 0, 8, 2, 6, 24, 3, 0, 28, 3, -7, 12, 5], -9.6, -5.6, 1)
	d.still()
	d.z("brass").screw(-3, -4, 9.6, -1, 2.4, "slot")

static func mag_cat_silent_release(d: Draw) -> void:
	d.z("rubber").loft([[1, 0, 180, 8, 7, 3], [-5, 0, 180, 8.6, 8, 3], [-11, 0, 180, 6, 6, 2.4]], 2.4, 4)
	d.move("pad", "slide", Vector3(1, 0, 0), 2, Vector3.ZERO, M.RISE).z("fabric").cx(-14, -9, 5, 0, 0, 1.6).still()

static func mag_cat_staged_latch(d: Draw) -> void:
	d.z("metal").box(-6, 1, -11, 9, -7, 7, 1.2)
	d.move("stage", "slide", Vector3(1, 0, 0), 3, Vector3.ZERO, M.RISE).z("paint_yellow").box(-11, -5, 1, 7, -5, 5, 1.2).z("paint_red").box(-15, -5, -8, -1, -5, 5, 1.2).still()
	d.text("1", -3.4, 1.4, 7, 1, 4).text("2", -3.4, -7.4, 7, 1, 4)

# ---------------------------------------------------------------- loaders

## n rounds standing on +Y in a ring of radius rr.
static func _ring(d: Draw, y: float, n: int, rr: float, ln: float, r: float, from := 0.0, sweep := 360.0, tip := "copper") -> void:
	for i in n:
		var a := deg_to_rad(from + sweep * i / n)
		d.at(cos(a) * rr, y, sin(a) * rr, 0, 0, 90)
		M.shot(d, 0, 0, 0, ln, r, "p", tip)
	d.home()

static func mag_twist_release_speedloader(d: Draw) -> void:
	d.z("polymer").cy(0, 0, 0, 12, 19, 2)
	_ring(d, 8, 6, 12, 32, 5)
	d.z("nickel").cy(0, 0, 11, 20, 5.4, 1).z("paint_red").box(-9, 9, 18, 22, -2.4, 2.4, 1)

static func mag_moon_clip(d: Draw) -> void:
	d.z("steel_dark").cy(0, 0, 0, 4, 7, 1)
	var pr := []
	for i in 60:
		var a := i * TAU / 60
		var r := 16.0 - 4.0 * absf(cos(a * 3.0))
		pr.append_array([cos(a) * r, sin(a) * r, 0])
	d.z("steel_bright").plan(pr, 4, 5.6, 0.2, [d.circ(0, 0, 5)])
	_ring(d, 3, 6, 12, 32, 5, 30)

static func mag_half_moon_clip(d: Draw) -> void:
	d.z("steel_dark").box(-7, 7, 0, 4, -4, 4, 1)
	var pr := []
	for i in 31:
		var a := i * PI / 30
		pr.append_array([cos(a) * 17, sin(a) * 17, 0])
	d.z("brass").plan(pr, 4, 6, 0.3, [d.circ(0, 6, 3.6)])
	_ring(d, 3, 3, 12, 32, 5, 30, 180)

static func mag_strip_loader(d: Draw) -> void:
	d.z("rubber").box(-46, 46, 0, 6, -7, 7, 2).box(-60, -44, 1, 4, -7, 7, 1.2)
	for i in 6:
		d.at(-37 + i * 14.6, 4, 0, 0, 0, 90)
		M.shot(d, 0, 0, 0, 32, 5, "p")
		d.home()

static func mag_forearm_shell_sleeve(d: Draw) -> void:
	d.z("fabric").strap([-44, 1, -20, 5, 20, 5, 44, 1], 56, 5, 4)
	for i in 5:
		var x := -34.0 + i * 17
		var y := 14.0 - absf(x) * 0.07
		d.at(x, y, -30, 0, -90)
		M.shot(d, 0, 0, 0, 60, 7.6, "s", ["paint_red", "paint_green"][i % 2])
		d.home().z("rubber").at(x, y, 0).box(-9, 9, -9, 9, -7, 7, 3).home()

static func mag_mag_fill_tool(d: Draw) -> void:
	d.z("polymer").solid([-17, 0, 3, 17, 0, 3, 15, 34, 6, -15, 34, 6], -13, 13, 3)
	d.move("plunger", "slide", Vector3(0, -1, 0), 10, Vector3.ZERO, M.RISE).z("steel_bright").box(-4, 4, 30, 48, -4, 4, 0.8).z("paint_orange").solid([-16, 48, 4, 26, 48, 4, 26, 55, 4, -16, 55, 4], -9, 9, 2).still()
	M.ribs(d, "steel_dark", Draw.grooves(-10, 10, 7, 8, 24, 1.4), 12.6, 13.8, true)

static func mag_loader_block(d: Draw) -> void:
	d.z("wood").box(-26, 26, 0, 18, -18, 18, 2.4)
	for i in 4:
		for k in 3:
			d.at(-18 + i * 12, 8, -11 + k * 11, 0, 0, 90)
			M.shot(d, 0, 0, 0, 30, 4.4, "p")
	d.home().z("brass").text("12", 0, 5, 18, 1, 8)

static func mag_funnel_dump_pouch(d: Draw) -> void:
	d.z("fabric").loft([[0, 0, 90, 17, 13, 3], [0, 14, 90, 21, 17, 2.6], [0, 26, 90, 13, 11, 2.2]], 4, 5)
	d.z("paint_yellow").turn_y([24, 11, 28, 12, 46, 24, 47, 23, 28, 9, 24, 9], 0, 0, 32)
	d.z("steel_dark").at(0, 25, 0).turn_y([-1.6, 10, -1.6, 13.4, 1.6, 13.4, 1.6, 10], 0, 0, 28).home()
	for i in 5:
		d.at(-6 + i * 3, 36, -6 + (i * 5) % 12, i * 20.0, i * 70.0, 20)
		M.shot(d, -8, 0, 0, 22, 3.6, "p")
	d.home()

static func mag_loader_belt(d: Draw) -> void:
	for i in 9:
		var a := deg_to_rad(-20 + i * 30.0)
		var r := 26.0 - i * 1.0
		var x := cos(a) * r
		var y := 26 + sin(a) * r
		d.at(x, y, -14, 0, -90)
		M.shot(d, 0, 0, 0, 30, 4.8, "p", "paint_blue" if i % 3 == 2 else "copper")
		d.home().z("leather").at(x, y, -2, 0, 0, rad_to_deg(a)).box(-6.6, 6.6, -7.4, 7.4, -7, 7, 2).home()
	d.z("steel_dark").box(-14, 14, 0, 3, -10, 10, 1)

static func mag_triple_loader(d: Draw) -> void:
	d.z("polymer").plan([-30, -20, 14, 30, -20, 14, 0, 32, 14], 0, 5, 1.4)
	for p in [[-15, -9], [15, -9], [0, 15]]:
		d.z("nickel").cy(p[0], p[1], 4, 9, 11, 1.4)
		for i in 5:
			var a := i * TAU / 5
			d.at(p[0] + cos(a) * 7, 7, p[1] + sin(a) * 7, 0, 0, 90)
			M.shot(d, 0, 0, 0, 26, 3, "p")
		d.home().z("paint_red").cy(p[0], p[1], 8, 14, 3, 0.8)

# ---------------------------------------------------------------- well adapters

## Hollow collar: hx/hz outside, inner opening ix/iz, from y0 up to y1.
static func _collar(d: Draw, zone: String, hx: float, hz: float, ix: float, iz: float, y0: float, y1: float, r := 4.0, ch := 1.0) -> void:
	d.z(zone).plan(_pl(-hx, hx, hz, r), y0, y1, ch, [_pl(-ix, ix, iz, 2)])
	d.z("hole").plan(_pl(-ix, ix, iz, 2), y1 - 3, y1 - 2, 0)

static func _snap(d: Draw, x: float, y: float, zone := "steel_bright") -> void:
	d.move("latch", "rotate", Vector3(0, 0, 1), 14, Vector3(x, y, 0), M.RISE).z(zone).solid([x - 4, y + 5, 2, x + 1, y + 5, 1, x + 1, y - 5, 1, x - 8, y - 9, 2], -5, 5, 0.8).still()

static func mag_inter_sleeve_adapter(d: Draw) -> void:
	_collar(d, "metal", 15.6, 11, 13, 9, -1, 26, 3)
	d.z("alu").loft([[0, 0, -90, 18, 13, 6], [0, -8, -90, 21, 17, 5], [0, -18, -90, 21, 17, 5]], 1.6, 4)
	d.z("paint_blue").box(-21.4, 21.4, -13, -10, -17.4, 17.4, 0.4)
	_snap(d, -21, -8)
	d.slot("magazine_well", 0, -19, 0)

static func mag_dual_family_insert(d: Draw) -> void:
	_collar(d, "metal", 17, 14.6, 14, 12, -1, 40, 3)
	d.z("paint_green").box(-20, 20, -8, 0, -17, 17, 1.6).z("paint_orange").box(-20, 20, -17, -8.6, -17, 17, 1.6)
	d.z("steel_bright").cz(21, -8.4, -10, 10, 3)
	_snap(d, -20, -8)
	for s in [1.0, -1.0]:
		d.text("INT", 0, -6.4, 17, s, 4.6).text("FUL", 0, -15.4, 17, s, 4.6)
	d.slot("magazine_well", 0, -17, 0)

static func mag_heavy_crossover_block(d: Draw) -> void:
	_collar(d, "metal", 17, 14.6, 14, 12, -1, 34, 3)
	d.z("metal").loft([[0, 1, -90, 18.6, 16, 6], [2, -10, -90, 24, 20, 5], [3, -22, -90, 33, 25, 5], [3, -34, -90, 33, 25, 5]], 2, 5)
	d.z("steel_dark")
	for x in [-20, -7, 6, 19]:
		d.side2(Draw.oblong(x + 2, -28, 12, 4, 90), 24.4, 26, 0.6)
	d.z("steel_bright").screw2(-14, -10, 18.6, 3).screw2(18, -10, 18.6, 3)
	_snap(d, -31, -26)
	d.slot("magazine_well", 3, -35, 0)

static func mag_slim_well_adapter(d: Draw) -> void:
	_collar(d, "metal", 15.6, 11, 13, 8.6, -1, 26, 3)
	d.z("polymer").loft([[0, 1, -90, 18, 13, 5], [0, -6, -90, 18, 13, 4], [0, -20, -90, 16.6, 10.4, 5]], 1.6, 4)
	d.z("nickel").box(-17.2, 17.2, -22, -19, -11, 11, 0.8)
	_snap(d, -16, -14, "paint_red")
	d.slot("magazine_well", 0, -22, 0)

static func mag_universal_well_plate(d: Draw) -> void:
	_collar(d, "metal", 17, 14.6, 14, 12, -1, 30, 3)
	d.z("alu").plan(_pl(-30, 30, 22, 6), -8, 0, 1.4, [])
	d.z("steel_dark").at(0, 0, 0)
	d.move("jaws", "slide", Vector3(1, 0, 0), 3, Vector3.ZERO, M.RISE).z("steel_bright").box(-28, -20, -17, -7, -15, 15, 1.4).box(20, 28, -17, -7, -15, 15, 1.4).still()
	d.z("paint_yellow").box(-18, 18, -13, -7, 15, 20, 1).box(-18, 18, -13, -7, -20, -15, 1)
	for x in [-25, 25]:
		for zz in [-18, 18]:
			d.z("brass").cy(x, zz, -2, 1.6, 2.6, 0.5)
	d.slot("magazine_well", 0, -12, 0)

static func mag_locking_well_collar(d: Draw) -> void:
	_collar(d, "metal", 17, 14.6, 14, 12, -1, 24, 3)
	d.z("metal").plan(_pl(-23, 23, 20, 8), -14, 0, 2)
	d.z("steel_dark").box(-24, -20, -12, -2, -8, 8, 1)
	d.move("cam", "rotate", Vector3(0, 1, 0), 50, Vector3(-24, -7, 0), M.RISE).z("paint_red").plan([-34, -3, 2, -24, -4, 2, -20, 14, 3, -26, 22, 3, -32, 20, 3], -10, -4, 1).still()
	d.z("steel_bright").wire([Vector3(-24, -7, -10), Vector3(-10, -7, -21), Vector3(12, -7, -21), Vector3(24, -7, -10), Vector3(24, -7, 10), Vector3(12, -7, 21), Vector3(-10, -7, 21), Vector3(-24, -7, 10)], 2.0, 4)
	d.slot("magazine_well", 0, -14, 0)

static func mag_rimmed_round_guide(d: Draw) -> void:
	_collar(d, "nickel", 17, 14.6, 14, 12, -1, 44, 3)
	d.z("nickel").solid([-22, 0, 2, 20, 0, 2, 23, -14, 3, -18, -14, 3], -17, 17, 1.6)
	d.move("ramp", "slide", Vector3(0, 1, 0), 3, Vector3.ZERO, M.RISE).z("brass").solid([-16, 42, 1, -11, 50, 1, -8, 50, 1, -8, 30, 1, -16, 30, 1], -8, 8, 0.6).still()
	d.z("brass").side2(d.circ(0, -7, 5, 20), 16.4, 17.8, 0.4).z("steel_dark").side2(d.circ(0, -7, 3, 18), 17.4, 18.2, 0.2)
	d.z("brass").box(-21.6, 22.6, -3, -1, -17.4, 17.4, 0.3)
	d.slot("magazine_well", 1, -14, 0)
