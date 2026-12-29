class_name RangeJunk
extends Node3D
## A table of things to shoot at: cans, bottles, melons, a crate and a red keg. Real physics: a hit pushes with the round's
## damage, glass and melons break up, the crate takes a few rounds, the keg throws everything about.

signal broke(sound: String, db: float)

const TABLE_Y := 0.86
const KINDS := {
	"can": {"hp": 9999.0, "mass": 0.12}, "bottle": {"hp": 1.0, "mass": 0.5}, "melon": {"hp": 8.0, "mass": 2.5},
	"crate": {"hp": 100.0, "mass": 4.0}, "keg": {"hp": 40.0, "mass": 6.0},
}

var props: Array = []                  # {"body", "kind", "hp", "home", "done", "r"}
var _bits: Array = []                  # {"node", "t"}
var _boom: MeshInstance3D
var _boom_t := 9.0
var gravity := 1.0                     # of the usual: see the switches for fun in range.gd
var touchy := false                    # everything that breaks goes off like the keg

func _ready() -> void:
	_still(Vector3(3.4, 0.05, 0.6), Vector3(0, TABLE_Y - 0.025, 0), Color(0.33, 0.22, 0.13))
	for x in [-1.6, 1.6]:
		_still(Vector3(0.07, TABLE_Y - 0.05, 0.5), Vector3(x, TABLE_Y * 0.5 - 0.025, 0), Color(0.16, 0.17, 0.19))
	_still(Vector3(6.0, 0.4, 60.0), Vector3(0, -0.2, -20.0), Color.TRANSPARENT)
	for side in [-1.0, 1.0]:
		_still(Vector3(0.4, 4.0, 60.0), Vector3(side * 2.6, 1.6, -20.0), Color.TRANSPARENT)
	var reds := [Color(0.80, 0.16, 0.12), Color(0.92, 0.74, 0.16), Color(0.15, 0.45, 0.75)]
	for row in 3:
		for i in 3 - row:
			_prop("can", Vector3(-1.32 + row * 0.055 + i * 0.11, TABLE_Y + 0.066 + row * 0.133, 0), reds[(row + i) % 3])
	for i in 3:
		_prop("bottle", Vector3(-0.72 + i * 0.17, TABLE_Y + 0.13, 0.02 * (i % 2)), [Color(0.12, 0.42, 0.18), Color(0.45, 0.25, 0.08), Color(0.35, 0.55, 0.62)][i])
	_prop("crate", Vector3(0.18, TABLE_Y + 0.151, 0), Color(0.62, 0.44, 0.24))
	_prop("melon", Vector3(0.18, TABLE_Y + 0.303 + 0.12, 0), Color(0.16, 0.42, 0.14))
	_prop("melon", Vector3(0.62, TABLE_Y + 0.121, 0), Color(0.20, 0.48, 0.16))
	_prop("keg", Vector3(1.18, TABLE_Y + 0.201, 0), Color(0.78, 0.10, 0.08))

func _paint(c: Color, rough := 0.5, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	m.emission_enabled = true              # the lane is dim that far out
	m.emission = c
	m.emission_energy_multiplier = 0.12
	return m

func _still(size: Vector3, at: Vector3, c: Color) -> void:
	var b := StaticBody3D.new()
	b.position = at
	var s := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	s.shape = box
	b.add_child(s)
	if c.a > 0.0:
		var mi := MeshInstance3D.new()
		var m := BoxMesh.new()
		m.size = size
		mi.mesh = m
		mi.material_override = _paint(c, 0.8)
		b.add_child(mi)
	add_child(b)

func _mesh(parent: Node3D, m: Mesh, at: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.position = at
	mi.material_override = mat
	parent.add_child(mi)
	return mi

static func _tube(r0: float, r1: float, h: float, sides := 20) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r1
	c.bottom_radius = r0
	c.height = h
	c.radial_segments = sides
	c.rings = 1
	return c

static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b

func _prop(kind: String, at: Vector3, c: Color) -> void:
	var b := RigidBody3D.new()
	b.mass = KINDS[kind]["mass"]
	b.position = at
	b.freeze = true                        # the stack stands dead still until the first hit
	b.continuous_cd = true
	b.linear_damp = 0.3
	b.angular_damp = 1.0
	b.gravity_scale = gravity
	var s := CollisionShape3D.new()
	var r := 0.05
	match kind:
		"can":
			var shape := BoxShape3D.new()          # a stack of round shapes never comes to rest
			shape.size = Vector3(0.092, 0.13, 0.092)
			s.shape = shape
			_mesh(b, _tube(0.05, 0.05, 0.118), Vector3.ZERO, _paint(c, 0.35, 0.3))
			for y in [-0.062, 0.062]:
				_mesh(b, _tube(0.047, 0.047, 0.006), Vector3(0, y, 0), _paint(Color(0.75, 0.76, 0.78), 0.3, 0.8))
			_mesh(b, _tube(0.0504, 0.0504, 0.03), Vector3.ZERO, _paint(Color(0.93, 0.91, 0.85), 0.5))
		"bottle":
			var shape := CylinderShape3D.new()
			shape.radius = 0.04
			shape.height = 0.26
			s.shape = shape
			r = 0.08
			var m := _paint(c, 0.08, 0.0)
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color.a = 0.72
			_mesh(b, _tube(0.04, 0.04, 0.15), Vector3(0, -0.055, 0), m)
			_mesh(b, _tube(0.04, 0.015, 0.045), Vector3(0, 0.0425, 0), m)
			_mesh(b, _tube(0.015, 0.014, 0.065), Vector3(0, 0.0975, 0), m)
			_mesh(b, _tube(0.0412, 0.0412, 0.06), Vector3(0, -0.055, 0), _paint(Color(0.92, 0.88, 0.76), 0.8))
		"melon":
			var shape := SphereShape3D.new()
			shape.radius = 0.12
			s.shape = shape
			r = 0.12
			var ball := SphereMesh.new()
			ball.radius = 0.12
			ball.height = 0.24
			ball.radial_segments = 24
			ball.rings = 12
			var m := ShaderMaterial.new()
			m.shader = Shader.new()
			m.shader.code = "shader_type spatial;\nuniform vec3 tint : source_color;\nvarying vec3 p;\nvoid vertex() { p = VERTEX; }\nvoid fragment() { float a = atan(p.z, p.x); float s = smoothstep(-0.2, 0.35, sin(a * 9.0 + sin(p.y * 70.0) * 0.6)); ALBEDO = mix(tint * 0.45, tint * 1.5, s); EMISSION = ALBEDO * 0.12; ROUGHNESS = 0.45; }"
			m.set_shader_parameter("tint", c)
			_mesh(b, ball, Vector3.ZERO, m)
			_mesh(b, _tube(0.008, 0.005, 0.03, 8), Vector3(0, 0.13, 0), _paint(Color(0.4, 0.33, 0.15)))
			b.angular_damp = 1.5
		"crate":
			var shape := BoxShape3D.new()
			shape.size = Vector3(0.34, 0.30, 0.30)
			s.shape = shape
			r = 0.16
			var dark := _paint(c * 0.7, 0.9)
			_mesh(b, _box(Vector3(0.32, 0.28, 0.28)), Vector3.ZERO, _paint(c, 0.9))
			for y in [-0.135, 0.135]:
				_mesh(b, _box(Vector3(0.34, 0.03, 0.30)), Vector3(0, y, 0), dark)
			for x in [-0.155, 0.155]:
				_mesh(b, _box(Vector3(0.03, 0.30, 0.30)), Vector3(x, 0, 0), dark)
			var plank := _mesh(b, _box(Vector3(0.36, 0.03, 0.296)), Vector3.ZERO, dark)
			plank.rotation.z = 0.72
		"keg":
			var shape := CylinderShape3D.new()
			shape.radius = 0.13
			shape.height = 0.40
			s.shape = shape
			r = 0.18
			_mesh(b, _tube(0.125, 0.125, 0.40, 28), Vector3.ZERO, _paint(c, 0.4, 0.2))
			for y in [-0.195, -0.066, 0.066, 0.195]:
				_mesh(b, _tube(0.131, 0.131, 0.012, 28), Vector3(0, y, 0), _paint(Color(0.55, 0.07, 0.06), 0.4, 0.3))
			_mesh(b, _tube(0.1262, 0.1262, 0.07, 28), Vector3.ZERO, _paint(Color(0.97, 0.82, 0.18), 0.5))
	b.add_child(s)
	add_child(b)
	props.append({"body": b, "kind": kind, "hp": KINDS[kind]["hp"], "home": at, "done": false, "r": r, "tint": c})

## A round comes in along a line through the table's plane. Returns whether it struck something.
## `pen` is what the bullet has left to go through things: something that breaks lets a strong one on to what is behind it.
func hit(from: Vector3, to: Vector3, damage: float, pen := 0.0) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	var got := get_world_3d().direct_space_state.intersect_ray(q)
	if got.is_empty():
		return false
	var p := _of(got["collider"])
	if p.is_empty():                        # the table, or the floor
		broke.emit("thud", -10.0)
		_scatter(got["position"], Color(0.45, 0.36, 0.27), 3, 0.015, 1.0)
		return true
	_wake()
	var dir := (to - from).normalized()
	var body: RigidBody3D = p["body"]
	body.apply_impulse((dir + Vector3(0, 0.25, 0)) * clampf(damage * 0.028, 0.25, 4.5) * sqrt(body.mass), got["position"] - body.global_position)
	p["hp"] -= damage
	match p["kind"]:
		"can":
			broke.emit("clank", -8.0)
		"crate":
			broke.emit("thud", -6.0)
			_scatter(got["position"], p["tint"], 3, 0.025, 1.2)
	if p["hp"] <= 0.0:
		_break(p, dir)
		var left := pen - (26.0 if p["kind"] in ["crate", "keg"] else 14.0)
		if left > 0.0:
			hit(got["position"] + dir * 0.01, to, damage * 0.7, left)
	return true

func _of(body: Object) -> Dictionary:
	for p in props:
		if is_instance_valid(p["body"]) and p["body"] == body:
			return p
	return {}

func _wake() -> void:
	for p in props:
		if is_instance_valid(p["body"]) and p["body"].freeze:
			p["body"].freeze = false

## A soft push for everything within `reach`: it topples but does not break.
func shove(at: Vector3, dir: Vector3, reach: float) -> void:
	_wake()
	for p in props:
		if p["done"] or not is_instance_valid(p["body"]):
			continue
		var b: RigidBody3D = p["body"]
		var near := 1.0 - b.global_position.distance_to(at) / reach
		if near > 0.0:
			b.apply_impulse((dir + Vector3(0, 0.35, 0)) * near * 2.6 * b.mass, Vector3(0, p["r"] * 0.6, 0))

func _break(p: Dictionary, dir: Vector3) -> void:
	if not is_instance_valid(p["body"]):
		return
	var at: Vector3 = p["body"].global_position
	p["done"] = true
	p["body"].collision_layer = 0
	p["body"].queue_free()
	p["body"] = null
	match p["kind"]:
		"bottle":
			broke.emit("glass", -6.0)
			_scatter(at, p["tint"], 12, 0.028, 2.2)
		"melon":
			broke.emit("splat", -4.0)
			_scatter(at, Color(0.88, 0.16, 0.18), 12, 0.05, 2.6)
			_scatter(at, p["tint"], 6, 0.06, 2.0)
		"crate":
			broke.emit("thud", -2.0)
			_scatter(at, p["tint"], 14, 0.07, 1.8)
		"keg":
			broke.emit("boom", 0.0)
			_scatter(at, p["tint"], 12, 0.08, 6.0)
			_go_off(at, 1.0)
	if touchy and p["kind"] != "keg":
		broke.emit("boom", -6.0)
		_go_off(at, 0.6)

func _go_off(at: Vector3, big: float) -> void:
	_flash(at)
	for o in props:
		if not is_instance_valid(o["body"]):
			continue
		var away: Vector3 = o["body"].global_position - at
		var push := clampf(1.0 - away.length() / (1.9 * big), 0.0, 1.0)
		if o["kind"] in ["bottle", "melon"] and push > 0.45:
			_break.call_deferred(o, away.normalized())
		else:
			o["body"].apply_impulse((away.normalized() + Vector3(0, 0.8, 0)) * push * 3.2 * o["body"].mass, Vector3(0.0, 0.02, 0.0))

## Pieces that fly, fall and are gone after two seconds. They touch nothing: that is all a phone can take.
func _scatter(at: Vector3, c: Color, n: int, size: float, speed: float) -> void:
	var m := _paint(c, 0.5)
	for i in n:
		var mi := _mesh(self, _box(Vector3(randf_range(0.4, 1.2), randf_range(0.2, 0.7), randf_range(0.3, 1.0)) * size), to_local(at), m)
		mi.rotation = Vector3(randf(), randf(), randf()) * TAU
		var v := Vector3(randf_range(-1, 1), randf_range(-0.2, 1.4), randf_range(-1.2, 0.6)).normalized() * speed * randf_range(0.4, 1.1)
		_bits.append({"node": mi, "v": v, "w": Vector3(randf(), randf(), randf()) * 14.0, "t": 0.0})

func _flash(at: Vector3) -> void:
	if _boom == null:
		var s := SphereMesh.new()
		s.radius = 0.5
		s.height = 1.0
		s.radial_segments = 20
		s.rings = 10
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_boom = _mesh(self, s, Vector3.ZERO, m)
	_boom.position = to_local(at)
	_boom_t = 0.0

func _process(delta: float) -> void:
	for b in _bits:
		b["t"] += delta
		b["v"].y -= 9.8 * gravity * delta
		var n: MeshInstance3D = b["node"]
		if n.position.y > 0.02 or b["v"].y > 0.0:
			n.position += b["v"] * delta
			n.rotation += b["w"] * delta
		if b["t"] > 2.0:
			n.queue_free()
	_bits = _bits.filter(func(b): return b["t"] <= 2.0)
	if _boom != null:
		_boom_t += delta
		_boom.visible = _boom_t < 0.45
		_boom.scale = Vector3.ONE * (0.5 + _boom_t * 5.0)
		_boom.material_override.albedo_color = Color(1.0, 0.62, 0.22) * maxf(0.0, 1.0 - _boom_t / 0.45)
	for p in props:
		if not p["done"] and is_instance_valid(p["body"]) and not p["body"].freeze:
			var b: RigidBody3D = p["body"]
			if b.position.y < TABLE_Y - 0.1 or b.sleeping and b.position.y < -0.5 or (b.position - p["home"]).length() > 0.25:
				p["done"] = true

func left_over() -> int:
	return props.filter(func(p): return not p["done"]).size()
