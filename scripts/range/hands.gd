class_name RangeHands
extends Node3D
## Two gloved hands that hold whatever gun was built (handoff feature 11, first cut). There are no hold poses to pick from:
## the grip and the front end are cut with planes, the cut gives the size of what is there, and the fingers are laid round
## it. The hands live in the gun's own space (muzzle along +X, up +Y, right side +Z), next to the model and not inside it.

const FINGER := 0.0088                 # radius
const GAP := 0.0205                    # between fingers
const GLOVE := Color(0.062, 0.064, 0.068)
const PAD := Color(0.17, 0.15, 0.12)
const SLEEVE := Color(0.10, 0.12, 0.085)

var bench: Node
var gun: Node3D
var right: Node3D
var left_: Node3D
var _open: Node3D
var _fist: Node3D
var pistol := false
var trigger := Vector3.ZERO
var grab := {"right": Vector3.ZERO, "left": Vector3.ZERO}   # where each palm rests
var _hold_on: Node3D                   # what the left hand holds; it goes along when that moves (a pump)
var _hold_rest := Transform3D.IDENTITY
var _lever: Node3D
var _lever_rest := Transform3D.IDENTITY
var _knob: Node3D                      # what is pulled to work the action: handle, slide, bolt knob or the bolt itself
var _knob_at := Vector3.ZERO           # in the knob's own space
var _feed: Node3D
var _feed_at := Vector3.ZERO
var _off := {"right": Vector3.ZERO, "left": Vector3.ZERO}   # how far each hand is from its hold right now
var _pump := AABB()
var _faces: Array = []                 # [category, mesh, its place on the gun, AABB, triangles once they are needed]

func build(b: Node, g: Node3D) -> void:
	bench = b
	gun = g
	_collect()
	_find_moving()
	_right_hand()
	_left_hand()
	_faces.clear()

func _collect() -> void:
	var inv := gun.global_transform.affine_inverse()
	for key in bench._part_nodes:
		var node: Node3D = bench._part_nodes[key]
		var cat: String = PartDB.get_part(node.get_meta("part_id", "")).get("category", "")
		if cat in ["optic", "optic_mount", "laser", "light", "sling", "bipod", "reticle", "ejection_port", "recoil_spring", "firing_pin", "chamber"]:
			continue
		# the coarsest detail level will do, and there is a quarter as much of it
		var coarse := {}
		for mi in bench._meshes_of(node):
			var n := String(mi.name)
			var at := n.rfind("lod")
			var key2 := [mi.get_parent(), n.substr(0, at) if at >= 0 else n]
			if not coarse.has(key2) or n > String(coarse[key2].name):
				coarse[key2] = mi
		for mi in coarse.values():
			var t: Transform3D = inv * mi.global_transform
			_faces.append([cat, mi, t, t * mi.mesh.get_aabb(), null])

## The parts of the model that move have names; the hands follow them.
func _find_moving() -> void:
	var inv := gun.global_transform.affine_inverse()
	trigger = Vector3(0, -0.04, 0)
	var best := 0
	for g in bench._animated:
		if not is_instance_valid(g) or not gun.is_ancestor_of(g):
			continue
		var box := AABB()
		for mi in bench._meshes_of(g) + ([g] if g is MeshInstance3D else []):
			var b: AABB = (inv * mi.global_transform) * mi.mesh.get_aabb()
			box = b if box.size == Vector3.ZERO else box.merge(b)
		if box.size == Vector3.ZERO:
			continue
		var n := String(g.name)
		var part: Node = g
		while part != null and not part.has_meta("part_id"):
			part = part.get_parent()
		var cat: String = PartDB.get_part(part.get_meta("part_id", "")).get("category", "") if part != null else ""
		if n == "trigger" and cat == "trigger_group":
			trigger = Vector3(box.get_center().x, box.position.y + box.size.y * 0.4, 0.0)
		elif n == "lever" and cat == "receiver":
			_lever = g
			_lever_rest = inv * g.global_transform
		elif n == "own_handguard" and cat == "receiver":
			_pump = box
		var rank: int = 4 if cat == "charging_handle" else 3 if n == "own_charging_handle" else 2 if n == "slide" and cat == "receiver" else 1 if cat == "bolt" else 0
		if rank > best:
			best = rank
			_knob = g
			var at := box.get_center()
			if rank == 2:                                          # over the back of the slide
				at = Vector3(box.position.x + 0.03, box.end.y, 0.0)
			elif rank != 1 and box.end.z > 0.02 and box.size.z < 0.06 and box.position.z > -0.01:
				at = Vector3(at.x, at.y, box.end.z)                # a knob on the right side
			_knob_at = (inv * g.global_transform).affine_inverse() * at
	for f in _faces:
		if f[0] == "magazine":
			if _feed == null or f[3].size.length() > _feed_at.x:
				_feed = f[1]
				_feed_at.x = f[3].size.length()
	if _feed != null:
		var b := (inv * _feed.global_transform) * (_feed as MeshInstance3D).mesh.get_aabb()
		_feed_at = (inv * _feed.global_transform).affine_inverse() * Vector3(b.get_center().x, b.position.y + 0.012, b.get_center().z)

func _now(node: Node3D, at: Vector3) -> Vector3:
	return gun.global_transform.affine_inverse() * node.global_transform * at

## Cut meshes with a plane and return the points of the cut. `keep` says which meshes, `near` which points.
func _cut(at: Vector3, normal: Vector3, keep: Callable, near: Callable) -> Array:
	var out := []
	for f in _faces:
		if not keep.call(f):
			continue
		var box: AABB = f[3]
		var c := box.get_center()
		var reach := absf(normal.x) * box.size.x * 0.5 + absf(normal.y) * box.size.y * 0.5 + absf(normal.z) * box.size.z * 0.5
		if absf((c - at).dot(normal)) > reach:
			continue
		if f[4] == null:
			f[4] = f[2] * f[1].mesh.get_faces()
		var v: PackedVector3Array = f[4]
		var off := at.dot(normal)
		for i in range(0, v.size(), 3):
			var a := v[i].dot(normal) - off
			var b := v[i + 1].dot(normal) - off
			var e := v[i + 2].dot(normal) - off
			if (a < 0.0) == (b < 0.0) and (b < 0.0) == (e < 0.0):
				continue
			for pair in [[a, b, 0, 1], [b, e, 1, 2], [e, a, 2, 0]]:
				if (pair[0] < 0.0) != (pair[1] < 0.0):
					var p: Vector3 = v[i + pair[2]].lerp(v[i + pair[3]], pair[0] / (pair[0] - pair[1]))
					if near.call(p):
						out.append([p, f])
	return out

# ---------------------------------------------------------------- the firing hand

func _right_hand() -> void:
	var has_grip := _faces.any(func(f): return f[0] == "grip")
	var box := AABB()
	for f in _faces:
		if f[0] == "grip":
			box = f[3] if box.size == Vector3.ZERO else box.merge(f[3])
	# how the grip leans: from its cut near the top to its cut near the bottom
	var axis := Vector3(-0.3, -1.0, 0.0).normalized()
	var top := trigger + Vector3(-0.055, 0.0, 0)
	var is_grip := func(f): return f[0] == "grip" if has_grip else f[0] in ["receiver", "stock"]
	if has_grip:
		var hi := _middle(_cut(Vector3(0, box.end.y - box.size.y * 0.3, 0), Vector3.UP, is_grip, func(_p): return true))
		var lo := _middle(_cut(Vector3(0, box.position.y + box.size.y * 0.25, 0), Vector3.UP, is_grip, func(_p): return true))
		if hi != Vector3.INF and lo != Vector3.INF and hi.distance_to(lo) > 0.01:
			axis = (lo - hi).normalized()
			top = hi - axis * (box.size.y * 0.3 - 0.018)
	else:
		# a grip that is one with the frame, or the wrist of a stock: whatever is behind the trigger and below it
		var behind := func(p): return p.x < trigger.x - 0.018 and p.x > trigger.x - 0.13
		var a := _middle(_cut(Vector3(0, trigger.y - 0.01, 0), Vector3.UP, is_grip, behind))
		var z := _middle(_cut(Vector3(0, trigger.y - 0.05, 0), Vector3.UP, is_grip, behind))
		if a != Vector3.INF:
			top = a
			if z != Vector3.INF:
				axis = (z - a).normalized()
	top.x = maxf(top.x, trigger.x - 0.085)
	axis.z = 0.0
	axis = axis.normalized()
	var fwd := Vector3(-axis.y, axis.x, 0.0)
	if fwd.x < 0.0:
		fwd = -fwd
	var rings := []
	for i in 4:
		var at := top + axis * (GAP * i + 0.004)
		var cut := _cut(at, axis, is_grip, func(p): return (p - at).length() < 0.075 and p.x < trigger.x - 0.006)
		rings.append(_ring(cut, at, fwd, Vector3.BACK, 0.021, 0.013))
	pistol = not _faces.any(func(f): return f[0] in ["stock", "handguard", "foregrip"])
	right = _hand(rings, axis, fwd, Vector3.BACK, [112.0, 62.0, 12.0, -38.0], 165.0, [205.0, 238.0, 262.0], Vector3(-0.9, -0.34, 0.30).normalized(), trigger)
	add_child(right)
	grab["right"] = rings[1]["c"]

func _middle(cut: Array) -> Vector3:
	if cut.is_empty():
		return Vector3.INF
	var box := AABB(cut[0][0], Vector3.ZERO)
	for c in cut:
		box = box.expand(c[0])
	return box.get_center()

## Centre and half sizes of what was cut, seen along two directions, held to what a hand can close on.
func _ring(cut: Array, at: Vector3, f: Vector3, r: Vector3, half_f: float, half_r: float) -> Dictionary:
	if cut.is_empty():
		return {"c": at, "a": half_f, "b": half_r}
	var lo := Vector2(9, 9)
	var hi := Vector2(-9, -9)
	for c in cut:
		var p := Vector2((c[0] - at).dot(f), (c[0] - at).dot(r))
		lo = lo.min(p)
		hi = hi.max(p)
	var half := (hi - lo) * 0.5
	return {"c": at + f * (lo.x + half.x) + r * (lo.y + half.y), "a": clampf(half.x, 0.008, 0.034), "b": clampf(half.y, 0.007, 0.032)}

# ---------------------------------------------------------------- the other hand

func _left_hand() -> void:
	left_ = Node3D.new()
	add_child(left_)
	var fore := AABB()
	for f in _faces:
		if f[0] == "foregrip":
			fore = f[3] if fore.size == Vector3.ZERO else fore.merge(f[3])
	if fore.size.y > 0.06 and fore.size.x < 0.09:                  # a post: held like the grip, from the other side
		pistol = false
		var posts := []
		var is_fore := func(f): return f[0] == "foregrip"
		for i in 4:
			var at := Vector3(fore.get_center().x, fore.end.y - 0.022 - GAP * i, 0.0)
			posts.append(_ring(_cut(at, Vector3.UP, is_fore, func(_p): return true), at, Vector3.RIGHT, Vector3.FORWARD, 0.016, 0.014))
		grab["left"] = posts[1]["c"]
		_open = _hand(posts, Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD, [112.0, 62.0, 12.0, -38.0], 165.0, [205.0, 238.0, 262.0], Vector3(-0.80, -0.44, -0.40).normalized(), Vector3.INF)
		_finish_left()
		return
	var front := _best_front()
	if pistol or front.is_empty():
		# round the first hand, a finger lower
		pistol = true
		var rings := []
		var r: Array = right.get_meta("rings")
		var axis: Vector3 = right.get_meta("axis")
		for i in 4:
			var ring: Dictionary = r[i].duplicate()
			ring["c"] += axis * 0.008
			ring["a"] += FINGER * 1.7
			ring["b"] += FINGER * 1.7
			rings.append(ring)
		var f: Vector3 = right.get_meta("fwd")
		_open = _hand(rings, axis, f, Vector3.FORWARD, [100.0, 58.0, 14.0, -22.0], 140.0, [165.0, 128.0, 100.0], Vector3(-0.88, -0.36, -0.42).normalized(), Vector3.INF)
		grab["left"] = rings[1]["c"]
	else:
		var x: float = front["x"]
		var rings := []
		for i in 4:
			var at := Vector3(x - GAP * (i - 1.5), front["y"], 0.0)
			rings.append(_ring(front["cut"], at, Vector3.DOWN, Vector3.BACK, 0.02, 0.02))
			var g: Dictionary = rings[i]
			var low: float = g["c"].y - g["a"]
			g["a"] = minf(g["a"], 0.026)
			g["c"] = Vector3(at.x, front["low"] + g["a"], g["c"].z)
		_open = _hand(rings, Vector3.LEFT, Vector3.DOWN, Vector3.BACK, [38.0, 78.0, 118.0, 152.0], -12.0, [-62.0, -92.0, -118.0], Vector3(-0.80, -0.50, -0.38).normalized(), Vector3.INF)
		_hold_on = front["node"]
		_hold_rest = gun.global_transform.affine_inverse() * _hold_on.global_transform
		grab["left"] = Vector3(x, front["low"], 0.0)
	_finish_left()

## The second shape of this hand: closed over a handle, a slide or a knob from behind and above.
func _finish_left() -> void:
	left_.add_child(_open)
	var rings := []
	for i in 4:
		rings.append({"c": grab["left"] + Vector3(0, 0, -GAP * i + 0.008), "a": 0.009, "b": 0.009})
	_fist = _hand(rings, Vector3.FORWARD, Vector3.UP, Vector3.LEFT, [42.0, -8.0, -62.0, -112.0], 95.0, [135.0, 175.0, 205.0], Vector3(-0.72, -0.42, -0.55).normalized(), Vector3.INF)
	left_.add_child(_fist)
	_fist.visible = false

## Where the other hand can go: the front grip or handguard, or whatever hangs lowest an arm's length ahead of the trigger.
func _best_front() -> Dictionary:
	var guard := AABB()
	for f in _faces:
		if f[0] == "handguard":
			guard = f[3] if guard.size == Vector3.ZERO else guard.merge(f[3])
	var feed_end := trigger.x
	for f in _faces:
		if f[0] == "magazine" and f[3].position.y < -0.08 and f[3].position.x > trigger.x - 0.02:
			feed_end = maxf(feed_end, f[3].end.x)
	var xs := []
	for f in _faces:
		if f[0] == "foregrip":
			xs.append(f[3].get_center().x)
			break
	if _pump.size != Vector3.ZERO:
		xs.append(_pump.get_center().x)
	elif guard.size != Vector3.ZERO:
		xs.append(clampf(guard.position.x + guard.size.x * 0.5, maxf(trigger.x + 0.13, feed_end + 0.05), trigger.x + 0.34))
	for d in [0.24, 0.20, 0.28, 0.17, 0.32]:
		xs.append(maxf(trigger.x + d, feed_end + 0.05))
	for x in xs:
		var cut := _cut(Vector3(x, 0, 0), Vector3.RIGHT, func(f): return not f[0] in ["grip", "stock", "trigger_group", "magazine"] or f[0] == "magazine" and f[3].size.x > 0.16,
			func(p): return absf(p.z) < 0.04 and p.y < 0.03)
		if cut.is_empty():
			continue
		var low := 9.0
		var on: Node3D
		for c in cut:
			if c[0].y < low:
				low = c[0].y
				on = c[1][1]
		if low < -0.12:
			continue
		return {"x": x, "y": low, "low": low, "cut": cut.filter(func(c): return c[0].y < low + 0.045), "node": on}
	return {}

# ---------------------------------------------------------------- making a hand

## `rings` are four cuts, index finger first, along `axis`. A finger is laid round its ring through the angles in `bend`
## (0 is along `f`, 90 along `r`); `palm` is the angle of the palm, `thumb` those of the thumb. `arm` is where the arm goes.
func _hand(rings: Array, axis: Vector3, f: Vector3, r: Vector3, bend: Array, palm: float, thumb: Array, arm: Vector3, to_trigger: Vector3) -> Node3D:
	var on := func(ring: Dictionary, deg: float, out: float) -> Vector3:
		return ring["c"] + f * (cos(deg_to_rad(deg)) * (ring["a"] + out)) + r * (sin(deg_to_rad(deg)) * (ring["b"] + out))
	var glove := _skin()
	var pads := _skin()
	var sleeve := _skin()
	var back: Vector3 = on.call(rings[1], palm, 0.016)
	var wrist: Vector3 = back.lerp(on.call(rings[2], palm, 0.016), 0.5) + arm * 0.062
	var across := (axis - arm * axis.dot(arm)).normalized()
	var rows := [[], [], [], []]                               # the hand from its knuckles over its back to the wrist, four across
	for i in 4:
		var ring: Dictionary = rings[i]
		var thick: float = FINGER * [1.0, 1.03, 1.0, 0.9][i]
		var j := []
		for k in 4:
			j.append(on.call(ring, bend[k], thick + (0.004 if k == 0 else 0.0)))
		if i == 0 and to_trigger != Vector3.INF:              # this one lies along the frame and on the trigger
			var side := r * (thick + 0.006)
			j = [j[0], j[0].lerp(to_trigger, 0.5) + side, to_trigger + side * 1.1 - f * 0.002, to_trigger - r * 0.004 + f * 0.007]
		var heel: Vector3 = on.call(ring, lerpf(bend[0], palm, 0.55), thick * 0.95)
		var at_wrist := wrist + across * (i - 1.5) * 0.0074 + arm * 0.012
		rows[0].append(j[0])
		rows[1].append(heel)
		rows[2].append(heel.lerp(at_wrist, 0.55) + (heel - ring["c"]).normalized() * 0.003)
		rows[3].append(at_wrist)
		_finger(glove, [j[0].lerp(heel, 0.45), j[0], j[1], j[2], j[3]], [thick * 0.95, thick * 1.14, thick * 1.06, thick * 1.0, thick * 0.88])
		var up: Vector3 = (j[0] - ring["c"]).normalized()     # a pad on each knuckle and on the first joint
		_finger(pads, [j[0].lerp(heel, 0.42) + up * 0.0030, j[0] + up * 0.0036, j[0].lerp(j[1], 0.32) + up * 0.0022], [thick * 0.70, thick * 0.92, thick * 0.66])
	_back_of_hand(glove, rows)
	var t0: Vector3 = on.call(rings[0], thumb[0], FINGER * 1.1) - axis * 0.004
	var t1: Vector3 = on.call(rings[0], thumb[1], FINGER * 1.05) - axis * 0.012
	var t2: Vector3 = on.call(rings[0], thumb[2], FINGER) - axis * 0.012 + (f if absf(axis.y) > 0.5 else -axis) * 0.016
	_finger(glove, [rows[2][1], rows[2][0].lerp(t0, 0.5), t0, t1, t2], [0.0120, 0.0142, 0.0124, 0.0108, 0.0092])
	_arm(glove, pads, sleeve, wrist, arm, across)
	var n := Node3D.new()
	for s in [[glove, GLOVE, 0.78, 190.0], [pads, PAD, 0.8, 260.0], [sleeve, SLEEVE, 0.95, 120.0]]:
		n.add_child(_cover(s[0], s[1], s[2], s[3]))
	n.set_meta("rings", rings)
	n.set_meta("axis", axis)
	n.set_meta("fwd", f)
	return n

# A hand is a few skins, each drawn as rows of corners: a skin is {corners, their order}.

static func _skin() -> Dictionary:
	return {"v": PackedVector3Array(), "i": PackedInt32Array()}

## Sew closed rows of equally many corners together, one after the other.
static func _sew(skin: Dictionary, rows: Array) -> void:
	var from: int = skin["v"].size()
	var n: int = rows[0].size()
	var order := PackedInt32Array()
	for k in rows.size():
		skin["v"].append_array(rows[k])
		if k == 0:
			continue
		var a := from + (k - 1) * n
		for i in n:
			var i2 := (i + 1) % n
			order.append_array([a + i, a + n + i, a + i2, a + i2, a + n + i, a + n + i2])
	var v: PackedVector3Array = skin["v"]                      # which way round it was sewn: outside must be outside
	var c: Vector3 = v[from]
	var volume := 0.0
	for k in range(0, order.size(), 3):
		volume += (v[order[k]] - c).dot((v[order[k + 1]] - c).cross(v[order[k + 2]] - c))
	if volume > 0.0:
		order.reverse()
	skin["i"].append_array(order)

static func _curve(p: Array, u: float):                # through all the points, evenly in u from 0 to 1; points or numbers
	var x := clampf(u, 0.0, 1.0) * (p.size() - 1)
	var k := mini(int(x), p.size() - 2)
	return cubic_interpolate(p[k], p[k + 1], p[maxi(k - 1, 0)], p[mini(k + 2, p.size() - 1)], x - k) if p[0] is float else \
		(p[k] as Vector3).cubic_interpolate(p[k + 1], p[maxi(k - 1, 0)], p[mini(k + 2, p.size() - 1)], x - k)

## A bent tube with round ends through `at`, as thick as `thick` says at each point.
static func _finger(skin: Dictionary, at: Array, thick: Array) -> void:
	const AROUND := 14
	var steps := (at.size() - 1) * 5
	var rows := []
	var side := Vector3.ZERO
	for k in range(-3, steps + 4):
		var u := clampf(float(k) / steps, 0.0, 1.0)
		var c: Vector3 = _curve(at, u)
		var d: Vector3 = (_curve(at, minf(u + 0.02, 1.0)) - _curve(at, maxf(u - 0.02, 0.0))).normalized()
		var r: float = _curve(thick, u)
		var past: float = maxf(0.0, maxf(-k, k - steps)) / 3.0        # the round end
		if past > 0.0:
			c += d * (signf(k) * sin(past * PI * 0.5) * r)
			r *= maxf(cos(past * PI * 0.5), 0.02)
		if side == Vector3.ZERO:
			side = d.cross(Vector3.RIGHT if absf(d.x) < 0.8 else Vector3.UP).normalized()
		side = (side - d * side.dot(d)).normalized()
		var other := d.cross(side)
		var row := PackedVector3Array()
		for i in AROUND:
			var a := TAU * i / AROUND
			row.append(c + (side * cos(a) + other * sin(a)) * r)
		rows.append(row)
	_sew(skin, rows)

## One smooth slab from the four knuckles over the back of the hand into the wrist.
static func _back_of_hand(skin: Dictionary, rows: Array) -> void:
	const ACROSS := 9
	const ALONG := 14
	var out := []
	for k in ALONG + 1:
		var u := float(k) / ALONG
		var pts := []
		var ahead := []
		for i in 4:
			var line := [rows[0][i], rows[1][i], rows[2][i], rows[3][i]]
			pts.append(_curve(line, u))
			ahead.append(_curve(line, minf(u + 0.03, 1.0)) - _curve(line, maxf(u - 0.03, 0.0)))
		var thick: float = _curve([FINGER * 1.16, FINGER * 1.42, 0.0148, 0.0172], u) * (0.55 if k == 0 else 1.0)
		var top := PackedVector3Array()
		var low := PackedVector3Array()
		var ends := []
		for i in ACROSS:
			var v := float(i) / (ACROSS - 1)
			var c: Vector3 = _curve(pts, v)
			var along: Vector3 = _curve(pts, minf(v + 0.05, 1.0)) - _curve(pts, maxf(v - 0.05, 0.0))
			var up: Vector3 = (_curve(ahead, v) as Vector3).cross(along).normalized()
			top.append(c + up * thick)
			low.append(c - up * thick)
			if i == 0 or i == ACROSS - 1:
				ends.append([c, up, along.normalized() * (-1.0 if i == 0 else 1.0)])
		var row := top.duplicate()
		for i in [1, 2, 3, 4]:
			var a: float = PI * i / 5.0
			row.append(ends[1][0] + (ends[1][1] * cos(a) + ends[1][2] * sin(a)) * thick)
		low.reverse()
		row.append_array(low)
		for i in [1, 2, 3, 4]:
			var a: float = PI * i / 5.0
			row.append(ends[0][0] + (-ends[0][1] * cos(a) + ends[0][2] * sin(a)) * thick)
		out.append(row)
	_sew(skin, out)

## The cuff of the glove with its strap, and a sleeve that lies in folds.
static func _arm(glove: Dictionary, pads: Dictionary, sleeve: Dictionary, wrist: Vector3, arm: Vector3, across: Vector3) -> void:
	var up := arm.cross(across).normalized()
	var tube := func(skin: Dictionary, prof: Array, folds: float) -> void:        # [how far up the arm, half width]
		var rows := []
		for k in prof.size():
			var row := PackedVector3Array()
			for i in 24:
				var a := TAU * i / 24.0
				var w: float = prof[k][1] * (1.0 + folds * (sin(k * 1.9 + sin(a + k * 0.7) * 1.6) + 0.6 * sin(a * 3.0 + k * 2.3)))
				row.append(wrist + arm * prof[k][0] + across * cos(a) * w * 1.08 + up * sin(a) * w * 0.86)
			rows.append(row)
		_sew(skin, rows)
	tube.call(glove, [[-0.012, 0.020], [-0.004, 0.0262], [0.010, 0.0275], [0.024, 0.0295], [0.036, 0.0322], [0.040, 0.0318], [0.040, 0.026]], 0.0)
	tube.call(pads, [[0.002, 0.024], [0.002, 0.0288], [0.004, 0.0296], [0.018, 0.0308], [0.020, 0.0304], [0.020, 0.025]], 0.0)
	var prof := [[0.030, 0.020], [0.030, 0.0350], [0.033, 0.0372], [0.040, 0.0374], [0.043, 0.0352]]
	for k in 22:
		prof.append([0.046 + k * 0.021, 0.0352 + k * 0.0013])
	tube.call(sleeve, prof, 0.022)

static func _cover(skin: Dictionary, c: Color, rough: float, weave: float) -> MeshInstance3D:
	var v: PackedVector3Array = skin["v"]
	var order: PackedInt32Array = skin["i"]
	var normals := PackedVector3Array()
	normals.resize(v.size())
	for k in range(0, order.size(), 3):
		var face := (v[order[k + 2]] - v[order[k]]).cross(v[order[k + 1]] - v[order[k]])
		normals[order[k]] += face
		normals[order[k + 1]] += face
		normals[order[k + 2]] += face
	for k in normals.size():
		normals[k] = normals[k].normalized()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_INDEX] = order
	var mi := MeshInstance3D.new()
	mi.mesh = ArrayMesh.new()
	mi.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic_specular = 0.25
	Mats._grain(m, "fine", 1.6, weave)
	m.roughness_texture = null
	mi.material_override = m
	return mi

# ---------------------------------------------------------------- moving them

## Called every frame after the gun has been posed. `what` is the action the range is busy with, `f` how far it is (0 to 1),
## `cycling` that the action is being worked by hand after a shot, `rounds` how many go in one by one, `rack` that the reload ends with the handle.
func pose(delta: float, what: String, f: float, cycling: bool, rounds: int, rack: bool) -> void:
	var to_l := Vector3.ZERO
	var to_r := Vector3.ZERO
	var fast_l := 16.0
	var knob: Vector3 = _now(_knob, _knob_at) if _knob != null else grab["right"] + Vector3(0, 0.06, 0)
	var feed: Vector3 = _now(_feed, _feed_at) if _feed != null else grab["left"]
	if feed.y > -0.06:                                             # not a box that hangs down: stay under the frame
		feed = Vector3(feed.x, minf(feed.y, -0.055), -0.03)
	var on_knob := false
	match what:
		"reload" when rounds > 0:                              # to the pouch and back for each of them
			if f > 0.05 and f < 0.82:
				var k := clampf((f - 0.18) / 0.62, 0.0, 0.999) * rounds
				to_l = feed + Vector3(-0.02, -0.012 - 0.09 * absf(cos(PI * fposmod(k - 0.1, 1.0))), 0.0) - grab["left"]
				fast_l = 26.0
		"reload":
			if f < 0.74 or not rack:
				if f > 0.05 and f < 0.78:
					to_l = feed - grab["left"]
					fast_l = 26.0
			elif f < 0.98:
				to_l = knob - grab["left"]
				fast_l = 26.0
				on_knob = true
		"load", "lane":
			to_l = feed + Vector3(-0.02, -0.012 - 0.05 * absf(cos(PI * f)), 0.0) - grab["left"]
		"clear":
			to_l = knob - grab["left"]
			fast_l = 26.0
			on_knob = true
		"clean":
			to_l = Vector3(sin(f * TAU * 2.5) * 0.09 - 0.05, 0.045, -0.02)
	if what == "" and cycling and _knob != null and _lever == null and _pump.size == Vector3.ZERO:
		to_r = knob - grab["right"] + Vector3(0.0, -0.01, 0.012)
	_fist.visible = on_knob
	_open.visible = not on_knob
	_off["left"] = _off["left"].lerp(to_l, 1.0 - exp(-delta * fast_l))
	_off["right"] = _off["right"].lerp(to_r, 1.0 - exp(-delta * 24.0))
	var inv := gun.global_transform.affine_inverse()
	left_.transform = Transform3D(Basis.IDENTITY, _off["left"])
	if _hold_on != null and is_instance_valid(_hold_on):           # a pump takes the hand along
		left_.transform = left_.transform * (inv * _hold_on.global_transform * _hold_rest.affine_inverse())
	right.transform = Transform3D(Basis.IDENTITY, _off["right"])
	if _lever != null and is_instance_valid(_lever):
		right.transform = inv * _lever.global_transform * _lever_rest.affine_inverse()
