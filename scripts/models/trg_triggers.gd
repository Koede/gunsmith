extends RefCounted
## Triggers. The pivot is the origin, the blade hangs down into the guard and the finger sits on its +X side.
## Only what shows in the guard is drawn: these are shapes to tell apart at a glance, not working mechanisms.

const PULL := [[0.0, 0.0], [0.08, 0.0], [0.17, 1.0], [0.30, 1.0], [0.45, 0.0], [1.0, 0.0]]
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

## Starts the moving piece and draws the round boss it turns on.
static func _hub(d: Draw, zone := "metal", r := 8.0, w := 3.6) -> void:
	d.move("trigger", "rotate", Vector3(0, 0, 1), -13, Vector3.ZERO, PULL)
	d.z(zone).cz(0, 0, -w, w, r, 0.8)
	d.z("nickel").cz(0, 0, -w - 0.8, w + 0.8, r * 0.42, 0.4)

## Swept blade outline: `sweep` pushes the tip forward, `bow` hollows the face, `t` and `t1` are the thickness top and bottom.
static func _sw(ln := 38.0, sweep := 10.0, bow := 4.0, t := 8.0, t1 := 4.0, x := 4.0, top := 3.0) -> Array:
	var f := []
	var b := []
	for i in 9:
		var s := i / 8.0
		var y := -top - s * (ln - top)
		var fx := x + sweep * s * s - bow * 4.0 * s * (1.0 - s)
		f.append_array([fx, y, 1.2 if i == 8 else 0.0])
		b.push_front(1.2 if i == 8 else 0.0)
		b.push_front(y)
		b.push_front(fx - lerpf(t, t1, s))
	f.append_array(b)
	return f

# ---------------------------------------------------------------- single stage

static func trg_stock_single(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(), -3, 3, 1, [], [Draw.oblong(0, -13, 11, 3, 84)], [Draw.oblong(0, -13, 11, 3, 84)]).still()

static func trg_crisp_cut(d: Draw) -> void:
	_hub(d, "nickel", 7)
	d.z("nickel").solid([5, -2, 0, 7, -38, 0.3, 3, -38, 1, -5, -12, 3, -6, -2, 0], -2.4, 2.4, 0.4)
	d.z("steel_dark").solid([5.2, -8, 0, 8, -8, 0.2, 9, -38, 0.2, 6.6, -38, 0], -3.6, 3.6, 1.6)
	d.z("paint_red").side2(Draw.oblong(0.6, -20, 26, 1.2, -82), 2.3, 2.7, 0).still()

static func trg_heavy_duty(d: Draw) -> void:
	_hub(d, "metal", 9.4, 6)
	d.z("metal").solid(_sw(39, 8, 3, 12, 8, 7), -5, 5, 1.6)
	d.z("steel_dark").box(-8, -4, -18, -8, -6, 6, 1)
	for s in [-3.0, 3.0]:
		d.at(-6, -4, s, 0, 0, 40).z("copper").coil(-12, 0, 2.2, 0.6, 5).home()
	d.still()

static func trg_flat_face_racer(d: Draw) -> void:
	_hub(d, "paint_red", 7.4)
	d.z("paint_red").solid([6, -2, 0, 11, -40, 1, 5, -41, 1.4, -5, -8, 3, -6, -2, 0], -3, 3, 0.6, [d.circ(1.6, -13, 2.2), d.circ(3.6, -20, 1.8), d.circ(5.2, -26.4, 1.5), d.circ(6.4, -32, 1.2)])
	d.z("nickel").solid([6.8, -9, 0, 8.6, -9, 0, 12.6, -40, 0.4, 10.8, -40, 0], -4.4, 4.4, 0.5).still()

static func trg_curved_comfort(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(36, 9, 4, 7, 3.6, 3), -2.6, 2.6, 0.8)
	d.z("rubber").loft([[4.6, -8, -97, 2.6, 5, 2.4], [2.6, -15, -96, 3.6, 7.6, 2.4], [3.6, -24, -78, 3.6, 7.8, 2.4], [8.6, -33, -56, 3.2, 7, 2.4], [12, -38, -54, 2, 4.6, 2.4]], 1, 4).still()

static func trg_dirt_proof_sealed(d: Draw) -> void:
	_hub(d, "steel_dark", 8, 5)
	d.z("polymer").solid(_sw(38, 9, 3, 9, 6, 5), -3.4, 3.4, 1.4)
	for i in 4:
		d.z("rubber").at(1 - i * 0.2, -4.4 - i * 3.2, 0).turn_y([-1.6, 5.4, 0, 8.6 - i * 0.9, 1.6, 5.4], 0, 0, 24).home()
	d.still()

static func trg_hair_pull_competition(d: Draw) -> void:
	_hub(d, "nickel", 6, 2.6)
	d.z("steel_bright").wire([Vector3(1, -4, 0), Vector3(-1, -14, 0), Vector3(1, -26, 0), Vector3(9, -36, 0)], 1.5, 6, 10)
	d.z("glow_red").ball(9.6, -36.6, 0, 2.6).still()

static func trg_shielded_guard_trigger(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(35, 7, 3, 7, 4, 3), -2, 2, 0.6)
	d.still().z("paint_yellow").side2([-9, 4, 3, 9, 4, 3, 12, -20, 8, 4, -30, 5, -9, -26, 6], 5.4, 7, 0.6, [], 0.8, "", [Draw.oblong(-1, -8, 16, 6, 84)])
	d.box(-10, -7.6, -25, 3, -6.4, 6.4, 0.8)

static func trg_rolling_pull(d: Draw) -> void:
	_hub(d, "copper", 5, 5)
	d.z("steel_dark").knurl("z", 0, 0, -4, 4, 10.4, 22, 1.4, 0.8)
	d.z("copper").solid(_sw(37, 13, 7, 7, 3, 4, 8), -2.8, 2.8, 1)
	for i in 3:
		d.z("nickel").cz(-1.6 + i * 1.6, -15 - i * 7.0, -3.4, 3.4, 1.5, 0.3)
	d.still()

static func trg_glove_shoe(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(34, 6, 2, 7, 4, 2), -3, 3, 0.8)
	d.z("alu").solid([4, -8, 0.6, 7, -8, 1, 4.4, -20, 14, 10, -36, 2, 7, -38, 1, 1.4, -20, 14], -10, 10, 1.8)
	for i in 5:
		d.z("rubber").box(3.4 + absf(i - 2) * 0.8, 6.4 + absf(i - 2) * 1.0, -13 - i * 4.4, -10.6 - i * 4.4, -8.6, 8.6, 0.6)
	d.still()

static func trg_reset_click_tactile(d: Draw) -> void:
	_hub(d, "metal", 7)
	d.z("paint_yellow").solid(_sw(38, 11, 5, 7, 4), -3, 3, 1)
	d.z("nickel")
	for i in 6:
		var a := deg_to_rad(110.0 + i * 24)
		d.solid(Draw.gon(cos(a) * 8.4, sin(a) * 8.4, 2.6, 3, 110.0 + i * 24), -2.6, 2.6, 0.3)
	d.still().z("steel_bright").solid([-18, 6, 1, -9, 3, 0.4, -9.6, 1, 0.4, -18, 3, 1], -2, 2, 0.3)

# ---------------------------------------------------------------- two stage

static func trg_duo_step_standard(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid([5, -3, 0, 3, -18, 4, 9, -19, 1, 9, -38, 1.2, 3, -38, 1.4, -2, -20, 5, -5, -3, 0], -3, 3, 0.8)
	d.z("mark_white").text("1", -0.4, -14, 3, 1, 5).text("2", 4.6, -31, 3, 1, 5).text("1", -0.4, -14, 3, -1, 5).text("2", 4.6, -31, 3, -1, 5).still()

static func trg_marksman_two_step(d: Draw) -> void:
	_hub(d, "steel_dark", 7)
	d.z("steel_dark").solid([-6, -2, 0, 3, -2, 0, 3, -36, 1, -1, -36, 1, -3, -12, 3], -2.4, 2.4, 0.6)
	d.z("nickel").cx(2, 7, 1.6, -13, 0, 0.2).cx(2, 7, 1.6, -31, 0, 0.2)
	d.z("nickel").solid([6, -8, 1, 8.6, -8, 1, 6.6, -22, 22, 8.6, -37, 1, 6, -37, 1, 4.4, -22, 22], -4, 4, 0.8)
	d.z("brass").knurl("x", -22, 0, -5, -1.4, 4.6, 16, 0.7, 0.4).still()

static func trg_hunter_soft_wall(d: Draw) -> void:
	_hub(d, "brass", 7)
	d.z("brass").solid(_sw(38, 11, 5, 7, 3.6), -2.4, 2.4, 0.8)
	d.z("leather")
	var pr := _sw(33, 7, 4, 9, 7, 5, 11)
	d.solid(pr, -4, 4, 1.4)
	for i in 4:
		d.z("ivory").side2(Draw.oblong(-1.8 + i * 0.6, -14.6 - i * 5, 2.6, 0.8, 80), 3.9, 4.5, 0.1)
	d.still()

static func trg_battle_two_stage(d: Draw) -> void:
	_hub(d, "metal", 8.4, 5)
	var pr := _sw(39, 9, 4, 9, 6, 5)
	d.z("metal").solid(pr, 1.8, 4.6, 0.7).solid(pr, -4.6, -1.8, 0.7)
	d.z("steel_dark").solid(_sw(37, 8, 4, 6, 4, 4), -2, 2, 0.2)
	for v in [Vector2(-1.6, -13), Vector2(-0.6, -22), Vector2(5, -32)]:
		d.z("copper").screw2(v.x, v.y, 4.6, 1.8, "pin", 0.9)
	d.still()

static func trg_adjustable_staging(d: Draw) -> void:
	_hub(d, "alu", 6)
	d.z("alu").solid([-7, -3, 0, 5, -3, 0, 6, -38, 1.4, 0, -38, 1.4, -4, -14, 4], -3, 3, 0.7)
	for i in 2:
		d.z("paint_blue" if i else "paint_orange").knurl("z", -1.0 + i * 2.6, -14 - i * 12, -5.4, 5.4, 4.6, 14, 0.8, 0.5)
		d.z("mark_white").side2(Draw.oblong(-1.0 + i * 2.6, -12 - i * 12, 3, 0.9, 90), 5.3, 5.7, 0)
	d.z("nickel").box(5, 8, -38, -8, -4, 4, 0.8).still()

static func trg_sniper_hair_wall(d: Draw) -> void:
	_hub(d, "steel_dark", 6.6)
	d.z("paint_blue").solid(_sw(40, 12, 7, 5, 2, 4), -1.6, 1.6, 0.6)
	d.z("steel_bright").cx(-16, -1, 0.8, -14, 0, 0.1).knurl("x", -14, 0, -18, -14, 2.8, 12, 0.5, 0.3)
	d.z("steel_dark").box(-11, -7, -18, -6, -3, 3, 0.8).still()

static func trg_competition_tandem(d: Draw) -> void:
	_hub(d, "metal", 8)
	d.z("nickel").solid(_sw(36, 9, 5, 4, 2.6, 8, 4), -3.4, 3.4, 0.7)
	d.z("paint_orange").solid(_sw(36, 9, 5, 4, 2.6, -1, 4), -3.4, 3.4, 0.7)
	d.z("steel_dark").cx(-3, 3, 1.4, -14, 0, 0.1).cx(0, 6, 1.4, -26, 0, 0.1).still()

static func trg_silent_break(d: Draw) -> void:
	_hub(d, "steel_dark", 8)
	d.z("steel_dark").solid(_sw(37, 9, 4, 7, 4, 3), -2.6, 2.6, 0.8)
	d.z("fabric").loft([[6.4, -8, -98, 2.4, 4.4, 2.4], [2.6, -20, -88, 3, 5, 2.4], [9.6, -35, -60, 2.2, 4.4, 2.4]], 1, 6).still()
	for i in 3:
		d.z("rubber").cz(-13, -6 - i * 7, -5, 5, 3.2, 1.2)
	d.z("metal").solid([-18, 3, 1, 0, 3, 1, 0, -1, 0.4, -14, -1, 1, -14, -24, 1, -18, -24, 1], -3.8, 3.8, 0.8)

static func trg_rangefinder_wall(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid([5, -3, 0, 6, -38, 1, 0, -38, 1.4, -6, -26, 3, -6, -3, 0], -3.6, 3.6, 0.8)
	d.z("screen").side2(Draw.rect(-4, 2.4, -23, -9, 0.8), 3.4, 4, 0.1)
	d.z("glow_green").text("40", -0.9, -14.4, 4, 1, 3.4, "glow_green").text("40", -0.9, -14.4, 4, -1, 3.4, "glow_green")
	d.side2(Draw.oblong(-0.8, -19.6, 4.6, 0.8), 3.9, 4.3, 0)
	d.z("rubber").box(5, 7.6, -37, -8, -4.4, 4.4, 0.8).still()

# ---------------------------------------------------------------- match

static func trg_glass_break_match(d: Draw) -> void:
	_hub(d, "nickel", 7)
	d.z("glass").solid([4, -8, 1, 0.6, -20, 12, 9, -39, 1, 4, -39, 1, -5, -20, 8, -4, -8, 1], -3.4, 3.4, 1.2)
	d.z("nickel").solid([-6, -2, 0, 5, -2, 0, 5, -10, 1, -5.4, -10, 1], -4, 4, 0.6).still()

static func trg_feather_match(d: Draw) -> void:
	_hub(d, "ivory", 5.6, 2.8)
	d.z("steel_bright").wire([Vector3(0, -4, 0), Vector3(-1, -16, 0), Vector3(3, -28, 0), Vector3(11, -39, 0)], 1.1, 6, 8)
	d.z("ivory")
	for i in 9:
		var y := -9.0 - i * 3.0
		var x := -1.0 + maxf(0, i - 2) * 1.4
		d.solid(Draw.oblong(x + 2.4, y - 1.6, 6.6 - i * 0.25, 2.2, -34), -1.2, 1.2, 0.5)
		d.solid(Draw.oblong(x - 2.6, y - 1.4, 5.8 - i * 0.3, 2.0, 216), -1.2, 1.2, 0.5)
	d.still()

static func trg_zero_creep_match(d: Draw) -> void:
	_hub(d, "brass", 5, 4.4)
	d.z("metal").solid([-9, 7, 1, 7, 7, 1, 7, -7, 1, 4, -10, 1, 7, -39, 0.6, 1, -39, 0.6, -4, -10, 1, -9, -7, 1], -3, 3, 0.7)
	d.z("brass").side2([-7, 5, 0.3, 0, 5, 0.3, -7, -4, 0.3], 2.8, 3.6, 0.2)
	d.z("steel_dark")
	for i in 7:
		d.box(4.6 + i * 0.36, 7.2 + i * 0.36, -14 - i * 3.6, -12.4 - i * 3.6, -3.2, 3.2, 0.2)
	d.still()

static func trg_roller_match(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(38, 9, 3, 5, 4, -1), -3.4, 3.4, 0.8)
	for i in 5:
		var s := 0.18 + i * 0.185
		d.z("nickel").cz(1.6 + 9 * s * s - 12 * s * (1 - s), -3 - s * 35, -5, 5, 3.0, 0.7)
	d.still()

static func trg_benchrest_match(d: Draw) -> void:
	_hub(d, "metal", 9, 4.4)
	d.z("metal").cy(0, 0, -30, -5, 2.6, 0.4).box(-3.4, 3.4, -12, -7, -3.4, 3.4, 0.8)
	d.z("brass").turn([0, 0, 0, 7.6, 1.4, 8.6, 5, 8.6, 6.4, 7.6, 5, 3, 4.8, 0], -29, 0, 28)
	d.z("steel_dark").knurl("x", -29, 0, 1.4, 4.8, 9.2, 26, 0.6, 0.4).still()

static func trg_field_match(d: Draw) -> void:
	_hub(d, "fabric", 8)
	d.z("fabric").solid(_sw(39, 11, 5, 9, 5, 5), -3.6, 3.6, 1.2, [Draw.oblong(-1.6, -14, 9, 3.4, 84), Draw.oblong(1, -25, 7, 3, 108)])
	d.z("nickel").wire([Vector3(4, -7, 0), Vector3(1.4, -13, 0), Vector3(1.8, -22, 0), Vector3(7.4, -32, 0)], 1.4, 5, 8).still()

static func trg_cadence_match(d: Draw) -> void:
	_hub(d, "nickel", 5)
	for i in 10:
		d.z("brass").at(0, 0, 0, 0, 0, i * 36.0).box(6, 10.6, -1.5, 1.5, -2, 2, 0.4).home()
	d.z("brass").cz(0, 0, -2, 2, 7.6, 0.3)
	d.z("nickel").solid(_sw(38, 10, 5, 6, 4, 3, 9), -2.8, 2.8, 0.8)
	for i in 5:
		d.z("paint_red").side2(Draw.oblong(-1.6 + i * i * 0.36, -13 - i * 5, 4, 1, 0), 2.7, 3.1, 0)
	d.still()

static func trg_custom_tuned_elite(d: Draw) -> void:
	_hub(d, "brass", 8)
	d.z("steel_dark").solid(_sw(40, 13, 6, 9, 3, 5), -3.2, 3.2, 1.2)
	for s in [1.0, -1.0]:
		d.z("brass").wire([Vector3(-2, -8, 3.4 * s), Vector3(-4, -14, 3.4 * s), Vector3(-0.6, -18, 3.4 * s), Vector3(-3.4, -23, 3.4 * s), Vector3(2.4, -27, 3.4 * s), Vector3(3, -32, 3.4 * s), Vector3(9, -37, 3.2 * s)], 0.7, 5, 6)
	d.z("ivory").side2(d.circ(-1.8, -11.6, 1.9), 3.1, 3.9, 0.3)
	d.z("brass").solid([2, -8, 0, 5, -8, 0.3, 1.4, -17, 12, 7, -30, 0.3, 4, -30, 0, -1.4, -17, 12], -4, 4, 0.6).still()

# ---------------------------------------------------------------- burst

static func trg_thrift_burst(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(38, 7, 3, 9, 7, 5), -2.6, 2.6, 0.8, [d.circ(1.8, -31, 2.4)])
	d.z("brass").cz(-1, -13, -3.8, 3.8, 2.8, 0.6).cz(-0.6, -22, -3.8, 3.8, 2.8, 0.6).still()

static func trg_falling_cadence_burst(d: Draw) -> void:
	_hub(d)
	for i in 4:
		var y := -4.0 - i * 9
		d.z("alu" if i % 2 else "metal").box(-6 + i * 1.4, 5 + i * 1.0, y - 8.6, y, -6.4 + i * 1.3, 6.4 - i * 1.3, 0.9)
	d.still()

static func trg_pause_reset_burst(d: Draw) -> void:
	_hub(d, "nickel", 7)
	d.z("nickel").solid([-7, -6, 1, 8, -6, 1, 3, -22, 3, 10, -39, 1, -4, -39, 1, -1.4, -22, 3], -3, 3, 0.8)
	d.z("glow_amber").side2([-4, -35.6, 0.4, 7, -35.6, 0.4, 1.4, -29, 0.4], 2.9, 3.4, 0.1).side2([-3.4, -9, 0.4, 4.4, -9, 0.4, 1, -16, 0.4], 2.9, 3.4, 0.1).still()

static func trg_variable_burst_dial(d: Draw) -> void:
	_hub(d, "metal", 6, 5)
	d.z("steel_dark").solid(_sw(38, 9, 4, 7, 4, 4, 8), -3, 3, 0.8)
	d.z("ivory").cz(0, -4, 3, 6, 11, 0.6).cz(0, -4, -6, -3, 11, 0.6)
	for i in 3:
		var a := deg_to_rad(150.0 - i * 60)
		for s in [1.0, -1.0]:
			d.text(str(i + 2), cos(a) * 7.4 * s, -6 + sin(a) * 7.4, 6, s, 4, "steel_dark")
	d.z("paint_red").side2([-1.4, -6, 0, 1.4, -6, 0, 0, 5, 0], 6, 7, 0.2).still()

static func trg_quick_reset_burst(d: Draw) -> void:
	_hub(d)
	d.z("paint_green").solid(_sw(37, 9, 4, 6, 4, 4), -3, 3, 0.9)
	d.z("steel_bright").at(-3, -23, 0, 0, 0, 158).coil(1, 15, 3, 0.8, 5).cx(0, 18, 1.2, 0, 0, 0.2).home().still()
	d.z("metal").solid([-21, 3, 1, 0, 3, 1, 0, -1, 0.4, -17, -1, 1, -17, -22, 1, -21, -22, 1], -3.8, 3.8, 0.9)

static func trg_hybrid_burst_semi(d: Draw) -> void:
	_hub(d, "metal", 8)
	var pr := _sw(38, 9, 4, 8, 5, 5)
	d.z("paint_orange").solid(pr, 0, 3.6, 0.9).z("paint_blue").solid(pr, -3.6, 0, 0.9).still()
	d.move("toggle", "rotate", Vector3(0, 0, 1), 70, Vector3(-10, -4, 0), TURN)
	d.z("nickel").solid(Draw.oblong(-13, -9, 13, 4, 60), -5.4, 5.4, 1).cz(-10, -4, -6, 6, 2.4, 0.4).still()

static func trg_heat_gate_burst(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid(_sw(39, 7, 3, 9, 6, 5), -3, 3, 0.8)
	for i in 5:
		d.z("copper").box(-10 + i * 0.8, 1.4 + i * 0.6, -12 - i * 5, -10.4 - i * 5, -5.4, 5.4, 0.3)
	d.z("glow_red").side2(Draw.oblong(1.6, -21, 24, 1.6, -84), 2.9, 3.6, 0.1).side2(d.circ(3.6, -33.6, 2), 2.9, 3.7, 0.2).still()

static func trg_charge_burst(d: Draw) -> void:
	_hub(d, "steel_dark")
	d.z("steel_dark").solid([6, -3, 0, 9, -39, 1.4, 0, -39, 1.4, -6, -3, 0], -3.2, 3.2, 0.9)
	for i in 5:
		d.z("glow_blue").side2(Draw.oblong(0.6 + i * 0.6, -33.6 + i * 5.4, 3 + i * 1.4, 2, 5), 3.1, 3.7, 0.2)
	d.z("nickel").box(7, 10, -38, -9, -4.4, 4.4, 1).still()

static func trg_crescendo_burst(d: Draw) -> void:
	_hub(d, "brass", 7)
	for i in 5:
		d.z("brass").solid(Draw.oblong(-5 + i * 3.6, -12 - i * 3.0, 14 + i * 5.4, 3, 90), -2 - i * 0.5, 2 + i * 0.5, 0.8)
	d.z("metal").solid(Draw.oblong(2, -8, 18, 5, -8), -2.4, 2.4, 0.6).still()

# ---------------------------------------------------------------- rhythm and combo

static func trg_rhythm_chain(d: Draw) -> void:
	_hub(d)
	for i in 4:
		var c := Vector2(1.0 + i * i * 0.8, -11.0 - i * 7.6)
		if i % 2:
			d.z("steel_bright").solid(Draw.oblong(c.x, c.y, 10.4, 6, 90), -1.3, 1.3, 0.5, [Draw.oblong(c.x, c.y, 6.4, 2.4, 90)])
		else:
			d.z("nickel").at(c.x, c.y, 0, 0, 90).solid(Draw.oblong(0, 0, 10.4, 6, 90), -1.3, 1.3, 0.5, [Draw.oblong(0, 0, 6.4, 2.4, 90)]).home()
	d.z("glow_violet").ball(11, -39, 0, 3).still()

static func trg_charge_release(d: Draw) -> void:
	_hub(d, "wood", 7)
	d.z("wood").wire([Vector3(-2, -4, 0), Vector3(-9, -12, 0), Vector3(-10, -22, 0), Vector3(-6, -32, 0), Vector3(3, -39, 0)], 2.6, 6, 10)
	d.z("ivory").wire([Vector3(0, -5, 0), Vector3(5, -21, 0), Vector3(3, -38, 0)], 0.9, 2, 6)
	d.z("leather").loft([[4, -15, -80, 1.8, 3.4, 2.2], [5.2, -21, -92, 2.4, 4, 2.2], [4.4, -27, -100, 1.8, 3.4, 2.2]], 1, 3).still()

static func trg_metronome_pull(d: Draw) -> void:
	_hub(d, "brass", 6)
	d.z("wood").solid([-8, -4, 1, 7, -4, 1, 9, -36, 1.4, -3, -36, 1.4], -2.6, 2.6, 0.9, [[-4, -8, 1, 4, -8, 1, 5.6, -32, 1, 0, -32, 1]])
	d.z("steel_bright").solid(Draw.oblong(1.6, -20, 26, 1.4, -84), -1, 1, 0.2)
	d.z("brass").solid([-2, -18, 0.6, 4.4, -18, 0.6, 3.8, -24, 0.6, -0.8, -24, 0.6], -3.4, 3.4, 0.6).still()

static func trg_streak_pull(d: Draw) -> void:
	_hub(d)
	d.z("paint_yellow").solid([-5, -3, 0, 5, -3, 0, 1.4, -17, 0.4, 7, -17, 0.4, 9, -40, 0.3, 0, -23, 0.4, -6, -23, 0.4], -3, 3, 0.8).still()

static func trg_mode_flip_trigger(d: Draw) -> void:
	_hub(d)
	d.z("metal").box(-4, 4, -13, -6, -4.6, 4.6, 1)
	d.z("steel_bright").cy(0, 0, -38, -10, 2, 0.4)
	d.at(0, 0, 0, 0, 0).z("nickel").solid([2, -14, 1, 6, -14, 1, 6, -38, 1, 2, -38, 1], -3.4, 3.4, 0.8)
	d.z("paint_blue").solid([-2, -14, 1, -5, -14, 1, -3.4, -26, 14, -8, -37, 1, -4, -38, 1, -1.6, -26, 14], -3.4, 3.4, 0.8)
	d.z("steel_dark").cy(0, 0, -41, -37, 3.6, 0.6).still()

static func trg_pressure_pull(d: Draw) -> void:
	_hub(d)
	d.z("metal").solid([-6, -3, 0, 2, -3, 0, 2, -38, 1.4, -3, -38, 1.4], -3.6, 3.6, 0.9)
	for i in 3:
		d.z("nickel" if i % 2 else "steel_dark").cx(1 + i * 2.4, 4 + i * 2.4, 8.4 - i * 1.6, -24, 0, 0.6)
	d.z("glow_amber").cx(8.4, 9.4, 3, -24, 0, 0.4).still()

static func trg_overdrive_trigger(d: Draw) -> void:
	_hub(d, "paint_red", 8.6)
	d.z("paint_red").solid(_sw(34, 6, 3, 9, 7, 6), -3.2, 3.2, 1)
	for i in 3:
		d.z("copper").at(-1.6 + i * 1.0, -11 - i * 7, 0, 0, 0, 205).turn([0, 1.8, 6, 2.4, 6, 1.7, 1, 1.2], 0, 0, 14).home()
	d.z("glow_amber").solid([5, -30, 0.6, 12, -40, 0.2, 10, -34, 0.6, 14, -34, 0.2, 10.6, -27, 0.8], -2, 2, 0.6).still()

static func trg_anchor_pull(d: Draw) -> void:
	_hub(d, "metal", 7)
	d.z("metal").solid(Draw.oblong(1, -20, 34, 4, 90), -2.6, 2.6, 0.8).solid(Draw.oblong(1, -11, 14, 3, 0), -2.6, 2.6, 0.7)
	d.solid(Draw.arc(1, -27, 11.6, 8, 190, 350, 16), -2.6, 2.6, 0.8)
	d.solid([8, -30.6, 0.4, 14.6, -30, 0.4, 12, -21, 0.4], -2.4, 2.4, 0.4).solid([-6, -30.6, 0.4, -12.6, -30, 0.4, -10, -21, 0.4], -2.4, 2.4, 0.4).still()

static func trg_reload_sync(d: Draw) -> void:
	_hub(d, "nickel", 6.4)
	d.z("nickel").box(-3, 3, -13, -5, -2.6, 2.6, 0.7)
	d.solid(Draw.arc(2, -25, 11.6, 10.4, 0, 359.9, 30), -1.4, 1.4, 0.2)
	for s in [0.0, 180.0]:
		d.at(2, -25, 0, 0, 0, s).z("paint_green" if s > 0 else "glow_blue").solid(Draw.arc(0, 0, 13, 9, 12, 140, 16), -3, 3, 0.8).solid([9 * cos(2.44) - 3, 9 * sin(2.44) + 1, 0.3, 13 * cos(2.44) - 1, 13 * sin(2.44) + 4, 0.3, 11 * cos(2.44) - 5, 11 * sin(2.44) - 5, 0.3], -3, 3, 0.4).home()
	d.still()
