extends RefCounted
## Shotgun barrels: wide bore, room for a tube magazine underneath (centre 27 mm below). See brl_common.gd.

const B := preload("res://scripts/models/brl_common.gd")
const BORE := 8.6

static func _root(d: Draw) -> void:
	d.z("steel_bright").cx(-22, 0.5, 10.4, 0, 0, 0.8).box(-18, -8, 8, 12, -4, 4, 0.8)
	d.z("steel_dark").cx(0, 17, 11.3, 0, 0, 0.4)

## Bead front sight base on the tube or rib.
static func _bead(d: Draw, x: float, top: float, r := 10.6) -> void:
	d.z("steel_dark").solid([x - 14, r - 1.4, 0, x + 10, r - 1.4, 0, x + 8, top, 1, x - 8, top, 1], -4, 4, 0.8)
	d.slot("sight_front", x, top)

## Ring that holds the tube magazine to the barrel.
static func _hanger(d: Draw, x: float, w := 12.0, zone := "steel_dark") -> void:
	d.z(zone).sec([-13, -13, 12, 13, -13, 12, 13, 13, 12, -13, 13, 12], x, x + w, 0.8, [d.circ(0, 0, 10, 24)]).sec([-15.5, -42.5, 14, 15.5, -42.5, 14, 15.5, -11.5, 10, -15.5, -11.5, 10], x, x + w, 0.8, [d.circ(0, -27, 12.6, 26)])

# Sawed-short alley gun: blunt tube wrapped in tape rings with a hacksaw-rough mouth.
static func brl_alley_sweeper(d: Draw) -> void:
	_root(d)
	d.z("metal")
	B.tube(d, [16, 13, 18, 13, 60, 12.6, 330, 11.4], BORE)
	d.z("fabric")
	for i in 5:
		d.at(230 + i * 9, 0, 0, 0, 0, 4).tube(0, 11, 12.6, 11).home()
	d.z("steel_bright").tube(325, 331, 11.7, 9.0)
	for i in 6:
		d.z("steel_dark").at(330.6, 0, 0, i * 60.0).box(0, 0.8, 9.4, 11, -1.4, 1.4, 0).home()
	_hanger(d, 190)
	_bead(d, 306, 16, 11.4)

# Riot barrel: straight tube with a bold steel heat shield on top, punched in a grid.
static func brl_riot_cylinder(d: Draw) -> void:
	_root(d)
	d.z("metal")
	B.tube(d, [16, 12.6, 430, 11.4, 434, 12.4, 450, 12.4], BORE)
	var ws := []
	for i in 9:
		for a in [48, 90, 132]:
			ws.append(d.win(76 + i * 26, a, 16, 7, 3))
	d.z("steel_dark").shell([-15.6, -2, 0, 15.6, -2, 0, 15.6, 6, 5, 11, 15.6, 5, -11, 15.6, 5, -15.6, 6, 5], 52, 312, 1.5, ws)
	d.box2(60, 72, -8, 2, 14.0, 16.4, 0.8).box2(290, 302, -8, 2, 14.0, 16.4, 0.8)
	_hanger(d, 250)
	_bead(d, 410, 18, 11.6)
	d.slot("choke", 450, 0)

# Walking hunter: long, slim, straw-bronzed bands and a plain brass bead ramp.
static func brl_field_barrel(d: Draw) -> void:
	_root(d)
	d.z("metal")
	B.tube(d, [16, 13.4, 40, 13.2, 120, 11.6, 560, 10.4, 640, 10.8, 650, 10.8], BORE)
	d.z("brass").tube(50, 53, 13.6, 12).tube(58, 59.6, 13.4, 12).tube(630, 634, 11.4, 10)
	_hanger(d, 214, 10)
	d.z("steel_dark").solid([596, 9, 0, 628, 9, 0, 624, 16, 1, 612, 16, 1], -3.4, 3.4, 0.6)
	d.slot("sight_front", 618, 16)
	d.slot("choke", 650, 0)

# Skeet: airy ventilated rib on short posts running the full tube, white centre stripe.
static func brl_skeet_vent(d: Draw) -> void:
	_root(d)
	d.z("steel_dark")
	B.tube(d, [16, 12.8, 100, 11.8, 684, 10.4, 700, 10.8], BORE)
	var ws := []
	for i in 15:
		ws.append(Draw.oblong(52 + i * 43, 13.6, 34, 4.2, 0, 1.6))
	d.z("nickel").solid([22, 10, 0, 694, 9.4, 0, 694, 18.4, 1, 22, 18.4, 1], -4.4, 4.4, 0.5, ws)
	d.z("mark_white").box(30, 690, 18.2, 18.7, -0.8, 0.8, 0)
	_hanger(d, 214, 10)
	d.slot("sight_front", 676, 18.4)
	d.slot("choke", 700, 0)

# Trap: tall stepped high rib with swept struts, blue anodised deck, twin beads.
static func brl_trap_long(d: Draw) -> void:
	_root(d)
	d.z("nickel")
	B.tube(d, [16, 13, 90, 12, 748, 10.6, 760, 11], BORE)
	for i in 13:
		var x := 60.0 + i * 54
		d.z("steel_dark").solid([x, 9.6, 0, x + 10, 9.6, 0, x + 20, 25, 0, x + 12, 25, 0], -3, 3, 0.6)
	d.z("paint_blue").box(40, 752, 24, 28, -5, 5, 0.8)
	for i in 22:
		d.z("steel_dark").box(46 + i * 32, 60 + i * 32, 27.8, 28.5, -3.4, 3.4, 0.1)
	d.z("brass").ball(390, 29, 0, 1.8)
	_hanger(d, 214, 10)
	d.slot("sight_front", 736, 28.4)
	d.slot("choke", 760, 0)

# Turkey tube: broken bark pattern of brown and green patches, tight choked-down snout.
static func brl_gobbler_tube(d: Draw) -> void:
	_root(d)
	d.z("paint_green")
	B.tube(d, [16, 13, 90, 12.4, 520, 11.6, 552, 9.8, 560, 9.8], 6.4)
	d.z("steel_dark")
	B.tube(d, [558, 11.4, 562, 12.4, 604, 12.4, 610, 11], 6.0)
	for i in 5:
		d.box2(568 + i * 7, 571 + i * 7, -5, 5, 11.4, 12.8, 0.3)
	for i in 16:
		var a := float((i * 137) % 360)
		d.z("leather" if i % 2 else "fabric").at(0, 0, 0, a).solid([40 + i * 29, 11, 0, 58 + i * 29, 10.8, 0, 66 + i * 29, 12.9, 0, 52 + i * 29, 13.2, 0, 36 + i * 29, 12.9, 0], -4.6, 4.6, 0.6).home()
	_hanger(d, 214, 12)
	d.z("glow_green").box(520, 548, 15.4, 17.2, -1.2, 1.2, 0.4)
	_bead(d, 534, 15.6, 11.6)

# Rifled slug barrel: twisted outer flutes that hint at the bore, cantilever scope shelf over the breech.
static func brl_full_rifled_slug(d: Draw) -> void:
	_root(d)
	d.z("metal")
	B.tube(d, [16, 13.4, 548, 12.4, 550, 11.4], BORE)
	d.z("steel_bright")
	for k in 6:
		var pts := []
		for i in 25:
			var a := i * 0.16 + k * TAU / 6
			pts.append(Vector3(240 + i * 11.6, sin(a) * 12.4, cos(a) * 12.4))
		d.wire(pts, 1.0, 1, 5)
	d.z("steel_dark").tube(232, 240, 13.8, 12).tube(520, 528, 13.8, 11)
	d.z("steel_bright")
	for k in 6:
		d.at(549.6, 0, 0, k * 60.0 + 12).box(0, 0.7, 7.4, 10.4, -1.2, 1.2, 0).home()
	_hanger(d, 200)
	d.z("steel_dark").solid([484, 11, 1, 516, 11, 1, 512, 18, 1, 490, 18, 1], -5, 5, 0.8)
	d.slot("sight_front", 501, 18)

# Long-chamber magnum: swollen breech bulb with ring fins, big shell stamp, long plain tube.
static func brl_magnum_chamber(d: Draw) -> void:
	_root(d)
	d.z("steel_dark")
	B.tube(d, [16, 13, 22, 16.6, 104, 16.6, 128, 13.2, 684, 11.8, 688, 12.8, 700, 12.8], BORE + 0.6)
	for i in 4:
		d.z("metal").tube(30 + i * 9, 35 + i * 9, 17.8, 16)
	d.z("paint_red").tube(108, 112, 16.4, 13).tube(116, 118, 15.4, 13)
	_hanger(d, 214, 14)
	_hanger(d, 300, 8)
	_bead(d, 660, 17, 11.8)

# Breacher: toothed standoff crown with gas slots so the mouth never seals on a door.
static func brl_breacher_standoff(d: Draw) -> void:
	_root(d)
	d.z("metal")
	B.tube(d, [16, 12.8, 340, 11.8], BORE)
	d.z("steel_dark").tube(328, 346, 15.6, 11, 0, 0, 1)
	for i in 8:
		d.at(0, 0, 0, i * 45.0).solid([344, 10.6, 0, 390, 10.6, 0, 400, 12.6, 0, 394, 15.4, 0, 344, 15.4, 0], -3.2, 3.2, 0.6).home()
	d.tube(366, 372, 15.0, 10.8)
	d.z("paint_orange").tube(332, 337, 16.0, 15)
	d.z("steel_dark").box2(300, 326, -3, 3, 11, 13.4, 0.8)
	_hanger(d, 210)
	_bead(d, 300, 18, 11.8)

# Youth: short light tube in a soft orange sleeve with finger rings and a big easy bead.
static func brl_youth_light(d: Draw) -> void:
	_root(d)
	d.z("steel_bright")
	B.tube(d, [16, 11.8, 60, 11, 510, 10.0, 520, 10.0], BORE)
	d.z("paint_orange").turn([360, 9.6, 361, 12, 366, 13, 372, 12.2, 378, 13, 384, 12.2, 390, 13, 396, 12.2, 402, 13, 408, 12, 409, 9.6], 0, 0, 30)
	d.z("mark_white").tube(420, 424, 10.8, 9.6).tube(430, 432, 10.8, 9.6)
	_hanger(d, 200, 10, "paint_orange")
	d.z("paint_orange").solid([486, 8.6, 0, 508, 8.6, 0, 506, 16, 2, 494, 16, 2], -4, 4, 1.0)
	d.slot("sight_front", 500, 16)

# Gale: swirl-cut ports in two spirals on the upper half, wind scroll collar.
static func brl_vent_port_gale(d: Draw) -> void:
	_root(d)
	d.z("steel_dark").cx(400, 640, 9.0, 0, 0, 0.3)
	var ws := []
	for i in 9:
		ws.append(d.win(470 + i * 15, 40 + i * 11.0, 11, 5, 2.4, 30))
		ws.append(d.win(470 + i * 15, 140 - i * 11.0 + (6 if i == 4 or i == 5 else 0), 11, 5, 2.4, -30) if i not in [4, 5] else d.win(470 + i * 15, 270, 11, 5))
	d.z("nickel")
	B.tube(d, [16, 13.2, 70, 12.8, 450, 11.8, 452, 11.8], BORE)
	d.shell(d.circ(0, 0, 11.8, 32), 450, 632, 2.0, ws)
	B.tube(d, [630, 12.6, 646, 12.6, 650, 11.4], BORE)
	var sw := []
	for k in 26:
		sw.append(Vector3(110 + cos(k * 0.5) * (1 + k * 0.5), sin(k * 0.5) * (0.6 + k * 0.16), 12.9))
	d.z("steel_dark").wire(sw, 0.8, 2, 5)
	_hanger(d, 214, 10)
	_bead(d, 428, 17, 12)

# Gas bleed: twin fat gas cylinders slung beneath, cross-bolted block and cooling collars.
static func brl_thumper_gas_bleed(d: Draw) -> void:
	_root(d)
	d.z("metal")
	B.tube(d, [16, 12.8, 688, 11.4, 690, 12.2, 700, 12.2], BORE)
	d.z("steel_dark").solid([318, -40, 4, 372, -40, 4, 376, 13, 4, 314, 13, 4], -15, 15, 2.6, [], Draw.grooves(324, 366, 5, -34, 4, 4, 0, 2), Draw.grooves(324, 366, 5, -34, 4, 4, 0, 2), 1.8)
	d.z("steel_bright")
	for zz in [8.4, -8.4]:
		d.cx(280, 412, 5.6, -20, zz, 1.4).z("brass").cx(410, 418, 6.4, -20, zz, 1).z("steel_bright")
	d.z("steel_dark").cz(345, -8, -18, 18, 4, 1)
	for i in 6:
		d.z("nickel").tube(440 + i * 11, 445 + i * 11, 14.4, 11)
	d.z("hole").cy(345, 0, 12.4, 13.3, 4, 0)
	_bead(d, 660, 17, 11.6)
