extends RefCounted
## Drums, pans and spiral-feed magazines. See mag_common.gd.

const M := preload("res://scripts/models/mag_common.gd")

## Drum lying across the gun (axis along Z) at (x, y): profile is [z, r, ...].
static func _drum(d: Draw, zone: String, x: float, y: float, prof: Array, segs := 44) -> void:
	d.z(zone).at(x, y, 0).turn_z(prof, 0, 0, segs).home()

# Flat pan: a wide shallow dish lying level under the gun, radial ribs and a centre catch.
static func mag_pan_cassette(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -18, 6)
	d.z("metal").turn_y([-42, 0, -42, 40, -40, 58, -36, 63, -20, 63, -17, 60, -16, 24, -14, 20, -14, 0], 0, 0, 48)
	for i in 16:
		d.z("steel_dark").at(0, -41.5, 0, 0, i * 22.5).box(24, 54, -1.4, 0.4, -1.4, 1.4, 0.4).home()
	d.z("brass").turn_y([-46, 0, -46, 9, -44, 11, -41, 11, -41, 0], 0, 0, 24)
	for i in 24:
		d.z("brass").at(0, -28, 0, 0, i * 15.0).cx(62, 64, 2.6, 0, 0, 0.6).home()
	M.sockets(d, 15.5, 11, 30, [0, -44], [40, -28], false)

# Wind-up drum: butterfly key and clock-face wind marks on the front plate.
static func mag_quickwind_drum(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -24, 6)
	_drum(d, "metal", 0, -66, [-24, 0, -24, 44, -20, 48, 20, 48, 24, 44, 24, 0])
	for s in [1.0, -1.0]:
		d.at(0, -66, 0, 0, 0 if s > 0 else 180)
		d.z("ivory").cz(0, 0, 23.6, 25, 30, 0.4)
		for i in 12:
			d.z("steel_dark").solid(Draw.oblong(cos(i * TAU / 12) * 25, sin(i * TAU / 12) * 25, 6 if i % 3 == 0 else 3.6, 1.8, i * 30.0), 24.8, 25.5, 0)
		d.home()
	d.move("wind_key", "rotate", Vector3(0, 0, 1), 120, Vector3(0, -66, 0), M.RISE).at(0, -66, 0).z("brass").cz(0, 0, 24, 33, 5, 0.8).solid([-16, 0, 6, -8, 8, 6, 0, 3, 2, 8, 8, 6, 16, 0, 6, 8, -8, 6, 0, -3, 2, -8, -8, 6], 30, 34, 1.0, [d.circ(-9.6, 0, 3), d.circ(9.6, 0, 3)]).home().still()
	d.z("steel_dark").box(-14, 14, -118, -112, -14, 14, 2)
	M.sockets(d, 15.5, 11, 30, [0, -118], [34, -94], false)

# Light polymer drum: translucent-looking honeycomb shell on a slim sidearm neck, moulded seams.
static func mag_lightdrum(d: Draw) -> void:
	M.tower(d, 15.5, 9.4, 30, "polymer", "p", 4.8)
	M.straight(d, "polymer", 15.5, 10, -80, 6)
	_drum(d, "polymer", 0, -112, [-21, 0, -21, 36, -16, 42, -1, 43, 0, 44, 1, 43, 16, 42, 21, 36, 21, 0])
	for r in 3:
		for i in 6:
			var a := i * TAU / 6 + r * 0.3
			var rr := 11.0 + r * 10
			d.z("steel_dark").side2(Draw.gon(cos(a) * rr, -112 + sin(a) * rr, 4.4, 6, rad_to_deg(a)), 20.6, 21.6, 0.2)
	d.z("paint_orange").side2(d.circ(0, -112, 5), 20.8, 22.6, 0.6)
	M.sockets(d, 15.5, 10, 30, [0, -156], [30, -112], false)

# Siege drum: huge ribbed barrel with a carry handle and ammunition stencil.
static func mag_siege_drum(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.straight(d, "metal", 17.6, 16, -26, 7)
	_drum(d, "metal", 0, -92, [-46, 0, -46, 58, -42, 64, -34, 64, -32, 61, -12, 61, -10, 64, 10, 64, 12, 61, 32, 61, 34, 64, 42, 64, 46, 58, 46, 0], 52)
	for i in 12:
		d.z("steel_dark").screw2(cos(i * TAU / 12) * 50, -92 + sin(i * TAU / 12) * 50, 46, 2.8, "hex", 1.4)
	d.z("steel_dark").side2(d.circ(0, -92, 20), 45, 48.6, 1.2)
	d.text("150", 0, -99, 48.6, 1, 14).text("150", 0, -99, 48.6, -1, 14)
	d.z("steel_dark").strap([-26, -148, -30, -172, -14, -180, 14, -180, 30, -172, 26, -148], 16, 5, 4)
	d.z("rubber").box(-14, 14, -184, -176, -10, 10, 3)
	M.sockets(d, 17.6, 16, 62, [0, -156], [44, -128], false)

# Spinner: open-fronted rotor with paddles that turn, held in a hoop.
static func mag_spinner_rotary(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -24, 6)
	d.z("metal").at(0, -70, 0).solid(d.circ(0, 0, 50, 44), -16, 16, 1.6, [d.circ(0, 0, 44, 40)]).home()
	d.z("metal").cz(0, -70, -14, -10, 44.4, 0.6)
	for i in 5:
		d.z("steel_dark").solid(Draw.oblong(cos(i * TAU / 5) * 26, -70 + sin(i * TAU / 5) * 26, 24, 5, i * 72.0), -14.6, -13.6, 0.2)
	d.move("rotor", "rotate", Vector3(0, 0, 1), 60, Vector3(0, -70, 0), M.RISE).at(0, -70, 0)
	d.z("nickel").cz(0, 0, -9, 18, 9, 1.4)
	for i in 6:
		d.at(0, -70, 0, 0, 0, i * 60.0).z("nickel").box(8, 42, -1.6, 1.6, -9, 14, 0.8)
		for k in 3:
			d.z("brass").cz(18 + k * 9.6, 7.4 + k * 1.6, -9, 12, 4.2, 0.6)
	d.home().still()
	d.z("paint_red").cz(0, -70, 17, 20, 4, 0.8)
	M.sockets(d, 15.5, 11, 30, [0, -120], [0, -30], false)

# Tanker: armour plates bolted round an octagonal drum, hazard corner and welded lugs.
static func mag_tanker_drum(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.straight(d, "metal", 17.6, 16, -26, 7)
	d.z("steel_dark").solid(Draw.gon(0, -84, 54, 8, 22.5, 2), -34, 34, 3)
	d.z("paint_green")
	for s in [1.0, -1.0]:
		var za: float = 33.0 * s
		var zb: float = 39.0 * s
		d.solid([-44, -104, 3, -44, -66, 3, -20, -44, 3, 20, -44, 3, 44, -66, 3, 44, -104, 3, 20, -126, 3, -20, -126, 3], minf(za, zb), maxf(za, zb), 1.6, [d.circ(0, -85, 11, 20)])
	for i in 8:
		d.at(0, -84, 0, 0, 0, i * 45.0).z("paint_green").box(48, 54, -17, 17, -28, 28, 1.2).home()
	for p in [[-34, -68], [34, -68], [-34, -102], [34, -102], [0, -52], [0, -118]]:
		d.z("steel_bright").screw2(p[0], p[1], 39, 3.4, "hex", 1.8)
	d.z("paint_yellow").side2([20, -114, 0, 30, -105, 0, 26, -100, 0, 14, -112, 0], 38.6, 39.5, 0)
	d.z("steel_bright").side2(d.circ(0, -85, 7), 33, 36, 0.8)
	M.sockets(d, 17.6, 16, 62, [0, -140], [30, -120], false)

# Snail: flat logarithmic spiral shell tucked back along the gun.
static func mag_snail_flat_drum(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -34, 6)
	var pts := []
	for i in 40:
		var a := deg_to_rad(20 + i * 9.0)
		var r := 30.0 + i * 0.8
		pts.append_array([18 - cos(a) * r, -62 + sin(a) * r, 0])
	d.z("alu").solid(pts, -13, 13, 3.0)
	for s in [1.0, -1.0]:
		var spiral := []
		for i in 38:
			var a := deg_to_rad(20 + i * 17.0)
			var r := 5.0 + i * 1.04
			spiral.append(Vector3(18 - cos(a) * r * 0.8, -62 + sin(a) * r * 0.8, 13.2 * s))
		d.z("copper").wire(spiral, 1.6, 2, 6)
	d.z("steel_dark").cz(18, -62, -16, 16, 6, 1.2)
	M.sockets(d, 15.5, 11, 30, [0, -110], [44, -44], false)

# Hush pan: padded cloth cover laced over a low pan, soft rubber feet.
static func mag_hush_pan(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "rubber", 16, 11.6, -20, 5)
	d.z("fabric").turn_y([-52, 0, -52, 34, -49, 48, -40, 54, -28, 53, -20, 46, -17, 30, -17, 0], 0, 0, 40)
	for i in 14:
		d.z("leather").at(0, -35, 0, 0, i * 360.0 / 14).wire([Vector3(47, 13, 2), Vector3(54, 4, -2), Vector3(54, -6, 2), Vector3(46, -14, -2)], 1.0, 3, 5).home()
	for i in 4:
		d.z("rubber").at(0, 0, 0, 0, i * 90.0 + 45).cy(30, 0, -56, -51, 6, 1.6).home()
	d.z("steel_dark").turn_y([-55, 0, -55, 8, -52, 9, -52, 0], 0, 0, 20)
	M.sockets(d, 15.5, 11, 30, [0, -56], [40, -34], false)

# Coilspire: a long tube slung forward under the barrel, wound with a raised spiral.
static func mag_coilspire_tube(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.straight(d, "metal", 17.6, 16, -10, 7)
	d.z("metal").cx(-26, 226, 18, -26, 0, 2.4)
	d.z("steel_dark").coil(-14, 214, 18.4, 2.0, 15, -26)
	d.z("nickel").knurl("x", -26, 0, 222, 238, 19.6, 26, 1.0, 1.6).cx(-32, -24, 19.4, -26, 0, 1.6)
	d.z("steel_dark").sec([-20, -46, 6, 20, -46, 6, 20, 0, 4, -20, 0, 4], -20, 20, 1.6)
	M.sockets(d, 17.6, 16, 62, [0, -46], [100, -26], false)

# Corkscrew: clear tube with the brass spiral of rounds showing inside, polished end caps.
static func mag_corkscrew_match(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "nickel", "r", 5.2)
	M.straight(d, "nickel", 17.6, 16, -10, 7)
	d.z("glass").tube(18, 158, 17, 15.6, -27)
	d.z("steel_dark").cx(18, 158, 4, -27, 0, 0)
	for i in 26:
		var a := i * 0.72
		d.z("brass").cx(24 + i * 5.0, 38 + i * 5.0, 3.4, -27 + sin(a) * 10, cos(a) * 10, 0.6)
	d.z("nickel").cx(-22, 20, 18.6, -27, 0, 2.4).cx(156, 172, 18.6, -27, 0, 2.4)
	d.z("steel_dark").sec([-18, -47, 6, 18, -47, 6, 18, 0, 4, -18, 0, 4], -18, 16, 1.6)
	d.z("paint_blue").tube(162, 165, 19, 18, -27)
	M.sockets(d, 17.6, 16, 62, [0, -47], [90, -27], false)

# Pistol whirlfeed: a fat short spiral pod under the grip, screw-thread outside.
static func mag_whirlfeed_sidearm(d: Draw) -> void:
	M.tower(d, 15.5, 9.4, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 10, -78, 6)
	d.z("polymer").loft([[-34, -96, 0, 14, 14, 2], [-24, -96, 0, 19, 19, 2], [60, -96, 0, 19, 19, 2], [78, -96, 0, 12, 12, 2]], 3, 3)
	d.z("steel_dark").coil(-20, 60, 19, 2.6, 5, -96)
	d.z("nickel").cx(74, 84, 8, -96, 0, 2)
	M.sockets(d, 15.5, 10, 30, [0, -116], [30, -96], false)

# Auger: heavy hopper with an exposed screw running through a slotted trough.
static func mag_auger_stack(d: Draw) -> void:
	M.tower(d, 28, 19, 44, "metal", "r", 7.4)
	M.straight(d, "metal", 29, 20, -14, 8)
	d.z("metal").sec([-26, -62, 14, 26, -62, 14, 26, -12, 4, -26, -12, 4], -40, 130, 2.0, [[-20, -56, 12, 20, -56, 12, 20, -22, 3, -20, -22, 3]])
	d.z("steel_bright").move("auger", "rotate", Vector3(1, 0, 0), 180, Vector3(0, -39, 0), M.RISE).cx(-48, 142, 5, -39, 0, 1)
	d.coil(-34, 128, 13, 3.0, 9, -39)
	d.z("paint_orange").knurl("x", -39, 0, 138, 152, 12, 12, 1.6, 1.6).still()
	d.z("hole").box2(-26, 116, -48, -30, 25.6, 26.4, 0)
	for i in 8:
		d.z("brass").box2(-22 + i * 17, -12 + i * 17, -46, -32, 26.0, 27, 0.6)
	M.sockets(d, 28, 20, 44, [0, -62], [60, -20], false)

# Hush helix: slim felt-wrapped canister lying back along the frame, one soft-glow ring.
static func mag_hush_helix(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -14, 6)
	d.z("rubber").cx(-20, 24, 17, -30, 0, 3)
	d.z("fabric").cx(22, 132, 15.4, -30, 0, 3)
	for i in 5:
		d.z("leather").at(0, 0, 0, 0, 0, 0).tube(34 + i * 21, 38 + i * 21, 16, 15, -30)
	d.z("rubber").cx(130, 142, 16.4, -30, 0, 4)
	d.z("glow_green").tube(24, 26, 17.2, 16, -30)
	M.sockets(d, 15.5, 11, 30, [0, -47], [80, -30], false)

# Dual helix: two slim tubes twisting round each other like rope, with end yokes.
static func mag_dual_helix_spindle(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.straight(d, "metal", 17.6, 16, -10, 7)
	for k in 2:
		var pts := []
		for i in 30:
			var a := i * 0.3 + k * PI
			pts.append(Vector3(4 + i * 6.0, -32 + sin(a) * 10, cos(a) * 10))
		d.z("alu" if k == 0 else "copper").wire(pts, 8.6, 2, 14)
	d.z("steel_dark").cx(-20, 10, 21, -30, 0, 2.4).cx(172, 188, 20, -32, 0, 3)
	d.z("nickel").cx(186, 194, 9, -32, 0, 2)
	M.sockets(d, 17.6, 16, 62, [0, -50], [90, -32], false)

# Ribbon helix: thin flat paddle with a sweeping S track pressed into it.
static func mag_ribbon_flat_helix(d: Draw) -> void:
	M.tower(d, 15.5, 11, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -16, 6)
	d.z("alu").solid([-18, -10, 6, 140, -10, 20, 150, -34, 14, 140, -62, 20, 0, -62, 20, -22, -40, 14], -8.6, 8.6, 2.6)
	for s in [1.0, -1.0]:
		var pts := []
		for i in 32:
			pts.append(Vector3(6 + i * 3.9, -36 + sin(i * 0.8) * 16, 8.8 * s))
		d.z("nickel").wire(pts, 2.2, 2, 6)
	d.z("paint_yellow").side2(d.circ(136, -36, 4), 8, 9.6, 0.4)
	M.sockets(d, 15.5, 11, 30, [20, -62], [70, -20], false)

# Sealed canister: pressure-vessel ends, gasket ring with toggles, dust-tight and hazard striped.
static func mag_bore_wind_sealed(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.straight(d, "rubber", 18.4, 17, -12, 6)
	d.z("paint_yellow").turn([-34, 0, -33, 10, -28, 18, -20, 22, 30, 22, 30, 0], -32, 0, 36)
	d.z("steel_dark").turn([28, 0, 28, 25, 40, 25, 40, 0], -32, 0, 36)
	d.z("paint_yellow").turn([38, 0, 38, 22, 112, 22, 120, 18, 125, 10, 126, 0], -32, 0, 36)
	for i in 4:
		d.at(34, -32, 0, i * 90.0 + 45).z("steel_bright").box(-9, 9, 24, 29, -4, 4, 1.2).home()
	for i in 4:
		d.z("steel_dark").at(0, 0, 0).side2([56 + i * 14, -40, 0, 62 + i * 14, -40, 0, 70 + i * 14, -24, 0, 64 + i * 14, -24, 0], 20.4, 22.2, 0)
	M.sockets(d, 17.6, 16, 62, [0, -54], [90, -14], false)

# Counter-coil: twin rotors turning against each other either side of a centre frame.
static func mag_counter_coil(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.straight(d, "metal", 17.6, 16, -24, 7)
	d.z("metal").solid([-22, -20, 6, 22, -20, 6, 34, -60, 20, 22, -92, 16, -22, -92, 16, -34, -60, 20], -7, 7, 2)
	for s in [1.0, -1.0]:
		d.move("rotor_l" if s < 0 else "rotor_r", "rotate", Vector3(0, 0, 1), 90 * s, Vector3(0, -58, 0), M.RISE)
		d.at(0, -58, 0, 0, 0 if s > 0 else 180)
		d.z("nickel" if s > 0 else "copper").turn_z([8, 0, 8, 38, 11, 41, 24, 41, 27, 38, 27, 0], 0, 0, 40)
		for i in 5:
			var a := i * TAU / 5
			d.z("steel_dark").solid([cos(a) * 12, sin(a) * 12, 2, cos(a + 0.5) * 32, sin(a + 0.5) * 32, 3, cos(a + 0.85) * 32, sin(a + 0.85) * 32, 3, cos(a + 0.6) * 12, sin(a + 0.6) * 12, 2], 26.4, 28.2, 0.4)
		d.z("steel_dark").cz(0, 0, 27, 31, 7, 1).home().still()
	M.sockets(d, 17.6, 16, 62, [0, -92], [0, -30], false)
