extends RefCounted
## Lights and lasers. They stand on a rail at y=0 (+Y is away from the gun) and shine toward +X.

const C := preload("res://scripts/models/opt_common.gd")
const B := preload("res://scripts/models/brl_common.gd")
const BLINK := [[0.0, 0.0], [0.05, 1.0], [0.2, 0.0], [1.0, 0.0]]

## Turned lamp body along X at height h with a recessed lens in front. prof is [x, r, ...] from back to front.
static func _lamp(d: Draw, zone: String, h: float, prof: Array, glow := "screen", deep := 4.0, segs := 32) -> void:
	var n := prof.size()
	var x1: float = prof[n - 2]
	var r1: float = prof[n - 1]
	var p := [prof[0], 0]
	p.append_array(prof)
	p.append_array([x1, r1 - 1.6, x1 - deep, r1 - 2.6, x1 - deep, 0])
	d.z(zone).turn(p, h, 0, segs, 30)
	d.z(glow).turn([x1 - deep + 0.1, 0, x1 - deep + 0.1, r1 - 2.8, x1 - deep + 1.0, (r1 - 2.8) * 0.6, x1 - deep + 1.4, 0], h, 0, segs)

static func lgt_pinpoint_torch(d: Draw) -> void:
	C.base(d, -16, 14, 8, "alu", "bolt", 1)
	_lamp(d, "alu", 18, [-52, 9, -50, 10.6, -36, 10.6, -35, 9.6, 14, 9.6, 16, 10.6, 74, 10.6, 78, 12, 84, 12], "glow_amber", 14)
	d.z("steel_dark").knurl("x", 18, 0, -48, -38, 11.2, 26, 0.7, 0.6).knurl("x", 18, 0, 20, 40, 11, 26, 0.6, 0.4)
	d.z("rubber").cx(-55, -51, 6, 18, 0, 1)
	for i in 3:
		d.z("nickel").tube(50 + i * 6, 52 + i * 6, 11.4, 10, 18)
	d.lens("lamp", 80, 18, 0, 9)

static func lgt_floodlamp(d: Draw) -> void:
	C.base(d, -20, 20, 8, "metal", "thumb", 1)
	d.z("metal").box(-22, 14, 9, 45, -26, 26, 5)
	d.box(12, 22, 6, 48, -30, 30, 4)
	for i in 3:
		for k in 2:
			d.z("glow_amber").box(21, 23, 10.6 + k * 17.6, 25.6 + k * 17.6, -26 + i * 17.8, -10 + i * 17.8, 1.4)
	d.z("steel_dark")
	for i in 6:
		d.box(-27, -20, 12 + i * 5.4, 14.4 + i * 5.4, -22, 22, 0.6)
	d.box(18, 36, 47, 49.4, -31, 31, 0.8)
	d.lens("lamp", 23, 26, 0, 22)

static func lgt_strobe_light(d: Draw) -> void:
	C.base(d, -18, 18, 7, "polymer", "bolt", 1)
	d.z("polymer").loft([[-30, 16, 0, 8, 10, 3], [-24, 17, 0, 11, 13, 3], [20, 17, 0, 11, 13, 3], [28, 17, 0, 12, 14, 3]], 2, 4)
	d.z("steel_dark").cx(27, 34, 12, 17, 0, 1)
	d.move("flash", "slide", Vector3(1, 0, 0), 2, Vector3.ZERO, BLINK)
	d.z("glow_violet")
	for i in 8:
		d.at(0, 17, 0, i * 45.0).solid([33, 2, 0, 36, 2, 0, 36, 10, 0, 33, 10, 0], -1.4, 1.4, 0.4).home()
	d.still().z("paint_yellow").solid([-14, 14, 0, -4, 14, 0, -6, 19, 0, 3, 19, 0, -10, 27, 0, -7, 20, 0, -14, 20, 0], 12.4, 13.6, 0.2)
	d.lens("lamp", 36, 17, 0, 10)

static func lgt_ir_illuminator(d: Draw) -> void:
	C.base(d, -22, 18, 7, "fabric", "bolt", 1)
	d.z("fabric").sec([-13, 7, 3, 13, 7, 3, 15, 24, 4, 9, 31, 4, -9, 31, 4, -15, 24, 4], -30, 26, 2)
	d.z("steel_dark").cx(25, 34, 10, 19, 0, 1)
	d.z("paint_red").cx(33, 35, 8.4, 19, 0, 0.6)
	for i in 6:
		var a := i * TAU / 6
		d.z("hole").cx(34.6, 35.4, 1.6, 19 + sin(a) * 5, cos(a) * 5, 0)
	d.z("steel_dark").text("IR", -8, 15, 14.4, 1, 6, "mark_white").text("IR", -8, 15, 14.4, -1, 6, "mark_white")
	d.z("rubber").box(-26, -14, 30, 33, -6, 6, 1)
	d.lens("irlamp", 35.5, 19, 0, 8)

static func lgt_micro_light(d: Draw) -> void:
	C.base(d, -12, 12, 5, "polymer", "bolt", 1)
	d.z("polymer").box(-14, 10, 4, 18, -10, 10, 3)
	_lamp(d, "steel_dark", 12, [6, 7, 8, 8.4, 18, 8.4], "glow_amber", 3, 24)
	d.z("paint_orange").box2(-15.4, -9, 8, 14, 8, 11, 1)
	d.lens("lamp", 18, 12, 0, 6)

static func lgt_red_filter_light(d: Draw) -> void:
	C.base(d, -16, 14, 8, "metal", "bolt", 1)
	_lamp(d, "metal", 19, [-40, 8, -38, 10, 10, 10, 20, 15, 34, 15], "glow_red")
	d.move("filter", "rotate", Vector3(0, 0, 1), 96, Vector3(35, 35, 0), [[0.0, 1.0], [0.3, 0.0], [0.7, 0.0], [1.0, 1.0]])
	d.z("steel_dark").cz(35, 35, -5, 5, 2, 0.3).tube(35, 39, 15.4, 12.6, 19, 0, 0.6)
	d.z("paint_red").cx(36.4, 37.6, 12.8, 19, 0, 0.1).still()
	d.z("rubber").box(-20, 0, 27.6, 31, -5, 5, 1.4)
	d.lens("lamp", 38, 19, 0, 12)

static func lgt_pressure_switch_light(d: Draw) -> void:
	C.base(d, -14, 14, 8, "alu", "lever", 1)
	_lamp(d, "steel_dark", 18, [-34, 8, -32, 9.6, 8, 9.6, 14, 13, 30, 13], "glow_amber")
	for i in 4:
		d.z("steel_dark").tube(16 + i * 3.4, 18 + i * 3.4, 14.4, 12.6, 18)
	d.z("rubber").wire([Vector3(-34, 18, 0), Vector3(-46, 18, 2), Vector3(-54, 10, 8), Vector3(-60, 5, 0), Vector3(-66, 5, 0)], 2, 6)
	d.z("rubber").loft([[-64, 4, 0, 3, 7, 2.8], [-68, 5, 0, 4.4, 10, 2.8], [-94, 5, 0, 4.4, 10, 2.8], [-98, 4, 0, 3, 7, 2.8]], 2, 2)
	for i in 4:
		d.z("paint_red").box(-91 + i * 6, -88.6 + i * 6, 8.6, 10.2, -6, 6, 0.4)
	d.lens("lamp", 30, 18, 0, 11)

static func lgt_beacon_light(d: Draw) -> void:
	C.base(d, -18, 18, 7, "metal", "bolt", 1)
	d.z("metal").turn_y([6, 15, 12, 17, 16, 17, 18, 14], 0, 0, 30)
	d.z("glow_red").turn_y([16, 11, 32, 11, 38, 8, 41, 0], 0, 0, 24)
	d.z("steel_dark")
	for i in 4:
		d.at(0, 0, 0, 0, i * 90.0 + 45).box(11.6, 14.4, 15, 42, -1.4, 1.4, 0.5).home()
	d.turn_y([41, 15, 42, 16, 44, 16, 45, 13, 45, 0], 0, 0, 28)
	d.move("spin", "rotate", Vector3(0, 1, 0), 360, Vector3.ZERO, [[0.0, 0.0], [1.0, 1.0]])
	d.z("nickel").solid([-6, 18, 1, 6, 18, 1, 6, 36, 1, -6, 36, 1], -12.6, -11.4, 0.3).still()
	d.lens("lamp", 12, 28, 0, 8)

static func lgt_solar_lamp(d: Draw) -> void:
	C.base(d, -24, 24, 7, "alu", "bolt", 2)
	d.z("alu").box(-32, 28, 6, 22, -14, 14, 3)
	_lamp(d, "steel_dark", 14, [24, 9, 26, 11, 36, 11], "glow_amber", 3)
	d.at(-4, 24, 0, 18).z("steel_dark").box(-34, 34, 0, 3, -22, 22, 0.8)
	for i in 4:
		for k in 3:
			d.z("paint_blue").box(-31 + i * 15.6, -17 + i * 15.6, 2.6, 3.8, -20 + k * 13.6, -7.4 + k * 13.6, 0.2)
	d.home().z("glow_green").cz(-26, 14, 13.6, 14.6, 1.6, 0.2)
	d.lens("lamp", 36, 14, 0, 8)

static func lgt_muzzle_lamp(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 11, -4, 13, 6, 13, 8, 17, 40, 17, 42, 15], 6, 36)
	d.z("glow_amber").tube(39.6, 41.4, 14, 8, 0, 0, 0)
	for i in 8:
		d.z("steel_dark").at(0, 0, 0, i * 45.0).box(40, 44, 6.6, 16, -0.9, 0.9, 0.3).home()
	for i in 3:
		d.z("copper").tube(12 + i * 8, 15 + i * 8, 18.4, 16)
	d.lens("lamp", 42, 0, 0, 14)

static func lgt_combo_light_laser(d: Draw) -> void:
	C.base(d, -20, 20, 7, "polymer", "bolt", 1)
	d.z("polymer").sec([-15, 6, 3, 15, 6, 3, 15, 24, 4, 6, 36, 4, -6, 36, 4, -15, 24, 4], -34, 20, 2.4)
	_lamp(d, "steel_dark", 17, [16, 12, 18, 14, 30, 14], "glow_amber", 4)
	d.z("steel_dark").cx(16, 26, 5, 33, 0, 0.6).z("glow_red").cx(25.4, 26.4, 2.6, 33, 0, 0.2)
	d.z("paint_orange").box2(-26, -12, 14, 18, 14, 17, 0.8)
	d.z("mark_white").text("L+", 0, 14, 15, 1, 5).text("L+", 0, 14, 15, -1, 5)
	d.lens("lamp", 30, 17, 0, 11).lens("beam", 26.6, 33)

# ---------------------------------------------------------------- lasers

static func _eye(d: Draw, x: float, y: float, zz := 0.0, r := 4.0, glow := "glow_red", kind := "beam") -> void:
	d.z("steel_dark").cx(x - 6, x, r, y, zz, 0.6).z(glow).cx(x - 0.6, x + 0.5, r * 0.5, y, zz, 0.2).lens(kind, x + 0.6, y, zz, r * 0.5)

static func lsr_red_dot_beam(d: Draw) -> void:
	C.base(d, -18, 18, 6, "alu", "bolt", 1)
	d.z("alu").cx(-32, 28, 9, 16, 0, 1.6)
	for i in 5:
		d.z("paint_red").tube(-20 + i * 8, -17 + i * 8, 9.6, 8, 16)
	_eye(d, 33, 16)
	d.z("rubber").cx(-37, -31, 6, 16, 0, 1.2)

static func lsr_green_beam(d: Draw) -> void:
	C.base(d, -20, 20, 7, "paint_green", "bolt", 1)
	d.z("paint_green").solid([-34, 6, 2, 30, 6, 2, 34, 14, 4, 24, 28, 4, -30, 24, 4], -12, 12, 3)
	_eye(d, 37, 14, 0, 6, "glow_green")
	for i in 4:
		d.z("steel_dark").side2(Draw.oblong(-16 + i * 7, 15, 12, 2.4, 70), 11.6, 12.6, 0.3)

static func lsr_ir_pointer(d: Draw) -> void:
	C.base(d, -26, 22, 7, "fabric", "lever", 1)
	d.z("fabric").box(-34, 26, 6, 26, -16, 16, 3)
	_eye(d, 31, 18, -8, 5, "glow_violet", "irbeam")
	d.z("steel_dark").cx(24, 30, 6.6, 15, 7, 0.8).z("hole").cx(29.6, 30.4, 4.6, 15, 7, 0)
	d.z("steel_dark").knurl("y", -14, 0, 25, 31, 7, 18, 0.8, 0.6).knurl("z", 6, 18, 15, 20, 4.4, 14, 0.7, 0.5)

static func lsr_frame_core_laser(d: Draw) -> void:
	C.base(d, -24, 24, 3, "polymer", "none")
	d.z("polymer").solid([-28, 2, 1, 26, 2, 1, 26, 10, 3, 14, 13, 3, -22, 9, 4], -10, 10, 2.4)
	_eye(d, 28, 6.4, 0, 3, "glow_red")
	d.z("paint_red").box2(-18, -10, 4, 7.4, 9.6, 11.4, 0.6)

static func lsr_clip_guard_laser(d: Draw) -> void:
	d.z("metal").box(-16, 16, -9, 4, 11, 15, 1.2).box(-16, 16, -9, 4, -15, -11, 1.2).box(-16, 16, 0, 5, -15, 15, 1.2)
	d.z("steel_bright").cz(-8, -5, -18, 18, 1.8, 0.3).cz(8, -5, -18, 18, 1.8, 0.3).z("steel_dark").knurl("z", -8, -5, 16, 20, 4, 14, 0.7).knurl("z", 8, -5, 16, 20, 4, 14, 0.7)
	d.z("polymer").loft([[-22, 11, 0, 5, 9, 3], [-16, 13, 0, 8, 12, 3], [14, 13, 0, 8, 12, 3], [22, 12, 0, 6, 9, 3]], 2, 4)
	_eye(d, 26, 12)

static func lsr_pulse_beam(d: Draw) -> void:
	C.base(d, -20, 20, 7, "metal", "bolt", 1)
	for i in 6:
		d.z("metal" if i % 2 else "nickel").cx(-34 + i * 10, -25 + i * 10, 11 if i % 2 else 8.4, 17, 0, 1)
	for i in 3:
		d.z("glow_blue").tube(-32 + i * 20, -29 + i * 20, 9, 7.6, 17)
	_eye(d, 32, 17, 0, 5.4, "glow_blue")

static func lsr_range_ping_laser(d: Draw) -> void:
	C.base(d, -26, 26, 7, "polymer", "bolt", 2)
	d.z("polymer").box(-34, 24, 6, 32, -15, 15, 3)
	d.z("steel_dark").tube(22, 32, 10, 7, 20, 5, 0.6).z("lens_coat").cx(26, 28, 7.2, 20, 5, 0.1)
	_eye(d, 31, 24, -9, 4)
	d.z("screen").box(-35, -33, 13, 28, -10, 10, 0.4)
	d.at(-35, 0, 0, 0, -90).live("240", 0, 17, 0, 1, 6, "glow_green").home()
	d.z("paint_orange").cy(-8, 0, 31, 35, 6, 1)

static func lsr_dual_spectrum_laser(d: Draw) -> void:
	C.base(d, -22, 22, 7, "metal", "bolt", 1)
	for s in [1.0, -1.0]:
		d.z("metal").cx(-34, 26, 8, 15, 8.6 * s, 1.4)
		_eye(d, 30, 15, 8.6 * s, 5, "glow_red" if s > 0 else "glow_violet", "beam" if s > 0 else "irbeam")
	d.move("knob", "rotate", Vector3(0, 1, 0), 90, Vector3(-6, 0, 0), [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("steel_dark").cy(-6, 0, 19, 26, 8, 1).z("mark_white").box(-6.8, -5.2, 25.8, 26.6, 0, 7, 0).still()

static func lsr_spread_fan_laser(d: Draw) -> void:
	C.base(d, -20, 20, 7, "alu", "bolt", 1)
	d.z("alu").plan([-30, -9, 3, -30, 9, 3, 12, 14, 3, 26, 28, 4, 32, 20, 3, 34, 0, 20, 32, -20, 3, 26, -28, 4, 12, -14, 3], 6, 22, 2)
	for i in 5:
		d.at(8, 14, 0, 0, 48 - i * 24.0)
		_eye(d, 29 - absf(i - 2) * 1.6, 0, 0, 3.6, "glow_red")
		d.home()

static func lsr_grip_laser(d: Draw) -> void:
	C.base(d, -16, 16, 7, "rubber", "bolt", 1)
	d.z("rubber").at(0, 5, 0, 0, 0, 82).loft([[0, 0, 0, 12, 11, 3], [14, 0, 0, 12, 12, 2.6], [58, 0, 0, 13, 13, 2.6], [70, 0, 0, 12, 12, 3]], 3, 5).home()
	d.z("steel_dark").cx(-8, 12, 6, 13, 0, 0.8)
	_eye(d, 16, 13, 0, 4.4)
	d.move("squeeze", "slide", Vector3(-1, 0, 0), 2, Vector3.ZERO, BLINK)
	d.z("paint_red").at(18, 0, 0, 0, 0, -8).box(-1, 2, 26, 60, -5, 5, 1).home().still()

static func lsr_rainbow_laser(d: Draw) -> void:
	C.base(d, -20, 20, 7, "ivory", "bolt", 1)
	d.z("ivory").cx(-34, -26, 12, 18, 0, 2).cx(24, 30, 12, 18, 0, 2)
	var z := ["glow_red", "paint_orange", "paint_yellow", "glow_green", "glow_blue", "glow_violet"]
	for i in 6:
		d.z(z[i]).cx(-26 + i * 8.4, -18 + i * 8.4, 11, 18, 0, 0.8)
		_eye(d, 33, 18 + sin(i * TAU / 6) * 6.4, cos(i * TAU / 6) * 6.4, 2.6, z[i])
