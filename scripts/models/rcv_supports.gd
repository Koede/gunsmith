extends RefCounted
## Support gun receivers. Belt feeds seat at the left mouth of the feed tray and hang down from it; box-fed guns take the
## magazine below. See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")
const COCK := [[0.0, 0.0], [0.08, 0.0], [0.35, 1.0], [0.45, 1.0], [0.8, 0.0], [1.0, 0.0]]
const COVER := [[0.0, 0.0], [0.1, 0.0], [0.2, 1.0], [0.3, 0.0], [0.6, 1.0], [0.8, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, o: Dictionary) -> void:
	C.slots(d, o)
	if o.has("belt"):
		var f: Array = o["belt"]
		d.unit("feed", f[0], f[1], f[2])

# Riveted box gun: hinged feed cover with ribs, long side rails, carrying handle.
static func rcv_siege_belt_rifle(d: Draw) -> void:
	d.z("metal").solid([-286, -44, 3, 18, -44, 3, 18, 14, 3, -286, 14, 3], -27, 27, 1.6, [],
		[[[-196, -8, 3, -112, -8, 3, -112, 8, 3, -196, 8, 3], 8.0, "hole"], [[-272, -26, 2, -8, -26, 2, -8, -18, 2, -272, -18, 2], 1.4, "hole"]],
		[[[-120, -6, 2, -50, -6, 2, -50, 12, 2, -120, 12, 2], 5.0, "hole"], [[-272, -36, 3, -140, -36, 3, -140, 4, 3, -272, 4, 3], 0.8, ""]])
	for i in 15:
		d.screw2(-280 + i * 21, -40, 27, 2.2, "pin", 1.0, "metal")
	for i in 7:
		d.screw(-280 + i * 25, 10, 27, -1, 2.2, "pin", 1.0, "metal")
	C.breech(d, -195, -113, 27, 0, 7.5)
	# feed cover
	d.z("metal").move("feed_cover", "rotate", Vector3(0, 0, 1), 1.2, Vector3(10, 18, 0), COVER)
	d.solid([-186, 14, 1, 6, 14, 1, 14, 22, 4, 4, 36, 6, -150, 40, 8, -186, 26, 4], -25, 25, 3.0, [], Draw.grooves(-150, -10, 6, 20, 30, 12, 4, 2), Draw.grooves(-150, -10, 6, 20, 30, 12, 4, 2), 1.2)
	d.still().z("steel_dark").cz(10, 18, -29, 29, 4.2, 0.8).box(-196, -184, 16, 30, -10, 10, 1.5)
	d.z("alu").rail(-140, -30, 38, 21, 5.6)
	# feed tray lip on the left, link chute on the right
	d.z("steel_bright").box(-118, -52, 8, 11, -40, -26, 0.8)
	d.z("steel_dark").solid([-116, -6, 2, -60, -6, 2, -56, 6, 2, -112, 6, 2], 26, 32, 1.4, [], [[-110, -3, 1, -66, -3, 1, -63, 3, 1, -107, 3, 1]], [], 4, "hole")
	# charging handle in its slot
	d.z("steel_bright").move("cocking_handle", "slide", Vector3(-1, 0, 0), 120, Vector3.ZERO, COCK).box(-40, -18, -26, -18, 24, 34, 1).cz(-30, -22, 33, 58, 5.0, 1.6).still()
	# carrying handle, folded to the right: upright it would stand in front of the sights
	d.at(0, 36, 0, 68).z("steel_dark").strap([-14, -2, -12, 26, -20, 42, -34, 46], 9, 5.0, 4)
	d.z("wood").cx(-122, -30, 8.5, 47, 0, 3).home()
	# trigger housing and guard
	d.z("metal").body([-168, -43, 0, -46, -43, 0, -52, -56, 4, -108, -56, 3, -112, -64, 3, -146, -64, 4, -168, -52, 8], 30, 2)
	C.guard(d, -56, -54, -120, -62, -94, 13, 4.4)
	d.z("steel_dark").screw2(-62, -49, 15, 2.6).screw2(-152, -50, 15, 2.6)
	d.text("SIEGE", -206, -16, 26.2, -1, 9).text("BELT RIFLE", -206, -27, 26.2, -1, 5)
	d.z("metal").box(-298, -284, -30, 14, -24, 24, 3)
	C.collar(d, 16, 28, 19)
	C.tail(d, -308, 19)
	_slots(d, {"hw": 27.0, "fu": 18, "hg": 28, "rear": -308, "top": 43.6, "belt": [-85, 8, -38], "mag": [-20, -46], "trg": [-86, -42], "saf": [-134, -52], "port": [-154, 0], "port_z": 27, "bolt": -40, "chg": [-296, 20], "aux": [0, -44], "rear_x": -222, "cut_x": -84, "grip": [-126, -64], "rel": [-230, -10]})
	d.slot("sight_rear", -196, 30)
	d.slot("aux_2", -260, -44)

# Light support gun with a big open-sided magazine box cradle, quick-release paddle and a cooling-slot roof.
static func rcv_boxhold_light_support(d: Draw) -> void:
	d.z("metal").solid([-240, -28, 3, 14, -28, 3, 14, 16, 5, 0, 26, 4, -228, 26, 4, -240, 14, 5], -22, 22, 2.6, [], [[[-176, -6, 3, -106, -6, 3, -106, 15, 3, -176, 15, 3], 9.0, "hole"]] + Draw.grooves(-92, -4, 6, -16, 14, 7, 0, 3), Draw.grooves(-190, -4, 13, -16, 14, 7, 0, 3), 2.4)
	C.breech(d, -175, -107, 22, 4.5, 9.8)
	d.z("alu").solid([-232, 25, 2, 4, 25, 2, -4, 34, 3, -224, 34, 3], -12, 12, 2.0).rail(-224, -4, 33.6)
	# cradle: four posts and a hoop
	d.z("alu")
	for x in [-66, 2]:
		d.box2(x, x + 10, -92, -26, 26, 32, 1.4)
	d.solid([-70, -44, 3, 16, -44, 3, 16, -27, 3, -70, -27, 3], -32, 32, 3.0)
	d.solid([-70, -96, 3, 16, -96, 3, 16, -86, 3, -70, -86, 3], -33, 33, 3.0)
	d.z("steel_dark").box(-62, 8, -86, -44, -25, 25, 1)
	d.z("paint_orange").move("mag_paddle", "rotate", Vector3(0, 0, 1), -14, Vector3(-72, -60, 0), COCK).body([-78, -98, 3, -72, -98, 2, -70, -56, 2, -76, -56, 2], 22, 1.6).still()
	d.z("metal").solid([-236, -27, 1, -66, -27, 1, -70, -46, 3, -100, -50, 3, -104, -60, 3, -138, -60, 4, -156, -46, 6, -236, -42, 5], -17, 17, 2.4)
	C.guard(d, -76, -60, -114, -60, -94, 13, 4.2)
	d.z("steel_bright").move("side_handle", "slide", Vector3(-1, 0, 0), 80, Vector3.ZERO, COCK).box(-94, -80, 4, 11, 19, 32, 1.2).cz(-87, 7.5, 31, 46, 5.4, 1.6).still()
	d.z("steel_dark").screw2(-222, -34, 17, 3, "hex").screw2(-160, -36, 17, 3, "hex").screw2(-88, -38, 17, 2.4, "pin", 0.5)
	C.collar(d, 14, 26, 19)
	C.tail(d, -252, 20)
	_slots(d, {"hw": 17, "fu": 15, "hg": 26, "rear": -252, "top": 39.2, "mag": [-27, -92], "trg": [-86, -42], "saf": [-122, -40], "port": [-141, 4], "port_z": 22, "bolt": -20, "chg": [-238, 18], "aux": [-200, -43], "rear_x": -204, "cut_x": -110, "grip": [-118, -60]})

# Rotary: four barrel sockets in a spinning hub, motor can behind, twin spade frame, feed chute from the left.
static func rcv_whirlwind_rotary(d: Draw) -> void:
	d.z("metal").cx(-250, -150, 34, 0, 0, 5).z("steel_dark").cx(-150, -70, 40, 0, 0, 3)
	for i in 14:
		d.z("metal").at(0, 0, 0, i * 360.0 / 14).box(-142, -78, 39, 42.5, -2.6, 2.6, 0.8).home()
	d.z("metal").tube(-70, -30, 41, 34)
	# hub
	d.z("steel_bright").move("hub", "rotate", Vector3(1, 0, 0), 360, Vector3.ZERO, [[0.0, 0.0], [1.0, 1.0]])
	d.cx(-72, -20, 30, 0, 0, 2).z("nickel").cx(-20, 2, 34, 0, 0, 2.4)
	for i in 4:
		var a := deg_to_rad(i * 90.0)
		d.z("steel_dark").tube(0, 12, 13.4, 10.6, cos(a) * 20, sin(a) * 20)
	d.z("steel_dark").cx(0, 20, 7, 0, 0, 2).still()
	# feed chute left
	d.z("steel_dark").solid([-140, -14, 3, -84, -14, 3, -84, 10, 3, -140, 10, 3], -52, -36, 2.0, [[-134, -8, 2, -90, -8, 2, -90, 4, 2, -134, 4, 2]])
	d.z("brass")
	for i in 6:
		d.cx(-132, -94, 1.4, -6 + 0.0, -50 + i * 2.4)
	# underslung frame and trigger housing
	d.z("alu").solid([-250, -34, 3, -60, -34, 3, -56, -46, 4, -96, -50, 3, -100, -62, 3, -140, -62, 4, -156, -50, 8, -250, -48, 5], -18, 18, 2.6)
	d.solid([-250, 30, 3, -80, 38, 3, -80, 46, 3, -250, 46, 3], -12, 12, 2.0).rail(-240, -90, 46)
	C.guard(d, -66, -48, -108, -62, -92, 13, 4)
	# motor cap, cable, carry bar
	d.z("paint_orange").cx(-262, -250, 24, 0, 0, 3)
	d.z("rubber").wire([Vector3(-240, -20, 28), Vector3(-200, -30, 38), Vector3(-160, -26, 42), Vector3(-130, -18, 41)], 3.4, 6)
	d.at(0, 44, 0, 68).z("steel_dark").strap([-84, 0, -76, 28, -50, 36, -20, 36], 10, 5, 4).z("rubber").cx(-52, 12, 8, 37, 0, 3).home()      # folded aside, clear of the sights
	for x in [-226, -176]:
		d.z("steel_dark").turn([x - 5, 33.6, x - 4, 36, x + 4, 36, x + 5, 33.6], 0, 0, 36)
	C.tail(d, -276, 20)
	_slots(d, {"hw": 18, "fu": 6, "hg": 20, "rear": -276, "top": 51.6, "belt": [-112, -2, -52], "mag": [-40, -48], "trg": [-86, -42], "saf": [-126, -46], "port": [-200, 0], "port_z": 34, "bolt": -90, "chg": [-250, 20], "aux": [-210, -48], "rear_x": -226, "cut_x": -130, "grip": [-120, -62]})
	for i in 4:
		var a := deg_to_rad(i * 90.0)
		d.slot("fu_%d" % (i + 1), 6, cos(a) * 20, sin(a) * 20)
	d.slot("module", -200, 0, -36, -90)
	d.slot("spring", -200, 0)

# Mounted heavy: long square receiver with pintle ears, twin spade grips at the back, thumb plate, big hinged lid.
static func rcv_tripod_heavy(d: Draw) -> void:
	d.z("metal").solid([-300, -40, 2, 20, -40, 2, 20, 16, 2, -300, 16, 2], -30, 30, 2.0, [], [[[-210, -12, 3, -130, -12, 3, -130, 6, 3, -210, 6, 3], 9.0, "hole"], [[-120, -32, 2, 10, -32, 2, 10, 8, 2, -120, 8, 2], 1.6, ""]], [[[-290, -32, 2, -150, -32, 2, -150, 8, 2, -290, 8, 2], 1.6, ""]], 1.6)
	C.breech(d, -209, -131, 30, -3, 8)
	d.move("top_lid", "rotate", Vector3(0, 0, 1), 1.0, Vector3(14, 18, 0), COVER).z("metal").solid([-200, 16, 1, 16, 16, 1, 16, 30, 6, -30, 36, 6, -200, 30, 3], -28, 28, 3.0)
	for i in 4:
		d.box(-180 + i * 42, -170 + i * 42, 30, 39, -26, 26, 1.6)
	d.still().z("steel_dark").cz(14, 18, -33, 33, 5, 1)
	# pintle ears
	d.z("metal").solid([-90, -66, 10, -40, -66, 10, -36, -38, 3, -94, -38, 3], 20, 32, 2.0, [d.circ(-65, -54, 6)]).solid([-90, -66, 10, -40, -66, 10, -36, -38, 3, -94, -38, 3], -32, -20, 2.0, [d.circ(-65, -54, 6)])
	d.z("steel_bright").cz(-65, -54, -38, 38, 5.6, 1)
	# spade grips
	for zz in [24, -24]:
		d.z("metal").wire([Vector3(-298, 8, zz * 0.9), Vector3(-322, 10, zz), Vector3(-334, 0, zz)], 5, 5).wire([Vector3(-298, -34, zz * 0.9), Vector3(-322, -40, zz), Vector3(-334, -30, zz)], 5, 5)
		d.z("wood").cy(-334, zz, -30, 2, 9.4, 3)
	d.z("paint_red").box(-312, -304, -18, -4, -10, 10, 2)
	# belt mouth
	d.z("steel_dark").solid([-130, 4, 1, -60, 4, 1, -60, 14, 1, -130, 14, 1], -44, -29, 1.4)
	d.z("metal").solid([-240, -39, 0, -96, -39, 0, -100, -54, 3, -108, -64, 3, -144, -64, 3, -160, -52, 5, -240, -48, 4], -17, 17, 2)
	C.guard(d, -74, -42, -120, -64, -96, 13, 4.2)
	d.z("steel_bright").move("cocking_handle", "slide", Vector3(-1, 0, 0), 110, Vector3.ZERO, COCK).cz(-30, -20, 28, 58, 5, 1).z("wood").cz(-30, -20, 40, 62, 8, 3).still()
	for p in [[-290, -36], [-290, 11], [-180, -36], [12, -36], [12, 11], [-140, 11]]:
		d.z("steel_dark").screw2(p[0], p[1], 30, 2.8, "hex", 1.4)
	d.text("TRIPOD HEAVY", -220, -16, 28.4, -1, 8.0)
	d.z("metal").tube(20, 34, 24, 12)
	_slots(d, {"hw": 17, "fu": 22, "hg": 34, "rear": -302, "top": 39, "belt": [-95, 9, -44], "mag": [-20, -42], "trg": [-98, -42], "saf": [-134, -48], "port": [-170, -3], "port_z": 30, "bolt": -44, "chg": [-298, 18], "aux": [-20, -40], "rear_x": -175, "cut_x": -133, "grip": [-124, -64], "stock": [-302, -13, 0]})
	d.slot("aux_2", -220, -48)

# Two guns on one frame: twin action tubes side by side, a cross-link gear between them, one central spine.
static func rcv_linked_pair(d: Draw) -> void:
	for s in [1.0, -1.0]:
		var zz: float = 21.0 * s
		d.z("metal").cx(-220, 8, 17, 0, zz, 1.4)
		d.z("hole").solid(Draw.oblong(-140, 2, 60, 13), 34 if s > 0 else -38.2, 38.2 if s > 0 else -34, 0.2)
		d.z("steel_bright").cx(-166, -114, 5, 2, 33.0 * s, 0.6)
		d.z("paint_blue" if s > 0 else "paint_red").tube(-86, -78, 17.6, 16, 0, zz).tube(-70, -62, 17.6, 16, 0, zz)
		d.z("steel_dark").tube(4, 18, 16, 11.5, 0, zz)
	d.z("alu").solid([-232, -26, 3, 6, -26, 3, 6, 18, 4, -8, 26, 3, -226, 26, 3, -232, 18, 3], -9, 9, 1.6).box(-226, -8, 24, 29, -14, 14, 1.4).rail(-222, -10, 28.6)
	d.box(-232, -218, -20, 20, -38, 38, 3).box(-20, -6, -20, 20, -38, 38, 3)
	# linking gears on the roof line behind the rail
	d.z("brass").move("link_gear", "rotate", Vector3(1, 0, 0), 90, Vector3(0, 0, 0), COCK).still()
	for s in [1.0, -1.0]:
		var pts := []
		for i in 12:
			var a0 := TAU * i / 12.0
			for q in [[-0.16, 9.0], [-0.09, 11.6], [0.09, 11.6], [0.16, 9.0]]:
				pts.append_array([-44 + cos(a0 + q[0]) * q[1] + (0.0 if s > 0 else 0.0), sin(a0 + q[0]) * q[1], 0])
		d.z("brass").solid(pts, 37 if s > 0 else -41, 41 if s > 0 else -37, 0.5).z("steel_dark").screw(-44, 0, 41, s, 3.4, "hex", 1.4)
	d.z("alu").solid([-228, -25, 1, 4, -25, 1, 10, -44, 4, 4, -92, 3, -66, -92, 3, -68, -48, 3, -100, -48, 3, -104, -60, 3, -138, -60, 4, -152, -46, 6, -228, -42, 5], -18, 18, 2.6)
	d.solid([-68, -90, 2, 6, -90, 2, 10, -102, 3, -72, -102, 3], -32, 32, 3.0)
	d.box(-62, 0, -90, -44, -27, 27, 2.4)
	C.guard(d, -70, -60, -114, -60, -94, 13, 4.2)
	d.z("steel_bright").move("side_handle", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, COCK).box2(-104, -92, -4, 3, 36, 50, 1.4).still()
	d.z("steel_dark").screw2(-214, -34, 18, 3, "hex").screw2(-86, -36, 18, 2.4, "pin", 0.5)
	d.text("LINKED PAIR", -30, -68, 27, -1, 5.0)
	C.tail(d, -244, 20)
	_slots(d, {"hw": 18, "fu": 9, "hg": 18, "rear": -244, "top": 34.2, "mag": [-31, -100], "trg": [-86, -40], "saf": [-120, -38], "port": [-140, 2], "port_z": 38, "bolt": -40, "chg": [-232, 20], "aux": [-190, -43], "rear_x": -200, "cut_x": -110, "grip": [-117, -60]})
	d.slot("fu_1", 9, 0, 21)
	d.slot("fu_2", 9, 0, -21)
	d.unit("feed_fu_1", -31, -100, 14).unit("feed_fu_2", -31, -100, -14)
	d.slot("bolt", -56, 0, 21, 0, 0, 0, Vector3(0.85, 0.85, 0.85))
	d.slot("module", -200, -8, -38, -90)

# Water-cooled gun: brass receiver ends, a finned water header at the nose, fill cap, hoses and a sight glass.
static func rcv_water_jacket_gun(d: Draw) -> void:
	d.z("metal").solid([-280, -38, 2, -34, -38, 2, -34, 18, 2, -280, 18, 2], -25, 25, 1.6, [], [[[-196, -10, 2, -120, -10, 2, -120, 7, 2, -196, 7, 2], 8.0, "hole"]], [[[-268, -30, 2, -150, -30, 2, -150, 10, 2, -268, 10, 2], 1.4, ""]], 1.4)
	C.breech(d, -195, -121, 25, -2, 7.6)
	d.z("brass").box(-284, -272, -40, 20, -27, 27, 1.6).box(-46, -32, -40, 20, -27, 27, 1.6)
	# header tank
	d.z("paint_green").cx(-32, 22, 34, 0, 0, 4)
	d.z("brass").turn([-34, 34, -33, 36, -27, 36, -26, 34], 0, 0, 36).turn([14, 34, 15, 36, 21, 36, 22, 34], 0, 0, 36)
	for i in 5:
		d.z("copper").turn([-20 + i * 6.6, 33, -20 + i * 6.6, 39, -18.4 + i * 6.6, 39, -18.4 + i * 6.6, 33], 0, 0, 36)
	d.z("brass").cy(-6, 0, 36, 39, 7, 1).knurl("y", -6, 0, 39, 44, 10, 14, 1.2, 1.4)
	d.z("rubber").wire([Vector3(-6, -34, 0), Vector3(-8, -58, 0), Vector3(-30, -70, 6), Vector3(-56, -66, 14), Vector3(-70, -44, 20)], 5, 6, 10)
	d.z("brass").cy(-6, 0, -40, -32, 7, 1)
	d.z("glass").cy(-250, 28, -22, 6, 3.6, 0.5).z("brass").cy(-250, 28, -26, -21, 5, 0.8).cy(-250, 28, 5, 10, 5, 0.8).z("paint_blue").cy(-250, 28, -21, -6, 2.6, 0)
	# lid
	d.move("feed_lid", "rotate", Vector3(0, 0, 1), 1.0, Vector3(-50, 20, 0), COVER).z("metal").solid([-210, 18, 1, -48, 18, 1, -48, 28, 4, -64, 34, 4, -200, 34, 4, -210, 28, 3], -23, 23, 3).z("steel_dark").box(-190, -90, 33, 36, -9, 9, 1).still()
	d.z("steel_dark").solid([-130, 4, 1, -70, 4, 1, -70, 15, 1, -130, 15, 1], -39, -24, 1.4)
	d.z("metal").solid([-240, -37, 0, -70, -37, 0, -74, -52, 3, -96, -54, 3, -100, -64, 3, -136, -64, 3, -152, -50, 6, -240, -46, 4], -16, 16, 2)
	C.guard(d, -76, -52, -112, -64, -94, 12, 4)
	d.z("steel_bright").move("crank_handle", "slide", Vector3(-1, 0, 0), 90, Vector3.ZERO, COCK).cz(-60, -20, 23, 46, 4.6, 1).z("wood").cz(-60, -20, 36, 54, 7.4, 3).still()
	for x in [-264, -210, -100, -56]:
		d.z("brass").screw2(x, -33, 25, 2.4, "slot", 1.0)
	d.text("HOT WATER", -210, -14, 23.6, -1, 8.0)
	d.z("steel_dark").tube(20, 34, 19, 12)
	C.tail(d, -296, 20)
	_slots(d, {"hw": 16, "fu": 22, "hg": 34, "rear": -296, "top": 36, "belt": [-100, 9, -39], "mag": [-70, -40], "trg": [-86, -44], "saf": [-122, -48], "port": [-158, -2], "port_z": 25, "bolt": -40, "chg": [-284, 18], "aux": [-200, -46], "rear_x": -186, "cut_x": -140, "grip": [-116, -64]})

# Bastion: a wide armoured shield with a slit window bolted to the nose of a compact box gun.
static func rcv_bastion_gun(d: Draw) -> void:
	d.z("metal").solid([-236, -28, 3, 8, -28, 3, 8, 24, 3, -236, 24, 3], -22, 22, 2.0, [], [[[-170, -6, 3, -106, -6, 3, -106, 14, 3, -170, 14, 3], 9.0, "hole"]], [[[-226, -18, 3, -30, -18, 3, -30, 14, 3, -226, 14, 3], 1.6, ""]], 1.6)
	C.breech(d, -169, -107, 22, 4, 9.4)
	# shield, seen from the front as a rounded heater with a sight slit; made of three plates
	for q in [[0.0, 0.0], [1.0, 24.0], [-1.0, -24.0]]:
		d.at(8 if q[0] == 0.0 else 3, 0, 58.0 * q[0], 0, -q[1], 0)
		d.z("paint_green").sec([-34, -92, 14, 34, -92, 14, 34, 96, 10, -34, 96, 10] if q[0] == 0.0 else ([-26, -78, 26, 26, -88, 8, 26, 92, 8, -26, 80, 30] if q[0] < 0.0 else [-26, -88, 8, 26, -78, 26, 26, 80, 30, -26, 92, 8]), 0, 6, 1.4, [[-16, 48, 3, 16, 48, 3, 16, 62, 3, -16, 62, 3], d.circ(0, 0, 15, 24)] if q[0] == 0.0 else [])
		d.home()
	d.z("glass").box(9, 13, 47, 63, -17, 17, 0.6)
	d.z("steel_dark").sec([-20, 44, 4, 20, 44, 4, 20, 66, 4, -20, 66, 4], 12.5, 16, 0.8, [[-15, 49, 3, 15, 49, 3, 15, 61, 3, -15, 61, 3]])
	for y in [-80, -40, 30, 80]:
		for zz in [26, -26]:
			d.z("steel_bright").at(14, y, zz).turn([0, 4, 1.6, 3, 2.4, 0], 0, 0, 10).home()
	d.z("paint_yellow").at(14.2, -60, 0).solid([0, -10, 0, 0.5, -10, 0, 0.5, 10, 0, 0, 10, 0], -14, 14, 0) .home()
	d.z("steel_dark").strap([-6, 24, -2, 40, 8, 70], 8, 5, 3).strap([-20, -30, -8, -54, 8, -70], 8, 5, 3)
	d.box(-212, -30, 23, 27, -9, 9, 1)
	d.z("metal").solid([-232, -27, 1, 4, -27, 1, 0, -40, 3, -4, -92, 3, -68, -92, 3, -70, -48, 3, -100, -48, 3, -104, -60, 3, -138, -60, 4, -152, -46, 6, -232, -42, 5], -18, 18, 2.4)
	d.box(-64, -8, -88, -40, -27, 27, 2.4).solid([-74, -102, 2, 0, -102, 2, 0, -90, 2, -74, -90, 2], -33, 33, 2.6)
	C.guard(d, -72, -60, -114, -60, -94, 13, 4.2)
	d.z("steel_bright").move("side_handle", "slide", Vector3(-1, 0, 0), 74, Vector3.ZERO, COCK).box(-92, -80, 3, 10, 19, 40, 1.4).still()
	d.text("BASTION", -130, -8, 20.4, -1, 14)
	d.z("metal").tube(14, 26, 18, 12)
	C.tail(d, -248, 20)
	_slots(d, {"hw": 18, "fu": 15, "hg": 26, "rear": -248, "top": 27, "mag": [-36, -100], "trg": [-86, -40], "saf": [-120, -40], "port": [-138, 4], "port_z": 22, "bolt": -20, "chg": [-236, 18], "aux": [-190, -43], "rear_x": -190, "cut_x": -110, "grip": [-117, -60]})

# Backpack gun: a wide curved feed chute sweeps off the left side to a quick coupler; hose clamps, pack gauge.
static func rcv_pack_fed_gun(d: Draw) -> void:
	d.z("polymer").solid([-236, -30, 5, 6, -30, 5, 10, 6, 8, 0, 24, 6, -224, 24, 6, -236, 12, 6], -23, 23, 5.0, [], [[[-176, -8, 4, -104, -8, 4, -104, 12, 4, -176, 12, 4], 9.0, "hole"], [[-88, -20, 4, -8, -20, 4, -4, 10, 6, -88, 10, 4], 1.8, ""]], [[[-222, -20, 4, -150, -20, 4, -150, 10, 4, -222, 10, 4], 1.8, ""]], 1.8)
	C.breech(d, -175, -105, 23, 2, 9.4)
	# chute: plates following a curve
	d.z("steel_dark")
	for i in 11:
		var t := i / 10.0
		var a := t * 1.25
		var zc := -24.0 - sin(a) * 46.0
		var yc := 6.0 - (1.0 - cos(a)) * 46.0
		d.at(-100, yc, zc, rad_to_deg(a)).box(-24, 24, -7.6, 7.6, -5.0, 0.4, 1.4).home()
	d.z("paint_orange").at(-100, -26, -68, 72).box(-28, 28, -11, 11, -6, 6, 2).home()
	d.z("alu").solid([-216, 23, 2, 0, 23, 2, -6, 31, 3, -210, 31, 3], -10, 10, 1.6).z("steel_dark").box(-200, -20, 30, 33, -8, 8, 0.8)
	d.z("glow_green").box(-86, -70, -12, -8, 21.6, 22.4, 0.2).box(-66, -50, -12, -8, 21.6, 22.4, 0.2).box(-46, -30, -12, -8, 21.6, 22.4, 0.2).z("paint_red").box(-26, -10, -12, -8, 21.6, 22.4, 0.2)
	d.z("polymer").solid([-234, -29, 1, 4, -29, 1, 0, -42, 6, -60, -48, 4, -98, -48, 3, -102, -60, 3, -138, -60, 5, -156, -44, 8, -234, -40, 6], -18, 18, 4.0)
	C.guard(d, -62, -46, -112, -60, -92, 13, 4.6)
	d.z("steel_bright").move("side_handle", "slide", Vector3(-1, 0, 0), 76, Vector3.ZERO, COCK).box(-88, -76, 14, 20, 18, 34, 1.4).still()
	d.z("rubber").wire([Vector3(-226, -8, -22), Vector3(-200, -12, -34), Vector3(-160, -16, -40), Vector3(-128, -22, -58)], 3.4, 6)
	d.z("steel_dark").screw2(-224, -34, 18, 3, "torx").screw2(-10, -34, 18, 3, "torx").screw2(-80, -38, 18, 2.4, "pin", 0.5)
	d.text("PACK FED", -186, -8, 21.2, -1, 7.0)
	C.collar(d, 8, 20, 19)
	C.tail(d, -248, 20)
	_slots(d, {"hw": 18, "fu": 9, "hg": 20, "rear": -248, "top": 33, "belt": [-100, -34, -84], "mag": [-40, -44], "trg": [-84, -40], "saf": [-118, -38], "port": [-140, 2], "port_z": 23, "bolt": -20, "chg": [-236, 18], "aux": [-190, -41], "rear_x": -190, "cut_x": -110, "grip": [-116, -60]})

# Walking gun: open carry handle that is part of the receiver, light ribbed body, side grip strap, chevrons.
static func rcv_pacer_light_support(d: Draw) -> void:
	d.z("alu").solid([-224, -26, 3, 8, -26, 3, 8, 12, 6, -14, 22, 6, -30, 52, 10, -56, 60, 8, -150, 56, 8, -172, 44, 10, -186, 22, 6, -224, 18, 5], -19, 19, 3.0, [[-38, 24, 6, -48, 46, 8, -146, 43, 8, -162, 24, 6]], [[[-172, -5, 3, -108, -5, 3, -108, 14, 3, -172, 14, 3], 8.0, "hole"]] , [], 1.4)
	C.breech(d, -171, -109, 19, 4.5, 8.8)
	d.z("paint_yellow")
	for i in 3:
		d.side2([-86 + i * 22, -16, 0, -76 + i * 22, -16, 0, -64 + i * 22, -1, 0, -76 + i * 22, 14, 0, -86 + i * 22, 14, 0, -74 + i * 22, -1, 0], 17.6, 19.4, 0.3)
	d.z("steel_dark").box(-140, -58, 57, 61, -8, 8, 1)
	# hand strap on the left
	d.z("fabric").wire([Vector3(-206, 8, -20), Vector3(-196, 6, -36), Vector3(-150, 2, -44), Vector3(-110, 2, -36), Vector3(-100, 4, -20)], 1.0, 4)
	d.at(0, 0, 0).z("fabric")
	for i in 5:
		d.box(-190 + i * 16, -176 + i * 16, -8, 12, -43 - (2.0 if i in [1, 2, 3] else 0.0), -40 - (2.0 if i in [1, 2, 3] else 0.0), 0.8)
	d.z("alu").solid([-222, -25, 1, 4, -25, 1, 2, -40, 5, -2, -90, 3, -66, -90, 3, -68, -46, 4, -98, -46, 3, -102, -58, 3, -136, -58, 4, -152, -42, 6, -222, -36, 5], -17, 17, 3.0)
	d.box(-62, -6, -86, -40, -27, 27, 3).solid([-70, -98, 2, 2, -98, 2, 0, -88, 2, -68, -88, 2], -31, 31, 2.4)
	C.guard(d, -70, -58, -112, -58, -90, 12, 4)
	d.z("steel_bright").move("side_handle", "slide", Vector3(-1, 0, 0), 66, Vector3.ZERO, COCK).cz(-100, 5, 14, 34, 4, 1).cz(-100, 5, 30, 40, 6, 2).still()
	d.z("steel_dark").screw2(-212, -31, 17, 2.8, "torx").screw2(-82, -36, 17, 2.4, "pin", 0.5)
	C.collar(d, 8, 20, 18)
	C.tail(d, -236, 19)
	_slots(d, {"hw": 17, "fu": 9, "hg": 20, "rear": -236, "top": 61, "mag": [-34, -96], "trg": [-84, -38], "saf": [-118, -36], "port": [-140, 4], "port_z": 19, "bolt": -14, "chg": [-222, 15], "aux": [-190, -38], "rear_x": -132, "cut_x": -98, "grip": [-115, -58]})
