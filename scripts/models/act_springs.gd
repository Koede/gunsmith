extends RefCounted
## Buffers (front face x=0, they run back to about x=-100, 10 round), recoil springs (centred, x -40..40, 8 round),
## gas parts (sit on the barrel at y=0, low enough to hide under a handguard) and chamber pieces (centred, x -25..25).
## All of them are toy-like stand-ins to look at in the exploded view, not working internals.

const KICK := [[0.0, 0.0], [0.12, 0.0], [0.3, 1.0], [0.42, 1.0], [0.6, 0.0], [1.0, 0.0]]

static func _slide(d: Draw, amount := 30.0) -> void:
	d.move("buffer", "slide", Vector3(-1, 0, 0), amount, Vector3.ZERO, KICK)

static func _spool(d: Draw, zone: String, x0: float, x1: float, r := 9.6, waist := 7.0) -> void:
	d.z(zone).turn([x0, 0, x0, r - 1, x0 + 1, r, x0 + 8, r, x0 + 11, waist, x1 - 11, waist, x1 - 8, r, x1 - 1, r, x1, r - 1, x1, 0], 0, 0, 30)

static func buf_standard_buffer(d: Draw) -> void:
	_slide(d)
	_spool(d, "metal", -84, 0)
	d.z("rubber").cx(-94, -83, 6.4, 0, 0, 1.6)
	d.z("nickel").tube(-48, -40, 7.8, 6).still()

static func buf_flywheel_buffer(d: Draw) -> void:
	_slide(d)
	d.z("metal").cx(-90, 0, 5, 0, 0, 0.6)
	for i in 3:
		d.z("brass").cx(-28 - i * 26, -14 - i * 26, 10, 0, 0, 1.6)
		d.z("steel_dark").knurl("x", 0, 0, -24 - i * 26, -18 - i * 26, 10.4, 22, 0.9, 0.5)
	d.z("metal").cx(-8, 0, 9, 0, 0, 1).still()

static func buf_snap_buffer(d: Draw) -> void:
	_slide(d, 44)
	d.z("paint_red").turn([-70, 0, -70, 5, -64, 8, -52, 8, -46, 4, -20, 4, -12, 9.6, 0, 9.6, 0, 0], 0, 0, 30)
	d.z("steel_bright").coil(-48, -14, 6.4, 0.9, 6).still()

static func buf_weight_stack_buffer(d: Draw) -> void:
	_slide(d)
	d.z("steel_bright").cx(-96, 0, 3, 0, 0, 0.4)
	for i in 6:
		d.z("nickel" if i % 2 else "metal").cx(-18 - i * 12, -8 - i * 12, 9.8, 0, 0, 1)
		d.z("paint_yellow").tube(-14 - i * 12, -13 - i * 12, 10, 8.6)
	d.z("paint_orange").knurl("x", 0, 0, -94, -84, 8, 16, 1, 0.8).z("metal").cx(-5, 0, 9, 0, 0, 1).still()

static func buf_hydraulic_buffer(d: Draw) -> void:
	d.z("metal").cx(-100, -60, 10, 0, 0, 1.6).z("glass").cx(-62, -28, 9, 0, 0, 0.6).z("paint_blue").cx(-61, -40, 7.4, 0, 0, 0.4).z("metal").cx(-30, -22, 10, 0, 0, 1)
	_slide(d, 16)
	d.z("steel_bright").cx(-44, 0, 3.6, 0, 0, 0.4).z("metal").cx(-6, 0, 9, 0, 0, 1.2).still()

static func buf_tungsten_core_buffer(d: Draw) -> void:
	_slide(d)
	var w := []
	for a in [0, 90, 180, 270]:
		w.append(d.win(-45, a, 56, 7, 3))
	d.z("alu").shell(d.circ(0, 0, 10, 30), -86, -6, 1.8, w).cx(-90, -84, 10, 0, 0, 1).cx(-8, 0, 10, 0, 0, 1)
	d.z("brass").cx(-80, -10, 7.4, 0, 0, 1).still()

static func buf_dual_mass_buffer(d: Draw) -> void:
	_slide(d)
	d.z("metal").cx(-38, 0, 10, 0, 0, 1.6)
	d.still().z("copper").coil(-60, -38, 7.6, 1.4, 4)
	d.move("second", "slide", Vector3(-1, 0, 0), 14, Vector3.ZERO, [[0.0, 0.0], [0.3, 0.0], [0.45, 1.0], [0.7, 0.0], [1.0, 0.0]])
	d.z("brass").cx(-100, -60, 10, 0, 0, 1.6).still()

static func buf_silent_buffer(d: Draw) -> void:
	_slide(d)
	d.z("steel_dark").cx(-80, 0, 7, 0, 0, 0.8)
	for i in 5:
		d.z("fabric").turn([-14 - i * 16, 6, -12 - i * 16, 10, -5 - i * 16, 10, -3 - i * 16, 6], 0, 0, 26)
	d.z("rubber").turn([-100, 0, -100, 4, -94, 9, -82, 9, -80, 5, -80, 0], 0, 0, 26).still()

static func buf_carbon_eater_buffer(d: Draw) -> void:
	_slide(d)
	d.z("nickel").cx(-90, 0, 7.6, 0, 0, 0.8)
	for k in 3:
		var pts := []
		for i in 22:
			var a := i * 0.36 + k * TAU / 3
			pts.append(Vector3(-86 + i * 3.8, sin(a) * 8.4, cos(a) * 8.4))
		d.z("steel_dark").wire(pts, 1.6, 2, 5)
	d.still()

static func buf_adaptive_sleeve_buffer(d: Draw) -> void:
	_slide(d)
	_spool(d, "steel_bright", -90, 0, 8, 5)
	d.still().move("sleeve", "slide", Vector3(-1, 0, 0), 34, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [1.0, 0.0]])
	d.z("paint_blue").tube(-44, -16, 10, 7.4, 0, 0, 1)
	for i in 3:
		d.z("mark_white").tube(-38 + i * 8, -36.6 + i * 8, 10.2, 9)
	d.still()

static func buf_stack_buffer(d: Draw) -> void:
	_slide(d)
	for i in 8:
		d.z("metal" if i % 2 else "copper").turn([-12 - i * 11, 0, -12 - i * 11, 4 + i * 0.8, -3 - i * 11, 5 + i * 0.8, -3 - i * 11, 0], 0, 0, 24, 50)
	d.z("metal").cx(-4, 0, 9, 0, 0, 1).still()

static func buf_burst_tuned_buffer(d: Draw) -> void:
	_slide(d)
	d.z("metal").cx(-92, 0, 6, 0, 0, 0.8)
	var z := ["glow_red", "glow_amber", "glow_green"]
	for i in 3:
		d.z("nickel").cx(-32 - i * 28, -10 - i * 28, 10, 0, 0, 2)
		d.z(z[i]).tube(-22.6 - i * 28, -19.4 - i * 28, 10.4, 9)
	d.still()

# ---------------------------------------------------------------- springs

static func _coil(d: Draw, zone: String, r := 7.0, w := 1.2, n := 11.0, x0 := -40.0, x1 := 40.0, f := Callable(), taper := 1.0) -> void:
	d.z(zone).coil(x0, x1, r, w, n, 0, 0, f, taper)

static func spr_standard_spring(d: Draw) -> void:
	_coil(d, "steel_bright")
	d.z("metal").tube(-41, -39, 8, 5.4).tube(39, 41, 8, 5.4)

static func spr_stout_coil(d: Draw) -> void:
	_coil(d, "metal", 6.4, 2.2, 9)
	d.z("paint_red").tube(-42, -38, 8.8, 4.4, 0, 0, 0.6).tube(38, 42, 8.8, 4.4, 0, 0, 0.6)

static func spr_light_cycle_spring(d: Draw) -> void:
	_coil(d, "nickel", 7.2, 0.7, 8)
	d.z("alu").cx(-40, 40, 2, 0, 0, 0.3).ball(-40, 0, 0, 3.4).ball(40, 0, 0, 3.4)

static func spr_progressive_spring(d: Draw) -> void:
	_coil(d, "steel_bright", 7.0, 1.2, 13, -40, 40, func(f: float) -> float: return pow(f, 1.7))
	d.z("paint_green").tube(38, 41, 8.4, 5)

static func spr_dual_rate_spring(d: Draw) -> void:
	_coil(d, "copper", 7, 1.6, 6, -40, 0)
	_coil(d, "steel_bright", 7, 1.0, 9, 0, 40)
	d.z("metal").tube(-3, 3, 8.6, 5, 0, 0, 0.8)

static func spr_cold_weather_spring(d: Draw) -> void:
	_coil(d, "paint_blue", 7, 1.4, 10)
	d.z("ivory").cx(-40, 40, 4, 0, 0, 1)
	for i in 6:
		d.z("mark_white").at(-30 + i * 12, 0, 0, i * 50.0).box(-0.6, 0.6, 3.6, 8.4, -0.6, 0.6, 0).home()

static func spr_match_spring(d: Draw) -> void:
	_coil(d, "nickel", 6.6, 0.9, 16)
	d.z("brass").cx(-44, -38, 8, 0, 0, 0.8).cx(38, 44, 8, 0, 0, 0.8).z("steel_bright").cx(-40, 40, 3.4, 0, 0, 0.2)

static func spr_wear_tolerant_spring(d: Draw) -> void:
	for k in 3:
		var pts := []
		for i in 70:
			var a := i * 0.75 + k * TAU / 3 * 0.16
			pts.append(Vector3(-40 + i * 1.16, cos(a) * 6.8, sin(a) * 6.8))
		d.z("metal" if k == 1 else "steel_bright").wire(pts, 0.8, 1, 5)
	d.z("metal").tube(-42, -38, 8.4, 5, 0, 0, 0.6).tube(38, 42, 8.4, 5, 0, 0, 0.6)

static func spr_silent_return_spring(d: Draw) -> void:
	_coil(d, "rubber", 6.2, 2.0, 8)
	d.z("fabric").cx(-42, -36, 8.6, 0, 0, 2).cx(36, 42, 8.6, 0, 0, 2)

static func spr_overcharge_spring(d: Draw) -> void:
	_coil(d, "paint_red", 7.4, 1.5, 9)
	_coil(d, "steel_bright", 4.2, 0.9, 13)
	d.z("metal").cx(-43, -38, 9, 0, 0, 1).cx(38, 43, 9, 0, 0, 1)

static func spr_fill_aware_spring(d: Draw) -> void:
	_coil(d, "steel_bright", 7, 1.1, 10)
	d.z("steel_dark").cx(-40, 40, 3.4, 0, 0, 0.6)
	for i in 6:
		d.z("glow_green" if i < 4 else "paint_red").tube(-30 + i * 11, -26 + i * 11, 4, 3)

static func spr_heat_tempered_spring(d: Draw) -> void:
	_coil(d, "steel_bright", 7, 1.3, 3.6, -40, -14)
	_coil(d, "paint_blue", 7, 1.3, 3.6, -14, 12)
	_coil(d, "copper", 7, 1.3, 3.8, 12, 40)
	d.z("metal").tube(-42, -39, 8.2, 5.4).tube(39, 42, 8.2, 5.4)

static func spr_stock_coil(d: Draw) -> void:
	_coil(d, "steel_dark", 7, 1.3, 9)
	d.z("steel_dark").cx(-42, 30, 2.6, 0, 0, 0.4).cx(-44, -40, 8, 0, 0, 0.8)

static func spr_tunable_coil(d: Draw) -> void:
	_coil(d, "nickel", 6.6, 1.2, 9, -26, 40)
	d.z("paint_orange").knurl("x", 0, 0, -42, -30, 8.4, 18, 1, 0.8).z("steel_bright").cx(-30, 36, 3, 0, 0, 0.3)
	for i in 3:
		d.z("mark_white").at(0, 0, 0, i * 40.0 + 50).box(-29.6, -27, 4, 8.4, -0.5, 0.5, 0).home()

static func spr_progressive_coil(d: Draw) -> void:
	_coil(d, "copper", 8, 1.2, 11, -40, 40, Callable(), 0.45)
	d.z("metal").tube(-42, -39, 9.2, 6)

static func spr_dual_rate_coil(d: Draw) -> void:
	_coil(d, "steel_bright", 7.4, 1.1, 5, -40, -6)
	_coil(d, "brass", 5.2, 1.1, 8, -8, 40)
	d.move("collar", "slide", Vector3(1, 0, 0), 12, Vector3.ZERO, KICK)
	d.z("paint_blue").tube(-10, -4, 9, 4, 0, 0, 1).still()

static func spr_competition_coil(d: Draw) -> void:
	_coil(d, "paint_yellow", 7, 0.8, 12)
	d.z("steel_dark").cx(-40, 40, 2.8, 0, 0, 0.3)
	for i in 5:
		d.z("nickel").tube(-34 + i * 16, -31 + i * 16, 4.4, 2.6)

static func spr_overbuilt_coil(d: Draw) -> void:
	for i in 14:
		d.z("metal" if i % 2 else "nickel").turn([-40 + i * 5.8, 3.4, -38.6 + i * 5.8, 8.4, -36.8 + i * 5.8, 8.4, -35.2 + i * 5.8, 3.4], 0, 0, 24, 40)
	d.z("steel_dark").cx(-44, 44, 3.2, 0, 0, 0.6)

static func spr_glass_smooth_coil(d: Draw) -> void:
	_coil(d, "steel_bright", 5.4, 1.0, 11)
	d.z("glass").tube(-38, 38, 8.4, 7.4, 0, 0, 0.4).z("nickel").cx(-42, -37, 8.6, 0, 0, 1).cx(37, 42, 8.6, 0, 0, 1)

static func spr_impulse_coil(d: Draw) -> void:
	_coil(d, "steel_bright", 7, 1.4, 4, -40, -12)
	_coil(d, "steel_bright", 7, 1.4, 4, 12, 40)
	d.move("mass", "slide", Vector3(1, 0, 0), 9, Vector3.ZERO, [[0.0, 0.0], [0.15, 1.0], [0.4, -1.0], [0.7, 0.4], [1.0, 0.0]])
	d.z("glow_blue").ball(0, 0, 0, 7.4).z("metal").tube(-13, -7, 8, 4, 0, 0, 0.8).tube(7, 13, 8, 4, 0, 0, 0.8).still()

# ---------------------------------------------------------------- gas parts

## Saddle that wraps the top of the barrel, 0..y high.
static func _saddle(d: Draw, zone: String, x0: float, x1: float, h := 9.0, hw := 8.0) -> void:
	d.z(zone).sec([-hw - 4, -9, 2, -hw - 1, -9, 1, -hw + 1, 0.4, 3, hw - 1, 0.4, 3, hw + 1, -9, 1, hw + 4, -9, 2, hw, h - 2, 3, hw - 3, h, 2, -hw + 3, h, 2, -hw, h - 2, 3], x0, x1, 0.8)

static func gas_mid_length_tap(d: Draw) -> void:
	_saddle(d, "metal", -14, 14)
	d.z("steel_bright").cx(-60, -12, 2.6, 5, 0, 0.4).z("steel_dark").screw2(0, -4, 11, 2, "hex")

static func gas_short_stroke_piston(d: Draw) -> void:
	_saddle(d, "metal", -10, 16, 11)
	d.z("steel_bright").cx(14, 22, 4.4, 6, 0, 0.8)
	d.move("piston", "slide", Vector3(-1, 0, 0), 12, Vector3.ZERO, KICK)
	d.z("nickel").cx(-34, -8, 4, 6, 0, 0.6).cx(-60, -30, 2.6, 6, 0, 0.4).still()

static func gas_adjustable_valve(d: Draw) -> void:
	_saddle(d, "metal", -14, 10, 10)
	d.z("brass").knurl("x", 5, 0, 10, 20, 6.4, 16, 0.9, 0.7)
	for i in 3:
		d.z(["paint_green", "mark_white", "paint_red"][i]).box(-10 + i * 6, -7 + i * 6, 9.6, 10.6, -3, 3, 0)
	d.z("steel_bright").cx(-58, -12, 2.4, 5, 0, 0.4)

static func gas_quiet_port_gas(d: Draw) -> void:
	_saddle(d, "steel_dark", -16, 16, 9)
	for i in 4:
		d.z("rubber").cy(-11 + i * 7.4, 0, 8.4, 11, 2.6, 0.6)
	d.z("rubber").cx(-60, -14, 3.4, 5, 0, 1)

static func gas_over_gassed_racer(d: Draw) -> void:
	_saddle(d, "paint_red", -14, 14, 10)
	for s in [1.0, -1.0]:
		d.z("copper").wire([Vector3(12, 4, 7 * s), Vector3(20, 2, 12 * s), Vector3(8, 6, 13 * s), Vector3(-20, 7, 8 * s), Vector3(-58, 5, 3 * s)], 2.4, 5)

static func gas_under_gassed_match(d: Draw) -> void:
	_saddle(d, "nickel", -10, 10, 7, 7)
	d.z("steel_bright").cx(-60, -8, 1.6, 4, 0, 0.2)
	for i in 3:
		d.z("brass").tube(-46 + i * 13, -43 + i * 13, 3, 1.4, 4)

static func gas_direct_impingement(d: Draw) -> void:
	_saddle(d, "metal", -8, 8, 8, 7)
	d.z("steel_bright").wire([Vector3(-4, 5, 0), Vector3(-14, 6, 0), Vector3(-24, 4, 0), Vector3(-60, 4, 0)], 2, 4).z("copper").tube(-14, -10, 3.2, 1.8, 5.6)

static func gas_dual_piston(d: Draw) -> void:
	_saddle(d, "metal", -10, 14, 8, 10)
	d.move("piston", "slide", Vector3(-1, 0, 0), 10, Vector3.ZERO, KICK)
	for s in [1.0, -1.0]:
		d.z("nickel").cx(-26, -6, 3.6, 4.6, 5.4 * s, 0.5).cx(-60, -24, 2.2, 4.6, 5.4 * s, 0.3)
	d.z("metal").box(-62, -56, 1.6, 7.6, -8.6, 8.6, 0.8).still()

static func gas_burst_timer_gas(d: Draw) -> void:
	_saddle(d, "metal", -14, 14, 6)
	d.z("steel_dark").cy(0, 0, 5, 10, 9, 0.8).z("ivory").cy(0, 0, 9.8, 10.6, 7.4, 0)
	d.move("hand", "rotate", Vector3(0, 1, 0), 360, Vector3.ZERO, [[0.0, 0.0], [1.0, 1.0]])
	d.z("paint_red").box(-0.6, 0.6, 10.4, 11.2, -6, 1, 0).still()
	d.z("steel_bright").cx(-58, -12, 2.4, 3.4, 0, 0.4)

static func gas_heat_sink_gas(d: Draw) -> void:
	_saddle(d, "alu", -20, 20, 5)
	for i in 9:
		d.z("copper" if i % 2 else "alu").sec([-10, 0, 2, 10, 0, 2, 7.6, 10, 3, -7.6, 10, 3], -19 + i * 4.4, -17 + i * 4.4, 0.3)
	d.z("steel_bright").cx(-60, -18, 2.4, 4, 0, 0.4)

static func gas_pressure_reg_gas(d: Draw) -> void:
	_saddle(d, "metal", -12, 12, 7)
	d.z("nickel").turn_y([5, 5, 7, 7.6, 9, 7.6, 10.4, 5, 10.6, 0], 0, 0, 24)
	d.z("nickel").at(0, 3, 9, 0, 0).cz(0, 0, 0, 4, 6.4, 0.8).z("ivory").cz(0, 0, 3.6, 4.4, 5, 0).z("paint_red").solid(Draw.oblong(1, 1.4, 5, 0.9, 50), 4.2, 4.8, 0).home()
	d.z("steel_bright").cx(-58, -10, 2.4, 4, 0, 0.4)

# ---------------------------------------------------------------- chamber pieces: a sleeve with a mark of what it takes

## Short round, lying in the sleeve's window: l long, r round.
static func _round(d: Draw, x: float, l: float, r: float, y := 0.0, zz := 0.0, tip := "copper") -> void:
	d.z("brass").cx(x, x + l * 0.68, r, y, zz, 0.5).z(tip).turn([x + l * 0.66, r * 0.86, x + l * 0.86, r * 0.6, x + l, 0], y, zz, 16)

static func _sleeve(d: Draw, zone: String, r := 13.0, ri := 8.4, cut := 28.0) -> void:
	d.z(zone).shell(d.circ(0, 0, r, 34), -25, 25, r - ri, [d.win(0, 40, cut, 11, 3)])

static func chb_series_p_carbine_fit(d: Draw) -> void:
	_sleeve(d, "metal")
	_round(d, -12, 22, 6)
	d.z("paint_blue").tube(-22, -18, 13.6, 12).tube(18, 22, 13.6, 12)

static func chb_series_p_heavy_fit(d: Draw) -> void:
	d.z("metal").sec(Draw.gon(0, 0, 15, 8, 22.5, 1), -25, 25, 1.4, [d.circ(0, 0, 9, 20)])
	_round(d, -16, 34, 7.6, 0, 0, "steel_dark")
	d.z("paint_orange").tube(24, 26, 12, 9.4).tube(-26, -24, 12, 9.4)
	d.z("nickel").side2(Draw.oblong(0, 0, 26, 5), 13.4, 14.8, 0.5)

static func chb_twin_rim_chamber(d: Draw) -> void:
	d.z("nickel").sec(Draw.oblong(0, 0, 29, 17), -25, 25, 1.4, [d.circ(-6.6, 0, 4.6, 16), d.circ(6.6, 0, 4.6, 16)])
	_round(d, 12, 20, 3.6, 0, 6.6)
	_round(d, 12, 15, 3.6, 0, -6.6, "nickel")
	d.z("brass").tube(-28, -25, 6, 4.4, 0, 6.6).tube(-28, -25, 6, 4.4, 0, -6.6)

static func chb_step_down_chamber(d: Draw) -> void:
	d.z("metal").turn([-25, 9, -25, 15, -9, 15, -8, 12.6, 8, 12.6, 9, 10, 25, 10, 25, 5, 9, 5, 8, 7, -8, 7, -9, 9, -25, 9], 0, 0, 34)
	for i in 3:
		d.z("paint_yellow").tube(-20 + i * 17, -18 + i * 17, 15.4 - i * 2.4, 9)
	_round(d, 14, 20, 4.4)

static func chb_inter_full_bridge(d: Draw) -> void:
	d.z("metal").tube(-25, -8, 14, 7.6, 0, 0, 1).tube(8, 25, 11, 6, 0, 0, 1)
	d.z("steel_bright").solid(Draw.arc(0, -16, 23, 18, 45, 135, 14), -5, 5, 0.8)
	for s in [1.0, -1.0]:
		d.z("steel_bright").cx(-12, 12, 2, -8, 6 * s, 0.3)
	_round(d, -10, 24, 4.6, 0, 0)

static func chb_any_length_chamber(d: Draw) -> void:
	d.z("metal").tube(-25, -6, 15, 12.6, 0, 0, 1)
	d.move("tube", "slide", Vector3(1, 0, 0), 10, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("nickel").tube(-20, 25, 12.6, 10.4, 0, 0, 0.8)
	for i in 5:
		d.z("steel_dark").tube(-2 + i * 5, -1 + i * 5, 12.9, 12)
	d.still().z("paint_red").cx(-30, 6, 10, 0, 0, 0.8).z("brass").cx(-32, -20, 10.4, 0, 0, 0.6)

static func chb_triple_fit_gambit(d: Draw) -> void:
	d.z("metal").sec(Draw.gon(0, 0, 17, 3, 90, 7), -25, 25, 1.6, [d.circ(0, 7, 4.6, 14), d.circ(-6.4, -4, 4.6, 14), d.circ(6.4, -4, 4.6, 14)])
	_round(d, 14, 18, 3.8, 7, 0)
	_round(d, 14, 22, 3.8, -4, -6.4, "nickel")
	_round(d, 14, 14, 3.8, -4, 6.4, "steel_dark")

static func chb_quartermaster_chamber(d: Draw) -> void:
	_sleeve(d, "polymer", 14, 9)
	d.z("steel_dark").box(-16, 16, 11, 16, -8, 8, 1.4)
	for i in 3:
		d.z(["glow_green", "glow_amber", "glow_red"][i]).box(-12 + i * 9, -6 + i * 9, 15.4, 16.6, -4, 4, 0.2)
	d.z("copper").tube(-24, -21, 14.6, 12).tube(21, 24, 14.6, 12)
	_round(d, -11, 21, 5)
