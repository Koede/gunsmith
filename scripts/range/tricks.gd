class_name RangeTricks
extends Node3D
## Things single parts do at the range beyond their numbers: tracers, a vent for a hot gun, a case catcher, confetti.
## The records name most of them in their `cycle`, `malf` and `handling` fields; a few go by id, because the record only has
## words for them. FiringRange asks this node at fixed moments and stays free of part names.

## Parts whose special effect the catalog puts off, but that work here all the same (see `Words.later`).
const WORKS := ["lsr_ir_pointer", "lsr_red_dot_beam", "lsr_green_beam", "lsr_grip_laser", "acc_combo_tracker", "trg_charge_release", "trg_charge_burst",
	"trg_heat_gate_burst", "opt_grand_stack", "opt_needle_scope", "pin_cock_and_fire_hammer", "opt_rusted_barn_dot", "opt_match_stretch_variable",
	"lsr_clip_guard_laser", "lsr_rainbow_laser", "lgt_strobe_light", "lgt_red_filter_light", "lgt_beacon_light", "lgt_solar_lamp", "opt_ir_lamp_nv", "opt_dot_assist_nv", "opt_heat_gauge_optic", "trg_rangefinder_wall",
	"acc_ping_scanner", "acc_foam_rocket_tube", "acc_glitter_grenade_pod", "acc_gel_blob_launcher",
	"spr_silent_return_spring", "buf_silent_buffer", "mz_team_pennant", "mz_ceremonial_sabre_lug"]
## Half of what the card says works.
const PARTLY := ["opt_glowvial_flip_pair", "opt_glowvial_dot_post", "opt_glowvial_night_notch", "fgp_pivot_ball", "rel_auto_drop_release", "rcv_pocket_twin"]

var range_node: FiringRange
var tracers := 0                       # 1: every third round, 2: the last three
var catcher := 0                       # rounds since the catcher last gave one back
var has := {}                          # part id -> true
var charge := {}                       # {"hold_s", "rounds" or 1} for a trigger that fires on release
var vented := false
var spin := 0.0                        # 0..1, how far a rotary has come up to speed
var spare := true                      # the second cylinder is loaded
var roll := 1.0                        # what the Gambler bore makes of the damage until the next reload
var reserve := 0                       # rounds in the stock that wander into the tube
var _thrift := 0
var _wander := 0.0
var breath := 0.0                      # share of the sway that a held breath takes away
var blocked := ""                      # why this gun must not fire at all as it is built
var pinged := -1.0                     # until when the target counts as pinged
var _ping_from := -1.0
var _warned := false
var unlock := 0.0                      # 1 when the owner lock has opened
var _reading := false
var safe := false                      # a dead-man safety has gone on by itself
var _safe_s := 0.0                     # after how many seconds it does that, or 0
var _loose_s := 0.0                    # how long nobody has had a hand on the gun
var _snap := 1.0                       # how much faster the gun swings on to the next target
var _bank: MeshInstance3D              # rings the place where a shot off the wall comes down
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
		_safe_s = maxf(_safe_s, float(rec.get("handling", {}).get("auto_safe_s", 0.0)))
		_snap /= 1.0 + float(rec.get("handling", {}).get("target_switch_pct", 0.0)) * 0.01
		breath = maxf(breath, float(rec.get("handling", {}).get("hold_breath_pct", 0.0)) * 0.01)
		if Build.setting_of(n).get("id", "") == "folded" and (cyc.get("fire_blocked_when_folded", false) or n["id"] == "rcv_karst_folding"):
			blocked = "It does not fire while it is folded.\nUnfold it on the bench."
	if has.has("rcv_coilrail_prototype"):
		charge = {"hold_s": 1.5, "rounds": 1, "mode": "semi", "tiers": 3}
	reserve = 8 if has.has("mag_buttstock_reservoir") else 0

## Why the trigger does nothing right now, or "".
func stopped() -> String:
	if blocked != "":
		return blocked
	if safe:                                                        # this pull only takes it off
		grip(true)
		return "Safety off.\nPull again."
	grip()
	if has.has("acc_owner_lock") and unlock < 1.0:                  # the first touch of the trigger reads the hand
		_reading = true
		return "Locked to you.\nReading your hand..."
	if range_node.rest < 1.0 and (has.has("rcv_tripod_heavy") or has.has("bpd_tripod_mount")):
		return "It fires only when it is rested.\nPress Rest first."
	return ""

## Somebody has a hand on the gun. `off`: and takes the safety off.
func grip(off := false) -> void:
	_loose_s = 0.0
	if off:
		safe = false

## How far a swing of the gun carries. Right after a hit, a grip made for it takes the gun on to the next target sooner.
func snap(by: Vector2) -> float:
	var g := range_node
	var up: bool = g.target_kind == "Pop-ups" and g._pop >= 0 and g._pop_t < 1.2
	if _snap <= 1.0 or by == Vector2.ZERO or not (up or g.target_kind in ["Plates", "Table"] and g._clock - g._last_hit < 1.2):
		return 1.0
	var spots: Array = g.junk.props.filter(func(p): return not p["done"] and is_instance_valid(p["body"])).map(func(p): return p["body"].global_position) if g.junk != null \
		else g._targets.filter(func(t): return t["down"] <= 0.0).map(func(t): return Vector3(t["x"], t["y"], -g.distance))
	for s in spots:
		var way: Vector3 = s - g.eye()
		var to := Vector2(rad_to_deg(atan2(way.x, -way.z)), rad_to_deg(atan2(way.y, -way.z))) - g.aim()
		if to.length() > by.length() * _snap and to.normalized().dot(by.normalized()) > 0.8:
			return _snap
	return 1.0

## What drills must not carry in or out.
func keep() -> Dictionary:
	return {"vented": vented, "catcher": catcher, "spare": spare, "roll": roll, "reserve": reserve, "_thrift": _thrift}

func fresh() -> void:
	for k in keep():
		set(k, {"vented": false, "catcher": 0, "spare": true, "roll": 1.0, "reserve": 8 if has.has("mag_buttstock_reservoir") else 0, "_thrift": 0}[k])

func give_back(d: Dictionary) -> void:
	for k in d:
		set(k, d[k])

## A rotary comes up to speed, a spool climbs in steps: how much of its rate the gun has for this shot.
func rate(in_string: int) -> float:
	if has.has("rcv_whirlwind_rotary"):
		return lerpf(0.3, 1.0, spin)
	if has.has("rcv_spool_sidearm"):
		return 1.0 + 0.08 * mini(3, in_string / 4)
	return 1.0

func damage(charged: float) -> float:
	var d := roll
	if charge.has("tiers"):
		d *= 1.0 + 0.2 * floorf(charged * float(charge["tiers"]) + 0.001)
	return d

## Something has marked the target: a beacon that shines on it, or paint.
func marked() -> bool:
	return has.has("lgt_beacon_light") and range_node.glow != null and range_node.glow.lit() or range_node.toys != null and range_node.toys.painted()

## How fast a target moves against the usual.
func pace() -> float:
	var g := range_node
	if g.drill != null or g.toys == null:
		return 1.0
	if g.toys.pace() < 1.0:
		return g.toys.pace()
	if has.has("lgt_strobe_light") and g.glow.lit() and not g._targets.is_empty():
		var a := g.aim()
		var t: Dictionary = g._targets[clampi(g._pop, 0, g._targets.size() - 1) if g.target_kind == "Pop-ups" else 0]
		if absf(g.eye().x + tan(deg_to_rad(a.x)) * g.distance - t["x"]) < maxf(0.6, g.distance * 0.12):
			return 0.55
	return 1.0

## A reload is over.
func reloaded() -> void:
	reserve = 8 if has.has("mag_buttstock_reservoir") else 0
	if has.has("brl_gambler_experimental_bore"):
		roll = 1.16 if randf() < 0.5 else 0.92
		range_node.say("The bore rolls %s damage." % ("more" if roll > 1.0 else "less"))

func every_frame(delta: float) -> void:
	var g := range_node
	if _reading and unlock < 1.0:
		unlock += delta
		if unlock >= 1.0:
			g.sfx.play("ring", -14.0, 1.6)
			g.say("Unlocked. It is yours.")
	if _safe_s > 0.0 and not safe:
		_loose_s = 0.0 if g.fire_held or g.ads_on or not g.action.is_empty() else _loose_s + delta
		if _loose_s >= _safe_s:
			safe = true
			g.sfx.play("click", -8.0, 0.7)
			g.say("The safety goes on by itself.")
	if has.has("rcv_ricochet_gun"):
		_show_bank()
	spin = clampf(spin + (delta / 1.5 if g.fire_held and g.action.is_empty() else -delta / 2.0), 0.0, 1.0)
	if g.units.is_empty():
		return
	var u: GunCycle = g.units[0]
	if has.has("lsr_range_ping_laser") and g._ads_since >= 0.0 and g.glow.mode != "Off" and g._clock - maxf(g._ads_since, pinged) >= 1.0:       # hold the aim for a second
		pinged = g._clock + 5.0
		g.sfx.play("ring", -20.0, 2.6)
		if _ping_from != g._ads_since:             # said once for each time it is raised
			_ping_from = g._ads_since
			g.say("Pinged: %d m" % g.distance)
	if has.has("opt_heat_gauge_optic"):
		var hot: bool = g.units.any(func(x): return float(x.state["heat"]) >= 60.0)
		if hot and not _warned:
			g.sfx.play("ring", -16.0, 1.9)
			g.say("Getting hot.")
		_warned = hot
	if has.has("rcv_solstice_arc") and g.modes.size() > 1:
		if g.mode == "semi" and float(u.state["heat"]) >= 60.0:
			g.mode = "auto"
			g.say("Hot enough: full auto.")
		elif g.mode == "auto" and float(u.state["heat"]) < 30.0:
			g.mode = "semi"
	if reserve > 0 and u.since > 1.0 and g.action.is_empty() and int(u.state["mag"]) < u.full_mag():
		_wander += delta
		if _wander > 0.7:
			_wander = 0.0
			reserve -= 1
			u.state["mag"] = int(u.state["mag"]) + 1
			g.sfx.play("mag", -20.0, 1.5)


# ---------------------------------------------------------------- where things end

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
			if t["down"] <= 0.0 and (absf(off.x) < 0.3 * g.big() and absf(off.y) < 0.4 * g.big() if g.target_kind == "Paper" else off.length() < t["r"]):
				return on
	var far := 108.0
	if absf(dir.x) > 1e-5:
		far = minf(far, (FiringRange.LANE_HALF - signf(dir.x) * from.x) / absf(dir.x))
	if dir.y < -1e-5:
		far = minf(far, from.y / -dir.y)
	elif dir.y > 1e-5:
		far = minf(far, (3.2 - from.y) / dir.y)
	return from + dir * far

# ---------------------------------------------------------------- off the wall

## A shot that would run into a wall, the floor or the ceiling before it is as far as the target, from a gun whose shots
## bounce: {"at": where it meets the wall, "to": where it then crosses the target's plane, "stops": it meets another wall first}. `p` is on that plane.
func bank(from: Vector3, p: Vector2) -> Dictionary:
	if not has.has("rcv_ricochet_gun"):
		return {}
	var h := FiringRange.LANE_HALF
	var near := 1.0
	var to := p
	for w in [[0, h], [0, -h], [1, 0.0], [1, 3.2]]:
		var a: float = from[w[0]]
		var b: float = p[w[0]]
		var out: bool = b > w[1] if w[1] > a else b < w[1]
		if out and (w[1] - a) / (b - a) < near:
			near = (w[1] - a) / (b - a)
			to = p
			to[w[0]] = 2.0 * w[1] - b
	if near >= 1.0:
		return {}
	return {"at": from.lerp(Vector3(p.x, p.y, -range_node.distance), near), "to": to, "stops": absf(to.x) > h or to.y < 0.0 or to.y > 3.2}

func bounced(from: Vector3, b: Dictionary) -> void:
	var g := range_node
	_streak(from.lerp(b["at"], minf(0.5, 1.2 / from.distance_to(b["at"]))) - Vector3(0, 0.1, 0), b["at"])
	if not b["stops"]:
		_streak(b["at"], Vector3(b["to"].x, b["to"].y, -g.distance))
	g.sfx.play("ring", clampf(-12.0 - from.distance_to(b["at"]) * 0.1, -20.0, -12.0), 2.3)

## Aimed at a wall, a ring shows where the shot ends up.
func _show_bank() -> void:
	var g := range_node
	if _bank == null:
		_bank = MeshInstance3D.new()
		_bank.mesh = QuadMesh.new()
		_bank.material_override = GunLights._glow_mat(Color(0.4, 1.0, 1.0, 1.0), GunLights.ring())
		_bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_bank)
	var a := g.aim()
	var e := g.eye()
	var b := bank(e, Vector2(tan(deg_to_rad(a.x)) * g.distance, e.y + tan(deg_to_rad(a.y)) * g.distance))
	_bank.visible = not b.is_empty() and not b["stops"]
	if _bank.visible:
		_bank.position = Vector3(b["to"].x, b["to"].y, 0.05 - g.distance)
		_bank.scale = Vector3.ONE * (0.22 + g.distance * 0.022)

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
			_give(u)
			g.sfx.play("mag", -14.0, 1.4)
			g.say("The case catcher gives a round back.")
	if g.mode == "burst" and has.has("trg_thrift_burst"):
		_thrift += 1
		if _thrift >= 10:
			_thrift = 0
			_give(u)
	if has.has("acc_mag_click_counter_plate"):
		g.sfx.play("click", -14.0, 1.8)
	if has.has("mag_spg_chime") and u.capacity >= 4 and u.rounds() == ceili(u.capacity * 0.25):
		g.sfx.play("ring", -14.0, 2.2)
	if has.has("acc_cooler_pack") and not vented and float(u.state["heat"]) >= GunCycle.CRITICAL:
		vented = true
		u.state["heat"] = 30.0
		g.sfx.play("cough", -8.0, 0.5)
		g.say("The cooler pack vents the heat, once a visit.")

## One round back into the gun: into the chamber when that is empty, or it could not be fired.
func _give(u: GunCycle) -> void:
	if int(u.state["chamber"]) == 0 and not u.jammed():
		u.state["chamber"] = 1
	else:
		u.state["mag"] = mini(u.full_mag(), int(u.state["mag"]) + 1)

## Seconds that the action stays shut after this shot, or 0.
func lockout(u: GunCycle, string_s: float, in_string: int) -> float:
	if has.has("rcv_spool_sidearm") and in_string >= 16:
		range_node.say("Spooled out: it cools for a moment.")
		return 1.5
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
