class_name RcvCommon
extends RefCounted
## Sockets shared by the shoulder guns. Origin is the front face of the receiver on the bore line. Only positions live here;
## every receiver's shape is drawn by hand in its own function.
## o: hw (half width at the controls), rear (x of the stock face), top (y of the rail or sight plane), and overrides [x, y].

static func slots(d: Draw, o: Dictionary) -> void:
	var hw: float = o.get("hw", 20.0)
	var rear: float = o.get("rear", -217.0)
	var top: float = o.get("top", 30.0)
	var g: Array = o.get("grip", [-99.0, -58.0])
	var t: Array = o.get("trg", [-66.0, -32.0])
	var s: Array = o.get("saf", [-84.5, -34.5])
	var mw: Array = o.get("mag", [-13.0, -108.7])
	var pt: Array = o.get("port", [-134.0, 9.0])
	var st: Array = o.get("stock", [rear, 0.0, 0.0])
	d.slot("fu_1", o.get("fu", 5.0), 0)
	d.slot("handguard", o.get("hg", 15.5), 0)
	d.slot("stock", st[0], st[1], 0, 0, 0, st[2])
	d.slot("grip", g[0], g[1])
	d.slot("trigger_group", t[0], t[1])
	d.slot("selector", s[0], s[1], -hw, 0, 0, 0, Vector3(1, 1, (hw * 2.0 + 2.0) / 42.0))
	d.slot("bolt", o.get("bolt", -12.0), 0)
	if not d.b.anchors.has("slot_charging_handle"):       # bolt guns place the knob themselves, at the end of the bolt handle
		d.slot("charging_handle", o.get("chg", [rear + 12.0, 20.5])[0], o.get("chg", [0, 20.5])[1])
	d.slot("spring", rear + 55.0, 0)
	d.slot("buffer", rear + 12.0, 0)
	var rl: Array = o.get("rel", [-58.0, -14.0])
	d.slot("bolt_release", rl[0], rl[1], o.get("port_z", hw))
	d.slot("ejection_port", pt[0], pt[1], o.get("port_z", hw))
	d.slot("magwell", mw[0], mw[1], 0, 0, 0, mw[2] if mw.size() > 2 else 0.0)
	d.unit("feed", mw[0], mw[1], 0, mw[2] if mw.size() > 2 else 0.0, o.get("mag_scale", Vector3.ONE))
	d.slot("sight_rear", o.get("rear_x", rear + 32.0), top)
	d.slot("optic_cut", o.get("cut_x", -100.0), top)
	d.slot("aux_1", o.get("aux", [26.0, -34.0])[0], o.get("aux", [26.0, -34.0])[1])

## Three optic positions along a top rail.
static func rail3(d: Draw, x0: float, x1: float, top: float) -> void:
	for i in 3:
		d.slot("rail_top_%d" % (i + 1), lerpf(x0, x1, i * 0.5), top)

## Collar and thread that carry the barrel nut and the rear of the handguard.
static func collar(d: Draw, x0 := 4.0, x1 := 15.5, r := 18.2) -> void:
	d.z("alu").tube(x0, x0 + 6.0, r, 12.0)
	d.z("steel_dark").knurl("x", 0, 0, x0 + 6.0, x1, r - 1.0, 18, 1.2)

## Tail boss the stock tube screws into.
static func tail(d: Draw, rear: float, r := 18.8, y := 0.0) -> void:
	d.z("alu").cx(rear, rear + 13.0, r, y, 0, 1.2)
	d.z("steel_dark").tube(rear - 4.0, rear, r - 3.2, r - 6.0, y)

## Trigger guard strap from the magazine well (x0, y0) to the grip (x1, y1), bottom at yb.
static func guard(d: Draw, x0: float, y0: float, x1: float, y1: float, yb: float, w := 11.0, t := 3.8) -> void:
	d.strap([x0, y0, x0 - 2.5, lerpf(y0, yb, 0.55), x0 - 11.0, yb + 1.0, (x0 + x1) * 0.5, yb, x1 + 9.0, yb + 3.0, x1 + 1.0, lerpf(y1, yb, 0.6), x1, y1], w, t, 4)

const PORT_DOOR := [[0.0, 0.0], [0.15, 0.0], [0.25, 1.0], [0.75, 1.0], [0.88, 0.0], [1.0, 0.0]]

## The bolt seen through an open ejection port (cut the port 9 deep with a "hole" floor first).
static func breech(d: Draw, x0: float, x1: float, hw := 20.0, y := 9.0, r := 10.5) -> void:
	d.z("steel_bright").cx(x0 + 0.5, x1 - 12.0, r, y, hw - r - 1.8, 0.6)
	d.cx(x1 - 12.0, x1 - 1.0, r * 0.72, y, hw - r - 1.8, 0.8)
	d.z("steel_dark").cx(x1 - 16.0, x1 - 14.5, r + 0.25, y, hw - r - 1.8, 0.0)
	d.box(x1 - 34.0, x1 - 12.5, y - 1.8, y + 1.8, hw - 3.4, hw - 1.4, 0.4)
