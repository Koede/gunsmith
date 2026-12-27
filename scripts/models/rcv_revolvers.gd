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
	d.z("wood").side2([-68, -36, 10, -72, -56, 24, -73, -70, 14, -86, -113, 7, -112, -109, 7, -98, -66, 18, -90, -38, 9, -82, -32, 5], 9.8, 17.5, 4.5)
	d.z("brass").screw2(-87, -72, 17.4, 4.0, "slot", 0.6, "brass")
	d.z("metal").strap([-8, -39, -9, -52, -16, -64, -34, -69, -52, -64, -60, -52, -62, -42], 10, 4.0, 5)
	_hammer(d, -66, -20, 7.5)
	d.z("steel_dark").side2([-58, -8, 2, -44, -8, 2, -44, -3, 2, -56, 2, 2], 14, 16.4, 0.7)
	d.screw2(-12, -28, 9.8, 2.4, "slot", 0.5).screw2(-60, -28, 14.2, 2.4, "slot", 0.4).screw2(-56, 9, 9.8, 2.0, "slot", 0.4)
	d.z("steel_dark").box(-54, -4, 14.6, 15.8, -4.5, 4.5, 0.4)
	d.cx(-6, 6, 3.0, -12).tube(-3, 1.4, 12.5, 8.0, 0, 0, 0.4)
	d.text("MARSHAL", -28, 10.2, 10, -1, 2.8).text(".MAG", -28, -38, 10, 1, 2.6)
	_slots(d, 14.5, 15.8, {"cyl": 1.0})
