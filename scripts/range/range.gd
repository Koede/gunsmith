class_name FiringRange
extends Node3D
## The firing range: one lane, three kinds of target, and the gun from the bench held in the player's hands (handoff
## feature 14, first milestone). The workbench opens it with `enter(bench)`; it borrows the bench's gun model and gives it
## back on leaving. What the gun does is decided by GunCycle; this file aims, shows, scores and makes the noise.
## The lane runs along -Z. The gun model points along +X, so it is turned a quarter to the left in the hands.

signal left

const DISTANCES := [10, 25, 50, 100]
const TARGETS := ["Paper", "Plates", "Runner", "Pop-ups", "Table"]
const POPS := 10                         # plates that come up in one round of pop-ups
const RINGS_CM := [2.5, 5.0, 7.5, 10.0, 12.5, 15.0, 17.5, 20.0, 22.5, 25.0]      # outer edge of the 10, 9, 8... ring
const STRING_SHOTS := 10
const EYE := Vector3(0, 1.6, 0)
const TARGET_Y := 1.45
const LANE_HALF := 2.4
const REST_EYE := 1.30                  # with the elbows on the counter
const LIGHTS := ["Day", "Dusk", "Night"]
const LEVEL := {"Day": ["day"], "Dusk": ["dusk", "dim"], "Night": ["night", "dim"]}
const LIT := {"Day": 1.0, "Dusk": 0.30, "Night": 0.035}
const STRING_GAP := 2.0                 # seconds without a shot that end a string (D-231)
const PAPER := "res://content/base/range/paper.res"
const SEE_THROUGH := ["glass", "lens_coat", "screen", "hole"]
## What the bench moves to show that it can, and no shot does: sights that fold, safeties, stocks that fold or slide.
const NO_SHOT_MOVES := ["optic", "selector", "grip", "bolt_release", "fold", "lid", "rods", "comb", "ladder", "mode_toggle", "mute_dial", "dial", "selector_drum", "barrel_lever", "hinge_latch", "mag_paddle"]

var bench: Node
var build: Build
var units: Array = []                  # GunCycle, one for each barrel that can fire
var unit_info: Array = []              # {feed, feed_rest, muzzle} for each of them
var gun_stats: Dictionary = {}
var modes: Array = ["semi"]
var mode := "semi"
var distance := 25
var target_kind := "Paper"
var last_cards := {}                   # "Paper 25" -> the card before
var card: Dictionary = {}
var card_age := 99.0
var message := ""
var message_age := 99.0

var cam: Camera3D
var sfx: Sfx
var hud: RangeHud
var rig: Node3D                        # what the gun hangs on, in front of the camera
var gun: Node3D
var hands: RangeHands

# aiming
var look := Vector2.ZERO               # degrees, right and up
var climb := Vector2.ZERO              # recoil that is still settling
var climb_v := Vector2.ZERO
var kick := 0.0                        # 0..1, how far the gun is pushed back
var ads := 0.0
var ads_on := false
var sight := {}                        # {"eye": Vector3 on the model, "zoom": n, "dot": bool}
var fire_held := false
var _burst_left := 0
var _cool := 0.0                       # until the gun can fire again
var _wants_release := false
var _tapped := 0.0                     # a tap shorter than a frame still fires
var _save_in := 0.0
var _clock := 0.0

# what the hands are doing: {"name", "t", "time", "done": Callable}
var action := {}
var _cycle_t := -1.0                   # the action moving after a shot, 0..1
var _cycle_time := 0.1
var _still := {}                       # moving parts of the model that keep still here
var _racked := 2                       # sounds of a hand-worked action that have been heard: open, shut
var _lift := 0.0                       # 0..1, how far the gun is held up where the hands work
var _heft := 1.0                       # 0.75 for the smallest round to 1.75 for the biggest: how much of everything a shot is
var _hit_t := -9.0                     # when a bullet last hit something
var _smoke: Array = []

# string
var shots: Array = []                  # {"at": Vector2 cm from the middle, "hit": bool, "score": n, "t": s, "shot": n}
var string_shot := 0
var string_jams := 0

var _pending: Array = []               # bullets in the air: {"t", "dir": Vector2 metres at the target, ...}
var _targets: Array = []               # {"node", "r", "x", "y", "down", "swing"}
var _holder: Node3D
var junk: RangeJunk                    # the table of things to break, when that is the target
var _junk_again := 0.0
var _junk_clear := 0.0
var links: Array = ["All"]             # which barrels a pull fires: all, in turn, or one of them
var link := "All"
var _turn := 0
var _holes: Node3D
var _cases: Array = []
var _flash: MeshInstance3D
var _flash_light: OmniLight3D
var _puffs: Array = []
var _flash_left := 0.0
var glow: GunLights                    # the lasers and lamps on the gun
var toys: RangeGadgets                  # what the Gadget button uses
var readouts: GunReadouts              # counters, windows and gauges on the gun
var _swing := Basis.IDENTITY            # how far the gun is turned away from where the sights point, while the hands are busy
var _flash_frames := 0
var _shadows: Array = []
var _stuck: Node3D
var _stop_loading := false              # a shot ends the filling of a tube
var _runner_t := 0.0
var pops := 0                          # pop-ups: how many have come and gone, how many were hit, and how fast
var pops_hit := 0
var _pops_time := 0.0
var _pop := -1                         # the plate that is up
var _pop_t := 0.0                      # how long it has been up, or until the next one
var _mouse_on := ""                    # what the mouse went down on
var _squeezed_at := 0.0                # when the light button went down
var _touches := {}                     # finger -> zone id or "look"
var drill: RangeDrill                  # the challenge that is on, or null
var tricks: RangeTricks
var _charging := -1.0                  # since when a charge trigger is held, or -1
var _charged := false
var _charge := 0.0                     # how far it was when it was let go
var _eject := "right"
var _held_cases := -1                  # cases kept until the reload, or -1 when they fly
var picking := false                   # the list of challenges is open
var ammo: Array = []                   # rows of the open list of rounds, or empty: {"cal", "load", "name", "says", "on"}
var ammo_page := 0
var fun := {}                          # switches for fun that are on (feature 14 rule 31); gone when you leave
var fun_open := false
var _tap := {}                         # a finger that went down on the ammo box and has not moved yet
const FUN := [["giant", "Giant targets", "Paper and steel at twice the size"], ["slow", "Slow motion", "Everything at two fifths of its speed"],
	["low_gravity", "Low gravity", "Cases, cans and splinters float"], ["touchy", "Everything explodes", "Whatever breaks on the table goes off"]]
var _before := {}                      # target, distance, lights and gun as they were before it

# how things stand, for parts whose numbers count only in some situations
var lights := "Day"
var resting := false
var rest := 0.0                        # 0 standing, 1 down on the counter
var active: Array = []                 # what counts for the next shot: [{"id": part, "m": modifier}]
var _conds: Array = []
var _always := {}
var _users: Array = []                 # parts that change with use
var _ahead := 0
var _ahead_in := 0.0
var _mixed := false                    # there is more than one kind of round in the gun
var _loads := ""                       # what feeds every barrel now, as one word
var _by_load := {}                     # that word -> the conditions that count with it
var wheel := []                        # the chambers being filled one by one in the list of rounds, and how far that is
var wheel_at := 0
var _moments := {}                     # which conditions hold, as a string of 0 and 1 -> Stats.compute
var _in_string := 0                    # shots in the current string of fire (not the ten on the card)
var _string_from := 0.0
var _last_shot := -99.0
var _fresh_mag := false
var _streak := 0
var _bursts := 0
var _last_hit := -99.0
var _ads_since := -1.0
var _down_since := 0.0
var _has := {}                         # what is on the gun: "bipod", "stock"
var _burst := 3
var _ads_mult := 1.0
var _aspect := 1.0
var _fanning := false                  # holding the trigger keeps the hammer going
var _lit: Array = []                   # [light, energy by day]
var _glow: Array = []                  # [callable that takes 0..1]

# ---------------------------------------------------------------- coming and going

func enter(from: Node) -> void:
	bench = from
	build = bench.build
	name = "Range"
	_build_lane()
	cam = Camera3D.new()
	cam.near = 0.02
	cam.far = 160.0
	cam.position = EYE
	cam.environment = _environment()
	add_child(cam)
	rig = Node3D.new()
	cam.add_child(rig)
	gun = bench.model_root
	gun.get_parent().remove_child(gun)
	rig.add_child(gun)
	gun.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO)
	hands = RangeHands.new()
	rig.add_child(hands)
	hands.transform = gun.transform
	hands.build(bench, gun)
	_flash = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.24, 0.24)
	_flash.mesh = q
	_flash.material_override = _flash_material()
	_flash.visible = false
	gun.add_child(_flash)
	_flash_light = OmniLight3D.new()
	_flash_light.light_color = Color(1.0, 0.78, 0.45)
	_flash_light.omni_range = 6.0
	_flash_light.light_energy = 0.0
	cam.add_child(_flash_light)
	sfx = Sfx.new()
	add_child(sfx)
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	hud = RangeHud.new()
	hud.range_node = self
	layer.add_child(hud)
	sfx.warm()
	_load_gun()
	var kept: Dictionary = bench.range_kept
	if hud.touch_screen():
		distance = 10                           # on a phone the paper at 25 m is a dot
	distance = kept.get("distance", distance)
	last_cards = kept.get("cards", last_cards)
	if kept.get("mode", "") in modes:
		mode = kept["mode"]
	set_target(kept.get("target", target_kind))
	cam.current = true
	for l in bench.find_children("*", "Light3D", true, false):
		if not l is DirectionalLight3D:
			continue
		_shadows.append([l, l.shadow_enabled])
		l.shadow_enabled = false                # made for a gun on a mat, not one at arm's length
		_lit.append([l, l.light_energy])
	toys = RangeGadgets.new()
	toys.range_node = self
	add_child(toys)
	toys.gather(bench._part_nodes)
	readouts = GunReadouts.new()
	readouts.gather(bench._part_nodes, bench._animated)
	glow = GunLights.new()
	add_child(glow)
	var nose := Vector3.ZERO
	for i in unit_info:
		nose = nose.max(i["muzzle"])
	glow.gather(bench._part_nodes, gun, nose)
	var set_so: Array = kept.get("glow", [])                    # the switch as it was left, if this is still the same gun set the same way
	glow.set_mode(set_so[1] if set_so.size() == 2 and set_so[0] == _glow_key() else bench.glow_mode())
	set_lights(kept.get("lights", "Day"))
	if not hud.touch_screen() and DisplayServer.get_name() != "headless" and not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	sfx.play("rack", -8.0)
	if units.is_empty():
		say("This gun cannot fire.\nThe bench says what is missing.")

func leave() -> void:
	if not is_processing():
		return
	for g in _red_hot:
		g[1].material_overlay = null
	glow.put_out()
	stop_drill()
	_set_fun({})
	set_process(false)
	set_process_input(false)
	gun.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for i in unit_info.size():
		_rest_feed(i)
	_open_sight(false)
	rig.remove_child(gun)
	gun.transform = Transform3D.IDENTITY
	_flash.queue_free()
	if _stuck != null:
		_stuck.queue_free()
	for l in _shadows:
		l[0].shadow_enabled = l[1]
	for l in _lit:
		l[0].light_energy = l[1]
	bench.range_kept = {"lights": lights, "target": target_kind, "distance": distance, "mode": mode if modes.size() > 1 else bench.range_kept.get("mode", ""), "cards": last_cards, "glow": [_glow_key(), glow.mode]}
	left.emit()

func _glow_key() -> String:
	return "%s %s %s" % [build.root["id"], bench.glow_mode(), ",".join(glow.modes)]

func _load_gun() -> void:
	units.clear()
	unit_info.clear()
	_by_load.clear()
	_moments.clear()
	_mixed = false
	_loads = ""
	for u in build.fire_units():                # the chamber that is up says what is fired first
		_mixed = _mixed or AmmoLanes.mixed(build, u["node"]) or not AmmoLanes.holder(build, u["node"]).is_empty()
		if not AmmoLanes.holder(build, u["node"]).is_empty():
			AmmoLanes.holder(build, u["node"])["load"] = AmmoLanes.other_load(build, u["node"])
		if AmmoLanes.mixed(build, u["node"]):
			var size := maxi(1, int(Stats.compute(build)["build"].get("magazine_size", 1)))
			AmmoLanes.set_chambers(build, u["node"], AmmoLanes.chambers(build, u["node"], size))
	var full := Stats.compute(build)
	gun_stats = full["build"]
	_conds = Moment.on_gun(build, Validator.not_counted(build))
	_always = Moment.always(build)
	_read_parts()
	for k in full["units"].size():
		var u: Dictionary = full["units"][k]
		if u["stats"].has("_dormant") or int(u["stats"].get("magazine_size", 0)) <= 0:
			continue
		units.append(GunCycle.for_unit(build, u))
		var path: Array = u["path"]
		var feed: Node3D = bench._part_nodes.get("|".join(path + ["feed"]))
		unit_info.append({"at": k, "cal": u["caliber"], "load": u["load"], "feed": feed, "feed_rest": feed.transform if feed != null else Transform3D.IDENTITY, "muzzle": _muzzle_of(path), "port": _port()})
	links = ["All"]
	if units.size() > 1:
		links.append("In turn")
		for i in units.size():
			links.append("Barrel %d" % (i + 1))
	link = "In turn" if build.root["id"] == "rcv_linked_pair" and units.size() > 1 else "All"
	modes = GunCycle.modes_of(build)
	if build.all_nodes().any(func(n): return n["id"] == "ext_match_cassette") and "semi" in modes:
		modes = ["semi"]
	mode = modes[-1] if modes.size() == 1 else modes[0]
	sight = _find_sight()
	_heat_up()
	_still.clear()
	for g in bench._animated:
		var of: Node = g
		while of != null and not of.has_meta("part_id"):
			of = of.get_parent()
		var cat: String = PartDB.get_part(of.get_meta("part_id", "")).get("category", "") if of != null else ""
		if cat in NO_SHOT_MOVES or String(g.name) in NO_SHOT_MOVES or cat == "stock" and g.name == &"slide":
			_still[g] = true
	tricks = RangeTricks.new()
	tricks.range_node = self
	add_child(tricks)
	tricks.read(build)

## The front end of a barrel and all that is screwed on it, on the gun model.
func _muzzle_of(path: Array) -> Vector3:
	var key := "|".join(path + ["barrel"])
	var box := AABB()
	for k in bench._part_nodes:
		if k == key or String(k).begins_with(key + "|"):
			for mi in bench._meshes_of(bench._part_nodes[k]):
				var b := _on_gun(mi)
				box = b if box.size == Vector3.ZERO else box.merge(b)
	var brl: Node3D = bench._part_nodes.get(key)
	if brl == null:
		return Vector3(0.4, 0.03, 0)
	var axis: Vector3 = gun.global_transform.affine_inverse() * brl.global_position
	return Vector3(box.end.x + 0.01, axis.y, axis.z)

func _port() -> Vector3:
	var n: Node3D = bench._part_nodes.get("ejection_port")
	if n != null:
		return gun.global_transform.affine_inverse() * n.global_position
	for key in bench._part_nodes:                       # built into the frame: beside the front of the bolt
		if PartDB.get_part(bench._part_nodes[key].get_meta("part_id", "")).get("category", "") == "bolt":
			var box := AABB()
			for mi in bench._meshes_of(bench._part_nodes[key]):
				var b := _on_gun(mi)
				box = b if box.size == Vector3.ZERO else box.merge(b)
			if box.size != Vector3.ZERO:
				return Vector3(box.end.x - box.size.x * 0.28, box.get_center().y, box.end.z + 0.004)
	return Vector3(-0.02, 0.0, 0.02)

func _on_gun(mi: MeshInstance3D) -> AABB:
	return (gun.global_transform.affine_inverse() * mi.global_transform) * mi.mesh.get_aabb()

## Where the eye goes: the middle of the glass of the best optic, or just over the tops of the iron sights.
func _find_sight() -> Dictionary:
	var best := {}
	var irons := AABB()
	var front := {}
	var rear := {}
	var back := 99.0                        # the rearmost thing on the rail: the eye stays behind it
	for key in bench._part_nodes:
		var node: Node3D = bench._part_nodes[key]
		var rec := PartDB.get_part(node.get_meta("part_id", ""))
		if rec.get("category", "") != "optic":
			continue
		var o: Dictionary = rec.get("optic", {})
		var all := AABB()
		var lens := {}                      # what is looked through, by what it is made of
		for mi in bench._meshes_of(node):
			var b := _on_gun(mi)
			all = b if all.size == Vector3.ZERO else all.merge(b)
			var z: String = mi.get_meta("zone", "")
			if z in SEE_THROUGH:
				lens[z] = b
		back = minf(back, all.position.x)
		if o.has("zoom_mult"):             # a magnifier is not looked through by itself
			continue
		var fam: String = rec.get("part_family", "")
		if fam.contains("iron") or fam in ["notch_sight", "post_sight"]:
			if absf(all.get_center().z) < 0.02:
				irons = all if irons.size == Vector3.ZERO else irons.merge(all)
				if front.is_empty() or all.position.x > front["box"].position.x:
					front = {"box": all, "node": node}
				if rear.is_empty() or all.position.x < rear["box"].position.x:
					rear = {"box": all, "node": node}
			continue
		var glass := all
		for z in SEE_THROUGH:
			if lens.has(z):
				glass = lens[z]
				break
		if absf(glass.get_center().z) > 0.012:                            # a canted sight comes second
			continue
		var zoom := maxf(1.0, float(o.get("zoom_max", o.get("zoom", 1.0))))
		if best.is_empty() or zoom > best["zoom"]:
			best = {"eye": Vector3(all.position.x, glass.get_center().y, glass.get_center().z), "zoom": zoom, "dot": true, "name": rec["name"], "node": node, "tint": Color(0.2, 1.0, 0.35, 0.28) if fam == "opt_night_vision_optics" else Color(1.0, 0.45, 0.1, 0.25) if fam == "opt_thermal_optics" else Color.TRANSPARENT}
	var own: Dictionary = PartDB.get_part(build.root["id"]).get("optic", {})
	if not own.is_empty() and bench._part_nodes.has("") and (best.is_empty() or float(own.get("zoom", 1.0)) > best["zoom"]):      # drawn into the receiver
		var body: Node3D = bench._part_nodes[""]
		var pane := AABB(Vector3(-0.115, 0.06, 0), Vector3.ZERO)
		for mi in bench._meshes_of(body):
			if mi.get_meta("zone", "") in SEE_THROUGH:
				pane = _on_gun(mi)
		best = {"eye": Vector3(pane.position.x, pane.get_center().y, pane.get_center().z), "zoom": maxf(1.0, float(own.get("zoom", 1.0))), "dot": true, "name": PartDB.get_part(build.root["id"])["name"], "node": body, "tint": Color.TRANSPARENT, "own": true}
	if best.is_empty() and irons.size != Vector3.ZERO:
		best = {"eye": Vector3(irons.position.x, irons.end.y + 0.0005, 0.0), "zoom": 1.0, "dot": false, "name": "the iron sights"}
		# a ring or a high notch is looked through, at the tip of the front post
		var tip := Vector3(irons.position.x, front["box"].end.y + 0.0005, 0.0)
		if front["node"] != rear["node"] and tip.y < best["eye"].y - 0.001 and not _blocked(rear["node"], tip):
			best["eye"] = tip
		if front["node"] == rear["node"] and front["box"].position.x < 0.1:      # a rear sight alone
			var y := _peep(rear)
			if _in_the_way(Vector3(irons.position.x, y, 0.0), rear["node"]) < 0.0:
				best["eye"].y = y
		for k in 6:                             # nor may anything else on the gun be in the way
			var top := _in_the_way(best["eye"], null)
			if top < 0.0:
				break
			best["eye"].y = top + 0.001
	if not best.is_empty() and not best["dot"] and front["node"] != rear["node"] and best["eye"].y <= maxf(front["box"].end.y, rear["box"].end.y) + 0.002:
		_line_up(best, rear, front)
	if best.is_empty():
		best = {"eye": Vector3(-0.1, 0.075, 0.0), "zoom": 1.0, "dot": false, "name": "the bare top of the gun"}
	best["eye"].x = minf(best["eye"].x, back + 0.03)
	if not best["dot"]:
		best["eye"].x = minf(best["eye"].x, 0.0)         # a lone front sight is not what the eye goes up to
	if best["dot"] and best["zoom"] < 1.9:
		best["shut"] = best["tint"].a > 0.0 or _blocked(best["node"], best["eye"])
		best["gone"] = _in_the_way(best["eye"], best["node"], true) >= 0.0
		if best.has("own") and best["shut"]:             # the glass is part of the receiver, which cannot be hidden alone
			best["gone"] = true
	return best

## The eye goes to the bottom of the rear notch, or the middle of its ring, and the gun tips until the front post is on the aim.
func _line_up(best: Dictionary, rear: Dictionary, front: Dictionary) -> void:
	var tip := Vector3(front["box"].position.x, front["box"].end.y, front["box"].get_center().z)
	var at := Vector3(rear["box"].position.x, _peep(rear), 0.0)
	var d := tip - at
	if absf(atan2(d.y, d.x)) > 0.15:       # a post far taller than its notch would tip the hammer over the target
		return
	if _in_the_way(at, null, true, d.normalized()) >= 0.0:        # the gun itself hides the post: over it, as before
		return
	best["eye"] = at
	best["turn"] = Vector3(-atan2(d.y, d.x), atan2(d.z, d.x), 0.0)

## How high a rear sight is looked through: down the middle, an open notch first, else the hole of a ring.
func _peep(rear: Dictionary) -> float:
	var box: AABB = rear["box"]
	var from := box.end.y
	var open_top := true
	for k in 70:
		var y := box.end.y - 0.0003 - k * 0.0005
		if y < box.position.y:
			break
		if _blocked(rear["node"], Vector3(box.position.x, y, 0.0006)):
			if from - y > 0.0016:
				return minf(box.end.y, y + 0.003) if open_top else (from + y) * 0.5
			open_top = false
			from = y
	return box.end.y

## Many tubes are drawn solid behind their lens. Those are looked through like a scope, with a ring for the tube.
func _blocked(node: Node3D, eye: Vector3) -> bool:
	return bench._meshes_of(node).any(func(mi): return _hits(mi, eye))

func _hits(mi: MeshInstance3D, eye: Vector3, way := Vector3.RIGHT) -> bool:
	var z: String = mi.get_meta("zone", "")
	if z in SEE_THROUGH or z.begins_with("glow_") or z == "emissive_red":
		return false
	var box := _on_gun(mi)
	if box.end.x < eye.x or not box.grow(0.0001).intersects_segment(eye - way * 0.05, eye + way * 2.0):
		return false
	var back: Transform3D = (gun.global_transform.affine_inverse() * mi.global_transform).affine_inverse()
	var from := back * (eye - way * 0.05)
	var dir := (back.basis * way).normalized()
	var f: PackedVector3Array = mi.mesh.get_faces()
	for i in range(0, f.size(), 3):
		if Geometry3D.ray_intersects_triangle(from, dir, f[i], f[i + 1], f[i + 2]) != null:
			return true
	return false

## The top of the lowest thing on the gun, `but` for one part, that stands between the eye and the target; -1 when it is clear.
func _in_the_way(eye: Vector3, but: Node3D, not_irons := false, way := Vector3.RIGHT) -> float:
	var top := -1.0
	for key in bench._part_nodes:
		var node: Node3D = bench._part_nodes[key]
		if node == but:
			continue
		if not_irons and PartDB.get_part(node.get_meta("part_id", "")).get("category", "") == "optic":
			continue
		for mi in bench._meshes_of(node):
			if _hits(mi, eye, way):
				var y := _on_gun(mi).end.y
				top = y if top < 0.0 else minf(top, y)
	return top

## With the eye at a sight without zoom the glass must not be in the way: at the bench it is drawn dark, to look like
## glass from outside.
func _open_sight(open_: bool) -> void:
	var n: Node3D = sight.get("node")
	if n == null or not is_instance_valid(n) or sight.get("opened", false) == open_:
		return
	sight["opened"] = open_
	for mi in bench._meshes_of(n):
		var z: String = mi.get_meta("zone", "")
		if sight.get("shut", false) or z in SEE_THROUGH or z.begins_with("glow_") or z == "emissive_red":
			mi.visible = not open_

# ---------------------------------------------------------------- how things stand

func eye() -> Vector3:
	return Vector3(EYE.x, lerpf(EYE.y, REST_EYE, smoothstep(0.0, 1.0, rest)), EYE.z)

## Down on the counter or up again. The gun stays on the same spot of the target meanwhile.
func _stand(delta: float) -> void:
	if _clock - _last_shot > STRING_GAP:
		_in_string = 0
	if ads > 0.8:
		if _ads_since < 0.0:
			_ads_since = _clock
	else:
		_ads_since = -1.0
	var want := 1.0 if resting and action.get("name", "") != "reload" else 0.0
	if rest == want:
		return
	var spot := eye().y + tan(deg_to_rad(look.y)) * distance
	rest = move_toward(rest, want, delta * 2.8)
	look.y = rad_to_deg(atan2(spot - eye().y, float(distance)))
	_down_since = _clock

## Settings and numbers of single parts that the range itself plays with.
func _read_parts() -> void:
	_has = {"bipod": false}
	_burst = 3
	_ads_mult = 1.0
	_aspect = 1.0
	_fanning = Build.setting_of(build.root).get("id", "") == "fan"
	_users = _conds.map(func(c): return c[1]).filter(func(n): return n != null)
	for n in GunCycle.parts_for(build, []):
		var rec := PartDB.get_part(n["id"])
		if rec.get("category", "") in _has:
			_has[rec["category"]] = true
		_ads_mult *= float(rec.get("handling", {}).get("ads_mult", 1.0)) * float(rec.get("optic", {}).get("ads_mult", 1.0))
		_eject = rec.get("handling", {}).get("eject_side", _eject)
		if rec.get("physics", {}).get("hold_cases", false):
			_held_cases = 0
		_aspect *= float(rec.get("physics", {}).get("spread_aspect", 1.0))
		for d in Build.setting_of(n).get("deferred", []):
			if String(d).begins_with("cycle.burst_count "):
				_burst = clampi(int(String(d).get_slice(" ", 1)), 2, 6)
			elif String(d).begins_with("handling.ads_mult "):
				_ads_mult *= float(String(d).get_slice(" ", 1))
	_ads_mult = clampf(_ads_mult, 0.6, 2.0)

func _burst_now() -> int:
	for n in GunCycle.parts_for(build, []):
		var by: Dictionary = PartDB.get_part(n["id"]).get("cycle", {}).get("burst_count_by_heat", {})
		if not by.is_empty() and units.any(func(u): return float(u.state["heat"]) >= float(by["gte"])):
			return int(by["count"])
	return _burst

## The words of the parts' conditions (handoff 0.7 and the catalogs), as they stand for the next shot of a barrel.
## What the range has no notion of, such as rain, stays out: a condition on it is never true.
func now(i: int) -> Dictionary:
	var u: GunCycle = units[i]
	var since := _clock - _last_shot
	var after := []
	if since >= 1.0:
		after.append("pause")
	if _fresh_mag:
		after.append("reload")
	if u.layout == "pump" or u.cycle == "pump":
		after.append("pump")
	var d := {
		"shot_in_string": _in_string + 1, "shot_even": (int(u.state["shots"]) + 1) % 2 == 0, "string_s": _clock - _string_from if _in_string > 0 else 0.0,
		"since_shot_s": since, "first_after": after, "burst_chain": _bursts, "mode": mode,
		"hip": ads <= 0.8, "ads_s": _clock - _ads_since if _ads_since >= 0.0 else 0.0, "target_held_s": _clock - _ads_since if _ads_since >= 0.0 else 0.0,
		"sight": "optic" if sight.get("dot", false) else "iron", "zoom": float(sight.get("zoom", 1.0)), "warm_s": _clock,
		"range_band": "close" if distance < 15 else "mid" if distance <= 60 else "long", "range_m": distance,
		"braced": rest >= 1.0, "cover_rest": rest >= 1.0, "deployed": rest >= 1.0 and _has["bipod"], "stance": ["prone", "crouch"] if rest >= 1.0 else "stand",
		"still_s": _clock - _down_since, "moving": false, "indoors": true,
		"heat": float(u.state["heat"]), "mag_fill": float(u.state["mag"]) / maxf(u.full_mag(), 1.0),
		"foul_band": "clean" if float(u.state["foul"]) < 15.0 else "fouled" if float(u.state["foul"]) < 45.0 else "dirty",
		"hit_streak": _streak, "hit_class": "target",
		"target_moving": target_kind == "Runner", "target_switch": target_kind in ["Plates", "Pop-ups", "Table"] and _clock - _last_hit < 1.2,
		"charged": _charged, "light_level": LEVEL[lights], "nv": night_vision(),
		"lamp": glow != null and glow.lit(), "ir_lamp": glow != null and glow.lit_infrared() and light_tube(), "target_marked": tricks != null and tricks.marked(), "smoke": toys != null and toys.smoky(), "pinged": tricks != null and tricks.pinged > _clock, "ranged": _ads_since >= 0.0 and _clock - _ads_since >= 1.0,
		"load_power": PartDB.loads.get(unit_info[i]["load"], {}).get("power", "std"), "cal_family": PartDB.calibers.get(unit_info[i]["cal"], {}).get("caliber_family", ""),
	}
	d.merge(_always)
	if units.size() > 1 and link == "All":
		d["link"] = "both"
		d["linked_fire"] = true
	return d

## Give a barrel the numbers that hold for its next shot. Working them out takes a moment, so each mix of conditions is kept.
func _use_moment(i: int) -> void:
	if _conds.is_empty() and not _mixed:
		return
	var full := _worked_out(now(i))
	units[i].stats = full["units"][unit_info[i]["at"]]["stats"]
	gun_stats = full["build"]
	active = full["active"]

## A barrel gets another kind of round while the gun is up: the other lane, or the next chamber.
func _fed(i: int) -> void:
	var l := Validator.active_load(build, units[i].unit)
	unit_info[i]["load"] = l
	units[i].loaded_with(unit_info[i]["cal"], l)
	_loads = ",".join(unit_info.map(func(u): return u["load"])) + ":"
	if not _by_load.has(_loads):
		_by_load[_loads] = Moment.on_gun(build, Validator.not_counted(build))
	_conds = _by_load[_loads]
	_use_moment(i)

func _worked_out(d: Dictionary) -> Dictionary:
	var key := _loads
	for c in _conds:
		key += "1" if Moment.holds(c[0], d if c[1] == null else Moment.for_part(d, c[1])) else "0"
	if not _moments.has(key):
		if _moments.size() > 200:
			_moments.clear()
		_moments[key] = Stats.compute(build, d)
	return _moments[key]

## While nothing is fired, work out one of the next shots of a string now and then, so that a burst does not have to.
func _look_ahead(delta: float, i: int) -> void:
	_ahead_in -= delta
	if _conds.is_empty() or _ahead_in > 0.0 or _clock - _last_shot < 0.4:
		return
	_ahead_in = 0.06
	_ahead = _ahead % 12 + 1
	var d := now(i)
	d["shot_in_string"] = _ahead
	d["shot_even"] = _ahead % 2 == 0
	if _ahead > 1:
		d["since_shot_s"] = 0.1
		d["first_after"] = d["first_after"].filter(func(a): return a == "pump")
		d["string_s"] = (_ahead - 1) * units[i].interval()
	_worked_out(d)

# ---------------------------------------------------------------- light and dark

func set_lights(l: String) -> void:
	lights = l
	_relight()
	sfx.play("click", -10.0, 0.8)

func _relight() -> void:
	var k: float = LIT[lights]
	for l in _lit:
		l[0].light_energy = l[1] * k
	for g in _glow:
		g.call(k)
	_dim_target()

## The target has a lamp of its own; at night it is nearly out.
func _dim_target() -> void:
	var k := maxf({"Day": 1.0, "Dusk": 0.45, "Night": 0.10}[lights], _night_eye() * 2.0)
	for t in _targets:
		var n: Node = t["node"]
		for mi in ([n] + n.get_children()):
			if mi is MeshInstance3D and mi.material_override is StandardMaterial3D and mi.material_override.emission_enabled:
				mi.material_override.emission_energy_multiplier = (0.22 if target_kind == "Paper" else 0.25) * k

## Looking through a night or thermal sight.
func night_vision() -> bool:
	return sight.get("tint", Color.TRANSPARENT).a > 0.0 and ads > 0.9

## A sight that makes the most of what light there is, infrared included; the others see warmth.
func light_tube() -> bool:
	return night_vision() and sight["tint"].g > 0.9

## How much a night sight shows of a dark hall: warmth is always there, a light tube is grainy without a lamp of its own.
func _night_eye() -> float:
	return 0.0 if not night_vision() else 0.55 if not light_tube() or glow.lit_infrared() else 0.34

## The switch on the gun: its lasers and lamps, one after the other, or all of them off.
func next_glow() -> void:
	if glow.modes.is_empty():
		return
	glow.next_mode()
	sfx.play("click", -8.0, 1.5)
	_relight()
	var ir_only: bool = glow.mode == "Infrared" or glow.mode == "On" and glow.infrared()
	say("%s." % {"On": "Lights on", "All on": "Lasers and lights on", "Laser": "Laser on", "Light": "Light on", "Infrared": "Infrared on", "Off": "Lights off"}[glow.mode]
		+ ("\nOnly a night sight can see it." if ir_only and not light_tube() else ""))

func _read_out() -> void:
	if units.is_empty() or readouts.list.is_empty():
		return
	var first := units.find(chosen()[0])
	var all := []
	for i in units.size():
		var u: GunCycle = units[i]
		all.append({"path": u.path, "rounds": u.rounds(), "full": u.full_mag() + 1, "shots": u.state["shots"], "heat": u.state["heat"], "load": unit_info[i]["load"],
			"ready": int(u.state["chamber"]) > 0 and not u.jammed()})
	if first > 0 and not readouts.has(["opt_fire_unit_readout_dot"]):
		all.push_front(all.pop_at(first))
	readouts.update(all, {"streak": _streak, "range": distance, "ping": distance if tricks.pinged > _clock else "--"})

func _shine() -> void:
	var from := eye()
	var a := aim()
	var dir := Vector3(tan(deg_to_rad(a.x)), tan(deg_to_rad(a.y)), -1.0).normalized()
	var busy := absf(_swing.get_euler().length()) > 0.01
	var on := tricks.ends_at(from, dir)
	var away := from.distance_to(on)
	var ring := 0.0
	if not units.is_empty():
		ring = away * float(chosen()[0].stats.get("spread", 5.0)) * past_range(chosen()[0]) * (0.001 if ads > 0.8 else 0.002)
	glow.shine(_clock, func(b: Dictionary) -> Array:
		var end := on
		if busy:                                  # the gun is turned away: the beam goes where it points
			var lens: Vector3 = b["at"].global_position
			var there := cam.global_transform.affine_inverse() * on - cam.global_transform.affine_inverse() * lens
			end = tricks.ends_at(lens, (cam.global_basis * (_swing * there)).normalized())
		if b["id"] == "lsr_spread_fan_laser" and b["i"] != 2:        # the others stand on the edge of the pattern
			end += cam.global_basis.x * (b["i"] - 2) * 0.5 * maxf(ring, 0.02) + cam.global_basis.y * (0.0 if absi(b["i"] - 2) == 2 else 0.75 * maxf(ring, 0.02))
		var gone := from.distance_to(end)
		return [end - (end - from).normalized() * minf(0.02 + gone * 0.002, 0.2), true, 0.03 + gone * 0.018 / zoom_now()],
		light_tube(), {"Day": 0.5, "Dusk": 0.8, "Night": 1.0}[lights], gun.visible)

# ---------------------------------------------------------------- the lane

func _environment() -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.05, 0.06, 0.07)
	e.sky = bench._env.sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_energy = 0.9
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.fog_enabled = true
	e.fog_light_color = Color(0.30, 0.34, 0.38)
	e.fog_density = 0.004
	_glow.append(func(k: float):
		var see := _night_eye()
		e.ambient_light_energy = 0.9 * maxf(k, see)
		e.background_color = Color(0.05, 0.06, 0.07) * k
		e.fog_light_color = Color(0.30, 0.34, 0.38) * maxf(k, see * 0.4))
	return e

const WALL := """
shader_type spatial;
uniform vec3 tint : source_color = vec3(0.3);
uniform vec3 stripe : source_color = vec3(0.3);
uniform float kind = 0.0;
uniform float glow = 0.0;
varying vec3 at;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = kind < 0.5 ? at.xz : vec2(at.z, at.y);
	float n = noise(p * 1.3) * 0.5 + noise(p * 6.0) * 0.3 + noise(p * 23.0) * 0.2;
	vec3 c = tint * (0.75 + 0.5 * n);
	vec2 q = kind < 0.5 ? p / vec2(2.4, 5.0) : p / vec2(5.0, 1.5);
	vec2 e = abs(fract(q + 0.5) - 0.5) * (kind < 0.5 ? vec2(2.4, 5.0) : vec2(5.0, 1.5));
	float gap = 1.0 - smoothstep(0.004, 0.014, min(e.x, e.y));
	c *= 1.0 - 0.45 * gap * clamp(1.0 - max(fwidth(p.x), fwidth(p.y)) * 12.0, 0.0, 1.0);
	if (kind > 0.5 && at.y > 1.02 && at.y < 1.14) { c = stripe * (0.8 + 0.3 * n); }
	ALBEDO = c;
	EMISSION = c * glow;
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
}
"""

static var _wall_shader: Shader

func _wall_mat(tint: Color, kind: float, stripe := Color(0.75, 0.45, 0.12), glow := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	if _wall_shader == null:                  # one for all, or each wall is compiled by itself, at every visit
		_wall_shader = Shader.new()
		_wall_shader.code = WALL
	m.shader = _wall_shader
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("stripe", stripe)
	m.set_shader_parameter("kind", kind)
	m.set_shader_parameter("glow", glow)
	if glow > 0.0:
		_glow.append(func(k: float): m.set_shader_parameter("glow", glow * k))
	return m

static func _paint(c: Color, rough := 0.7, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m

func _slab(size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat
	mi.position = at
	add_child(mi)
	return mi

func _build_lane() -> void:
	var deep := 112.0
	_slab(Vector3(LANE_HALF * 2, 0.2, deep), Vector3(0, -0.1, -deep * 0.5 + 3.0), _wall_mat(Color(0.20, 0.20, 0.21), 0.0))
	_slab(Vector3(LANE_HALF * 2, 0.2, deep), Vector3(0, 3.3, -deep * 0.5 + 3.0), _wall_mat(Color(0.30, 0.31, 0.33), 0.0, Color(0.75, 0.45, 0.12), 0.22))
	for side in [-1.0, 1.0]:
		_slab(Vector3(0.2, 3.4, deep), Vector3(side * (LANE_HALF + 0.1), 1.6, -deep * 0.5 + 3.0), _wall_mat(Color(0.26, 0.28, 0.30), 1.0))
	_slab(Vector3(LANE_HALF * 2, 3.4, 0.4), Vector3(0, 1.6, -deep + 3.2), _paint(Color(0.10, 0.09, 0.08), 1.0))
	# the counter
	_slab(Vector3(LANE_HALF * 2, 0.06, 0.45), Vector3(0, 0.93, -0.75), _wall_mat(Color(0.075, 0.05, 0.032), 0.0))
	_slab(Vector3(0.9, 0.006, 0.36), Vector3(0.1, 0.963, -0.75), _paint(Color(0.012, 0.016, 0.02), 0.95))
	_slab(Vector3(LANE_HALF * 2, 0.9, 0.05), Vector3(0, 0.45, -0.95), _paint(Color(0.13, 0.14, 0.16), 0.8))
	# lamps, and a board on the wall at each distance
	var lamp := StandardMaterial3D.new()
	lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lamp.albedo_color = Color(1.0, 0.97, 0.9)
	_glow.append(func(k: float): lamp.albedo_color = Color(1.0, 0.97, 0.9) * (1.0 if k >= 1.0 else k * 1.4))
	for z in [4, 10, 17, 25, 34, 44, 55, 67, 80, 95]:
		_slab(Vector3(1.5, 0.05, 0.22), Vector3(0, 3.17, -z), lamp)
	for d in DISTANCES:
		for side in [-1.0, 1.0]:
			var l := Label3D.new()
			l.text = str(d)
			l.font_size = 96
			l.pixel_size = 0.0022 + d * 0.00007
			l.modulate = Color(0.95, 0.96, 1.0)
			l.outline_size = 0
			l.position = Vector3(side * (LANE_HALF - 0.32 - d * 0.004), 2.35, -float(d))
			add_child(l)
			_glow.append(func(k: float): l.modulate = Color(0.95, 0.96, 1.0) * lerpf(0.25, 1.0, k))
			_slab(Vector3(LANE_HALF * 2, 0.004, 0.06), Vector3(0, 0.003, -float(d)), _paint(Color(0.75, 0.45, 0.12), 0.9))
	for z in [2.5, 12.0]:
		var o := OmniLight3D.new()
		o.position = Vector3(0, 2.9, -z)
		o.omni_range = 9.0
		o.light_energy = 1.4
		o.light_color = Color(1.0, 0.95, 0.88)
		add_child(o)
		_lit.append([o, o.light_energy])

# ---------------------------------------------------------------- targets

func set_distance(d: int) -> void:
	distance = d
	set_target(target_kind)

## Look at the middle of the target: the eye is higher than that.
func _face_target() -> void:
	look = Vector2(0.0, rad_to_deg(atan2((0.98 if target_kind == "Table" else TARGET_Y) - eye().y, float(distance))))

func set_target(kind: String) -> void:
	if kind != target_kind or _holder == null or not is_equal_approx(_holder.position.z, -float(distance)):
		target_kind = kind
		_face_target()
	if _holder != null:
		_holder.queue_free()
	if toys != null:
		toys.fresh_target()
	_holder = Node3D.new()
	_holder.position = Vector3(0, 0, -float(distance))
	add_child(_holder)
	_holes = Node3D.new()
	_holder.add_child(_holes)
	_targets.clear()
	_pending.clear()
	junk = null
	_junk_again = 0.0
	_junk_clear = 0.0
	_runner_t = 0.0
	_pops_again(1.5)
	match kind:
		"Paper":
			var q := MeshInstance3D.new()
			var m := QuadMesh.new()
			m.size = Vector2(0.6, 0.8) * big()
			q.mesh = m
			var mat := StandardMaterial3D.new()
			mat.albedo_texture = _paper_texture()
			mat.albedo_color = Color(0.55, 0.55, 0.55)
			mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			mat.roughness = 0.95
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			mat.emission_enabled = true                       # a lamp of its own, so it reads at 100 m
			mat.emission_texture = mat.albedo_texture
			mat.emission_energy_multiplier = 0.22
			q.material_override = mat
			q.position = Vector3(0, TARGET_Y, 0)
			_holder.add_child(q)
			_bar(Vector3(0.7, 0.03, 0.02), Vector3(0, TARGET_Y + 0.02 + 0.4 * big(), -0.01))
			_bar(Vector3(0.02, 3.18 - TARGET_Y - 0.4 * big(), 0.02), Vector3(0, (3.22 + TARGET_Y + 0.4 * big()) * 0.5, -0.01))
			_targets = [{"node": q, "r": 0.25, "x": 0.0, "y": TARGET_Y, "down": 0.0, "swing": 0.0}]
		"Plates":
			var x := -1.2
			for cm in [30, 25, 20, 15, 12]:
				_targets.append(_plate(cm * 0.005 * minf(big(), 1.9), x, 1.35))
				x += 0.6
			_bar(Vector3(3.2, 0.05, 0.05), Vector3(0, 1.12, -0.03))
			for px in [-1.55, 1.55]:
				_bar(Vector3(0.05, 1.12, 0.05), Vector3(px, 0.56, -0.03))
		"Pop-ups":
			for at in [[-1.5, 1.2], [0.0, 1.45], [1.5, 1.05]]:
				var t := _plate(0.175 * big(), at[0], at[1])
				t["down"] = 2.0
				t["lie"] = 1.0
				_targets.append(t)
				var foot: float = at[1] - 0.175 * big() - 0.025
				_bar(Vector3(0.05, foot, 0.05), Vector3(at[0], foot * 0.5, -0.03))
				_bar(Vector3(0.36, 0.05, 0.12), Vector3(at[0], foot, -0.03))
		"Table":
			junk = RangeJunk.new()
			junk.gravity = gravity()
			junk.touchy = fun.has("touchy")
			junk.broke.connect(func(n: String, db: float): sfx.play(n, db - distance * 0.06, randf_range(0.92, 1.08)))
			_holder.add_child(junk)
		"Runner":
			_targets.append(_plate(0.2 * big(), 0.0, TARGET_Y))
			_bar(Vector3(LANE_HALF * 2, 0.04, 0.04), Vector3(0, TARGET_Y - 0.26, -0.03))
	new_string()
	string_jams = 0
	_dim_target()

func _pops_again(wait: float) -> void:
	pops = 0
	pops_hit = 0
	_pops_time = 0.0
	_pop = -1
	_pop_t = wait

## How long a pop-up stays: longer when it is far.
func pop_stays() -> float:
	return 1.5 + 0.5 * maxi(0, DISTANCES.find(distance) - 1)

## One plate after another comes up for a moment, at a time and a place nobody knows.
func _run_pops(delta: float) -> void:
	for t in _targets:
		t["lie"] = move_toward(t["lie"], 1.0 if t["down"] > 0.0 else 0.0, delta * 7.0)
		t["node"].rotation.x = -deg_to_rad(88.0) * smoothstep(0.0, 1.0, t["lie"])
	if drill != null and drill.phase != "run":
		return
	if _pop < 0:
		_pop_t -= delta
		if _pop_t > 0.0 or pops >= POPS:
			return
		var next: Array = range(_targets.size()).filter(func(i): return _targets[i]["lie"] >= 1.0)
		if not next.is_empty():
			_pop = next.pick_random()
			_pop_t = 0.0
			_targets[_pop]["down"] = 0.0
			_targets[_pop]["swing"] = 0.0
			sfx.play("click", -14.0, 0.7)
		return
	_pop_t += delta * tricks.pace()                 # held by gel or dazzled it stays up for longer
	var hit: bool = _targets[_pop]["down"] > 0.0
	if not hit and _pop_t < pop_stays():
		return
	_targets[_pop]["down"] = 2.0
	pops += 1
	pops_hit += int(hit)
	_pops_time += _pop_t if hit else 0.0
	_pop = -1
	_pop_t = randf_range(0.7, 2.0)
	if pops >= POPS and drill == null:
		if string_shot > 0:
			_close_string()
		_pops_again(4.0)

func _bar(size: Vector3, at: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = _paint(Color(0.16, 0.17, 0.19), 0.6, 0.4)
	mi.position = at
	_holder.add_child(mi)

func _plate(r: float, x: float, y: float) -> Dictionary:
	var hinge := Node3D.new()
	hinge.position = Vector3(x, y - r, 0)
	_holder.add_child(hinge)
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = r
	c.bottom_radius = r
	c.height = 0.012
	c.radial_segments = 40
	mi.mesh = c
	mi.rotation_degrees = Vector3(90, 0, 0)
	mi.position = Vector3(0, r, 0)
	var m := _paint(Color(0.42, 0.42, 0.40), 0.55, 0.0)
	m.emission_enabled = true
	m.emission = Color(0.45, 0.45, 0.42)
	m.emission_energy_multiplier = 0.25
	mi.material_override = m
	hinge.add_child(mi)
	return {"node": hinge, "face": m, "r": r, "x": x, "y": y, "down": 0.0, "swing": 0.0, "back": 0.0}

static var _paper: ImageTexture

static func _paper_texture() -> ImageTexture:
	if _paper == null and ResourceLoader.exists(PAPER):       # drawn beforehand by tools/bake_range.gd
		_paper = load(PAPER)
	if _paper == null:
		_paper = draw_paper()
	return _paper

static func draw_paper() -> ImageTexture:
	var w := 480
	var h := 640
	var img := Image.create(w, h, true, Image.FORMAT_RGB8)
	var per_cm := w / 60.0
	var cream := Color(0.93, 0.90, 0.82)
	var ink := Color(0.10, 0.10, 0.11)
	for y in h:
		for x in w:
			var cm := Vector2(x - w * 0.5, y - h * 0.5).length() / per_cm
			var c := ink if cm < 10.0 else cream
			for r in RINGS_CM:
				if absf(cm - r) < 0.11:
					c = cream if r < 10.0 else ink
			if cm < 0.35:
				c = Color(0.85, 0.2, 0.15)
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

# ---------------------------------------------------------------- strings and cards

func new_string() -> void:
	if toys != null:
		toys.helped = false
	shots.clear()
	string_shot = 0
	if _holes != null:
		for c in _holes.get_children():
			c.queue_free()

func _score_cm(cm: float) -> int:
	for i in RINGS_CM.size():
		if cm <= RINGS_CM[i]:
			return 10 - i
	return 0

func _close_string() -> void:
	var hits := shots.filter(func(s): return s["hit"])
	var c := {"kind": target_kind, "distance": distance, "shots": shots.size(), "hits": hits.size(), "jams": string_jams, "gun": PartDB.get_part(build.root["id"])["name"],
		"time": shots[-1]["t"] - shots[0]["t"] if shots.size() > 1 else 0.0, "score": 0, "group": 0.0, "by_gun": 0.0, "by_hand": 0.0, "at": Vector2.ZERO}
	for s in shots:
		c["score"] += s["score"]
	if target_kind == "Paper" and hits.size() >= 3:
		var mid := Vector2.ZERO
		for a in hits:
			mid += a["at"] / hits.size()
			for b in hits:
				c["group"] = maxf(c["group"], a["at"].distance_to(b["at"]))
				c["by_gun"] = maxf(c["by_gun"], a["off"].distance_to(b["off"]))
				c["by_hand"] = maxf(c["by_hand"], (a["at"] - a["off"]).distance_to(b["at"] - b["off"]))
		c["at"] = mid
	if target_kind == "Pop-ups":
		c["hits"] = pops_hit
		c["time"] = _pops_time / maxf(pops_hit, 1.0)
	var key := "%s %d" % [target_kind, distance]
	c["before"] = last_cards.get(key, {})
	c["fun"] = FUN.filter(func(f): return fun.has(f[0])).map(func(f): return f[1])
	if toys.helped:
		c["fun"].append("a gadget's help")
	if fun.is_empty() and not toys.helped:
		var keep := c.duplicate()
		keep.erase("before")
		last_cards[key] = keep
	else:                                   # no comparing with a string that counts
		c["before"] = {}
	card = c
	card_age = 0.0
	if c["hits"] >= (POPS if target_kind == "Pop-ups" else shots.size()) * 0.7 and c["hits"] > 0:
		tricks.cheer()
	sfx.play("card", -10.0)
	_pending.clear()
	string_shot = 0                         # the next shot starts a new string; the holes stay until then
	toys.helped = false
	string_jams = 0

# ---------------------------------------------------------------- drills

func pick_drill(open_: bool) -> void:
	ammo = []
	picking = open_ and drill == null
	release_fire(true)
	_free_mouse(picking)

func _set_fun(on: Dictionary) -> void:
	if fun == on:
		return
	fun = on
	Engine.time_scale = 0.4 if fun.has("slow") else 1.0
	set_target(target_kind)

func big() -> float:
	return 2.0 if fun.has("giant") else 1.0

func gravity() -> float:
	return 0.25 if fun.has("low_gravity") else 1.0

# ---------------------------------------------------------------- rounds

## What the barrels in use can be fed, as on the bench: the rounds they take, then the ways the one in use is loaded.
func pick_ammo(open_: bool) -> void:
	ammo = []
	ammo_page = 0
	if not open_ and not wheel.is_empty():      # closed halfway: what was picked so far goes in, the rest stays
		var list := wheel
		wheel = []
		if wheel_at > 0:
			_new_rounds(func():
				units[0].state.merge({"mag": 0, "chamber": 0, "up": 0, "stop": "", "causes": []}, true)
				AmmoLanes.set_chambers(build, units[0].unit, list))
			return
	if open_ and drill == null and action.is_empty() and not units.is_empty():
		release_fire(true)
		var u: Dictionary = chosen()[0].unit
		var ch := Validator.unit_chain(build, u)
		var now_cal := Validator.active_caliber(build, u)
		var now_load := Validator.active_load(build, u)
		if AmmoLanes.mixed(build, u):
			if wheel.is_empty():
				wheel = AmmoLanes.chambers(build, u, units[0].capacity)
				wheel_at = 0
			now_load = wheel[wheel_at]
			if wheel_at > 0:
				ammo.append({"cal": now_cal, "load": wheel[wheel_at - 1], "name": "The rest like that one", "says": load_name(wheel[wheel_at - 1]), "on": false, "round": false, "rest": true})
		if ch["usable"].size() > 1 and wheel_at == 0:
			for c in ch["usable"]:
				ammo.append({"cal": c, "load": "", "name": PartDB.calibers.get(c, {}).get("name", c), "says": Words.FAMILIES.get(PartDB.calibers.get(c, {}).get("caliber_family", ""), ""), "on": c == now_cal, "round": true})
		var loads := Validator.loads_for(build, u).filter(func(l): return l != "load_ball")
		loads.sort_custom(func(a, b): return PartDB.loads[a]["name"] < PartDB.loads[b]["name"])
		if loads.size() > 0 or ammo.is_empty():
			ammo.append({"cal": now_cal, "load": "", "name": "Standard load", "says": "", "on": now_load in ["", "load_ball"], "round": false})
		for l in loads:
			ammo.append({"cal": now_cal, "load": l, "name": PartDB.loads[l]["name"], "says": String(PartDB.loads[l].get("desc", "")).get_slice(". ", 0), "on": l == now_load, "round": false})
	_free_mouse(not ammo.is_empty())

## The hands take out what is in the gun and put the chosen round in. Every barrel in use that takes it gets it.
func load_with(row: Dictionary) -> void:
	if not wheel.is_empty() and not row["round"]:      # one chamber after the other
		var to: int = wheel.size() if row.has("rest") else wheel_at + 1
		for k in range(wheel_at, to):
			wheel[k] = row["load"]
		wheel_at = to
		sfx.play("mag", -12.0, 1.3)
		pick_ammo(wheel_at < wheel.size())
		return
	wheel = []
	wheel_at = 0
	pick_ammo(false)
	if row["on"]:
		return
	_new_rounds(_put_in.bind(row))

func _put_in(row: Dictionary) -> void:
	for u in chosen():
		var node: Dictionary = u.unit
		if not row["cal"] in Validator.unit_chain(build, node)["usable"]:
			continue
		if row["round"]:
			node["caliber"] = row["cal"]
			node["load"] = ""
		elif Validator.active_caliber(build, node) == row["cal"] and (row["load"] == "" or row["load"] in Validator.loads_for(build, node)):
			node["load"] = row["load"]
		u.state.merge({"mag": 0, "chamber": 0, "stop": "", "causes": []}, true)

## The gun is emptied, `put` changes what goes in, and the hands load it.
func _new_rounds(put: Callable) -> void:
	bench._remember(bench._came_from)      # the bench can take it back
	for i in units.size():
		_rest_feed(i)
	_open_sight(false)
	put.call()
	var was := {"mode": mode, "link": link, "unlock": tricks.unlock}
	tricks.queue_free()
	_moments.clear()
	active = []
	_load_gun()
	tricks.unlock = was["unlock"]
	mode = was["mode"] if was["mode"] in modes else mode
	link = was["link"] if was["link"] in links else link
	set_target(target_kind)                 # half a round of plates with the old ammo does not count for the new
	_streak = 0
	_touched()
	press_reload()

func ammo_name() -> String:
	if units.is_empty():
		return ""
	var i: int = maxi(0, units.find(chosen()[0]))
	var load_: String = unit_info[i]["load"]
	if AmmoLanes.mixed(build, units[i].unit) and units[i].rounds() > 0:
		var all := AmmoLanes.chambers(build, units[i].unit, units[i].capacity)
		var up := int(units[i].state.get("up", 0))
		return load_name(load_) + ("" if units[i].rounds() < 2 else ", then " + load_name(all[(up + 1) % all.size()]))
	if units[i].lanes:
		return "%s: %s" % [AmmoLanes.names(build, units[i].unit)[0], load_name(load_)]
	return PartDB.calibers.get(unit_info[i]["cal"], {}).get("name", "") + ("" if load_ in ["", "load_ball", "load_native"] else ", " + String(PartDB.loads.get(load_, {}).get("name", "")))

func _free_mouse(yes: bool) -> void:
	if not hud.touch_screen() and DisplayServer.get_name() != "headless" and not OS.has_feature("web"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if yes else Input.MOUSE_MODE_CAPTURED

func _sends_shot(u: GunCycle) -> bool:
	if AmmoLanes.mixed(build, u.unit):
		return AmmoLanes.chambers(build, u.unit, u.capacity).any(func(l): return GunCycle.pellets_of(Validator.active_caliber(build, u.unit), l) > 1)
	return u.pellets > 1

func start_drill(r: Dictionary) -> void:
	picking = false
	if units.is_empty():
		_free_mouse(false)
		say("This gun cannot fire.\nThe bench says what is missing.")
		return
	if r.get("one_bullet", false) and chosen().any(_sends_shot):
		_free_mouse(false)
		say("%s counts single holes.\nLoad a slug, or fire another barrel." % r["name"])
		return
	_set_fun({})
	if drill == null:
		bench._keep()                            # the gun as it is; nothing is written while a drill is on
		_save_in = 0.0
		_before = {"tricks": tricks.keep(), "free": units.map(func(u): return u.free_left), "cases": _held_cases, "parts": _users.map(func(n): return n.get("state", {}).duplicate(true)), "target": target_kind, "distance": distance, "lights": lights, "guns": units.map(func(u): return u.state.duplicate(true)), "feeds": units.map(func(u): return [u.unit.get("load", ""), AmmoLanes.holder(build, u.unit).get("load", "?"), AmmoLanes.holder(build, u.unit).get("setting", "")])}
	drill = RangeDrill.new(r)
	toys.clear_air()
	tricks.unlock = 1.0                          # the hand on the gun is known by now
	tricks.grip(true)
	card_age = 99.0
	card = {}
	action = {}
	release_fire(true)
	_burst_left = 0
	_cool = 0.0
	ads_on = false
	for i in units.size():
		var u: GunCycle = units[i]
		_rest_feed(i)
		u.clean()
		u.free_left = u.free_clears
		u.state["stop"] = ""
		u.state["causes"] = []
		u.state["chamber"] = 1
		u.state["mag"] = u.full_mag()
		var from: Dictionary = r.get("start", {})
		u.state["heat"] = float(from.get("heat", 0.0))
		u.state["foul"] = float(from.get("foul", 0.0))
		if from.get("empty", false):
			u.state["chamber"] = 0
			u.state["mag"] = 0
		if u.lanes:
			u.state["other"] = 0 if from.get("empty", false) else u.capacity
	tricks.fresh()
	_held_cases = mini(_held_cases, 0)
	distance = int(r["distance"])
	target_kind = r["target"]
	set_target(target_kind)
	_face_target()
	set_lights(r.get("lights", "Day"))
	_free_mouse(false)

## Back to how things were before the first drill: the target, the light, and what was in the gun.
func stop_drill() -> void:
	if drill == null:
		return
	drill = null
	release_fire(true)
	_burst_left = 0
	_tapped = 0.0
	_cool = 0.0
	for i in _users.size():
		_users[i]["state"] = _before["parts"][i]
	tricks.give_back(_before["tricks"])
	_held_cases = _before["cases"]
	for i in units.size():
		units[i].free_left = _before["free"][i]
		for k in _before["guns"][i]:
			units[i].state[k] = _before["guns"][i][k]
		if _mixed:
			units[i].unit["load"] = _before["feeds"][i][0]
			if units[i].lanes:
				var h := AmmoLanes.holder(build, units[i].unit)
				h["setting"] = _before["feeds"][i][2]
				h.erase("load")
				if _before["feeds"][i][1] != "?":
					h["load"] = _before["feeds"][i][1]
			_fed(i)
	action = {}
	for i in units.size():
		_rest_feed(i)
	distance = _before["distance"]
	target_kind = _before["target"]
	set_target(target_kind)
	_face_target()
	set_lights(_before["lights"])
	_free_mouse(false)

func _run_drill(delta: float) -> void:
	match drill.phase:
		"ready":
			drill.t -= delta
			if drill.beeps < RangeDrill.READY and drill.t <= RangeDrill.READY - drill.beeps:
				drill.beeps += 1
				sfx.play("ring", -16.0, 1.0)
			if drill.t <= 0.0:
				drill.t = 0.0
				drill.phase = "run"
				for u in units:                       # as hot as it is meant to be at the start
					u.state["heat"] = float(drill.rec.get("start", {}).get("heat", 0.0))
				sfx.play("ring", -6.0, 1.7)
		"run":
			drill.t += delta
			var over: bool = drill.t >= float(drill.rec["limit"].get("time_s", 1e9))
			if drill.timed():
				var clear := junk.left_over() == 0 if junk != null else _targets.all(func(x): return x["down"] > 0.0)
				if clear or over:
					_end_drill(drill.t, clear)
			elif target_kind == "Pop-ups":
				if over or pops >= POPS:
					_end_drill(float(pops_hit), true)
			elif over or drill.shots_left(string_shot) == 0 and _pending.is_empty():
				var v := 0.0
				for s in shots.slice(0, int(drill.rec["limit"].get("shots", shots.size()))):      # two barrels can overshoot
					v += float(s["score"]) if drill.rec["scoring"] == "score" else float(s["hit"])
				_end_drill(v, true)

func _end_drill(v: float, done: bool) -> void:
	release_fire(true)
	_burst_left = 0
	drill.finish(v, done, PartDB.get_part(build.root["id"])["name"])
	sfx.play("ring" if drill.medal > 0 else "card", -6.0, 1.0 + 0.25 * drill.medal)
	if drill.medal > 0:
		tricks.cheer()
	_free_mouse(true)

# ---------------------------------------------------------------- firing

func say(text: String) -> void:
	message = text
	message_age = 0.0

## The jammed barrel to show and clear first: one that this pull would have fired.
func jammed_unit() -> GunCycle:
	for u in (chosen() if link.begins_with("Barrel") else units):
		if u.jammed():
			return u
	return null

func press_fire() -> void:
	if picking or fun_open or not ammo.is_empty() or drill != null and drill.phase != "run":
		return
	fire_held = true
	_wants_release = false
	if units.is_empty():
		sfx.play("click", -6.0)
		say("This gun cannot fire.\nThe bench says what is missing.")
		return
	_stop_loading = true
	var why := tricks.stopped()
	if why != "":
		sfx.play("click", -6.0)
		say(why)
		fire_held = false
		return
	if action.get("name", "") == "load" and action["t"] < action["time"] * 0.6 and units.any(func(u): return u.rounds() > 0):
		action = {}                              # this round is not in yet: the gun comes down at once
		sfx.play("click", -12.0, 0.8)
		fire_held = false
		return
	if not action.is_empty():                   # no burst that goes off by itself when the hands are done
		if action["time"] - action["t"] < 0.25 and mode != "burst" and tricks.charge.is_empty():
			_tapped = 0.4                       # but a tap that came a moment early counts
		return
	if not tricks.charge.is_empty() and (tricks.charge["mode"] == mode or mode == "manual" and int(tricks.charge["rounds"]) == 1):
		_charging = _clock                  # fires when it is let go
		return
	_tapped = 0.12
	if mode == "burst":
		if tricks.has.has("trg_pause_reset_burst"):
			climb = Vector2.ZERO
			climb_v = Vector2.ZERO
		_bursts = _bursts + 1 if _clock - _last_shot < STRING_GAP else 0
		_burst_left = _burst_now()
		_in_string = 0

## `cancel`: the finger did not mean it, so a charged trigger does not go off either.
func release_fire(cancel := false) -> void:
	fire_held = false
	if _charging < 0.0:
		return
	var full := charged_by()
	_charging = -1.0
	if cancel:
		_charged = false
		_charge = 0.0
		return
	if not action.is_empty():
		return
	_charged = full >= 1.0 and not tricks.charge.has("tiers")
	_charge = full
	if int(tricks.charge["rounds"]) > 1:
		_bursts = _bursts + 1 if _clock - _last_shot < STRING_GAP else 0
		_burst_left = 1 + roundi(full * (int(tricks.charge["rounds"]) - 1))
		_in_string = 0
	else:
		_tapped = 0.12
		_wants_release = false

## How far a charge trigger has come, 0 to 1.
func charged_by() -> float:
	return clampf((_clock - _charging) / float(tricks.charge["hold_s"]), 0.0, 1.0) if _charging >= 0.0 else 0.0

## One pull, on every barrel at once. True when it fired and another pull may already be due in this frame.
func _try_fire() -> bool:
	if units.is_empty() or _cool > 0.0 or not action.is_empty():
		return false
	if drill != null and (drill.phase != "run" or drill.shots_left(string_shot) == 0):
		return false
	if _burst_left <= 0 and _tapped <= 0.0 and (not fire_held or _wants_release or _charging >= 0.0):
		return false
	_tapped = 0.0
	var fired := []
	var stop := ""
	var dud := false
	var turn := _pulled()
	for i in turn:
		var u: GunCycle = units[i]
		if u.jammed():
			stop = u.state["stop"]
			continue
		_use_moment(i)
		var r := u.pull()
		if r["shot"]:
			fired.append(i)
		dud = dud or r.get("dud", false)
		if r["stop"] != "":
			stop = r["stop"]
			string_jams += 1
			sfx.play("click" if stop == "no_fire" else "rack", -8.0)
	for i in fired:
		_shot(i, units[i], i == fired[-1])
	for i in fired + ([turn[0]] if dud and fired.is_empty() else []):
		_next_chamber(i)
	_burst_left = maxi(0, _burst_left - 1)
	if mode != "auto" and _burst_left <= 0 and not _fanning:
		_wants_release = true
	if stop != "":
		_burst_left = 0
		_wants_release = true
	if not fired.is_empty():
		if _in_string == 0:
			_string_from = _clock
		_in_string += 1
		_last_shot = _clock
		_fresh_mag = false
		for n in _users:
			var home := units.filter(func(u): return _under(u.unit, n))
			if home.is_empty() or fired.any(func(i): return units[i] in home):
				_use(n)["used"] = int(_use(n).get("used", 0)) + 1
		_touched()
		var every := _slowest_interval()
		if link == "In turn":                          # the others get ready while one fires
			_turn = turn[0] + 1
			every /= maxi(1, units.filter(func(u): return not u.jammed() and u.rounds() > 0).size())
		_cool += every / tricks.rate(_in_string)
		if mode == "burst" and _burst_left == 0:
			_cool += units[fired[0]].burst_pause
		var shut := tricks.lockout(units[fired[0]], _clock - _string_from, _in_string)
		if shut > 0.0:
			_cool += shut
			_in_string = 0
		_charged = false
		_charge = 0.0
		_cycle_t = 0.0
		var hand: bool = mode == "manual" and not units[0].layout in ["revolver", "break_action"]
		_cycle_time = every * 0.92 if hand else clampf(every * 0.95, 0.05, 0.14)
		_racked = 0 if hand and stop == "" else 2
	elif stop == "":
		if link == "In turn":
			_turn = turn[0] + 1
		sfx.play("click", -4.0)
		_burst_left = 0
		_wants_release = true
		_charged = false
		_charge = 0.0
		say("A dud. The next one is up." if dud and fired.is_empty() and units[turn[0]].rounds() > 0 else "A dud, and it was the last one." if dud else _empty_says())
	return not fired.is_empty() and _cool <= 0.0

## Something changed that has to be kept: written a moment later, and at once when the page goes to the background.
func _touched() -> void:
	if drill != null:
		return
	_save_in = 1.0
	bench._bench_dirty = 1.0

func _next_chamber(i: int) -> void:
	var u: GunCycle = units[i]
	if not AmmoLanes.mixed(build, u.unit):
		return
	u.state["up"] = (int(u.state.get("up", 0)) + 1) % u.capacity
	AmmoLanes.bring_up(build, u.unit, AmmoLanes.chambers(build, u.unit, u.capacity))
	_fed(i)

func _empty_says() -> String:
	var two := lane_units().filter(func(i): return int(units[i].state["other"]) > 0)
	return "Empty. Reload." if two.is_empty() else "%s is empty.\nSwitch or reload." % AmmoLanes.names(build, units[two[0]].unit)[0]

## The barrels in use that have a second lane.
func lane_units() -> Array:
	return range(units.size()).filter(func(i): return units[i].lanes and units[i] in chosen())

## The other lane feeds. It takes a moment, and the gun can not fire meanwhile.
func press_lane() -> void:
	var those := lane_units()
	if those.is_empty() or not action.is_empty() or drill != null and drill.phase != "run":
		return
	if jammed_unit() != null:
		say("Clear it first.")
		return
	if drill != null and drill.rec.get("one_bullet", false) and those.any(func(i): return GunCycle.pellets_of(unit_info[i]["cal"], AmmoLanes.other_load(build, units[i].unit)) > 1):
		say("%s counts single holes.\nThe other lane holds shot." % drill.rec["name"])
		return
	if _charging >= 0.0:
		release_fire(true)
	sfx.play("click", -8.0, 0.8)
	start("lane", AmmoLanes.switch_time(build, units[those[0]].unit), func():
		for i in those:
			AmmoLanes.swap(build, units[i].unit, units[i].capacity)
			_fed(i)
		sfx.play("rack", -10.0, 1.25)
		var u: GunCycle = units[those[0]]
		say("%s: %s, %d left" % [AmmoLanes.names(build, u.unit)[0], load_name(unit_info[those[0]]["load"]), u.rounds()]))

static func load_name(l: String) -> String:
	return "Standard" if l in ["", "load_ball", "load_native"] else String(PartDB.loads.get(l, {}).get("name", ""))

## The barrels this pull is for. In turn: the next one that can fire.
func _pulled() -> Array:
	if link == "In turn":
		for k in units.size():
			var i := (_turn + k) % units.size()
			if not units[i].jammed() and int(units[i].state["chamber"]) > 0:
				return [i]
		return [_turn % units.size()]
	if link != "All":
		return [clampi(int(link.get_slice(" ", 1)) - 1, 0, units.size() - 1)]
	return range(units.size())

func chosen() -> Array:
	return _pulled().map(func(i): return units[i]) if link != "In turn" else units

func next_link() -> void:
	link = links[(links.find(link) + 1) % links.size()]
	sfx.play("click", -10.0, 1.2)

func _slowest_interval() -> float:
	var t := 0.0
	for u in units:
		t = maxf(t, u.interval())
	return t

## How much wider a gun shoots at this distance than within its range.
func past_range(u: GunCycle) -> float:
	var r := maxf(float(u.stats.get("range", 55.0)), 5.0)
	return 1.0 + 0.5 * clampf((distance - r) / r, 0.0, 1.5)

func _shot(i: int, u: GunCycle, last: bool) -> void:
	var n := 0                              # while the plates get up a shot counts for nothing
	if not _getting_up():
		if string_shot == 0:
			new_string()
		string_shot += 1
		n = string_shot
	var at_ := aim()                         # where the sights point, the unsteady hands included
	var spread := float(u.stats.get("spread", 5.0)) * (1.0 if ads > 0.8 else 2.0)
	spread *= u.heat_spread()
	spread *= past_range(u)                  # beyond its range a gun loses its aim and its punch
	var past := (past_range(u) - 1.0) * 2.0
	var fly := float(distance) / maxf(float(u.stats.get("velocity", 700.0)), 60.0)
	for k in (0 if tricks.has.has("mz_training_adapter") else u.pellets):       # blanks
		var off := Vector2.from_angle(u.rng.randf() * TAU) * sqrt(u.rng.randf()) * spread * 0.001 * (Vector2(sqrt(_aspect), 1.0 / sqrt(_aspect)) if u.pellets > 1 else Vector2.ONE)
		_pending.append({"t": fly, "aim": at_, "off": off, "shot": n, "n": u.pellets, "last": k == u.pellets - 1 and last, "dmg": float(u.stats.get("damage", 30.0)) * (1.0 - 0.35 * past) * tricks.damage(_charge), "pen": float(u.stats.get("penetration", 20.0)) / (u.pellets if u.pellets > 1 else 1), "eye": eye()})
	sfx.shot(float(u.stats.get("noise", 70.0)), float(u.stats.get("damage", 30.0)), u.suppressed)
	# the kick: up and to one side, more from the hip
	var rv := float(u.stats.get("recoil_v", 30.0)) * (0.55 if ads > 0.5 else 0.8) * lerpf(1.0, 0.8, rest)
	var rh := float(u.stats.get("recoil_h", 10.0))
	climb_v += Vector2(randf_range(-1.0, 1.0) * rh * 0.55, rv * 0.95)
	look += Vector2(randf_range(-0.3, 0.3) * rh * 0.02, rv * 0.009)       # the part the shooter has to pull back down
	kick = minf(1.0, kick + 0.35 + rv * 0.012)
	_heft = clampf(sqrt(float(u.stats.get("damage", 30.0)) / 30.0), 0.75, 1.75)
	if _heft > 1.25 and not u.suppressed and _clock - _last_shot > 0.25:       # a big round rolls down the hall
		sfx.play("boom", lerpf(-15.0, -6.0, (_heft - 1.25) * 2.0), 1.15)
	_smoke_at(gun.global_transform * unit_info[i]["muzzle"], _heft * (0.5 if u.suppressed else 1.0))
	var m: Vector3 = unit_info[i]["muzzle"]
	tricks.shot(u, unit_info[i]["load"], gun.global_transform * m, at_)
	_flash.position = m + Vector3(0.05, 0, 0)
	_flash.scale = Vector3.ONE * u.flash * minf(_heft * _heft, 1.35) * (0.6 if u.suppressed else 1.0) * randf_range(0.8, 1.25)
	_flash.rotation = Vector3(randf() * TAU, PI * 0.5, 0)
	_flash.visible = true
	_flash_light.position = Vector3(0, 0.0, -1.0)
	_flash_light.light_energy = (0.8 if u.suppressed else 3.0) * u.flash * minf(_heft, 1.35)
	glow.flash(_clock)
	_flash_left = 0.045
	_flash_frames = 3
	if u.layout != "revolver" and u.layout != "break_action":
		_throw_case(unit_info[i]["port"], u)
	if hud.touch_screen():
		Input.vibrate_handheld(18)

func _getting_up() -> bool:
	if junk != null:
		return _junk_again > 0.0
	return target_kind == "Plates" and _targets.any(func(t): return t["back"] > 0.0) or target_kind == "Pop-ups" and pops == 0 and _pop < 0

func _throw_case(port: Vector3, u: GunCycle) -> void:
	if _held_cases >= 0:
		_held_cases += 1
		return
	var mi: MeshInstance3D
	if _cases.size() >= 24:
		mi = _cases[0]["node"]
		_cases.pop_front()
	else:
		mi = MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.0045
		c.bottom_radius = 0.005
		c.height = 0.03
		c.radial_segments = 10
		mi.mesh = c
		mi.material_override = _paint(Color(0.85, 0.62, 0.25), 0.3, 0.9)
		add_child(mi)
	var side := cam.global_transform.basis.x
	mi.global_position = gun.global_transform * port
	_cases.append({"node": mi, "v": side * randf_range(1.4, 2.3) * (0.25 if _eject != "right" else 1.0) + Vector3.UP * randf_range(1.2, 2.0) * (1.5 if _eject == "up" else 1.0) - cam.global_transform.basis.z * (2.4 if _eject == "forward" else 0.0) + cam.global_transform.basis.z * randf_range(0.0, 0.7), "w": Vector3(randf(), randf(), randf()) * 25.0, "floor": false, "delay": 0.0 if mode != "manual" else _slowest_interval() * 0.4})

## The case or round that is in the way, standing in the port until it is cleared out.
func _show_stuck(bad: GunCycle) -> void:
	var stop: String = bad.state["stop"] if bad != null else ""
	var show: bool = stop in ["stovepipe", "double_feed", "fail_to_feed"]
	if _stuck == null and show:
		_stuck = Node3D.new()
		for part in [[0.0048, 0.030, 0.0, Color(0.85, 0.62, 0.25)], [0.0036, 0.012, 0.020, Color(0.72, 0.42, 0.26)]]:
			var mi := MeshInstance3D.new()
			var c: PrimitiveMesh = CapsuleMesh.new() if part[2] > 0.0 else CylinderMesh.new()
			c.set("radius" if c is CapsuleMesh else "top_radius", part[0])
			if c is CylinderMesh:
				c.set("bottom_radius", part[0])
			c.set("height", part[1])
			mi.mesh = c
			mi.material_override = _paint(part[3], 0.3, 0.9)
			mi.position.y = part[2]
			_stuck.add_child(mi)
		gun.add_child(_stuck)
	if _stuck == null:
		return
	_stuck.visible = show
	if show:
		var port: Vector3 = unit_info[units.find(bad)]["port"]
		_stuck.get_child(1).visible = stop != "stovepipe"
		_stuck.position = port + (Vector3(0, 0.008, 0.004) if stop == "stovepipe" else Vector3(0.0, 0.0, 0.002))
		_stuck.rotation = Vector3(0.35, 0, 0.1) if stop == "stovepipe" else Vector3(0.2, 0, -1.25)

func _land(b: Dictionary) -> void:
	# where the bullet crosses the target's plane, in metres; the sights are set for this distance
	var d := float(distance)
	var p := Vector2(tan(deg_to_rad(b["aim"].x)) * d + b["off"].x * d, b["eye"].y + tan(deg_to_rad(b["aim"].y)) * d + b["off"].y * d)
	var hit := false
	var score := 0
	var from: Vector3 = b["eye"]
	var bank := tricks.bank(from, p)              # off the wall, and on to somewhere else
	if not bank.is_empty():
		tricks.bounced(from, bank)
		p = bank["to"]
		from = bank["at"]
	var stopped: bool = bank.get("stops", false)
	var at := Vector2(p.x, p.y - TARGET_Y) * 100.0
	var eaten: bool = toys.catches(from, Vector3(p.x, p.y, -d) - from)       # by a bubble
	if junk != null and not eaten and not stopped:
		var on := Vector3(p.x, p.y, -d)
		hit = junk.hit(from, from + (on - from) * 1.25, b["dmg"] / maxf(b["n"], 1.0) * (1.0 if bank.is_empty() else 0.8), b["pen"])
	for t in _targets:
		if t["down"] > 0.0 or eaten or stopped:
			continue
		var tx: float = t["x"]
		var rel := Vector2(p.x - tx, p.y - t["y"])
		if target_kind == "Paper":
			if absf(rel.x) < 0.3 * big() and absf(rel.y) < 0.4 * big():
				_hole(p)
				sfx.play("thud", -24.0, 1.6)
				score = _score_cm(rel.length() * 100.0 / big())
				hit = true
		elif rel.length() < t["r"]:
			hit = true
			score = 5 + int(round(5.0 * (1.0 - rel.length() / t["r"])))
			sfx.play("ring", clampf(-6.0 - d * 0.08, -16.0, -6.0), 1.25 - t["r"] * 1.6)
			t["swing"] = 1.0
			if target_kind in ["Plates", "Pop-ups"]:
				t["down"] = 1.0
			break
	if hit:
		_hit_t = _clock
		if not bank.is_empty():
			say("Off the wall!")
	elif not eaten and not stopped:
		_puff(p, from)
	if b["shot"] == 0:
		return
	# a cloud counts once, by its best pellet
	var same := shots.filter(func(s): return s["shot"] == b["shot"])
	var s := {"at": at, "hit": hit, "score": score, "t": _clock, "shot": b["shot"], "off": b["off"] * d * 100.0}
	if b["n"] > 1 and not same.is_empty():
		if score > same[0]["score"] or hit and not same[0]["hit"]:
			same[0]["hit"] = same[0]["hit"] or hit
			same[0]["score"] = maxi(score, same[0]["score"])
			same[0]["at"] = at
			same[0]["off"] = s["off"]
	else:
		shots.append(s)
	if not b["last"]:
		return
	_streak = _streak + 1 if shots.any(func(x): return x["shot"] == b["shot"] and x["hit"]) else 0
	if _streak > 0:
		_last_hit = _clock
	if drill != null:                       # it keeps its own count
		return
	if target_kind == "Plates":
		if _targets.all(func(t): return t["down"] > 0.0):
			_close_string()
			for t in _targets:
				t["back"] = 2.0
	elif junk == null and target_kind != "Pop-ups" and b["shot"] >= STRING_SHOTS and string_shot >= STRING_SHOTS:
		_close_string()

func _hole(p: Vector2) -> void:
	var mi := MeshInstance3D.new()
	var q := CylinderMesh.new()
	q.top_radius = 0.0045
	q.bottom_radius = 0.0045
	q.height = 0.001
	q.radial_segments = 10
	mi.mesh = q
	mi.rotation_degrees = Vector3(90, 0, 0)
	mi.material_override = _paint(Color(0.02, 0.02, 0.02) if (p - Vector2(0, TARGET_Y)).length() > 0.1 * big() else Color(0.75, 0.72, 0.66), 1.0)
	mi.position = Vector3(p.x, p.y, 0.009)                 # in front of any paint
	_holes.add_child(mi)

func _puff(p: Vector2, from := EYE) -> void:
	# it goes on to the back wall
	var at := Vector3(p.x, p.y, -distance) - from
	at = from + at * ((-108.0 - from.z) / minf(at.z, -0.1))
	at.x = clampf(at.x, -LANE_HALF + 0.05, LANE_HALF - 0.05)
	at.y = clampf(at.y, 0.03, 3.1)
	if _puffs.size() > 10:
		_puffs.pop_front()["node"].queue_free()
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.12
	s.height = 0.24
	s.radial_segments = 8
	s.rings = 4
	mi.mesh = s
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.7, 0.66, 0.6, 0.5)
	mi.material_override = m
	add_child(mi)
	mi.position = at
	_puffs.append({"node": mi, "t": 0.0, "mat": m})

static var _cloud: ImageTexture

## A little smoke that hangs at the muzzle. Six clouds at most, used in turn.
func _smoke_at(at: Vector3, big: float) -> void:
	var s: Dictionary
	if _smoke.size() < 6:
		var mi := MeshInstance3D.new()
		mi.mesh = QuadMesh.new()
		mi.mesh.size = Vector2.ONE
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.disable_fog = true
		if _cloud == null:
			_cloud = GunLights.glow()
		m.albedo_texture = _cloud
		mi.material_override = m
		add_child(mi)
		s = {"node": mi, "mat": m}
	else:
		s = _smoke.pop_front()
	s.merge({"t": 0.0, "big": big, "at": at + Vector3(0, 0.05 * big, 0) - cam.global_transform.basis.z * 0.05}, true)
	_smoke.append(s)

func _move_smoke(delta: float) -> void:
	for s in _smoke:
		s["t"] += delta
		var k: float = s["t"] / (0.55 * s["big"])
		s["node"].visible = k < 1.0
		s["node"].position = s["at"] + Vector3(0, 0.12 * s["t"], -0.25 * s["t"])
		s["node"].scale = Vector3.ONE * (0.10 + 0.20 * sqrt(minf(k, 1.0))) * s["big"]
		s["mat"].albedo_color = Color(0.92, 0.93, 0.94, lerpf(0.62, 0.28, ads) * maxf(0.0, 1.0 - k) * minf(1.0, 0.3 + s["big"] * 0.5)) * Color(LIT[lights], LIT[lights], LIT[lights], 1.0)

func _flash_material() -> StandardMaterial3D:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var v := Vector2(x - 31.5, y - 31.5) / 32.0
			var spikes := 0.6 + 0.4 * absf(cos(v.angle() * 3.0))
			var a := clampf(1.0 - v.length() / spikes, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 0.75 + 0.25 * a, 0.35 + 0.6 * a * a, pow(a, 1.4)))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

# ---------------------------------------------------------------- what the hands do

func start(name_: String, time: float, done: Callable) -> void:
	action = {"name": name_, "t": 0.0, "time": time, "done": done, "beat": 0}
	_burst_left = 0

## Reload, or clear the stoppage when there is one: one button, as the hands would do it.
func press_reload() -> void:
	if drill != null and drill.phase != "run":
		return
	if not action.is_empty() or units.is_empty():
		return
	var bad := jammed_unit()
	if bad != null:
		start("clear", bad.clear_time(), func():
			for u in units:
				if u.jammed():
					u.clear()
					u.free_left = maxi(0, u.free_left - 1))
		return
	var need := units.filter(func(u): return u.can_reload())
	if need.is_empty():
		say("The magazine is full.")
		return
	var t := 0.0
	for u in need:
		t = maxf(t, u.reload_time())
	if need.all(func(u): return u.loose()):
		_stop_loading = false
		start("load", t, func():
			for u in need:
				if u.can_reload():
					u.load_one()
			_reloaded(need)
			_drop_cases()
			sfx.play("mag", -12.0, 1.3)
			if not _stop_loading and need.any(func(u): return u.can_reload()):
				press_reload.call_deferred())
		return
	if tricks.has.has("rcv_carousel_revolver") and need.all(func(u): return u.rounds() == 0):
		if tricks.spare:
			t = 0.3
		tricks.spare = not tricks.spare       # the next empty one takes both
	start("reload", t, func():
		_drop_cases()
		for u in need:
			u.reload()
		_reloaded(need))

## How many rounds the hand puts in one after the other in this reload: a cylinder or a breech has no box to swap.
func _by_hand() -> int:
	var n := 0
	for u in units:
		if u.layout in ["revolver", "break_action"]:
			n += u.capacity - u.rounds()
	return mini(n, 8)

const GLOW := """shader_type spatial;
render_mode unshaded, blend_add, shadows_disabled;
uniform float hot = 0.0;
void fragment() {
	float edge = 0.55 + 0.45 * abs(dot(normalize(NORMAL), normalize(VIEW)));
	ALBEDO = mix(vec3(0.55, 0.03, 0.0), vec3(1.0, 0.32, 0.06), hot) * hot * edge;
}"""
static var _glow_shader: Shader
var _red_hot: Array = []               # [barrel's index, mesh, material]

## Each barrel, and what is screwed on its end, has a skin of its own that lights up with its heat.
func _heat_up() -> void:
	for g in _red_hot:
		if is_instance_valid(g[1]):
			g[1].material_overlay = null
	_red_hot.clear()
	if _glow_shader == null:
		_glow_shader = Shader.new()
		_glow_shader.code = GLOW
	for i in units.size():
		var key := "|".join(units[i].path + ["barrel"])
		var m := ShaderMaterial.new()
		m.shader = _glow_shader
		for k in [key, key + "|muzzle"]:
			if bench._part_nodes.has(k):
				for mi in bench._meshes_of(bench._part_nodes[k]):
					_red_hot.append([i, mi, m])

func _show_heat() -> void:
	for g in _red_hot:
		var hot := smoothstep(40.0, 100.0, float(units[g[0]].state["heat"]))
		g[1].material_overlay = g[2] if hot > 0.01 else null
		g[2].set_shader_parameter("hot", hot * (0.75 if lights == "Day" else 1.0))

## The empty cases of a cylinder or a breech fall out when it is opened.
func _shake_out() -> void:
	for k in _by_hand():
		_throw_case(unit_info[0]["port"] + Vector3(randf() * 0.02, 0, 0), units[0])
		if _held_cases < 0:
			_cases[-1]["v"] = Vector3(randf_range(-0.3, 0.3), randf_range(-0.6, 0.1), randf_range(-0.2, 0.2))
			_cases[-1]["delay"] = 0.0

## Cases that an ejector held back fall out with the reload.
func _drop_cases() -> void:
	if _held_cases <= 0:
		return
	var n := mini(_held_cases, 8)
	_held_cases = -1
	for k in n:
		_throw_case(unit_info[0]["port"] + Vector3(randf() * 0.02, 0, 0), units[0])
	_held_cases = 0

## A fresh magazine starts its own count again; one that wears with every loading counts them. Loading a tube counts once.
func _reloaded(which: Array) -> void:
	var again := _fresh_mag and which.all(func(u): return u.loose())
	if not again:
		tricks.reloaded()
	_fresh_mag = true
	for n in _users:
		if again or PartDB.get_part(n["id"]).get("category", "") != "magazine" or not which.any(func(u): return _under(u.unit, n)):
			continue
		var s := _use(n)
		s["used"] = 0
		s["loads"] = int(s.get("loads", 0)) + 1

func _use(n: Dictionary) -> Dictionary:
	if not n.get("state") is Dictionary:
		n["state"] = {}
	return n["state"]

func _under(top: Dictionary, n: Dictionary) -> bool:
	return top["uid"] == n["uid"] or top["children"].values().any(func(c): return _under(c, n))

func press_clean() -> void:
	if action.is_empty() and not units.is_empty():
		start("clean", 2.0, func():
			for u in units:
				u.clean()
			for n in _users:                       # rewound, refilled: springs and barrels want replacing
				if PartDB.get_part(n["id"]).get("category", "") in ["magazine", "muzzle_device"]:
					n["state"] = {}
			say("Wiped down and cooled off."))

func next_mode() -> void:
	release_fire(true)
	mode = modes[(modes.find(mode) + 1) % modes.size()]
	sfx.play("click", -10.0, 1.4)

func next_distance() -> void:
	set_distance(DISTANCES[(DISTANCES.find(distance) + 1) % DISTANCES.size()])

func next_target() -> void:
	set_target(TARGETS[(TARGETS.find(target_kind) + 1) % TARGETS.size()])

func _rest_feed(i: int) -> void:
	var f: Node3D = unit_info[i]["feed"]
	if f != null and is_instance_valid(f):
		f.transform = unit_info[i]["feed_rest"]

# ---------------------------------------------------------------- every frame

func _process(delta: float) -> void:
	_clock += delta
	card_age += delta / Engine.time_scale       # read at the same pace in slow motion
	message_age += delta / Engine.time_scale
	_cool = maxf(-delta, _cool - delta)      # what is left over of a frame counts for the next shot
	if _save_in > 0.0:
		_save_in -= delta
		if _save_in <= 0.0:
			bench._keep()
	for u in units:
		u.tick(delta)
	if not action.is_empty():
		_act(delta)
	_stand(delta)
	if drill != null:
		_run_drill(delta)
	tricks.every_frame(delta)
	for k in 4:
		if not _try_fire():
			break
	_tapped = maxf(0.0, _tapped - delta)
	_fly(delta)
	_move_targets(delta)
	_move_cases(delta)
	_settle(delta)
	_place_gun(delta)
	_move_smoke(delta)
	_shine()
	_read_out()
	_show_heat()
	if not units.is_empty():
		var first: int = _pulled()[0]
		for i in units.size():
			if i != first:
				_use_moment(i)
		_use_moment(first)                     # last: the hands and the green lines follow it
		_look_ahead(delta, first)
	hud.queue_redraw()

func _act(delta: float) -> void:
	action["t"] += delta
	var f: float = action["t"] / maxf(action["time"], 0.01)
	if action["name"] == "reload":
		var n := _by_hand()
		for step in ([[0.16, "mag"], [0.62, "mag"], [0.86, "rack"]] if n == 0 else [[0.10, "rack"]] + range(n).map(func(k): return [0.18 + 0.62 * (k + 0.6) / n, "in"]) + [[0.86, "mag"]]).slice(action["beat"]):
			if f < step[0]:
				break
			action["beat"] += 1
			if step[1] == "in":
				sfx.play("mag", -12.0, 1.3)
			elif step[1] != "rack" or n > 0 or units[0].state["chamber"] == 0:
				sfx.play(step[1], -8.0)
			if n > 0 and action["beat"] == 1:
				_shake_out()
	elif action["name"] == "clear":
		for at in [0.3, 0.7]:
			if f >= at and action["beat"] < (1 if at < 0.5 else 2):
				action["beat"] += 1
				sfx.play("rack", -8.0)
	if f >= 1.0:
		_touched()
		var done: Callable = action["done"]
		action = {}
		done.call()

func _fly(delta: float) -> void:
	for i in range(_pending.size() - 1, -1, -1):
		_pending[i]["t"] -= delta
	var due := _pending.filter(func(b): return b["t"] <= 0.0)
	if due.is_empty():
		return
	_pending = _pending.filter(func(b): return b["t"] > 0.0)
	for b in due:
		_land(b)

func _move_targets(delta: float) -> void:
	if junk != null:
		if _junk_again > 0.0:
			_junk_again -= delta
			if _junk_again <= 0.0:
				set_target("Table")
		elif drill == null and junk.left_over() == 0 and not shots.is_empty():
			_junk_clear += delta                       # let it all come down first
			if _junk_clear > 0.9:
				_close_string()
				_junk_again = 3.5
	if target_kind == "Runner" and not _targets.is_empty():
		var t: Dictionary = _targets[0]
		if toys != null and toys.lure_left > 0.0 and drill == null:             # it goes to see what that was, and on from there
			t["x"] = move_toward(t["x"], toys.lure_x, delta * 2.4 * tricks.pace())
			_runner_t = asin(clampf(t["x"] / (LANE_HALF - 0.5), -1.0, 1.0)) / 0.9
		else:
			_runner_t += delta * tricks.pace()
			t["x"] = sin(_runner_t * 0.9) * (LANE_HALF - 0.5)
		t["node"].position.x = t["x"]
	if target_kind == "Pop-ups":
		_run_pops(delta)
	for t in _targets:
		if target_kind in ["Paper", "Pop-ups"]:
			break
		t["swing"] = maxf(0.0, t["swing"] - delta * 1.6)
		var lean := 0.0
		if t["down"] > 0.0:
			t["down"] = minf(2.0, t["down"] + delta * 5.0)
			lean = -deg_to_rad(88.0) * smoothstep(1.0, 2.0, t["down"])
			if t["back"] > 0.0:
				t["back"] -= delta
				if t["back"] <= 0.0:
					t["down"] = 0.0
		elif t["swing"] > 0.0:
			lean = sin(t["swing"] * 26.0) * t["swing"] * 0.16
		t["node"].rotation.x = lean

func _move_cases(delta: float) -> void:
	for c in _cases:
		if c["delay"] > 0.0:
			c["delay"] -= delta
			c["node"].visible = c["delay"] <= 0.0
			if c["node"].visible:
				c["node"].global_position = gun.global_transform * unit_info[0]["port"]
			continue
		if c["floor"]:
			continue
		var n: MeshInstance3D = c["node"]
		c["v"].y -= 9.8 * gravity() * delta
		n.position += c["v"] * delta
		n.rotation += c["w"] * delta
		var floor_y := 0.965 if n.position.z < -0.52 and n.position.z > -0.98 else 0.005
		if n.position.y < floor_y:
			n.position.y = floor_y
			if absf(c["v"].y) < 0.8:
				c["floor"] = true
				n.rotation = Vector3(PI * 0.5, randf() * TAU, 0)
			else:
				if c["v"].y < -1.5:
					sfx.play("case", -26.0, randf_range(0.9, 1.15))
				c["v"] = Vector3(c["v"].x * 0.5, -c["v"].y * 0.35, c["v"].z * 0.5)

func _settle(delta: float) -> void:
	# recoil is a push on a spring; the hands bring most of it back by themselves
	var left_ := minf(delta, 0.25)                  # small steps, or a slow frame would throw the spring out of the room
	while left_ > 0.0:
		var h := minf(left_, 0.008)
		climb_v += (-climb * 190.0 - climb_v * 21.0) * h
		climb += climb_v * h
		left_ -= h
	kick = maxf(0.0, kick - delta * (4.0 + 4.0 * kick) / pow(_heft, 1.6))
	look.x = clampf(look.x, -28.0, 28.0)
	look.y = clampf(look.y, -30.0, 24.0)
	var want := 1.0 if ads_on and action.is_empty() and not (drill != null and drill.rec.get("hip_only", false)) else 0.0
	var speed := 1000.0 / clampf(150.0 + 5.0 * (100.0 - float(gun_stats.get("handling", 60.0))), 120.0, 900.0) / _ads_mult
	var saw := night_vision()
	ads = move_toward(ads, want, delta * speed)
	if night_vision() != saw:
		_relight()
	_flash_left -= delta
	_flash_frames -= 1
	if _flash.visible and _flash_left <= 0.0 and _flash_frames <= 0:       # seen for two frames at least
		_flash.visible = false
		_flash_light.light_energy = 0.0
	for p in _puffs:
		p["t"] += delta
		p["node"].scale = Vector3.ONE * (1.0 + p["t"] * 2.5)
		p["mat"].albedo_color.a = maxf(0.0, 0.5 - p["t"] * 0.7)
		if p["t"] > 0.75:
			p["node"].queue_free()
	_puffs = _puffs.filter(func(p): return p["t"] <= 0.75)

## How far the hands wander, in degrees. Steady builds and a rested eye wander less.
func _sway() -> Vector2:
	var s := lerpf(0.20, 0.03, float(gun_stats.get("steadiness", 50.0)) / 100.0) * lerpf(1.6, 1.0, ads) * lerpf(1.0, 0.22 if _has["bipod"] else 0.4, rest)
	if _ads_since >= 0.0 and _clock - _ads_since < 2.2:      # a held breath: the first two seconds on the sights
		s *= 1.0 - 0.9 * minf(tricks.breath, 1.0)
	return Vector2(sin(_clock * 1.13) + 0.5 * sin(_clock * 2.31 + 1.0), 0.8 * sin(_clock * 1.67 + 0.6) + 0.4 * sin(_clock * 2.9)) * s

func scoped() -> bool:
	return sight.get("zoom", 1.0) >= 1.9

func zoom_now() -> float:
	return lerpf(1.0, clampf(float(sight.get("zoom", 1.0)), 1.0, 12.0) if scoped() else 1.5, smoothstep(0.55, 1.0, ads))

func aim() -> Vector2:
	return look + climb + _sway()

func _place_gun(delta: float) -> void:
	var a := aim()
	cam.position = eye()
	cam.rotation_degrees = Vector3(a.y, -a.x, 0)
	var tall := hud.size.y > hud.size.x
	var wide := 74.0 if tall else 40.0 if hud.touch_screen() else 48.0      # sideways a phone is not high: closer, or the target is lost
	cam.fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(wide) * 0.5) / zoom_now()))
	# from the hip: the grip low on the right. On the sights: the eye behind the glass.
	var grip: Vector3 = Vector3(-0.06, -0.06, 0)
	var g: Node3D = bench._part_nodes.get("grip")
	if g != null and gun.is_ancestor_of(g):
		grip = gun.global_transform.affine_inverse() * g.global_position
	var turn := Basis(Vector3.UP, PI * 0.5)
	var hip := Vector3(0.085 if tall else 0.13, -0.17, -0.30 if tall else -0.42) - turn * grip
	var short: bool = build.root["children"].get("stock", {}).get("id", "stk_forearm_cuff") == "stk_forearm_cuff"      # a cuff holds the arm, not the shoulder
	var line := Basis.from_euler(sight.get("turn", Vector3.ZERO))
	var eye := Vector3(0, 0, -0.42 if short else -0.13) - line * turn * Vector3(sight["eye"])
	var e := smoothstep(0.0, 1.0, ads)
	var at := hip.lerp(eye, e)
	var tilt := Vector3.ZERO
	at += Vector3(0, kick * 0.004, kick * lerpf(0.05, 0.03, e)) * _heft
	tilt.x += kick * lerpf(0.055, 0.012, e) * _heft * _heft
	tilt += Vector3(sight.get("turn", Vector3.ZERO)) * e
	var held_so := tilt
	at += Vector3(sin(_clock * 1.3) * 0.0015, sin(_clock * 2.1) * 0.002, 0) * (1.0 - e)
	var anim := 0.0
	if _cycle_t >= 0.0:
		_cycle_t += delta / _cycle_time
		anim = clampf(_cycle_t, 0.0, 1.0)
		if _racked < 2 and anim >= [0.28, 0.62][_racked]:       # heard when it is seen: back, and home again
			_racked += 1
			sfx.play("mag" if _racked == 1 else "click", -9.0 if _racked == 1 else -5.0, 1.5 if _racked == 1 else 0.7)
		if _cycle_t >= 1.0:
			_cycle_t = -1.0
			anim = 0.0
	if mode == "manual" and _cycle_t >= 0.0:                 # tipped over a little while the action is worked
		var w := sin(PI * anim) * (1.0 - e * 0.6)
		tilt += Vector3(0.03, 0.05, 0.16) * w
		at += Vector3(-0.015, 0.012, 0.0) * w
	var bad := jammed_unit()
	_show_stuck(bad if action.get("name", "") != "clear" or action["t"] < action["time"] * 0.3 else null)
	if _cycle_t < 0.0 and not units.is_empty():
		if bad != null and bad.state["stop"] != "no_fire":
			anim = 0.5
		elif bad == null and mode != "manual" and units[0].rounds() == 0 and not units[0].layout in ["revolver", "break_action"]:
			anim = 0.5                      # the action stays open on an empty magazine
	if not action.is_empty():
		var f: float = clampf(action["t"] / maxf(action["time"], 0.01), 0.0, 1.0)
		_lift = move_toward(_lift, 1.0 if f < 0.82 or _more_to_load() else 0.0, delta / maxf(action["time"] * 0.18, 0.12))
		var up := smoothstep(0.0, 1.0, _lift)
		tilt += Vector3(0.25, 0.35, 0.45) * up
		at += Vector3(-0.05, 0.10, -0.12) * up        # up where the hands can be seen
		if action["name"] == "load":
			tilt *= 0.7
			at.y += sin(PI * f) * 0.006
		elif action["name"] == "reload":
			_move_feed(f)
			if f > 0.84:
				anim = 0.0 if units[0].state["chamber"] != 0 or _by_hand() > 0 else 1.0 - (f - 0.84) / 0.16 if mode == "manual" else lerpf(0.5, 1.0, smoothstep(0.85, 0.93, f))
		elif action["name"] == "clear":
			var dud: bool = bad != null and bad.state["stop"] == "no_fire"
			anim = 0.5 * absf(sin(PI * 2.0 * f) if dud else cos(PI * 1.5 * f))       # from where the stoppage left it, and shut at the end
	elif _lift > 0.0:                           # let go of halfway: down from where it was
		_lift = move_toward(_lift, 0.0, delta / 0.2)
		tilt += Vector3(0.25, 0.35, 0.45) * smoothstep(0.0, 1.0, _lift)
		at += Vector3(-0.05, 0.10, -0.12) * smoothstep(0.0, 1.0, _lift)
	rig.transform = Transform3D(Basis.from_euler(tilt), at)
	_swing = Basis.from_euler(tilt - held_so)
	_open_sight(ads > 0.6 and not scoped())
	gun.visible = not ((scoped() or sight.get("gone", false)) and ads > 0.93)
	hands.visible = gun.visible
	bench.anim_t = anim
	bench._apply_animation(_still)
	hands.pose(delta, action.get("name", ""), clampf(action["t"] / maxf(action["time"], 0.01), 0.0, 1.0) if not action.is_empty() else 0.0, _cycle_t >= 0.0 and mode == "manual", _by_hand() if action.get("name", "") == "reload" else 0, not units.is_empty() and int(units[0].state["chamber"]) == 0)

## Another round goes in after this one: the gun stays up.
func _more_to_load() -> bool:
	return action.get("name", "") == "load" and not _stop_loading and units.any(func(u): return u.loose() and u.missing() > 1)

## The old feed goes down and out, the new one comes up and in.
func _move_feed(f: float) -> void:
	var out := smoothstep(0.14, 0.36, f) * (1.0 - smoothstep(0.44, 0.64, f))
	for i in unit_info.size():
		var n: Node3D = unit_info[i]["feed"]
		if n == null or not is_instance_valid(n) or units[i].loose() or units[i].layout in ["revolver", "break_action"]:
			continue
		var rest: Transform3D = unit_info[i]["feed_rest"]
		n.transform = Transform3D(rest.basis * Basis(Vector3.BACK, -out * 0.35), rest.origin + Vector3(-0.03, -0.32, 0) * out)

# ---------------------------------------------------------------- input

func turn(px: Vector2) -> void:
	if picking or fun_open or not ammo.is_empty() or drill != null and drill.phase == "done":
		return
	var k: float = 0.11 / zoom_now() * (1.0 if hud.touch_screen() else 0.6)
	tricks.grip()
	var by := Vector2(px.x, -px.y) * k
	look += by * tricks.snap(by)

func _press(id: String) -> void:
	tricks.grip()
	if id.begins_with("drill:"):
		start_drill(RangeDrill.all()[int(id.get_slice(":", 1))])
		return
	if id.begins_with("ammo:") and not ammo.is_empty():
		load_with(ammo[int(id.get_slice(":", 1))])
		return
	if id.begins_with("fun:") and fun_open:
		var on := fun.duplicate()
		if not on.erase(id.get_slice(":", 1)):
			on[id.get_slice(":", 1)] = true
		_set_fun(on)
		return
	if fun_open and not id in ["fun", "bench"]:
		return
	if not ammo.is_empty() and not id in ["ammo", "more", "bench"]:
		return
	if drill != null and id in ["target", "distance", "clean", "lights", "ammo"] or drill != null and id == "link" and drill.rec.get("one_bullet", false) \
			or picking and id != "drills" and id != "bench":
		return
	match id:
		"drills": pick_drill(not picking)
		"ammo": pick_ammo(ammo.is_empty())
		"fun":
			fun_open = not fun_open and drill == null and not picking
			release_fire(true)
			_free_mouse(fun_open)
		"more": ammo_page += 1
		"again":
			if drill != null:
				start_drill(drill.rec)
		"stop": stop_drill()
		"fire": press_fire()
		"aim": ads_on = not ads_on and action.is_empty()
		"reload": press_reload()
		"mode": next_mode()
		"lane": press_lane()
		"link": next_link()
		"clean": press_clean()
		"lights": set_lights(LIGHTS[(LIGHTS.find(lights) + 1) % LIGHTS.size()])
		"rest": resting = not resting
		"toy": toys.use()
		"glow":
			glow.held = glow.squeezed()              # a pressure switch: for as long as the finger stays
			_squeezed_at = _clock
			if not glow.held:
				next_glow()
		"distance": next_distance()
		"target": next_target()
		"bench": leave()

## The light button comes up. With a pressure switch on the gun a quick tap turns the rest on and off.
func _let_go() -> void:
	if glow.held and _clock - _squeezed_at < 0.25:
		next_glow()
	glow.held = false

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		release_fire(true)
		glow.held = false
		_burst_left = 0
		_touches.clear()

func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			var z := hud.zone_at(ev.position)
			_touches[ev.index] = z if z != "" else "look"
			if z == "ammo" and ammo.is_empty():       # the box lies where a thumb aims: it opens on a tap, not on a drag
				_touches[ev.index] = "look"
				_tap = {"finger": ev.index, "at": ev.position}
			elif z != "":
				_press(z)
		else:
			if _tap.get("finger", -1) == ev.index:
				_tap = {}
				_press("ammo")
			if _touches.get(ev.index, "") == "fire":
				release_fire()
			elif _touches.get(ev.index, "") == "glow":
				_let_go()
			_touches.erase(ev.index)
		get_viewport().set_input_as_handled()
	elif ev is InputEventScreenDrag:
		if _tap.get("finger", -1) == ev.index and ev.position.distance_to(_tap["at"]) > 12.0:
			_tap = {}
		if _touches.get(ev.index, "") in ["look", "fire"]:        # the thumb on Fire can steer as well
			turn(ev.relative)
		get_viewport().set_input_as_handled()
	elif (ev is InputEventMouseMotion or ev is InputEventMouseButton) and ev.device == InputEvent.DEVICE_ID_EMULATION:
		get_viewport().set_input_as_handled()
	elif ev is InputEventMouseMotion:
		turn(ev.relative)
	elif ev is InputEventMouseButton:
		var z := hud.zone_at(ev.position) if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED else ""
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if not ev.pressed:
				release_fire()
				if _mouse_on == "glow":
					_let_go()
				_mouse_on = ""
			elif z != "":
				_mouse_on = z
				_press(z)
			else:
				press_fire()
		elif ev.button_index == MOUSE_BUTTON_RIGHT:
			ads_on = ev.pressed and action.is_empty()
	elif ev is InputEventKey and not ev.echo:
		if ev.keycode == KEY_SPACE:
			if ev.pressed: press_fire()
			else: release_fire()
		elif ev.keycode == KEY_E and not ev.pressed:
			_let_go()
		elif ev.pressed:
			match ev.keycode:
				KEY_R: _press("reload")
				KEY_V: _press("mode")
				KEY_S: _press("lane")
				KEY_X: _press("link")
				KEY_C: _press("clean")
				KEY_T: _press("target")
				KEY_D: _press("distance")
				KEY_F: _press("aim")
				KEY_L: _press("lights")
				KEY_Z: _press("rest")
				KEY_N: _press("ammo")
				KEY_U: _press("fun")
				KEY_E: _press("glow")
				KEY_Q: _press("toy")
				KEY_G: _press("stop" if drill != null else "drills")
				KEY_ENTER, KEY_KP_ENTER:
					if drill != null and drill.phase == "done":
						_press("again")
				KEY_ESCAPE when fun_open: _press("fun")
				KEY_ESCAPE when not ammo.is_empty(): _press("ammo")
				KEY_ESCAPE when picking or drill != null: _press("stop" if drill != null else "drills")
				KEY_B, KEY_TAB, KEY_ESCAPE: _press("bench")
