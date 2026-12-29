extends RefCounted
## Gadgets for rails (stand on y=0, +Y away from the gun), the aux and novelty sockets (hang from y=0 down),
## magazines (sit on the right face, +Z out) and scope ends (+X out of the glass, made for a 20 mm radius tube).

const C := preload("res://scripts/models/opt_common.gd")
const SPIN := [[0.0, 0.0], [1.0, 1.0]]
const TAP := [[0.0, 0.0], [0.2, 1.0], [0.4, 1.0], [0.6, 0.0], [1.0, 0.0]]
const PULSE := [[0.0, 0.0], [0.08, 1.0], [0.4, 0.0], [1.0, 0.0]]

# ---------------------------------------------------------------- rail gadgets

static func acc_ammo_counter(d: Draw) -> void:
	C.base(d, -20, 20, 7, "steel_dark", "bolt", 1)
	d.z("polymer").solid([-30, 6, 3, 28, 6, 3, 28, 24, 3, -18, 34, 4, -30, 30, 3], -16, 16, 2.4)
	d.z("screen").at(-31, 0, 0, 0, -90).solid(Draw.rect(-13, 13, 9, 27, 2), -0.6, 0.8, 0.2).live("30", 0, 12, 0.8, 1, 11, "glow_amber").home()
	d.z("paint_orange").cy(16, -6, 24, 28, 4, 0.8).z("paint_green").cy(16, 6, 24, 28, 4, 0.8)

static func acc_cleaning_pod(d: Draw) -> void:
	C.base(d, -26, 26, 7, "polymer", "bolt", 2)
	d.z("glass").cx(-28, 28, 13, 21, 0, 2).z("polymer").cx(-36, -26, 14, 21, 0, 2).cx(26, 34, 14, 21, 0, 2)
	d.move("brush", "rotate", Vector3(1, 0, 0), 360, Vector3(0, 21, 0), SPIN)
	d.z("steel_bright").cx(-28, 28, 1.6, 21, 0, 0.2)
	for i in 9:
		for k in 5:
			d.z("paint_blue").at(-22 + i * 5.4, 21, 0, k * 72.0 + i * 24).cy(0, 0, 1, 10, 0.9, 0.2).home()
	d.still()

static func acc_wind_flag(d: Draw) -> void:
	C.base(d, -14, 14, 7, "metal", "bolt", 1)
	d.z("steel_bright").cy(0, 0, 6, 74, 1.8, 0.3).z("brass").ball(0, 76, 0, 3.6)
	d.move("flag", "rotate", Vector3(0, 1, 0), 38, Vector3.ZERO, [[0.0, 0.0], [0.25, 1.0], [0.6, -0.6], [1.0, 0.0]])
	d.z("paint_orange").at(0, 58, 0, 0, 24).solid([-2, 12, 1, -52, 5, 1, -44, 0, 1, -52, -5, 1, -2, -12, 1], -0.6, 0.6, 0.2).home()
	d.z("paint_blue").at(0, 32, 0, 0, -60)
	for i in 3:
		d.at(0, 32, 0, 0, i * 120.0).rod(Vector3(0, 0, 0), Vector3(20, 0, 0), 0.9).at(0, 32, 0, 0, i * 120.0).box(17, 24, -5, 5, -0.6, 4, 1)
	d.home().still()

static func acc_combo_tracker(d: Draw) -> void:
	C.base(d, -20, 20, 7, "metal", "bolt", 1)
	d.z("metal").box(-28, 26, 6, 30, -14, 14, 3)
	d.at(-28, 0, 0, 0, -90).z("screen").solid(Draw.rect(-12, 12, 8, 27, 2), -0.4, 0.8, 0.2).live("x9", 0, 11, 0.8, 1, 10, "glow_violet").home()
	for i in 5:
		d.z("glow_violet" if i < 3 else "steel_dark").box(-18 + i * 9, -12 + i * 9, 29.4, 31 + i * 2, -9, 9, 0.6)

static func acc_recoil_gyro(d: Draw) -> void:
	C.base(d, -20, 20, 7, "alu", "bolt", 1)
	d.z("alu").solid(Draw.arc(0, 30, 27, 22, -50, 230, 30), -5, 5, 1).box(-16, 16, 6, 11, -6, 6, 1)
	d.z("copper").at(0, 30, 0, 0, 62).solid(Draw.arc(0, 0, 21, 17.6, 0, 359.9, 30), -2.4, 2.4, 0.6).home()
	d.move("rotor", "rotate", Vector3(0, 0, 1), 720, Vector3(0, 30, 0), SPIN)
	d.z("brass").cz(0, 30, -3.4, 3.4, 14, 1).z("steel_bright").cz(0, 30, -12, 12, 2.2, 0.4)
	for i in 6:
		d.z("steel_dark").at(0, 30, 0, 0, 0, i * 60.0).cz(9, 0, -3.8, 3.8, 2, 0).home()
	d.still()

static func acc_cooler_pack(d: Draw) -> void:
	C.base(d, -30, 30, 7, "alu", "bolt", 2)
	d.z("paint_blue").box(-34, 34, 6, 17, -17, 17, 3)
	for i in 9:
		d.z("alu").box(-31 + i * 7.4, -28.6 + i * 7.4, 16, 34, -16, 16, 0.6)
	d.z("glow_blue").box2(-26, 26, 10, 12, 16.6, 17.6, 0.2)
	d.z("copper").wire([Vector3(-30, 24, 16), Vector3(-38, 24, 10), Vector3(-38, 24, -10), Vector3(-30, 24, -16)], 2.2, 4)

static func acc_ping_scanner(d: Draw) -> void:
	C.base(d, -18, 18, 7, "metal", "bolt", 1)
	d.z("metal").turn_y([6, 14, 14, 16, 18, 12, 22, 5, 26, 5], 0, 0, 28)
	d.move("sweep", "rotate", Vector3(0, 1, 0), 360, Vector3.ZERO, SPIN)
	d.at(0, 36, 0, 0, 0, 12).z("ivory").turn([-2, 0, -2, 4, 3, 13, 10, 19, 11, 19, 4, 11, 0, 3, 0, 0], 0, 0, 30)
	d.z("steel_bright").cx(0, 14, 0.9, 0, 0, 0.1).z("glow_green").ball(15, 0, 0, 2.4).home().still()

static func acc_owner_lock(d: Draw) -> void:
	d.z("metal").box(-14, 14, -8, 0, -11, 11, 1.6)
	d.z("steel_bright").wire([Vector3(-8, -6, 0), Vector3(-8, -18, 0), Vector3(-5, -20, 0)], 2.6, 3).wire([Vector3(8, -6, 0), Vector3(8, -18, 0), Vector3(5, -20, 0)], 2.6, 3)
	d.z("brass").box(-17, 17, -46, -18, -8, 8, 3.4)
	d.z("steel_dark").side2(d.circ(0, -29, 4), 7.6, 8.6, 0.1).side2([-1.6, -30, 0, 1.6, -30, 0, 2.6, -40, 0.4, -2.6, -40, 0.4], 7.6, 8.6, 0)
	d.z("glow_blue").side2(Draw.arc(0, -29, 6.6, 5.6, 0, 359.9, 24), 7.8, 8.8, 0)

# ---------------------------------------------------------------- novelty: hang from the socket

static func _plug(d: Draw, zone := "polymer", w := 13.0) -> void:
	d.z(zone).box(-18, 18, -9, 0, -w, w, 2)
	d.b.anchor_at("mount", Vector3.ZERO, Vector3(180, 0, 0))         # drawn hanging down; a rail wants them standing up

static func acc_confetti_launcher(d: Draw) -> void:
	_plug(d, "paint_yellow")
	d.z("paint_red").at(0, -30, 0, 0, 0, 6).turn([-34, 0, -34, 9, -30, 12, 20, 17, 44, 26, 46, 26, 30, 17, 20, 15, 18, 0], 0, 0, 30)
	for i in 5:
		d.z("ivory").tube(-24 + i * 11, -20 + i * 11, 13.4 + i * 1.1, 11)
	var z := ["paint_blue", "paint_yellow", "paint_green", "mark_white", "paint_orange"]
	for i in 14:
		var a := i * 2.4
		d.z(z[i % 5]).at(50 + (i * 7) % 26, -25 + sin(a) * (8 + i), cos(a) * (8 + i), i * 40.0, i * 25.0, i * 60.0).box(-3, 3, -0.4, 0.4, -2, 2, 0)
	d.home()

static func acc_foam_rocket_tube(d: Draw) -> void:
	_plug(d, "paint_blue")
	d.z("paint_blue").tube(-56, 46, 17, 13.4, -26, 0, 1.6).z("paint_orange").tube(-60, -54, 18.4, 13, -26, 0, 1).tube(42, 50, 18.4, 13, -26, 0, 1)
	d.z("paint_yellow").cx(20, 66, 12.6, -26, 0, 2).z("paint_red").turn([64, 12.6, 76, 9, 82, 0], -26, 0, 26)
	d.z("polymer").solid([-30, -42, 2, -14, -42, 2, -18, -68, 4, -32, -66, 4], -6, 6, 2)

static func acc_smoke_puff_mortar(d: Draw) -> void:
	_plug(d, "metal")
	d.z("metal").box(-22, 16, -16, -8, -10, 10, 2)
	d.at(-6, -30, 0, 0, 0, 38).z("metal").turn([-30, 0, -30, 12, -26, 17, 28, 14, 30, 17, 36, 17, 36, 12, 0, 12, 0, 0], 0, 0, 32)
	d.z("steel_dark").tube(-12, -6, 17.6, 15).tube(8, 12, 16.8, 14).home()
	for v in [Vector3(36, 6, 8), Vector3(28, 12, 11), Vector3(46, 18, 9)]:
		d.z("ivory").ball(v.x, v.y - 14, 0, v.z)

static func acc_glitter_grenade_pod(d: Draw) -> void:
	_plug(d, "metal")
	for i in 3:
		var x := -22.0 + i * 22
		d.z("glow_violet").at(x, -26, 0).turn_y([-14, 0, -14, 5, -10, 9.4, 4, 9.4, 9, 5, 9, 0], 0, 0, 18)
		for k in 8:
			d.z(["brass", "glow_blue", "mark_white"][k % 3]).at(x, -28 + (k % 4) * 3.4, 0, 0, k * 45.0).box(9, 10.2, -1.2, 1.2, -1.2, 1.2, 0)
		d.home().z("steel_dark").cy(x, 0, -18, -8, 4, 0.6).z("steel_bright").wire([Vector3(x, -15, 4), Vector3(x + 5, -19, 7), Vector3(x + 5, -24, 9), Vector3(x, -20, 8), Vector3(x, -15, 4)], 0.8, 2, 6)

static func acc_gel_blob_launcher(d: Draw) -> void:
	_plug(d, "paint_green")
	d.z("polymer").box(-30, 22, -34, -8, -13, 13, 5)
	d.z("steel_dark").cx(20, 46, 11, -21, 0, 1.4).z("hole").cx(45.6, 46.4, 8, -21, 0, 0)
	d.z("glow_green").loft([[-24, -44, 0, 8, 9, 2], [-12, -46, 0, 15, 14, 2], [8, -45, 0, 14, 13, 2], [18, -43, 0, 7, 8, 2]], 3, 5)
	d.ball(54, -22, 0, 8.6).ball(62, -29, 2, 4.6).ball(48, -32, 0, 3.4)

static func acc_bubble_cannon(d: Draw) -> void:
	_plug(d, "paint_blue")
	d.z("ivory").cx(-34, 16, 13, -24, 0, 3).z("paint_blue").tube(14, 20, 15, 10, -24, 0, 1)
	d.z("paint_yellow").tube(38, 42, 19, 15.6, -24, 0, 1).box(16, 40, -40, -37, -2, 2, 0.6)
	d.z("glass").cx(39.4, 40.6, 15.8, -24, 0, 0)
	for v in [[62, -14, 4, 11], [58, -38, -6, 7], [80, -28, 0, 8], [76, -4, -4, 5]]:
		d.ball(v[0], v[1], v[2], v[3])
	d.z("paint_blue").cy(-20, 0, -50, -34, 9, 1.4)

static func acc_sound_whistle_pod(d: Draw) -> void:
	_plug(d, "metal")
	d.z("brass")
	for i in 5:
		var ln := 66.0 - i * 9
		d.tube(-34, -34 + ln, 6, 4.4, -18, -13.0 + i * 6.5, 0.5)
		d.z("hole").solid(Draw.oblong(-22, -23.4, 9, 3), -14.4 + i * 6.5, -11.6 + i * 6.5, 0).z("brass")
	d.z("wood").box(-36, -28, -28, -8, -20, 20, 2).box(-8, -2, -27, -9, -20, 20, 1.6)

static func acc_paint_splat_gun(d: Draw) -> void:
	_plug(d, "metal")
	d.z("metal").cx(-26, 16, 10, -20, 0, 2).cx(16, 52, 6, -20, 0, 0.8).tube(48, 56, 8, 4.4, -20, 0, 0.8)
	d.z("glass").cy(-10, 0, -62, -30, 15, 3).z("paint_orange").cy(-10, 0, -58, -40, 13, 2)
	d.z("steel_dark").cy(-10, 0, -34, -28, 10, 1).cy(-10, 0, -66, -61, 11, 1)
	for v in [[24, -28, 7, 3.4], [36, -26, 5, 2.6], [30, -16, 7, 2.6], [58, -18, 4, 3]]:
		d.z(["paint_blue", "paint_orange", "paint_red", "paint_green"][int(v[3] * 5) % 4]).ball(v[0], v[1], v[2], v[3])

# ---------------------------------------------------------------- magazine add-ons: plate on the right face, z=0 is the skin

static func _plate(d: Draw, zone: String, w := 32.0, h := 46.0, t := 3.0, r := 4.0) -> void:
	d.z(zone).solid(Draw.rect(-w * 0.5, w * 0.5, -h * 0.5, h * 0.5, r), -0.6, t, 0.8)

static func acc_mag_translucent_window(d: Draw) -> void:
	d.z("steel_dark").solid(Draw.oblong(0, 0, 58, 20, 90), -0.6, 2, 0.6, [Draw.oblong(0, 0, 50, 12, 90)])
	d.z("glass").solid(Draw.oblong(0, 0, 50, 12, 90), 0, 1.4, 0.1)
	for i in 6:
		d.own_group("round_%d" % i).z("brass").cx(-5, 3, 2.6, -20 + i * 8, 0.6, 0.4).still()
		d.z("mark_white").solid(Draw.rect(6.2, 9, -20.4 + i * 8, -19.6 + i * 8), 1.8, 2.4, 0)

static func acc_mag_click_counter_plate(d: Draw) -> void:
	_plate(d, "brass", 34, 40, 3.6)
	d.z("ivory").solid(Draw.rect(-13, 13, -2, 13, 1.6), 3.4, 4.4, 0.2)
	d.live("27", 0, 1, 4.4, 1, 9, "steel_dark")
	d.move("wheel", "rotate", Vector3(0, 0, 1), 36, Vector3(0, -11, 0), TAP)
	d.z("steel_dark").knurl("z", 0, -11, 3, 8, 6.4, 18, 0.9, 0.5).still()

static func acc_mag_digital_counter(d: Draw) -> void:
	_plate(d, "steel_dark", 36, 30, 7, 5)
	d.z("screen").solid(Draw.rect(-14, 14, -7, 11, 2), 6.6, 7.6, 0.2)
	d.live("28", 0, -4, 7.6, 1, 11, "glow_green")
	d.z("paint_red").solid(d.circ(-10, -11, 2), 6.8, 8, 0.3).z("glow_green").solid(Draw.oblong(8, -11, 9, 2), 6.8, 7.4, 0)

static func acc_mag_tracer_counter(d: Draw) -> void:
	_plate(d, "metal", 26, 46, 4)
	for i in 3:
		d.z("steel_dark").cx(-9, 8, 2.6, -13 + i * 13, 2.2, 0.4)
		d.own_group("last_%d" % i).z("brass").cx(-9, 2, 3.4, -13 + i * 13, 4, 0.5).z("glow_red").turn([2, 3.2, 6, 2.4, 10, 0], -13 + i * 13, 4, 14).still()

static func acc_mag_notch_gauge(d: Draw) -> void:
	d.z("nickel").solid([-6, -26, 2, 4, -26, 2, 4, 26, 2, -6, 26, 2], -0.6, 3, 0.7)
	for i in 8:
		var w := 9.0 if i % 4 == 0 else 5.0
		d.z("steel_dark").solid(Draw.rect(2, 4 + w, -23.6 + i * 6.6, -20.8 + i * 6.6, 0.8), 1, 4.6, 0.5)
	d.own_group("gauge").z("paint_red").solid([-9, -2.4, 0.6, -1, 0, 0.3, -9, 2.4, 0.6], 2.6, 5, 0.4).still()

static func acc_mag_colour_band_tab(d: Draw) -> void:
	var z := ["paint_red", "paint_yellow", "paint_green", "paint_blue"]
	d.z("steel_dark").solid(Draw.rect(-15, 15, -21, 21, 2), -0.6, 0.8, 0.2)
	for i in 4:
		d.z(z[i]).solid(Draw.rect(-17, 17, -20 + i * 10, -11.4 + i * 10, 1), -0.6, 1.6, 0.4)
	d.move("tab", "slide", Vector3(0, 1, 0), 10, Vector3.ZERO, TAP)
	d.z("steel_dark").solid([12, -7, 1, 22, -7, 2, 22, 1, 2, 12, 1, 1], 1.4, 5, 0.8).still()

static func acc_mag_muffle_sleeve(d: Draw) -> void:
	d.z("fabric").loft([[-19, 0, 0, 24, 1.6, 3], [-16, 0, 0, 27, 5, 3], [16, 0, 0, 27, 5, 3], [19, 0, 0, 24, 1.6, 3]], 2, 3)
	for i in 3:
		d.z("steel_dark").solid(Draw.oblong(0, -16 + i * 16, 34, 1.2), 4.4, 5.6, 0)

static func acc_mag_armour_sleeve(d: Draw) -> void:
	for i in 3:
		d.z("metal").solid([-17, -24 + i * 16, 2, 17, -24 + i * 16, 2, 17, -10 + i * 16, 2, 0, -6 + i * 16, 2, -17, -10 + i * 16, 2], -0.6 + i * 0.8, 3.2 + i * 0.8, 0.8)
		d.z("nickel").screw(-12, -18 + i * 16, 3.2 + i * 0.8, 1, 2, "hex").screw(12, -18 + i * 16, 3.2 + i * 0.8, 1, 2, "hex")

static func acc_mag_tether_lanyard(d: Draw) -> void:
	_plate(d, "metal", 20, 20, 3)
	d.z("steel_bright").wire([Vector3(0, 5, 2), Vector3(0, 5, 9), Vector3(0, -5, 9), Vector3(0, -5, 2)], 1.6, 3)
	var pts := []
	for i in 44:
		var a := i * 1.3
		pts.append(Vector3(cos(a) * 4.2 + sin(i * 0.07) * 14, -6 - i * 1.3, 8 + sin(a) * 4.2))
	d.z("paint_red").wire(pts, 1.3, 2, 6)

static func acc_mag_dust_cap(d: Draw) -> void:
	_plate(d, "rubber", 24, 22, 3)
	d.z("rubber").solid(Draw.oblong(0, 20, 34, 7, 90), 0, 2.4, 0.7)
	d.solid([-19, 34, 5, 19, 34, 5, 19, 52, 6, -19, 52, 6], -1, 11, 3)
	d.z("paint_yellow").solid([-6, 50, 2, 6, 50, 2, 4, 58, 2, -4, 58, 2], 3, 7, 0.8)

static func acc_mag_rail_sleeve(d: Draw) -> void:
	_plate(d, "alu", 36, 48, 4)
	d.at(0, 0, 0, 90).z("alu").rail(-17, 17, 3.6, 15.6, 4.4, 8).home()
	for v in [Vector2(-13, 18), Vector2(13, 18), Vector2(-13, -18), Vector2(13, -18)]:
		d.z("steel_dark").screw(v.x, v.y, 4, 1, 2.2)
	d.slot("rail_mag", 0, 0, 8, 90)

static func acc_mag_heat_shield_sleeve(d: Draw) -> void:
	d.z("steel_dark").solid(Draw.rect(-15, 15, -23, 23, 4), -0.6, 1.4, 0.5)
	for v in [Vector2(-10, 18), Vector2(10, 18), Vector2(-10, -18), Vector2(10, -18)]:
		d.z("ivory").cz(v.x, v.y, 1, 5, 2.4, 0.2)
	d.z("copper").solid(Draw.rect(-17, 17, -25, 25, 4), 5, 6.8, 0.6, [Draw.oblong(0, 14, 22, 5), Draw.oblong(0, 5, 22, 5), Draw.oblong(0, -4, 22, 5), Draw.oblong(0, -13, 22, 5)])

static func acc_mag_grip_tread_sleeve(d: Draw) -> void:
	_plate(d, "rubber", 34, 50, 2.4)
	for i in 6:
		d.z("rubber").solid([-15, -21 + i * 8, 0.6, 0, -16 + i * 8, 0.6, 15, -21 + i * 8, 0.6, 15, -17.4 + i * 8, 0.6, 0, -12.4 + i * 8, 0.6, -15, -17.4 + i * 8, 0.6], 2, 5, 0.6)

static func acc_mag_waterproof_sleeve(d: Draw) -> void:
	d.z("paint_blue").loft([[-20, 0, 0, 23, 1.2, 3], [-17, 0, 0, 26, 3.4, 3], [17, 0, 0, 26, 3.4, 3], [20, 0, 0, 23, 1.2, 3]], 2, 2)
	d.z("steel_dark").solid(Draw.oblong(0, 21, 36, 3.4), 2.6, 5, 0.6).z("paint_yellow").solid(Draw.oblong(13, 21, 8, 5.4), 4, 7, 0.8)
	d.z("ivory").solid([0, 8, 0.6, 6, -4, 5, 0, -9, 5, -6, -4, 5], 3, 4.2, 0.3)

# ---------------------------------------------------------------- scope end add-ons: +X points out of the glass

static func acc_opt_flip_lens_caps(d: Draw) -> void:
	d.z("steel_dark").tube(-8, 4, 23, 20, 0, 0, 0.8).cz(3, 23, -6, 6, 3, 0.5)
	d.move("cap", "rotate", Vector3(0, 0, 1), 98, Vector3(3, 23, 0), [[0.0, 1.0], [0.3, 1.0], [0.4, 0.0], [0.7, 0.0], [0.8, 1.0], [1.0, 1.0]])
	d.z("polymer").cx(3.4, 7, 22, 0, 0, 1.2).z("paint_orange").box(4, 8, -25, -20, -4, 4, 0.8).still()

static func acc_opt_shade_hood(d: Draw) -> void:
	d.z("steel_dark").turn([-6, 23, 0, 23, 2, 24, 58, 24, 60, 23, 60, 21, 2, 21, -6, 20, -6, 23], 0, 0, 40)
	for i in 4:
		d.z("steel_dark").tube(8 + i * 14, 11 + i * 14, 24.8, 23)
	d.z("paint_red").tube(-5, -2, 23.6, 22)

static func acc_opt_glint_screen(d: Draw) -> void:
	d.z("metal").tube(-6, 6, 23, 20, 0, 0, 0.8)
	d.z("steel_dark")
	for r in 7:
		for k in 7:
			var u := (k - 3) * 6.0 + (3.0 if r % 2 else 0.0)
			var v := (r - 3) * 5.2
			if u * u + v * v < 300:
				d.at(0, v, u, 0, 90).solid(Draw.gon(0, 0, 3.4, 6, 30), 1, 4.6, 0, [Draw.gon(0, 0, 2.7, 6, 30)]).home()

static func acc_opt_anti_fog_coat(d: Draw) -> void:
	d.z("nickel").tube(-5, 3, 22.4, 20, 0, 0, 0.6).z("paint_blue").tube(3, 5, 22, 19.4)
	d.z("lens_coat").turn([1, 0, 1, 19.6, 2.4, 13, 3.2, 0], 0, 0, 36)
	for v in [Vector2(6, 8), Vector2(-9, 3), Vector2(2, -10)]:
		d.z("mark_white").cx(2.6, 3.4, 1.4, v.x, v.y, 0.1)

static func acc_opt_rain_skirt(d: Draw) -> void:
	d.z("fabric").turn([-46, 24, -44, 27, -30, 25, -16, 28, -4, 26, 8, 30, 10, 29, -4, 24, -16, 25, -30, 22, -44, 24, -46, 24], 0, 0, 40)
	d.z("steel_dark").tube(-40, -36, 27, 24, 0, 0, 0.6).z("rubber").ball(-38, -29, 0, 3.4)

static func acc_opt_scratch_shield(d: Draw) -> void:
	d.z("steel_dark").tube(-4, 2, 22, 20, 0, 0, 0.4).z("glass").cx(1.4, 2.4, 21, 0, 0, 0.1)
	d.z("glass").at(2.6, 14, -10, 0, 0, -24).cx(0, 0.8, 9, 0, 0, 0).home()
	d.z("paint_yellow").at(2, 0, 0, 28).box(0, 1.4, 20, 30, -5, 5, 0.6).home()

static func acc_opt_spare_cell_cap(d: Draw) -> void:
	d.z("steel_dark").tube(-8, 3, 23, 20, 0, 0, 0.8)
	d.z("polymer").box(-10, 2, 21, 40, -9, 9, 2.4)
	d.z("nickel").cx(-4, 4.4, 7, 31, 0, 0.8).z("mark_white").at(4.5, 31, 0, 0, 90).text("+", 0, -3, 0, 1, 6, "steel_dark").home()
	d.z("polymer").cx(3, 6, 22, 0, 0, 1)

static func acc_opt_soft_eyecup(d: Draw) -> void:
	d.z("rubber").turn([-10, 23, -6, 24.4, 6, 23, 10, 25, 16, 23, 20, 25.4, 26, 24, 34, 31, 36, 30, 28, 21, 20, 21, 6, 20, -10, 20, -10, 23], 0, 0, 40)

static func acc_opt_clear_cloth(d: Draw) -> void:
	d.z("steel_dark").tube(-10, -4, 23, 20, 0, 0, 0.6).z("steel_bright").wire([Vector3(-7, -22, 0), Vector3(-7, -30, 3), Vector3(-7, -32, 0), Vector3(-7, -30, -3), Vector3(-7, -22, 0)], 1, 3)
	for i in 5:
		d.z("paint_yellow" if i % 2 else "ivory").at(-7, -32, 0, 0, i * 36.0).solid([-9, 0, 2, 9, 0, 2, 14, -36, 3, 4, -30, 3, -5, -38, 3, -13, -32, 3], -0.8 + (i - 2) * 1.0, 0.4 + (i - 2) * 1.0, 0.3).home()

static func acc_opt_cant_level(d: Draw) -> void:
	d.z("alu").tube(-10, 0, 23.4, 20, 0, 0, 0.8).box(-9, -1, 22, 28, -14, 14, 1.6)
	d.z("steel_dark").screw(-5, -22.6, 5, 1, 2)
	d.move("bubble", "slide", Vector3(0, 0, 1), 5, Vector3.ZERO, [[0.0, 0.0], [0.25, 1.0], [0.75, -1.0], [1.0, 0.0]])
	d.z("mark_white").ball(-4.4, 31, 0, 2.4).still()
	d.z("glow_green").at(-5, 30, 0, 0, 90).cx(-13, 13, 4, 0, 0, 1).z("steel_dark").tube(-14, -11, 5, 3).tube(11, 14, 5, 3).tube(-5, -4, 4.4, 3.4).tube(4, 5, 4.4, 3.4).home()
