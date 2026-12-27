extends RefCounted
## Suppressors, bayonets and things that hang on the muzzle. Suppressors run +X from the barrel's shoulder.
## Bayonets clamp under a lug at the origin: hilt hangs just below it, the blade runs +X.

const B := preload("res://scripts/models/brl_common.gd")
const TURN := [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]]

static func _caps(d: Draw, zone: String, x1: float, r: float, bore := 5.0) -> void:
	B.tube(d.z(zone), [-6, 10, -4, 12, 2, 13, 5, r - 0.6, 12, r - 0.6], 6.4, 36)
	B.tube(d.z(zone), [x1 - 8, r - 0.6, x1 - 2, r - 0.6, x1, r - 3], bore, 36)

# ---------------------------------------------------------------- suppressors

static func mz_pocket_thimble(d: Draw) -> void:
	B.tube(d.z("metal"), [-5, 10, -3, 13, 0, 14, 40, 12.4, 46, 10, 48, 7], 4.6, 36)
	for r in 5:
		for k in 14:
			d.z("steel_dark").at(6 + r * 7, 0, 0, k * 360.0 / 14 + (12.8 if r % 2 else 0.0)).cy(0, 0, 12.6 - r * 0.22, 13.9 - r * 0.3, 1.3, 0.1).home()
	d.z("nickel").tube(-3, 1, 15, 13)

static func mz_piston_assist_pistol_can(d: Draw) -> void:
	d.move("booster", "slide", Vector3(1, 0, 0), 9, Vector3.ZERO, [[0.0, 0.0], [0.1, 1.0], [0.5, 0.0], [1.0, 0.0]])
	B.tube(d.z("steel_bright"), [-6, 8.6, 26, 8.6], 5, 26)
	d.coil(-3, 22, 10.4, 1.2, 6).still()
	B.tube(d.z("metal"), [8, 14, 10, 16, 118, 16, 121, 14, 122, 11], 5, 38)
	d.z("steel_dark").knurl("x", 0, 0, 12, 24, 16.8, 36, 0.8, 0.6)
	d.z("copper").tube(28, 30, 16.6, 15)
	d.box2(90, 112, -1.6, 1.6, 15.4, 16.2, 0.1) 

static func mz_needle_titanium(d: Draw) -> void:
	B.tube(d.z("nickel"), [-5, 9, -3, 11, 118, 11, 121, 9, 124, 6], 3.4, 34)
	for i in 9:
		d.z("steel_dark").tube(14 + i * 11, 14.8 + i * 11, 11.2, 10)
	d.z("paint_blue").tube(4, 10, 11.4, 10.4)
	d.z("brass").tube(100, 104, 11.5, 10)

static func mz_cathedral_high_cap(d: Draw) -> void:
	_caps(d, "metal", 212, 24)
	d.z("metal").shell(d.circ(0, 0, 25, 40), 10, 206, 2, [])
	for i in 8:
		var a := i * 45.0
		d.at(0, 0, 0, a).z("metal").solid([12, 24, 0, 204, 24, 0, 196, 28.6, 2, 24, 28.6, 2], -1.7, 1.7, 0.6).home()
	for x in [40, 90, 140, 190]:
		for i in 8:
			d.at(0, 0, 0, i * 45.0 + 22.5).z("steel_dark").box(x - 13, x + 9, 24.6, 25.5, -3.4, 3.4, 0.3).cx(x + 8, x + 12, 0.1, 25, 0, 0).home()

static func mz_chameleon_modular(d: Draw) -> void:
	_caps(d, "metal", 176, 19)
	var z := ["paint_green", "metal", "copper", "alu"]
	for i in 4:
		B.tube(d.z(z[i]), [10 + i * 40, 18, 11 + i * 40, 19.6, 44 + i * 40, 19.6, 45 + i * 40, 18], 5, 38)
		d.z("steel_dark").knurl("x", 0, 0, 45 + i * 40, 50 + i * 40, 18.6, 40, 0.8, 0.3)
		for k in 6:
			d.z("steel_dark").at(0, 0, 0, k * 60.0).box(16 + i * 40, 38 + i * 40, 19, 20, -1, 1, 0.2).home()

static func mz_dew_wet_can(d: Draw) -> void:
	_caps(d, "nickel", 160, 20)
	d.z("glass").tube(12, 152, 20, 18.6)
	d.z("paint_blue").tube(14, 150, 16.6, 8)
	for i in 6:
		d.z("nickel").tube(18 + i * 24, 21 + i * 24, 20.6, 7.6)
	d.z("copper").cy(80, 0, 19, 28, 4, 0.8).z("steel_dark").knurl("y", 80, 0, 27, 32, 5.4, 16, 0.8, 0.6)

static func mz_spine_monocore(d: Draw) -> void:
	_caps(d, "metal", 164, 18)
	d.z("metal").shell(d.circ(0, 0, 18.6, 38), 10, 158, 2, [d.win(84, 0, 130, 15, 7), d.win(84, 180, 130, 15, 7)])
	for i in 9:
		d.z("nickel").at(24 + i * 15, 0, 0, 0, 0, 58 if i % 2 else -58).box(-1.4, 1.4, -17, 17, -13, 13, 0.4).home()

static func mz_chimney_stack(d: Draw) -> void:
	_caps(d, "metal", 200, 17)
	for i in 6:
		var x := 8.0 + i * 31
		var r := 25.0 - i * 1.5
		B.tube(d.z("metal"), [x, r - 4, x + 3, r, x + 25, r, x + 28, r - 4, x + 31, r - 5], 5.4, 36)
		d.z("copper").tube(x + 8, x + 10, r + 0.6, r - 1)
		for k in 6:
			d.z("steel_dark").at(0, 0, 0, k * 60.0 + i * 30).box(x + 14, x + 21, r - 0.6, r + 0.5, -2.4, 2.4, 0.2).home()

static func mz_shell_can(d: Draw) -> void:
	B.tube(d.z("steel_bright"), [-30, 9.4, -2, 9.4], 8.2, 28)
	d.z("metal").sec(Draw.gon(0, -7, 27, 8, 22.5, 5), 6, 220, 3, [d.circ(0, 0, 10, 24)])
	B.tube(d.z("metal"), [-3, 13, 0, 15, 8, 15], 9, 32)
	for s in [1.0, -1.0]:
		for i in 5:
			d.z("steel_dark").side2(Draw.oblong(30 + i * 40, -7, 28, 4), 24.4, 25.6, 0.3)
	d.z("steel_bright").box(16, 210, 17.6, 19, -2, 2, 0.4)

static func mz_drumroll_support(d: Draw) -> void:
	_caps(d, "metal", 206, 21)
	B.tube(d.z("metal"), [8, 21, 200, 21], 6, 36)
	for i in 15:
		d.z("steel_dark" if i % 5 == 4 else "metal").turn([14 + i * 12.2, 20, 15 + i * 12.2, 28, 18 + i * 12.2, 28, 19 + i * 12.2, 20], 0, 0, 36)
	for i in 3:
		d.at(0, 0, 0, i * 120.0 + 90).z("copper").cx(10, 198, 2.6, 24.6, 0, 0.6).home()

static func mz_colossus_thunder_can(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 13, -3, 17, 6, 18, 14, 31, 18, 32, 262, 32, 268, 29, 270, 24], 8, 44)
	for x in [40, 128, 216]:
		d.z("steel_dark").tube(x, x + 18, 33.6, 31, 0, 0, 1)
		for k in 8:
			d.z("nickel").at(x + 9, 0, 0, k * 45.0).cy(0, 0, 33, 35, 3, 0.4).home()
	d.z("rubber").wire([Vector3(74, 32, 0), Vector3(78, 52, 0), Vector3(100, 56, 0), Vector3(122, 52, 0), Vector3(126, 32, 0)], 5, 6, 12)
	d.text("COLOSSUS", 172, -6, 31.9, 1, 9).text("COLOSSUS", 172, -6, 31.9, -1, 9)

static func mz_shroud_can_handguard(d: Draw) -> void:
	_caps(d, "alu", 226, 22)
	var w := []
	for i in 7:
		for a in [30, 150, 210, 330]:
			w.append(d.win(30 + i * 26, a, 18, 7, 3.5))
	d.z("alu").shell(Draw.gon(0, 0, 26, 8, 22.5, 3), 10, 220, 2.2, w)
	d.z("steel_dark").tube(8, 220, 17, 6)
	d.at(0, 0, 0, 180).z("alu").rail(60, 170, 23.4).home()
	d.slot("rail_under", 115, -29, 0, 180)

static func mz_field_wrap_can(d: Draw) -> void:
	B.tube(d.z("polymer"), [-5, 11, -2, 17, 8, 18.6, 140, 18, 146, 16, 148, 9], 5, 30)
	d.z("fabric")
	for i in 6:
		var pts := []
		for k in 14:
			var a := k * TAU / 13
			pts.append(Vector3(18 + i * 21 + a * 2.6, sin(a) * 18.4, cos(a) * 18.4))
		d.wire(pts, 1.6, 2, 6)
	d.z("paint_yellow").tube(60, 78, 19, 17.6)
	d.text("USE ONCE", 69, -1.4, 19, 1, 2.8, "steel_dark").text("USE ONCE", 69, -1.4, 19, -1, 2.8, "steel_dark")
	d.z("steel_bright").box(-2, 12, 17.6, 23, -4, 4, 0.8).z("steel_dark").cz(5, 20, -6, 6, 1.8, 0.3)

static func mz_overwatch_long_silencer(d: Draw) -> void:
	_caps(d, "metal", 300, 17)
	d.z("metal").sec(_flute(17, 8, 1.8), 10, 292, 1)
	d.z("fabric").tube(110, 200, 18.6, 16, 0, 0, 1.4)
	for x in [116, 152, 188]:
		d.z("leather").tube(x, x + 6, 19.4, 18).z("brass").box2(x, x + 6, -2.6, 2.6, 18.6, 20, 0.3)

static func _flute(r: float, n: int, deep: float) -> Array:
	var a := []
	for i in n * 6:
		var t := i * TAU / (n * 6)
		var rr := r - deep * maxf(0.0, cos(t * n))
		a.append_array([cos(t) * rr, sin(t) * rr, 0])
	return a

static func mz_lantern_glow(d: Draw) -> void:
	_caps(d, "metal", 150, 19)
	var w := []
	for i in 6:
		w.append(d.win(52, i * 60.0 + 30, 58, 11, 5))
	d.z("metal").shell(d.circ(0, 0, 20, 38), 10, 144, 2.2, w)
	d.z("glow_amber").tube(22, 82, 13, 7)
	d.z("steel_dark").tube(80, 146, 18, 6)
	d.z("copper").tube(88, 92, 20.6, 19).tube(134, 138, 20.6, 19)

# ---------------------------------------------------------------- bayonets

## Clamp under the lug, hilt from x -6 to 88 around y -16. shape decides the grip slabs.
static func _hilt(d: Draw, zone: String, guard := "metal") -> void:
	d.z("steel_dark").box(-9, 10, -9, 0, -7, 7, 1).box2(-8, 9, -3, 3, 6, 9, 0.8)
	d.z(zone).loft([[-10, -17, 0, 8, 6, 3], [4, -16, 0, 7, 6, 3], [40, -16, 0, 8, 6.6, 3], [78, -16, 0, 7.4, 6, 3]], 1.6, 5)
	d.z("steel_dark").screw2(16, -16, 6.4, 2.2, "slot", 0.6).screw2(62, -16, 6.4, 2.2, "slot", 0.6)
	d.z(guard)

## Two-edged blade from outline in side view with a ground edge on both flanks.
static func _blade(d: Draw, zone: String, pr: Array, edge: Array, t := 2.2) -> void:
	d.z(zone).solid(pr, -t, t, 0.5)
	d.z("steel_bright").solid(edge, -t - 0.25, t + 0.25, 0.1)

static func mz_fold_out_spike(d: Draw) -> void:
	d.z("steel_dark").box(-12, 14, -14, 0, -8, 8, 1.6)
	d.move("spike", "rotate", Vector3(0, 0, 1), -172, Vector3(8, -11, 0), [[0.0, 0.0], [0.4, 0.0], [0.55, 1.0], [0.85, 1.0], [1.0, 0.0]])
	d.z("steel_bright").cz(8, -11, -10, 10, 4, 0.6)
	d.sec([0, -15.6, 0, 3.4, -11, 0, 0, -6.4, 0, -3.4, -11, 0], 10, 150, 0.6).turn([150, 3.2, 176, 0.6, 178, 0], -11, 0, 4).still()
	d.z("paint_red").box2(-8, -2, -10, -5, 7.8, 9.4, 0.6)

static func mz_knife_bayonet(d: Draw) -> void:
	_hilt(d, "polymer")
	d.box(76, 82, -28, -2, -8, 8, 1.4)
	_blade(d, "metal", [82, -22, 0, 196, -22, 3, 232, -14, 0.4, 214, -10, 2, 82, -10, 0], [84, -23.4, 0, 196, -23.4, 3, 232, -14.4, 0, 198, -19, 3, 84, -19.4, 0])
	d.z("steel_dark").side2(Draw.oblong(134, -13.4, 90, 2.2), 2.0, 2.5, 0)

static func mz_sword_bayonet(d: Draw) -> void:
	_hilt(d, "wood", "brass")
	d.solid([76, -36, 4, 84, -34, 2, 84, 2, 2, 78, 2, 2, 78, -28, 3, 70, -34, 3], -5, 5, 1).turn([-16, 0, -16, 6, -10, 8, -8, 6], -17, 0, 18)
	_blade(d, "nickel", [84, -25, 0, 330, -23, 6, 372, -13, 0.4, 330, -9, 6, 84, -9, 0], [86, -26.6, 0, 330, -24.6, 6, 372, -13.4, 0, 332, -20.4, 6, 86, -22, 0])
	d.z("steel_dark").side2(Draw.oblong(200, -14, 210, 4), 1.9, 2.5, 0)

static func mz_socket_bayonet(d: Draw) -> void:
	d.z("metal").box(-10, 12, -10, 0, -7, 7, 1.4)
	d.tube(-4, 74, 11, 8, -20, 0, 1).tube(20, 27, 13, 10, -20, 0, 0.6)
	d.z("hole").box2(6, 40, -22, -18, 10.4, 11.3, 0)
	d.z("metal").wire([Vector3(66, -26, 0), Vector3(82, -34, 0), Vector3(98, -34, 0), Vector3(120, -31, 0)], 4.4, 5, 12)
	d.z("steel_bright").at(0, -31, 0).sec([-6, -4, 0, 6, -4, 0, 0, 7, 0], 116, 300, 0.4).solid([300, -4, 0, 344, 0, 0, 300, 7, 0], -1, 1, 0).home()

static func mz_tanto_bayonet(d: Draw) -> void:
	_hilt(d, "rubber")
	d.box(76, 84, -29, 0, -9, 9, 0.6)
	_blade(d, "metal", [84, -26, 0, 188, -26, 0, 214, -8, 0, 84, -8, 0], [86, -27.4, 0, 188.6, -27.4, 0, 215, -8.4, 0, 208, -8.4, 0, 184, -21, 0, 86, -21, 0], 3.4)
	for i in 5:
		d.z("hole").solid(d.circ(100 + i * 14, -14, 3), -3.6, 3.6, 0)

static func mz_saw_back_bayonet(d: Draw) -> void:
	_hilt(d, "leather")
	for i in 7:
		d.z("steel_dark").tube(4 + i * 10, 5.4 + i * 10, 8.6, 6, -16)
	d.z("metal").box(76, 82, -29, -1, -8, 8, 1.4)
	var pr := [82, -24, 0, 190, -24, 3, 228, -14, 0.4, 206, -8, 1]
	for i in 11:
		pr.append_array([200 - i * 10, -8, 0, 196 - i * 10, -12.4, 0])
	pr.append_array([84, -8, 0])
	_blade(d, "metal", pr, [84, -25.4, 0, 190, -25.4, 3, 228, -14.4, 0, 192, -21, 3, 84, -21, 0])

static func mz_wirecutter_bayonet(d: Draw) -> void:
	_hilt(d, "polymer")
	d.box(76, 82, -28, -2, -8, 8, 1.4)
	_blade(d, "metal", [82, -23, 0, 170, -23, 4, 204, -12, 1, 190, -8, 2, 82, -8, 0], [84, -24.4, 0, 170, -24.4, 4, 202, -13, 0, 172, -20, 4, 84, -20, 0], 2.4)
	d.z("hole").solid(Draw.oblong(166, -15, 20, 6), -2.6, 2.6, 0)
	d.move("jaw", "rotate", Vector3(0, 0, 1), 26, Vector3(152, -18, 0), TURN)
	d.z("paint_orange").solid([92, -36, 4, 142, -26, 3, 168, -24, 2, 180, -16, 0.6, 152, -12, 4, 142, -17, 3, 90, -29, 3], 2.8, 6, 0.8)
	d.z("steel_bright").screw(152, -18, 6, 1, 4, "slot").still()

static func mz_ceremonial_sabre_lug(d: Draw) -> void:
	_hilt(d, "ivory", "brass")
	d.wire([Vector3(-10, -22, 0), Vector3(-4, -40, 0), Vector3(30, -44, 0), Vector3(66, -40, 0), Vector3(80, -26, 0)], 2.2, 6).box(77, 83, -27, -3, -8, 8, 1.4)
	d.wire([Vector3(16, -24, 7), Vector3(20, -40, 6), Vector3(46, -42, 8), Vector3(72, -28, 9)], 1.4, 5)
	var pr := [83, -23, 0]
	var ed := [84, -24.4, 0]
	for i in 9:
		pr.append_array([110 + i * 26, -23 + i * i * 0.34, 0])
		ed.append_array([110 + i * 26, -24.4 + i * i * 0.34, 0])
	pr.append_array([352, 8, 0.2])
	ed.append_array([352, 7.6, 0])
	for i in 9:
		pr.append_array([318 - i * 26, -9 + (8 - i) * (8 - i) * 0.3, 0])
		ed.append_array([318 - i * 26, -20.4 + (8 - i) * (8 - i) * 0.34, 0])
	pr.append_array([83, -10, 0])
	_blade(d, "nickel", pr, ed, 1.9)
	d.z("paint_red").wire([Vector3(-12, -20, 0), Vector3(-20, -34, 3), Vector3(-16, -50, 0)], 1.8, 5).turn_y([-72, 0, -72, 5, -66, 4.4, -52, 2.6, -50, 0], -16, 0, 12)

static func mz_entrenching_blade_lug(d: Draw) -> void:
	_hilt(d, "wood")
	d.tube(74, 100, 8.6, 5, -16, 0, 1)
	d.plan([96, -8, 3, 116, -30, 8, 168, -34, 10, 214, 0, 6, 168, 34, 10, 116, 30, 8, 96, 8, 3], -18, -15.4, 0.8)
	d.box(96, 170, -15.6, -13, -2, 2, 0.8)
	d.z("steel_bright").plan([190, -17.6, 0, 214, 0, 6, 190, 17.6, 0, 188, 15, 0, 208, 0, 5, 188, -15, 0], -18.6, -15, 0.2)
	d.z("hole").plan(d.circ(128, 17, 5), -18.2, -15.2, 0)

# ---------------------------------------------------------------- things on the muzzle thread

static func mz_breacher_knocker(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 11, -4, 13, 10, 13, 14, 17, 30, 17, 32, 16], 6, 34)
	for i in 4:
		d.at(0, 0, 0, i * 90.0 + 45).z("steel_bright").solid([30, 8, 0, 40, 8, 0, 66, 14, 0.4, 40, 17, 1, 30, 17, 0], -4.4, 4.4, 0.8).home()
	d.z("paint_yellow").tube(18, 24, 17.8, 16)

static func mz_muzzle_hook(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 11, -4, 13, 24, 13, 26, 12], 6, 32)
	d.z("metal").box(4, 22, -20, -10, -6, 6, 1.4)
	d.z("steel_bright").wire([Vector3(13, -14, 0), Vector3(30, -26, 0), Vector3(58, -26, 0), Vector3(74, -8, 0), Vector3(66, 14, 0), Vector3(48, 18, 0), Vector3(40, 8, 0)], 4, 6, 14)
	d.ball(40, 8, 0, 4)

static func mz_launcher_spigot_ring(d: Draw) -> void:
	B.tube(d.z("metal"), [-6, 10.6, -4, 11, 96, 11, 98, 10], 5, 32)
	for i in 5:
		d.z("steel_dark").tube(24 + i * 14, 28 + i * 14, 12.4, 10.4, 0, 0, 0.4)
	d.z("metal").tube(2, 12, 17, 10, 0, 0, 1)
	d.z("steel_bright").strap([6, 16, 22, 17, 40, 14.6, 56, 13.4], 5, 1.4, 4)

static func mz_team_pennant(d: Draw) -> void:
	B.tube(d.z("metal"), [-5, 11, -4, 12, 8, 12, 9, 11], 6, 30)
	d.z("steel_bright").cy(2, 0, -78, -10, 1.6, 0.3).z("brass").ball(2, -80, 0, 3)
	d.move("wave", "rotate", Vector3(0, 1, 0), 24, Vector3(2, 0, 0), [[0.0, 0.0], [0.25, 1.0], [0.5, 0.0], [0.75, -1.0], [1.0, 0.0]])
	for i in 8:
		var a := 27.0 - i * 3.2
		var b := 27.0 - (i + 1) * 3.2
		d.z("paint_red" if i % 2 == 0 else "mark_white").at(2 - i * 10, -42, sin(i * 0.9) * 3, 0, cos(i * 0.9 + 0.4) * 14).solid([0.6, -a, 0, 0.6, a, 0, -10.4, b, 0, -10.4, -b, 0], -0.5, 0.5, 0.1)
	d.home().still()
