extends RefCounted
## Made-up prototypes: game flavour only. See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")
const PULSE := [[0.0, 0.0], [0.2, 1.0], [0.5, 1.0], [1.0, 0.0]]

# A caged glow tube over a white shell, brass coil rings that slide together as it charges, a sunburst dial for the mode.
static func rcv_solstice_arc(d: Draw) -> void:
	d.z("polymer").solid([-214, -10, 6, -196, -22, 8, 10, -22, 6, 10, -34, 6, -4, -44, 6, -8, -86, 3, -44, -86, 3, -40, -46, 6, -82, -46, 3, -88, -58, 3, -118, -58, 5, -138, -40, 14, -190, -40, 14, -214, -24, 6], -17, 17, 4.0, [],
		[[[-184, -34, 4, -146, -34, 4, -130, -28, 3, -184, -28, 3], 1.0, "glow_amber"]], [[[-184, -34, 4, -146, -34, 4, -130, -28, 3, -184, -28, 3], 1.0, "glow_amber"]])
	d.loft([[-214, 0, 0, 14, 15, 2.6], [-190, 2, 0, 24, 21, 2.6], [-150, 2, 0, 25, 22, 2.6], [-136, 2, 0, 23, 21, 2.6]], 2, 4)
	d.loft([[-20, 0, 0, 22, 21, 2.4], [-4, 0, 0, 23, 21.5, 2.4], [10, 0, 0, 18.5, 18.5, 2.0]], 1.5, 4)
	d.z("glow_amber").cx(-138, -18, 5.0)
	d.z("glass").tube(-138, -18, 14.5, 13.5)
	for a in [30, 150, 210, 330]:
		var r := deg_to_rad(a)
		d.z("steel_bright").cx(-140, -16, 2.0, sin(r) * 19.0, cos(r) * 19.0)
	d.z("brass").move("coils", "slide", Vector3(1, 0, 0), 14, Vector3.ZERO, PULSE)
	for i in 6:
		d.turn([-128 + i * 17, 15.2, -128 + i * 17, 17.6, -126 + i * 17, 18.4, -121 + i * 17, 18.4, -119 + i * 17, 17.6, -119 + i * 17, 15.2, -128 + i * 17, 15.2], 0, 0, 32)
	d.still()
	# mode dial: a sunburst
	d.z("brass").cz(-164, 2, -25.5, -21, 11, 1.0)
	d.z("steel_dark").cz(-164, 2, -27, -25, 6, 0.8)
	for i in 12:
		var a := TAU * i / 12.0
		d.z("brass").solid(Draw.oblong(-164 + cos(a) * 15, 2 + sin(a) * 15, 5.0 if i % 2 == 0 else 3.0, 1.8, rad_to_deg(a)), -23.4, -20.4, 0.3)
	d.z("glow_amber").cz(-164, 2, -27.6, -26.8, 2.2, 0.2)
	# spine and heat gauge
	d.z("alu").body([-196, 22, 4, -8, 22, 4, -14, 32, 4, -186, 32, 5], 16, 2.0, [[-170, 25, 1, -30, 25, 1, -30, 29, 1, -170, 29, 1]], 0.8, "glow_amber")
	C.guard(d.z("alu"), -43, -58, -98, -57, -88, 11, 3.8)
	d.z("steel_dark").wire([Vector3(-8, -30, 18), Vector3(-30, -8, 24), Vector3(-90, -26, 21), Vector3(-134, -14, 21)], 2.4, 6)
	d.wire([Vector3(-8, -30, -18), Vector3(-30, -10, -24), Vector3(-90, -26, -21), Vector3(-134, -14, -21)], 2.4, 6)
	d.z("alu").box(-48, -4, -92, -85, -18, 18, 1.8)
	d.screw2(-64, -32, 17, 2.4, "pin", 0.4).screw2(-14, -52, 17, 2.8)
	d.text("SOLSTICE", -26, -74, 17, 1, 3.6).text("ARC-2", -26, -74, 17, -1, 3.6)
	C.collar(d, 8, 15.5, 17)
	C.tail(d, -224, 17)
	C.slots(d, {"hw": 17.0, "rear": -224, "top": 32, "mag": [-26, -92], "trg": [-64, -32], "saf": [-100, -40], "port": [-164, 4], "port_z": 22, "chg": [-206, 20], "aux": [-160, -40], "rear_x": -168, "cut_x": -80, "rel": [-60, -34]})

# Rail prototype: two long blue-lit rails with stacked coil blocks clamped along them, capacitor bank at the tail.
static func rcv_coilrail_prototype(d: Draw) -> void:
	for y in [19.0, -19.0]:
		d.z("alu").solid([-196, y - 5, 1, 30, y - 5, 1, 30, y + 5, 1, -196, y + 5, 1], -7, 7, 1.0).z("glow_blue").box(-190, 28, y - 1.4, y + 1.4, -7.6, 7.6, 0.2)
	d.z("copper").move("coil_train", "slide", Vector3(1, 0, 0), 10, Vector3.ZERO, PULSE)
	for i in 5:
		var x := -122.0 + i * 27
		d.z("copper").sec([-19, -13, 5, 19, -13, 5, 19, 13, 5, -19, 13, 5], x + 3, x + 16, 1.0, [d.circ(0, 0, 11.4, 20)])
		for k in 4:
			d.z("brass").sec([-20, -14, 5, 20, -14, 5, 20, 14, 5, -20, 14, 5], x + 4 + k * 3.2, x + 5.6 + k * 3.2, 0.4, [d.circ(0, 0, 11.4, 20)])
	d.still()
	for i in 6:
		var x := -126.0 + i * 27
		d.z("polymer").sec([-21, -27, 3, 21, -27, 3, 21, 27, 3, -21, 27, 3], x - 1.5, x + 5, 1.0, [d.circ(0, 0, 11.6, 20)])
	d.z("glow_blue").cx(-126, 6, 5)
	# capacitor bank
	d.z("polymer").solid([-210, -28, 6, -132, -28, 3, -132, 28, 3, -200, 28, 6, -210, 18, 6], -22, 22, 3.0)
	for s in [1.0, -1.0]:
		for i in 3:
			d.z("steel_dark").at(-192 + i * 22, -2, 20 * s, 0, 0 if s > 0 else 180).turn_z([-2, 9, 8, 9, 10, 8, 10, 0], 0, 0, 20).z("glow_blue").cz(0, 0, 9.6, 10.6, 3.4, 0.3).home()
	d.z("polymer").solid([-206, -27, 2, 6, -27, 2, 6, -38, 5, -4, -46, 4, -6, -92, 2, -42, -92, 2, -43, -46, 6, -82, -44, 3, -88, -57, 3, -118, -57, 4, -138, -42, 8, -206, -38, 6], -16, 16, 2.4, [], [[[-36, -84, 3, -12, -84, 3, -12, -54, 3, -36, -54, 3], 1.2, "glow_blue"]], [[[-36, -84, 3, -12, -84, 3, -12, -54, 3, -36, -54, 3], 1.2, "glow_blue"]])
	C.guard(d, -42, -58, -97, -57, -88, 11, 4)
	d.z("rubber").wire([Vector3(-150, -24, 22), Vector3(-120, -34, 24), Vector3(-60, -32, 24), Vector3(-12, -24, 18)], 2.8, 6)
	d.z("alu").box(-200, -10, 26, 31, -9, 9, 1.4).z("steel_dark").box(-190, -20, 30, 33, -7, 7, 0.8)
	d.text("COILRAIL", -90, -40, 16, -1, 5.0)
	d.z("alu").tube(4, 15.5, 16, 11.5)
	C.tail(d, -222, 18)
	C.slots(d, {"hw": 16, "rear": -222, "top": 33, "mag": [-24, -92], "trg": [-64, -34], "saf": [-94, -34], "port": [-150, 18], "port_z": 22, "chg": [-206, 20], "aux": [-168, -40], "rear_x": -168, "cut_x": -86, "rel": [-60, -30]})

# Bouncing gun: rubber-tyred wheel in the side, zig-zag arrow, bumper rings front and rear, springy guard.
static func rcv_ricochet_gun(d: Draw) -> void:
	d.z("paint_red").solid([-186, -20, 8, 0, -20, 8, 6, 0, 10, -4, 19, 8, -176, 19, 10, -190, 0, 12], -17, 17, 4.5, [], [[[-140, 1, 4, -98, 1, 4, -98, 13, 4, -140, 13, 4], 6.5, "hole"]], [], 1.0)
	C.breech(d, -139, -99, 17, 7, 6)
	for s in [1.0, -1.0]:
		var pts := [[-88, -10], [-66, 10], [-44, -10], [-22, 8]]
		for i in 3:
			var a: Array = pts[i]
			var b: Array = pts[i + 1]
			d.z("mark_white").patch(Draw.oblong((a[0] + b[0]) * 0.5, (a[1] + b[1]) * 0.5, 34, 5, rad_to_deg(atan2(b[1] - a[1], b[0] - a[0]))), 17, s, 0.5)
		d.z("mark_white").patch([-30, 12, 0, -12, 16, 0, -18, -2, 0], 17, s, 0.6)
	for x in [-6, -178]:
		d.z("rubber").turn([x - 6, 18, x - 5, 26, x, 28.5, x + 5, 26, x + 6, 18], 0, 0, 34)
	d.z("alu").box(-160, -24, 18, 24, -8, 8, 1).rail(-160, -24, 23.6, 19, 5.4)
	d.z("polymer").solid([-172, -19, 2, -6, -19, 2, -4, -38, 8, -8, -86, 4, -42, -86, 4, -44, -42, 6, -80, -42, 4, -86, -56, 3, -116, -56, 5, -136, -38, 10, -172, -30, 8], -15, 15, 3.4)
	# spring guard
	var g := []
	for i in 25:
		var t := i / 24.0
		g.append(Vector3(lerpf(-46, -94, t), -58 - sin(t * PI) * 30, sin(t * TAU * 7) * 3.4))
	d.z("steel_bright").wire(g, 2.4, 3, 7)
	for s in [1.0, -1.0]:
		d.z("rubber").at(-25, -62, 0).solid(d.circ(0, 0, 12), 14 if s > 0 else -18.6, 18.6 if s > 0 else -14, 1.6).home()
		d.z("paint_yellow").at(-25, -62, 0).solid(d.circ(0, 0, 6), 18 if s > 0 else -19.6, 19.6 if s > 0 else -18, 0.6).home()
	d.z("steel_bright").move("kick_handle", "slide", Vector3(-1, 0, 0), 36, Vector3.ZERO, PULSE).box2(-168, -156, 8, 14, 15, 26, 1.4).still()
	d.z("alu").tube(0, 15.5, 16.4, 11.5)
	C.tail(d, -200, 17)
	C.slots(d, {"hw": 15, "rear": -200, "top": 29.2, "mag": [-25, -86], "trg": [-64, -32], "saf": [-96, -32], "port": [-119, 7], "port_z": 17, "chg": [-186, 14], "aux": [-150, -34], "rear_x": -150, "cut_x": -86, "rel": [-56, -28]})
	C.rail3(d, -140, -44, 29.2)

# Homing pistol: radar dish on the flank, forked antenna nose, scope-like eye with crosshair glow, drone-white shell.
static func rcv_seeker_pistol(d: Draw) -> void:
	d.z("polymer").loft([[-178, 0, 0, 14, 14, 2.4], [-150, 2, 0, 21, 18, 2.8], [-60, 1, 0, 21, 18, 3.0], [-20, -2, 0, 17, 16, 2.6], [4, -2, 0, 14, 14, 2.2]], 3, 6)
	d.z("hole").solid(Draw.oblong(-108, 6, 46, 11), 8, 18.6, 0.2).z("steel_bright").cx(-128, -92, 4.6, 6, 13.6, 0.6)
	# dish on the right front, swivels
	d.move("dish", "rotate", Vector3(0, 1, 0), 40, Vector3(-40, 6, 22), PULSE)
	d.z("mark_white").at(-40, 6, 20, -12, 24).turn_z([0, 0, 1, 6, 5, 13, 8, 16, 9.4, 16, 6.4, 12.4, 2.4, 5.4, 1.6, 0], 0, 0, 26).z("glow_red").cz(0, 0, 1, 12, 1.0, 0).ball(0, 0, 13, 2.4).home().still()
	d.z("steel_dark").cz(-40, 6, 14, 21, 4, 1)
	# eye on the left
	d.z("steel_dark").at(-44, 4, -17, 0, 180).turn_z([-2, 0, -2, 13, 6, 13, 7, 11, 5, 10, 4, 0], 0, 0, 28).z("glow_red").cz(0, 0, 3.6, 4.8, 4, 0.3).box(-9.4, -5, -0.6, 0.6, 3.8, 5, 0).box(5, 9.4, -0.6, 0.6, 3.8, 5, 0).box(-0.6, 0.6, 5, 9.4, 3.8, 5, 0).box(-0.6, 0.6, -9.4, -5, 3.8, 5, 0).home()
	# forked antennae
	for zz in [11, -11]:
		d.z("steel_bright").wire([Vector3(-20, -14, zz), Vector3(10, -20, zz * 1.4), Vector3(52, -22, zz * 1.5)], 1.6, 5).z("glow_red").ball(53, -22, zz * 1.5, 2.8)
	d.z("alu").box(-150, -30, 20, 26, -8, 8, 1.4).rail(-150, -30, 25.6, 19, 5.2)
	d.z("metal").loft([[-24, -14, -94, 20, 14, 3.0], [-27, -48, -92, 20, 14.5, 3.2], [-27, -86, -90, 20, 15, 3.6]], 3, 4)
	d.loft([[-98, -14, -98, 22, 13, 2.8], [-102, -56, -100, 17, 13.5, 3.0]], 3, 3)
	d.z("glow_red").box2(-34, -20, -80, -78, 13.4, 15.2, 0.2).box2(-34, -20, -74, -72, 13.4, 15.2, 0.2).box2(-34, -20, -68, -66, 13.4, 15.2, 0.2)
	d.z("polymer").strap([-42, -40, -50, -72, -72, -82, -92, -74, -100, -54], 11, 4, 5)
	d.z("alu").tube(2, 15.5, 14.4, 11)
	C.tail(d, -192, 16)
	C.slots(d, {"hw": 13.5, "rear": -192, "top": 31.2, "mag": [-27, -88], "trg": [-68, -30], "saf": [-98, -30], "port": [-108, 6], "port_z": 18.4, "chg": [-178, 15], "aux": [-140, -20], "rear_x": -140, "cut_x": -84, "grip": [-102, -55], "rel": [-58, -20]})
	C.rail3(d, -130, -48, 31.2)

# Transformer: interlocking armour panels that spread apart, visible joints and pistons, purple core.
static func rcv_morph_chassis(d: Draw) -> void:
	d.z("steel_dark").cx(-196, 6, 14, 0, 0, 1).z("glow_violet").cx(-150, -40, 14.6, 0, 0, 0)
	var spread := [[0.0, 0.0], [0.42, 0.0], [0.5, 1.0], [0.58, 0.0], [1.0, 0.0]]
	d.move("panel_rear", "slide", Vector3(-1, 0, 0), 10, Vector3.ZERO, spread)
	d.z("alu").solid([-200, -22, 3, -128, -22, 1, -116, -6, 1, -128, 10, 1, -120, 24, 1, -186, 24, 4, -200, 10, 5], -20, 20, 3.0, [], [Draw.grooves(-190, -150, 4, -14, 12, 4, 0, 2)[0], [[-172, -14, 2, -140, -14, 2, -134, -6, 1, -146, 12, 2, -172, 12, 2], 1.6, ""]], [[[-190, -14, 2, -140, -14, 2, -134, -6, 1, -146, 12, 2, -190, 12, 2], 1.6, ""]])
	d.move("panel_front", "slide", Vector3(1, 0, 0), 10, Vector3.ZERO, spread)
	d.z("alu").solid([-62, -22, 1, 4, -22, 3, 4, 12, 5, -8, 24, 3, -76, 24, 1, -84, 10, 1, -72, -6, 1], -20, 20, 3.0, [], [[[-52, -14, 2, -4, -14, 2, -4, 12, 3, -66, 12, 1, -60, -6, 1], 1.6, ""]], [[[-52, -14, 2, -4, -14, 2, -4, 12, 3, -66, 12, 1, -60, -6, 1], 1.6, ""]])
	d.move("panel_mid", "slide", Vector3(0, 1, 0), 5, Vector3.ZERO, spread)
	d.z("nickel").solid([-116, 16, 1, -88, 16, 1, -80, 26, 1, -88, 32, 2, -112, 32, 2, -122, 26, 1], -18, 18, 2.0).still()
	d.z("nickel").solid([-122, -22, 1, -68, -22, 1, -78, -6, 1, -108, -6, 1], -19, 19, 1.6)
	# pistons across the gap
	for s in [1.0, -1.0]:
		d.z("steel_bright").at(0, 0, 0).cx(-134, -66, 2.4, 5, 18.0 * s, 0.4).z("steel_dark").cx(-134, -108, 3.8, 5, 18.0 * s, 0.6)
		d.z("glow_violet").solid(d.circ(-94, -14, 3.6), 18.4 if s > 0 else -20.4, 20.4 if s > 0 else -18.4, 0.3)
	for p in [[-190, 18], [-10, -18], [-70, 18], [-130, -18]]:
		d.z("steel_dark").screw2(p[0], p[1], 20, 2.6, "hex", 1.0)
	d.z("polymer").solid([-198, -21, 1, 2, -21, 1, 2, -38, 5, -6, -46, 3, -8, -88, 2, -42, -88, 2, -44, -46, 5, -82, -44, 3, -88, -57, 2, -118, -57, 3, -132, -42, 5, -198, -36, 5], -16, 16, 2.4, [], [[[-36, -80, 1, -24, -80, 1, -14, -66, 1, -24, -52, 1, -36, -52, 1, -26, -66, 1], 1.4, "glow_violet"]], [[[-36, -80, 1, -24, -80, 1, -14, -66, 1, -24, -52, 1, -36, -52, 1, -26, -66, 1], 1.4, "glow_violet"]])
	d.strap([-43, -58, -46, -78, -56, -86, -84, -86, -94, -78, -97, -57], 11, 3.8, 3)
	d.z("alu").tube(4, 15.5, 16, 11.5)
	C.tail(d, -212, 18)
	C.slots(d, {"hw": 16, "rear": -212, "top": 24, "mag": [-25, -88], "trg": [-64, -33], "saf": [-94, -34], "port": [-94, 5], "port_z": 18, "chg": [-200, 17], "aux": [-164, -38], "rear_x": -164, "cut_x": -40, "rel": [-62, -30]})

# Two in one: a slim gun on the left and a fat shell gun on the right, each in its own shell, shared deck and selector dial.
static func rcv_split_fire_rig(d: Draw) -> void:
	# right: the shell side
	d.z("paint_orange").solid([-196, -22, 5, 4, -22, 5, 4, 22, 8, -184, 22, 8, -196, 10, 6], 2, 38, 5.0, [], [[[-140, -4, 4, -80, -4, 4, -80, 14, 4, -140, 14, 4], 8.0, "hole"]])
	d.z("brass").cx(-134, -92, 8.4, 5, 26, 0.8).z("paint_red").cx(-92, -84, 8.0, 5, 26, 0.6)
	# left: the slim side
	d.z("metal").solid([-178, -14, 2, -4, -14, 2, 2, 0, 4, -4, 14, 3, -168, 14, 3, -178, 4, 4], -32, -4, 3.0, [], [], Draw.grooves(-160, -30, 9, -8, 8, 6, 8, 2), 1.6)
	d.z("alu").solid([-186, 13, 2, -4, 13, 2, -8, 27, 3, -180, 27, 3], -22, 28, 2.4).z("steel_dark").box(-176, -20, 26, 29, -9, 9, 1)
	d.z("nickel").box(-8, 6, -20, 20, -34, 40, 3)
	d.z("steel_dark").tube(4, 16, 16, 12, 0, 20).z("steel_dark").tube(4, 16, 12.5, 9, 0, -18)
	# selector dial on the tail
	d.z("brass").move("dial", "rotate", Vector3(1, 0, 0), 90, Vector3(0, 0, 2), PULSE).knurl("x", 0, 2, -212, -196, 20, 26, 1.0, 1.4).still()
	d.z("polymer").solid([-190, -21, 1, 2, -21, 1, 2, -38, 6, -6, -46, 4, -8, -90, 2, -42, -90, 2, -44, -46, 6, -82, -44, 3, -88, -57, 2, -118, -57, 4, -134, -42, 8, -190, -36, 6], -16, 20, 3.0)
	C.guard(d, -42, -58, -97, -57, -88, 12, 4)
	d.z("mark_white").screw(-24, -58, 20, 1, 5, "plain", 1.0, "paint_orange").screw(-24, -72, 20, 1, 5, "plain", 1.0, "steel_bright")
	d.text("L", -24, -60, 16, -1, 8.0).text("R", -168, -4, 38, 1, 14)
	d.z("alu").box(-190, -170, -26, -14, -30, -14, 2)
	C.tail(d, -224, 17)
	C.slots(d, {"hw": 16, "rear": -224, "top": 29, "mag": [-25, -90], "trg": [-64, -33], "saf": [-96, -33], "port": [-110, 5], "port_z": 38, "bolt": -14, "chg": [-196, 20], "aux": [-160, -38], "rear_x": -160, "cut_x": -86, "rel": [-60, -30]})
	d.slot("fu_1", 5, 0, -18)
	d.slot("fu_2", 5, 0, 20)
	d.unit("feed_fu_1", -25, -90, -11).unit("feed_fu_2", -25, -90, 14)
	d.slot("bolt", -14, 0, -16, 0, 0, 0, Vector3(0.9, 0.8, 0.8))
	d.slot("module", -110, 0, -32, -90)

# Scrapyard frame: mismatched plates, pipe spine, wrong-size bolts, tape and cable ties; every face offers a mount.
static func rcv_scrap_rig(d: Draw) -> void:
	d.z("metal").cx(-196, 6, 14, 0, 0, 1).cx(-190, 0, 5, 20, 0, 1)
	d.z("paint_blue").at(0, 0, 0, 0, 0, 1.4).solid([-190, -20, 2, -120, -22, 2, -118, 16, 2, -186, 18, 2], 13, 17, 0.6).home()
	d.z("paint_yellow").at(0, 0, 0, 0, 0, -2.2).solid([-70, -22, 2, 0, -20, 2, -2, 16, 2, -74, 16, 2], 13.4, 17.4, 0.6, [d.circ(-36, -4, 9)]).home()
	d.z("copper").solid([-126, -20, 1, -62, -20, 1, -66, -6, 1, -122, -4, 1], 15.4, 18.4, 0.5)
	d.z("metal").at(0, 0, 0, 0, 0, 1.0).solid([-184, -20, 2, -70, -20, 2, -74, 16, 2, -184, 16, 2], -17, -13, 0.6, [Draw.oblong(-150, 0, 30, 8), Draw.oblong(-104, 0, 30, 8)]).home()
	d.z("wood").solid([-66, -20, 1, 2, -20, 1, 2, 14, 1, -66, 14, 1], -18, -12, 0.6)
	d.z("steel_bright").box(-112, -78, -3, 7, 12, 15, 0.6)
	for q in [[-180, 10, 17], [-128, 10, 17], [-180, -14, 17], [-64, 8, 17.4], [-8, 8, 17.4], [-8, -14, 17.4], [-116, -14, 18.4], [-70, -14, 18.4]]:
		d.z("steel_dark").screw(q[0], q[1], q[2], 1, 3.0 + (int(absf(q[0])) % 3) * 0.6, ["slot", "hex", "torx"][int(absf(q[0])) % 3], 1.6)
	for q in [[-60, 8], [-4, 8], [-4, -14], [-60, -14]]:
		d.z("steel_bright").screw(q[0], q[1], 18, -1, 2.6, "slot", 1.4)
	d.z("fabric").sec([-18.6, -23, 6, 18.6, -23, 6, 18.6, 22, 6, -18.6, 22, 6], -98, -84, 0.8).at(0, 0, 0, 2).sec([-19, -23.4, 6, 19, -23.4, 6, 19, 22.4, 6, -19, 22.4, 6], -92, -80, 0.8).home()
	d.z("paint_orange").sec([-18, -22, 5, 18, -22, 5, 18, 21, 5, -18, 21, 5], -150, -146, 0.6, [[-16.4, -20.4, 5, 16.4, -20.4, 5, 16.4, 19.4, 5, -16.4, 19.4, 5]])
	d.z("alu").rail(-180, -100, 22).rail(-70, -4, 22, 19, 5.6)
	d.at(0, -6, 17.6, 90).rail(-56, -8, 0, 18, 5.2).home().at(0, -4, -18, -90).rail(-56, -8, 0, 18, 5.2).home()
	d.z("metal").solid([-186, -20, 1, 4, -20, 1, 30, -24, 2, 30, -34, 2, -2, -38, 3, -6, -90, 1, -44, -90, 1, -44, -44, 3, -82, -42, 2, -88, -57, 1, -118, -57, 1, -124, -40, 2, -186, -32, 2], -15, 15, 1.4, [Draw.oblong(-150, -27, 30, 5, -3)])
	d.at(0, -34, 0, 180).z("alu").rail(-14, 28, 0, 18, 5).home()
	d.z("copper").wire([Vector3(-190, 14, -12), Vector3(-160, 26, -20), Vector3(-110, 18, -21), Vector3(-60, 24, -20), Vector3(-10, 14, -19)], 1.8, 6)
	d.z("steel_dark").strap([-44, -52, -46, -82, -92, -86, -96, -57], 13, 2.6, 1)
	d.z("steel_bright").move("door_bolt", "slide", Vector3(-1, 0, 0), 40, Vector3.ZERO, PULSE).cz(-94, 2, 10, 30, 3.4, 0.6).cz(-94, 2, 28, 32, 6, 1).still()
	d.text("NO. 7", -25, -70, 15, -1, 5.0, "paint_red")
	C.tail(d, -210, 17)
	C.slots(d, {"hw": 15, "rear": -210, "top": 27.6, "mag": [-25, -90], "trg": [-64, -32], "saf": [-96, -32], "port": [-95, 2], "port_z": 18, "chg": [-196, 16], "aux": [-160, -34], "rear_x": -166, "cut_x": -84, "rel": [-60, -28]})
	C.rail3(d, -146, -30, 27.6)
	d.slot("rail_side_r", -32, -6, 23, 90)
	d.slot("rail_side_l", -32, -4, -23.4, -90)
	d.slot("rail_under", 8, -39.4, 0, 180)
	d.slot("foregrip", 8, -39.4, 0, 180)
	d.slot("aux_2", -132, -38)
	d.slot("module", -130, 0, -18, -90)

# Dart gun: clear pressure cylinder on top, three spare darts with bright tails on the flank, vet-green shell.
static func rcv_tag_dart_gun(d: Draw) -> void:
	d.z("paint_green").solid([-190, -22, 5, 2, -22, 5, 6, -2, 8, 0, 14, 7, -180, 14, 8, -190, 2, 8], -16, 16, 4.0, [], [[[-146, -8, 4, -100, -8, 4, -100, 6, 4, -146, 6, 4], 6.0, "hole"]], [], 1.0)
	C.breech(d, -145, -101, 16, -1, 6.2)
	# pressure cylinder
	d.z("alu").turn([-186, 0, -186, 11, -182, 14, -168, 14, -168, 0], 26, 0, 28).turn([-44, 0, -44, 14, -28, 14, -20, 8, -14, 6, -14, 0], 26, 0, 28)
	d.z("glass").tube(-169, -43, 13.4, 12.4, 26).z("glow_green").cx(-166, -72, 9, 26, 0, 2)
	d.z("steel_bright").wire([Vector3(-16, 26, 0), Vector3(-4, 25, 0), Vector3(2, 18, 0), Vector3(2, 10, 0)], 2.4, 6)
	d.z("alu").box(-150, -60, 38, 44, -8, 8, 1.4).rail(-150, -60, 43.6, 18, 5.0)
	for x in [-146, -70]:
		d.z("alu").sec([-15.5, 10, 2, 15.5, 10, 2, 13, 40, 6, -13, 40, 6], x, x + 7, 0.8, [d.circ(0, 26, 13.4, 26)])
	# darts on the left
	for i in 3:
		var y := 6.0 - i * 9.0
		d.z("nickel").cx(-112, -72, 3.0, y, -19.4, 0.6).z("steel_bright").turn([-72, 1.6, -58, 0.5, -52, 0], y, -19.4, 10).z("paint_orange").turn([-128, 5.0, -122, 5.4, -112, 2.6, -112, 0, -128, 0], y, -19.4, 12)
	d.z("steel_dark").box(-104, -98, -18, 11, -23, -15, 1).box(-84, -78, -18, 11, -23, -15, 1)
	d.z("polymer").solid([-186, -21, 1, 0, -21, 1, -2, -38, 7, -8, -46, 4, -10, -88, 3, -42, -88, 3, -44, -46, 6, -82, -44, 3, -88, -57, 3, -118, -57, 5, -136, -40, 10, -186, -32, 8], -15, 15, 3.0)
	d.z("paint_green").side2(Draw.oblong(-26, -64, 22, 7), 14, 15.8, 0.3).side2(Draw.oblong(-26, -64, 22, 7, 90), 14, 15.8, 0.3)
	C.guard(d.z("polymer"), -42, -58, -97, -57, -88, 12, 4.4)
	d.move("pump_knob", "slide", Vector3(-1, 0, 0), 12, Vector3.ZERO, PULSE).z("brass").knurl("x", 26, 0, -200, -188, 10, 18, 0.8, 1.2).still()
	d.z("alu").tube(3, 15.5, 15.4, 11.5)
	C.tail(d, -202, 16.5)
	C.slots(d, {"hw": 15, "rear": -202, "top": 49, "mag": [-26, -88], "trg": [-64, -33], "saf": [-96, -33], "port": [-123, -1], "port_z": 16, "chg": [-190, 12], "aux": [-156, -36], "rear_x": -142, "cut_x": -86, "rel": [-58, -28]})
	C.rail3(d, -134, -76, 49)

# Lobber: a floating orb held inside three curved arms, orbit rings round it, deep violet glow, heavy tail block.
static func rcv_gravity_lobber(d: Draw) -> void:
	d.move("orb", "slide", Vector3(0, 1, 0), 3, Vector3.ZERO, PULSE).z("glow_violet").ball(-60, 0, 0, 15).still()
	d.move("orbit", "rotate", Vector3(1, 0, 0), 180, Vector3.ZERO, [[0.0, 0.0], [1.0, 1.0]])
	for t in [32.0, -32.0]:
		var ring := []
		for i in 29:
			var a := TAU * i / 28.0
			ring.append(Vector3(-60 + sin(a) * sin(deg_to_rad(t)) * 22, cos(a) * 22, sin(a) * cos(deg_to_rad(t)) * 22))
		d.z("nickel").wire(ring, 1.3, 2, 6)
	d.still()
	for a in 3:
		d.at(0, 0, 0, a * 120.0)
		d.z("polymer").solid([-112, 8, 3, -100, 16, 8, -78, 27, 14, -42, 27, 14, -20, 16, 8, -8, 8, 3, -8, 18, 3, -18, 26, 10, -44, 36, 14, -76, 36, 14, -104, 26, 10, -112, 20, 3], -7, 7, 2.0).home()
	d.z("polymer").loft([[-196, 0, 0, 16, 16, 2.6], [-172, 0, 0, 24, 22, 3.0], [-126, 0, 0, 24, 22, 3.0], [-108, 0, 0, 19, 19, 2.2]], 2, 4)
	d.z("steel_dark").turn([-110, 0, -110, 16, -104, 13, -96, 8, -96, 0], 0, 0, 28).turn([-24, 0, -24, 8, -16, 13, -10, 18, 4, 18, 4, 0], 0, 0, 28)
	d.z("hole").solid(Draw.oblong(-150, 2, 34, 12), 12, 22.8, 0.2).z("steel_bright").cx(-164, -138, 5, 2, 17.0, 0.6)
	for i in 3:
		d.z("glow_violet").box(-168 + i * 14, -160 + i * 14, 5, 7.4, -23.0, -21.6, 0.2)
	d.z("alu").solid([-188, 22, 2, -8, 34, 2, -8, 41, 2, -188, 41, 2], -8, 8, 1.6, [[-176, 28, 2, -90, 33, 2, -90, 36, 1, -176, 36, 1]]).rail(-186, -10, 40.6, 18, 5.2)
	d.z("polymer").solid([-190, -18, 3, -112, -18, 3, -96, -36, 6, -18, -36, 6, -2, -18, 4, 4, -30, 6, -8, -46, 5, -10, -88, 3, -42, -88, 3, -44, -50, 6, -82, -46, 3, -88, -57, 3, -118, -57, 5, -140, -40, 10, -190, -32, 8], -14.5, 14.5, 3.0)
	d.z("glow_violet").side2(Draw.oblong(-26, -66, 26, 2.6, 90), 13.4, 15.2, 0.2).side2(Draw.oblong(-26, -66, 14, 2.6, 0), 13.4, 15.2, 0.2)
	C.guard(d.z("polymer"), -42, -60, -97, -57, -90, 12, 4.4)
	d.z("steel_dark").tube(4, 15.5, 17, 11.5)
	C.tail(d, -208, 18)
	C.slots(d, {"hw": 14.5, "rear": -208, "top": 46.2, "mag": [-26, -88], "trg": [-64, -34], "saf": [-98, -40], "port": [-150, 2], "port_z": 22, "chg": [-196, 18], "aux": [-164, -34], "rear_x": -168, "cut_x": -96, "rel": [-60, -40]})
	C.rail3(d, -156, -30, 46.2)
