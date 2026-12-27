extends RefCounted
## Bolt releases, safeties and ejection ports: small controls on the outside of the receiver.
## Releases and ports sit on the right face at z=0 and grow to +Z. A safety's lever is on the left (z<0), its shaft runs to z=42.

const TAP := [[0.0, 0.0], [0.2, 1.0], [0.4, 1.0], [0.6, 0.0], [1.0, 0.0]]

static func _press(d: Draw, deg := 9.0) -> void:
	d.move("release", "rotate", Vector3(0, 1, 0), deg, Vector3(-8, 0, 2), TAP)

static func rel_standard_release(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(0, 0, 24, 11), 0, 2, 0.5)
	_press(d)
	d.z("metal").solid([-8, 3, 1.4, 2, 5, 2, 9, 5, 3, 9, -5, 3, 2, -5, 2, -8, -3, 1.4], 2, 5.4, 0.9)
	for i in 4:
		d.z("steel_dark").solid(Draw.oblong(1.4 + i * 2, 0, 7, 0.9, 90), 5.2, 6, 0.1)
	d.still()

static func rel_extended_paddle(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(-4, 0, 18, 11), 0, 2, 0.5)
	_press(d)
	d.z("metal").solid([-10, 3, 1.4, 6, 4, 2, 14, 12, 4, 28, 12, 5, 28, -4, 5, 12, -5, 5, -10, -3, 1.4], 2, 5, 1, [Draw.oblong(8, 0, 8, 2.6, 30)])
	d.z("rubber").solid([15, 9.4, 3, 25.6, 9.4, 4, 25.6, -1.6, 4, 15, -1.6, 3], 4.8, 6.6, 0.7).still()

static func rel_ambi_release(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(0, 0, 26, 12), 0, 2.4, 0.6).z("steel_bright").cz(0, 0, -44, 6, 2.6, 0.4)
	_press(d, 7)
	d.z("paint_blue").solid([-9, -4, 2, -9, 4, 2, 10, 6, 3, 10, -6, 3], 3, 6, 1).solid([-9, -4, 2, -9, 4, 2, 10, 6, 3, 10, -6, 3], -48, -45, 1)
	d.z("steel_dark").screw(0, 0, 6, 1, 2.4, "slot").still()
	d.z("metal").solid(Draw.oblong(0, 0, 26, 12), -44, -41.6, 0.6)

static func rel_auto_drop_release(d: Draw) -> void:
	d.z("metal").solid([-12, -8, 2, 10, -8, 2, 10, 8, 2, -12, 8, 2], 0, 2.4, 0.6)
	d.move("release", "slide", Vector3(0, -1, 0), 7, Vector3.ZERO, TAP)
	d.z("paint_green").solid([-6, 6, 1, 4, 6, 1, 4, 0, 0.6, 8, 0, 0.6, -1, -9, 0.6, -10, 0, 0.6, -6, 0, 0.6], 2.4, 5, 0.7).still()
	d.z("steel_bright").cy(-10, 4, -7, 7, 0.9, 0.2).cy(8.4, 4, -7, 7, 0.9, 0.2)

static func rel_hold_open_plus(d: Draw) -> void:
	d.z("metal").solid([-14, -7, 2, 12, -7, 2, 12, 9, 2, -14, 9, 2], 0, 4, 1)
	_press(d, 11)
	d.z("nickel").solid([-12, -4, 1.4, 6, -5, 2, 13, 0, 3, 6, 5, 2, 0, 5, 1, 0, 12, 1.4, -6, 12, 1.4, -6, 4, 1, -12, 4, 1.4], 4, 8, 1)
	d.z("steel_dark").screw(-7, 0, 8, 1, 3, "hex", 1).still()
	d.z("paint_red").solid(d.circ(8, -11, 3), 0, 3, 0.6)

static func rel_slim_flush_release(d: Draw) -> void:
	d.z("steel_dark").solid(Draw.oblong(0, 0, 34, 9), 0, 1, 0.3)
	d.move("release", "slide", Vector3(0, 0, -1), 1.2, Vector3.ZERO, TAP)
	d.z("nickel").solid(Draw.oblong(0, 0, 30, 6), 0.6, 2, 0.5)
	for i in 6:
		d.z("steel_dark").cz(-10 + i * 4, 0, 1.9, 2.2, 1, 0)
	d.still()

static func rel_triangle_pad(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(-6, 0, 14, 9), 0, 2.4, 0.5)
	_press(d)
	d.z("metal").solid([-9, 2, 1, 2, 3, 1, 2, -3, 1, -9, -2, 1], 2.4, 5, 0.6)
	d.z("alu").solid([0, 0, 2, 16, 11, 2.4, 16, -11, 2.4], 3.4, 7, 1.2)
	d.z("rubber").solid([5, 0, 1, 13.6, 6, 1, 13.6, -6, 1], 6.8, 8, 0.4).still()

static func rel_wide_speed_pad(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(-2, 0, 20, 10), 0, 3, 0.6)
	_press(d, 7)
	d.z("paint_orange").solid([-10, -8, 4, 22, -13, 5, 26, 0, 14, 22, 13, 5, -10, 8, 4], 3, 6.6, 1.4)
	for i in 5:
		d.z("steel_dark").solid(Draw.oblong(-2 + i * 5, 0, 15 + i * 1.4, 1.6, 90), 6.4, 7.8, 0.3)
	d.still()

static func rel_quiet_release(d: Draw) -> void:
	d.z("rubber").solid(Draw.oblong(0, 0, 28, 14), 0, 2.4, 0.9)
	_press(d, 6)
	d.z("steel_dark").solid(Draw.oblong(0, 0, 22, 9), 2.2, 4, 0.5)
	d.z("fabric").solid(Draw.oblong(3, 0, 14, 9), 3.8, 7, 1.6).still()

static func rel_bolt_stop_lever(d: Draw) -> void:
	d.z("steel_bright").cz(0, 0, 0, 6, 4.4, 0.6)
	d.move("release", "rotate", Vector3(0, 0, 1), 40, Vector3.ZERO, TAP)
	d.z("steel_bright").solid([-4, -4, 3, 4, -4, 3, 6, 6, 4, 18, 14, 4, 16, 19, 3, 2, 12, 6, -5, 4, 3], 2, 5.4, 0.8)
	d.z("steel_dark").screw(0, 0, 6, 1, 2.6, "slot").still()

static func rel_fail_safe_latch(d: Draw) -> void:
	d.z("metal").solid([-14, -9, 2, 14, -9, 2, 14, 9, 2, -14, 9, 2], 0, 3, 0.8)
	for i in 5:
		d.z("paint_yellow" if i % 2 else "steel_dark").solid([-13 + i * 5.2, -8.4, 0, -9 + i * 5.2, -8.4, 0, -6 + i * 5.2, -4.4, 0, -10 + i * 5.2, -4.4, 0], 2.9, 3.4, 0)
	_press(d, 8)
	d.z("metal").solid(Draw.oblong(0, 2, 24, 7), 3, 6, 0.9).still()
	d.move("lock", "slide", Vector3(-1, 0, 0), 6, Vector3.ZERO, TAP)
	d.z("paint_red").solid([4, -2, 1, 12, -2, 1, 12, 7, 1, 4, 7, 1], 6, 8.4, 0.8).still()

static func rel_two_stage_release(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(0, 0, 30, 13), 0, 2.4, 0.6)
	_press(d, 8)
	d.z("nickel").solid([-12, -4, 2, 0, -5, 1, 0, 5, 1, -12, 4, 2], 2.4, 5, 0.8)
	d.z("copper").solid([0, -5.6, 1, 12, -5, 3, 12, 5, 3, 0, 5.6, 1], 2.4, 7.4, 0.9)
	d.z("mark_white").text("1", -6, -2, 5, 1, 4, "steel_dark").text("2", 6, -2, 7.4, 1, 4, "steel_dark").still()

# ---------------------------------------------------------------- safeties

static func _shaft(d: Draw, deg := 70.0, zone := "steel_dark") -> void:
	d.move("selector", "rotate", Vector3(0, 0, 1), deg, Vector3.ZERO, TAP)
	d.z(zone).cz(0, 0, -1, 41, 4, 0.5)

## Lever outline on the left face (and mirrored at the far end if both).
static func _lever(d: Draw, zone: String, pr: Array, both := false, t := 3.4) -> void:
	d.z(zone).cz(0, 0, -t - 0.6, 0, 5.6, 0.6).solid(pr, -t - 1.2, -0.6, 0.9)
	d.z("steel_dark").screw(0, 0, t + 1.2, -1, 2.2, "slot", 0.5)
	if both:
		d.z(zone).cz(0, 0, 40, 41.4 + t, 5.6, 0.6).solid(pr, 40.6, 41.2 + t, 0.9)

static func saf_standard_selector(d: Draw) -> void:
	_shaft(d)
	_lever(d, "metal", [-4, -3, 2, 3, -3, 2, 16, 1, 2, 16, 5, 2, 3, 4, 2, -4, 3, 2])
	d.still()

static func saf_ambi_selector(d: Draw) -> void:
	_shaft(d)
	_lever(d, "paint_blue", [-4, -4, 3, 6, -4, 2, 18, -2, 2, 18, 3, 2, 6, 4, 2, -4, 4, 3], true)
	d.still()

static func saf_short_throw_selector(d: Draw) -> void:
	_shaft(d, 38)
	_lever(d, "nickel", [-5, -4, 3, 4, -4, 2, 11, 2, 2, 12, 9, 2, 6, 9, 2, 2, 5, 2, -5, 4, 3])
	d.still()
	d.z("steel_dark").solid(Draw.arc(0, 0, 19.6, 13, -14, 56, 12), -1, 0, 0.2)
	d.z("mark_white").solid(d.circ(16.4, 0, 1.6, 10), -1.6, -0.8, 0).z("paint_red").solid(d.circ(12.4, 10.6, 1.6, 10), -1.6, -0.8, 0)

static func saf_paddle_selector(d: Draw) -> void:
	_shaft(d, 55)
	_lever(d, "metal", [-4, -3, 2, 4, -4, 1, 9, -8, 4, 22, -7, 4, 24, 4, 4, 12, 7, 4, 4, 4, 2, -4, 3, 2])
	for i in 4:
		d.z("steel_dark").solid(Draw.oblong(11 + i * 3, -0.6, 10, 1, 86), -5.6, -4.4, 0.1)
	d.still()

static func saf_crossbolt_push_safe(d: Draw) -> void:
	d.move("selector", "slide", Vector3(0, 0, 1), 5, Vector3.ZERO, TAP)
	d.z("nickel").cz(0, 0, -6, 46, 5, 1)
	d.z("paint_red").cz(0, 0, -3.4, -1.6, 5.2, 0.1).z("steel_dark").cz(0, 0, -6.2, -5.8, 2.6, 0).still()
	d.z("metal").solid(d.circ(0, 0, 8, 24), -1.4, 0, 0.5)

static func saf_tang_safety(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(0, 0, 30, 11), -2, 0, 0.6)
	d.move("selector", "slide", Vector3(1, 0, 0), 8, Vector3.ZERO, TAP)
	d.z("steel_bright").solid([-9, -3.6, 1.6, 6, -3.6, 1.6, 6, 3.6, 1.6, -9, 3.6, 1.6], -5.4, -1.8, 1.2)
	for i in 4:
		d.z("steel_dark").solid(Draw.oblong(-6 + i * 3, 0, 6, 1.2, 90), -6.4, -5, 0.2)
	d.still().z("paint_red").solid(d.circ(11, 0, 1.6, 10), -2.4, -1.8, 0).z("steel_dark").cz(0, 0, -1, 41, 3, 0.4)

static func saf_grip_safety(d: Draw) -> void:
	d.move("selector", "rotate", Vector3(0, 0, 1), 9, Vector3(-4, 6, 0), TAP)
	d.z("steel_dark").cz(-4, 6, -3, 43, 3.4, 0.5)
	d.z("metal").solid([-6, 9, 2, 0, 8, 2, -3, -6, 10, -8, -26, 3, -13, -25, 3, -11, -4, 10], 6, 34, 2)
	for i in 5:
		d.z("rubber").solid(Draw.oblong(-11.4 - i * 0.3, -6 - i * 4, 3, 1.8, 0), 9, 31, 0.4)
	d.still()

static func saf_tri_mode_selector(d: Draw) -> void:
	d.z("metal").solid(d.circ(0, 0, 12, 28), -1.6, 0, 0.4)
	for i in 3:
		var a := deg_to_rad(20.0 + i * 70)
		for k in i + 1:
			d.z("paint_red" if i else "mark_white").solid(d.circ(cos(a + (k - i * 0.5) * 0.3) * 10, sin(a + (k - i * 0.5) * 0.3) * 10, 1.1, 8), -2.0, -1.5, 0)
	_shaft(d, 90)
	d.z("nickel").cz(0, 0, -5.4, -1.6, 6.6, 0.8).solid([-3, -3, 2, 6, -2.4, 1, 12, 0, 1, 6, 2.4, 1, -3, 3, 2], -7.6, -5, 0.8).still()

static func saf_lockout_key_switch(d: Draw) -> void:
	d.z("brass").cz(0, 0, -4, 0, 9, 0.8).z("steel_dark").cz(0, 0, -1, 41, 4, 0.5).solid([-8, 14, 2, 8, 14, 2, 8, 9, 1, -8, 9, 1], -1.4, 0, 0.3)
	d.move("selector", "rotate", Vector3(0, 0, 1), 90, Vector3.ZERO, TAP)
	d.z("nickel").at(0, 0, -4, 0, 90).solid([0, -2, 0.4, 5, -2, 0.4, 7, -7, 3, 17, -7, 4, 17, 7, 4, 7, 7, 3, 5, 2, 0.4, 0, 2, 0.4], -1, 1, 0.4, [d.circ(12.6, 0, 3)]).home().still()

static func saf_silent_safe(d: Draw) -> void:
	_shaft(d, 60)
	d.z("rubber").cz(0, 0, -5, -0.4, 6.4, 1.6).solid([-4, -4, 3, 8, -4, 3, 17, 0, 4, 8, 5, 3, -4, 4, 3], -5.4, -1, 1.8)
	d.still().z("fabric").solid(Draw.oblong(4, 0, 34, 17), -0.8, 0, 0.2)

static func saf_illuminated_safe(d: Draw) -> void:
	d.z("steel_dark").solid(Draw.arc(0, 0, 17, 9.6, -30, 120, 20), -2, 0, 0.4)
	d.z("glow_green").solid(d.circ(13.2, 0, 2.4, 14), -2.6, -1.8, 0.2)
	d.z("glow_red").solid(d.circ(4, 12.6, 2.4, 14), -2.6, -1.8, 0.2)
	_shaft(d, 72)
	_lever(d, "metal", [-5, -3, 2, 3, -3, 2, 10, -1.4, 1, 10, 1.4, 1, 3, 3, 2, -5, 3, 2])
	d.z("glow_amber").solid(Draw.oblong(4, 0, 8, 1.2), -5, -4.4, 0).still()

static func saf_decocker_lever(d: Draw) -> void:
	_shaft(d, -44)
	_lever(d, "nickel", [-5, 4, 3, 4, 5, 2, 14, 2, 4, 20, -8, 4, 14, -11, 3, 9, -3, 6, -5, -4, 3])
	d.still()
	d.z("steel_dark").solid([-6, 6, 4, 19, 6, 4, 22, -21, 4, 6, -24, 4], -1, 0, 0.3)
	d.z("paint_orange").solid([9, -15, 0.4, 17, -15, 0.4, 13, -20, 0.4], -1.6, -0.8, 0.1)

static func saf_owner_tag_safety(d: Draw) -> void:
	d.z("polymer").solid([-12, -10, 3, 14, -10, 3, 14, 10, 3, -12, 10, 3], -4, 0, 1.2)
	d.z("screen").solid(Draw.oblong(4, 0, 14, 12, 90), -4.6, -3.8, 0.2)
	for i in 3:
		d.z("glow_blue").solid(Draw.arc(4, -3, 7.4 - i * 2.2, 6.6 - i * 2.2, 20, 160, 10), -5, -4.4, 0)
	_shaft(d, 40)
	d.still().z("glow_green").solid(d.circ(-8, 6, 1.6, 10), -4.8, -3.8, 0.1)

static func saf_dead_man_safety(d: Draw) -> void:
	d.z("steel_dark").cz(0, 0, -1, 41, 4, 0.5)
	d.move("selector", "rotate", Vector3(0, 0, 1), 16, Vector3.ZERO, TAP)
	d.z("paint_red").solid([-4, 5, 3, 5, 5, 3, 6, -4, 4, 2, -30, 4, -5, -34, 3, -7, -28, 3, -2, -8, 4], -5, -1, 1.3)
	d.z("steel_dark").screw(0, 0, 5, -1, 3, "slot", 0.6).still()
	d.z("steel_bright").at(0, 0, -2.6, 0, 0, 40).coil(5, 14, 2, 0.6, 5).home()

static func saf_sprint_block_safety(d: Draw) -> void:
	d.z("metal").solid(Draw.oblong(4, 0, 34, 13), -2.4, 0, 0.7)
	d.move("selector", "slide", Vector3(1, 0, 0), 12, Vector3.ZERO, [[0.0, 0.0], [0.2, 1.0], [0.4, 0.0], [0.6, 1.0], [0.8, 0.0], [1.0, 0.0]])
	d.z("brass").cz(-4, 0, -6, -1, 5.4, 1.2).z("steel_dark").cz(-4, 0, -6.4, -5.8, 2, 0).still()
	d.z("steel_dark").cz(0, 0, -1, 41, 3.4, 0.4)
	for i in 3:
		d.z("paint_yellow").solid([8 + i * 4, -3, 0, 10 + i * 4, -3, 0, 12 + i * 4, 0, 0, 10 + i * 4, 3, 0, 8 + i * 4, 3, 0, 10 + i * 4, 0, 0], -2.8, -2.3, 0)

# ---------------------------------------------------------------- ejection ports: a frame about 40 x 12 on the right face

static func _frame(d: Draw, zone := "metal", w := 46.0, h := 18.0, t := 2.4, iw := 38.0, ih := 11.0) -> void:
	d.z("hole").solid(Draw.oblong(0, 0, iw, ih, 0, 2), 0.05, 0.2, 0)
	d.z(zone).solid(Draw.rect(-w * 0.5, w * 0.5, -h * 0.5, h * 0.5, 3), 0, t, 0.7, [Draw.rect(-iw * 0.5, iw * 0.5, -ih * 0.5, ih * 0.5, 2)])

static func ejp_standard_port(d: Draw) -> void:
	_frame(d)
	d.z("metal").solid([-26, -5, 1, -21, -7, 1, -21, 7, 1, -26, 5, 1], 0, 6, 1)
	d.z("steel_dark").screw(20.8, 6.6, 2.4, 1, 1.4, "slot").screw(20.8, -6.6, 2.4, 1, 1.4, "slot")

static func ejp_forward_eject(d: Draw) -> void:
	_frame(d, "metal", 50)
	d.z("alu").solid([-22, 8, 1, 14, 8, 1, 34, 4, 3, 40, -2, 3, 34, -8, 3, -22, -8, 1], 7, 9, 0.7)
	d.z("alu").box(-22, 14, 6, 8.4, 0, 8, 0.6).box(-22, 14, -8.4, -6, 0, 8, 0.6)
	d.z("paint_yellow").solid([20, -3, 0, 27, -1, 0, 20, 2.6, 0], 8.9, 9.4, 0)

static func ejp_case_catcher(d: Draw) -> void:
	_frame(d, "metal", 50, 20)
	d.z("steel_bright").wire([Vector3(-24, 9, 2), Vector3(-24, 9, 26), Vector3(24, 9, 26), Vector3(24, 9, 2)], 1.3, 3)
	d.z("fabric").at(0, 0, 14).loft([[-23, -7, 0, 15, 12, 3], [0, -12, 0, 21, 13, 3], [23, -7, 0, 15, 12, 3]], 2, 4).home()
	d.z("steel_dark").at(0, 0, 14).box(-22, 22, 5, 9.4, -12, 12, 0.8).home().z("brass").at(0, 0, 14).cx(-12, 0, 3, 11, -3, 0.4).cx(2, 14, 3, 10.6, 3, 0.4).home()

static func ejp_sealed_dust_port(d: Draw) -> void:
	d.z("rubber").solid(Draw.rect(-25, 25, -11, 11, 4), 0, 2, 0.8)
	d.move("door", "rotate", Vector3(1, 0, 0), 104, Vector3(0, -8.6, 2.6), TAP)
	d.z("metal").solid(Draw.rect(-22, 22, -8, 8, 2.4), 1.8, 4.2, 0.9)
	d.solid(Draw.rect(-16, 16, -4, 4, 1.6), 4, 5, 0.5)
	d.z("nickel").box(-3, 3, 6.4, 9, 3, 5.6, 0.6).still()
	d.z("steel_bright").cx(-23, 23, 1.5, -8.6, 2.6, 0.3)

static func ejp_heat_vent_port(d: Draw) -> void:
	_frame(d, "metal", 60, 20, 3, 30, 11)
	for s in [1.0, -1.0]:
		for i in 3:
			d.z("copper").at(s * (18.4 + i * 4.0), 0, 2.6, 0, 34).box(-1, 1, -7.6, 7.6, -2, 3, 0.4).home()

static func ejp_top_eject_port(d: Draw) -> void:
	_frame(d, "metal", 48, 14, 3, 0.4, 0.4)
	d.z("metal").solid([-22, 5, 1, 22, 5, 1, 18, 30, 4, -18, 30, 4], 0, 3, 0.8)
	d.z("hole").solid(Draw.rect(-14, 14, 13, 26, 3), 2.9, 3.2, 0)
	d.z("steel_bright").solid([-14, 26, 1, 14, 26, 1, 11, 33, 2, -11, 33, 2], 3, 7, 0.8)
	d.z("metal").at(0, 0, 0, 90).rail(-20, 20, 2.6, 15.6, 4.4, 8).home()
	d.slot("port_rail", 0, 0, 7, 90)

static func ejp_hold_back_ejector(d: Draw) -> void:
	_frame(d, "metal", 50, 20, 3)
	d.z("glass").solid(Draw.rect(-22, 22, -8, 8, 3), 2.6, 12, 1.6)
	for i in 4:
		d.z("brass").cy(-14 + i * 9, 7, -5, 5, 3, 0.5)
	d.z("metal").box(-24, 24, -10, -7.4, 0, 13, 1)
	d.move("gate", "slide", Vector3(1, 0, 0), 14, Vector3.ZERO, TAP)
	d.z("paint_orange").solid([20, -5, 1, 27, -5, 1, 27, 5, 1, 20, 5, 1], 11.6, 14, 0.8).still()

static func ejp_scrap_magnet_port(d: Draw) -> void:
	_frame(d)
	d.z("paint_red").at(0, 0, 8).solid(Draw.arc(18, 0, 13, 7, 90, 270, 18), -4, 4, 1).solid(Draw.rect(18, 25, 7, 13, 0.4), -4, 4, 1).solid(Draw.rect(18, 25, -13, -7, 0.4), -4, 4, 1)
	d.z("nickel").solid(Draw.rect(25, 32, 7, 13, 1), -4, 4, 1).solid(Draw.rect(25, 32, -13, -7, 1), -4, 4, 1).home()
	d.z("metal").box(2, 9, -4, 4, 0, 6, 0.8)
	d.z("brass").cx(26, 34, 2.4, 0, 9, 0.4)

static func ejp_kicker_ejector(d: Draw) -> void:
	_frame(d, "metal", 48, 18, 3)
	d.z("metal").box(-34, -22, -7, 7, 0, 8, 1.4)
	d.move("kick", "rotate", Vector3(0, 1, 0), -34, Vector3(-28, 0, 5), [[0.0, 0.0], [0.1, 1.0], [0.3, 0.0], [1.0, 0.0]])
	d.z("paint_yellow").solid([-32, -4, 2, -8, -3, 1, -4, 0, 1, -8, 3, 1, -32, 4, 2], 6, 9.4, 0.8)
	d.still().z("copper").coil(-22, -12, 2.2, 0.7, 5, 0, 4)
	d.z("steel_dark").cy(-28, 6, -8, 8, 2, 0.4)
