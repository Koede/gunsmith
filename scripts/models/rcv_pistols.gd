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
