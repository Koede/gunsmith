class_name PartReceiver
extends RefCounted
## Receivers: the root part. They define the platform's slots (anchors) and shell geometry.
## Origin is the barrel axis at the front face of the upper. +X forward.

static func _bx(m: MeshBuilder, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, r: float = 0.0012) -> void:
	m.add_box(Vector3(x1 - x0, y1 - y0, z1 - z0), r, Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)))

static func build(variant: String, b: ModelBuilder, p: Dictionary) -> void:
	var slim := variant == "r1s"
	# CAD-modelled version (tools/cad/receiver.py): real cuts and filleted joins. Falls back to the procedural kit below.
	b.begin_group("dust_cover", Vector3((-0.160 + -0.108) * 0.5, -0.002 - 0.001, (0.018 if slim else 0.020) + 0.0006), DUST_ANIM)
	b.end_group()
	if b.add_cad("rx_ridge_r1s" if slim else "rx_ridge_r1"):
		_markings(b, slim)
		_anchors(b, slim)
		return
	_build_procedural(b, slim)

const DUST_ANIM := {"type": "rotate", "axis": Vector3(1, 0, 0), "amount": 78.0,
	"keys": [[0.0, 0.0], [0.18, 0.0], [0.26, 1.0], [0.72, 1.0], [0.84, 0.0], [1.0, 0.0]]}

static func _markings(b: ModelBuilder, slim: bool) -> void:
	# painted selector marks, serial plate and rail index numbers (the CAD solids carry the shapes)
	var hw: float = (0.036 if slim else 0.040) * 0.5
	var mk := b.mb("mark_white")
	for i in 3:
		var a2 := deg_to_rad(90.0 + i * 45.0)
		mk.add_cyl(0.0010, 0.0, 0.0004, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.0845 + cos(a2) * 0.0105, -0.0345 + sin(a2) * 0.0105, -hw - 0.0002)), 0.0001, 8)
	for i in 7:
		mk.add_box(Vector3(0.0022 if i != 3 else 0.0012, 0.0036, 0.0003), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-0.030 + i * 0.0035, -0.088, -hw - 0.0002)))
	for i in range(0, 21, 2):
		mk.add_box(Vector3(0.0014, 0.0002, 0.0010), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-0.198 + i * 0.010, 0.0255 + 0.0040, (0.0200 if slim else 0.0215) * 0.5 - 0.0028)))

static func _build_procedural(b: ModelBuilder, slim: bool) -> void:
	var W: float = 0.036 if slim else 0.040
	var hw := W * 0.5
	var t := 0.0042
	var m := b.mb("alu")
	var dk := b.mb("hole")
	var steel := b.mb("steel_dark")
	var x_rear := -0.205
	var x_front := 0.005
	var y_top := 0.0255
	var y_bot := -0.0235
	# --- upper: left wall, top, bottom, right wall around the ejection port
	_bx(m, x_rear, x_front, y_bot, y_top, -hw, -hw + t)
	_bx(m, x_rear, x_front, y_top - t, y_top, -hw, hw, 0.0014)
	_bx(m, x_rear, x_front, y_bot, y_bot + t, -hw, hw, 0.0014)
	var px0 := -0.160
	var px1 := -0.108
	var py0 := -0.002
	var py1 := 0.0215
	_bx(m, x_rear, px0, y_bot, y_top, hw - t, hw)
	_bx(m, px1, x_front, y_bot, y_top, hw - t, hw)
	_bx(m, px0, px1, py1, y_top, hw - t, hw)
	_bx(m, px0, px1, y_bot, py0, hw - t, hw)
	# brass deflector bump behind the port and forward-assist boss
	m.add_box(Vector3(0.016, 0.016, 0.004), 0.0018, Transform3D(Basis.IDENTITY, Vector3(-0.172, 0.006, hw + 0.0006)))
	b.mb("alu").add_cyl(0.0068, 0.0, 0.0075, Kit.along_z(Vector3(-0.136 + 0.052 * 0.0, -0.0105, hw - 0.0005)), 0.0015, 24)
	m.add_cyl(0.0042, 0.0, 0.011, Kit.along_z(Vector3(-0.136, -0.0105, hw + 0.0065)), 0.001, 20)
	# dark interior liner seen through the port
	_bx(dk, x_rear + 0.01, x_front - 0.01, y_bot + t, y_top - t, -hw + t, -hw + t + 0.0004, 0.0001)
	# top rail with its ribs, plus a short front/rear wall relief
	Kit.rail_top(m, x_rear + 0.002, x_front + 0.006, y_top, 0.0215 if not slim else 0.0200)
	# rear window and forward collar
	b.mb("alu").add_cyl(0.0182, x_front, x_front + 0.0085, Transform3D.IDENTITY, 0.0012, 36)
	steel.add_tube(0.0172, 0.0118, x_front + 0.0085, x_front + 0.0105, Transform3D.IDENTITY, 36, 0.0003)
	# dust cover (animates open on firing)
	b.begin_group("dust_cover", Vector3((px0 + px1) * 0.5, py0 - 0.001, hw + 0.0006), {
		"type": "rotate", "axis": Vector3(1, 0, 0), "amount": 78.0,
		"keys": [[0.0, 0.0], [0.18, 0.0], [0.26, 1.0], [0.72, 1.0], [0.84, 0.0], [1.0, 0.0]]})
	_bx(b.mb("alu"), px0 + 0.002, px1 - 0.002, py0 - 0.0012, py1 + 0.0012, hw - 0.0006, hw + 0.0016, 0.0009)
	Kit.pin(steel, Vector3((px0 + px1) * 0.5, py0 - 0.001, hw + 0.0006), 0.0014, 0.0, false)
	b.end_group()
	# --- lower
	var lp := PackedVector2Array([
		Vector2(-0.205, -0.0235), Vector2(0.040, -0.0235), Vector2(0.040, -0.050), Vector2(0.012, -0.052),
		Vector2(0.012, -0.108), Vector2(-0.038, -0.108), Vector2(-0.038, -0.044), Vector2(-0.083, -0.044),
		Vector2(-0.083, -0.058), Vector2(-0.115, -0.058), Vector2(-0.150, -0.050), Vector2(-0.205, -0.046)])
	var radii := PackedFloat32Array([0, 0, 0.003, 0.002, 0.002, 0.002, 0.002, 0.002, 0.002, 0.003, 0.004, 0.003])
	var poly := MeshBuilder.rounded_poly(lp, radii, 4)
	m.add_extrude(poly, W, 0.0016, Transform3D.IDENTITY, 3)
	# magwell mouth: dark opening plate with a lip
	_bx(dk, -0.036, 0.010, -0.1086, -0.1076, -hw + 0.004, hw - 0.004, 0.0001)
	# trigger guard strap
	var gpath: Array = [Vector3(-0.0385, -0.062, 0), Vector3(-0.0435, -0.082, 0), Vector3(-0.066, -0.0925, 0), Vector3(-0.088, -0.0885, 0), Vector3(-0.098, -0.072, 0), Vector3(-0.1, -0.058, 0)]
	var gprof := MeshBuilder.rounded_rect(0.0046, 0.0118, 0.0017, 3)
	m.add_sweep(gprof, MeshBuilder.path_frames(gpath, 7), true)
	# pins and takedown lugs
	Kit.pin(steel, Vector3(0.0315, -0.0375, 0), 0.0027, W + 0.001)
	Kit.pin(steel, Vector3(-0.1915, -0.0365, 0), 0.0027, W + 0.001)
	Kit.pin(steel, Vector3(-0.066, -0.032, 0), 0.0022, W + 0.0004)    # trigger pin
	Kit.pin(steel, Vector3(-0.1, -0.0315, 0), 0.0022, W + 0.0004)     # hammer pin
	# magazine release button on the right, catch on the left
	m.add_cyl(0.0046, 0.0, 0.0042, Kit.along_z(Vector3(-0.030, -0.0545, hw - 0.0004)), 0.0012, 20)
	m.add_cyl(0.0046, 0.0, 0.0042, Transform3D(Kit.along_z(Vector3(-0.030, -0.0545, -hw + 0.0004)).basis * Basis(Vector3.UP, PI), Vector3(-0.030, -0.0545, -hw + 0.0004)), 0.0012, 20)
	# selector boss on the left
	steel.add_cyl(0.0072, 0.0, 0.0012, Transform3D(Kit.along_z(Vector3(0, 0, 0)).basis * Basis(Vector3.UP, PI), Vector3(-0.0845, -0.0345, -hw + 0.0003)), 0.0003, 28)
	# rear extension boss and shoulder
	m.add_cyl(0.0188, x_rear - 0.012, x_rear + 0.001, Transform3D.IDENTITY, 0.0014, 36)
	steel.add_tube(0.0155, 0.0138, x_rear - 0.016, x_rear - 0.012, Transform3D.IDENTITY, 36)
	# lightening pockets on the slim variant
	if slim:
		for i in 5:
			var cx := -0.185 + i * 0.0155
			Kit.pocket(dk, Vector3(0.010, 0.005, 0.0006), Transform3D(Basis.IDENTITY, Vector3(cx, -0.0345 - (i % 2) * 0.0, hw + 0.0003)), 0.0022)
			Kit.pocket(dk, Vector3(0.010, 0.005, 0.0006), Transform3D(Basis.IDENTITY, Vector3(cx, -0.0345, -hw - 0.0003)), 0.0022)
		Kit.pocket(dk, Vector3(0.020, 0.020, 0.0006), Transform3D(Basis.IDENTITY, Vector3(-0.013, -0.082, hw + 0.0003)), 0.004)
		Kit.pocket(dk, Vector3(0.020, 0.020, 0.0006), Transform3D(Basis.IDENTITY, Vector3(-0.013, -0.082, -hw - 0.0003)), 0.004)
	else:
		# fine magwell flare and grip-screw boss
		m.add_box(Vector3(0.056, 0.003, W + 0.002), 0.0012, Transform3D(Basis.IDENTITY, Vector3(-0.013, -0.1065, 0)))
	# --- detail pass: port lip, forward-assist teeth, bolt catch, detents, markings, rail index numbers
	var bright := b.mb("steel_bright")
	_bx(bright, px0 - 0.0008, px1 + 0.0008, py1, py1 + 0.0007, hw - 0.0003, hw + 0.0002, 0.0002)
	_bx(bright, px0 - 0.0008, px1 + 0.0008, py0 - 0.0007, py0, hw - 0.0003, hw + 0.0002, 0.0002)
	for i in 8:
		var a := TAU * i / 8.0
		steel.add_box(Vector3(0.0008, 0.0008, 0.0040), 0.0002, Transform3D(Basis.IDENTITY, Vector3(-0.136 + cos(a) * 0.0040, -0.0105 + sin(a) * 0.0040, hw + 0.0115)))
	# bolt catch paddle on the left with its roll pin
	_bx(steel, -0.050, -0.032, -0.030, -0.021, -hw - 0.0024, -hw - 0.0004, 0.0008)
	for i in 4:
		_bx(steel, -0.048 + i * 0.004, -0.047 + i * 0.004, -0.0215, -0.0205, -hw - 0.0024, -hw - 0.0004, 0.0001)
	Kit.pin(steel, Vector3(-0.041, -0.040, 0), 0.0014, W + 0.0006)
	# pin detent springs' set screw and buffer retainer seen at the rear
	Kit.hex_bolt(steel, Vector3(-0.150, -0.050, hw), Vector3(0, 0, 1), 0.0016)
	steel.add_cyl(0.0021, 0.0, 0.0040, Kit.along_y(Vector3(x_rear - 0.004, -0.0195, 0)), 0.0005, 12)
	# selector markings (SAFE / FIRE dots and an arc) and a serial plate on the magwell
	var mk := b.mb("mark_white")
	for i in 3:
		var a2 := deg_to_rad(90.0 + i * 45.0)
		mk.add_cyl(0.0010, 0.0, 0.0004, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.0845 + cos(a2) * 0.0105, -0.0345 + sin(a2) * 0.0105, -hw - 0.0002)), 0.0001, 8)
	for i in 7:
		mk.add_box(Vector3(0.0022 if i != 3 else 0.0012, 0.0036, 0.0003), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-0.030 + i * 0.0035, -0.088, -hw - 0.0006)))
	mk.add_box(Vector3(0.026, 0.0004, 0.0003), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-0.0195, -0.0930, -hw - 0.0006)))
	# rail slot index numbers on the top rail flats
	var n_rail := int((x_front + 0.006 - x_rear - 0.002) / 0.010)
	for i in range(0, n_rail, 2):
		mk.add_box(Vector3(0.0014, 0.0002, 0.0010), 0.0001, Transform3D(Basis.IDENTITY, Vector3(x_rear + 0.007 + i * 0.010, y_top + 0.0047, (0.0215 if not slim else 0.0200) * 0.5 - 0.0024)))
	# magwell flare bevel and receiver parting line
	b.mb("hole").add_box(Vector3(0.050, 0.0004, 0.0004), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-0.083, y_bot - 0.0002, hw + 0.0002)))
	b.mb("hole").add_box(Vector3(0.050, 0.0004, 0.0004), 0.0001, Transform3D(Basis.IDENTITY, Vector3(-0.083, y_bot - 0.0002, -hw - 0.0002)))
	_anchors(b, slim)

static func _anchors(b: ModelBuilder, slim: bool) -> void:
	var W: float = 0.036 if slim else 0.040
	var hw := W * 0.5
	var x_rear := -0.205
	var x_front := 0.005
	var y_top := 0.0255
	# --- anchors (slot sockets). Names match the offers in the part JSON.
	b.anchor_at("mount", Vector3.ZERO)
	b.anchor_at("slot:barrel", Vector3(x_front, 0, 0))
	b.anchor_at("slot:handguard", Vector3(x_front + 0.0105, 0, 0))
	b.anchor_at("slot:stock", Vector3(x_rear - 0.012, 0, 0))
	b.anchor_at("slot:grip", Vector3(-0.099, -0.058, 0))
	b.anchor_at("slot:magazine", Vector3(-0.013, -0.1087, 0))
	b.anchor_at("slot:optic", Vector3(-0.045, y_top + 0.0042, 0))
	b.anchor_at("slot:rear_sight", Vector3(-0.185, y_top + 0.0042, 0))
	b.anchor_at("slot:charging_handle", Vector3(x_rear, 0.0205, 0))
	b.anchor_at("slot:bolt", Vector3(-0.012, 0, 0))
	b.anchor_at("slot:trigger", Vector3(-0.066, -0.032, 0))
	b.anchor_at("slot:hammer", Vector3(-0.1, -0.0315, 0))
	b.anchor_at("slot:selector", Vector3(-0.0845, -0.0345, -hw))
