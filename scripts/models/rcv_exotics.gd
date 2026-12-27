extends RefCounted
## Made-up prototypes: game flavour only. See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")
const PULSE := [[0.0, 0.0], [0.2, 1.0], [0.5, 1.0], [1.0, 0.0]]

# A caged glow tube over a white shell, brass coil rings that slide together as it charges, a sunburst dial for the mode.
static func rcv_solstice_arc(d: Draw) -> void:
	d.z("polymer").solid([-214, -10, 6, -196, -22, 8, 10, -22, 6, 10, -34, 6, -4, -44, 6, -8, -86, 3, -44, -86, 3, -40, -46, 6, -82, -46, 3, -88, -58, 3, -118, -58, 5, -138, -40, 14, -190, -40, 14, -214, -24, 6], -17, 17, 4.0, [],
		[[[-184, -34, 4, -146, -34, 4, -130, -28, 3, -184, -28, 3], 1.0, "emissive_white"]], [[[-184, -34, 4, -146, -34, 4, -130, -28, 3, -184, -28, 3], 1.0, "emissive_white"]])
	d.loft([[-214, 0, 0, 14, 15, 2.6], [-190, 2, 0, 24, 21, 2.6], [-150, 2, 0, 25, 22, 2.6], [-136, 2, 0, 23, 21, 2.6]], 2, 4)
	d.loft([[-20, 0, 0, 22, 21, 2.4], [-4, 0, 0, 23, 21.5, 2.4], [10, 0, 0, 18.5, 18.5, 2.0]], 1.5, 4)
	d.z("emissive_red").cx(-138, -18, 5.0)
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
	d.z("emissive_red").cz(-164, 2, -27.6, -26.8, 2.2, 0.2)
	# spine and heat gauge
	d.z("alu").body([-196, 22, 4, -8, 22, 4, -14, 32, 4, -186, 32, 5], 16, 2.0, [[-170, 25, 1, -30, 25, 1, -30, 29, 1, -170, 29, 1]], 0.8, "emissive_white")
	C.guard(d.z("alu"), -43, -58, -98, -57, -88, 11, 3.8)
	d.z("steel_dark").wire([Vector3(-8, -30, 18), Vector3(-30, -8, 24), Vector3(-90, -26, 21), Vector3(-134, -14, 21)], 2.4, 6)
	d.wire([Vector3(-8, -30, -18), Vector3(-30, -10, -24), Vector3(-90, -26, -21), Vector3(-134, -14, -21)], 2.4, 6)
	d.z("alu").box(-48, -4, -92, -85, -18, 18, 1.8)
	d.screw2(-64, -32, 17, 2.4, "pin", 0.4).screw2(-14, -52, 17, 2.8)
	d.text("SOLSTICE", -26, -74, 17, 1, 3.6).text("ARC-2", -26, -74, 17, -1, 3.6)
	C.collar(d, 8, 15.5, 17)
	C.tail(d, -224, 17)
	C.slots(d, {"hw": 17.0, "rear": -224, "top": 32, "mag": [-26, -92], "trg": [-64, -32], "saf": [-100, -40], "port": [-164, 4], "port_z": 22, "chg": [-206, 20], "aux": [-160, -40], "rear_x": -168, "cut_x": -80, "rel": [-60, -34]})
