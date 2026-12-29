class_name RangeGadgets
extends Node3D
## The toys on the rail and what comes out of them: paint, foam, gel, glitter, smoke, bubbles, a whistle and a scanner. The
## Gadget button (Q) uses the next one that is ready. Nothing here counts for a score, and all of it is off in a drill.

## id -> [name on the button, seconds until it is ready again]
const TOYS := {
	"acc_paint_splat_gun": ["Paint", 0.35], "acc_foam_rocket_tube": ["Rocket", 1.6], "acc_gel_blob_launcher": ["Gel", 1.2],
	"acc_glitter_grenade_pod": ["Glitter", 3.0], "acc_smoke_puff_mortar": ["Smoke", 9.0], "acc_bubble_cannon": ["Bubbles", 2.5],
	"acc_sound_whistle_pod": ["Whistle", 4.0], "acc_ping_scanner": ["Scan", 15.0], "acc_confetti_launcher": ["Confetti", 2.5],
}
const HELPS := ["acc_foam_rocket_tube", "acc_gel_blob_launcher", "acc_glitter_grenade_pod", "acc_sound_whistle_pod", "acc_smoke_puff_mortar"]
const SPEED := {"paint": 48.0, "foam": 24.0, "gel": 30.0, "glitter": 20.0, "smoke": 13.0}
const PAINTS := [Color(0.85, 0.08, 0.02), Color(0.02, 0.25, 0.85), Color(0.90, 0.50, 0.0), Color(0.04, 0.55, 0.08), Color(0.75, 0.03, 0.40)]
const DROP := 9.8

var range_node: FiringRange
var toys: Array = []                   # [{"id", "node", "ready": when it can be used again}]
var smoke_left := 0.0
var gel_left := 0.0
var daze_left := 0.0                   # hit by a foam rocket: it stops for a moment
var lure_left := 0.0                   # it goes where the noise or the glitter is
var lure_x := 0.0
var helped := false                    # one of them had a hand in this string: it is not compared with others
var _next := 0
var _paint := 0
var _fly: Array = []                   # [{"kind", "node", "v", "t", "spent"}]
var _bubbles: Array = []               # [{"node", "v", "r", "t", "turn"}]
var _smoke: Array = []                 # [{"node", "mat", "at", "big", "turn"}]
var _marks: Array = []                 # paint and gel that stick
var _rings: Array = []                 # [{"node", "mat"}] of the scanner
var _rings_left := 0.0
var _dust: Array = []

func gather(part_nodes: Dictionary) -> void:
	for key in part_nodes:
		var id: String = part_nodes[key].get_meta("part_id", "")
		if TOYS.has(id):
			toys.append({"id": id, "node": part_nodes[key], "ready": 0.0})

func any() -> bool:
	return not toys.is_empty() and range_node.drill == null

## The one the button would use now, or the one that is ready soonest.
func up() -> Dictionary:
	for k in toys.size():
		var t: Dictionary = toys[(_next + k) % toys.size()]
		if t["ready"] <= range_node._clock:
			return t
	return toys.reduce(func(a, b): return a if a["ready"] <= b["ready"] else b)

## 0 when it was just used, 1 when it is ready.
func filled() -> float:
	var t := up()
	return clampf(1.0 - (t["ready"] - range_node._clock) / float(TOYS[t["id"]][1]), 0.0, 1.0)

func label() -> String:
	return TOYS[up()["id"]][0]

func use() -> void:
	if not any():
		return
	var g := range_node
	var t := up()
	if t["ready"] > g._clock:
		g.sfx.play("click", -14.0, 1.4)
		return
	t["ready"] = g._clock + float(TOYS[t["id"]][1])
	_next = (toys.find(t) + 1) % toys.size()
	if t["id"] in HELPS:
		helped = true
	match t["id"]:
		"acc_paint_splat_gun":
			_paint = (_paint + 1) % PAINTS.size()
			_throw("paint", t["node"])
			g.sfx.play("cough", -12.0, 1.9)
		"acc_foam_rocket_tube":
			_throw("foam", t["node"])
			g.sfx.play("cough", -6.0, 0.7)
		"acc_gel_blob_launcher":
			_throw("gel", t["node"])
			g.sfx.play("splat", -12.0, 1.5)
		"acc_glitter_grenade_pod":
			_throw("glitter", t["node"])
			g.sfx.play("cough", -9.0, 1.1)
		"acc_smoke_puff_mortar":
			_throw("smoke", t["node"])
			g.sfx.play("cough", -4.0, 0.5)
		"acc_bubble_cannon":
			_blow(t["node"])
			g.sfx.play("pop", -10.0, 0.8)
		"acc_sound_whistle_pod":
			g.sfx.play("whistle", -6.0)
			lure(0.0, 3.0)
			if g.target_kind == "Pop-ups" and g._pop < 0:
				g._pop_t = 0.0                            # the next one looks up at once
		"acc_ping_scanner":
			_scan()
		"acc_confetti_launcher":
			g.tricks.cheer()

func lure(x: float, s: float) -> void:
	lure_x = clampf(x, -FiringRange.LANE_HALF + 0.5, FiringRange.LANE_HALF - 0.5)
	lure_left = s

## How fast a target moves against the usual.
func pace() -> float:
	return 0.0 if daze_left > 0.0 else 0.35 if gel_left > 0.0 else 1.0

func smoky() -> bool:
	return smoke_left > 0.0

## Paint sticks to one of the targets that stand there now.
func painted() -> bool:
	return _marks.any(func(m): return is_instance_valid(m["node"]) and m.get("target", false))

## A drill starts: whatever is in the air is gone.
func clear_air() -> void:
	for f in _fly:
		_done(f)
	_fly.clear()
	for b in _bubbles:
		b["node"].queue_free()
	_bubbles.clear()
	smoke_left = 0.0
	_rings_left = 0.0

## A new target comes clean and unhurt.
func fresh_target() -> void:
	var old: Node3D = range_node._holder            # on its way out, and what sticks to it goes along
	_marks = _marks.filter(func(m): return is_instance_valid(m["node"]) and (old == null or not old.is_ancestor_of(m["node"])))
	gel_left = 0.0
	daze_left = 0.0
	lure_left = 0.0

# ---------------------------------------------------------------- through the air

func _throw(kind: String, from: Node3D) -> void:
	var g := range_node
	var a := g.aim()
	var dir := Vector3(tan(deg_to_rad(a.x)), tan(deg_to_rad(a.y)), -1.0).normalized()
	var start := from.global_position + g.gun.global_basis.x.normalized() * 0.06
	var to := g.tricks.ends_at(g.eye(), dir)
	if kind == "smoke":                                  # it bursts on the way
		to = g.eye().lerp(to, clampf((g.distance * 0.55) / g.eye().distance_to(to), 0.0, 1.0))
	var way := to - start
	var t := minf(way.length() / float(SPEED[kind]), 1.0)             # any longer and it would lob into the ceiling
	var mi := MeshInstance3D.new()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	match kind:
		"foam":
			var c := CylinderMesh.new()
			c.top_radius = 0.012
			c.bottom_radius = 0.026
			c.height = 0.16
			c.radial_segments = 14
			mi.mesh = c
			mi.material_override = FiringRange._paint(Color(0.98, 0.55, 0.08), 0.9)
		_:
			var s := SphereMesh.new()
			s.radius = {"paint": 0.018, "gel": 0.035, "glitter": 0.028, "smoke": 0.035}[kind]
			s.height = s.radius * 2.0
			s.radial_segments = 14
			s.rings = 7
			mi.mesh = s
			mi.material_override = _wet(PAINTS[_paint]) if kind == "paint" else _jelly() if kind == "gel" else FiringRange._paint(Color(0.55, 0.3, 0.8) if kind == "glitter" else Color(0.35, 0.37, 0.4), 0.4, 0.4)
	add_child(mi)
	mi.global_position = start
	_fly.append({"kind": kind, "node": mi, "v": way / t + Vector3(0, 0.5 * DROP * g.gravity() * t, 0), "t": 0.0, "ends": t, "spent": false, "color": PAINTS[_paint]})

## What a thing meets between two points: {"at", "normal", "target": index, "body"} or {}.
func _meets(from: Vector3, to: Vector3) -> Dictionary:
	var g := range_node
	if g.junk != null:
		var got := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
		if not got.is_empty():
			return {"at": got["position"], "normal": got["normal"], "body": got["collider"]}
	var z := -float(g.distance)
	if from.z > z and to.z <= z:
		var on := from.lerp(to, (from.z - z) / (from.z - to.z))
		for i in g._targets.size():
			var t: Dictionary = g._targets[i]
			var off := Vector2(on.x - t["x"], on.y - t["y"])
			if t["down"] <= 0.0 and (absf(off.x) < 0.3 * g.big() and absf(off.y) < 0.4 * g.big() if g.target_kind == "Paper" else off.length() < t["r"]):
				return {"at": on, "normal": Vector3.BACK, "target": i}
	var half := FiringRange.LANE_HALF
	for wall in [[Vector3.UP, 0.0], [Vector3.DOWN, -3.2], [Vector3.RIGHT, -half], [Vector3.LEFT, -half], [Vector3.BACK, -108.6]]:
		var a: float = from.dot(wall[0]) - wall[1]
		var b: float = to.dot(wall[0]) - wall[1]
		if a >= 0.0 and b < 0.0:
			return {"at": from.lerp(to, a / (a - b)), "normal": wall[0]}
	return {}

func _process(delta: float) -> void:
	var g := range_node
	if g == null or g.sfx == null:
		return
	smoke_left = maxf(0.0, smoke_left - delta)
	gel_left = maxf(0.0, gel_left - delta)
	daze_left = maxf(0.0, daze_left - delta)
	lure_left = maxf(0.0, lure_left - delta)
	for f in _fly:
		_move(f, delta)
	_fly = _fly.filter(func(f): return f["t"] < 99.0)
	_float(delta)
	_drift(delta)
	_rings_left = maxf(0.0, _rings_left - delta)
	for i in _rings.size():
		var r: Dictionary = _rings[i]
		if _rings_left <= 0.0 or not is_instance_valid(r["on"]):
			r["node"].visible = false
			continue
		r["node"].global_position = r["on"].global_position + r["off"]
		r["mat"].albedo_color.a = minf(1.0, _rings_left) * (0.7 + 0.3 * sin(g._clock * 9.0))

func _move(f: Dictionary, delta: float) -> void:
	var g := range_node
	f["t"] += delta
	var n: Node3D = f["node"]
	var was := n.global_position
	f["v"].y -= DROP * g.gravity() * delta
	var now: Vector3 = was + f["v"] * delta
	if f["spent"]:                                       # a rocket that has bounced off falls and lies there for a bit
		if now.y < 0.03:
			now.y = 0.03
			f["v"] = Vector3(f["v"].x * 0.6, absf(f["v"].y) * 0.3, f["v"].z * 0.6)
		n.global_position = now
		n.rotate_x(delta * f["v"].length() * 3.0)
		if f["t"] > f["ends"] + 3.0:
			_done(f)
		return
	if f["kind"] in ["smoke", "glitter"] and f["t"] >= f["ends"]:
		_burst(f, now)
		return
	var met := _meets(was, now)
	if met.is_empty():
		n.global_position = now
		if f["kind"] == "foam" and f["v"].length() > 0.1:
			n.global_basis = Basis(Quaternion(Vector3.UP, f["v"].normalized()))
		if f["t"] > 12.0:
			_done(f)
		return
	n.global_position = met["at"] + met["normal"] * 0.02
	match f["kind"]:
		"paint":
			g.sfx.play("splat", clampf(-6.0 - g.distance * 0.1, -18.0, -6.0), 1.7)
			_stick(met, 0.24 + randf() * 0.10, _splat_mat(f["color"]), true)
			_done(f)
		"gel":
			g.sfx.play("splat", -8.0, 0.9)
			_stick(met, 0.30, _splat_mat(Color(0.12, 0.80, 0.15, 0.9)))
			if met.has("target"):
				gel_left = 4.0
			_done(f)
		"foam":
			g.sfx.play("thud", -8.0, 0.7)
			if met.has("target"):
				daze_left = 2.0
				g._targets[met["target"]]["swing"] = 1.0
			elif g.junk != null:
				g.junk.shove(met["at"], f["v"].normalized(), 0.45)
			f["spent"] = true
			f["ends"] = f["t"]
			f["v"] = f["v"].bounce(met["normal"]) * 0.18 + Vector3(randf_range(-0.6, 0.6), 0.6, 0)
		_:
			_burst(f, met["at"] + met["normal"] * 0.05)

func _done(f: Dictionary) -> void:
	f["node"].queue_free()
	f["t"] = 99.0

func _burst(f: Dictionary, at: Vector3) -> void:
	_done(f)
	if f["kind"] == "smoke":
		_cloud(at)
		range_node.sfx.play("splat", -8.0, 0.5)
	else:
		_sparkle(at)
		lure(at.x, 2.5)
		range_node.sfx.play("glass", -10.0, 1.6)

# ---------------------------------------------------------------- what sticks

func _stick(met: Dictionary, size: float, mat: Material, paint := false) -> void:
	var g := range_node
	var on: Node3D = g._targets[met["target"]]["node"] if met.has("target") else met["body"] if met.get("body") is RigidBody3D else self
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	var wide := size * (2.0 if g.big() > 1.0 else 1.0) * clampf(g.distance / 14.0, 1.0, 2.2)         # far off it has to be seen as well
	if met.has("target"):                        # but it is no wider than what it sits on
		wide = minf(wide, 0.36 * g.big() if g.target_kind == "Paper" else g._targets[met["target"]]["r"] * 2.1)
	q.size = Vector2.ONE * wide
	mi.mesh = q
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(mi)
	var n: Vector3 = met["normal"]
	var side := Vector3.UP.cross(n).normalized() if absf(n.y) < 0.9 else Vector3.RIGHT
	mi.global_transform = Transform3D(Basis(side, n.cross(side), n) * Basis(Vector3.BACK, randf() * TAU), met["at"] + n * ((0.004 if g.target_kind == "Paper" or not met.has("target") else 0.014) + 0.0004 * (_marks.size() % 10)))
	_marks.append({"node": mi, "target": met.has("target") and paint})
	if _marks.size() > 40:
		var old: Dictionary = _marks.pop_front()
		if is_instance_valid(old["node"]):
			old["node"].queue_free()

static var _blots: Array = []

static func _blot() -> Texture2D:
	if _blots.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for k in 4:
			var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
			var arms := []
			for i in 13:
				arms.append([rng.randf() * TAU, rng.randf_range(0.45, 0.95), rng.randf_range(0.10, 0.22)])
			for y in 64:
				for x in 64:
					var p := Vector2(x - 31.5, y - 31.5) / 32.0
					var a := clampf((0.58 - p.length()) * 14.0, 0.0, 1.0)
					for arm in arms:                          # drops thrown outward, each on a thin neck
						var u := Vector2.from_angle(arm[0])
						var along := clampf(p.dot(u), 0.0, arm[1])
						var wide := lerpf(0.13, 0.03, along / arm[1])
						a = maxf(a, clampf((wide - (p - u * along).length()) * 16.0, 0.0, 1.0))
						a = maxf(a, clampf((arm[2] * 0.5 - (p - u * arm[1]).length()) * 16.0, 0.0, 1.0))
					img.set_pixel(x, y, Color(1, 1, 1, a))
			img.generate_mipmaps()
			_blots.append(ImageTexture.create_from_image(img))
	return _blots.pick_random()

static func _splat_mat(c: Color) -> StandardMaterial3D:
	var m := _wet(c)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _blot()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _wet(c: Color) -> StandardMaterial3D:
	var m := FiringRange._paint(c, 0.25)
	m.emission_enabled = true                # paint that glows a little: it is there to be seen
	m.emission = Color(c, 1.0)
	m.emission_energy_multiplier = 0.12
	return m

static func _jelly() -> StandardMaterial3D:
	var m := _wet(Color(0.3, 0.95, 0.35, 0.8))
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m

# ---------------------------------------------------------------- bubbles

func _blow(from: Node3D) -> void:
	var g := range_node
	var a := g.aim()
	var dir := Vector3(tan(deg_to_rad(a.x)), tan(deg_to_rad(a.y)), -1.0).normalized()
	for i in 9:
		if _bubbles.size() >= 36:
			_bubbles.pop_front()["node"].queue_free()
		var mi := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 20
		s.rings = 10
		mi.mesh = s
		mi.material_override = _film()
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.global_position = from.global_position + g.gun.global_basis.x.normalized() * 0.09
		mi.scale = Vector3.ONE * 0.01
		_bubbles.append({"node": mi, "r": randf_range(0.035, 0.09), "t": -i * 0.06, "turn": randf() * TAU,
			"v": dir * randf_range(1.4, 3.2) + Vector3(randf_range(-0.35, 0.35), randf_range(0.0, 0.35), 0)})

static var _film_mat: ShaderMaterial

static func _film() -> ShaderMaterial:
	if _film_mat == null:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.5);
	vec3 hue = 0.5 + 0.5 * cos(6.28 * (rim * 1.4 + NORMAL.y * 0.5 + vec3(0.0, 0.33, 0.67)));
	float spot = pow(clamp(dot(normalize(NORMAL), normalize(vec3(-0.5, 0.7, 0.6))), 0.0, 1.0), 60.0);
	ALBEDO = hue * rim * 0.75 + vec3(spot * 0.8) + vec3(0.015);
	ALPHA = 1.0;
}
"""
		_film_mat = ShaderMaterial.new()
		_film_mat.shader = sh
	return _film_mat

func _float(delta: float) -> void:
	for b in _bubbles:
		b["t"] += delta
		var t: float = b["t"]
		var n: Node3D = b["node"]
		n.visible = t > 0.0
		if t <= 0.0:
			continue
		b["v"] = b["v"].lerp(Vector3(sin(t * 0.9 + b["turn"]) * 0.12, 0.05 + sin(t * 1.7 + b["turn"]) * 0.05, -0.35), 1.0 - exp(-delta * 1.1))
		var was := n.global_position
		n.global_position += b["v"] * delta
		n.scale = Vector3.ONE * b["r"] * minf(1.0, 0.2 + t * 3.0) * (1.0 + 0.05 * sin(t * 7.0 + b["turn"]))
		if t > 11.0 or t > 0.3 and not _meets(was, n.global_position).is_empty():
			_pop(b)
	_bubbles = _bubbles.filter(func(b): return b["t"] < 90.0)

func _pop(b: Dictionary) -> void:
	b["node"].queue_free()
	b["t"] = 99.0
	range_node.sfx.play("pop", -16.0, randf_range(0.9, 1.4))

## A bullet from `from` along `way` (as far as the target) that meets a bubble goes no farther.
func catches(from: Vector3, way: Vector3) -> bool:
	for b in _bubbles:
		if b["t"] <= 0.0 or b["t"] > 90.0:
			continue
		var p: Vector3 = b["node"].global_position
		if Geometry3D.get_closest_point_to_segment(p, from, from + way).distance_to(p) < float(b["r"]) + 0.006:
			_pop(b)
			_bubbles = _bubbles.filter(func(x): return x["t"] < 90.0)
			return true
	return false

# ---------------------------------------------------------------- smoke, glitter, the scanner

func _cloud(at: Vector3) -> void:
	smoke_left = 8.0
	for i in 14:
		var s: Dictionary
		if _smoke.size() < 14:
			var mi := MeshInstance3D.new()
			mi.mesh = QuadMesh.new()
			var m := GunLights._glow_mat(Color(0.62, 0.64, 0.67, 0.0), GunLights.glow())
			mi.material_override = m
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			s = {"node": mi, "mat": m}
			_smoke.append(s)
		else:
			s = _smoke[i]
		s["at"] = at + Vector3(randf_range(-1.1, 1.1), randf_range(-0.7, 0.8), randf_range(-0.5, 0.5))
		s["big"] = randf_range(1.6, 2.8)
		s["turn"] = randf() * TAU
		s["from"] = at

func _drift(_delta: float) -> void:
	var t := 8.0 - smoke_left
	var g := range_node
	var warm: bool = g.night_vision() and not g.light_tube()             # warmth comes through smoke
	for s in _smoke:
		s["node"].visible = smoke_left > 0.0
		if smoke_left <= 0.0:
			continue
		var out := 1.0 - exp(-t * 2.2)
		s["node"].position = s["from"].lerp(s["at"], out) + Vector3(sin(t * 0.5 + s["turn"]) * 0.12, t * 0.03, 0)
		s["node"].scale = Vector3.ONE * s["big"] * (0.25 + 0.75 * out)
		var k: float = FiringRange.LIT[g.lights]
		s["mat"].albedo_color = Color(Color(0.62, 0.64, 0.67) * lerpf(0.12, 1.0, k), 0.62 * minf(1.0, smoke_left / 2.5) * minf(1.0, t * 3.0) * (0.12 if warm else 1.0))

var _glitter: CPUParticles3D

func _sparkle(at: Vector3) -> void:
	if _glitter == null:
		_glitter = CPUParticles3D.new()
		_glitter.one_shot = true
		_glitter.emitting = false
		_glitter.amount = 200
		_glitter.lifetime = 2.2
		_glitter.explosiveness = 0.97
		var q := QuadMesh.new()
		q.size = Vector2(0.09, 0.09)
		var m := GunLights._glow_mat(Color.WHITE, GunLights.glow())
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.vertex_color_use_as_albedo = true
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		q.material = m
		_glitter.mesh = q
		_glitter.direction = Vector3.UP
		_glitter.spread = 180.0
		_glitter.initial_velocity_min = 0.6
		_glitter.initial_velocity_max = 2.8
		_glitter.gravity = Vector3(0, -1.2, 0)
		_glitter.damping_min = 0.8
		_glitter.damping_max = 1.8
		_glitter.scale_amount_min = 0.5
		_glitter.scale_amount_max = 2.0
		var g := Gradient.new()
		g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.5, 0.75])
		g.colors = PackedColorArray([Color(1.0, 0.85, 0.4), Color(0.8, 0.5, 1.0), Color(0.5, 0.9, 1.0), Color(1, 1, 1)])
		_glitter.color_initial_ramp = g
		add_child(_glitter)
	_glitter.global_position = at
	_glitter.restart()
	_glitter.emitting = true

## Rings round everything there is to hit, seen through smoke and in the dark.
func _scan() -> void:
	var g := range_node
	var all := []
	if g.junk != null:
		for p in g.junk.props:
			if not p["done"]:
				all.append([p["body"], Vector3.ZERO, p["r"] * 1.5])
	else:
		for t in g._targets:
			if t["down"] <= 0.0:
				all.append([t["node"], Vector3(t["x"], t["y"], -float(g.distance)) - t["node"].global_position, 0.5 * g.big() if g.target_kind == "Paper" else t["r"] * 1.4])
	while _rings.size() < all.size():
		var mi := MeshInstance3D.new()
		mi.mesh = QuadMesh.new()
		var m := GunLights._glow_mat(Color(0.3, 1.0, 1.0), GunLights.ring())
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.no_depth_test = true
		m.render_priority = 5
		mi.material_override = m
		add_child(mi)
		_rings.append({"node": mi, "mat": m, "on": null, "off": Vector3.ZERO})
	for i in _rings.size():
		_rings[i]["node"].visible = i < all.size()
		_rings[i]["on"] = all[i][0] if i < all.size() else null
		if i < all.size():
			_rings[i]["off"] = all[i][1]
			_rings[i]["node"].scale = Vector3.ONE * maxf(all[i][2] * 2.6, g.distance * 0.05)
	_rings_left = 2.0
	g.sfx.play("ring", -18.0, 2.0)
	g.say("%d found at %d m" % [all.size(), g.distance] if not all.is_empty() else "Nothing found")
