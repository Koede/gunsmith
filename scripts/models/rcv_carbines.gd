extends RefCounted
## Carbine receivers. See rcv_common.gd for the socket layout.

const C := preload("res://scripts/models/rcv_common.gd")

# Runner's gun: everything swept forward, sides cut out into raked struts, short tail.
static func rcv_sprint_carbine(d: Draw) -> void:
	var port := [-138, 0, 2, -86, 0, 2, -82, 19, 2, -134, 19, 2]
	d.z("alu").solid([-176, -20, 1, 4, -20, 1, 4, 12, 4, -10, 24, 4, -160, 24, 4, -176, 10, 6], -18.5, 18.5, 1.8, [],
		[[port, 9.0, "hole"]] + Draw.grooves(-72, -10, 4, -13, 12, 8, 10, 2) + [[-168, -13, 2, -146, -13, 2, -142, 14, 3, -154, 14, 3, -168, 4, 4]],
		Draw.grooves(-150, -10, 9, -13, 12, 8, 10, 2) + [[-168, -13, 2, -160, -13, 2, -154, 10, 2, -168, 2, 3]], 1.8, "polymer")
	C.breech(d, -137, -84, 18.5, 9.5, 9.5)
	d.z("alu").rail(-158, 6, 24)
	d.z("polymer").solid([-176, -20, 0, 34, -20, 0, 26, -40, 5, 10, -46, 3, 4, -98, 2, 8, -103, 1, -46, -103, 1, -46, -98, 2, -38, -46, 8, -80, -46, 3, -84, -56, 2, -116, -56, 5, -134, -40, 10, -176, -34, 8], -17.5, 17.5, 2.4,
		[[-160, -28, 3, -140, -34, 3, -128, -26, 3, -160, -25, 1]], [[[-36, -92, 3, -2, -92, 3, 2, -56, 3, -28, -56, 3], 1.0, ""]], [[[-36, -92, 3, -2, -92, 3, 2, -56, 3, -28, -56, 3], 1.0, ""]])
	d.z("rubber")
	for i in 5:
		d.box2(-34 + i * 1.4, -4 + i * 1.4, -88 + i * 7, -85 + i * 7, 16, 17.9, 0.7)
	C.guard(d.z("polymer"), -44, -58, -96, -56, -88, 12, 4.2)
	d.z("steel_bright").screw2(24, -30, 17.5, 3.0, "pin", 0.9, "steel_bright").screw2(-166, -28, 17.5, 3.0, "pin", 0.9, "steel_bright").screw2(-64, -31, 17.5, 2.3, "pin", 0.4)
	d.z("steel_dark").cz(-34, -51, 16.5, 22, 5.4, 1.2)
	d.z("alu").move("charge_tab", "slide", Vector3(-1, 0, 0), 46, Vector3.ZERO, C.PORT_DOOR)
	d.solid([-30, 14, 2, -14, 14, 2, -8, 22, 1, -26, 22, 1], -26, -18, 1.0).still()
	d.text("SPRINT", -108, -34, 17.5, -1, 5.0)
	C.collar(d)
	C.tail(d, -188, 18.0)
	C.slots(d, {"hw": 17.5, "rear": -188, "top": 29.6, "mag": [-19, -103], "trg": [-64, -31], "saf": [-88, -32], "port": [-110, 9], "port_z": 18.5, "chg": [-176, 19], "aux": [-160, -36], "rear_x": -150, "cut_x": -84, "grip": [-95, -56], "rel": [-54, -14]})
	C.rail3(d, -138, -18, 29.6)
