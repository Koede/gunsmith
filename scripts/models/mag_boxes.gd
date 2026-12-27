extends RefCounted
## Box magazines, single and double column. See mag_common.gd.

const M := preload("res://scripts/models/mag_common.gd")

# Slim blued steel sidearm magazine: witness holes in a neat row, folded floor.
static func mag_harrowgate_slimline(d: Draw) -> void:
	M.tower(d, 15.5, 8.4, 30, "metal", "p", 4.8, 1)
	M.straight(d, "metal", 15.5, 8.4, -70, 6)
	for i in 7:
		d.z("hole").side2(d.circ(-4, -4 - i * 9.2, 1.7), 8.0, 8.5, 0).z("brass").side2(d.circ(-4, -4 - i * 9.2, 1.0), 8.3, 8.7, 0)
	d.z("steel_dark").box(-16.4, 17.4, -73, -69.6, -9.2, 9.2, 0.8)
	M.sockets(d, 15.5, 8.4, 30, [0, -73], [0, -40])

# Stub: barely longer than the grip is deep, with a rounded rubber toe for the little finger.
static func mag_palm_stub(d: Draw) -> void:
	M.tower(d, 15.5, 8.4, 30, "nickel", "p", 4.8, 1)
	M.straight(d, "nickel", 15.5, 8.4, -62, 6)
	d.z("rubber").loft([[2, -60, -90, 17, 10, 3], [5, -72, -76, 19, 11, 2.6], [10, -82, -60, 15, 10, 2.2]], 4, 4)
	d.z("hole").side2(Draw.oblong(0, -30, 40, 3.6, 90), 8.0, 8.6, 0)
	M.sockets(d, 15.5, 8.4, 30, [0, -84], [0, -40], false)

# Service steel: heavy ribs pressed down each flank, two rivets and a stamped number.
static func mag_steelhand_service(d: Draw) -> void:
	M.tower(d, 15.5, 9.6, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 9.6, -70, 6)
	for x in [-8, 0, 8]:
		d.side2(Draw.oblong(x, -34, 62, 3.4, 90), 9.2, 10.6, 0.6)
	d.z("steel_bright").screw2(-10, 4, 9.6, 1.8, "plain", 0.7).screw2(10, 4, 9.6, 1.8, "plain", 0.7)
	d.z("steel_dark").solid([-17, -76, 2, 19, -76, 2, 17, -69, 1, -16.4, -69, 1], -11, 11, 1)
	M.sockets(d, 15.5, 9.6, 30, [0, -76], [0, -40])

# Magnum box: a long-throated neck, shouldered body and big stepped front.
static func mag_long_throat_heavy_box(d: Draw) -> void:
	M.tower(d, 18, 9.8, 34, "metal", "r", 6.0, 1)
	M.shell(d, "metal", [[0, 1, -90, 18, 9.8, 6], [0, -20, -90, 18, 9.8, 6], [1, -28, -90, 19.4, 11, 6], [1, -72, -90, 19.4, 11, 6]], 1.4, 3)
	d.z("brass").box(-18.6, 20.8, -26.4, -24, -10.8, 10.8, 0.4)
	d.z("metal").solid([18, -34, 1, 23, -36, 2, 23, -66, 2, 18, -70, 1], -6, 6, 1.4)
	d.text("7", 0, -56, 11, 1, 16).text("7", 0, -56, 11, -1, 16)
	d.z("metal").box(-19.4, 24, -76, -71, -12, 12, 1.2)
	M.sockets(d, 19, 11, 34, [1, -76], [0, -44])

# Needle: one tall thin column hanging far below the grip, open slot showing the stacked rounds.
static func mag_needle_column(d: Draw) -> void:
	M.tower(d, 15, 7.2, 30, "nickel", "p", 4.4, 1)
	d.z("nickel").loft([[0, 1, -90, 15, 7.2, 7], [0, -132, -90, 15, 7.2, 7]], 1.4, 1, 30)
	d.z("hole").side2(Draw.oblong(1, -72, 108, 5, 90), 6.8, 7.4, 0)
	for i in 14:
		d.z("brass").side2(d.circ(1, -22 - i * 7.6, 2.0, 10), 7.2, 7.8, 0.2)
	d.z("steel_dark")
	for y in [-68, -100]:
		d.box(-15.8, 15.8, y - 3, y, -8, 8, 0.5)
	d.box(-16, 18, -136, -131, -8.4, 8.4, 1)
	M.sockets(d, 15, 7.2, 30, [0, -136], [0, -84])

# Match lips: mirror lips over a satin tube with a fine engraved guilloche band.
static func mag_match_lip_single(d: Draw) -> void:
	M.tower(d, 15.5, 8.6, 32, "nickel", "p", 4.8, 1)
	M.straight(d, "alu", 15.5, 8.6, -70, 5)
	d.z("brass").box(-15.9, 15.9, -4, -1, -9, 9, 0.4)
	for s in [1.0, -1.0]:
		for k in 2:
			var pts := []
			for i in 22:
				pts.append(Vector3(sin(i * 0.9 + k * PI) * 5.0, -14 - i * 2.4, 8.7 * s))
			d.z("nickel").wire(pts, 0.55, 2, 5)
	d.z("brass").solid([-17, -76, 3, 19, -76, 3, 18, -69, 1, -16.4, -69, 1], -10, 10, 1.4)
	M.sockets(d, 15.5, 8.6, 32, [0, -76], [0, -44])

# Rifle single-stack: shallow blued box with a sloped floor to match a bolt gun's belly.
static func mag_bolt_single_stack(d: Draw) -> void:
	M.tower(d, 17, 11, 60, "metal", "r", 5.4, 1)
	d.z("metal").solid([-17.4, 1, 1, 17.4, 1, 1, 17.4, -20, 5, -12, -34, 5, -17.4, -30, 4], -12, 12, 2, [], [[[-12, -5, 2, 12, -5, 2, 12, -16, 3, -9, -26, 3, -12, -24, 2], 1.0, ""]], [[[-12, -5, 2, 12, -5, 2, 12, -16, 3, -9, -26, 3, -12, -24, 2], 1.0, ""]])
	d.z("steel_bright").solid([-24, -4, 2, -17, -2, 1, -17, -20, 1, -24, -18, 3], -6, 6, 1.4)
	M.sockets(d, 17, 12, 60, [2, -29, 25], [0, -10])

# Hunter's quiet box: walnut cheeks over a thin steel core, green felt showing at the mouth.
static func mag_hunter_quiet_box(d: Draw) -> void:
	M.tower(d, 17, 11, 60, "metal", "r", 5.4, 1)
	d.z("fabric").box(-18, 18, -2, 2.4, -13, 13, 1)
	d.z("wood").solid([-17.6, -1, 2, 17.6, -1, 2, 17.6, -24, 9, 6, -32, 9, -17.6, -30, 7], -14, 14, 5)
	d.z("brass").screw2(0, -14, 13.4, 3.6, "slot", 0.7)
	for s in [1.0, -1.0]:
		var za: float = 14.0 * s
		d.z("brass").solid([-10, -8, 0, 10, -8, 0, 10, -9, 0, -10, -9, 0], minf(za, za + 0.5 * s) - 0.2, maxf(za, za + 0.5 * s), 0)
	M.sockets(d, 17, 13, 60, [0, -32], [0, -12])

# Rim guide: strongly raked box with stepped ridges that follow the rims, tin finish.
static func mag_rim_guide_mag(d: Draw) -> void:
	M.tower(d, 16.5, 9, 58, "nickel", "p", 3.6)
	d.z("nickel").solid([-17, 1, 1, 17, 1, 1, 30, -62, 5, 26, -68, 4, -2, -68, 4], -10, 10, 2.4)
	for i in 6:
		d.z("steel_dark").at(0 + i * 2.6, -9 - i * 9.6, 0, 0, 0, 12).box2(-13, 11, -1.4, 1.4, 9.4, 11.0, 0.4).home()
	d.z("paint_yellow").at(14, -66, 0).box(-14, 14, -5, 0, -11, 11, 1.4).home()
	M.sockets(d, 16.5, 10, 58, [14, -71, 0], [8, -34])

# Bantam: a shallow three-round cup with a bright red ready flag at the back.
static func mag_bantam_chamber_ready(d: Draw) -> void:
	M.tower(d, 17, 11, 60, "alu", "r", 5.4, 1)
	d.z("alu").solid([-17.6, 1, 1, 17.6, 1, 1, 17.6, -9, 5, 9, -16, 5, -9, -16, 5, -17.6, -9, 5], -13, 13, 3)
	d.z("paint_red").solid([-26, -8, 2, -16, -4, 1, -16, 2, 1, -28, 0, 3], -3, 3, 0.8)
	d.z("mark_white")
	for i in 3:
		d.side2(d.circ(-7 + i * 7, -7, 1.8), 12.8, 13.3, 0.1)
	M.sockets(d, 17, 13, 60, [0, -16], [0, -6])

# Two-material sidearm magazine: ribbed grey polymer top and bottom, steel waist and rubber anti-rattle beads.
static func mag_hush_hybrid_single(d: Draw) -> void:
	M.tower(d, 15.5, 8.8, 30, "polymer", "p", 4.8, 1)
	M.straight(d, "metal", 15, 8.4, -66, 6)
	d.z("polymer").box(-16, 16, -14, 0, -9.4, 9.4, 1.6).box(-16, 16, -72, -52, -9.4, 9.4, 1.6)
	d.z("rubber")
	for y in [-20, -46]:
		d.box(-16.4, 16.4, y - 3, y, -9.8, 9.8, 1.4)
	for i in 3:
		d.z("glow_green").side2(d.circ(-6 + i * 6, -62, 1.4), 9.2, 9.8, 0.1)
	M.sockets(d, 15.5, 9.4, 30, [0, -72], [0, -34])

# Trench box: riveted lid flaps with rubber seals and a wire bail that clamps it shut.
static func mag_sealed_trench_box(d: Draw) -> void:
	M.tower(d, 17, 12, 60, "metal", "r", 5.4, 1)
	d.z("rubber").box(-19.6, 19.6, -5, 1, -16, 16, 2)
	d.z("fabric").box(-18, 18, -66, -4, -14.4, 14.4, 2)
	d.z("metal").box(-19, 19, -42, -38, -15.4, 15.4, 0.6).box(-19, 19, -68, -62, -15.4, 15.4, 1)
	for p in [[-13, -12], [13, -12], [-13, -30], [13, -30], [-13, -54], [13, -54]]:
		d.z("steel_bright").screw2(p[0], p[1], 14.4, 2.0, "plain", 1.0)
	for s in [1.0, -1.0]:
		d.z("steel_bright").wire([Vector3(0, -6, 16.4 * s), Vector3(-8, -22, 16 * s), Vector3(-8, -44, 16.4 * s), Vector3(0, -60, 16.4 * s), Vector3(8, -44, 16.4 * s), Vector3(8, -22, 16 * s), Vector3(0, -6, 16.4 * s)], 1.2, 3)
	M.sockets(d, 18, 14.4, 60, [0, -68], [0, -48])

# Baseline double stack: smooth taper from the lips, numbered count holes, chunky polymer floor.
static func mag_harrowgate_stagger(d: Draw) -> void:
	M.tower(d, 15.5, 9.4, 30, "metal", "p", 4.8)
	M.shell(d, "metal", [[0, 3, -90, 15.5, 9.4, 6], [0, -10, -90, 16, 11, 6], [0, -70, -90, 16, 11, 6]], 1.4, 3)
	for i in 5:
		d.z("hole").side2(d.circ(-10, -16 - i * 11, 1.6), 10.6, 11.2, 0)
		d.text(str(5 + i * 2), 0, -18 - i * 11, 11, 1, 4.0).text(str(5 + i * 2), 0, -18 - i * 11, 11, -1, 4.0)
	d.z("polymer").solid([-18, -80, 3, 21, -80, 4, 19, -69, 1, -17, -69, 1], -12.6, 12.6, 1.8)
	M.sockets(d, 16, 11, 30, [0, -80], [0, -44])

# Wide body: bulges well past the grip into a fat bottle shape with grip ripples.
static func mag_wide_body_stack(d: Draw) -> void:
	M.tower(d, 15.5, 9.4, 30, "metal", "p", 4.8)
	M.shell(d, "polymer", [[0, 3, -90, 15.8, 10, 5], [0, -50, -90, 16, 11, 4.6], [0, -70, -90, 17, 11.6, 4.2], [1, -82, -90, 20, 17, 3.6], [2, -118, -90, 21, 18, 3.6]], 3, 5)
	for i in 5:
		d.z("rubber").at(2, -86 - i * 7, 0, 0, 0, -90).loft([[-1.4, 0, 0, 21, 18.4, 3.6], [1.4, 0, 0, 21, 18.4, 3.6]], 0.8, 1).home()
	d.z("steel_dark").box(-18, 23, -124, -119, -17, 17, 1.6)
	M.sockets(d, 18, 15, 30, [2, -124], [0, -100])

# Curved SMG stack: short sweeping arc with long pressed flutes and a hooked toe.
static func mag_smg_curve_stack(d: Draw) -> void:
	M.tower(d, 15.5, 10.4, 30, "metal", "p", 4.8)
	var st := []
	for i in 7:
		var a := i * 5.0
		st.append([84.0 * (1.0 - cos(deg_to_rad(a))) * 4.0 * 0.5, 2 - i * 19.0 + i * i * 0.35, -90 + a, 15.8, 11.4, 6])
	M.shell(d, "metal", st, 1.6, 3)
	d.skin_checker(0.72, 0.9, 40, 3.2, 0.5)
	for k in 3:
		d.z("steel_dark")
		for i in 5:
			var a := deg_to_rad(i * 5.0 + 2.5)
			d.at(84.0 * (1.0 - cos(a)) * 2.0 + (k - 1) * 8.0, -8 - i * 18.0, 0, 0, 0, i * 5.0 + 2.5).box2(-1.2, 1.2, -8, 8, 11.0, 12.0, 0.4).home()
	d.at(24, -101, 0, 0, 0, 30).z("steel_dark").box(-18, 21, -6, 0, -12.6, 12.6, 1.2).home()
	M.sockets(d, 15.8, 11.4, 30, [27, -106, 30], [6, -46])

# Burst stick: long and dead straight, with three red bands marking each third.
static func mag_burst_stick(d: Draw) -> void:
	M.tower(d, 15.5, 10.4, 30, "metal", "p", 4.8)
	M.straight(d, "metal", 15.5, 11, -150, 7)
	for i in 3:
		d.z("paint_red").box(-15.9, 15.9, -40 - i * 44, -36 - i * 44, -11.4, 11.4, 0.3)
		for k in 4:
			d.z("hole").side2(Draw.oblong(0, -8 - i * 44 - k * 7, 16, 2.6), 10.6, 11.2, 0)
	d.z("metal").box(12, 18, -146, -4, -4, 4, 1.4)
	d.z("rubber").box(-17, 19, -160, -149, -12.4, 12.4, 2.4)
	M.sockets(d, 15.5, 11, 30, [0, -160], [0, -128])

# Overstack: four columns wide below the neck, coffin shoulders, twin windows of brass.
static func mag_twin_tier_overstack(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	M.shell(d, "polymer", [[0, 1, -90, 17.6, 15.6, 6], [0, -10, -90, 17.6, 15.6, 6], [2, -30, -88, 18.4, 27, 5], [8, -128, -84, 18.6, 27, 5]], 2.4, 5)
	for s in [1.0, -1.0]:
		var z0: float = 26.4 * s
		d.z("hole").solid(Draw.oblong(5, -78, 74, 13, 94), minf(z0, z0 + 0.9 * s), maxf(z0, z0 + 0.9 * s), 0)
		for i in 9:
			d.z("brass").at(2.0 + i * 0.6, -46 - i * 8, 27.4 * s).solid(Draw.oblong(0, 0, 11, 5), -0.6, 0.6, 0.4).home()
	d.at(9, -130, 0, 0, 0, 6).z("steel_dark").box(-20, 21, -7, 0, -28.4, 28.4, 2).home()
	M.sockets(d, 18.4, 26, 62, [9, -138, 6], [0, -36])

# Squad mid: gently curved with an open lattice of raised X ribs and a squared toe.
static func mag_squad_mid_stack(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "polymer", "r", 5.2)
	M.shell(d, "polymer", [[0, 1, -90, 17.6, 15.6, 7], [0, -30, -90, 17.6, 15.6, 7], [4, -70, -80, 17.6, 15.6, 7], [14, -112, -72, 17.6, 15.6, 7]], 1.8, 4)
	d.z("steel_dark")
	for i in 3:
		d.at(1 + i * i * 2.4, -22 - i * 27, 0, 0, 0, i * 7.0).side2(Draw.oblong(0, 0, 30, 3.0, 50, 0.8), 15.0, 16.8, 0.5).side2(Draw.oblong(0, 0, 30, 3.0, 130, 0.8), 15.0, 16.8, 0.5).home()
	d.at(15, -114, 0, 0, 0, 18).box(-19.4, 21, -8, 0, -17, 17, 1.6).home()
	M.sockets(d, 17.6, 15.6, 62, [17, -121, 18], [4, -58])

# Heavy shell stack: forged slab for a heavy well, side buttresses, lifting bail and giant rounds.
static func mag_heavy_shell_stack(d: Draw) -> void:
	M.tower(d, 28, 19, 44, "metal", "r", 8.2)
	d.z("metal").solid([-29, 1, 2, 29, 1, 2, 36, -92, 6, 30, -100, 4, -18, -100, 4, -24, -92, 4], -22, 22, 4, [], [[[-20, -12, 4, 22, -12, 4, 28, -84, 4, -14, -84, 4], 2.0, ""]], [[[-20, -12, 4, 22, -12, 4, 28, -84, 4, -14, -84, 4], 2.0, ""]])
	d.z("steel_dark")
	for i in 3:
		d.at(-4 + i * 2, -24 - i * 24, 0, 0, 0, 4).box2(-20, 22, -3, 3, 19, 23, 1).home()
	d.z("brass").text("HVY", 6, -42, 20, 1, 9.0).text("HVY", 6, -42, 20, -1, 9.0)
	d.z("steel_bright").wire([Vector3(36, -20, -14), Vector3(46, -26, -14), Vector3(48, -44, -8), Vector3(48, -44, 8), Vector3(46, -26, 14), Vector3(36, -20, 14)], 2.4, 4)
	M.sockets(d, 27, 20, 44, [6, -100, 0], [2, -80])

# Dual feed: two bodies fused down a bright seam, blue on the left, orange on the right, and a thumb switch.
static func mag_split_dual_feed(d: Draw) -> void:
	M.tower(d, 17, 15, 62, "metal", "r", 5.2)
	d.z("paint_blue").solid([-18, 1, 2, 18, 1, 2, 24, -104, 5, -10, -104, 5], -20, -1.2, 2.4, [], [], [[[-11, -10, 3, 11, -10, 3, 16, -94, 3, -5, -94, 3], 1.6, ""]])
	d.z("paint_orange").solid([-18, 1, 2, 18, 1, 2, 24, -104, 5, -10, -104, 5], 1.2, 20, 2.4, [], [[[-11, -10, 3, 11, -10, 3, 16, -94, 3, -5, -94, 3], 1.6, ""]])
	d.z("steel_bright").solid([-19, 1, 1, 19, 1, 1, 25.4, -106, 4, -11.4, -106, 4], -1.4, 1.4, 0.3)
	d.move("feed_switch", "slide", Vector3(0, 0, 1), 4, Vector3.ZERO, M.RISE).z("steel_dark").box(-26, -17, -24, -14, -6, 6, 1.6).still()
	d.text("A", 2, -52, 18.4, -1, 10).text("B", 2, -52, 18.4, 1, 10)
	M.sockets(d, 17.6, 19, 62, [7, -104], [4, -80])
