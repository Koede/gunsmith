extends RefCounted
## Fire units, magazine couplers and drop-in cassettes.
## A bundle's barrel starts at x=0 and runs to +X. A coupler sits at the mouth of the magwell with the first magazine at the origin.
## A cassette lies on the receiver's left face: local +Y points out of the gun.

const B := preload("res://scripts/models/brl_common.gd")
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

# ---------------------------------------------------------------- unit frames: a short cradle that carries barrel, chamber, pin and feed

static func _unit(d: Draw) -> void:
	d.slot("barrel", 0, 0).slot("chamber", -30, 0).slot("pin", -80, 0).slot("feed", -90, -32)

static func ext_bundle_std(d: Draw) -> void:
	d.z("metal").tube(-14, -2, 13, 9, 0, 0, 1).tube(-62, -52, 13, 9, 0, 0, 1)
	for a in [45.0, 135.0, 225.0, 315.0]:
		d.z("steel_bright").at(0, 0, 0, a).cx(-56, -8, 1.8, 11, 0, 0.3).home()
	d.z("paint_blue").tube(-10, -7, 13.4, 12)
	_unit(d)

static func ext_bundle_breech(d: Draw) -> void:
	d.z("metal").sec(Draw.gon(0, 0, 14, 6, 0, 1), -20, -2, 1.2, [d.circ(0, 0, 9, 20)])
	d.z("metal").solid([-20, -13, 2, -8, -13, 2, -8, -22, 5, -20, -22, 5], -5, 5, 1).z("steel_bright").cz(-14, -17, -9, 9, 3.4, 0.5)
	d.z("paint_orange").tube(-6, -3, 13.4, 11)
	_unit(d)

static func ext_bundle_tube(d: Draw) -> void:
	d.z("metal").tube(-16, -2, 13, 9, 0, 0, 1).tube(-16, -2, 10, 7, -20, 0, 1).box(-16, -2, -13, -9, -5, 5, 0.6)
	d.z("steel_bright").tube(-40, -14, 8, 7, -20, 0, 0.4)
	d.z("paint_green").tube(-7, -4, 13.4, 11)
	_unit(d)

static func ext_bundle_belt(d: Draw) -> void:
	d.z("metal").tube(-14, -2, 13, 9, 0, 0, 1).box(-60, -14, -14, -9, -13, 13, 1.4)
	for i in 5:
		d.z("nickel").box(-56 + i * 8.4, -51 + i * 8.4, -9.4, -7.4, -12, 12, 0.4)
	d.z("paint_yellow").tube(-9, -6, 13.4, 11)
	_unit(d)

static func ext_bundle_revolver(d: Draw) -> void:
	d.z("metal").box(-10, -2, -26, 13, -10, 10, 2).z("steel_bright").cx(-60, -6, 2.6, -14, 0, 0.4)
	d.z("nickel").sec(Draw.gon(0, -14, 8, 6), -62, -58, 0.4)
	d.z("paint_red").tube(-3, -0.4, 9, 6.6)
	_unit(d)

# ---------------------------------------------------------------- multi-barrel frames
# A frame is a yoke in front of the receiver with one bore per unit; the barrels are parts of their own and start in it.
# The front clamps ride on whatever barrels are fitted. Every unit is fed from the breech, so the feeds share one place.

const YOKE := 34.0

## Yoke with bores at `at` [z, y, ...] and a unit slot in each; `r` is the wall round a bore.
static func _yoke(d: Draw, zone: String, outline: Array, bores: Array, ch := 1.4) -> void:
	var holes := []
	for i in bores.size() / 2:
		holes.append(d.circ(bores[i * 2], bores[i * 2 + 1], 9.6, 24))
	d.z(zone).sec(outline, 4, YOKE, ch, holes)
	for i in bores.size() / 2:
		var c := Vector2(bores[i * 2], bores[i * 2 + 1])
		d.z("steel_bright").tube(YOKE - 3, YOKE + 2, 12, 9.4, c.y, c.x, 0.5)
		d.slot("unit_" + "abcd"[i], 22, c.y, c.x)
	d.unit("feed", -66, -8)

static func ext_stacked_pair(d: Draw) -> void:
	_yoke(d, "metal", [-14, -26, 10, 14, -26, 10, 14, 26, 10, -14, 26, 10], [0, 12.4, 0, -12.4])
	d.z("nickel").side2([8, -4, 1, 30, -4, 1, 30, 4, 1, 8, 4, 1], 13.4, 15, 0.5).z("steel_dark").screw2(12, 0, 15, 2.4).screw2(26, 0, 15, 2.4)
	d.z("brass").box(6, 32, 25, 28, -4, 4, 0.8)

static func ext_parallel_pair(d: Draw) -> void:
	_yoke(d, "metal", [-26, -14, 11, 26, -14, 11, 26, 14, 11, -26, 14, 11], [12.4, 0, -12.4, 0])
	d.z("steel_bright").solid([2, 13, 1, 36, 13, 1, 36, 17, 0.6, 2, 19, 1], -4, 4, 0.6)
	d.z("brass").box(8, 14, -17, -13, -8, 8, 1).box(24, 30, -17, -13, -8, 8, 1)

static func ext_triple_cluster(d: Draw) -> void:
	_yoke(d, "metal", [-27, -20, 11, 27, -20, 11, 24, 4, 8, 11, 27, 9, -11, 27, 9, -24, 4, 8], [12.8, -8, -12.8, -8, 0, 14.4])
	d.move("pick", "rotate", Vector3(1, 0, 0), 60, Vector3.ZERO, TURN)
	d.z("paint_orange").box(-4, 12, 26, 32, -4, 4, 1).still()
	d.z("mark_white").side2(d.circ(19, -8, 2.4, 10), 26.4, 27.4, 0.1)

static func ext_hunter_break_pair(d: Draw) -> void:
	_yoke(d, "nickel", [-13, -27, 9, 13, -27, 9, 13, 25, 9, -13, 25, 9], [0, 12.6, 0, -12.6])
	d.z("wood").side2([6, -20, 6, 32, -20, 6, 32, -4, 6, 6, -4, 6], 12.4, 15, 1.2)
	d.z("brass").cz(4, -24, -10, 10, 3.6, 0.6)

static func ext_coach_pair(d: Draw) -> void:
	_yoke(d, "steel_dark", [-26, -15, 8, 26, -15, 8, 26, 12, 12, 6, 12, 2, 0, 9, 2, -6, 12, 2, -26, 12, 12], [12.4, -1, -12.4, -1])
	for s in [1.0, -1.0]:
		d.z("brass").tube(28, 36, 13.4, 9.6, -1, 12.4 * s, 1)
	d.z("wood").sec([-20, -22, 6, 20, -22, 6, 22, -13, 2, -22, -13, 2], 4, 34, 1.4)

static func ext_pepperbox_cluster(d: Draw) -> void:
	_yoke(d, "metal", Draw.gon(0, 0, 32, 8, 22.5, 8), [12.6, 12.6, -12.6, 12.6, -12.6, -12.6, 12.6, -12.6])
	d.z("steel_dark").knurl("x", 0, 0, 10, 26, 32, 34, 1.2, 1.2).z("steel_bright").cx(0, 44, 3.4, 0, 0, 1)

static func ext_rimfire_duet(d: Draw) -> void:
	_yoke(d, "paint_red", [-12, -25, 10, 12, -25, 10, 12, 25, 10, -12, 25, 10], [0, 12.2, 0, -12.2])
	d.z("alu").side2(Draw.oblong(19, 0, 26, 8), 11.6, 13, 0.4)
	d.text("2", 19, -3, 13, 1, 6).text("2", 19, -3, 13, -1, 6)

# ---------------------------------------------------------------- couplers

## Frame round the first magazine (x -36..36, z -hz..hz) between y0 and y1, open in the middle.
static func _wrap(d: Draw, zone: String, y0: float, y1: float, z0: float, z1: float, t := 4.0) -> void:
	d.z(zone).plan(Draw.rect(-38, 38, z0 - t, z1 + t, 5), y0, y1, 1, [Draw.rect(-34, 34, z0, z1, 2)])

static func ext_parallel_clamp(d: Draw) -> void:
	for y in [-24.0, -46.0]:
		_wrap(d, "metal", y, y + 10, -14, 50)
		d.z("metal").box(-34, 34, y, y + 10, 15, 21, 0.8)
		for x in [-18, 18]:
			d.z("steel_dark").cz(x, y + 5, 53, 57, 3.4, 0.6)
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -8, 36)

static func ext_strap_link(d: Draw) -> void:
	for y in [-22.0, -44.0]:
		_wrap(d, "fabric", y, y + 12, -14, 46, 2.4)
		d.z("steel_dark").box(8, 26, y - 1, y + 13, 47, 52, 1.2).z("steel_bright").box(12, 22, y + 2, y + 10, 51, 53, 0.6)
	d.z("rubber").box(-30, 30, -46, -10, 14.4, 17.6, 1)
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -26, 32)

static func ext_swing_coupler(d: Draw) -> void:
	_wrap(d, "alu", -40, -20, -14, 14)
	d.z("steel_bright").cy(44, 8, -44, -16, 5, 0.6).z("alu").box(36, 46, -40, -20, 0, 14, 1.4)
	d.move("arm", "rotate", Vector3(0, 1, 0), 24, Vector3(44, 0, 8), TURN)
	d.z("paint_orange").plan([34, 6, 3, 50, 6, 3, 50, 20, 4, 40, 30, 4, 34, 20, 3], -38, -22, 1.4)
	d.at(0, 0, 34, 0, -14)
	_wrap(d, "alu", -40, -20, -14, 14)
	d.home().still()
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -4, 34, 0, -14)

static func ext_slide_coupler(d: Draw) -> void:
	d.z("steel_bright").box(-30, 30, -20, -16, -44, 62, 0.8)
	for x in [-34.0, 34.0]:
		d.z("metal").box(x - 4, x + 4, -34, -12, -46, 64, 1.4)
	d.move("slide", "slide", Vector3(0, 0, -1), 36, Vector3.ZERO, TURN)
	_wrap(d, "paint_blue", -34, -21, -14, 50)
	d.z("paint_blue").box(-30, 30, -34, -21, 15, 21, 0.8).still()
	for i in 3:
		d.z("mark_white").box(-37, 37, -14, -12.6, -37 + i * 37, -36 + i * 37, 0)
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -4, 36)

static func ext_three_mag_rack(d: Draw) -> void:
	for y in [-28.0, -50.0]:
		_wrap(d, "metal", y, y + 7, -50, 50)
		for z in [-18.0, 18.0]:
			d.z("metal").box(-34, 34, y, y + 7, z - 3, z + 3, 0.6)
	for x in [-36, 36]:
		for z in [-52, 52]:
			d.z("steel_bright").cy(x, z, -54, -18, 3, 0.4)
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -8, 36).slot("magazine_well_3", 0, -8, -36)

static func ext_carousel_mount(d: Draw) -> void:
	d.move("wheel", "rotate", Vector3(0, 1, 0), 180, Vector3(0, 0, 36), TURN)
	d.z("metal").plan(d.circ(0, 36, 62, 44), -34, -26, 1.4, [Draw.rect(-34, 34, -14, 14, 3), Draw.rect(-34, 34, 58, 86, 3)])
	d.z("brass").cy(0, 36, -44, -16, 9, 1).z("steel_dark").knurl("y", 0, 36, -54, -44, 13, 20, 1.2, 0.8)
	for i in 12:
		var a := i * TAU / 12
		d.z("nickel").cy(cos(a) * 55, 36 + sin(a) * 55, -27, -24, 2.6, 0.4)
	d.still()
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -4, 72)

static func ext_auto_cycle_coupler(d: Draw) -> void:
	_wrap(d, "steel_dark", -36, -16, -14, 14)
	d.z("polymer").solid([36, -18, 2, 48, -18, 2, 54, -40, 4, 54, -76, 4, 36, -76, 3], -15, 15, 2)
	d.at(88, -62, 0)
	_wrap(d, "steel_dark", -36, -16, -14, 14)
	d.home().z("glow_green").box2(40, 46, -30, -26, 14.6, 16, 0.4).z("glow_amber").side2([40, -44, 0, 50, -50, 0, 40, -56, 0], 14.8, 15.6, 0.1)
	d.z("copper").wire([Vector3(38, -20, 15), Vector3(20, -14, 19), Vector3(-20, -14, 19), Vector3(-38, -24, 15)], 2, 5)
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 88, -62)

static func ext_end_to_end_pistol_link(d: Draw) -> void:
	d.z("rubber").sec(Draw.rect(-15, 15, -106, -64, 5), -26, 26, 3)
	for i in 3:
		d.z("paint_yellow").box2(-24, 24, -91 + i * 6, -89 + i * 6, 14.6, 15.6, 0.2)
	d.z("steel_dark").solid([18, -70, 2, 32, -76, 3, 32, -94, 3, 18, -100, 2], -7, 7, 1.4)
	for s in [1.0, -1.0]:
		d.z("steel_dark").box(-5, 5, -66, -6, minf(11.4 * s, 13 * s), maxf(11.4 * s, 13 * s), 0.3)
	d.slot("magazine_well_1", 0, 0).slot("magazine_well_2", 0, -172, 0, 0, 0, 180)

static func ext_magwell_funnel(d: Draw) -> void:
	for s in [1.0, -1.0]:
		d.z("alu").sec([15 * s, 0, 0, 19 * s, 0, 1, 32 * s, -28, 2, 27 * s, -30, 2, 15 * s, -8, 3] if s > 0 else [-15, -8, 3, -27, -30, 2, -32, -28, 2, -19, 0, 1, -15, 0, 0], -36, 36, 1)
	d.z("alu").solid([34, 0, 1, 40, 0, 1, 52, -30, 3, 46, -31, 2, 34, -9, 3], -28, 28, 1.4).solid([-34, 0, 1, -34, -9, 3, -46, -31, 2, -52, -30, 3, -40, 0, 1], -28, 28, 1.4)
	d.z("steel_dark").screw2(-26, -4, 19.6, 2.6).screw2(26, -4, 19.6, 2.6)
	d.slot("magazine_well", 0, 0)

# ---------------------------------------------------------------- cassettes

## Shell of the cassette and lettering that reads upright on the gun's left side.
static func _box(d: Draw, zone: String, pr: Array, h := 12.0, ch := 2.0, holes: Array = []) -> void:
	d.z(zone).plan(pr, 0, h, ch, holes)

static func _say(d: Draw, s: String, x: float, zz: float, y: float, size := 6.0, zone := "mark_white") -> void:
	d.at(x, y, zz, -90, 0, 180).text(s, 0, -size * 0.5, 0, 1, size, zone).home()

static func ext_plug_cassette(d: Draw) -> void:
	_box(d, "metal", Draw.rect(-27, 27, -17, 17, 4), 9)
	for i in 5:
		d.z("brass").box(-30, -26, 2, 6, -11 + i * 5, -8.4 + i * 5, 0.3)
	d.z("paint_blue").box(-18, 20, 8.6, 11, -3, 3, 1)
	d.z("nickel").cy(20, -11, 8.6, 10.4, 3, 0.4).cy(20, 11, 8.6, 10.4, 3, 0.4)

static func ext_match_cassette(d: Draw) -> void:
	_box(d, "nickel", Draw.rect(-26, 26, -16, 16, 3), 10, 1.4)
	d.z("brass").plan(Draw.rect(-22, 22, -12, 12, 2), 9.8, 11, 0.4, [Draw.rect(-20, 20, -10, 10, 1)])
	_say(d, "MATCH", 0, 0, 10, 8, "steel_dark")

static func ext_sealed_rugged_cassette(d: Draw) -> void:
	_box(d, "rubber", Draw.rect(-29, 29, -19, 19, 7), 9, 2.4)
	_box(d, "metal", Draw.rect(-23, 23, -13, 13, 3), 13, 1.6)
	for v in [Vector2(-24, -14), Vector2(24, -14), Vector2(-24, 14), Vector2(24, 14)]:
		d.z("nickel").cy(v.x, v.y, 8, 12, 4, 0.8)
	for i in 3:
		d.z("paint_yellow").plan([-14 + i * 10, -6, 0, -9 + i * 10, -6, 0, -3 + i * 10, 6, 0, -8 + i * 10, 6, 0], 12.8, 13.4, 0)

static func ext_poly_lite_cassette(d: Draw) -> void:
	_box(d, "polymer", Draw.rect(-26, 26, -16, 16, 5), 8, 1.6, [d.circ(-14, 0, 6), d.circ(0, -4, 7), d.circ(14, 2, 6)])
	d.z("paint_green").box(-24, 24, 7.4, 9, 11, 14, 0.4)

static func ext_dual_mode_cassette(d: Draw) -> void:
	d.z("paint_orange").plan(Draw.rect(-28, -1, -16, 16, 3), 0, 11, 1.6).z("paint_blue").plan(Draw.rect(1, 28, -16, 16, 3), 0, 11, 1.6)
	d.move("rocker", "rotate", Vector3(0, 0, 1), 16, Vector3(0, 11, 0), TURN)
	d.z("steel_dark").solid([-16, 12, 2, 0, 10, 1, 16, 12, 2, 16, 16, 2, 0, 14.6, 4, -16, 16, 2], -5, 5, 1).still()

static func ext_smart_cassette(d: Draw) -> void:
	_box(d, "steel_dark", Draw.rect(-28, 28, -17, 17, 4), 10, 1.6)
	d.z("screen").plan(Draw.rect(-23, 23, -12, 7, 2), 9.6, 10.6, 0.2)
	d.at(6, 10.7, -2, -90, 0, 180).live("148", 0, -6, 0, 1, 12, "glow_green").home()
	for i in 4:
		d.z("steel_dark").box(-19, -14, 10.4, 10.7, -10 + i * 4, -7.6 + i * 4, 0)
		d.own_group("heat_%d" % (3 - i)).z("glow_red" if i == 0 else "glow_amber").box(-19 + i * 0.1, -14, 10.5, 11, -10 + i * 4, -7.6 + i * 4, 0).still()
	d.z("nickel").box(-16, -4, 9.6, 11.6, 10, 14, 0.6).box(4, 16, 9.6, 11.6, 10, 14, 0.6)

static func ext_hot_swap_cassette(d: Draw) -> void:
	_box(d, "metal", Draw.rect(-26, 26, -16, 16, 3), 8)
	d.z("paint_red").wire([Vector3(-14, 8, -10), Vector3(-14, 20, -10), Vector3(14, 20, -10), Vector3(14, 8, -10)], 2.6, 3)
	d.z("paint_yellow").plan([-12, 0, 0, 2, 0, 0, 2, -4, 0, 12, 4, 0, 2, 12, 0, 2, 8, 0, -12, 8, 0], 7.8, 9, 0.2)

static func ext_magnum_cassette(d: Draw) -> void:
	_box(d, "metal", [-32, -20, 5, 32, -20, 5, 36, 0, 8, 32, 20, 5, -32, 20, 5, -36, 0, 8], 15, 3)
	for s in [1.0, -1.0]:
		d.z("steel_bright").box(-26, 26, 14.4, 17, 11 * s - 2.4, 11 * s + 2.4, 1)
	d.z("brass").cx(-14, 8, 6, 15, 0, 0.8).z("copper").turn([7, 5.4, 14, 4, 20, 0], 15, 0, 18)

static func ext_multi_frame_cassette(d: Draw) -> void:
	_box(d, "alu", Draw.rect(-20, 20, -14, 14, 3), 11)
	d.move("rails", "slide", Vector3(1, 0, 0), 6, Vector3.ZERO, TURN)
	d.z("nickel").box(18, 34, 2, 6, -11, -7, 0.6).box(18, 34, 2, 6, 7, 11, 0.6).z("steel_dark").box(32, 36, 0, 9, -14, 14, 1).still()
	d.z("nickel").box(-34, -18, 2, 6, -11, -7, 0.6).box(-34, -18, 2, 6, 7, 11, 0.6).z("steel_dark").box(-36, -32, 0, 9, -14, 14, 1)
	d.z("paint_blue").plan([-12, 0, 0, -6, -5, 0, -6, -2, 0, 6, -2, 0, 6, -5, 0, 12, 0, 0, 6, 5, 0, 6, 2, 0, -6, 2, 0, -6, 5, 0], 10.8, 12, 0.2)

static func ext_cadence_governor(d: Draw) -> void:
	_box(d, "metal", Draw.rect(-26, 26, -18, 18, 6), 8)
	d.z("ivory").cy(0, 0, 7.6, 9, 15, 0.4)
	for i in 3:
		var a := deg_to_rad(-30.0 - i * 60)
		d.z(["paint_green", "paint_yellow", "paint_red"][i]).cy(cos(a) * 11.4, sin(a) * 11.4, 8.8, 9.8, 2, 0.1)
	d.move("dial", "rotate", Vector3(0, 1, 0), 120, Vector3.ZERO, TURN)
	d.z("steel_dark").knurl("y", 0, 0, 9, 16, 7.4, 18, 0.9, 0.8).z("mark_white").box(0, 7, 15.8, 16.6, -0.7, 0.7, 0).still()
