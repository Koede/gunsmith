class_name OptCommon
extends RefCounted
## Pieces shared by the sights. The rail plane is y=0, the shooter's eye is at -X. Heights are to the middle of the glass.
## Every sight's shape is drawn in its own function; these are only the clamps, rings, dials, glass and sockets they share.

## Clamp that grips a 21 mm rail. bolts: "bolt" cross bolts, "lever" throw levers, "thumb" big thumb wheel, "none".
static func base(d: Draw, x0: float, x1: float, h := 7.0, zone := "alu", bolts := "bolt", n := 2, hw := 13.0) -> void:
	d.z(zone).sec([-hw, -3.4, 0.8, -hw + 2.6, -3.4, 0.4, -hw + 2.4, 0, 0.2, hw - 2.4, 0, 0.2, hw - 2.6, -3.4, 0.4, hw, -3.4, 0.8, hw, h * 0.55, 1.4, hw - 3.0, h, 1.2, -hw + 3.0, h, 1.2, -hw, h * 0.55, 1.4], x0, x1, 0.7)
	for i in n:
		var x: float = lerpf(x0, x1, (i + 0.5) / n)
		match bolts:
			"bolt":
				d.z("steel_dark").cz(x, 0.6, hw - 0.4, hw + 3.4, 3.4, 0.7).cz(x, 0.6, -hw - 1.6, -hw + 0.2, 2.6, 0.4)
				d.z("hole").solid(Draw.gon(x, 0.6, 1.7, 6), hw + 3.3, hw + 3.5, 0)
			"lever":
				d.z("steel_dark").cz(x, 0.8, hw - 0.4, hw + 3, 4.4, 0.7).solid([x - 3.6, 3.6, 2, x + 3, 4.4, 2, x + 17, 3.2, 1.6, x + 17, 0, 1.6, x + 3, -2.6, 2, x - 3.6, -2, 2], hw + 1, hw + 3.8, 0.7)
			"thumb":
				d.z("steel_dark").knurl("z", x, 0.8, hw - 0.4, hw + 7, 6.4, 18, 0.8, 0.8)

## Split ring round a tube of radius r whose middle is h above the rail.
static func ring(d: Draw, x: float, h: float, r: float, w := 12.0, zone := "alu", style := "split") -> void:
	d.z(zone).tube(x - w * 0.5, x + w * 0.5, r + 3.2, r - 0.3, h, 0, 0.6)
	var hw := minf(r * 0.62, 10.0)
	d.box(x - w * 0.5, x + w * 0.5, 2, h - r * 0.72, -hw, hw, 0.8)
	match style:
		"split":
			d.box2(x - w * 0.5 + 0.4, x + w * 0.5 - 0.4, h - 3.0, h + 3.0, r + 1.6, r + 7.4, 0.8)
			for s in [1.0, -1.0]:
				for k in ([-0.25, 0.25] if w > 9 else [0.0]):
					d.z("steel_dark").cy(x + w * k, (r + 5.0) * s, h + 2.6, h + 5.0, 1.8, 0.4)
		"cap":
			d.box(x - w * 0.5 + 0.4, x + w * 0.5 - 0.4, h + r + 1, h + r + 6, -5, 5, 1.0)
			d.z("steel_dark").cz(x, h + r + 3.4, -7, 7, 2, 0.4)
		"slab":
			d.box2(x - w * 0.5 + 0.4, x + w * 0.5 - 0.4, 2, h + 2, r * 0.5, r + 3.4, 1.0)
			d.z("steel_dark").screw2(x, h - r * 0.4, r + 3.4, 2.2)

## Turned tube with a recessed, coated lens at each end. prof is [x, r, ...] from the eye to the front.
static func tube(d: Draw, zone: String, h: float, prof: Array, rim := 2.0, deep := 5.0, segs := 32, coat := "lens_coat") -> void:
	var x0: float = prof[0]
	var r0: float = prof[1]
	var n := prof.size()
	var x1: float = prof[n - 2]
	var r1: float = prof[n - 1]
	var p := [x0 + deep, 0, x0 + deep, r0 - rim - 0.6, x0 + 0.4, r0 - rim, x0, r0 - rim * 0.5]
	p.append_array(prof)
	p.append_array([x1, r1 - rim * 0.5, x1 - 0.4, r1 - rim, x1 - deep, r1 - rim - 0.6, x1 - deep, 0])
	d.z(zone).turn(p, h, 0, segs, 28)
	lens(d, x0 + deep - 0.6, h, r0 - rim - 0.6, -1, coat)
	lens(d, x1 - deep + 0.6, h, r1 - rim - 0.6, 1, coat)

## Slightly domed coated glass. dir -1 faces the eye.
static func lens(d: Draw, x: float, h: float, r: float, dir := 1, coat := "lens_coat") -> void:
	var b := r * 0.1
	d.z("hole").cx(x - 0.3, x + 0.3, r, h, 0, 0)
	d.z(coat)
	if dir > 0:
		d.turn([x + 0.3, 0, x + 0.3, r, x + 0.3 + b * 0.6, r * 0.62, x + 0.3 + b, 0], h, 0, 24)
	else:
		d.turn([x - 0.3 - b, 0, x - 0.3 - b * 0.6, r * 0.62, x - 0.3, r, x - 0.3, 0], h, 0, 24)

## Adjustment dial growing out of the tube at (x, h). side: "up", "right" (+Z), "left".
static func dial(d: Draw, x: float, h: float, from: float, side := "up", r := 8.0, tall := 10.0, style := "knurl", zone := "steel_dark") -> void:
	var rx: float = {"up": 0.0, "right": 90.0, "left": -90.0}[side]
	d.at(x, h, 0, rx)
	var y0 := from - 3.0
	var y1 := from + tall
	match style:
		"knurl":
			d.z(zone).cy(0, 0, y0, from + 2, r * 0.86, 0.5).knurl("y", 0, 0, from + 1.6, y1, r, int(r * 3), 0.7, 0.8)
			d.z("mark_white").cy(0, 0, y1 - 0.1, y1 + 0.15, 0.9, 0)
		"cap":
			d.z(zone).turn_y([y0, 0, y0, r * 0.9, from + 1.6, r * 0.9, from + 1.8, r, y1 - 2.4, r, y1 - 0.8, r * 0.86, y1, r * 0.5, y1, 0], 0, 0, 24)
			d.z("steel_bright").box(-r * 0.6, r * 0.6, y1 - 0.4, y1 + 0.3, -0.7, 0.7, 0)
		"marked":
			d.z(zone).cy(0, 0, y0, from + tall * 0.42, r, 0.5).knurl("y", 0, 0, from + tall * 0.46, y1, r * 0.92, int(r * 3), 0.8, 0.8)
			d.z("mark_white")
			for i in 16:
				var a := i * 22.5
				d.at(x, h, 0, rx).at(x, h, 0, rx, 0, 0)
				d.xf = d.xf * Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(a), 0)), Vector3.ZERO)
				d.box(r - 0.3, r + 0.12, from + 0.6, from + (tall * 0.36 if i % 4 == 0 else tall * 0.22), -0.24, 0.24, 0)
		"low":
			d.z(zone).cy(0, 0, y0, y1, r, 1.0)
			d.z("hole").box(-r * 0.7, r * 0.7, y1 - 0.1, y1 + 0.1, -0.9, 0.9, 0)
	d.home()

## Zoom ring round the tube, with an optional fin.
static func zoom(d: Draw, x: float, w: float, h: float, r: float, fin := 0.0, ang := 60.0, zone := "rubber") -> void:
	d.z(zone).knurl("x", h, 0, x, x + w, r, 30, 0.9, 1.0)
	if fin > 0.0:
		d.at(0, h, 0, ang).z("steel_dark").solid([x + 1, r - 1, 0, x + w - 1, r - 1, 0, x + w * 0.7, r + fin, 1.6, x + w * 0.3, r + fin, 1.6], -2, 2, 0.6).home()

## Closed window frame standing across the line of sight: outer and inner are [z, y, r, ...] outlines.
static func frame(d: Draw, zone: String, x0: float, x1: float, outer: Array, inner: Array, glass := true, ch := 0.8) -> void:
	d.z(zone).sec(outer, x0, x1, ch, [inner])
	if glass:
		d.z("glass").sec(inner, (x0 + x1) * 0.5 - 0.6, (x0 + x1) * 0.5 + 0.6, 0)
	d.z(zone)

## Rounded window outline helper, centred on z=0.
static func pane(hw: float, y0: float, y1: float, r_low: float, r_top: float) -> Array:
	return [-hw, y0, r_low, hw, y0, r_low, hw, y1, r_top, -hw, y1, r_top]

## Glowing aiming mark floating in the window.
static func dot(d: Draw, x: float, h: float, r := 0.8, zone := "glow_red") -> void:
	d.z(zone).cx(x - 0.2, x + 0.2, r, h, 0, 0)

static func ring_mark(d: Draw, x: float, h: float, r: float, w := 0.4, zone := "glow_red") -> void:
	d.z(zone).tube(x - 0.15, x + 0.15, r, r - w, h, 0, 0)

## Sockets. ret [x, y, scale], front/rear [x, y, r] for lens accessories (made for a 20 mm radius), piggy [x, y].
static func sockets(d: Draw, ret: Array, front: Array, rear: Array, piggy: Array = []) -> void:
	if ret.size() > 0:
		d.slot("reticle", ret[0], ret[1], 0, 0, 0, 0, Vector3(1, ret[2], ret[2]))
	d.slot("opt_acc_1", front[0], front[1], 0, 0, 0, 0, Vector3.ONE * (float(front[2]) / 20.0))
	d.slot("opt_acc_2", rear[0], rear[1], 0, 0, 180, 0, Vector3.ONE * (float(rear[2]) / 20.0))
	if piggy.size() > 0:
		d.slot("piggy", piggy[0], piggy[1])
