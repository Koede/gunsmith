class_name BrlCommon
extends RefCounted
## Pieces shared by the barrels. Mount is the shoulder at x=0; everything up to x=16 stays inside a 11.5 mm radius because the
## receiver's collar goes round it. Each barrel's own outline is drawn by hand in its own function.

## Turned tube with a visible bore: prof is [x, r, x, r, ...] from the breech to the muzzle.
static func tube(d: Draw, prof: Array, bore := 3.0, segs := 32) -> void:
	var last: float = prof[prof.size() - 2]
	var pts := prof.duplicate()
	pts.append_array([last, bore + 1.2, last - 1.6, bore, prof[0], bore, prof[0], prof[1]])
	d.turn(pts, 0, 0, segs)

## Lugged tail that goes into the receiver.
static func root(d: Draw, r := 10.4, lugs := 6) -> void:
	d.z("steel_bright").cx(-22, 0.5, r - 2.2, 0, 0, 0.8)
	for i in lugs:
		d.at(0, 0, 0, i * 360.0 / lugs).box(-20, -13, r - 3.4, r, -2.2, 2.2, 0.5).home()

## Threaded nose; the muzzle device seats on its shoulder.
static func nose(d: Draw, l: float, bore := 3.0, r := 6.6, slot := "muzzle") -> void:
	d.z("steel_bright")
	var p := [l - 17, r]
	for i in 7:
		p.append_array([l - 15.5 + i * 2, r, l - 14.8 + i * 2, r - 0.7, l - 14.2 + i * 2, r - 0.7, l - 13.5 + i * 2, r])
	p.append_array([l - 0.8, r, l, r - 0.8, l, bore + 0.8, l - 1.6, bore, l - 17, bore])
	d.turn(p, 0, 0, 24)
	d.slot(slot, l - 16, 0)

## Front sight tower: ring round the tube, tapered post up to a small flat, socket on the flat.
static func sight(d: Draw, x: float, r: float, top := 24.0, zone := "steel_dark", wide := 9.0) -> void:
	d.z(zone).tube(x - 11, x + 11, r + 2.6, r - 0.4, 0, 0, 0.8)
	d.solid([x - 12, r - 1, 1, x + 11, r - 1, 1, x + 8, top, 1, x - 8, top, 1], -wide * 0.5, wide * 0.5, 0.8)
	d.box(x - 9, x + 9, top - 2.6, top, -7.5, 7.5, 0.8)
	d.slot("sight_front", x, top)
