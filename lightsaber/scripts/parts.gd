class_name SaberParts
extends RefCounted
## Catalog and procedural builders for every hilt part. All names are invented.
## A built part is {node, h, bo?, r?, quill?}: h = stack height, bo = blade origin (emitters), r = radius (grips),
## quill = side-blade mounts (guards). Part origin is its bottom joint, axis +Y; switches point out along +Z.

const SLOTS := ["blade", "crystal", "emitter", "grip", "guard", "switch", "pommel"]
const SLOT_LABEL := {"blade": "Blade", "crystal": "Crystal", "emitter": "Emitter", "grip": "Grip", "guard": "Guard",
	"switch": "Switch", "pommel": "Pommel"}

const CATALOG := {
	"blade": [
		{"id": "single", "name": "Standard", "desc": "A classic one-metre blade."},
		{"id": "shoto", "name": "Short", "desc": "A 65 cm blade for fast, close work."},
		{"id": "great", "name": "Greatblade", "desc": "A 1.4 m blade, thicker and brighter."},
		{"id": "dagger", "name": "Dagger", "desc": "A stubby 30 cm blade."},
		{"id": "double", "name": "Double-ended", "desc": "A blade at each end. The pommel becomes a second emitter."},
		{"id": "cross", "name": "Crossguard", "desc": "Main blade plus two short side blades from the guard."},
		{"id": "fork", "name": "Fork", "desc": "Two blades that splay slightly from one emitter."},
		{"id": "arc", "name": "Curved", "desc": "A swept, sabre-like curved blade."},
		{"id": "whip", "name": "Whip", "desc": "A long flexible plasma lash that ripples."},
	],
	"crystal": [
		{"id": "ember", "name": "Ember", "desc": "Hot red-orange."},
		{"id": "solar", "name": "Solar", "desc": "Bright golden yellow."},
		{"id": "verdant", "name": "Verdant", "desc": "Vivid green."},
		{"id": "glacier", "name": "Glacier", "desc": "Cold cyan."},
		{"id": "azure", "name": "Azure", "desc": "Deep blue."},
		{"id": "amethyst", "name": "Amethyst", "desc": "Royal purple."},
		{"id": "frost", "name": "Frost", "desc": "Nearly white with a pale blue edge."},
		{"id": "umbra", "name": "Umbra", "desc": "A black blade with a violet halo."},
		{"id": "prism", "name": "Prism", "desc": "Slowly cycles through every colour."},
		{"id": "rift", "name": "Rift", "desc": "Unstable red. The blade crackles and jitters."},
		{"id": "custom", "name": "Custom", "desc": "Uses the colour slider on the Tune tab."},
	],
	"emitter": [
		{"id": "halo", "name": "Halo", "desc": "A wide dished ring with a glowing rim."},
		{"id": "spire", "name": "Spire", "desc": "A tall ribbed taper with three fins."},
		{"id": "crown", "name": "Crown", "desc": "A short cup ringed with six prongs."},
		{"id": "bastion", "name": "Bastion", "desc": "A squat six-sided block."},
		{"id": "needle", "name": "Needle", "desc": "A slim neck with side vents."},
		{"id": "flare", "name": "Flare", "desc": "A deep funnel that throws the blade out."},
	],
	"grip": [
		{"id": "ribbed", "name": "Ribbed", "desc": "Nine raised rings."},
		{"id": "waisted", "name": "Waisted", "desc": "A smooth tube that swells and narrows."},
		{"id": "wrapped", "name": "Wrapped", "desc": "A rubber core with a spiral cord wrap."},
		{"id": "segmented", "name": "Segmented", "desc": "Alternating body and trim collars."},
		{"id": "bell", "name": "Bell", "desc": "A long grip flaring into a bell at the base."},
		{"id": "fluted", "name": "Fluted", "desc": "Sixteen deep vertical flutes."},
	],
	"guard": [
		{"id": "none", "name": "None", "desc": "No guard."},
		{"id": "crossbar", "name": "Crossbar", "desc": "A straight bar. Side blades emerge from its ends."},
		{"id": "wings", "name": "Wings", "desc": "Swept-up wing plates."},
		{"id": "prongs", "name": "Prongs", "desc": "Two upturned prongs."},
		{"id": "ring", "name": "Ring", "desc": "A flat ring around the emitter."},
		{"id": "disc", "name": "Disc", "desc": "A dished round shield."},
	],
	"switch": [
		{"id": "stud", "name": "Stud", "desc": "A single round button."},
		{"id": "dial", "name": "Dial", "desc": "A knurled thumb wheel."},
		{"id": "slide", "name": "Slide", "desc": "A slider in a rail."},
		{"id": "toggle", "name": "Toggle", "desc": "A small lever."},
		{"id": "twin", "name": "Twin stud", "desc": "Two buttons, one lit."},
		{"id": "plate", "name": "Panel", "desc": "A panel with three status lights."},
	],
	"pommel": [
		{"id": "cap", "name": "Cap", "desc": "A plain rounded cap."},
		{"id": "orb", "name": "Orb", "desc": "A round ball."},
		{"id": "spike", "name": "Spike", "desc": "A tapered point."},
		{"id": "ring", "name": "Ring", "desc": "A hanging loop."},
		{"id": "vent", "name": "Vented", "desc": "A flared cup with three vents."},
		{"id": "lantern", "name": "Lantern", "desc": "A glass window that glows with the blade colour."},
	],
}

const FINISHES := [
	{"id": "steel", "name": "Brushed steel", "c": Color(0.62, 0.64, 0.67), "m": 1.0, "r": 0.36},
	{"id": "chrome", "name": "Chrome", "c": Color(0.92, 0.94, 0.97), "m": 1.0, "r": 0.07},
	{"id": "gunmetal", "name": "Gunmetal", "c": Color(0.22, 0.23, 0.26), "m": 1.0, "r": 0.34},
	{"id": "obsidian", "name": "Obsidian", "c": Color(0.035, 0.035, 0.045), "m": 0.6, "r": 0.14},
	{"id": "brass", "name": "Brass", "c": Color(0.78, 0.60, 0.25), "m": 1.0, "r": 0.30},
	{"id": "gold", "name": "Gold", "c": Color(0.95, 0.76, 0.32), "m": 1.0, "r": 0.18},
	{"id": "copper", "name": "Copper", "c": Color(0.82, 0.43, 0.30), "m": 1.0, "r": 0.28},
	{"id": "bronze", "name": "Bronze", "c": Color(0.50, 0.33, 0.20), "m": 1.0, "r": 0.42},
	{"id": "ceramic", "name": "White ceramic", "c": Color(0.88, 0.88, 0.84), "m": 0.1, "r": 0.22},
	{"id": "crimson", "name": "Crimson enamel", "c": Color(0.50, 0.05, 0.07), "m": 0.35, "r": 0.28},
	{"id": "cobalt", "name": "Cobalt enamel", "c": Color(0.08, 0.17, 0.45), "m": 0.35, "r": 0.28},
]

# crystal id -> [blade colour, core colour, flags]
const CRYSTALS := {
	"ember": [Color(1.0, 0.18, 0.06), Color(1.0, 0.82, 0.7)],
	"solar": [Color(1.0, 0.78, 0.10), Color(1.0, 0.97, 0.78)],
	"verdant": [Color(0.15, 1.0, 0.25), Color(0.85, 1.0, 0.85)],
	"glacier": [Color(0.10, 0.85, 1.0), Color(0.85, 0.98, 1.0)],
	"azure": [Color(0.12, 0.30, 1.0), Color(0.80, 0.88, 1.0)],
	"amethyst": [Color(0.62, 0.15, 1.0), Color(0.92, 0.82, 1.0)],
	"frost": [Color(0.75, 0.90, 1.0), Color(1.0, 1.0, 1.0)],
	"umbra": [Color(0.55, 0.10, 0.95), Color(0.0, 0.0, 0.0)],
	"prism": [Color(1.0, 0.2, 0.2), Color(1.0, 1.0, 1.0)],
	"rift": [Color(1.0, 0.08, 0.05), Color(1.0, 0.75, 0.6)],
	"custom": [Color(0.2, 1.0, 0.6), Color(1.0, 1.0, 1.0)],
}

static func V(r: float, y: float, s: float = 0.0) -> Vector3:
	return Vector3(r, y, s)

static func find(slot: String, id: String) -> Dictionary:
	for d in CATALOG[slot]:
		if d["id"] == id:
			return d
	return CATALOG[slot][0]

static func finish_by_id(id: String) -> Dictionary:
	for f in FINISHES:
		if f["id"] == id:
			return f
	return FINISHES[0]

static func _metal(id: String) -> StandardMaterial3D:
	var f := finish_by_id(id)
	var m := StandardMaterial3D.new()
	m.albedo_color = f["c"]
	m.metallic = f["m"]
	m.roughness = f["r"]
	return m

static func make_mats(body_id: String, trim_id: String) -> Dictionary:
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.03, 0.03, 0.035)
	dark.metallic = 0.3
	dark.roughness = 0.5
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.07, 0.07, 0.075)
	rubber.roughness = 0.85
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.2, 0.6, 1.0)
	glow.emission_enabled = true
	glow.emission = Color(0.2, 0.6, 1.0)
	glow.emission_energy_multiplier = 2.5
	glow.roughness = 0.3
	return {"body": _metal(body_id), "trim": _metal(trim_id), "dark": dark, "rubber": rubber, "glow": glow}

# --- helpers -------------------------------------------------------------------------------

static func _mi(mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	return mi

static func _box(size: Vector3, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _mi(b, mat, pos, rot)

static func _cyl(r: float, h: float, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO, r2: float = -1.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r if r2 < 0.0 else r2
	c.bottom_radius = r
	c.height = h
	c.radial_segments = 24
	c.rings = 1
	return _mi(c, mat, pos, rot)

static func _ball(r: float, mat: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 20
	s.rings = 10
	return _mi(s, mat, pos)

static func _torus(inner: float, outer: float, mat: Material, pos: Vector3 = Vector3.ZERO, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 32
	t.ring_segments = 12
	return _mi(t, mat, pos, rot)

static func _band(r: float, y0: float, y1: float, mat: Material, segs: int = 40) -> MeshInstance3D:
	return Lathe.revolve([V(0, y0), V(r, y0), V(r, y1), V(0, y1)], mat, segs)

static func _mouth(h: float, r_top: float, rm: float = 0.0135, depth: float = 0.009) -> Array:
	return [V(r_top, h), V(rm, h), V(rm, h - depth), V(0, h - depth)]

static func _ring_boxes(n: int, radius: float, size: Vector3, y: float, mat: Material, tilt: float = 0.0) -> Node3D:
	var g := Node3D.new()
	for i in range(n):
		var a := TAU * i / n
		var b := _box(size, mat, Vector3(cos(a) * radius, y, sin(a) * radius), Vector3(0, -a, 0))
		b.rotate_object_local(Vector3.BACK, tilt)
		g.add_child(b)
	return g

# --- emitters (blade comes out of the top) --------------------------------------------------

static func _em_halo(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.019, 0), V(0.019, 0.008), V(0.016, 0.010), V(0.016, 0.034), V(0.021, 0.040), V(0.032, 0.052), V(0.033, 0.058), V(0.031, 0.064)]
	p.append_array(_mouth(0.064, 0.031))
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_band(0.0205, 0.012, 0.017, m.trim))
	n.add_child(_band(0.0336, 0.0545, 0.0575, m.glow))
	return {"node": n, "h": 0.064, "bo": 0.054}

static func _em_spire(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.0185, 0), V(0.0185, 0.012), V(0.0165, 0.014), V(0.0165, 0.03), V(0.021, 0.032), V(0.021, 0.040), V(0.0165, 0.044),
		V(0.0165, 0.078), V(0.019, 0.082), V(0.019, 0.092), V(0.0165, 0.096), V(0.0165, 0.102), V(0.0185, 0.106), V(0.0185, 0.110)]
	p.append_array(_mouth(0.110, 0.0185))
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_band(0.0215, 0.033, 0.039, m.trim))
	n.add_child(_ring_boxes(3, 0.0185, Vector3(0.003, 0.05, 0.012), 0.062, m.trim))
	return {"node": n, "h": 0.110, "bo": 0.100}

static func _em_crown(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.020, 0), V(0.020, 0.010), V(0.017, 0.012), V(0.017, 0.036), V(0.024, 0.042), V(0.024, 0.050), V(0.0215, 0.054)]
	p.append_array(_mouth(0.054, 0.0215))
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_ring_boxes(6, 0.0235, Vector3(0.0045, 0.030, 0.009), 0.068, m.trim, 0.0))
	n.add_child(_band(0.0212, 0.040, 0.044, m.glow))
	return {"node": n, "h": 0.054, "bo": 0.044}

static func _em_bastion(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.027, 0), V(0.027, 0.008), V(0.0245, 0.010), V(0.0245, 0.038), V(0.029, 0.042), V(0.029, 0.050), V(0.026, 0.056)]
	p.append_array(_mouth(0.056, 0.026))
	n.add_child(Lathe.revolve(p, m.body, 6, true))
	n.add_child(_band(0.0135, 0.0495, 0.0565, m.dark))
	n.add_child(_ball(0.003, m.glow, Vector3(0.0, 0.048, 0.0282)))
	return {"node": n, "h": 0.056, "bo": 0.046}

static func _em_needle(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.017, 0), V(0.017, 0.008), V(0.0145, 0.010), V(0.0145, 0.060), V(0.016, 0.064), V(0.016, 0.090), V(0.019, 0.094), V(0.0195, 0.100)]
	p.append_array(_mouth(0.100, 0.0195, 0.0125))
	n.add_child(Lathe.revolve(p, m.body))
	for i in range(3):
		var a := TAU * i / 3.0 + 0.5
		n.add_child(_box(Vector3(0.0035, 0.024, 0.004), m.dark, Vector3(cos(a) * 0.0165, 0.076, sin(a) * 0.0165), Vector3(0, -a, 0)))
	n.add_child(_band(0.0168, 0.030, 0.034, m.trim))
	return {"node": n, "h": 0.100, "bo": 0.090}

static func _em_flare(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.019, 0), V(0.019, 0.010), V(0.016, 0.012), V(0.016, 0.030), V(0.020, 0.040), V(0.030, 0.060), V(0.036, 0.075),
		V(0.034, 0.075), V(0.0135, 0.050), V(0.0135, 0.042), V(0, 0.042)]
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_band(0.0205, 0.013, 0.018, m.trim))
	n.add_child(_torus(0.0338, 0.0362, m.glow, Vector3(0, 0.0735, 0)))
	return {"node": n, "h": 0.075, "bo": 0.048}

# --- grips ---------------------------------------------------------------------------------

static func _gr_ribbed(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.0175, 0), V(0.0175, 0.008)]
	for i in range(9):
		var y0 := 0.016 + i * 0.0185
		p.append_array([V(0.0158, y0), V(0.0185, y0 + 0.003), V(0.0185, y0 + 0.0095), V(0.0158, y0 + 0.0125)])
	p.append_array([V(0.0158, 0.192), V(0.0175, 0.194), V(0.0175, 0.20), V(0, 0.20)])
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_cyl(0.0152, 0.20, m.rubber, Vector3(0, 0.10, 0)))
	return {"node": n, "h": 0.20, "r": 0.0185}

static func _gr_waisted(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.016, 0), V(0.0185, 0.015, 1), V(0.0170, 0.06, 1), V(0.0155, 0.095, 1), V(0.0170, 0.13, 1), V(0.0185, 0.175, 1), V(0.016, 0.19), V(0, 0.19)]
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_band(0.0160, 0.088, 0.092, m.dark))
	n.add_child(_band(0.0160, 0.098, 0.102, m.dark))
	return {"node": n, "h": 0.19, "r": 0.0175}

static func _gr_wrapped(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var h := 0.21
	n.add_child(Lathe.revolve([V(0, 0), V(0.0175, 0), V(0.0175, 0.016), V(0.0155, 0.018), V(0.0155, h - 0.018), V(0.0175, h - 0.016), V(0.0175, h), V(0, h)], m.body))
	n.add_child(_cyl(0.0158, h - 0.034, m.rubber, Vector3(0, h * 0.5, 0)))
	var pts: Array = []
	var rad: Array = []
	var turns := 11.0
	var steps := 220
	for i in range(steps + 1):
		var t := float(i) / steps
		var a := t * turns * TAU
		var y := 0.022 + t * (h - 0.044)
		pts.append(Vector3(cos(a) * 0.0165, y, sin(a) * 0.0165))
		rad.append(0.0027)
	n.add_child(_mi(Lathe.tube(pts, rad, 6, Vector3.UP), m.trim))
	return {"node": n, "h": h, "r": 0.0185}

static func _gr_segmented(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var h := 0.22
	var seg := h / 8.0
	for i in range(8):
		var mat: Material = m.body if i % 2 == 0 else m.trim
		var r := 0.0178 if i % 2 == 0 else 0.0165
		var y0 := i * seg
		n.add_child(Lathe.revolve([V(0, y0), V(r - 0.002, y0), V(r, y0 + 0.002), V(r, y0 + seg - 0.002), V(r - 0.002, y0 + seg), V(0, y0 + seg)], mat))
	n.add_child(_cyl(0.0150, h, m.dark, Vector3(0, h * 0.5, 0)))
	return {"node": n, "h": h, "r": 0.0178}

static func _gr_bell(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var p: Array = [V(0, 0), V(0.027, 0), V(0.0255, 0.012, 1), V(0.0215, 0.035, 1), V(0.0175, 0.065, 1), V(0.0155, 0.105, 1), V(0.0155, 0.21, 1), V(0.018, 0.226), V(0.0175, 0.25), V(0, 0.25)]
	n.add_child(Lathe.revolve(p, m.body))
	n.add_child(_band(0.0185, 0.226, 0.230, m.trim))
	n.add_child(_band(0.0160, 0.12, 0.2, m.rubber))
	return {"node": n, "h": 0.25, "r": 0.0165}

static func _gr_fluted(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var h := 0.20
	var p: Array = [V(0, 0), V(0.0175, 0), V(0.0175, 0.012), V(0.0165, 0.014), V(0.0165, h - 0.014), V(0.0175, h - 0.012), V(0.0175, h), V(0, h)]
	n.add_child(Lathe.revolve(p, m.body, 96, false, 16, 0.07))
	n.add_child(_band(0.0185, 0.0, 0.006, m.trim))
	n.add_child(_band(0.0185, h - 0.006, h, m.trim))
	return {"node": n, "h": h, "r": 0.0175}

# --- pommels -------------------------------------------------------------------------------

static func _pm_cap(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, 0), V(0.012, 0, 1), V(0.017, 0.006, 1), V(0.0185, 0.016), V(0.0182, 0.030), V(0, 0.030)], m.body))
	n.add_child(_band(0.0188, 0.020, 0.024, m.trim))
	return {"node": n, "h": 0.03}

static func _pm_orb(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	var cy := 0.027
	var rr := 0.0265
	var s := _ball(rr, m.body, Vector3(0, cy, 0))
	n.add_child(s)
	n.add_child(_cyl(0.0155, 0.014, m.trim, Vector3(0, 0.050, 0)))
	n.add_child(_torus(0.0245, 0.0275, m.glow, Vector3(0, cy, 0)))
	return {"node": n, "h": 0.057}

static func _pm_spike(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, -0.012), V(0.003, -0.008, 1), V(0.0085, 0.012, 1), V(0.0155, 0.04, 1), V(0.018, 0.06), V(0.0175, 0.07), V(0, 0.07)], m.body))
	n.add_child(_band(0.0185, 0.050, 0.054, m.trim))
	return {"node": n, "h": 0.07}

static func _pm_ring(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, 0), V(0.010, 0), V(0.0165, 0.010, 1), V(0.0185, 0.022), V(0.0178, 0.034), V(0, 0.034)], m.body))
	n.add_child(_torus(0.0085, 0.0135, m.trim, Vector3(0, -0.014, 0), Vector3(0, 0, PI * 0.5)))
	return {"node": n, "h": 0.034}

static func _pm_vent(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, 0.004), V(0.016, 0.004), V(0.026, 0.020, 1), V(0.0215, 0.040), V(0.0185, 0.052), V(0.0178, 0.058), V(0, 0.058)], m.body))
	n.add_child(_torus(0.0085, 0.0135, m.dark, Vector3(0, 0.004, 0)))
	for i in range(3):
		var a := TAU * i / 3.0
		n.add_child(_box(Vector3(0.006, 0.022, 0.006), m.dark, Vector3(cos(a) * 0.0235, 0.026, sin(a) * 0.0235), Vector3(0, -a, 0)))
	return {"node": n, "h": 0.058}

static func _pm_lantern(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, 0), V(0.016, 0), V(0.019, 0.004), V(0.019, 0.010), V(0, 0.010)], m.body))
	n.add_child(_cyl(0.0140, 0.036, m.glow, Vector3(0, 0.028, 0)))
	n.add_child(_ring_boxes(4, 0.0152, Vector3(0.004, 0.038, 0.004), 0.028, m.trim))
	n.add_child(Lathe.revolve([V(0, 0.046), V(0.019, 0.046), V(0.019, 0.050), V(0.0175, 0.056), V(0, 0.056)], m.body))
	return {"node": n, "h": 0.056}

# --- guards (origin at the base of the emitter) ----------------------------------------------

static func _gd_none(_m: Dictionary) -> Dictionary:
	return {"node": Node3D.new(), "h": 0.0, "quill": []}

static func _gd_crossbar(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_box(Vector3(0.12, 0.012, 0.018), m.body, Vector3(0, 0.002, 0)))
	n.add_child(Lathe.revolve([V(0, -0.010), V(0.021, -0.010), V(0.021, 0.014), V(0, 0.014)], m.trim, 32))
	for sx in [-1.0, 1.0]:
		n.add_child(_cyl(0.0105, 0.020, m.trim, Vector3(sx * 0.062, 0.002, 0), Vector3(0, 0, PI * 0.5)))
		n.add_child(_ball(0.0065, m.glow, Vector3(sx * 0.0735, 0.002, 0)))
	return {"node": n, "h": 0.0, "quill": [
		{"p": Vector3(-0.060, 0.008, 0), "d": Vector3(-1, 0.08, 0)}, {"p": Vector3(0.060, 0.008, 0), "d": Vector3(1, 0.08, 0)}]}

static func _gd_wings(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, -0.010), V(0.021, -0.010), V(0.021, 0.014), V(0, 0.014)], m.trim, 32))
	for sx in [-1.0, 1.0]:
		var w := _box(Vector3(0.085, 0.004, 0.034), m.body, Vector3(sx * 0.052, 0.016, 0), Vector3(0, 0, sx * 0.42))
		n.add_child(w)
		var w2 := _box(Vector3(0.05, 0.003, 0.02), m.trim, Vector3(sx * 0.07, 0.030, 0), Vector3(0, 0, sx * 0.42))
		n.add_child(w2)
	return {"node": n, "h": 0.0, "quill": [
		{"p": Vector3(-0.085, 0.035, 0), "d": Vector3(-0.9, 0.4, 0)}, {"p": Vector3(0.085, 0.035, 0), "d": Vector3(0.9, 0.4, 0)}]}

static func _gd_prongs(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, -0.010), V(0.022, -0.010), V(0.022, 0.012), V(0, 0.012)], m.trim, 32))
	for sx in [-1.0, 1.0]:
		n.add_child(_box(Vector3(0.05, 0.008, 0.012), m.body, Vector3(sx * 0.036, 0.020, 0), Vector3(0, 0, sx * 0.62)))
		n.add_child(_ball(0.0055, m.glow, Vector3(sx * 0.0565, 0.0435, 0)))
	return {"node": n, "h": 0.0, "quill": [
		{"p": Vector3(-0.058, 0.044, 0), "d": Vector3(-0.35, 0.94, 0)}, {"p": Vector3(0.058, 0.044, 0), "d": Vector3(0.35, 0.94, 0)}]}

static func _gd_ring(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_torus(0.026, 0.034, m.body, Vector3(0, 0.004, 0)))
	n.add_child(Lathe.revolve([V(0, -0.008), V(0.020, -0.008), V(0.020, 0.012), V(0, 0.012)], m.trim, 32))
	for i in range(4):
		var a := TAU * i / 4.0 + PI / 4.0
		n.add_child(_box(Vector3(0.012, 0.004, 0.004), m.trim, Vector3(cos(a) * 0.0235, 0.004, sin(a) * 0.0235), Vector3(0, -a, 0)))
	return {"node": n, "h": 0.0, "quill": []}

static func _gd_disc(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(Lathe.revolve([V(0, -0.010), V(0.022, -0.010), V(0.050, 0.004, 1), V(0.052, 0.012), V(0.046, 0.014), V(0.026, 0.004), V(0.022, 0.018), V(0, 0.018)], m.body, 48))
	n.add_child(_torus(0.0495, 0.0525, m.glow, Vector3(0, 0.008, 0)))
	return {"node": n, "h": 0.0, "quill": []}

# --- switches (origin on the grip surface, outward +Z) ---------------------------------------

static func _sw_stud(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_cyl(0.0095, 0.004, m.trim, Vector3(0, 0, 0.001), Vector3(PI * 0.5, 0, 0)))
	n.add_child(_cyl(0.0065, 0.008, m.dark, Vector3(0, 0, 0.005), Vector3(PI * 0.5, 0, 0)))
	n.add_child(_cyl(0.0045, 0.002, m.glow, Vector3(0, 0, 0.0095), Vector3(PI * 0.5, 0, 0)))
	return {"node": n, "h": 0.0}

static func _sw_dial(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_box(Vector3(0.016, 0.034, 0.005), m.trim, Vector3(0, 0, 0.001)))
	var w := Lathe.revolve([V(0, -0.0035), V(0.0125, -0.0035), V(0.0125, 0.0035), V(0, 0.0035)], m.dark, 32, false, 20, 0.08)
	w.rotation = Vector3(0, 0, PI * 0.5)
	w.position = Vector3(0, 0, 0.0075)
	n.add_child(w)
	return {"node": n, "h": 0.0}

static func _sw_slide(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_box(Vector3(0.011, 0.046, 0.004), m.dark, Vector3(0, 0, 0.001)))
	n.add_child(_box(Vector3(0.016, 0.014, 0.008), m.trim, Vector3(0, 0.008, 0.005)))
	n.add_child(_box(Vector3(0.004, 0.003, 0.002), m.glow, Vector3(0, 0.008, 0.0096)))
	return {"node": n, "h": 0.0}

static func _sw_toggle(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_cyl(0.0085, 0.005, m.trim, Vector3(0, 0, 0.001), Vector3(PI * 0.5, 0, 0)))
	n.add_child(_cyl(0.0022, 0.016, m.body, Vector3(0, 0.005, 0.009), Vector3(0.7, 0, 0)))
	n.add_child(_ball(0.0038, m.glow, Vector3(0, 0.0105, 0.0125)))
	return {"node": n, "h": 0.0}

static func _sw_twin(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_box(Vector3(0.018, 0.04, 0.004), m.trim, Vector3(0, 0, 0.0)))
	n.add_child(_cyl(0.0055, 0.006, m.dark, Vector3(0, 0.0105, 0.004), Vector3(PI * 0.5, 0, 0)))
	n.add_child(_cyl(0.0055, 0.006, m.glow, Vector3(0, -0.0105, 0.004), Vector3(PI * 0.5, 0, 0)))
	return {"node": n, "h": 0.0}

static func _sw_plate(m: Dictionary) -> Dictionary:
	var n := Node3D.new()
	n.add_child(_box(Vector3(0.024, 0.056, 0.004), m.dark, Vector3(0, 0, 0.0)))
	for i in range(3):
		n.add_child(_box(Vector3(0.012, 0.005, 0.0016), m.glow, Vector3(0, 0.016 - i * 0.016, 0.0028)))
	n.add_child(_box(Vector3(0.028, 0.002, 0.005), m.trim, Vector3(0, 0.03, 0.001)))
	n.add_child(_box(Vector3(0.028, 0.002, 0.005), m.trim, Vector3(0, -0.03, 0.001)))
	return {"node": n, "h": 0.0}

# --- dispatch and assembly -------------------------------------------------------------------

static func build(slot: String, id: String, m: Dictionary) -> Dictionary:
	match slot + "/" + id:
		"emitter/halo": return _em_halo(m)
		"emitter/spire": return _em_spire(m)
		"emitter/crown": return _em_crown(m)
		"emitter/bastion": return _em_bastion(m)
		"emitter/needle": return _em_needle(m)
		"emitter/flare": return _em_flare(m)
		"grip/ribbed": return _gr_ribbed(m)
		"grip/waisted": return _gr_waisted(m)
		"grip/wrapped": return _gr_wrapped(m)
		"grip/segmented": return _gr_segmented(m)
		"grip/bell": return _gr_bell(m)
		"grip/fluted": return _gr_fluted(m)
		"pommel/cap": return _pm_cap(m)
		"pommel/orb": return _pm_orb(m)
		"pommel/spike": return _pm_spike(m)
		"pommel/ring": return _pm_ring(m)
		"pommel/vent": return _pm_vent(m)
		"pommel/lantern": return _pm_lantern(m)
		"guard/none": return _gd_none(m)
		"guard/crossbar": return _gd_crossbar(m)
		"guard/wings": return _gd_wings(m)
		"guard/prongs": return _gd_prongs(m)
		"guard/ring": return _gd_ring(m)
		"guard/disc": return _gd_disc(m)
		"switch/stud": return _sw_stud(m)
		"switch/dial": return _sw_dial(m)
		"switch/slide": return _sw_slide(m)
		"switch/toggle": return _sw_toggle(m)
		"switch/twin": return _sw_twin(m)
		"switch/plate": return _sw_plate(m)
	return {"node": Node3D.new(), "h": 0.0}

static func _aabb_of(n: Node3D, xf: Transform3D) -> AABB:
	var out := AABB()
	var have := false
	var here := xf * n.transform
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
		out = here * (n as MeshInstance3D).mesh.get_aabb()
		have = true
	for c in n.get_children():
		if c is Node3D:
			var sub := _aabb_of(c, here)
			if sub.size != Vector3.ZERO:
				out = sub if not have else out.merge(sub)
				have = true
	return out

static func _pickable(part: Node3D, slot: String, parent_xf: Transform3D = Transform3D.IDENTITY) -> StaticBody3D:
	var bb := _aabb_of(part, parent_xf)
	var body := StaticBody3D.new()
	body.set_meta("slot", slot)
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = bb.size + Vector3(0.012, 0.012, 0.012)
	shape.shape = bs
	body.add_child(shape)
	body.position = bb.get_center()
	return body

## Builds the whole hilt (no blades). Returns {node, parts, bo_top, bo_bottom, quill, grip_center, top, bottom, double}.
static func assemble(sel: Dictionary, m: Dictionary) -> Dictionary:
	var hilt := Node3D.new()
	var parts := {}
	var is_double: bool = sel["blade"] == "double"
	var y := 0.0
	var bo_bottom := 0.0
	var em := build("emitter", sel["emitter"], m)
	if is_double:
		var le := build("emitter", sel["emitter"], m)
		var ln: Node3D = le["node"]
		ln.rotation.x = PI
		ln.position.y = le["h"]
		hilt.add_child(ln)
		parts["pommel"] = ln
		bo_bottom = float(le["h"]) - float(le["bo"])
		y = le["h"]
	else:
		var pm := build("pommel", sel["pommel"], m)
		hilt.add_child(pm["node"])
		(pm["node"] as Node3D).position.y = 0.0
		parts["pommel"] = pm["node"]
		y = pm["h"]
	var grip := build("grip", sel["grip"], m)
	var gnode: Node3D = grip["node"]
	gnode.position.y = y
	hilt.add_child(gnode)
	parts["grip"] = gnode
	var grip_y0 := y
	y += float(grip["h"])
	var grip_top := y
	var gd := build("guard", sel["guard"], m)
	var gdn: Node3D = gd["node"]
	gdn.position.y = grip_top
	hilt.add_child(gdn)
	parts["guard"] = gdn
	var emn: Node3D = em["node"]
	emn.position.y = y
	hilt.add_child(emn)
	parts["emitter"] = emn
	var bo_top := y + float(em["bo"])
	y += float(em["h"])
	# switch on the grip front
	var sw := build("switch", sel["switch"], m)
	var swn: Node3D = sw["node"]
	swn.position = Vector3(0, grip_y0 + float(grip["h"]) * 0.42, float(grip["r"]) * 0.96)
	hilt.add_child(swn)
	parts["switch"] = swn
	# crystal window just under the emitter
	var cw := Node3D.new()
	cw.position = Vector3(0, grip_top - 0.026, float(grip["r"]) * 0.96)
	cw.add_child(_box(Vector3(0.017, 0.032, 0.004), m.dark, Vector3(0, 0, 0)))
	var gem := CylinderMesh.new()
	gem.top_radius = 0.0
	gem.bottom_radius = 0.0052
	gem.height = 0.011
	gem.radial_segments = 6
	gem.rings = 1
	var gem_a := _mi(gem, m.glow, Vector3(0, 0.0055, 0.0045), Vector3(0, 0, 0))
	var gem_b := _mi(gem, m.glow, Vector3(0, -0.0055, 0.0045), Vector3(PI, 0, 0))
	cw.add_child(gem_a)
	cw.add_child(gem_b)
	hilt.add_child(cw)
	parts["crystal"] = cw
	# fallback side-blade mounts when the guard has none
	var quill: Array = gd["quill"]
	if quill.is_empty():
		quill = [{"p": Vector3(-0.026, grip_top + 0.012, 0), "d": Vector3(-1, 0.05, 0), "stub": true},
			{"p": Vector3(0.026, grip_top + 0.012, 0), "d": Vector3(1, 0.05, 0), "stub": true}]
		for q in quill:
			var qp: Vector3 = q["p"]
			var stub := _cyl(0.0075, 0.016, m.trim, qp, Vector3(0, 0, PI * 0.5))
			stub.visible = false
			stub.set_meta("stub", true)
			hilt.add_child(stub)
	else:
		for q in quill:
			(q as Dictionary)["p"] = (q["p"] as Vector3) + Vector3(0, grip_top, 0)
	for slot in parts:
		var node: Node3D = parts[slot]
		if _aabb_of(node, Transform3D.IDENTITY).size != Vector3.ZERO:
			hilt.add_child(_pickable(node, slot))
	return {"node": hilt, "parts": parts, "bo_top": bo_top, "bo_bottom": bo_bottom, "quill": quill,
		"grip_center": grip_y0 + float(grip["h"]) * 0.5, "top": y, "bottom": 0.0, "double": is_double,
		"glow": m.glow}
