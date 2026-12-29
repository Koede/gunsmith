class_name RangeTricks
extends Node3D
## Things single parts do at the range beyond their numbers: laser dots, tracers, a vent for a hot gun, a case catcher, confetti.
## The records name most of them in their `cycle`, `malf` and `handling` fields; a few go by id, because the record only has
## words for them. FiringRange asks this node at fixed moments and stays free of part names.

const COLORS := {"lsr_green_beam": Color(0.2, 1.0, 0.3), "lsr_rainbow_laser": Color.WHITE}
const INFRARED := ["lsr_ir_pointer"]
## Parts whose special effect the catalog puts off, but that work here all the same (see `Words.later`).
const WORKS := ["lsr_ir_pointer", "lsr_red_dot_beam", "lsr_green_beam", "lsr_grip_laser", "lsr_pulse_beam", "acc_combo_tracker", "trg_charge_release", "trg_charge_burst",
	"trg_heat_gate_burst"]

var range_node: FiringRange
var lasers: Array = []                 # [{"id", "dot": MeshInstance3D, "mat", "ir", "fan"}]
var tracers := 0                       # 1: every third round, 2: the last three
var catcher := 0                       # rounds since the catcher last gave one back
var has := {}                          # part id -> true
var charge := {}                       # {"hold_s", "rounds" or 1} for a trigger that fires on release
var vented := false
var _streaks: Array = []
var _paper: CPUParticles3D

func read(build: Build) -> void:
	for n in GunCycle.parts_for(build, []):
		var rec := PartDB.get_part(n["id"])
		has[n["id"]] = true
		var cyc: Dictionary = rec.get("cycle", {})
		if cyc.has("charge_shot"):
			charge = {"hold_s": float(cyc["charge_shot"]["hold_s"]), "rounds": 1, "mode": "semi"}
		elif cyc.has("charge_burst"):
			charge = {"hold_s": float(cyc["charge_burst"]["hold_s"]), "rounds": int(cyc["charge_burst"]["rounds"]), "mode": "burst"}
		if "aim_laser" in rec.get("tags", []):
			_laser(n)


# ---------------------------------------------------------------- lasers

func _laser(n: Dictionary) -> void:
	var id: String = n["id"]
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.disable_fog = true
	var fan := id == "lsr_spread_fan_laser"
	m.albedo_texture = _ring() if fan else _glow()
	m.albedo_color = COLORS.get(id, Color(1.0, 0.12, 0.08))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	lasers.append({"id": id, "dot": mi, "mat": m, "fan": fan, "ir": id in INFRARED or Build.setting_of(n).get("id", "") == "ir"})

static func _glow() -> ImageTexture:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var r := Vector2(x - 15.5, y - 15.5).length() / 16.0
			img.set_pixel(x, y, Color(1, 1, 1, clampf(1.2 - r * 2.6, 0.0, 1.0) + 0.35 * pow(clampf(1.0 - r, 0.0, 1.0), 2.0)))
	img.generate_mipmaps()                 # seen small from far off: without them it is not drawn at all
	return ImageTexture.create_from_image(img)

static func _ring() -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var r := Vector2(x - 31.5, y - 31.5).length() / 32.0
			img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - absf(r - 0.9) * 14.0, 0.0, 1.0)))
	img.generate_mipmaps()                 # seen small from far off: without them it is not drawn at all
	return ImageTexture.create_from_image(img)

## Where a straight line from the eye ends: on the target, or on the walls, the floor or the back of the lane.
func ends_at(from: Vector3, dir: Vector3) -> Vector3:
	var g := range_node
	if g.junk != null:
		var q := PhysicsRayQueryParameters3D.create(from, from + dir * (g.distance + 3.0))
		var got := get_world_3d().direct_space_state.intersect_ray(q)
		if not got.is_empty():
			return got["position"]
	elif dir.z < -0.01:
		var on := from + dir * ((g.distance + from.z) / -dir.z)
		for t in g._targets:
			var off := Vector2(on.x - t["x"], on.y - t["y"])
			if t["down"] <= 0.0 and (absf(off.x) < 0.3 and absf(off.y) < 0.4 if g.target_kind == "Paper" else off.length() < t["r"]):
				return on
	var far := 108.0
	if absf(dir.x) > 1e-5:
		far = minf(far, (FiringRange.LANE_HALF - signf(dir.x) * from.x) / absf(dir.x))
	if dir.y < -1e-5:
		far = minf(far, from.y / -dir.y)
	elif dir.y > 1e-5:
		far = minf(far, (3.2 - from.y) / dir.y)
	return from + dir * far

func _process(_delta: float) -> void:
	var g := range_node
	if lasers.is_empty() or g.cam == null:
		return
	var a := g.aim()
	var dir := Vector3(tan(deg_to_rad(a.x)), tan(deg_to_rad(a.y)), -1.0).normalized()
	var from := g.eye()
	var on := ends_at(from, dir)
	var away := from.distance_to(on)
	for l in lasers:
		var show: bool = g.action.is_empty() and (not l["ir"] or g.night_vision())
		if l["id"] == "lsr_pulse_beam":
			show = show and fmod(g._clock, 0.8) < 0.5
		l["dot"].visible = show
		if not show:
			continue
		l["dot"].position = on - dir * minf(0.02 + away * 0.002, 0.2)
		var wide := 0.03 + away * 0.0075 / g.zoom_now()
		if l["fan"]:
			wide = maxf(wide, away * float(g.chosen()[0].stats.get("spread", 5.0)) * (0.001 if g.ads > 0.8 else 0.002) * 2.0 / 0.9) if not g.units.is_empty() else wide
		l["dot"].scale = Vector3.ONE * wide
		if l["id"] == "lsr_rainbow_laser":
			l["mat"].albedo_color = Color.from_hsv(fmod(g._clock * 0.25, 1.0), 0.85, 1.0)

# ---------------------------------------------------------------- shots

## Called for every shot that leaves a barrel. `muzzle` is in the world.
func shot(u: GunCycle, load: String, muzzle: Vector3, at: Vector2) -> void:
	var g := range_node
	if load == "load_tracer" and int(u.state["shots"]) % 3 == 0 or has.has("acc_mag_tracer_counter") and u.rounds() < 3:
		var dir := Vector3(tan(deg_to_rad(at.x)), tan(deg_to_rad(at.y)), -1.0).normalized()
		_streak(muzzle, ends_at(g.eye(), dir))
	if has.has("ejp_case_catcher"):
		catcher += 1
		if catcher >= 10 and int(u.state["mag"]) < u.full_mag():
			catcher = 0
			u.state["mag"] = int(u.state["mag"]) + 1
			g.sfx.play("mag", -14.0, 1.4)
			g.say("The case catcher gives a round back.")
	if has.has("mag_spg_chime") and u.capacity >= 4 and u.rounds() == ceili(u.capacity * 0.25):
		g.sfx.play("ring", -14.0, 2.2)
	if has.has("acc_cooler_pack") and not vented and float(u.state["heat"]) >= GunCycle.CRITICAL:
		vented = true
		u.state["heat"] = 30.0
		g.sfx.play("cough", -8.0, 0.5)
		g.say("The cooler pack vents the heat, once a visit.")

## Seconds that the action stays shut after this shot, or 0.
func lockout(u: GunCycle, string_s: float) -> float:
	for id in has:
		var c: Dictionary = PartDB.get_part(id).get("cycle", {})
		if c.has("lockout_after_s") and string_s >= float(c["lockout_after_s"]):
			range_node.say("The gas cuts off for a moment.")
			return float(c["lockout_s"])
		if c.has("lockout_at_heat") and float(u.state["heat"]) >= float(c["lockout_at_heat"]) - 0.5:
			range_node.say("Too hot: the bolt locks for a moment.")
			return float(c["lockout_s"])
	return 0.0

func _streak(from: Vector3, to: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.012, 0.012, from.distance_to(to))
	mi.mesh = b
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(1.0, 0.55, 0.2, 0.9)
	mi.material_override = m
	add_child(mi)
	mi.look_at_from_position((from + to) * 0.5, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	_streaks.append(mi)
	var tw := create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.28)
	tw.tween_callback(func(): _streaks.erase(mi); mi.queue_free())

# ---------------------------------------------------------------- a good result

func cheer() -> void:
	if not has.has("acc_confetti_launcher"):
		return
	if _paper == null:
		_paper = CPUParticles3D.new()
		_paper.one_shot = true
		_paper.emitting = false
		_paper.amount = 90
		_paper.lifetime = 2.4
		_paper.explosiveness = 0.95
		var q := QuadMesh.new()
		q.size = Vector2(0.022, 0.014)
		var m := StandardMaterial3D.new()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.vertex_color_use_as_albedo = true
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		q.material = m
		_paper.mesh = q
		_paper.direction = Vector3(0, 1, -0.7)
		_paper.spread = 32.0
		_paper.initial_velocity_min = 2.2
		_paper.initial_velocity_max = 4.2
		_paper.gravity = Vector3(0, -3.0, 0)
		_paper.damping_min = 0.6
		_paper.damping_max = 1.4
		_paper.angular_velocity_min = -400.0
		_paper.angular_velocity_max = 400.0
		_paper.particle_flag_rotate_y = true
		var g := Gradient.new()
		g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		g.offsets = PackedFloat32Array([0.0, 0.2, 0.4, 0.6, 0.8])
		g.colors = PackedColorArray([Color(1.0, 0.35, 0.3), Color(1.0, 0.8, 0.25), Color(0.35, 0.85, 0.5), Color(0.3, 0.7, 1.0), Color(0.85, 0.5, 1.0)])
		_paper.color_initial_ramp = g
		add_child(_paper)
	_paper.position = range_node.eye() + Vector3(0.12, -0.35, -0.75)
	_paper.restart()
	_paper.emitting = true
	range_node.sfx.play("cough", -6.0, 1.6)
