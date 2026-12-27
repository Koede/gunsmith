extends RefCounted
## Red dots, reflex and holographic sights. See opt_common.gd. Slide-cut sights stand on a flat plate at y=0;
## the rail ones carry their own clamp. Windows are clear with a glowing mark inside.

const O := preload("res://scripts/models/opt_common.gd")

## Flat footprint for sights that bolt straight to a cut slide.
static func _sole(d: Draw, zone: String, x0: float, x1: float, hw: float, h: float) -> void:
	d.z(zone).plan([x0, -hw, 3, x1, -hw, 2, x1, hw, 2, x0, hw, 3], -0.6, h, 0.8)

static func _sock(d: Draw, x0: float, x1: float, h: float, r: float) -> void:
	O.sockets(d, [(x0 + x1) * 0.5, h, r / 10.0], [x1, h, r + 1.6], [x0, h, r + 1.6])

# ---------------------------------------------------------------- red dots

# Tiny open emitter: a wire-thin arch over a little wedge.
static func opt_nibble_micro_dot(d: Draw) -> void:
	_sole(d, "alu", -20, 20, 11, 5)
	d.z("alu").solid([-20, 4, 2, 6, 4, 1, 4, 9, 2, -16, 8, 2], -10, 10, 1.2)
	O.frame(d, "alu", 10, 15, [-12, 1, 2, 12, 1, 2, 12, 22, 8, -12, 22, 8], [-10, 7, 1.4, 10, 7, 1.4, 10, 20, 6.4, -10, 20, 6.4])
	d.z("glow_red").box(3.6, 4.2, 6.6, 7.8, -0.7, 0.7, 0)
	d.z("steel_dark").screw2(-10, 5, 10, 1.6)
	O.dot(d, 12.6, 14)
	_sock(d, 8, 15, 14, 9)

# Sealed duty reflex: a closed box with a rounded roof, glass at both ends, big side buttons.
static func opt_husk_enclosed_duty(d: Draw) -> void:
	_sole(d, "metal", -23, 23, 13, 4)
	O.frame(d, "metal", -22, 22, [-14, 2, 2, 14, 2, 2, 15, 20, 8, 8, 28, 5, -8, 28, 5, -15, 20, 8], [-10.6, 8, 2, 10.6, 8, 2, 10.6, 24, 5, -10.6, 24, 5], false, 1.6)
	for x in [-19, 19]:
		d.z("lens_coat" if x > 0 else "glass").sec([-10.6, 8, 2, 10.6, 8, 2, 10.6, 24, 5, -10.6, 24, 5], x - 0.6, x + 0.6, 0)
	d.z("rubber").side2(Draw.oblong(-8, 10, 11, 6), 14, 16.4, 0.9)
	d.z("steel_dark").screw2(10, 9, 14.2, 2.4)
	d.box(-10, 10, 27.4, 29.6, -4, 4, 0.8)
	O.dot(d, 17, 16)
	_sock(d, -22, 22, 16, 9.6)

# Panorama: very wide low window with swept corners, slim deck.
static func opt_wideglass_panorama(d: Draw) -> void:
	_sole(d, "alu", -26, 28, 15, 5)
	d.z("alu").solid([-26, 4, 2, 12, 4, 1, 10, 9, 2, -20, 9, 3], -13, 13, 1.6)
	O.frame(d, "alu", 14, 21, [-21, 2, 3, 21, 2, 3, 24, 16, 6, 17, 31, 9, -17, 31, 9, -24, 16, 6], [-18.6, 8, 2, 18.6, 8, 2, 21.4, 16, 5, 15.6, 28.8, 8, -15.6, 28.8, 8, -21.4, 16, 5])
	d.z("rubber").cy(-14, 0, 8.6, 10.6, 5, 0.8)
	d.z("glow_red").box(9.6, 10.4, 7, 8.4, -0.8, 0.8, 0)
	O.dot(d, 17.8, 18)
	_sock(d, 12, 21, 18, 13)

# Slip dot: slide-hugging wedge with cocking-style serrations and a stubby half-round hood.
static func opt_pistol_slip_dot(d: Draw) -> void:
	d.z("nickel").solid([-22, -0.6, 1, 22, -0.6, 1, 20, 6, 2, 8, 8, 3, -14, 5, 3, -22, 4, 2], -11.6, 11.6, 1.2)
	for i in 5:
		d.z("steel_dark").solid(Draw.oblong(-17 + i * 3.6, 3, 6, 1.3, 75), -12.0, -11.4, 0).solid(Draw.oblong(-17 + i * 3.6, 3, 6, 1.3, 75), 11.4, 12.0, 0)
	O.frame(d, "nickel", 12, 20, [-11.6, 3, 1, 11.6, 3, 1, 11.6, 13, 0, 8, 20.6, 6, -8, 20.6, 6, -11.6, 13, 0], [-9.4, 7.6, 1, 9.4, 7.6, 1, 9.4, 13, 0, 6.8, 18.4, 5, -6.8, 18.4, 5, -9.4, 13, 0])
	O.dot(d, 16.6, 13, 1.0, "glow_green")
	_sock(d, 10, 20, 13, 8)

# Solar sipper: a slanting solar roof running back over the deck.
static func opt_solar_sipper(d: Draw) -> void:
	O.base(d, -20, 20, 7, "alu", "bolt", 1)
	d.z("alu").box(-20, 20, 6, 12, -13, 13, 1.6)
	O.frame(d, "alu", 8, 15, O.pane(14, 10, 35, 2, 5), O.pane(11.6, 14, 32, 1.4, 3.6))
	d.solid([-20, 28, 1, 15, 35, 1, 15, 38, 1, -20, 31, 1], -14, 14, 0.8).box2(-18, -15, 11, 30, 11, 13.6, 0.6)
	d.at(-2.5, 34.5, 0, 0, 0, 11.3).z("screen").box(-15, 15, -0.1, 0.5, -12, 12, 0.2)
	d.z("steel_bright")
	for i in 5:
		d.box(-15 + i * 7.5 - 0.2, -15 + i * 7.5 + 0.2, 0.4, 0.7, -12, 12, 0)
	d.home()
	O.dot(d, 11.8, 22, 0.8, "glow_amber")
	_sock(d, 8, 15, 22, 10)

# Cat eye: two pointed "ears" on the hood and a slit pupil sensor in front.
static func opt_cat_eye_dimmer(d: Draw) -> void:
	O.base(d, -18, 18, 7, "alu", "bolt", 1)
	d.z("polymer").box(-19, 19, 6, 13, -12, 12, 2)
	O.frame(d, "polymer", 4, 15, [-13, 11, 2, 13, 11, 2, 15, 26, 4, 14, 40, 1, 7, 34, 3, -7, 34, 3, -14, 40, 1, -15, 26, 4], [-10, 15, 3, 10, 15, 3, 11, 25, 5, 6, 31.4, 5, -6, 31.4, 5, -11, 25, 5])
	d.z("glow_amber").at(19.2, 9.6, 0).sec([0, -2.8, 1, 5, 0, 0.4, 0, 2.8, 1, -5, 0, 0.4], -0.4, 0.4, 0.1).home()
	d.z("hole").box(19.4, 19.9, 7.2, 12, -0.6, 0.6, 0)
	O.dot(d, 10, 23, 0.7, "glow_green")
	_sock(d, 4, 15, 23, 10)

# Size switch: round micro tube with a chunky two-way rocker on top.
static func opt_size_switch_dot(d: Draw) -> void:
	O.base(d, -18, 18, 7, "alu", "thumb", 1)
	d.z("alu").box(-12, 12, 6, 14, -8, 8, 1.4)
	d.shell(d.circ(0, 0, 14.6, 32), -20, 20, 2.0, [], 26)
	d.z("glass").cx(17, 18, 12.4, 26, 0, 0).cx(-18, -17, 12.4, 26, 0, 0)
	d.z("steel_dark").box(-13, 13, 39, 43, -7, 7, 1.4)
	d.move("rocker", "rotate", Vector3(0, 0, 1), 16, Vector3(0, 44, 0), [[0.0, 0.0], [0.45, 1.0], [0.55, 1.0], [1.0, 0.0]]).z("paint_red").solid([-11, 46, 2, 0, 43.6, 1, 11, 46, 2, 11, 42, 1, -11, 42, 1], -5, 5, 0.8).still()
	d.z("mark_white").cy(-7, 0, 45.2, 46.2, 0.8, 0).cy(7, 0, 45.2, 46.2, 2, 0)
	O.dot(d, 12, 26, 1.2)
	_sock(d, -20, 20, 26, 11.4)

# Hybrid: square window with a circle and dot, faceted sides and heat-sink fins behind.
static func opt_ring_and_dot_hybrid(d: Draw) -> void:
	O.base(d, -20, 20, 7, "alu", "bolt", 2)
	d.z("alu").solid([-22, 6, 2, 20, 6, 2, 20, 13, 1, 4, 14, 1, -6, 20, 3, -22, 20, 3], -13, 13, 1.6)
	for i in 5:
		d.z("steel_dark").box(-20 + i * 3, -18.8 + i * 3, 19, 23, -11, 11, 0.3)
	O.frame(d, "alu", 8, 16, [-15, 12, 1, 15, 12, 1, 17, 26, 1, 12, 40, 2, -12, 40, 2, -17, 26, 1], [-12.4, 16, 1, 12.4, 16, 1, 14.2, 26, 1, 10, 37.4, 1, -10, 37.4, 1, -14.2, 26, 1])
	O.ring_mark(d, 12.8, 26, 5.4)
	O.dot(d, 12.8, 26, 0.7)
	_sock(d, 8, 16, 26, 11)

# Rusted barn: patched copper-brown tube, taped battery, a cracked corner and mismatched screws.
static func opt_rusted_barn_dot(d: Draw) -> void:
	O.base(d, -20, 18, 7, "copper", "bolt", 1)
	d.z("copper").box(-10, 10, 6, 14, -7, 7, 0.6)
	d.shell([-14, 12, 3, 14, 12, 3, 15, 36, 5, -14, 38, 3], -22, 18, 1.8, [])
	d.z("glass").sec([-12, 14, 2, 12, 14, 2, 13, 34, 4, -12, 36, 2], 13, 14, 0)
	d.z("metal").box2(-6, 8, 20, 32, 13.6, 15.6, 0.4)
	for p in [[-4, 22], [6, 22], [-4, 30], [6, 30]]:
		d.z("steel_bright").screw(p[0], p[1], 15.6, 1, 1.4, "slot").screw(p[0], p[1], 15.6, -1, 1.4, "hex")
	d.z("nickel").cx(-20, 6, 5, 40, 4, 1)
	d.z("fabric").tube(-16, -11, 5.8, 4.8, 40, 4).tube(-3, 2, 5.8, 4.8, 40, 4)
	d.z("paint_red").wire([Vector3(6, 40, 4), Vector3(12, 42, 5), Vector3(14, 38, 6)], 0.8, 4)
	O.dot(d, 12.6, 25, 1.4)
	_sock(d, -22, 18, 25, 11)

# Shake awake: rounded pebble with a hanging motion bead in a side window.
static func opt_shake_awake_motion_dot(d: Draw) -> void:
	O.base(d, -18, 18, 7, "alu", "bolt", 1)
	d.z("polymer").loft([[-22, 14, 0, 7, 11, 2.4], [-10, 15, 0, 9, 14, 2.6], [8, 15, 0, 9, 14, 2.6], [18, 13, 0, 6, 11, 2.4]], 3, 5)
	O.frame(d, "polymer", 2, 12, [-13, 14, 4, 13, 14, 4, 13, 39, 12, -13, 39, 12], [-10.4, 20, 3, 10.4, 20, 3, 10.4, 36.4, 9.6, -10.4, 36.4, 9.6])
	d.z("hole").side2(d.circ(-11, 15, 5, 20), 13, 13.9, 0)
	d.move("bead", "rotate", Vector3(0, 0, 1), 40, Vector3(-11, 19, 0), [[0.0, 0.0], [0.2, 1.0], [0.45, -0.8], [0.7, 0.5], [1.0, 0.0]]).z("glow_blue").side2(d.circ(-11, 13, 1.8), 13.6, 14.8, 0.3).still()
	d.z("steel_bright").side2(Draw.gon(-11, 15, 5.8, 20), 13.0, 14.6, 0.2, [], 0.8, "", [d.circ(-11, 15, 4.8, 20)])
	O.dot(d, 7, 27)
	_sock(d, 2, 12, 27, 10)

# Blast shield: long sloped visor hood with flared sides and drain slots.
static func opt_blast_shield_dot(d: Draw) -> void:
	O.base(d, -22, 22, 7, "metal", "bolt", 2)
	d.z("metal").box(-22, 22, 6, 13, -13, 13, 1.4)
	O.frame(d, "metal", 4, 12, O.pane(14.6, 11, 37, 2, 5), O.pane(11.6, 16, 34, 1.4, 3))
	d.solid([4, 34, 0, 40, 40, 2, 40, 43, 2, -6, 41, 2, -6, 37, 1], -17, 17, 1.0)
	for s in [1.0, -1.0]:
		var a: float = 14.4 * s
		var b: float = 17 * s
		d.solid([4, 12, 1, 18, 12, 1, 40, 41, 1, 4, 38, 1], minf(a, b), maxf(a, b), 0.7, [Draw.oblong(12, 20, 9, 3, 90), Draw.oblong(18, 24, 10, 3, 90), Draw.oblong(24, 30, 9, 3, 90)])
	O.dot(d, 8.6, 24)
	_sock(d, 4, 12, 24, 10.6)

# Magnetic quick-dot: a puck base with a horseshoe magnet and a lift-off window.
static func opt_magnetic_quick_dot(d: Draw) -> void:
	O.base(d, -18, 18, 6, "metal", "none", 0)
	for s in [1.0, -1.0]:
		d.z("paint_red").box2(-16, 4, 5, 13, 5, 13, 1.4) if s > 0 else d.z("steel_bright").box2(-20, -15, 5, 13, 5, 13, 0.8)
	d.z("paint_red").box(2, 12, 5, 13, -13, 13, 2)
	d.move("lift", "slide", Vector3(0, 1, 0), 9, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]])
	d.z("alu").box(-18, 14, 13.4, 18, -12, 12, 1.4)
	O.frame(d, "alu", 4, 11, [-12, 17, 2, 12, 17, 2, 12, 40, 11, -12, 40, 11], [-9.8, 21, 2, 9.8, 21, 2, 9.8, 38, 9, -9.8, 38, 9])
	O.dot(d, 7.8, 29)
	d.still()
	_sock(d, 4, 11, 29, 9.6)

# Two-tone: twin round dials, one red and one green, flanking an oval window.
static func opt_two_tone_dot(d: Draw) -> void:
	O.base(d, -18, 18, 7, "alu", "bolt", 1)
	d.z("alu").box(-19, 19, 6, 14, -12, 12, 2)
	O.frame(d, "alu", 3, 13, [-18, 13, 9, 18, 13, 9, 18, 37, 11, -18, 37, 11], [-15, 16.4, 7, 15, 16.4, 7, 15, 34.4, 9, -15, 34.4, 9])
	d.z("paint_red").knurl("z", -10, 10, 11, 18, 6.4, 18, 0.7)
	d.z("paint_green").knurl("z", -10, 10, -18, -11, 6.4, 18, 0.7)
	O.dot(d, 7.6, 25, 0.9, "glow_red")
	O.ring_mark(d, 8, 25, 2.6, 0.5, "glow_green")
	_sock(d, 3, 13, 25, 11)

# Crown glass: jeweller's sight with a gold coronet rim and faceted crystal window.
static func opt_crown_glass_luxury(d: Draw) -> void:
	_sole(d, "nickel", -23, 23, 13, 6)
	d.z("nickel").loft([[-22, 8, 0, 4, 11, 2.6], [-6, 9, 0, 6, 12.6, 2.6], [8, 8, 0, 5, 12, 2.6]], 2.4, 4)
	O.frame(d, "brass", 9, 16, Draw.gon(0, 18, 16, 10, 0, 1.4), Draw.gon(0, 18, 13, 10, 0, 1))
	for i in 5:
		var a := deg_to_rad(36.0 + i * 27.0)
		d.at(12.5, 18 + sin(a) * 15.4, cos(a) * 15.4, 0, 0, 0).z("brass").turn_y([0, 0, 0, 2, 4, 0.6, 4.6, 1.2, 6, 0], 0, 0, 10).home()
	d.z("paint_blue").side2(Draw.gon(-6, 8.6, 2.6, 8, 22), 12, 13.2, 0.4)
	O.dot(d, 12.6, 18, 0.7)
	_sock(d, 9, 16, 18, 12)

# Pocket peek: barely there; a shallow slot-window with a thumbnail lip.
static func opt_pocket_peek_dot(d: Draw) -> void:
	d.z("polymer").solid([-18, -0.6, 1, 18, -0.6, 1, 18, 5, 3, -8, 5, 3, -18, 2.4, 2], -10, 10, 1.4)
	O.frame(d, "polymer", 8, 15, [-10, 3, 1, 10, 3, 1, 10, 13.4, 3, -10, 13.4, 3], [-8, 5.6, 1, 8, 5.6, 1, 8, 11.6, 2, -8, 11.6, 2])
	d.z("glow_red").box(5, 5.6, 4.6, 5.8, -0.6, 0.6, 0)
	d.z("steel_dark").cy(-9, 0, 4, 5.6, 3, 0.4)
	O.dot(d, 11.8, 8.6, 0.6)
	_sock(d, 8, 15, 8.6, 6.4)

# Sport pro: tall teardrop hoop in bright anodising, skeleton struts and side paddles.
static func opt_sport_pro_dot(d: Draw) -> void:
	_sole(d, "alu", -28, 26, 14, 5)
	O.frame(d, "paint_blue", 10, 16, [-15, 3, 3, 15, 3, 3, 21, 22, 8, 12, 40, 10, -12, 40, 10, -21, 22, 8], [-12.6, 7, 3, 12.6, 7, 3, 18.2, 22, 7, 10.4, 37.2, 9, -10.4, 37.2, 9, -18.2, 22, 7])
	for s in [1.0, -1.0]:
		d.z("alu").rod(Vector3(-24, 5, 10 * s), Vector3(11, 27, 18.6 * s), 1.7)
		d.z("paint_orange").at(-14, 6, 15 * s).plan([-8, -1, 1, 8, -1, 1, 5, 7 if s > 0 else -7, 2, -5, 7 if s > 0 else -7, 2] if s > 0 else [-8, 1, 1, -5, -7, 2, 5, -7, 2, 8, 1, 1], -1.4, 1.4, 0.4).home()
	d.z("hole").plan([-22, -6, 3, 4, -6, 3, 4, 6, 3, -22, 6, 3], 4.8, 5.2, 0)
	O.dot(d, 13, 22, 1.2)
	_sock(d, 10, 16, 22, 14)

# ---------------------------------------------------------------- holographic sights

## Shared stage: clamp and long body with a projector housing in front of the window.
static func _holo(d: Draw, zone: String, x0: float, x1: float, hw: float, top: float, bolts := "bolt") -> void:
	O.base(d, x0 + 4, x1 - 4, 7, zone, bolts, 1)
	d.z(zone).box(x0, x1, 6, top, -hw, hw, 2)

static func _hsock(d: Draw, x0: float, x1: float, h: float, r: float) -> void:
	O.sockets(d, [(x0 + x1) * 0.5, h, r / 10.0], [x1, h, r + 2], [x0, h, r + 2])

# Halo standard: big rectangular hood on a brick with two side buttons.
static func opt_halo_standard(d: Draw) -> void:
	_holo(d, "metal", -46, 42, 17, 18, "lever")
	O.frame(d, "metal", 8, 34, O.pane(21, 14, 52, 3, 7), O.pane(17.4, 20, 47.6, 2, 4), false, 1.4)
	d.z("glass").sec(O.pane(17.4, 20, 47.6, 2, 4), 11, 12, 0).sec(O.pane(17.4, 20, 47.6, 2, 4), 30, 31, 0)
	d.z("rubber").at(-46, 12, 0).sec(Draw.oblong(-7, 0, 9, 6), -2, 1, 0.6).sec(Draw.oblong(7, 0, 9, 6), -2, 1, 0.6).home()
	d.z("steel_dark").screw2(-30, 12, 17, 2.4).screw2(-14, 12, 17, 2.4)
	O.ring_mark(d, 20, 34, 8, 0.6)
	O.dot(d, 20, 34, 0.8)
	_hsock(d, 8, 34, 34, 16)

# Halo slim: thin blade frame with an arched back and lightening cuts.
static func opt_halo_slim(d: Draw) -> void:
	_holo(d, "alu", -30, 30, 12, 13)
	O.frame(d, "alu", 8, 18, [-14, 11, 2, 14, 11, 2, 17, 28, 5, 13, 46, 6, -13, 46, 6, -17, 28, 5], [-11.6, 15, 1.6, 11.6, 15, 1.6, 14.2, 28, 4, 11, 43.6, 4.6, -11, 43.6, 4.6, -14.2, 28, 4])
	d.solid([-28, 11, 2, -10, 11, 2, 10, 40, 1, 10, 44, 1], -1.4, 1.4, 0.4)
	d.z("steel_dark").side2(Draw.oblong(-16, 10, 14, 4), 11.6, 12.6, 0.3)
	O.ring_mark(d, 13, 29, 6.4, 0.5)
	_hsock(d, 8, 18, 29, 13)

# Bulkhead: ship's-porthole armour; round windows, eight bolts and thick slab sides.
static func opt_bulkhead_sealed_holo(d: Draw) -> void:
	_holo(d, "metal", -40, 40, 20, 14)
	O.frame(d, "metal", -30, 32, [-24, 12, 4, 24, 12, 4, 24, 50, 8, 16, 58, 4, -16, 58, 4, -24, 50, 8], d.circ(0, 34, 16.6, 32), false, 2.4)
	for x in [-31, 33]:
		d.z("brass").tube(x - 1.6, x + 1.6, 20.6, 16.4, 34, 0, 0.6)
		for i in 8:
			var a := i * TAU / 8 + 0.4
			d.z("steel_dark").cx(x - 2.4, x + 2.4, 1.5, 34 + sin(a) * 18.6, cos(a) * 18.6, 0.3)
	d.z("glass").cx(-26, -25, 16.6, 34, 0, 0).cx(27, 28, 16.6, 34, 0, 0)
	d.z("rubber").tube(-2, 4, 0.2, 0.1, 58)
	d.z("steel_dark").box2(-20, 20, 30, 38, 23.4, 25, 0.8)
	O.ring_mark(d, 0, 34, 7, 0.6)
	O.dot(d, 0, 34, 0.8)
	_hsock(d, -33, 35, 34, 17)

# Wide eye: extra-wide lozenge window with thin pillars, almost no side frame.
static func opt_wide_eye_holo(d: Draw) -> void:
	_holo(d, "alu", -36, 36, 16, 14, "thumb")
	O.frame(d, "alu", 6, 16, [-22, 12, 4, 22, 12, 4, 32, 32, 8, 22, 52, 6, -22, 52, 6, -32, 32, 8], [-20.4, 15.4, 3, 20.4, 15.4, 3, 29.4, 32, 7, 20.4, 49, 5, -20.4, 49, 5, -29.4, 32, 7])
	d.z("polymer").solid([-32, 13, 2, 4, 13, 1, 4, 18, 1, -20, 18, 4], -14, 14, 1.6)
	d.z("mark_white").text("WIDE", -12, 7.6, 16, 1, 4).text("WIDE", -12, 7.6, 16, -1, 4)
	O.ring_mark(d, 11.8, 32, 9, 0.5, "glow_amber")
	O.dot(d, 11.8, 32, 0.8, "glow_amber")
	_hsock(d, 6, 16, 32, 19)

# Crisp line: angular folded-plate housing with a bright etched cross.
static func opt_crisp_line_holo(d: Draw) -> void:
	O.base(d, -34, 32, 7, "alu", "bolt", 2)
	d.z("alu").solid([-38, 6, 0, 36, 6, 0, 36, 14, 0, 4, 18, 0, -26, 20, 0, -38, 12, 0], -16, 16, 1.0)
	O.frame(d, "alu", 6, 22, [-19, 15, 0, 19, 15, 0, 19, 40, 0, 11, 50, 0, -11, 50, 0, -19, 40, 0], [-16, 20, 0, 16, 20, 0, 16, 39, 0, 9.6, 47, 0, -9.6, 47, 0, -16, 39, 0], true, 0.6)
	d.z("glow_red").box(14.8, 15.1, 33.8, 34.2, -12, -3, 0).box(14.8, 15.1, 33.8, 34.2, 3, 12, 0).box(14.8, 15.1, 22, 31, -0.2, 0.2, 0).box(14.8, 15.1, 33.8, 34.2, -0.2, 0.2, 0)
	d.z("steel_bright").side2([-34, 8, 0, 30, 8, 0, 30, 9, 0, -34, 9.6, 0], 15.8, 16.3, 0)
	_hsock(d, 6, 22, 34, 15)

# Dusk fade: rounded cowl with a graded light bar that dims along its flank.
static func opt_dusk_fade_holo(d: Draw) -> void:
	O.base(d, -30, 30, 7, "polymer", "bolt", 1)
	d.z("polymer").loft([[-42, 14, 0, 6, 12, 3], [-24, 16, 0, 10, 17, 3], [10, 16, 0, 10, 18, 3], [36, 15, 0, 9, 16, 3]], 3, 5)
	O.frame(d, "polymer", 2, 26, [-19, 16, 4, 19, 16, 4, 19, 52, 14, -19, 52, 14], [-15.8, 24, 3, 15.8, 24, 3, 15.8, 48.6, 11, -15.8, 48.6, 11])
	for i in 6:
		d.z(["glow_blue", "glow_blue", "glow_violet", "glow_violet", "paint_blue", "steel_dark"][i]).side2(Draw.oblong(-26 + i * 8, 14, 5.6 - i * 0.5, 2.4), 16.6, 18.6, 0.3)
	O.ring_mark(d, 14, 36, 7, 0.5, "glow_green")
	O.dot(d, 14, 36, 0.6, "glow_green")
	_hsock(d, 2, 26, 36, 15.6)

# Long life: plain box with two big transverse battery barrels at the back.
static func opt_long_life_holo(d: Draw) -> void:
	_holo(d, "alu", -30, 34, 15, 15)
	for x in [-38, -24]:
		d.z("metal").cz(x, 18, -20, 20, 8, 1)
		d.z("copper").knurl("z", x, 18, 19, 25, 7.6, 18, 0.7).knurl("z", x, 18, -25, -19, 7.6, 18, 0.7)
	O.frame(d, "alu", 2, 20, O.pane(17, 13, 47, 2, 3), O.pane(14, 19, 44, 1, 1.6))
	d.z("glow_green").side2(d.circ(-6, 10, 1.4), 14.8, 15.4, 0)
	O.ring_mark(d, 11, 32, 6.6, 0.5)
	_hsock(d, 2, 20, 32, 14)

# Dual reticle: two windows stacked in line, front one square, rear one round, with a slide switch.
static func opt_dual_reticle_holo(d: Draw) -> void:
	_holo(d, "alu", -42, 42, 16, 14, "bolt")
	O.frame(d, "alu", 18, 30, O.pane(17, 12, 50, 2, 4), O.pane(14, 18, 46.6, 1, 2.4))
	O.frame(d, "metal", -30, -20, [-14, 12, 2, 14, 12, 2, 17.4, 32, 12, 0, 50, 14, -17.4, 32, 12], d.circ(0, 32, 13.4, 28))
	d.move("switch", "slide", Vector3(1, 0, 0), 14, Vector3.ZERO, [[0.0, 0.0], [0.4, 1.0], [0.6, 1.0], [1.0, 0.0]]).z("paint_orange").box(-12, -2, 13, 19, -7, 7, 1.4).still()
	d.z("hole").box(-14, 14, 13.8, 14.2, -4, 4, 0)
	O.ring_mark(d, 24, 32, 7, 0.5)
	O.dot(d, -25, 32, 0.7, "glow_green")
	_hsock(d, -30, 30, 32, 13)

# Hot-swap tray: a drawer with a loop handle slides out of the left flank.
static func opt_hot_swap_tray_holo(d: Draw) -> void:
	_holo(d, "metal", -40, 38, 16, 20)
	O.frame(d, "metal", 4, 26, O.pane(18, 17, 52, 2, 8), O.pane(15, 24, 48.6, 1, 6))
	d.move("tray", "slide", Vector3(0, 0, -1), 16, Vector3.ZERO, [[0.0, 0.0], [0.35, 1.0], [0.65, 1.0], [1.0, 0.0]])
	d.z("paint_yellow").box(-32, -6, 8, 17.6, -20, -15, 1).z("copper").cx(-29, -9, 3.4, 12.6, -13, 0.6)
	d.z("steel_bright").wire([Vector3(-26, 13, -20), Vector3(-25, 13, -26), Vector3(-13, 13, -26), Vector3(-12, 13, -20)], 1.4, 3).still()
	d.z("hole").solid(Draw.rect(-33, -5, 7.4, 18.2, 1), -16.3, -15.8, 0)
	d.z("steel_dark").screw(-20, 13, 16, 1, 5, "slot")
	O.ring_mark(d, 15, 36, 7.4, 0.6)
	O.dot(d, 15, 36, 0.7)
	_hsock(d, 4, 26, 36, 14.6)

# Carbine mini: short skeletonised holo, open cage of thin rods.
static func opt_carbine_mini_holo(d: Draw) -> void:
	O.base(d, -20, 20, 6, "alu", "bolt", 1)
	d.z("alu").box(-22, 22, 5, 10, -11, 11, 1.4)
	O.frame(d, "alu", -18, -13, O.pane(12, 9, 34, 2, 3), O.pane(9.6, 12, 31.8, 1, 2))
	O.frame(d, "alu", 13, 18, O.pane(12, 9, 34, 2, 3), O.pane(9.6, 12, 31.8, 1, 2))
	for s in [1.0, -1.0]:
		for y in [14, 32]:
			d.z("nickel").rod(Vector3(-14, y, 10.8 * s), Vector3(14, y, 10.8 * s), 1.1)
		d.rod(Vector3(-14, 14, 10.8 * s), Vector3(14, 32, 10.8 * s), 1.1)
	O.ring_mark(d, 15, 22, 5, 0.45)
	_hsock(d, -18, 18, 22, 10.4)

# Heat soak: copper heat pipes looping from a finned block up into the window frame.
static func opt_heat_soak_holo(d: Draw) -> void:
	_holo(d, "metal", -38, 36, 15, 13)
	for i in 9:
		d.z("nickel").box(-36 + i * 4, -34.4 + i * 4, 12, 27, -14, 14, 0.4)
	O.frame(d, "metal", 8, 24, O.pane(17, 11, 49, 2, 6), O.pane(13.6, 18, 45.6, 1, 4))
	for s in [1.0, -1.0]:
		d.z("copper").wire([Vector3(-32, 20, 14 * s), Vector3(-8, 20, 17 * s), Vector3(4, 26, 19 * s), Vector3(16, 36, 18.6 * s), Vector3(18, 47, 14 * s)], 2, 5).wire([Vector3(-32, 25, 14 * s), Vector3(-10, 26, 17 * s), Vector3(2, 34, 19 * s), Vector3(10, 43, 18 * s), Vector3(12, 49, 12 * s)], 2, 5)
	O.ring_mark(d, 16, 32, 7, 0.6, "glow_amber")
	O.dot(d, 16, 32, 0.8, "glow_amber")
	_hsock(d, 8, 24, 32, 13.6)

# Overdrive: sports-car cowl with a boost button, red vents and a coil pack.
static func opt_overdrive_holo(d: Draw) -> void:
	O.base(d, -32, 32, 7, "alu", "lever", 1)
	d.z("alu").solid([-46, 6, 2, 40, 6, 2, 40, 16, 2, 10, 18, 1, -10, 24, 6, -36, 22, 6, -46, 14, 3], -16, 16, 2.6)
	for i in 4:
		d.z("glow_red").side2(Draw.oblong(-34 + i * 7, 14, 8, 2.2, 60), 15.8, 16.6, 0.1)
	O.frame(d, "alu", 6, 28, [-18, 14, 3, 18, 14, 3, 21, 34, 6, 15, 52, 4, -15, 52, 4, -21, 34, 6], [-14.6, 21, 2, 14.6, 21, 2, 17.4, 34, 5, 12.6, 48.6, 3, -12.6, 48.6, 3, -17.4, 34, 5])
	d.move("boost", "slide", Vector3(0, -1, 0), 2.4, Vector3.ZERO, [[0.0, 0.0], [0.2, 1.0], [0.4, 1.0], [0.6, 0.0], [1.0, 0.0]]).z("paint_red").cy(-24, 0, 21, 28, 7, 1.4).still()
	d.z("steel_bright").at(-24, 23.4, 0).turn_y([-1.6, 7.4, -1.6, 9.4, 1.6, 9.4, 1.6, 7.4], 0, 0, 24).home()
	d.z("copper").coil(-14, 2, 4, 1.1, 6, 22)
	O.ring_mark(d, 17, 35, 8, 0.7)
	O.dot(d, 17, 35, 1.0)
	_hsock(d, 6, 28, 35, 15.4)
