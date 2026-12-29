extends RefCounted
## Revolver frames. Origin is the front of the frame on the bore line, where the barrel screws in. The cylinder is the feed
## part: it hangs in the frame window around (-27, -12), so the window is always drawn open.

const HAMMER := [[0.0, 0.0], [0.05, 0.0], [0.09, 1.0], [0.3, 1.0], [0.6, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, hw: float, top: float, o := {}) -> void:
	d.slot("fu_1", 0, 0)
	d.unit("feed", o.get("cyl_x", -27.0), o.get("cyl_y", -12.0), 0, 0, Vector3.ONE * o.get("cyl", 1.0))
	d.slot("trigger_group", o.get("trg_x", -44.0), o.get("trg_y", -33.0), 0, 0, 0, 0, Vector3.ONE * 0.85)
	d.slot("selector", o.get("saf_x", -72.0), o.get("saf_y", -24.0), -hw, 0, 0, 0, Vector3(0.6, 0.6, (hw * 2 + 3) / 42.0))
	d.slot("spring", -80, -60, 0, 0, 0, 70, Vector3.ONE * 0.6)
	d.slot("sight_rear", o.get("rear_x", -56.0), top, 0, 0, 0, 0, Vector3.ONE * 0.5)
	d.slot("optic_cut", o.get("cut_x", -30.0), top, 0, 0, 0, 0, Vector3.ONE * 0.8)
	d.slot("aux_1", o.get("aux_x", -112.0), o.get("aux_y", -112.0), 0, 0, 0, 0, Vector3.ONE * 0.6)
	d.slot("grip", o.get("grip_x", -78.0), o.get("grip_y", -34.0))

## Hammer with its spur, swinging about its pivot. `size` scales the spur.
static func _hammer(d: Draw, x: float, y: float, w: float, size := 1.0) -> void:
	d.unit("pin", x, y, 0, 0, Vector3.ONE * 1.15)
	d.z("steel_bright").move("hammer", "rotate", Vector3(0, 0, 1), -38, Vector3(x, y, 0), HAMMER)
	d.body([x - 5, y - 4, 3, x + 5, y - 4, 3, x + 8, y + 22, 2, x + 6, y + 30, 1, x - 1, y + 30, 2, x - 9 * size, y + 33 * size, 3, x - 20 * size, y + 31 * size, 2, x - 19 * size, y + 28 * size, 1, x - 9, y + 25, 5, x - 5, y + 12, 4], w, 1.0)
	for i in 5:
		d.z("steel_dark").box(x - 18 * size + i * 2.2, x - 17 * size + i * 2.2, y + 30.4 * size + i * 0.35, y + 31.6 * size + i * 0.35, -w * 0.5, w * 0.5, 0.2)
	d.still()

# Heavy square-shouldered frame, full underlug, smooth walnut service grips.
static func rcv_marshal_wheelgun(d: Draw) -> void:
	var win := [-49, -33, 2, -4, -33, 2, -4, 8.5, 2, -49, 8.5, 2]
	d.z("metal").body([0, -34, 3, 0, 15, 2.5, -58, 15, 2, -70, 9, 5, -76, -6, 8, -88, -14, 5, -92, -20, 3, -84, -30, 8, -92, -62, 20, -108, -108, 4, -78, -112, 4, -64, -72, 14, -62, -44, 6, -52, -40, 3, -10, -40, 4], 20, 2.2, [], 1.0, "", [win])
	d.side2([-49, -36, 3, -49, 6, 6, -56, 10, 5, -66, 4, 8, -68, -24, 8, -60, -36, 4], 9.5, 14.5, 2.4, [[-52.5, -30, 1.5, -50.5, -30, 1, -50.5, 0, 1, -52.5, 0, 1]], 0.6)
	d.own("grip")
	d.z("wood").side2([-68, -36, 10, -72, -56, 24, -73, -70, 14, -86, -113, 7, -112, -109, 7, -98, -66, 18, -90, -38, 9, -82, -32, 5], 9.8, 17.5, 4.5)
	d.z("brass").screw2(-87, -72, 17.4, 4.0, "slot", 0.6, "brass")
	d.still()
	d.z("metal").strap([-8, -39, -9, -52, -16, -64, -34, -69, -52, -64, -60, -52, -62, -42], 10, 4.0, 5)
	_hammer(d, -66, -20, 7.5)
	d.z("steel_dark").side2([-58, -8, 2, -44, -8, 2, -44, -3, 2, -56, 2, 2], 14, 16.4, 0.7)
	d.screw2(-12, -28, 9.8, 2.4, "slot", 0.5).screw2(-60, -28, 14.2, 2.4, "slot", 0.4).screw2(-56, 9, 9.8, 2.0, "slot", 0.4)
	d.z("steel_dark").box(-54, -4, 14.6, 15.8, -4.5, 4.5, 0.4)
	d.cx(-6, 6, 3.0, -12).tube(-3, 1.4, 12.5, 8.0, 0, 0, 0.4)
	d.text("MARSHAL", -28, 10.2, 10, -1, 2.8).text(".MAG", -28, -38, 10, 1, 2.6)
	_slots(d, 14.5, 15.8, {"cyl": 1.0})

# Pocket snub: shrouded hammer hump, round soft frame, short rubber boot grip.
static func rcv_snub_wheel(d: Draw) -> void:
	var win := [-48, -32, 3, -4, -32, 3, -4, 8, 3, -48, 8, 3]
	d.z("alu").body([0, -31, 5, 0, 12, 4, -50, 14, 5, -62, 20, 9, -78, 14, 12, -86, -8, 12, -88, -20, 6, -76, -30, 12, -72, -46, 6, -60, -46, 6, -50, -38, 5, -10, -38, 5], 19, 4.0, [], 1.0, "", [win])
	d.side2([-49, -34, 5, -49, 8, 6, -58, 12, 8, -72, 6, 10, -76, -18, 12, -62, -36, 8], 9, 13.5, 3.4)
	_hammer(d, -72, -14, 4.2, 0.35)
	d.own("grip")
	d.z("rubber").loft([[-70, -24, -100, 13, 12, 2.6], [-76, -46, -104, 16, 15, 2.4], [-82, -66, -108, 17, 15.5, 2.4], [-88, -84, -110, 18, 14, 2.6]], 5, 4)
	for i in 5:
		d.at(-76 - i * 2.3, -44 - i * 8.0, 0, 0, 0, -106).loft([[-1.4, 0, 0, 17.4, 16.2, 2.4], [1.4, 0, 0, 17.4, 16.2, 2.4]], 0.7, 1).home()
	d.still()
	d.z("alu").strap([-9, -37, -10, -48, -18, -58, -34, -61, -50, -57, -60, -46], 10, 3.6, 5)
	d.z("steel_dark").side2([-58, -10, 3, -46, -10, 3, -46, -4, 3, -58, -3, 3], 13, 15.6, 1.2)
	d.screw2(-12, -27, 9.4, 2.0, "slot", 0.3).screw2(-60, -24, 13.2, 2.0, "slot", 0.4).tube(-2, 1.4, 11.5, 7.5)
	d.text("SNUB", -28, 8.6, 9.5, -1, 2.8)
	_slots(d, 13.5, 13, {"saf_y": -20, "saf_x": -66, "aux_x": -96, "aux_y": -88, "grip_x": -74, "grip_y": -26, "cyl": 0.95, "rear_x": -52})

# Marksman wheel gun: a rail bridge over the top strap, ventilated, with an adjustable orthopaedic grip.
static func rcv_long_wheel(d: Draw) -> void:
	var win := [-49, -33, 1.5, -4, -33, 1.5, -4, 8.5, 1.5, -49, 8.5, 1.5]
	d.z("metal").body([6, -36, 2, 6, 13, 2, -58, 13, 3, -72, 5, 6, -82, -12, 6, -94, -18, 3, -86, -28, 8, -80, -60, 12, -62, -60, 5, -60, -44, 5, -50, -39, 3, 0, -41, 3], 18, 1.6, [], 1.0, "", [win])
	d.side2([-49, -36, 2, -49, 9, 2, -62, 9, 3, -72, -4, 6, -72, -26, 6, -62, -36, 3], 8.5, 13.5, 1.2, Draw.grooves(-68, -54, 3, -30, -8, 2.0, 0, 0.8), 1.0)
	d.z("alu")
	for x in [-54, -30, -6]:
		d.box(x - 5, x + 5, 12, 20, -5, 5, 1)
	d.box(-68, 52, 19, 23, -8, 8, 1).rail(-68, 52, 22.6, 20, 5.2)
	d.own("grip")
	d.z("wood").loft([[-72, -22, -100, 14, 13, 2.6], [-78, -46, -106, 18, 17, 2.3], [-87, -76, -108, 18, 17, 2.3], [-98, -110, -110, 24, 18, 2.8]], 4, 5).skin_checker(0.22, 0.72, 40, 2.6)
	d.solid([-66, -96, 6, -122, -88, 10, -124, -102, 6, -70, -116, 8], -24, 14, 5.0)
	d.z("brass").cz(-88, -104, -25, -23, 5, 0.8).still()
	_hammer(d, -68, -18, 6.5, 1.15)
	d.z("metal").strap([-6, -40, -7, -54, -14, -65, -34, -69, -52, -64, -60, -52, -61, -44], 9, 3.6, 5)
	d.z("steel_dark").side2([-60, -7, 1, -46, -7, 1, -46, -2, 1, -60, -1, 1], 13, 15.4, 0.6).tube(4, 7.4, 11.8, 7.5).cx(-6, 10, 3.0, -12)
	d.screw2(-10, -27, 9, 2.0, "torx", 0.4).screw2(-58, 11, 9, 2.0, "torx", 0.4)
	d.text("LONG WHEEL", -28, -37.4, 9, -1, 2.6)
	_slots(d, 13.5, 13, {"rear_x": -44, "cut_x": -20, "aux_x": 30, "aux_y": 19})
	d.slot("sight_rear", -60, 27.8, 0, 0, 0, 0, Vector3.ONE * 0.5)
	d.slot("aux_1", -28, -41, 0, 0, 0, 0, Vector3.ONE * 0.5)
	for i in 3:
		d.slot("rail_top_%d" % (i + 1), -50 + i * 42, 27.8, 0, 0, 0, 0, Vector3.ONE * 0.85)

# Duelist: slim single-action frame, tall fanning spur, plow-handle ivory grip, open top with a thin strap.
static func rcv_fan_hammer_duelist(d: Draw) -> void:
	var win := [-49, -33, 1.5, -3, -33, 1.5, -3, 8, 1.5, -49, 8, 1.5]
	d.z("nickel").body([0, -35, 4, 0, 11.5, 1.5, -50, 11.5, 1.5, -60, 8, 4, -66, -14, 6, -76, -22, 4, -84, -38, 24, -100, -88, 10, -92, -100, 6, -74, -98, 6, -70, -64, 24, -60, -44, 8, -50, -39, 3, -8, -39, 4], 17, 2.0, [], 1.0, "", [win])
	d.side2([-49, -36, 2, -49, 9, 2, -58, 8, 3, -64, -8, 6, -68, -34, 8, -58, -38, 3], 8, 15.0, 2.2)
	d.own("grip")
	d.z("ivory").side2([-68, -36, 8, -78, -34, 4, -85, -48, 20, -98, -88, 9, -91, -98, 6, -76, -96, 6, -72, -66, 20, -64, -46, 6], 8.2, 15.5, 4.0)
	d.z("brass").screw2(-83, -72, 15.4, 3.4, "slot", 0.4, "brass")
	d.still()
	_hammer(d, -64, -20, 8.0, 1.5)
	d.z("nickel").strap([-12, -38, -13, -50, -22, -60, -36, -61, -48, -55, -53, -42], 9, 3.4, 5)
	# loading gate on the right, ejector rod along the lower right
	d.z("nickel").solid([-60, -30, 4, -50, -32, 3, -50, 2, 4, -57, 4, 4, -62, -8, 4], 14.6, 18.0, 1.4)
	d.z("steel_dark").cx(-2, 12, 3.4, -21, 9, 0.6).screw2(-42, -36, 8.6, 1.8, "slot", 0.4).screw2(-26, -36, 8.6, 1.8, "slot", 0.4).cz(-54, -12, 17.8, 18.8, 2.0, 0.3)
	d.tube(-2, 1.4, 11.4, 7.6)
	for s in [1.0, -1.0]:
		d.wire([Vector3(-46, 9.8, 8.6 * s), Vector3(-36, 10.6, 8.6 * s), Vector3(-28, 9.2, 8.6 * s), Vector3(-18, 10.6, 8.6 * s), Vector3(-8, 9.6, 8.6 * s)], 0.45, 4, 5)
	_slots(d, 15, 11.5, {"aux_x": -86, "aux_y": -99, "saf_x": -58, "saf_y": -26, "rear_x": -52})

# Top-break: hinge at the front, stirrup latch at the back of the strap, stepped barrel yoke, round-butt grip.
static func rcv_top_break_quickload(d: Draw) -> void:
	d.z("metal").body([2, -46, 8, 6, -34, 5, -2, -31, 2, -49, -31, 2, -50, 4, 2, -60, 8, 5, -72, -4, 8, -80, -18, 6, -92, -28, 5, -84, -38, 10, -88, -60, 8, -66, -62, 6, -60, -44, 6, -50, -39, 3, -20, -40, 4, -10, -46, 6], 19, 2.2)
	d.side2([-50, -36, 3, -50, 4, 4, -58, 6, 4, -68, -6, 8, -70, -28, 8, -60, -37, 4], 9, 14.5, 2.4)
	d.move("break_top", "rotate", Vector3(0, 0, 1), -1.2, Vector3(0, -40, 0), HAMMER)
	d.solid([12, -44, 5, 14, 10, 6, 6, 15, 3, -56, 15, 2, -56, 9, 2, -4, 9, 2, -4, -36, 4, -8, -44, 5], -8.5, 8.5, 1.8)
	d.still().z("steel_dark").cz(0, -40, -12, 12, 4.6, 0.8).screw2(0, -40, 11.6, 3.4, "slot", 0.4)
	# stirrup latch over the frame
	d.z("steel_bright").solid([-62, 0, 2, -52, 0, 2, -50, 18, 3, -54, 21, 3, -62, 16, 4], 8.8, 11.4, 0.6).solid([-62, 0, 2, -52, 0, 2, -50, 18, 3, -54, 21, 3, -62, 16, 4], -11.4, -8.8, 0.6)
	d.box(-60, -51, 15, 20.5, -11, 11, 1.4)
	d.own("grip")
	d.z("wood").loft([[-74, -30, -102, 14, 13, 2.4], [-80, -52, -106, 17, 16.5, 2.2], [-87, -76, -110, 19, 17, 2.2], [-94, -96, -112, 17, 15, 2.2]], 7, 5)
	d.z("brass").screw2(-84, -66, 16.4, 3.0, "slot", 0.5, "brass")
	d.still()
	d.z("brass").tube(12, 15.0, 12, 8, 0, 0, 0.6)
	_hammer(d, -68, -16, 6.5, 0.9)
	d.z("metal").strap([-14, -43, -16, -56, -26, -66, -42, -67, -56, -60, -63, -46], 10, 3.6, 5)
	d.z("steel_dark").cx(-46, -2, 2.6, -12)
	d.text("QUICKLOAD", -30, 10.4, 8.5, -1, 2.8)
	_slots(d, 14.5, 15, {"rear_x": -40, "cut_x": -20, "aux_x": -98, "aux_y": -100, "saf_x": -62, "saf_y": -28})
	d.slot("fu_1", 12, 0)

# Thunder: enormous stepped frame, twin top ribs, drilled hammer, two-finger-wide guard and slab grips with a steel butt.
static func rcv_thunder_wheel(d: Draw) -> void:
	var win := [-58, -40, 2, -5, -40, 2, -5, 11, 2, -58, 11, 2]
	d.z("metal").body([4, -50, 3, 10, -20, 2, 10, 20, 3, -66, 20, 3, -78, 12, 4, -84, -6, 6, -98, -14, 6, -104, -24, 4, -92, -34, 10, -112, -120, 4, -74, -126, 4, -72, -70, 12, -70, -52, 6, -60, -47, 3, -8, -50, 3], 25, 2.6, [[[-64, 14, 1, 4, 14, 1, 4, 17, 1, -64, 17, 1], 1.0, "hole"]], 1.0, "", [win])
	d.side2([-58, -44, 3, -58, 8, 3, -68, 12, 4, -80, 0, 8, -80, -32, 8, -70, -44, 4], 12, 19.0, 2.6, [[[-75, -30, 2, -62, -36, 2, -62, -26, 2, -75, -20, 2], 1.0, "hole"]])
	d.z("steel_dark").box(-66, 8, 19.6, 22.4, 4, 7.4, 0.5).box(-66, 8, 19.6, 22.4, -7.4, -4, 0.5)
	d.own("grip")
	d.z("polymer").side2([-80, -36, 6, -78, -72, 8, -80, -114, 3, -106, -110, 3, -94, -58, 14, -90, -38, 6], 12.2, 19.5, 2.4, Draw.grooves(-102, -84, 3, -104, -52, 3.4, 10, 1.0), 1.4)
	d.z("steel_bright").solid([-75, -114, 1, -110, -109, 1, -113, -121, 3, -75, -127, 3], -14.5, 14.5, 2.0)
	d.still()
	d.unit("pin", -78, -22, 0, 0, Vector3.ONE * 1.15)
	d.move("hammer", "rotate", Vector3(0, 0, 1), -38, Vector3(-78, -22, 0), HAMMER)
	d.body([-84, -26, 3, -72, -26, 3, -68, 6, 2, -70, 16, 2, -80, 17, 3, -100, 24, 4, -108, 20, 2, -92, 11, 6, -86, -4, 5], 10, 1.8, [], 1, "", [d.circ(-78, 2, 3.2, 12), d.circ(-78.5, -8, 2.6, 12), d.circ(-84, 11.5, 2.4, 10)]).still()
	d.z("metal").strap([-8, -50, -10, -66, -20, -80, -42, -84, -62, -78, -72, -64, -73, -52], 14, 4.6, 5)
	d.z("steel_dark").side2([-68, -10, 2, -52, -10, 2, -52, -3, 2, -68, 0, 2], 18.6, 21.6, 0.8).tube(8, 11.4, 15.0, 9.5).cx(-8, 14, 3.8, -15)
	d.screw2(-12, -32, 12.4, 3.0, "hex", 0.6).screw2(-64, -40, 18.8, 2.4, "hex", 0.5)
	d.text("THUNDER", -30, -47, 12.5, -1, 4.6)
	_slots(d, 19, 22.4, {"cyl": 1.18, "cyl_x": -31, "cyl_y": -14.5, "trg_x": -52, "trg_y": -42, "saf_x": -82, "saf_y": -28, "rear_x": -56, "cut_x": -28, "aux_x": -30, "aux_y": -50, "grip_x": -88, "grip_y": -42})
	d.slot("fu_1", 10, 0)
	d.slot("trigger_group", -52, -42)

# Carousel: a second loaded cylinder rides behind the first on a swinging carrier, with an index ring between them.
static func rcv_carousel_revolver(d: Draw) -> void:
	var w1 := [-48, -33, 2, -4, -33, 2, -4, 8.5, 2, -48, 8.5, 2]
	var w2 := [-104, -33, 2, -60, -33, 2, -60, 8.5, 2, -104, 8.5, 2]
	d.z("metal").body([0, -35, 3, 0, 14, 2, -110, 14, 2, -122, 6, 6, -128, -10, 6, -144, -18, 4, -134, -30, 8, -142, -62, 8, -118, -64, 5, -114, -44, 5, -100, -39, 3, -6, -40, 3], 19, 2.0, [], 1.0, "", [w1, w2])
	d.side2([-49, -35, 2, -49, 6, 3, -59, 6, 3, -59, -35, 2], 9, 13.5, 1.6).side2([-105, -35, 2, -105, 6, 3, -116, 4, 6, -124, -14, 8, -118, -36, 5], 9, 14, 2.0)
	# spare cylinder with rounds, turning
	d.z("steel_bright").move("spare_cylinder", "rotate", Vector3(1, 0, 0), 60, Vector3(0, -12, 0), HAMMER)
	d.turn([-100, 0, -100, 18, -99, 19, -65, 19, -64, 18, -64, 0], -12, 0, 30)
	for i in 6:
		var a := TAU * i / 6.0
		d.z("brass").cx(-101.4, -99, 5.2, -12 + sin(a) * 12, cos(a) * 12, 0.3)
		d.z("hole").cx(-64.2, -63.8, 5.0, -12 + sin(a) * 12, cos(a) * 12, 0)
		var a2 := a + TAU / 12.0
		d.z("steel_dark").cx(-92, -68, 3.4, -12 + sin(a2) * 18.4, cos(a2) * 18.4, 1)
	d.still().z("brass").knurl("x", -12, 0, -57, -51, 21.0, 30, 0.9, 0.8)
	d.z("steel_dark").cx(-108, -2, 2.8, -12).cx(-104, 2, 2.4, -36, 0, 0.4)
	d.box2(-112, -50, 9.4, 12.6, 9, 11.2, 0.6)
	d.z("metal").body([-122, -40, 4, -126, -60, 8, -138, -106, 4, -164, -102, 4, -148, -56, 14, -140, -34, 6], 12, 1.0)
	d.own("grip")
	d.z("wood").side2([-122, -34, 8, -122, -58, 16, -136, -104, 7, -162, -100, 8, -148, -56, 16, -140, -34, 6], 4, 15.5, 4.5)
	d.z("brass").screw2(-141, -72, 15.4, 3.4, "slot", 0.5, "brass")
	d.still()
	_hammer(d, -120, -14, 7.0, 1.0)
	d.z("metal").strap([-68, -39, -69, -52, -77, -63, -94, -67, -108, -62, -115, -52, -116, -42], 10, 3.8, 5)
	d.z("steel_dark").tube(-2, 1.4, 12, 7.8)
	d.text("CAROUSEL", -26, 9.6, 9.6, -1, 2.8)
	_slots(d, 14, 14, {"trg_x": -98, "trg_y": -33, "saf_x": -122, "saf_y": -24, "rear_x": -108, "cut_x": -54, "aux_x": -146, "aux_y": -106, "grip_x": -134, "grip_y": -36})

# Convertible: skeleton frame with a knurled quick-change pin, caliber plates on both sides and a storage loop in the grip.
static func rcv_convertible_wheel(d: Draw) -> void:
	var win := [-52, -36, 1.5, -4, -36, 1.5, -4, 9.5, 1.5, -52, 9.5, 1.5]
	d.z("alu").body([4, -42, 5, 4, 15, 3, -56, 15, 2, -70, 8, 5, -76, -8, 8, -92, -18, 4, -84, -30, 8, -106, -112, 6, -68, -118, 6, -62, -46, 6, -52, -42, 3, -6, -44, 3], 21, 2.2, [], 1.0, "", [win, [-74, -48, 5, -84, -48, 5, -98, -106, 4, -76, -110, 4]])
	d.own("grip")
	d.z("polymer").solid([-60, -48, 5, -73, -46, 3, -75, -112, 4, -67, -116, 4, -64, -80, 14], -14.5, 14.5, 3.0).solid([-84, -34, 5, -82, -46, 4, -98, -108, 3, -108, -110, 4, -94, -54, 14], -14.5, 14.5, 3.0)
	d.still()
	d.z("alu").side2([-52, -39, 2, -52, 9, 3, -62, 9, 5, -72, -4, 8, -72, -30, 8, -62, -39, 3], 10, 15, 1.8, [[[-68, -26, 2, -55, -26, 2, -55, 2, 2, -62, 4, 2, -68, -4, 2], 1.0, "steel_dark"]])
	d.text("P", -61.5, -8, 14.1, -1, 5.0).text("M", -61.5, -18, 14.1, -1, 5.0, "glow_red").text("P", -61.5, -8, 14.1, 1, 5.0).text("M", -61.5, -18, 14.1, 1, 5.0, "glow_red")
	d.z("brass").cx(4, 9, 6.0, -13, 0, 0.8).knurl("x", -13, 0, 9, 17, 6.6, 18, 0.8, 1.0)
	d.z("steel_dark").cx(-54, 4, 3.0, -13).tube(2, 5.4, 12.2, 8)
	d.z("steel_bright").move("release", "slide", Vector3(0, 0, 1), 3, Vector3.ZERO, HAMMER).cz(-1, -30, -14, 14, 4.0, 0.8).still()
	_hammer(d, -70, -18, 7.0, 0.8)
	d.z("alu").strap([-6, -43, -7, -58, -15, -69, -34, -73, -52, -68, -60, -58, -61, -46], 12, 4.0, 5)
	d.text("CONVERT", -28, 11, 10.5, -1, 2.8)
	_slots(d, 15, 15, {"cyl": 1.05, "cyl_x": -28, "cyl_y": -13, "aux_x": -88, "aux_y": -115, "saf_x": -66, "saf_y": -33, "trg_y": -36, "grip_x": -76, "grip_y": -36})
	d.slot("fu_1", 4, 0)

# Magpie: a stretched two-tone frame whose window takes a cylinder as long as a shell, white side plate and pearl grip.
static func rcv_magpie_twobore(d: Draw) -> void:
	var win := [-72, -36, 2, -4, -36, 2, -4, 10, 2, -72, 10, 2]
	d.z("steel_dark").body([2, -40, 4, 6, -20, 2, 6, 17, 3, -80, 17, 2, -92, 10, 5, -98, -6, 8, -110, -14, 5, -116, -21, 3, -106, -31, 8, -114, -64, 20, -130, -110, 4, -100, -114, 4, -86, -74, 14, -84, -48, 6, -74, -43, 3, -6, -43, 4], 22, 2.4, [], 1.0, "", [win])
	d.z("nickel").side2([-72, -39, 3, -72, 8, 6, -80, 12, 5, -90, 4, 8, -92, -26, 8, -83, -40, 4], 10.5, 16, 2.4, [[[-88, -24, 2, -77, -34, 2, -77, -26, 2, -88, -14, 2], 1.0, "steel_dark"]])
	d.box(-70, 2, 16.4, 19.6, -5, 5, 0.8)
	for i in 9:
		d.z("steel_dark").box(-66 + i * 7.4, -62.6 + i * 7.4, 19.0, 19.9, -4.4, 4.4, 0.2)
	d.own("grip")
	d.z("ivory").side2([-90, -40, 10, -94, -60, 24, -95, -74, 14, -108, -115, 7, -134, -111, 7, -120, -70, 18, -112, -42, 9, -104, -36, 5], 10.4, 18.5, 4.5)
	d.z("steel_dark").screw2(-109, -76, 18.4, 4.0, "slot", 0.6, "steel_dark")
	d.still()
	d.z("steel_dark").strap([-26, -42, -28, -55, -36, -68, -54, -73, -72, -68, -81, -56, -83, -45], 11, 4.2, 5)
	_hammer(d, -88, -20, 7.5, 1.1)
	d.z("steel_dark").side2([-80, -9, 2, -66, -9, 2, -66, -3, 2, -78, 2, 2], 15.4, 18.0, 0.7).cx(-76, 6, 3.2, -14).tube(4, 8.4, 14, 9.4, 0, 0, 0.5)
	d.screw2(-16, -31, 10.8, 2.6, "slot", 0.5).screw2(-82, -32, 15.8, 2.6, "slot", 0.4)
	d.text("MAGPIE", -38, 11.2, 11, -1, 3.2).text("TWO BORE", -38, -40, 11, 1, 2.6)
	_slots(d, 15.5, 19.6, {"cyl": 1.06, "cyl_x": -38, "cyl_y": -14, "trg_x": -64, "trg_y": -36, "saf_x": -94, "saf_y": -27, "rear_x": -76, "cut_x": -44, "aux_x": -134, "aux_y": -114, "grip_x": -100, "grip_y": -38})
	d.slot("fu_1", 6, 0)
