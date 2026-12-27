extends RefCounted
## Clip-on rail covers. The rail's top is y=0; the clips grip its edges at z = +-13 and the cover grows up from it. About 60 long.

const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

static func _clip(d: Draw, zone: String, h := 5.0, x0 := -31.0, x1 := 31.0, r := 2.4) -> void:
	d.z(zone).sec([-13, -4, 1, -10.4, -4, 0.4, -10.6, 0, 0.2, 10.6, 0, 0.2, 10.4, -4, 0.4, 13, -4, 1, 13, h - 1.4, r, 10, h, r, -10, h, r, -13, h - 1.4, r], x0, x1, 1)

static func rcov_ribbed_slip_cover(d: Draw) -> void:
	_clip(d, "polymer", 4)
	for i in 9:
		d.z("polymer").box(-28 + i * 6.6, -24.6 + i * 6.6, 3, 6.6, -11.4, 11.4, 1.2)

static func rcov_foam_hush_panel(d: Draw) -> void:
	_clip(d, "steel_dark", 3)
	d.z("fabric").loft([[-32, 6, 0, 3, 10, 3], [-26, 7, 0, 5, 13, 2.8], [26, 7, 0, 5, 13, 2.8], [32, 6, 0, 3, 10, 3]], 3, 3)
	for i in 3:
		for k in 2:
			d.z("steel_dark").plan(d.circ(-18 + i * 18, -5 + k * 10, 1.8, 10), 11.4, 12.2, 0)

static func rcov_heat_guard_panel(d: Draw) -> void:
	_clip(d, "metal", 3)
	for x in [-24, 0, 24]:
		for s in [-8, 8]:
			d.z("ivory").cy(x, s, 2.4, 8, 3, 0.3)
	d.z("steel_bright").box(-31, 31, 7.6, 9.6, -13, 13, 0.8)
	for i in 6:
		d.z("hole").plan(Draw.oblong(-22 + i * 9, 0, 17, 3.2, 90), 9.5, 9.7, 0)

static func rcov_snap_reserve_cover(d: Draw) -> void:
	_clip(d, "polymer", 5)
	d.move("tab", "rotate", Vector3(0, 0, 1), 34, Vector3(-20, 5, 0), TURN)
	d.z("paint_orange").solid([-22, 4, 1, 12, 4, 2, 24, 9, 2, 22, 12, 2, 8, 8, 4, -22, 8, 2], -7, 7, 1.2).still()
	d.z("steel_bright").box2(-8, 8, -3, 2, 12.8, 14.6, 0.6)

static func rcov_sealed_dust_cover(d: Draw) -> void:
	_clip(d, "rubber", 3, -34, 34)
	d.z("alu").box(-30, 30, 2.4, 8, -11, 11, 2)
	for v in [Vector2(-24, -7), Vector2(24, -7), Vector2(-24, 7), Vector2(24, 7)]:
		d.z("steel_dark").cy(v.x, v.y, 7.6, 9, 2, 0.3)
	d.z("rubber").box(-33.4, 33.4, -1, 2.6, -14.4, 14.4, 1)

static func rcov_pocket_cover(d: Draw) -> void:
	_clip(d, "polymer", 14, -31, 31, 3)
	d.z("steel_dark").box(-25, 25, 13.4, 14.4, -9, 9, 0.2)
	d.move("lid", "rotate", Vector3(1, 0, 0), -104, Vector3(0, 14.6, -11), TURN)
	d.z("alu").box(-28, 28, 14.2, 17, -11, 12, 1).z("paint_red").box(-7, 7, 11, 17.4, 11.6, 14, 0.8).still()
	d.z("steel_bright").cx(-28, 28, 1.6, 14.6, -11.6, 0.3)

static func rcov_stipple_cover(d: Draw) -> void:
	_clip(d, "steel_dark", 5)
	for i in 10:
		for k in 4:
			d.z("rubber").at(-27 + i * 6, 5, -8 + k * 5.4 + (1.4 if i % 2 else -1.4)).turn_y([-1, 2.3, 0.6, 2.0, 2.2, 0], 0, 0, 6).home()

static func rcov_low_anti_snag_cover(d: Draw) -> void:
	d.z("alu").sec([-13, -4, 1, -10.4, -4, 0.4, -10.6, 0, 0.2, 10.6, 0, 0.2, 10.4, -4, 0.4, 13, -4, 1, 11.6, 1.4, 3, 0, 3.4, 20, -11.6, 1.4, 3], -26, 26, 0.6)
	d.z("alu").loft([[-34, -0.6, 0, 1, 8, 2.4], [-26, 0, 0, 3.2, 12, 2.4], [26, 0, 0, 3.2, 12, 2.4], [34, -0.6, 0, 1, 8, 2.4]], 1, 4)
	d.z("paint_blue").box(-14, 14, 2.9, 3.7, -1, 1, 0.2)

static func rcov_glow_index_cover(d: Draw) -> void:
	_clip(d, "steel_dark", 5)
	d.z("glow_green").box(-28, 28, 4.6, 5.8, -11, -9, 0.3).box(-28, 28, 4.6, 5.8, 9, 11, 0.3)
	for i in 4:
		d.at(0, 0, 0, -90).text(str(i + 1), -21 + i * 14, -3.4, 5, 1, 7, "glow_green").home()
	for i in 3:
		d.z("nickel").box(-14.6 + i * 14, -13.6 + i * 14, 4.6, 5.6, -7, 7, 0.1)

static func rcov_armor_plate_cover(d: Draw) -> void:
	_clip(d, "metal", 5)
	for i in 3:
		d.z("metal").solid([-30 + i * 20, 4, 0.6, -11 + i * 20, 4, 0.6, -9 + i * 20, 9.6, 1, -28 + i * 20, 11.4, 1], -15, 15, 1.4)
		d.z("nickel").cy(-20 + i * 20, -9, 9, 12.4, 2.8, 0.8).cy(-20 + i * 20, 9, 9, 12.4, 2.8, 0.8)
