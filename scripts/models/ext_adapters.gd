extends RefCounted
## Extenders and adapters: each sits in a socket and offers the same kind of socket again, a little further out.

const C := preload("res://scripts/models/opt_common.gd")
const B := preload("res://scripts/models/brl_common.gd")
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

# ---------------------------------------------------------------- clip-ons for controls

static func ext_shoe_extender(d: Draw) -> void:
	d.move("trigger", "rotate", Vector3(0, 0, 1), -13, Vector3.ZERO, [[0.0, 0.0], [0.08, 0.0], [0.17, 1.0], [0.30, 1.0], [0.45, 0.0], [1.0, 0.0]])
	d.z("paint_orange").solid([9, -12, 1, 14, -12, 1.4, 12, -24, 14, 19, -36, 2, 14, -38, 1, 7, -24, 14], -6, 6, 1.4)
	for i in 4:
		d.z("rubber").box(11.6 + absf(i - 1.5), 14.8 + absf(i - 1.5) * 1.2, -17 - i * 4.4, -15 - i * 4.4, -5, 5, 0.4)
	for s in [1.0, -1.0]:
		d.z("nickel").solid([-4, -18, 1, 11, -17, 1, 11, -21, 1, -4, -22, 1], minf(4.4 * s, 6.2 * s), maxf(4.4 * s, 6.2 * s), 0.5)
	d.still().slot("trigger_group", 0, 0)

static func ext_slide_catch_extender(d: Draw) -> void:
	d.z("nickel").solid([-14, -6, 2, 8, -6, 2, 8, 6, 2, -14, 6, 2], 0, 1.4, 0.4)
	d.z("nickel").solid([-12, 5, 1, -4, 5, 1, -10, 17, 2, -30, 21, 4, -34, 14, 4, -18, 10, 3], 0, 5, 1.1)
	for i in 4:
		d.z("steel_dark").solid(Draw.oblong(-28 + i * 4.4, 16.4 - i * 0.8, 6, 1.4, 74), 4.6, 6, 0.3)
	d.slot("bolt_release", 0, 0, 1.4)

static func ext_tube_extender(d: Draw) -> void:
	d.z("alu").tube(-50, 0, 12, 9.6, 0, 0, 0.8)
	d.z("steel_dark").knurl("x", 0, 0, -10, 0, 13, 28, 0.8, 0.6)
	for i in 4:
		d.z("paint_yellow").tube(-20 - i * 7, -18 - i * 7, 12.4, 11)
	d.slot("buffer", -50, 0)

static func ext_lever_extender(d: Draw) -> void:
	d.move("handle", "slide", Vector3(-1, 0, 0), 46, Vector3.ZERO, [[0.0, 0.0], [0.3, 1.0], [0.5, 1.0], [0.75, 0.0], [1.0, 0.0]])
	d.z("nickel").plan([-10, 6, 1, 6, 6, 1, 6, 11, 2, -14, 15, 3, -30, 42, 5, -42, 42, 5, -26, 11, 5], 5, 9.4, 1.2)
	d.z("rubber").at(-36, 7.2, 40, 0, 0, 0).ball(0, 0, 0, 7.4).home()
	d.z("steel_dark").cy(0, 8.4, 9, 10.6, 2.2, 0.4).cy(-10, 11, 9, 10.6, 2.2, 0.4)
	d.still().slot("charging_handle", 0, 0)

static func ext_spur_extender(d: Draw) -> void:
	d.move("hammer", "rotate", Vector3(0, 0, 1), 58, Vector3.ZERO, [[0.0, 1.0], [0.1, 0.0], [0.3, 0.0], [0.5, 1.0], [1.0, 1.0]])
	d.z("brass").solid([-2, 16, 1, 6, 18, 1, 4, 27, 3, -12, 34, 4, -30, 38, 3, -31, 33, 2, -14, 27, 6], -5.6, 5.6, 1.4)
	for i in 5:
		d.z("steel_dark").solid(Draw.oblong(-27 + i * 4, 36.6 - i * 1.0, 3.4, 1.8, 78), -5, 5, 0.3)
	d.still().slot("firing_pin", 0, 0)

static func ext_heel_extender(d: Draw) -> void:
	d.z("metal").box(-26, 18, -3, 0, -16, 16, 1)
	d.z("metal").strap([-24, -1, -31, -20, -46, -70, -61, -124], 12, 3, 4)
	d.z("polymer").solid([-64, -118, 4, -18, -126, 4, -10, -124, 4, -4, -132, 5, -8, -140, 6, -58, -138, 8], -17, 17, 4)
	d.z("rubber").solid([-58, -136, 3, -10, -138, 3, -14, -144, 3, -54, -143, 3], -13, 13, 1.6)
	d.slot("grip", 0, -3)

static func ext_selector_tab_extender(d: Draw) -> void:
	d.move("selector", "rotate", Vector3(0, 0, 1), 70, Vector3.ZERO, [[0.0, 0.0], [0.2, 1.0], [0.4, 1.0], [0.6, 0.0], [1.0, 0.0]])
	d.z("paint_orange").cz(0, 0, -9.4, -5.6, 7, 0.8).solid([-5, -4, 3, 10, -4, 2, 30, -6, 4, 34, 0, 5, 30, 7, 4, 10, 5, 2, -5, 4, 3], -9.4, -6, 1.2)
	for i in 4:
		d.z("rubber").solid(Draw.oblong(18 + i * 4, 0.4, 10, 1.6, 86), -10.4, -9, 0.2)
	d.still().slot("selector", 0, 0)

static func ext_reach_extender(d: Draw) -> void:
	C.base(d, -26, 26, 8, "alu", "bolt", 2)
	d.z("alu").solid([-26, 6, 1, 26, 6, 1, 78, 12, 2, 78, 18, 2, 14, 19, 5, -22, 14, 3], -8, 8, 1.4, [Draw.oblong(26, 12.6, 34, 5, 4)])
	d.box(26, 78, 15, 19, -9, 9, 0.8).rail(28, 78, 18.4)
	d.slot("foregrip", 54, 24)

static func ext_extension_sleeve(d: Draw) -> void:
	var w := []
	for i in 2:
		for a in [35, 145, 215, 325]:
			w.append(d.win(18 + i * 24, a, 16, 8))
	d.z("metal").shell(Draw.gon(0, 0, 27, 8, 22.5, 4), 4, 58, 2.6, w)
	d.z("paint_orange").tube(0, 5, 26.4, 20, 0, 0, 0.8)
	d.z("steel_dark").knurl("x", 0, 0, 54, 62, 25.4, 34, 0.9, 0.7)
	d.z("metal").rail(4, 56, 23.4)
	d.slot("rail_top", 30, 29).slot("rail_cover_1", 30, 0, 25.4, 90).slot("rail_cover_2", 30, 0, -25.4, -90).slot("rail_cover_3", 30, -25.4, 0, 180).slot("rail_cover_4", 30, 18, 18, 45)
	d.slot("handguard", 62, 0)

static func ext_pull_spacer(d: Draw) -> void:
	for i in 3:
		d.z("nickel" if i % 2 else "metal").cx(-6 - i * 6, -0.4 - i * 6, 22 - (i % 2) * 1.4, 0, 0, 0.8)
	for i in 4:
		d.z("steel_dark").at(0, 0, 0, i * 90.0 + 45).cx(-19.6, 0.4, 2, 17, 0, 0.2).home()
	d.slot("stock", -18, 0).slot("butt_pad", -298, -38)

# ---------------------------------------------------------------- optic adapters: stand on y=0

static func ext_pistol_plate_adapter(d: Draw) -> void:
	d.z("metal").box(-24, 24, 0, 4, -12, 12, 1)
	for v in [Vector2(-18, -7), Vector2(-18, 7), Vector2(18, -7), Vector2(18, 7)]:
		d.z("brass").cy(v.x, v.y, 3.6, 5, 2.4, 0.3)
	d.z("metal").rail(-14, 14, 3.6, 15.6, 4.4, 8)
	d.slot("optic_mount", 0, 8)

static func ext_direct_cut_adapter(d: Draw) -> void:
	d.z("alu").plan([-22, -11, 3, 10, -11, 3, 24, -15, 4, 24, 15, 4, 10, 11, 3, -22, 11, 3], 0, 4, 0.9)
	d.z("steel_dark").cy(18, -9, 3.6, 7, 2, 0.4).cy(18, 9, 3.6, 7, 2, 0.4)
	d.z("paint_blue").plan([-14, -6, 0, 2, 0, 0, -14, 6, 0], 3.9, 4.4, 0.1)
	d.slot("optic", 0, 4.2)

static func ext_thermal_stack_mount(d: Draw) -> void:
	C.base(d, -92, 92, 9, "metal", "bolt", 4)
	d.z("metal").box(-92, 92, 7, 12, -9, 9, 1).rail(-92, -6, 11.6).rail(10, 92, 11.6)
	d.z("copper")
	for i in 3:
		d.box(-5 + i * 4.4, -2.6 + i * 4.4, 10, 22, -10, 10, 0.4)
	d.slot("optic_mount_1", -48, 17.2).slot("optic_mount_2", 52, 17.2)

static func ext_forward_rail_extender(d: Draw) -> void:
	C.base(d, -40, 10, 8, "alu", "bolt", 2)
	d.z("alu").solid([-40, 6, 1, 10, 6, 1, 26, 1, 5, 104, 4, 2, 104, 10, 2, -40, 13, 1], -8.6, 8.6, 1, [Draw.oblong(44, 6.4, 26, 4, 2), Draw.oblong(80, 6.8, 26, 3.4, 1)])
	d.rail(-40, 104, 11)
	d.slot("optic_mount", 66, 16.6)

static func ext_bridge_extender_rail(d: Draw) -> void:
	for s in [1.0, -1.0]:
		C.base(d, minf(56 * s, 84 * s), maxf(56 * s, 84 * s), 9, "metal", "bolt", 2)
	d.z("metal").solid([-84, 7, 1, -56, 7, 1, -40, 16, 8, 40, 16, 8, 56, 7, 1, 84, 7, 1, 84, 14, 2, 60, 22, 3, -60, 22, 3, -84, 14, 2], -9, 9, 1.2).rail(-60, 60, 21.6)
	d.slot("optic_mount", 0, 27.2)

# ---------------------------------------------------------------- rail extenders

static func ext_side_rail_adapter(d: Draw) -> void:
	C.base(d, -24, 24, 7, "metal", "bolt", 2)
	d.z("metal").sec([-4, 5, 1, 20, 5, 2, 24, 1, 3, 24, -20, 2, 19, -20, 2, 19, -2, 3, 12, 0, 1, -4, 9, 1], -24, 24, 1)
	d.at(0, -8, 23.4, 90).rail(-24, 24, 0).home()
	d.slot("rail_side_ext", 0, -8, 29, 90)

static func ext_under_rail_spur(d: Draw) -> void:
	C.base(d, -18, 18, 7, "metal", "bolt", 1)
	d.z("metal").solid([-16, 5, 1, 16, 5, 1, 26, 20, 5, 64, 20, 2, 64, 26, 2, 14, 26, 4, -10, 14, 5], -7, 7, 1.4).rail(16, 64, 25.4)
	d.slot("rail_under2", 40, 31)

static func ext_offset_rail(d: Draw) -> void:
	C.base(d, -22, 22, 8, "alu", "bolt", 2)
	d.z("alu").box(-22, 22, 5, 11, -8, 8, 1)
	d.at(0, 6, 6, 45).z("alu").box(-22, 22, -4, 15, -7, 7, 1.4).rail(-22, 22, 14.4).home()
	d.z("paint_yellow").text("45", 0, 1.4, 13.6, 1, 5)
	d.slot("rail_offset", 0, 6 + 20 * cos(PI / 4), 6 + 20 * sin(PI / 4), 45)

static func ext_quad_sleeve(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 11, -4, 13, 4, 13], 6, 32)
	d.z("alu").shell(Draw.rect(-18, 18, -18, 18, 8), 2, 78, 3, [d.win(24, 45, 16, 6), d.win(54, 45, 16, 6), d.win(24, 135, 16, 6), d.win(54, 135, 16, 6), d.win(24, 225, 16, 6), d.win(54, 225, 16, 6), d.win(24, 315, 16, 6), d.win(54, 315, 16, 6)])
	d.z("steel_dark").tube(2, 82, 9, 5)
	for a in [0.0, 90.0, 180.0]:
		d.at(0, 0, 0, a).z("alu").rail(6, 76, 17.4).home()
	d.z("metal").tube(76, 82, 16, 5, 0, 0, 0.8)
	B.nose(d, 98, 4.6)
	d.slot("rail_top", 40, 23).slot("rail_side", 40, 0, 23, 90).slot("rail_under", 40, -23, 0, 180)

static func ext_pistol_rail_clip(d: Draw) -> void:
	d.z("polymer").sec([-15, -14, 3, 15, -14, 3, 15, 6, 2, 12, 6, 1, 12, -8, 2, -12, -8, 2, -12, 6, 1, -15, 6, 2], -26, 26, 1.2)
	d.z("steel_dark").screw2(-14, 0, 15, 3).screw2(14, 0, 15, 3)
	d.at(0, 0, 0, 180).z("polymer").rail(-26, 26, 13.4).home()
	d.slot("rail_clip", 0, -19, 0, 180)

static func ext_quick_detach_riser(d: Draw) -> void:
	C.base(d, -20, 20, 8, "alu", "none")
	d.move("lever", "rotate", Vector3(0, 0, 1), 120, Vector3(-8, 1, 0), TURN)
	d.z("paint_red").cz(-8, 1, 12, 18, 5.4, 0.8).solid([-10, 5, 2, 4, 5, 2, 24, 3, 3, 24, -2, 3, 4, -3, 2, -10, -3, 2], 14, 17.4, 0.8).still()
	d.z("alu").solid([-20, 6, 1, 20, 6, 1, 14, 16, 5, 20, 26, 1, -20, 26, 1, -14, 16, 5], -8, 8, 1.2).rail(-20, 20, 25.4)
	d.slot("rail_qd", 0, 31)

static func ext_stacked_bridge(d: Draw) -> void:
	C.base(d, -34, 34, 8, "metal", "bolt", 2)
	for x in [-28.0, 28.0]:
		d.z("steel_bright").cy(x, -6, 6, 30, 3, 0.4).cy(x, 6, 6, 30, 3, 0.4)
	d.z("metal").box(-34, 34, 6, 10, -9, 9, 1).box(-34, 34, 17, 20, -9, 9, 1).box(-34, 34, 28, 32, -9, 9, 1).rail(-34, 34, 31.4)
	d.slot("rail_bridge", 0, 37)

static func ext_folding_rail(d: Draw) -> void:
	C.base(d, -22, 22, 8, "metal", "bolt", 2)
	d.z("steel_dark").cx(-22, 22, 4, 11, -9, 0.6)
	d.move("fold", "rotate", Vector3(1, 0, 0), -88, Vector3(0, 11, -9), TURN)
	d.z("metal").box(-22, 22, 9, 14, -9, 10, 1.2).rail(-22, 22, 13.4).still()
	d.z("paint_orange").box2(-6, 6, 8, 12, 9, 12.6, 1)
	d.slot("rail_fold", 0, 19)

static func ext_heat_safe_rail(d: Draw) -> void:
	C.base(d, -26, 26, 7, "metal", "bolt", 2)
	for i in 4:
		for s in [-6.0, 6.0]:
			d.z("ivory").turn_y([5, 4, 7, 4, 8, 3, 10, 4, 11, 3, 13, 4, 15, 4], -20 + i * 13.4, s, 14)
	d.z("copper").box(-26, 26, 9, 10.4, -12, 12, 0.3)
	d.z("alu").box(-26, 26, 14.6, 18, -9, 9, 0.8).rail(-26, 26, 17.4)
	d.slot("rail_cool", 0, 23)

# ---------------------------------------------------------------- muzzle adapters: rear on the barrel's shoulder

static func _collar(d: Draw, zone := "metal", r := 12.0, x1 := 6.0) -> void:
	B.tube(d.z(zone), [-6, r - 1.4, -4, r, x1, r], 6.4, 32)

static func ext_barrel_extension_sleeve(d: Draw) -> void:
	_collar(d, "metal", 12.6, 14)
	B.tube(d.z("metal"), [14, 10, 120, 9.4, 123, 9.4], 4.6, 32)
	for i in 6:
		d.z("steel_dark").at(0, 0, 0, i * 60.0).box(26, 108, 9, 10.4, -1.2, 1.2, 0.2).home()
	B.nose(d, 140, 4.6)

static func ext_telescoping_extender(d: Draw) -> void:
	_collar(d, "metal", 14, 10)
	B.tube(d.z("metal"), [10, 14, 46, 14, 47, 13], 6, 32)
	B.tube(d.z("nickel"), [44, 11.6, 82, 11.6, 83, 11], 5.4, 32)
	B.tube(d.z("steel_bright"), [80, 9.4, 112, 9.4], 4.6, 32)
	d.z("paint_orange").tube(40, 44, 14.8, 13).tube(76, 80, 12.4, 11)
	B.nose(d, 128, 4.6)

static func ext_standoff_extender(d: Draw) -> void:
	_collar(d, "metal", 15, 8)
	for i in 3:
		d.at(0, 0, 0, i * 120.0 + 90).z("steel_bright").cx(6, 60, 2.8, 11.6, 0, 0.3).z("steel_dark").cx(4, 9, 4, 11.6, 0, 0.6).cx(56, 62, 4, 11.6, 0, 0.6).home()
	d.z("steel_dark").tube(6, 60, 6.4, 4.6)
	d.z("metal").tube(58, 66, 15, 4.6, 0, 0, 1)
	B.nose(d, 82, 4.6)

static func ext_thread_bridge_m_to_s(d: Draw) -> void:
	_collar(d, "nickel", 11.4, 6)
	d.z("nickel").sec(Draw.gon(0, 0, 12.6, 6, 30, 0.6), 4, 14, 0.8, [d.circ(0, 0, 4.6, 16)])
	B.nose(d, 30, 4.6)

static func ext_thread_bridge_l_to_s(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 16, -4, 18, 8, 18, 9, 16, 14, 16, 15, 13, 20, 13, 21, 10, 26, 10], 6.4, 36)
	for x in [9, 15, 21]:
		d.z("copper").tube(x, x + 1.4, 17.4 - (x - 9) * 0.5, 9)
	B.nose(d, 42, 4.6)

static func ext_quick_detach_mount(d: Draw) -> void:
	_collar(d, "metal", 12.4, 8)
	for i in 3:
		d.at(0, 0, 0, i * 120.0).z("metal").box(8, 20, 8, 13.6, -5, 5, 1).home()
	d.move("ring", "rotate", Vector3(1, 0, 0), 60, Vector3.ZERO, TURN)
	d.z("steel_dark").knurl("x", 0, 0, 10, 17, 14.6, 30, 1, 0.8).z("paint_red").at(0, 0, 0, 40).box(11, 16, 13.8, 16, -2, 2, 0.4).home().still()
	d.z("metal").tube(8, 24, 9.4, 4.6)
	B.nose(d, 40, 4.6)

static func ext_piston_lock_booster_mount(d: Draw) -> void:
	_collar(d, "metal", 12, 6)
	d.move("booster", "slide", Vector3(1, 0, 0), 7, Vector3.ZERO, [[0.0, 0.0], [0.1, 1.0], [0.5, 0.0], [1.0, 0.0]])
	d.z("copper").coil(8, 34, 10.6, 1.5, 5)
	d.still().z("steel_bright").tube(4, 40, 7.6, 4.6).z("metal").tube(34, 44, 13, 4.6, 0, 0, 1)
	B.nose(d, 60, 4.6)

static func ext_ratchet_dial_mount(d: Draw) -> void:
	_collar(d, "metal", 11.4, 8)
	for i in 16:
		d.z("nickel").at(0, 0, 0, i * 22.5).solid([8, 8, 0, 13, 8, 0, 13, 15, 0.3, 9, 13, 0], -1.4, 1.4, 0.2).home()
	d.z("brass").knurl("x", 0, 0, 14, 24, 15, 20, 1.4, 1)
	for i in 5:
		d.z("mark_white").at(0, 0, 0, 30 + i * 18.0).box(15, 23, 14.6, 15.4, -0.4, 0.4, 0).home()
	d.z("metal").tube(22, 28, 10, 4.6)
	B.nose(d, 44, 4.6)

static func ext_rapid_swap_shuttle(d: Draw) -> void:
	_collar(d, "metal", 12, 8)
	d.z("metal").sec(Draw.oblong(0, 22, 74, 28, 90), 6, 16, 1.4, [d.circ(0, 0, 4.6, 16)])
	d.z("steel_dark").cz(11, 22, -15, 15, 3.4, 0.6)
	# a threaded stub at each end of the plate; the devices are parts of their own
	for y in [0.0, 44.0]:
		d.z("nickel").tube(16, 20, 9.4, 4.6, y, 0, 0.8)
		d.z("steel_bright").tube(20, 32, 6.4, 4.6, y, 0, 0.6)
		for i in 4:
			d.tube(21.6 + i * 2.6, 22.6 + i * 2.6, 6.9, 6.0, y, 0, 0.2)
	d.z("paint_orange").side2(d.circ(11, 34, 2.6, 12), 14.8, 16, 0.2)
	d.slot("muzzle_a", 20, 0).slot("muzzle_b", 20, 44)

static func ext_shim_alignment_ring(d: Draw) -> void:
	for i in 5:
		d.z("nickel" if i % 2 else "brass").tube(-4 + i * 3.4, -1.2 + i * 3.4, 14 - (i % 2) * 1.4, 6.4, 0, 0, 0.4)
	d.z("metal").tube(12.4, 18, 11, 4.6, 0, 0, 0.6)
	d.z("paint_blue").at(0, 0, 0, 0).box(-4, 13, 13.6, 14.8, -1, 1, 0.2).home()
	B.nose(d, 34, 4.6)

static func ext_thread_bridge_s_to_s_light(d: Draw) -> void:
	var w := []
	for i in 6:
		w.append(d.win(7, i * 60.0, 9, 5, 2.4))
	d.z("alu").shell(d.circ(0, 0, 10, 28), -4, 18, 2.6, w)
	d.z("paint_green").tube(-5, -3, 10.4, 7)
	d.z("alu").tube(12, 18, 8, 4.6)
	B.nose(d, 34, 4.6)

static func ext_thread_bridge_chk_to_m(d: Draw) -> void:
	var p := [-32, 8.9]
	for i in 5:
		p.append_array([-12 + i * 2, 9.4, -11.2 + i * 2, 9.4, -10.8 + i * 2, 8.9])
	p.append_array([0, 9.4])
	B.tube(d.z("steel_bright"), p, 7.8, 28)
	d.z("metal").sec(Draw.gon(0, 0, 14.6, 8, 22.5, 0.8), 0, 12, 1, [d.circ(0, 0, 7, 18)])
	B.tube(d.z("metal"), [12, 13, 24, 9, 27, 9], 4.6, 30)
	d.z("paint_red").tube(12, 14, 13.4, 11)
	B.nose(d, 43, 4.6)

static func ext_pinned_permanent_mount(d: Draw) -> void:
	B.tube(d.z("metal"), [-10, 10, -6, 12.6, 22, 12.6, 25, 9], 4.6, 34)
	for a in [0.0, 90.0, 180.0, 270.0]:
		d.z("steel_bright").at(6, 0, 0, a).turn_y([11, 3, 13, 3, 13.8, 2, 14, 0], 0, 0, 14).home()
	for i in 9:
		d.z("copper").at(-6.4, 0, 0, i * 40.0).ball(0, 12, 0, 2.2).home()
	B.nose(d, 41, 4.6)

static func ext_torque_lock_ring(d: Draw) -> void:
	_collar(d, "metal", 11, 6)
	for i in 8:
		d.z("steel_dark").at(0, 0, 0, i * 45.0).box(2, 14, 11, 15.4, -3.4, 3.4, 1).home()
	d.z("steel_dark").tube(2, 14, 12.6, 6)
	d.z("paint_yellow").wire([Vector3(8, 15.6, 0), Vector3(16, 13, 6), Vector3(22, 9.4, 8)], 1, 4)
	d.z("metal").tube(14, 24, 10, 4.6, 0, 0, 0.8)
	B.nose(d, 40, 4.6)
