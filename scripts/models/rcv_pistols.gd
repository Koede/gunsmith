extends RefCounted
## Pistol frames. Origin is the breech end of the barrel on the bore line. The barrel runs through the slide, the magazine
## hangs in the grip (raked 16 degrees), and the sights, bolt and trigger sockets are scaled down to pistol size.

const RAKE := -16.0
const SLIDE := [[0.0, 0.0], [0.1, 0.0], [0.3, 1.0], [0.45, 1.0], [0.7, 0.0], [1.0, 0.0]]

static func _slots(d: Draw, w: float, top: float, o := {}) -> void:
	var hw := w * 0.5
	d.slot("fu_1", o.get("fu", 0.0), 0)
	d.slot("bolt", -4, 0, 0, 0, 0, 0, Vector3(0.44, 0.6, 0.6))
	d.slot("trigger_group", o.get("trg_x", -12.0), o.get("trg_y", -19.0), 0, 0, 0, 0, Vector3.ONE * 0.8)
	d.slot("selector", o.get("saf_x", -62.0), o.get("saf_y", -15.0), -hw, 0, 0, 0, Vector3(0.7, 0.7, (w + 4.0) / 42.0))
	d.slot("spring", 30, -14, 0, 0, 0, 0, Vector3.ONE * 0.7)
	d.slot("sight_rear", o.get("rear_x", -66.0), top, 0, 0, 0, 0, Vector3.ONE * 0.5)
	d.slot("optic_cut", o.get("cut_x", -44.0), top, 0, 0, 0, 0, Vector3.ONE * 0.8)
	d.slot("aux_1", o.get("aux_x", 18.0), o.get("aux_y", -24.0), 0, 0, 0, 0, Vector3.ONE * 0.7)
	d.slot("grip", o.get("grip_x", -50.0), o.get("grip_y", -30.0))
	d.slot("bolt_release", o.get("rel_x", -34.0), o.get("rel_y", -12.0), hw, 0, 0, 0, Vector3.ONE * 0.8)
	d.slot("ejection_port", o.get("port_x", -14.0), o.get("port_y", 6.0), hw, 0, 0, 0, Vector3.ONE * 0.8)
	d.slot("magwell", o.get("well_x", -76.0), o.get("well_y", -104.0), 0, 0, 0, RAKE, Vector3(0.95, 0.95, 0.95))
	d.unit("feed", o.get("feed_x", -56.0), o.get("feed_y", -36.0), 0, RAKE)

## Trigger guard strap from the dust cover to the front of the grip.
static func _guard(d: Draw, x0: float, x1: float, y0: float, y1: float, w: float, t := 3.4, square := false) -> void:
	if square:
		d.strap([x0, y0, x0 + 1, y1 + 8, x0 - 5, y1, x0 - 20, y1 - 1, x1 + 6, y1, x1, y1 + 8], w, t, 5)
	else:
		d.strap([x0, y0, x0 - 2, lerpf(y0, y1, 0.6), x0 - 12, y1 + 1, x0 - 26, y1, x1 + 4, y1 + 4, x1, y1 + 12], w, t, 5)

# Slim, bevelled, nothing to catch on a holster.
static func rcv_fleet_sidearm(d: Draw) -> void:
	d.z("polymer").body([86, -9, 0, 86, -17, 4, 36, -22, 5, -26, -22, 9, -33, -34, 12, -53, -106, 3, -100, -103, 4, -79, -36, 18, -91, -17, 4, -84, -9, 0], 23, 1.6,
		[[60, -11.5, 1, 78, -11.5, 1, 78, -14.5, 1, 58, -16, 1]], 0.8)
	_guard(d, 30, -34, -21, -53, 11)
	var grip := [-39, -38, 5, -56, -98, 3, -94, -96, 4, -75, -38, 8]
	d.side2(grip, 11, 14, 1.4)
	d.checker([-42, -42, 0, -57, -94, 0, -88, -93, 0, -72, -42, 0], 14, 1, 2.6)
	d.checker([-42, -42, 0, -57, -94, 0, -88, -93, 0, -72, -42, 0], 14, -1, 2.6)
	d.z("metal").move("slide", "slide", Vector3(-1, 0, 0), 30, Vector3.ZERO, SLIDE)
	var port := [-30, 2, 1, 4, 2, 1, 4, 12.4, 1, -30, 12.4, 1]
	var ser := Draw.grooves(-74, -52, 6, -5, 10, 1.6, 2.5)
	d.solid([104, -8.5, 0, 104, 4, 6, 97, 14.5, 3, -82, 14.5, 2.5, -84, -8.5, 0], -12.2, 12.2, 3.2, [], [[port, 3.0, "steel_bright"]] + ser + Draw.grooves(74, 90, 4, -5, 6, 1.6, 2.5), ser + Draw.grooves(74, 90, 4, -5, 6, 1.6, 2.5), 0.9)
	d.z("steel_bright").cx(-29, 3.5, 6.4, 7.0, 4.9, 0.5)
	d.z("hole").turn([104.05, 7.6, 104.15, 7.6, 104.15, 0], 0, 0, 24)
	d.box(-26, -8, 14.45, 14.6, -3, 9, 0)
	d.text("FLEET", 28, -1, 12.2, -1, 4.2).text("SIDEARM", 28, -5.8, 12.2, -1, 2.4)
	d.still()
	d.z("steel_dark").cx(50, 103.5, 3.4, -13.4)
	d.screw2(-8, -13, 11.5, 2.0, "pin", 0.5).screw2(-44, -15, 11.5, 2.0, "pin", 0.5)
	d.z("steel_dark").box(-38, -8, -13, -9.5, -13.2, -11.3, 0.6)
	_slots(d, 24, 14.5)
	d.slot("rail_under", 58, -19, 0, 180, 0, 0, Vector3.ONE * 0.8)

# Oversized: tall slab slide with a triangular nose, ribbed top, full-length lug, hooked guard, wraparound rubber grip.
static func rcv_hammerhand(d: Draw) -> void:
	d.z("metal").body([128, -11, 0, 124, -34, 3, 40, -34, 3, 34, -28, 4, -30, -28, 8, -38, -40, 12, -62, -118, 4, -112, -112, 6, -88, -40, 18, -102, -18, 5, -96, -11, 0], 29, 2.0,
		[[46, -29, 2, 112, -29, 2, 114, -17, 2, 52, -17, 2]], 1.6)
	d.strap([38, -30, 41, -46, 45, -62, 36, -66, 20, -66, -26, -64, -42, -58, -48, -52], 14, 4.6, 5)
	d.z("rubber").side2([-42, -44, 6, -65, -112, 6, -108, -107, 8, -86, -46, 10, -70, -36, 8], 14, 18.5, 3.4)
	for i in 6:
		d.solid(Draw.oblong(-64 - i * 3.6, -52 - i * 10.0, 31, 3.4, -8), 18, 19.8, 0.8).solid(Draw.oblong(-64 - i * 3.6, -52 - i * 10.0, 31, 3.4, -8), -19.8, -18, 0.8)
	d.z("metal").move("slide", "slide", Vector3(-1, 0, 0), 38, Vector3.ZERO, SLIDE)
	var port := [-44, 2, 2, 8, 2, 2, 8, 15, 2, -44, 15, 2]
	var ser := Draw.grooves(-90, -56, 7, -8, 12, 2.6, 0)
	d.solid([128, -10.5, 0, 128, 2, 5, 112, 18, 4, -92, 18, 3, -97, 8, 4, -97, -10.5, 0], -15.5, 15.5, 4.4, [], [[port, 4.0, "hole"]] + ser, ser, 1.4)
	for i in 14:
		d.box(12 + i * 7, 15 + i * 7, 17.6, 19.4, -6, 6, 0.4)
	d.z("steel_bright").cx(-43, 7, 8.6, 6.8, 5.4, 0.6)
	d.z("hole").turn([128.05, 9.4, 128.15, 9.4, 128.15, 0], 0, 0, 24)
	d.text("HAMMERHAND", 60, -3, 15.5, -1, 5.0).text("HEAVY", 60, -3, 15.5, 1, 5.0).still()
	d.unit("pin", -94, -8, 0, 0, Vector3.ONE * 1.15)
	d.z("steel_bright").move("hammer", "rotate", Vector3(0, 0, 1), 42, Vector3(-94, -8, 0), SLIDE)
	d.body([-90, -12, 2, -90, 2, 3, -96, 12, 3, -106, 13, 3, -108, 8, 2, -100, 4, 3, -99, -12, 2], 8, 1.4, [], 1, "", [d.circ(-100.5, 8.6, 1.9)]).still()
	d.screw2(-12, -21, 14.5, 2.6, "hex", 0.6).screw2(-50, -22, 14.5, 2.6, "hex", 0.6)
	_slots(d, 29, 18, {"trg_y": -24, "saf_y": -20, "rel_y": -16, "rear_x": -76, "cut_x": -46, "feed_x": -62, "feed_y": -42, "well_x": -87, "well_y": -115, "aux_x": 14, "aux_y": -30, "grip_x": -58, "grip_y": -34, "port_x": -18, "port_y": 8.5})
	d.slot("rail_under", 84, -34, 0, 180, 0, 0, Vector3.ONE * 0.9)

# Duty gun with a lamp socket moulded into the dust cover, contact pads and a glow ring.
static func rcv_lumen_duty(d: Draw) -> void:
	d.z("polymer").body([94, -9, 0, 94, -20, 3, 88, -24, 3, 40, -26, 4, -27, -24, 9, -34, -36, 10, -38, -52, 6, -44, -66, 6, -48, -80, 6, -58, -108, 3, -104, -104, 5, -84, -44, 16, -80, -34, 14, -93, -17, 4, -86, -9, 0], 27, 2.2)
	d.solid([38, -24, 3, 44, -42, 5, 88, -42, 8, 94, -20, 3, 40, -20, 2], -16, 16, 3.0, [], [], [], 1.0)
	d.z("steel_dark").cx(86, 95.5, 9.0, -31, 0, 0.8)
	d.z("emissive_white").tube(95, 96.2, 8.2, 6.6, -31, 0, 0.1)
	d.z("brass").box2(50, 56, -36, -28, 15.8, 16.5, 0.2).box2(60, 66, -36, -28, 15.8, 16.5, 0.2)
	_guard(d.z("polymer"), 42, -36, -26, -57, 13, 3.8, true)
	d.checker([-46, -46, 0, -64, -100, 0, -96, -98, 0, -78, -46, 0], 13.5, 1, 3.0, 0.7, 45).checker([-46, -46, 0, -64, -100, 0, -96, -98, 0, -78, -46, 0], 13.5, -1, 3.0, 0.7, 45)
	d.z("metal").move("slide", "slide", Vector3(-1, 0, 0), 32, Vector3.ZERO, SLIDE)
	var ser := Draw.grooves(-80, -50, 5, -6, 8, 2.6, 5, 1.0)
	d.solid([108, -8.5, 0, 108, 14, 3, 96, 14, 1, 92, 11, 1, 66, 11, 1, 62, 14, 1, -84, 14, 3, -88, -8.5, 0], -13.4, 13.4, 2.4, [], [[[-32, 2, 1.5, 6, 2, 1.5, 6, 11, 1.5, -32, 11, 1.5], 3.2, "hole"], [[62, -4, 2, 98, -4, 2, 98, 4, 2, 62, 4, 2], 1.4, ""]] + ser, [[[62, -4, 2, 98, -4, 2, 98, 4, 2, 62, 4, 2], 1.4, ""]] + ser, 1.2)
	d.z("steel_bright").cx(-31, 5, 6.6, 6.4, 5.6, 0.5)
	d.z("hole").turn([108.05, 7.8, 108.15, 7.8, 108.15, 0], 0, 0, 24)
	d.text("LUMEN DUTY", 22, -2, 13.4, -1, 4.0).still()
	d.z("steel_dark").screw2(-10, -15, 13.5, 2.0, "pin", 0.5).screw2(-54, -18, 13.5, 2.0, "pin", 0.5).cx(94, 107, 3.2, -14)
	_slots(d, 27, 14, {"well_x": -81, "well_y": -106, "feed_x": -58, "rear_x": -72, "aux_x": 10, "aux_y": -26})
	d.slot("light_socket", 70, -42, 0, 180, 0, 0, Vector3.ONE * 0.8)
	d.slot("rail_under", 20, -26, 0, 180, 0, 0, Vector3.ONE * 0.7)

# Machine pistol: a flywheel drum on the flank, cooling slots, heat gauge strip, folding front hand strap.
static func rcv_spool_sidearm(d: Draw) -> void:
	d.z("metal").body([100, -14, 0, 100, -30, 6, 60, -30, 3, 54, -24, 3, -28, -24, 8, -35, -36, 10, -56, -106, 3, -101, -102, 4, -82, -40, 14, -104, -30, 4, -104, -14, 0], 25, 1.8, [[-96, -26, 1, -88, -26, 1, -88, -18, 1, -96, -18, 1]], 1.0)
	d.shell([-13, -14, 2, 13, -14, 2, 13, 10, 5, 7, 16, 3, -7, 16, 3, -13, 10, 5], -104, 102, 1.8, [d.win(-20, 8, 44, 11, 2), d.win(40, 14, 14, 5), d.win(58, 14, 14, 5), d.win(76, 14, 14, 5), d.win(40, 166, 14, 5), d.win(58, 166, 14, 5), d.win(76, 166, 14, 5), d.win(40, 90, 14, 5), d.win(58, 90, 14, 5), d.win(76, 90, 14, 5)])
	d.z("steel_dark").sec([-10.8, -12, 0, 10.8, -12, 0, 10.8, 8, 0, 6, 13.6, 0, -6, 13.6, 0, -10.8, 8, 0], -102, 26, 0)
	d.box(98, 103, -13, 14, -11, 11, 1).box(-107, -103, -14, 14, -11.5, 11.5, 1.5)
	d.z("steel_bright").cx(-40, 1, 8.4, 2, 4.2, 0.4)
	# spool on the left, spins as it winds up
	d.z("steel_dark").cz(-62, 0, -16, -12, 21, 1.0)
	d.z("brass").move("spool", "rotate", Vector3(0, 0, 1), 360, Vector3(-62, 0, 0), [[0.0, 0.0], [1.0, 1.0]])
	var holes := []
	for i in 5:
		holes.append(d.circ(-62 + cos(TAU * i / 5) * 11, sin(TAU * i / 5) * 11, 3.4, 10))
	d.solid(d.circ(-62, 0, 18.5, 30), -21, -16.4, 1.0, holes)
	d.z("steel_bright").cz(-62, 0, -23.5, -15, 4.0, 0.8).still()
	d.z("glow_amber").box(-18, 34, 5, 7.2, -13.5, -12.8, 0.1)
	d.z("mark_white")
	for i in 7:
		d.box(-18 + i * 8.6, -17.2 + i * 8.6, 8, 10 if i % 3 else 11.4, -13.4, -12.8, 0)
	d.z("polymer").side2([-40, -42, 5, -59, -100, 3, -96, -97, 5, -78, -42, 6], 12, 15.5, 1.8, Draw.grooves(-90, -60, 4, -90, -50, 3.0, 13), 1.0)
	_guard(d.z("metal"), 34, -34, -24, -54, 11, 3.0)
	d.z("steel_dark").strap([80, -30, 78, -50, 72, -72, 68, -84], 16, 5.0, 4).cz(80, -30, -11, 11, 4.4, 0.8)
	d.text("SPOOL", 6, -7, 13, -1, 4.6)
	_slots(d, 25, 16, {"rear_x": -88, "cut_x": -56, "saf_x": -48, "saf_y": -20, "port_x": -20, "port_y": 3, "trg_y": -21, "well_x": -78, "well_y": -104, "aux_x": 22, "aux_y": -24})
	d.slot("stock", -107, 0, 0, 0, 0, 0, Vector3.ONE * 0.7)

# Palm-sized: two stacked barrels in a tip-up block, birdshead pearl grip, sheath trigger with no guard bow.
static func rcv_pocket_twin(d: Draw) -> void:
	d.z("nickel").body([0, -34, 5, 0, 8, 2, -22, 12, 4, -34, 8, 4, -40, -8, 6, -56, -18, 10, -74, -44, 14, -76, -62, 9, -60, -70, 8, -46, -60, 10, -34, -38, 12, -22, -34, 3], 17, 2.6)
	d.own("grip")
	d.z("ivory").side2([-36, -14, 6, -54, -22, 10, -71, -45, 13, -73, -61, 8, -60, -67, 7, -49, -59, 9, -36, -36, 8], 8, 12.5, 3.6)
	d.z("brass").screw2(-54, -40, 12.4, 3.0, "slot", 0.5, "brass")
	d.still()
	# barrel block sleeve and hinge
	d.z("metal").move("tip_up", "rotate", Vector3(0, 0, 1), 1.5, Vector3(2, 13, 0), SLIDE)
	d.sec([-10.5, -27, 5, 10.5, -27, 5, 10.5, -4, 4, 8, 10.5, 4, -8, 10.5, 4, -10.5, -4, 4], 0.6, 30, 1.2)
	for i in 5:
		d.box2(4 + i * 5, 5.6 + i * 5, -20, 2, 10.2, 11.4, 0.3)
	d.still().z("steel_dark").cz(1, 13, -10, 10, 3.4, 0.6).cz(-8, -12, -12, -8, 6.0, 1.0).knurl("z", -8, -12, -14, -11, 6.0, 14, 0.6)
	d.strap([-13, -33, -14, -41, -20, -46, -27, -44], 5.5, 2.6, 4)
	d.unit("pin", -32, 2, 0, 0, Vector3.ONE * 1.15)
	d.z("steel_bright").move("hammer", "rotate", Vector3(0, 0, 1), -35, Vector3(-32, 2, 0), SLIDE)
	d.body([-28, 0, 2, -27, 14, 2, -36, 20, 2, -46, 18, 1, -45, 15, 1, -36, 13, 3, -36, 0, 2], 5, 1.0).still()
	d.text("TWIN", -20, 1, 8.5, -1, 4.0)
	_slots(d, 17, 11, {"trg_x": -16, "trg_y": -24, "saf_x": -28, "saf_y": -24, "rear_x": -20, "cut_x": -8, "aux_x": -20, "aux_y": -34, "grip_x": -38, "grip_y": -14, "rel_x": -10, "rel_y": -4, "port_x": -14, "port_y": 2, "well_x": -62, "well_y": -68, "feed_x": -8, "feed_y": -4})
	d.slot("trigger_group", -18, -24, 0, 0, 0, 0, Vector3.ONE * 0.5)
	d.slot("fu_2", 0, -17)
	d.unit("feed", -10, 0, 0, 0, Vector3.ONE * 0.45)
	d.slot("spring", -10, -28, 0, 0, 0, 0, Vector3.ONE * 0.3)
	d.slot("bolt", -2, 0, 0, 0, 0, 0, Vector3(0.2, 0.4, 0.35))

# Race gun: windowed long slide, flared funnel, thumb shelf, big swept frame rail for an optic.
static func rcv_phalanx_competition(d: Draw) -> void:
	d.z("alu").body([124, -9, 0, 118, -26, 5, 38, -26, 4, 30, -22, 3, -28, -23, 9, -36, -36, 12, -57, -108, 2, -106, -104, 2, -84, -42, 16, -82, -30, 10, -98, -14, 4, -88, -9, 0], 24, 1.8,
		[[[44, -22, 2, 110, -22, 3, 116, -14, 2, 50, -14, 2], 1.6, "steel_dark"]], 1.6)
	d.solid([-50, -100, 3, -52, -118, 3, -112, -114, 3, -106, -96, 3], -18, 18, 4.0)
	d.z("hole").patch([-56, -115, 1, -106, -112, 1, -103, -106, 1, -58, -108, 1], 17.9, 1).patch([-56, -115, 1, -106, -112, 1, -103, -106, 1, -58, -108, 1], 17.9, -1)
	d.z("paint_red").side2([-41, -42, 4, -58, -94, 3, -96, -91, 4, -78, -42, 7], 11.6, 14.6, 1.6, Draw.grooves(-90, -58, 5, -84, -50, 2.2, 12), 1.0)
	_guard(d.z("alu"), 34, -34, -24, -56, 13, 3.8, true)
	d.z("metal").move("slide", "slide", Vector3(-1, 0, 0), 32, Vector3.ZERO, SLIDE)
	var wins := [[34, -1, 3, 52, -1, 3, 58, 9, 3, 40, 9, 3], [62, -1, 3, 80, -1, 3, 86, 9, 3, 68, 9, 3], [90, -1, 3, 108, -1, 3, 114, 9, 3, 96, 9, 3]]
	var ser := Draw.grooves(-80, -46, 8, -6, 10, 1.8, -5)
	d.solid([132, -8.5, 0, 128, 14, 3, -84, 14, 2, -90, -8.5, 0], -12.6, 12.6, 3.2, wins, [[[-30, 1, 1, 6, 1, 1, 6, 12, 1, -30, 12, 1], 3.0, "hole"]] + ser, ser, 1.0)
	d.z("steel_bright").cx(-29, 5, 6.8, 6.6, 4.8, 0.5)
	d.z("hole").turn([131.0, 7.8, 131.3, 7.8, 131.3, 0], 0, 0, 24)
	d.still()
	# bridge rail over the slide on frame legs
	d.z("alu").solid([-14, -20, 3, 10, -20, 3, 22, 20, 3, 34, 24, 2, -52, 24, 2, -38, 20, 3], -17.5, -13.6, 0.8, [Draw.oblong(-6, 2, 24, 9, 75)])
	d.box(-52, 34, 21, 25, -17.5, 9, 1.2).rail(-52, 34, 24.6, 19, 5.0)
	d.text("PHALANX", 30, -19.5, 12, -1, 4.0)
	d.z("steel_dark").screw(-6, -15, 17.5, -1, 2.4).screw(4, -15, 17.5, -1, 2.4)
	d.box(-44, -20, -14, -10, -19, -13, 1.2)
	_slots(d, 24, 14, {"saf_y": -13, "rear_x": -74, "cut_x": -62, "well_x": -82, "well_y": -115, "aux_x": 74, "aux_y": -26, "rel_x": -40})
	for i in 3:
		d.slot("rail_top_%d" % (i + 1), -40 + i * 31, 29.6, 0, 0, 0, 0, Vector3.ONE * 0.85)

# Over-and-under duelling pistol: heavy hinged breech, two locking levers, scrolled side plates, walnut saw grip.
static func rcv_gale_dual_barrel(d: Draw) -> void:
	d.z("metal").body([0, -36, 3, 0, 13, 2, -30, 13, 2, -44, 7, 6, -58, 5, 3, -64, -12, 8, -84, -20, 4, -80, -32, 5, -56, -40, 12, -40, -38, 4, -8, -38, 4], 25, 3.0,
		[[[-52, -30, 6, -6, -30, 4, -6, 6, 4, -36, 6, 6, -54, -4, 6], 0.7, ""]])
	d.z("brass")
	for s in [1.0, -1.0]:
		var scroll := []
		for k in 22:
			scroll.append(Vector3(-30 + cos(k * 0.62) * (1.5 + k * 0.5), -11 + sin(k * 0.62) * (1.5 + k * 0.5), 12.2 * s))
		d.wire(scroll, 0.7, 2, 6)
	d.own("grip")
	d.z("wood").loft([[-60, -26, -105, 14, 12, 2.6], [-66, -48, -108, 17, 14.5, 2.4], [-76, -78, -110, 17, 15, 2.4], [-88, -108, -112, 21, 15, 2.8]], 4, 4)
	d.skin_checker(0.2, 0.8, 42, 2.6)
	d.z("brass").solid([-72, -108, 2, -108, -102, 3, -110, -108, 3, -74, -115, 3], -12, 12, 2.0)
	d.still()
	d.z("metal").tube(-1, 12, 13.6, 9.5).tube(-1, 12, 13.6, 9.5, -22).box(0, 11, -20, -3, -9, 9, 1)
	d.move("top_lever", "rotate", Vector3(0, 1, 0), 24, Vector3(-28, 13, 0), SLIDE)
	d.plan([-34, -4, 3, -22, -5, 4, -22, 5, 4, -34, 4, 3, -58, 3, 3, -58, -3, 3], 12.8, 16.2, 0.8).still()
	d.z("steel_dark").cz(-4, -34, -14.5, 14.5, 5.2, 0.8).cy(-28, 0, 15.5, 17.4, 2.8, 0.6)
	_guard(d.z("metal"), -8, -52, -35, -66, 11, 4.0)
	d.text("GALE", -28, -36, 12.5, -1, 3.6)
	_slots(d, 25, 13, {"trg_x": -34, "trg_y": -32, "saf_x": -50, "saf_y": -8, "rear_x": -14, "cut_x": -12, "aux_x": -100, "aux_y": -110, "grip_x": -62, "grip_y": -34, "rel_x": -20, "rel_y": 8, "port_x": -20, "port_y": -4, "well_x": -90, "well_y": -112})
	d.slot("fu_2", 0, -22)
	d.slot("spring", -20, -20, 0, 0, 0, 0, Vector3.ONE * 0.35)
	d.slot("bolt", -4, 0, 0, 0, 0, 0, Vector3(0.25, 0.5, 0.5))
	d.unit("feed", -10, -2, 0, 0, Vector3.ONE * 0.5)

# Flare gun: fat breech, bright orange-look bands, exposed ring hammer, lanyard ring, big simple guard.
static func rcv_ember_signal_pistol(d: Draw) -> void:
	d.z("polymer").body([-2, -30, 6, -2, 16, 4, -34, 16, 8, -50, 6, 8, -58, -8, 8, -74, -16, 5, -68, -30, 8, -94, -104, 6, -54, -110, 6, -36, -44, 12, -30, -34, 6], 28, 5.0)
	d.z("paint_orange").side2([-22, 11, 1, -12, 11, 1, -12, -28, 1, -22, -28, 1], 13.6, 14.6, 0.3)
	d.z("mark_white").side2([-10, 11, 1, -5, 11, 1, -5, -28, 1, -10, -28, 1], 13.6, 14.6, 0.3)
	d.z("steel_dark").move("tip_down", "rotate", Vector3(0, 0, 1), -2, Vector3(0, -24, 0), SLIDE)
	d.tube(-2, 34, 19.5, 11).still()
	d.z("metal")
	for i in 3:
		d.turn([6 + i * 9, 19.0, 7 + i * 9, 21.2, 10 + i * 9, 21.2, 11 + i * 9, 19.0], 0, 0, 30)
	d.box(-4, 24, -28, -18, -8, 8, 2).cz(2, -25, -15, 15, 5.0, 1.0)
	d.unit("pin", -46, 0, 0, 0, Vector3.ONE * 1.15)
	d.z("steel_bright").move("hammer", "rotate", Vector3(0, 0, 1), -34, Vector3(-46, 0, 0), SLIDE)
	d.body([-42, -4, 2, -41, 14, 3, -44, 24, 6, -58, 28, 7, -62, 17, 6, -50, 10, 3, -50, -4, 2], 7, 1.2, [], 1, "", [d.circ(-53, 19.6, 3.6, 12)]).still()
	_guard(d.z("polymer"), -6, -42, -28, -66, 16, 5.0, true)
	for i in 7:
		d.solid(Draw.oblong(-61 - i * 2.4, -42 - i * 8.6, 22, 3.0, -4), 13.5, 15.4, 0.8).solid(Draw.oblong(-61 - i * 2.4, -42 - i * 8.6, 22, 3.0, -4), -15.4, -13.5, 0.8)
	d.z("steel_bright").wire([Vector3(-80, -108, 0), Vector3(-90, -112, 0), Vector3(-92, -122, 0), Vector3(-82, -126, 0), Vector3(-74, -119, 0), Vector3(-76, -108, 0)], 1.6, 5)
	d.text("EMBER", -46, -22, 14, -1, 4.6)
	d.z("steel_dark").cz(-30, 2, -17, -13, 5.5, 1.0)
	_slots(d, 28, 16, {"trg_x": -30, "trg_y": -30, "saf_x": -48, "saf_y": -14, "rear_x": -22, "cut_x": -16, "aux_x": 12, "aux_y": -28, "grip_x": -56, "grip_y": -32, "rel_x": -30, "rel_y": -2, "port_x": -14, "port_y": 2, "well_x": -76, "well_y": -108, "feed_x": -12, "feed_y": 0})
	d.slot("novelty", -78, -122, 0, 180, 0, 0, Vector3.ONE * 0.7)
	d.slot("spring", -30, -20, 0, 0, 0, 0, Vector3.ONE * 0.35)
	d.slot("bolt", -4, 0, 0, 0, 0, 0, Vector3(0.25, 0.6, 0.6))
	d.unit("feed", -14, 0, 0, 0, Vector3.ONE * 0.5)

# Big square large-format pistol: rail along the whole top, buffer block at the back for a brace, magwell in the grip.
static func rcv_morrow_brace_pistol(d: Draw) -> void:
	d.z("alu").solid([112, -14, 1, 112, 14, 4, 104, 20, 2, -112, 20, 3, -112, -14, 1], -16.5, 16.5, 1.8, [], [[[-60, -4, 2, -6, -4, 2, -6, 12, 2, -60, 12, 2], 6.5, "hole"], [[12, -8, 3, 104, -8, 3, 104, 0, 3, 12, 0, 3], 1.4, "polymer"]] + Draw.grooves(18, 100, 6, 5, 13, 8, 4, 2), [[[-100, 4, 2, 0, 4, 2, 0, 11, 2, -100, 11, 2], 5.0, "hole"], [[12, -8, 3, 104, -8, 3, 104, 0, 3, 12, 0, 3], 1.4, "polymer"]] + Draw.grooves(18, 100, 6, 5, 13, 8, 4, 2), 1.4)
	d.z("steel_bright").cx(-59, -7, 9.0, 3.6, 5.8, 0.6)
	d.z("alu").rail(-108, 108, 19.6, 20, 5.2)
	d.z("steel_dark").move("cocking_tab", "slide", Vector3(-1, 0, 0), 70, Vector3.ZERO, SLIDE)
	d.box(-24, -8, 5, 10, -26, -14, 1.2).cz(-16, 7.5, -30, -25, 6.0, 1.2).still()
	d.z("polymer").body([112, -14, 0, 104, -26, 4, 36, -30, 5, -24, -30, 4, -34, -38, 6, -56, -112, 3, -108, -108, 4, -86, -40, 8, -112, -30, 5, -112, -14, 0], 28, 2.6, [[-104, -26, 2, -92, -28, 2, -92, -18, 2, -104, -18, 2]], 1.0)
	d.checker([-44, -46, 0, -62, -104, 0, -98, -101, 0, -80, -46, 0], 14, 1, 2.8, 0.7, 60).checker([-44, -46, 0, -62, -104, 0, -98, -101, 0, -80, -46, 0], 14, -1, 2.8, 0.7, 60)
	_guard(d.z("polymer"), 34, -34, -28, -62, 13, 4.2, true)
	d.z("metal").cx(-122, -110, 15.5, 1, 0, 1).tube(110, 116, 14, 9)
	d.z("steel_dark").strap([-118, -8, -126, -14, -124, -24, -114, -22], 4, 3, 4)
	d.text("MORROW", 56, -22, 14, -1, 5.0)
	d.screw2(-20, -22, 14, 2.4).screw2(-92, -22, 14, 2.4)
	_slots(d, 28, 25, {"trg_y": -25, "saf_y": -22, "rel_y": -10, "port_x": -33, "port_y": 4, "rear_x": -96, "cut_x": -60, "feed_y": -42, "feed_x": -58, "well_x": -82, "well_y": -111, "aux_x": 70, "aux_y": -28})
	for i in 3:
		d.slot("rail_top_%d" % (i + 1), -60 + i * 60, 25.0, 0, 0, 0, 0, Vector3.ONE * 0.9)
	d.slot("stock", -122, 1, 0, 0, 0, 0, Vector3.ONE * 0.8)

# Slide with a dot sight grown out of its back: hooded window, battery door, melted no-snag shape.
static func rcv_reflex_slide(d: Draw) -> void:
	d.z("polymer").body([90, -9, 0, 88, -22, 6, 34, -24, 5, -26, -24, 10, -35, -40, 12, -54, -108, 5, -101, -104, 8, -83, -50, 20, -80, -32, 12, -92, -16, 6, -86, -9, 0], 25, 4.0)
	_guard(d, 36, -34, -22, -55, 14, 4.4)
	d.z("rubber").side2([-42, -48, 8, -58, -98, 6, -92, -95, 8, -78, -50, 10], 12, 14.8, 1.8, [Draw.oblong(-62, -60, 20, 3, 10), Draw.oblong(-65, -70, 20, 3, 10), Draw.oblong(-68, -80, 20, 3, 10), Draw.oblong(-71, -90, 20, 3, 10)], 1.0)
	d.z("metal").move("slide", "slide", Vector3(-1, 0, 0), 30, Vector3.ZERO, SLIDE)
	var scoop := [[54, -4, 3, 92, -4, 3, 98, 4, 3, 62, 4, 3], [-82, -5, 2, -62, -5, 2, -56, 8, 2, -76, 8, 2]]
	d.solid([104, -8.5, 0, 102, 8, 8, 92, 13.5, 6, -28, 13.5, 2, -30, 17, 1, -84, 17, 5, -88, -8.5, 0], -12.8, 12.8, 3.8, [], [[[-24, 2, 2, 6, 2, 2, 6, 11, 2, -24, 11, 2], 3.2, "hole"]] + scoop, scoop, 1.2)
	d.z("steel_bright").cx(-23, 5, 6.6, 6.2, 5.0, 0.5)
	# integral sight
	d.z("metal").sec([-14, 14, 2, 14, 14, 2, 14, 32, 6, 8, 39, 6, -8, 39, 6, -14, 32, 6], -50, -38, 1.2, [[-10.5, 19, 2, 10.5, 19, 2, 10.5, 31, 4, 6.5, 35.5, 4, -6.5, 35.5, 4, -10.5, 31, 4]])
	d.solid([-84, 15, 2, -40, 15, 2, -40, 32, 3, -52, 22, 8, -80, 20, 3], 10.4, 13.4, 0.8).solid([-84, 15, 2, -40, 15, 2, -40, 32, 3, -52, 22, 8, -80, 20, 3], -13.4, -10.4, 0.8)
	d.box(-82, -66, 15, 21, -9, 9, 2)
	d.z("glass").sec([-10.4, 19, 2, 10.4, 19, 2, 10.4, 31, 4, 6.5, 35.4, 4, -6.5, 35.4, 4, -10.4, 31, 4], -45, -43.6, 0)
	d.z("emissive_red").ball(-45.5, 27, 0, 0.9).box(-68, -65.6, 17.5, 18.8, -1.4, 1.4, 0.2)
	d.z("hole").turn([103.0, 7.4, 103.2, 7.4, 103.2, 0], 0, 0, 24)
	d.z("steel_dark").screw(-60, 18, 13.4, 1, 2.0).cz(-74, 18, -14.4, -13, 3.4, 0.4)
	d.text("REFLEX", 26, -1.6, 12.8, -1, 4.6).still()
	d.screw2(-10, -15, 12.5, 2.0, "pin", 0.5).z("steel_dark").cx(88, 102, 3.2, -14)
	_slots(d, 25, 14, {"saf_y": -17, "well_x": -78, "well_y": -106, "aux_x": 8, "aux_y": -24})
	d.b.anchors.erase("slot_sight_rear")
	d.b.anchors.erase("slot_optic_cut")
	d.slot("rail_under", 62, -22, 0, 180, 0, 0, Vector3.ONE * 0.8)
