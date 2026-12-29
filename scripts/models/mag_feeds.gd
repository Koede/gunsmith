extends RefCounted
## Feeds that belong to a fire unit: belts, tubes, cylinders, fixed boxes, clips and secondary feeds. See mag_common.gd.
## Belts enter at the mount from the left (-Z) and hang there; tubes start at the mount and run +X; cylinders are centred on it.

const M := preload("res://scripts/models/mag_common.gd")
const SOCKET := -14.0

## Points along a belt that comes out of the tray and hangs: returns [[y, z, lean]] spaced by `pitch`.
static func _hang(n: int, pitch: float, out: float, sway := 0.0) -> Array:
	var pts := []
	var y := -2.0
	var zz := 2.0
	var a := 180.0
	for i in n:
		pts.append([y, zz, a])
		if zz > -out * 0.45:
			a = 180.0
		else:
			a = minf(a + 26.0, 270.0 + sin(i * 0.55) * sway)
		y += sin(deg_to_rad(a)) * pitch
		zz += cos(deg_to_rad(a)) * pitch
	return pts

static func _feeding(d: Draw) -> void:
	d.move("belt_end", "slide", Vector3(0, 0, 1), 6, Vector3.ZERO, M.RISE)

# ---------------------------------------------------------------- belts

# Woven khaki belt: stitched pockets on a folded strip, frayed brass-tipped tab.
static func mag_cloth_belt(d: Draw) -> void:
	var pts := _hang(22, 11.6, 26, 14)
	for i in pts.size():
		var p: Array = pts[i]
		if i == 0: _feeding(d)
		M.shot(d, -30, p[0], p[1], 58, 4.4, "r")
		if i == 3: d.still()
	var line := []
	for i in pts.size():
		line.append(Vector3(-4, pts[i][0], pts[i][1]))
	d.z("fabric")
	for i in pts.size():
		var p: Array = pts[i]
		d.at(0, p[0], p[1], -float(p[2])).box(-17, 9, -5.6, 5.6, -5.2, 5.2, 1.6).home()
	var e: Array = pts[-1]
	d.z("brass").at(0, e[0] - 12, e[1]).box(-14, 6, -8, 6, -1.4, 1.4, 0.6).home()

# Steel links: two loops ahead and one behind per round, each link its own piece.
static func mag_disintegrating_link_belt(d: Draw) -> void:
	var pts := _hang(20, 11.8, 24, 6)
	for i in pts.size():
		var p: Array = pts[i]
		if i == 0: _feeding(d)
		M.shot(d, -30, p[0], p[1], 58, 4.6, "r")
		d.z("steel_bright").tube(-15, -9, 6.0, 4.7, p[0], p[1]).tube(1, 7, 6.0, 4.7, p[0], p[1])
		d.at(0, p[0], p[1], -float(p[2])).box(-8, 0, -1, 1, 3, 10, 0.3).home()
		if i == 3: d.still()

# Shoulder belt: runs up out of the tray in a big loop, as if carried on a shoulder, with a leather keeper.
static func mag_shoulder_belt(d: Draw) -> void:
	var n := 26
	for i in n:
		var t := float(i) / (n - 1)
		var a := deg_to_rad(180.0 + 270.0 * t)
		var yy := -62.0 + sin(a + PI * 0.5) * 62.0 * (1.0 if t < 0.7 else 1.0)
		var zz := -46.0 + cos(a + PI * 0.5) * -46.0
		var pos := Vector3(0, -58 + cos(t * TAU * 0.86) * 56, -44 - sin(t * TAU * 0.86 + 0.0) * 44 + 40 * maxf(0, 0.12 - t) / 0.12)
		if i == 0: _feeding(d)
		M.shot(d, -30, pos.y, pos.z, 58, 4.6, "r", "paint_red" if i % 5 == 4 else "copper")
		d.z("steel_dark").tube(-13, 3, 5.8, 4.7, pos.y, pos.z)
		if i == 3: d.still()
	d.at(0, -60, -86).z("leather").box(-20, 12, -24, 20, -8, 8, 2.4).z("brass").screw(-4, 8, 8, -1, 4, "slot").screw(-4, -12, 8, -1, 4, "slot").home()

# Belt box: green tin with a hinged lid and latch, belt rising out of a rubber-lipped slot.
static func mag_belt_box(d: Draw) -> void:
	var pts := [[-2, 2], [-3, -9], [-7, -20], [-16, -28]]
	_feeding(d)
	for p in pts:
		M.shot(d, -30, p[0], p[1], 58, 4.8, "r")
		d.z("steel_dark").tube(-15, -9, 6, 4.9, p[0], p[1]).tube(1, 7, 6, 4.9, p[0], p[1])
	d.still()
	d.z("paint_green").at(0, 0, -44)
	d.plan([-44, -26, 4, 44, -26, 4, 44, 26, 4, -44, 26, 4], -112, -26, 1.4)
	d.plan([-46, -28, 4, 46, -28, 4, 46, 28, 4, -46, 28, 4], -36, -24, 1.4)
	d.z("rubber").box(-38, 38, -26, -20, 4, 26, 1.6)
	for x in [-26, 0, 26]:
		d.z("paint_green").box2(x - 5, x + 5, -104, -44, 24, 28, 1.4)
	d.z("steel_bright").screw(-38, -30, 28, -1, 3, "pin", 2).screw(38, -30, 28, -1, 3, "pin", 2)
	d.z("steel_dark").box(44, 50, -54, -28, -7, 7, 1.4)
	d.text("BELT 100", 0, -78, 28.2, -1, 9)
	d.home()

# Crate: planked wooden chest with rope handles and iron corners, belt spilling from the open top.
static func mag_crate_feed(d: Draw) -> void:
	var pts := [[-2, 2], [-1, -9], [-2, -20], [-7, -31], [-15, -40], [-26, -46], [-34, -56], [-34, -68], [-36, -80]]
	for i in pts.size():
		var p: Array = pts[i]
		if i == 0: _feeding(d)
		M.shot(d, -30, p[0], p[1], 58, 4.8, "r")
		d.z("steel_dark").tube(-14, 4, 5.9, 4.9, p[0], p[1])
		if i == 3: d.still()
	d.at(0, 0, -76)
	d.z("wood")
	for k in 4:
		d.box2(-62, 62, -138 + k * 25, -114.6 + k * 25, 36, 42, 1.2)
		d.box(-62, -56, -138 + k * 25, -114.6 + k * 25, -36, 36, 1.2).box(56, 62, -138 + k * 25, -114.6 + k * 25, -36, 36, 1.2)
	d.box(-60, 60, -142, -137, -40, 40, 1)
	d.z("hole").box(-56, 56, -46, -44, -36, 36, 0)
	d.z("metal")
	for x in [-60, 60]:
		for zz in [-40, 40]:
			d.box(x - 5, x + 5, -142, -38, zz - 5, zz + 5, 1)
	for s in [1.0, -1.0]:
		d.z("fabric").wire([Vector3(63 * s, -66, -16), Vector3(70 * s, -82, -12), Vector3(72 * s, -88, 0), Vector3(70 * s, -82, 12), Vector3(63 * s, -66, 16)], 2.6, 4)
	d.text("250", 0, -98, 42.2, -1, 16, "steel_dark")
	d.home()

# Pouch: soft canvas bag with a buttoned flap, short belt.
static func mag_pouch_belt(d: Draw) -> void:
	_feeding(d)
	for p in [[-2, 2], [-4, -9], [-11, -18], [-21, -24]]:
		M.shot(d, -26, p[0], p[1], 50, 4.4, "r")
		d.z("steel_dark").tube(-12, 2, 5.6, 4.5, p[0], p[1])
	d.still()
	d.z("fabric").at(0, 0, -30).loft([[0, -24, -90, 34, 14, 4], [0, -40, -90, 37, 19, 3.4], [0, -72, -90, 37, 21, 3], [0, -90, -90, 30, 16, 3]], 5, 4)
	d.solid([-34, -26, 3, 34, -26, 3, 34, -48, 14, 0, -62, 10, -34, -48, 14], -23, -18, 1.6)
	d.z("leather").strap([-24, -28, -24, -84], 7, 2, 1).z("brass").screw(0, -52, 23, -1, 4, "slot", 1.4)
	d.home()

# Tank chain: giant rounds between heavy roller-chain side plates.
static func mag_tank_chain(d: Draw) -> void:
	var pts := _hang(13, 19.0, 34, 4)
	for i in pts.size():
		var p: Array = pts[i]
		if i == 0: _feeding(d)
		M.shot(d, -42, p[0], p[1], 86, 7.4, "r", "steel_bright")
		d.at(0, p[0], p[1], -float(p[2]))
		d.z("metal")
		for x in [-22, 6]:
			d.solid(Draw.oblong(9.5, 0, 33, 14, 0), x, x + 4, 0.6, [], [], [], 1, "", "x")
		d.z("steel_bright").at(0, p[0], p[1]).cx(-26, 14, 2.6, 0, 9)
		d.home()
		if i == 2: d.still()

# Quiet link: matt rubber over-moulded links, each like a soft saddle, black tips.
static func mag_quiet_link(d: Draw) -> void:
	var pts := _hang(19, 12.4, 24, 20)
	for i in pts.size():
		var p: Array = pts[i]
		if i == 0: _feeding(d)
		M.shot(d, -30, p[0], p[1], 58, 4.4, "r", "steel_dark", "nickel")
		d.z("rubber").tube(-18, 6, 6.6, 4.5, p[0], p[1], 1.6)
		d.at(0, p[0], p[1], -float(p[2])).box(-12, 0, -2.4, 2.4, 4, 9, 1.2).home()
		if i == 3: d.still()

# Dual belts: a red and a blue belt side by side into a switch block with a lever.
static func mag_dual_belt_switcher(d: Draw) -> void:
	d.z("metal").box(-36, 36, -14, 12, -16, 2, 2)
	d.move("switch", "rotate", Vector3(0, 0, 1), 40, Vector3(0, 6, -16), M.RISE).z("steel_bright").cz(0, 6, -22, -15, 5).solid([-3, 6, 1, 3, 6, 1, 2.4, 26, 2, -2.4, 26, 2], -21, -18, 0.6).still()
	for k in 2:
		var hull: String = ["paint_red", "paint_blue"][k]
		for i in 10:
			var y: float = -18.0 - i * 11.6
			var zz: float = -10.0 - k * 26.0 - sin(i * 0.5 + k) * 3
			M.shot(d, -29, y, zz, 56, 4.6, "r", hull)
			d.z("steel_dark").tube(-14, 3, 5.8, 4.7, y, zz)
	d.z("metal").box(-36, 36, -20, -8, -46, -14, 2)
	d.text("A", -16, -2, 16, -1, 8, "paint_red").text("B", 16, -2, 16, -1, 8, "paint_blue")

# Brass link: thick polished link plates riveted in pairs, tail ring.
static func mag_reinforced_brass_link(d: Draw) -> void:
	var pts := _hang(18, 13.0, 26, 3)
	for i in pts.size():
		var p: Array = pts[i]
		if i == 0: _feeding(d)
		M.shot(d, -30, p[0], p[1], 58, 4.6, "r", "copper", "nickel")
		d.at(0, p[0], p[1], -float(p[2])).z("brass").box(-19, 8, -6.2, 6.2, -5.4, 5.4, 1.4)
		d.z("steel_bright").box(-14, -10, -6.8, 6.8, 4.5, 8.4, 0.4).box(-1, 3, -6.8, 6.8, 4.5, 8.4, 0.4)
		d.home()
		if i == 3: d.still()
	var e: Array = pts[-1]
	d.z("steel_bright").wire([Vector3(-5, e[0] - 6, e[1]), Vector3(-14, e[0] - 14, e[1]), Vector3(-5, e[0] - 23, e[1]), Vector3(4, e[0] - 14, e[1]), Vector3(-5, e[0] - 6, e[1])], 1.6, 4)

# ---------------------------------------------------------------- tubes

static func _follower(d: Draw, x: float, r: float, zone := "paint_orange") -> void:
	d.move("follower", "slide", Vector3(-1, 0, 0), 8, Vector3.ZERO, M.RISE).z(zone).cx(x, x + 9, r, 0, 0, 1.4).still()

static func _side_socket(d: Draw, x: float, r: float) -> void:
	d.slot("loader", x, 0, -r, -90)

# Stock tube: an S-shaped feed pipe runs back into the butt and ends in a knurled plug.
static func mag_buttstock_tube(d: Draw) -> void:
	d.z("metal").wire([Vector3(14, 0, 0), Vector3(-20, 0, 0), Vector3(-90, 4, 0), Vector3(-160, 6, 0), Vector3(-220, -4, 0), Vector3(-400, -14, 0)], 10.4, 5, 18)
	d.z("steel_dark").cx(6, 26, 12, 0, 0, 2)
	d.z("nickel").knurl("x", -14.6, 0, -418, -398, 13, 24, 0.8, 2)
	_follower(d, 24, 8)
	_side_socket(d, 12, 12)

# Reservoir: fat rear canister with a sight strip, joined to the feed by a slim rod-driven pipe.
static func mag_buttstock_reservoir(d: Draw) -> void:
	d.z("metal").cx(-8, 34, 12.4, 0, 0, 2)
	d.wire([Vector3(0, 0, 0), Vector3(-60, 2, 0), Vector3(-140, 2, 0), Vector3(-230, -10, 0)], 6.4, 5, 14)
	d.z("nickel").cx(-430, -226, 15, -10, 0, 5)
	d.z("steel_dark").tube(-250, -240, 16.4, 14, -10).tube(-420, -410, 16.4, 14, -10)
	d.z("hole").box2(-400, -262, -13, -7, 14.2, 15.3, 0.2)
	for i in 5:
		d.z("paint_red").box2(-398 + i * 27, -376 + i * 27, -12.2, -7.8, 14.6, 15.8, 0.3)
	d.z("steel_bright").wire([Vector3(-6, -9, 0), Vector3(-80, -8, 0), Vector3(-150, -9, 0), Vector3(-232, -20, 0)], 1.6, 4)
	_follower(d, 32, 9)
	_side_socket(d, 14, 12.4)

# Side saddle: a short stub plus a four-shell side rack on a riveted plate.
static func mag_side_saddle_tube(d: Draw) -> void:
	d.z("metal").cx(0, 110, 12, 0, 0, 2)
	d.z("polymer").box(8, 96, -10, 30, -17, -11, 1.4)
	for i in 4:
		var x := 18.0 + i * 22
		d.at(x, -28, -27, 0, 0, 90)
		M.shot(d, 0, 0, 0, 62, 9.2, "s", "paint_red")
		d.home()
		d.z("rubber").box(x - 11, x + 11, -8, 6, -37, -16, 3)
	d.z("steel_dark").screw(12, 26, 17, -1, 2.4).screw(92, 26, 17, -1, 2.4)
	_follower(d, 108, 8)
	_side_socket(d, 110, 12)

# Speed gate: the tube's underside is one long open gate with a spring flap.
static func mag_speed_load_gate_tube(d: Draw) -> void:
	d.z("metal").shell(d.circ(0, 0, 12.6, 28), 0, 236, 1.8, [d.win(70, 270, 104, 17, 6)])
	d.z("steel_bright").solid([18, -8, 2, 118, -14, 2, 118, -16.4, 1, 14, -11, 1], -7, 7, 0.6)
	d.z("steel_dark").cx(0, 236, 3, 0).cz(14, -8, -11, 11, 3)
	for i in 2:
		M.shot(d, 32 + i * 48, 0, 0, 44, 9.4, "s", "paint_green")
	d.z("paint_yellow").tube(126, 132, 13.4, 12.4).tube(8, 14, 13.4, 12.4)
	d.z("steel_dark").cx(232, 246, 13.6, 0, 0, 3)
	_follower(d, 240, 7)
	_side_socket(d, 170, 12.6)

# Pump tube: polished slide rails either side and a bronze guide bushing.
static func mag_pump_rack_tube(d: Draw) -> void:
	d.z("nickel").cx(0, 262, 11.6, 0, 0, 1.6)
	d.z("steel_bright").box2(4, 210, -2, 2.6, 12, 15, 0.6)
	for x in [40, 150]:
		d.z("copper").tube(x, x + 16, 15, 11.6)
	d.z("steel_dark").knurl("x", 0, 0, 258, 278, 13.6, 16, 1.2, 2)
	d.move("follower", "slide", Vector3(-1, 0, 0), 60, Vector3.ZERO, M.RISE).z("steel_dark").tube(196, 208, 17.4, 11.8).still()
	_side_socket(d, 100, 14)

# Hunter's limit tube: short, fluted, with a big brass limiter plug engraved 3.
static func mag_hunter_limit_tube(d: Draw) -> void:
	d.z("metal").solid(_flutes(12.4, 8, 1.6), 0, 128, 1.0, [], [], [], 1, "", "x")
	d.z("brass").cx(126, 150, 13.4, 0, 0, 4).box(148, 154, -8, 8, -1.6, 1.6, 0.6)
	d.at(138, 0, 0).text("3", 0, -5, 13.2, 1, 10, "steel_dark").text("3", 0, -5, 13.2, -1, 10, "steel_dark").home()
	d.z("brass").tube(4, 9, 13, 12)
	_follower(d, 150, 6)
	_side_socket(d, 60, 12)

static func _flutes(r: float, n: int, deep: float) -> Array:
	var a := []
	for i in n * 6:
		var t := i * TAU / (n * 6)
		var rr := r - deep * maxf(0.0, cos(t * n)) 
		a.append_array([cos(t) * rr, sin(t) * rr, 0])
	return a

# Lever loop tube: long slim blued tube, two barrel bands and an inner rod with a finger tab.
static func mag_lever_loop_tube(d: Draw) -> void:
	d.z("metal").tube(0, 400, 10, 7.6)
	for x in [170, 352]:
		d.z("brass").sec([-6, 17, 5, 6, 17, 5, 11.5, 0, 8, 6, -11.5, 6, -6, -11.5, 6, -11.5, 0, 8], x, x + 14, 1)
		d.z("steel_bright").screw2(x + 7, 12, 8, 1.8, "slot")
	d.z("hole").box2(356, 396, -2, 2, 9.4, 10.2, 0.2)
	d.z("brass").cx(388, 408, 7.2, 0, 0, 2).box(388, 394, -2.4, 2.4, 7, 13, 0.6)
	_follower(d, 402, 5, "steel_bright")
	_side_socket(d, 80, 10)

# Extension sleeve: a clamped collar and a knobby outer section clearly added on the end.
static func mag_tube_extension_sleeve(d: Draw) -> void:
	d.z("metal").cx(0, 176, 11.8, 0, 0, 1.6)
	d.z("alu").cx(172, 300, 14, 0, 0, 2.4)
	for i in 5:
		d.z("steel_dark").tube(206 + i * 18, 212 + i * 18, 14.8, 13)
	d.z("steel_dark").sec([-8, 18, 3, 8, 18, 3, 17, 4, 8, 14, -14, 8, -14, -14, 8, -17, 4, 8], 160, 184, 1.6)
	d.z("steel_bright").screw2(172, 13, 10, 2.6, "hex", 1.6)
	d.z("paint_orange").cx(298, 306, 11, 0, 0, 2)
	_follower(d, 304, 7, "steel_dark")
	_side_socket(d, 80, 12)

# Twin ports: oval loading ports cut at both ends, green ringed, linked by a slim guide rib.
static func mag_twin_port_tube(d: Draw) -> void:
	d.z("metal").shell(d.circ(0, 0, 12.4, 28), 0, 216, 1.8, [d.win(40, 0, 50, 14), d.win(176, 0, 50, 14), d.win(40, 180, 50, 14), d.win(176, 180, 50, 14)])
	M.shot(d, 16, 0, 0, 50, 9.2, "s", "paint_blue")
	M.shot(d, 150, 0, 0, 50, 9.2, "s", "paint_blue")
	d.z("paint_green").tube(6, 10, 13.2, 12).tube(70, 74, 13.2, 12).tube(142, 146, 13.2, 12).tube(206, 210, 13.2, 12)
	d.z("steel_dark").box(74, 142, -15, -11, -3, 3, 1).cx(214, 226, 13.4, 0, 0, 3)
	_follower(d, 222, 7)
	_side_socket(d, 108, 12)

# ---------------------------------------------------------------- built-in magazines

## Slim box that fills a rifle's belly: walls up to `top`, a small belly below the stock line.
static func _belly(d: Draw, zone: String, top: float, hz: float, open := true) -> void:
	d.z(zone).plan([-18, -hz, 3, 19, -hz, 4, 19, hz, 4, -18, hz, 3], -2, top - 6, 0.6)
	if open:
		d.z("hole").box(-15, 16, top - 6.4, top - 5.4, -hz + 2, hz - 2, 0)
	d.move("rounds", "slide", Vector3(0, 1, 0), 5, Vector3.ZERO, M.RISE)
	M.shot(d, -15.6, top - 4, 0, 32, 5.2, "r")
	d.still()

# Fixed box: a plain milled trough ending in a flat floor plate with a guard tongue.
static func mag_fixed_box_mag(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-30, 0, 2, 27, 0, 2, 27, -6, 5, 18, -13, 6, -20, -13, 6, -30, -6, 4], -12, 12, 2)
	d.z("steel_bright").screw2(-24, -3, 0, 0.1).at(0, 0, 0).cy(-25, 0, -8, -3, 3.4, 0.6).cy(22, 0, -10, -5, 3.4, 0.6).home()
	d.z("brass").solid([-12, -4, 1, 14, -4, 1, 11, -9, 2, -10, -9, 2], -12.6, 12.6, 0.4)

# Staggered box: shoulders swell out for the second column, long flutes and a bolt-stop tab.
static func mag_staggered_fixed_box(d: Draw) -> void:
	_belly(d, "metal", 20, 13)
	d.z("metal").loft([[0, 2, -90, 20, 13, 6], [0, -8, -90, 21, 17, 5], [2, -26, -90, 22, 17, 5], [4, -36, -90, 19, 13, 4]], 2.4, 4)
	d.z("steel_dark")
	for x in [-10, 0, 10, 18]:
		d.side2(Draw.oblong(x, -17, 18, 3, 90), 16.4, 17.8, 0.5)
	d.z("steel_bright").solid([-28, -2, 1, -20, 0, 1, -20, -12, 1, -26, -16, 2], -4, 4, 0.8)

# Hinged floor plate: half-open brass-edged door with its hinge and catch, spring leaf showing.
static func mag_hinged_floor_plate_mag(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-22, 1, 1, 24, 1, 1, 24, -8, 2, -22, -8, 2], -12, 12, 1)
	d.z("steel_dark").cz(24, -9, -12, 12, 3.4)
	d.move("floor", "rotate", Vector3(0, 0, 1), -22, Vector3(24, -9, 0), M.RISE)
	d.at(24, -10, 0, 0, 0, 12).z("nickel").solid([-50, -4.6, 3, 0, -4.6, 2, 2, 0, 1, -50, 0, 1], -12.6, 12.6, 1.2)
	d.z("brass").side2([-46, -0.8, 0, -2, -0.8, 0, -2, -1.8, 0, -46, -1.8, 0], 12.4, 13, 0)
	d.home().z("steel_bright").wire([Vector3(18, -10, 0), Vector3(-14, -6, 0), Vector3(14, -1, 0), Vector3(-10, 4, 0)], 1.6, 4).still()
	d.z("steel_dark").box(-26, -20, -14, -4, -4, 4, 1)

# Internal rotary: round-bellied housing with side windows onto a spool of six.
static func mag_internal_rotary(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").sec([-13, 2, 2, 13, 2, 2, 18, -12, 10, 12, -29, 12, -12, -29, 12, -18, -12, 10], -22, -14, 1).sec([-13, 2, 2, 13, 2, 2, 18, -12, 10, 12, -29, 12, -12, -29, 12, -18, -12, 10], 18, 27, 1)
	d.z("metal").box(-15, 19, -31, -27, -7, 7, 1)
	d.move("spool", "rotate", Vector3(1, 0, 0), 60, Vector3(0, -13, 0), M.RISE).z("steel_bright").cx(-15, 19, 6, -13)
	for i in 6:
		var a := i * TAU / 6
		M.shot(d, -13, -13 + sin(a) * 10.5, cos(a) * 10.5, 31, 4.4, "r")
	d.still()

# Gate-loaded cylinder: unfluted seven-shot drum, side gate swung open and an ejector rod.
static func mag_gate_loaded_rotary(d: Draw) -> void:
	d.move("cylinder", "rotate", Vector3(1, 0, 0), 360.0 / 7.0, Vector3.ZERO, M.RISE)
	d.z("nickel").cx(-19, 19, 19, 0, 0, 1.6)
	for i in 7:
		var a := PI / 2 + i * TAU / 7
		d.z("hole").cx(18, 19.3, 4.0, sin(a) * 12.4, cos(a) * 12.4, 0)
		d.z("brass").cx(-20.4, -18, 5.0, sin(a) * 12.4, cos(a) * 12.4, 0.4)
		d.z("steel_dark").at(0, 0, 0, rad_to_deg(-a) + 25.7).box(-15, -9, -1.6, 1.6, 18.4, 19.3, 0.2).home()
	d.still()
	d.z("steel_bright").at(-21, -2, 17, 0, -35).solid([-10, -8, 6, 2, -8, 4, 2, 8, 4, -10, 8, 6], -1.5, 1.5, 0.6).home()
	d.z("steel_dark").cx(19, 60, 2.6, -14, 10, 0.6).cx(58, 66, 4, -14, 10, 1)

# Revolving cylinder: six flutes, stop notches, brass showing at the back.
static func mag_revolving_cylinder(d: Draw) -> void:
	_cyl(d, "metal", 6, 19, 5.0, 6.4, true)
	d.slot("loader", 0, 0, -19, -90)

static func _cyl(d: Draw, zone: String, n: int, r: float, hole: float, flute: float, star: bool) -> void:
	d.move("cylinder", "rotate", Vector3(1, 0, 0), 360.0 / n, Vector3.ZERO, M.RISE)
	var pr := []
	var steps := n * 8
	for i in steps:
		var a := PI / 2 + i * TAU / steps
		var off := fposmod(float(i) / 8.0 + 0.5, 1.0)
		var cut := 0.0
		if off < 0.27 or off > 0.73:
			var u: float = (off if off < 0.5 else 1.0 - off) / 0.27
			cut = flute * 0.42 * (1.0 - u * u)
		pr.append_array([cos(a) * -(r - cut), sin(a) * (r - cut), 0])
	d.z(zone).solid(pr, -8, 19, 1.0, [], [], [], 1, "", "x").cx(-19, -7, r, 0, 0, 1)
	for i in n:
		var a := PI / 2 + i * TAU / n
		d.z("hole").cx(18.2, 19.3, hole, sin(a) * 12, cos(a) * 12, 0)
		d.z("brass").cx(-20.6, -18, hole + 1.0, sin(a) * 12, cos(a) * 12, 0.4)
		d.z("copper").cx(-20.9, -20, 1.8, sin(a) * 12, cos(a) * 12, 0.2)
		d.z("hole").at(0, 0, 0, i * 360.0 / n + 14).box(-16, -10, r - 0.7, r + 0.15, -2, 2, 0).home()
	if star:
		d.z("steel_bright").solid(Draw.gon(0, 0, 7, n, 30, 1), -21, -18, 0.3, [], [], [], 1, "", "x")
	d.z("steel_dark").cx(19, 27, 4.4, 0, 0, 0.8)
	d.still()

# Magnum cylinder: five fat chambers, no flutes, deep scalloped front rim and gold band.
static func mag_magnum_cylinder(d: Draw) -> void:
	d.move("cylinder", "rotate", Vector3(1, 0, 0), 72, Vector3.ZERO, M.RISE)
	d.z("nickel").turn([-19, 0, -19, 19, -18, 20, 13, 20, 19, 17, 19, 0], 0, 0, 40)
	d.z("brass").tube(-14, -11, 20.5, 19)
	for i in 5:
		var a := PI / 2 + i * TAU / 5
		d.z("hole").cx(18, 19.4, 5.6, sin(a) * 11.6, cos(a) * 11.6, 0)
		d.z("brass").cx(-21, -18, 6.6, sin(a) * 11.6, cos(a) * 11.6, 0.5)
		d.z("steel_dark").at(0, 0, 0, i * 72.0 + 36).side2(Draw.oblong(3, 0, 18, 5), 19.2, 20.4, 0.2).home()
	d.z("steel_dark").cx(19, 28, 5, 0, 0, 1).still()
	d.slot("loader", 0, 0, -20, -90)

# Magpie cylinder: five chambers as long as a shell, flutes on the front half only, a white band where the step for pistol rounds is.
static func mag_magpie_cylinder(d: Draw) -> void:
	d.move("cylinder", "rotate", Vector3(1, 0, 0), 72, Vector3.ZERO, M.RISE)
	d.z("steel_dark").turn([-30, 0, -30, 20.5, -29, 21.4, 28, 21.4, 30.6, 19, 30.6, 0], 0, 0, 40)
	d.z("nickel").tube(-6, -3, 21.9, 20)
	for i in 5:
		var a := PI / 2 + i * TAU / 5
		d.z("hole").cx(30, 31, 6.4, sin(a) * 12.4, cos(a) * 12.4, 0)
		d.z("brass").cx(-32, -29, 7.2, sin(a) * 12.4, cos(a) * 12.4, 0.5)
		d.z("copper").cx(-32.3, -31.8, 2.0, sin(a) * 12.4, cos(a) * 12.4, 0.2)
		d.z("steel_bright").at(0, 0, 0, i * 72.0 + 36).side2(Draw.oblong(13, 0, 28, 6), 20.6, 21.9, 0.2).home()
		d.z("hole").at(0, 0, 0, i * 72.0 + 14).box(-27, -20, 20.8, 21.7, -2, 2, 0).home()
	d.z("steel_dark").cx(30, 34, 5, 0, 0, 1).still()
	d.slot("loader", 0, 0, -31, -90)

# Cut-off box: a deep box with a big side lever, green feed mark and red single mark.
static func mag_feed_cut_off_box(d: Draw) -> void:
	_belly(d, "metal", 20, 12)
	d.z("metal").solid([-20, 1, 1, 21, 1, 1, 24, -28, 6, 14, -34, 6, -14, -24, 6], -13, 13, 2)
	d.z("steel_dark").cz(-6, -9, 12, 16, 6, 0.8)
	d.move("cut_off", "rotate", Vector3(0, 0, 1), -50, Vector3(-6, -9, 14), M.RISE).z("steel_bright").solid([-10, -13, 3, -2, -13, 3, 14, -20, 3, 18, -16, 3, 0, -5, 3, -10, -5, 3], 15.6, 19, 0.8).still()
	d.z("paint_green").side2(d.circ(16, -8, 2), 12.8, 13.5, 0.1)
	d.z("paint_red").side2(d.circ(10, -26, 2), 12.8, 13.5, 0.1)

# Tilt block: a slab-sided falling block between two cheeks, with four loose chambers bored in it.
static func mag_tilt_block_mag(d: Draw) -> void:
	_belly(d, "metal", 20, 9, false)
	d.z("metal").solid([-22, 2, 2, 24, 2, 2, 20, -30, 8, -10, -30, 8], 8, 13, 1.4).solid([-22, 2, 2, 24, 2, 2, 20, -30, 8, -10, -30, 8], -13, -8, 1.4)
	d.move("block", "rotate", Vector3(0, 0, 1), -14, Vector3(-14, -4, 0), M.RISE).z("nickel").solid([-18, 0, 2, 22, 0, 2, 17, -38, 5, -4, -38, 5], -7.6, 7.6, 1.2)
	for i in 4:
		d.z("hole").cx(20.6 - i * 1.2, 22.4 - i * 1.2, 3.4, -6 - i * 8.4)
	d.still()
	d.z("brass").screw2(-14, -4, 13, 4, "slot", 1.2)

# ---------------------------------------------------------------- clips and chargers

# Stripper clip in its guide: a slotted throat with a full clip standing on the front of the box.
static func mag_stripper_clip(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-20, 1, 1, 22, 1, 1, 22, -8, 4, -20, -8, 4], -12, 12, 1.6)
	d.at(0, -14, 0)
	d.z("steel_bright").box(-22, -18, -34, 8, -7, 7, 0.8).box(-22, -14, -34, 8, 5.6, 7, 0.3).box(-22, -14, -34, 8, -7, -5.6, 0.3)
	for i in 4:
		M.shot(d, -18, -28 + i * 9, 0, 42, 4.6, "r")
	d.home()
	d.slot("loader", 0, -14, -12, -90)

# En-bloc: a curved sheet clip cradling eight rounds in two rows.
static func mag_en_bloc_clip(d: Draw) -> void:
	_belly(d, "metal", 20, 12)
	d.z("steel_dark").solid([-19, 1, 1, 20, 1, 1, 20, -5, 3, -19, -5, 3], -13, 13, 1)
	for i in 4:
		M.shot(d, -17, -9 - i * 8, 4.8 if i % 2 == 0 else 4.2, 40, 4.4, "r")
		M.shot(d, -17, -13 - i * 8, -4.6, 40, 4.4, "r")
	d.z("nickel").box2(-19, -3, -44, -3, 9.2, 10.4, 0.4).box(-20.4, -18.6, -44, -3, -10, 10, 0.4).box(-19, -3, -46, -44, -10, 10, 0.6)
	d.z("hole").box2(-15, -8, -30, -16, 10, 10.6, 0)

# Chime clip: the en-bloc idea in gold with a small bell and striker.
static func mag_chime_clip(d: Draw) -> void:
	_belly(d, "metal", 20, 12)
	d.z("brass").solid([-19, 1, 1, 14, 1, 1, 8, -36, 8, -10, -40, 8, -19, -36, 4], -11, -9, 0.4, [d.circ(-5, -18, 6)]).solid([-19, 1, 1, 14, 1, 1, 8, -36, 8, -10, -40, 8, -19, -36, 4], 9, 11, 0.4, [d.circ(-5, -18, 6)])
	d.box(-20.4, -18, -38, 1, -11, 11, 0.6)
	for i in 4:
		M.shot(d, -17, -5 - i * 8.6, 0, 40, 5.4, "r")
	d.z("brass").turn_y([-58, 0, -58, 9, -56, 10, -50, 7, -44, 5.6, -41, 3, -41, 0], 2, 0, 24)
	d.move("striker", "rotate", Vector3(0, 0, 1), 24, Vector3(2, -44, 0), M.RISE).z("steel_bright").rod(Vector3(2, -46, 0), Vector3(2, -61, 0), 1).ball(2, -62, 0, 2.6).still()

# Charger strip: a long bent brass strip with six rounds standing in it like a comb.
static func mag_charger_strip(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-20, 1, 1, 21, 1, 1, 16, -9, 5, -16, -9, 5], -12, 12, 1.6)
	for i in 6:
		d.at(-24 + i * 10.4, -15, 0, 0, 0, -90)
		M.shot(d, 0, 0, 0, 40, 4.4, "r")
		d.home()
	d.z("brass").solid([-32, -11, 1, 34, -11, 1, 38, -5, 1, 34, -17, 1, -32, -17, 1], -6, -4.6, 0.3).solid([-32, -11, 1, 34, -11, 1, 38, -5, 1, 34, -17, 1, -32, -17, 1], 4.6, 6, 0.3).box(-32, 34, -12.4, -11, -6, 6, 0.3)

# Bandoleer: leather sling of six clip pockets hanging from the box.
static func mag_bandoleer_clips(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-20, 1, 1, 21, 1, 1, 16, -9, 5, -16, -9, 5], -12, 12, 1.6)
	d.z("leather").strap([-34, 2, -36, -20, -22, -42, 4, -52, 32, -46, 50, -28, 54, -4], 20, 3, 5)
	for i in 6:
		var a := deg_to_rad(200 + i * 27.0)
		d.at(8 + cos(a) * 42, -10 + sin(a) * 38, 0, 0, 0, rad_to_deg(a) + 90)
		d.z("leather").box(-8, 8, -16, -1, -9, 9, 2).z("brass").screw2(0, -12, 9, 1.8, "plain")
		for k in 3:
			d.z("brass").cy(-5 + k * 5, 0, -2, 5, 2.1, 0.8)
		d.home()

# Paper packet: folded kraft wrap tied with string, rounds peeking from a torn corner.
static func mag_paper_packet(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-20, 1, 1, 21, 1, 1, 21, -4, 2, -20, -4, 2], -12, 12, 1)
	for i in 3:
		M.shot(d, -12, -13 - i * 8.6, -3 + (i % 2) * 6, 36, 4.2, "r")
	d.z("ivory").solid([-20, -4, 1, 15, -4, 1, 9, -14, 0, 17, -22, 0, 10, -30, 0, 15, -38, 2, -20, -38, 2], -12, 12, 1)
	d.solid([-20, -10, 0, -12, -21, 0, -20, -32, 0], -12.6, 12.6, 0.2)
	d.z("paint_red").box(-4, -1.4, -38.8, -3.4, -12.6, 12.6, 0.4).box(-20.8, 12, -22, -20, -12.8, 12.8, 0.4)
	d.wire([Vector3(-2.6, -21, 13), Vector3(4, -26, 15), Vector3(6, -19, 15), Vector3(-2.6, -21, 13), Vector3(-10, -26, 15), Vector3(-11, -19, 15), Vector3(-2.6, -21, 13)], 0.8, 4)

# Twin rail guide: two polished rails and a V-throat, chargers can slide in from either side.
static func mag_twin_rail_guide(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("alu").solid([-22, 1, 1, 23, 1, 1, 23, -8, 3, 8, -14, 4, -8, -14, 4, -22, -8, 3], -13, 13, 1.4)
	d.move("charger", "slide", Vector3(0, 0, 1), 7, Vector3.ZERO, M.RISE).z("brass").box(-16, 18, -22, -20, -26, 26, 0.4)
	for i in 5:
		M.shot(d, -14, -26.6, -20 + i * 10, 32, 4.2, "r")
	d.still()
	for x in [-20, 19]:
		d.z("steel_bright").rod(Vector3(x, -20, -32), Vector3(x, -20, 32), 2.6).z("metal").box(x - 4, x + 4, -24, -10, -6, 6, 1)

# Hopper: wide funnel bin on the left side with loose rounds heaped in it.
static func mag_hopper_charger(d: Draw) -> void:
	_belly(d, "metal", 20, 11)
	d.z("metal").solid([-20, 1, 1, 21, 1, 1, 21, -18, 5, -20, -18, 5], -12, 12, 1.6)
	d.z("paint_yellow").at(0, 0, -34)
	d.solid([-34, 14, 2, 36, 14, 2, 22, -18, 4, -20, -18, 4], -20, -17.6, 0.6).solid([-34, 14, 2, 36, 14, 2, 22, -18, 4, -20, -18, 4], 17.6, 20, 0.6)
	d.solid([-34, 14, 0, -31, 14, 0, -18, -18, 0, -21, -18, 0], -19, 19, 0.4).solid([33, 14, 0, 36, 14, 0, 23, -18, 0, 20, -18, 0], -19, 19, 0.4).box(-20, 22, -18, -14, -19, 19, 0.6)
	for i in 10:
		d.at(-14 + (i * 13) % 30, 2 + (i % 3) * 3.4, -45 + (i * 7) % 23, 0, i * 47.0, 0)
		M.shot(d, -10, 0, 0, 24, 3.8, "p")
	d.home().z("steel_dark").box(-14, 16, -16, -8, -18, -10, 1)

# ---------------------------------------------------------------- feeds for a second fire unit

# Underslung shell tube: stubby, with a loading port and big end cap.
static func mag_underslung_shell_feed(d: Draw) -> void:
	d.z("metal").shell(d.circ(0, 0, 13.4, 28), 0, 160, 1.8, [d.win(36, 270, 52, 17, 6), d.win(112, 0, 50, 5), d.win(112, 180, 50, 5)])
	M.shot(d, 12, 0, 0, 52, 9.6, "s", "paint_orange")
	M.shot(d, 70, 0, 0, 52, 9.6, "s", "paint_orange")
	d.z("steel_dark").knurl("x", 0, 0, 156, 178, 15, 14, 1.4, 3)
	d.z("polymer").sec([-15, 6, 4, -11, 16, 3, 11, 16, 3, 15, 6, 4], 60, 88, 1.4)
	_follower(d, 176, 7)

# Over-under duo: two tubes stacked in figure-eight bands with a selector ball.
static func mag_over_under_duo(d: Draw) -> void:
	for k in 2:
		d.z("metal").tube(0, 190, 10.6, 8.2, -k * 22.0)
		d.z("paint_red" if k == 0 else "paint_blue").cx(184, 198, 9.6, -k * 22.0, 0, 2)
	d.z("steel_dark")
	for x in [10, 96, 168]:
		d.sec([-7, 11.6, 5, 7, 11.6, 5, 12.4, 0, 6, 9, -11, 3, 12.4, -22, 6, 7, -33.6, 5, -7, -33.6, 5, -12.4, -22, 6, -9, -11, 3, -12.4, 0, 6], x, x + 10, 1)
	d.move("selector", "slide", Vector3(0, -1, 0), 14, Vector3.ZERO, M.RISE).z("nickel").rod(Vector3(15, -4, 11), Vector3(15, -4, 18), 2).ball(15, -4, 20, 4).still()

# Break-action pair: two side-by-side chambers in a drop block with extractor and hinge.
static func mag_break_action_pair(d: Draw) -> void:
	d.z("metal").solid([-20, 13, 3, 40, 13, 3, 40, -13, 5, 24, -20, 6, -8, -20, 6, -20, -13, 3], -24, 24, 2.4)
	d.move("extractor", "slide", Vector3(-1, 0, 0), 8, Vector3.ZERO, M.RISE)
	for s in [1.0, -1.0]:
		d.z("brass").cx(-23, -19, 9.4, 1, 11.4 * s, 0.8).z("copper").cx(-23.6, -22, 2.6, 1, 11.4 * s, 0.3)
	d.z("steel_bright").box(-23.4, -19, -3, 5, -2.6, 2.6, 0.4).still()
	for s in [1.0, -1.0]:
		d.z("metal").tube(38, 74, 11.2, 8.8, 1, 11.4 * s)
	d.z("steel_bright").cz(34, -15, -25.4, 25.4, 4.4, 0.8)
	M.ribs(d, "steel_dark", Draw.grooves(-12, 16, 6, -8, 4, 1.6, 4), 23.6, 24.8, true)

# Barrel cluster: four tubes bundled in clover-leaf end plates, straps and lit fuses of colour.
static func mag_multi_barrel_cluster(d: Draw) -> void:
	d.move("cluster", "rotate", Vector3(1, 0, 0), 90, Vector3.ZERO, M.RISE)
	for i in 4:
		var a := PI / 4 + i * PI / 2
		d.z("metal").tube(-10, 132, 8.4, 6.2, sin(a) * 12, cos(a) * 12)
		d.z(["paint_red", "paint_blue", "paint_green", "paint_yellow"][i]).cx(-14, -8, 7.4, sin(a) * 12, cos(a) * 12, 1.4)
	d.z("steel_dark")
	for x in [0, 62, 118]:
		var pr := []
		for i in 48:
			var a := i * TAU / 48
			var r := 17.0 + 4.6 * absf(sin(a * 2.0))
			pr.append_array([cos(a) * r, sin(a) * r, 0])
		d.sec(pr, x, x + 7, 1)
	d.z("nickel").cx(-14, 130, 4, 0, 0, 1).still()

# Sidecar pod: streamlined pod on the left with an intake grille, quick latch and three tips.
static func mag_sidecar_pod(d: Draw) -> void:
	d.z("metal").box(-14, 22, -14, 6, -16, 6, 2)
	d.move("latch", "rotate", Vector3(0, 0, 1), 30, Vector3(-10, -4, 0), M.RISE).z("paint_orange").solid([-22, 2, 3, -8, 2, 2, -8, -6, 2, -20, -8, 3], -20, -12, 1.2).still()
	d.at(0, 0, -34).z("polymer").loft([[-44, -8, 0, 10, 9, 2.4], [-28, -8, 0, 20, 17, 2.8], [30, -8, 0, 21, 18, 3], [58, -8, 0, 18, 16, 2.6]], 4, 5)
	for i in 3:
		var a := PI / 2 + i * TAU / 3
		d.z("steel_dark").cx(58, 64, 7, -8 + sin(a) * 8, cos(a) * 8, 1).z("copper").turn([62, 5, 68, 4, 74, 0.4], -8 + sin(a) * 8, cos(a) * 8, 14)
	for i in 5:
		d.z("steel_dark").side2(Draw.oblong(-16 + i * 9, -8, 18, 3.2, 70), 17.0, 18.6, 0.3)
	d.home()

# Linked feed: a bent flexible chute of ribbed segments carrying rounds from the main magazine.
static func mag_linked_secondary_feed(d: Draw) -> void:
	d.z("metal").box(-18, 22, -8, 10, -14, 14, 2)
	for i in 11:
		var a := deg_to_rad(i * 13.0)
		var x := -2.0 - (1.0 - cos(a)) * 54.0
		var y := -10.0 - sin(a) * 50.0 if i < 8 else -10.0 - sin(a) * 50.0
		d.at(x, y, 0, 0, 0, -float(i) * 13.0)
		d.z("steel_dark" if i % 2 == 0 else "nickel").plan([-19, -13, 3, 19, -13, 3, 19, 13, 3, -19, 13, 3], -4.6, 4.6, 1.0)
		d.home()
	d.move("rounds", "slide", Vector3(0, 1, 0), 4, Vector3.ZERO, M.RISE)
	for s in [1.0, -1.0]:
		M.shot(d, -15, 13, 5.4 * s, 34, 4.8, "r")
	d.still()

# Reserve chamber: a single glass-fronted capsule with "break glass" red cap and one gold round.
static func mag_reserve_chamber_unit(d: Draw) -> void:
	d.z("metal").sec([-13, 13, 4, 13, 13, 4, 13, -13, 6, -13, -13, 6], -26, -8, 2).sec([-13, 13, 4, 13, 13, 4, 13, -13, 6, -13, -13, 6], 42, 54, 2)
	d.z("glass").tube(-9, 43, 11, 9.6)
	M.shot(d, -10, 0, 0, 52, 6.4, "r", "copper")
	d.z("steel_bright")
	for a in [45, 135, 225, 315]:
		d.rod(Vector3(-10, sin(deg_to_rad(a)) * 14, cos(deg_to_rad(a)) * 14), Vector3(44, sin(deg_to_rad(a)) * 14, cos(deg_to_rad(a)) * 14), 1.4)
	d.move("cap", "slide", Vector3(-1, 0, 0), 6, Vector3.ZERO, M.RISE).z("paint_red").turn([-36, 0, -36, 8, -33, 11, -27, 11, -26, 9, -26, 0], 0, 0, 24).still()
	d.text("1", 48, -5, 13.1, 1, 9).text("1", 48, -5, 13.1, -1, 9)

# Toggle feed: a Y-shaped junction with two throats and a big rocker.
static func mag_unit_toggle_feed(d: Draw) -> void:
	d.z("metal").solid([-22, 12, 3, 22, 12, 3, 22, -4, 3, 40, -34, 4, 22, -44, 4, 4, -18, 6, -4, -18, 6, -22, -44, 4, -40, -34, 4, -22, -4, 3], -14, 14, 2.4, [], [[Draw.oblong(0, 0, 30, 14), 1.4, ""]])
	d.z("paint_green").side2(Draw.oblong(24, -30, 14, 4, -58), 13.6, 14.8, 0.3)
	d.z("paint_orange").side2(Draw.oblong(-24, -30, 14, 4, 58), 13.6, 14.8, 0.3)
	d.move("rocker", "rotate", Vector3(0, 0, 1), 24, Vector3(0, 0, 14), M.RISE).z("steel_bright").solid([-14, 6, 3, 0, 2, 1, 14, 6, 3, 14, -3, 3, 0, -6, 2, -14, -3, 3], 13, 18, 1.2).z("steel_dark").cz(0, 0, 17, 19.4, 3).still()

# Cassette: flat tray with four coloured specialty rounds in clear bays and a pull ring.
static func mag_cassette_fire_unit_feed(d: Draw) -> void:
	d.z("metal").box(-24, 32, -10, 10, -15, 15, 2)
	d.z("polymer").solid([-34, -8, 3, 42, -8, 3, 42, -62, 5, -34, -62, 5], -13, 13, 2, [], [[Draw.rect(-29, 37, -57, -13, 3), 4, "hole"]], [[Draw.rect(-29, 37, -57, -13, 3), 4, "hole"]])
	for i in 4:
		var c: String = ["paint_red", "paint_yellow", "paint_green", "paint_blue"][i]
		for s in [1.0, -1.0]:
			M.shot(d, -26, -18.6 - i * 11, 8.6 * s, 58, 4.6, "s", c)
	d.move("rounds", "slide", Vector3(0, 1, 0), 4, Vector3.ZERO, M.RISE)
	M.shot(d, -20, 14, 0, 44, 5.4, "s", "paint_red")
	d.still()
	d.z("steel_bright").wire([Vector3(42, -46, 0), Vector3(50, -40, 0), Vector3(54, -48, 0), Vector3(50, -56, 0), Vector3(42, -50, 0)], 1.8, 4)

# Shell-feed throat: a flared brass mouth on a stepped sleeve that takes shells and rifle rounds.
static func mag_shell_feed_throat(d: Draw) -> void:
	d.z("metal").cx(0, 60, 13, 0, 0, 2)
	d.z("steel_dark").sec([-16, 12, 4, 16, 12, 4, 16, -14, 6, -16, -14, 6], 8, 40, 2)
	d.z("brass").turn([58, 0, 58, 13, 66, 14, 80, 19, 86, 20, 88, 18.6, 82, 12, 70, 9, 70, 0], 0, 0, 32)
	d.z("paint_red").tube(43, 47, 13.6, 12.6).z("paint_blue").tube(50, 54, 13.6, 12.6)
	d.move("tongue", "rotate", Vector3(0, 0, 1), 18, Vector3(12, -14, 0), M.RISE).z("steel_bright").solid([10, -14, 1, 40, -18, 2, 40, -20, 1, 8, -17, 1], -6, 6, 0.5).still()
