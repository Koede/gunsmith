class_name GunCycle
extends RefCounted
## One fire unit while it is being fired (handoff features 08 and 09, first cut): what is in the chamber and the magazine,
## heat, fouling, and stoppages. A stoppage never comes from a bare roll: every step of the cycle has a margin that the gun's
## reliability sets and that dirt, heat and a weak load eat into; when it runs out the step fails, and `causes` says why.
## Pure rules, no scene access. The state lives in the build (node["state"]), so it is still there after a trip to the bench.

const MAX_HEAT := 100.0
const HOT := 70.0
const CRITICAL := 90.0
## Points a step starts with on a clean gun of ordinary reliability (78). Numbers are ours, see docs/BUILD_NOTES.md "Range".
const MARGIN := {"pin": 62.0, "eject": 40.0, "feed": 44.0, "gas": 46.0}
const PASS := 10.0
const JITTER := 14.0
const STOPPAGES := {
	"no_fire": {"name": "Light strike", "clear": "Tap and rack", "time": 1.2, "says": "The round did not go off"},
	"fail_to_feed": {"name": "Failure to feed", "clear": "Tap and rack", "time": 1.2, "says": "The next round is stuck on its way in"},
	"stovepipe": {"name": "Stovepipe", "clear": "Sweep and rack", "time": 1.6, "says": "An empty case is caught in the port"},
	"double_feed": {"name": "Double feed", "clear": "Strip, rack, reseat", "time": 3.6, "says": "Two rounds are fighting for the chamber"},
	"short_stroke": {"name": "Short stroke", "clear": "Rack", "time": 1.2, "says": "The action did not travel all the way"},
}

var path: Array = []                    # where it sits in the build
var unit: Dictionary                    # the fire unit's node in the build
var stats: Dictionary
var state: Dictionary                   # chamber, mag, heat, foul, shots, stop, causes
var cycle := "gas"                      # gas, blowback, recoil, manual, pump, lever
var layout := "conventional"
var capacity := 1
var power := 1.0
var pellets := 1
var suppressed := false
var flash := 1.0                        # size of the muzzle flash, by what is on the end of the barrel
var rng := RandomNumberGenerator.new()
# what single parts do to stoppages and heat (their `malf`, `physics` and `handling` numbers), 1 or 0 when none does
var stop_mult := 1.0
var misfire_mult := 1.0
var dirt_mult := 1.0
var clear_mult := 1.0
var cool_mult := 1.0                    # how much faster it cools
var bleed_shot := 0.0                   # heat and dirt that go away by themselves
var bleed_s := 0.0
var foul_s := 0.0
var next_round := false                 # a dud is simply left behind: a revolver, and rotary magazines
var kicks_clear := false                # a standing case is thrown out by itself
var free_clears := 0                    # stoppages cleared at once for each magazine
var free_left := 0
var pace := 1.0                         # time of one cycle against the usual
var clear_s := 0.0                      # a fixed time to clear, when a part gives one
var since := 99.0                       # seconds since the last shot
var lanes := false                      # half of its rounds are in a second lane: `capacity` is what one lane holds
var burst_pause := 0.25                 # seconds from the end of a burst until the next can start

static func for_unit(build: Build, info: Dictionary) -> GunCycle:
	var c := GunCycle.new()
	c.path = info["path"]
	c.unit = build.node_at(c.path)
	c.stats = info["stats"]
	var tags := PartDB.tags_of(build.root["id"])
	for t in tags:
		if String(t).begins_with("cycle:"):
			var v := String(t).get_slice(":", 1)
			if v != "manual" or c.cycle == "gas":
				c.cycle = v
		elif String(t).begins_with("layout:"):
			c.layout = String(t).get_slice(":", 1)
	c.capacity = maxi(1, int(c.stats.get("magazine_size", 1)))
	c.lanes = not AmmoLanes.holder(build, c.unit).is_empty()
	if c.lanes:
		c.capacity = maxi(1, c.capacity / 2)
	c.loaded_with(info["caliber"], info["load"])
	var inside := {}
	Validator._subtree_tags(c.unit, -1, inside)
	c.suppressed = inside.has("suppressor")
	build.walk(func(n, _p): c.flash *= float(PartDB.get_part(n["id"]).get("physics", {}).get("flash_scale", 1.0)), c.unit)
	c.flash = clampf(c.flash, 0.1, 2.0)
	var pauses := 1.0
	var others := []                        # parts of the other barrels are no business of this one
	for o in build.fire_units():
		if o["node"]["uid"] != c.unit["uid"]:
			others.append(o["node"]["uid"])
	for n in parts_for(build, others):
		var rec := PartDB.get_part(n["id"])
		var malf: Dictionary = rec.get("malf", {})
		var phys: Dictionary = rec.get("physics", {})
		c.kicks_clear = c.kicks_clear or malf.get("auto_clear_stovepipe", false)
		c.free_clears += int(malf.get("free_clears_per_mag", 0))
		c.clear_s = float(rec.get("handling", {}).get("clear_time_s", c.clear_s))
		c.next_round = c.next_round or n["id"] == "mag_internal_rotary"
		c.pace *= 1.0 + float(rec.get("cycle", {}).get("cycle_time_pct", 0.0)) * 0.01
		c.burst_pause = float(rec.get("cycle", {}).get("burst_pause_s", c.burst_pause))
		pauses *= 1.0 + float(rec.get("cycle", {}).get("burst_pause_pct", 0.0)) * 0.01
		if n["id"] == "mag_dual_helix_spindle":      # the second helix keeps feeding
			c.clear_s = 0.5
		c.stop_mult *= float(malf.get("stoppage_mult", 1.0))
		c.misfire_mult *= float(malf.get("misfire_mult", 1.0))
		c.dirt_mult *= float(malf.get("dirt_penalty_mult", 1.0))
		c.clear_mult *= 1.0 + float(rec.get("handling", {}).get("clear_time_pct", 0.0)) * 0.01
		c.cool_mult *= 1.0 + float(phys.get("heat_decay_pct", 0.0)) * 0.01
		c.bleed_shot += float(phys.get("heat_bleed_per_shot", 0.0))
		c.bleed_s += float(phys.get("heat_bleed_per_s", 0.0))
		c.foul_s += float(phys.get("foul_decay_per_s", 0.0))
	c.burst_pause *= pauses
	c.next_round = c.next_round or c.layout == "revolver"
	c.free_left = c.free_clears
	var s = c.unit.get("state")
	c.state = s if s is Dictionary else {}
	var fresh := {"chamber": 1, "mag": c.capacity - 1, "heat": 0.0, "foul": 0.0, "shots": 0, "stop": "", "causes": []}
	for k in fresh:
		if not c.state.has(k):
			c.state[k] = fresh[k]
	c.state["mag"] = clampi(int(c.state["mag"]), 0, c.full_mag())
	if c.lanes:
		c.state["other"] = clampi(int(c.state.get("other", c.capacity)), 0, c.full_mag() + 1)
	if c.state.has("at"):                   # it went on cooling on the bench, or while the game was closed
		c._cool(maxf(0.0, Time.get_unix_time_from_system() - float(c.state["at"])))
	if not STOPPAGES.has(c.state["stop"]):
		c.state["stop"] = ""
	c.unit["state"] = c.state
	c.rng.seed = hash(build.root["id"] + str(info["path"])) + int(c.state["shots"]) * 7919
	return c

## All parts that count on this gun, without the barrels in `others` and what hangs on them.
static func parts_for(build: Build, others: Array) -> Array:
	var off := Validator.not_counted(build)
	var out := []
	var todo := [build.root]
	while not todo.is_empty():
		var n: Dictionary = todo.pop_back()
		if n["uid"] in others:
			continue
		if not off.has(n["uid"]):
			out.append(n)
		todo.append_array(n["children"].values())
	return out

## What the kind of round changes in the way the gun cycles.
func loaded_with(cal: String, load: String) -> void:
	power = {"hush": 0.8, "hot": 1.2}.get(PartDB.loads.get(load, {}).get("power", "std"), 1.0)
	pellets = pellets_of(cal, load)

## Shot loads send a cloud; everything else one bullet.
static func pellets_of(cal: String, load: String) -> int:
	if PartDB.calibers.get(cal, {}).get("caliber_family", "") != "shot":
		return 8 if load in ["load_snake", "load_capsule", "load_mouse"] else 1
	if load in ["load_slug", "load_sleeve", "load_beanbag", "load_doorbreak", "load_net", "load_gas"]:
		return 1
	return {"load_bird": 20, "load_magbird": 20, "load_hbuck": 5, "load_flech": 14, "load_sting": 18, "load_tamed": 10}.get(load, 9)

func self_loading() -> bool:
	return cycle in ["gas", "blowback", "recoil"]

func jammed() -> bool:
	return state["stop"] != ""

func rounds() -> int:
	return int(state["mag"]) + int(state["chamber"])

## Seconds between two shots at the earliest.
func interval() -> float:
	return 60.0 / maxf(float(stats.get("fire_rate", 600.0)), 10.0) * pace

## Margin of a step right now, and what takes points off it: [margin, [[why, points], ...]] biggest first.
func margin(step: String) -> Array:
	var foul := maxf(0.0, float(state["foul"]) - 15.0) / 85.0 * dirt_mult
	var heat: float = state["heat"]
	var off := []
	off.append(["an unreliable build", (78.0 - float(stats.get("reliability", 78.0))) * 0.5])
	off.append(["dirt in the action", foul * (25.0 if step != "pin" else 15.0)])
	if step == "eject":
		off.append(["a hot chamber", 12.0 if heat >= CRITICAL else 6.0 if heat >= HOT else 0.0])
	elif step == "feed":
		off.append(["a magazine filled to the brim", 5.0 if int(state["mag"]) >= capacity - 2 and capacity > 20 else 0.0])
	elif step == "gas":
		off.append(["a weak load", (1.0 - power) * 110.0])
		off.append(["back pressure from the suppressor", -8.0 if suppressed else 0.0])
	var m: float = MARGIN[step]
	for o in off:
		m -= o[1]
	off = off.filter(func(o): return o[1] > 0.5)
	off.sort_custom(func(a, b): return a[1] > b[1])
	return [clampf(m, 0.0, 100.0), off]

## Steps this action has. The player works a bolt, pump or lever by hand, so gas has no part in it; a revolver only strikes.
func steps() -> Array:
	if layout == "revolver" or layout == "break_action":
		return ["pin"]
	return ["pin", "eject", "feed", "gas"] if cycle == "gas" else ["pin", "eject", "feed"]

func step_risk(step: String) -> float:
	return clampf((PASS + JITTER - float(margin(step)[0])) / (2.0 * JITTER), 0.0, 1.0) * _less(step)

func _less(step: String) -> float:
	return clampf(stop_mult * (misfire_mult if step == "pin" else 1.0), 0.0, 1.0)

## The chance that the next shot ends in a stoppage: exactly the odds `pull` plays with.
func forecast() -> float:
	var ok := 1.0
	for s in steps():
		ok *= 1.0 - step_risk(s)
	return 1.0 - ok

func _fails(step: String) -> bool:
	return float(margin(step)[0]) + rng.randf_range(-JITTER, JITTER) < PASS and (_less(step) >= 1.0 or rng.randf() < _less(step))

## Pull the trigger once. Returns {"shot": bool, "stop": id or "", "dry": bool, "empty": no more rounds afterwards}.
func pull() -> Dictionary:
	var out := {"shot": false, "stop": "", "dry": false, "empty": false}
	if jammed():
		out["stop"] = state["stop"]
		return out
	if int(state["chamber"]) == 0:
		out["dry"] = true
		out["empty"] = int(state["mag"]) == 0
		return out
	if _fails("pin"):
		if next_round:                      # the next pull brings up a fresh one
			state["chamber"] = 1 if int(state["mag"]) > 0 else 0
			state["mag"] = maxi(0, int(state["mag"]) - 1)
			out["dud"] = true
			return out
		out["stop"] = _stop("no_fire", "pin")
		return out
	out["shot"] = true
	since = 0.0
	state["shots"] = int(state["shots"]) + 1
	state["chamber"] = 0
	state["heat"] = minf(MAX_HEAT, float(state["heat"]) + float(stats.get("heat_gain", 30.0)) * 0.06 * power)
	state["heat"] = maxf(0.0, float(state["heat"]) - bleed_shot)
	state["foul"] = float(state["foul"]) + 0.45 * lerpf(1.6, 0.85, float(stats.get("durability", 80.0)) / 100.0) * (1.3 if suppressed else 1.0) * (1.0 - float(state["foul"]) / 100.0)
	var st := steps()
	if "gas" in st and _fails("gas"):
		out["stop"] = _stop("short_stroke", "gas")
	elif "eject" in st and _fails("eject"):
		out["stop"] = _stop("double_feed" if int(state["mag"]) > 0 and rng.randf() < 0.25 else "stovepipe", "eject")
	elif int(state["mag"]) > 0:
		state["mag"] = int(state["mag"]) - 1
		if "feed" in st and _fails("feed"):
			state["mag"] = int(state["mag"]) + 1
			out["stop"] = _stop("fail_to_feed", "feed")
		else:
			state["chamber"] = 1
	out["empty"] = rounds() == 0
	return out

func _stop(id: String, step: String) -> String:
	state["stop"] = id
	var why: Array = margin(step)[1]
	var total := 0.0
	for w in why:
		total += w[1]
	state["causes"] = why.slice(0, 3).map(func(w): return [w[0], int(round(w[1] / total * 100.0))]) if total > 0.0 else [["a stiff new magazine", 100]]
	return id

func clear_time() -> float:
	if free_left > 0:
		return 0.15
	if clear_s > 0.0:
		return clear_s
	return float(STOPPAGES.get(state["stop"], {}).get("time", 0.0)) * handling_scale() * clear_mult

## The stoppage is worked out of the gun: the stuck round is lost, the next one goes in.
func clear() -> void:
	if not jammed():
		return
	if state["stop"] in ["no_fire", "double_feed"]:
		state["chamber"] = 0
	state["stop"] = ""
	state["causes"] = []
	if int(state["chamber"]) == 0 and int(state["mag"]) > 0:
		state["mag"] = int(state["mag"]) - 1
		state["chamber"] = 1

func handling_scale() -> float:
	return clampf(1.0 + 0.004 * (50.0 - float(stats.get("handling", 50.0))), 0.7, 1.5)

## An empty gun takes a little longer: the action has to be sent home. For a tube this is the time of one round; a full tube
## takes 2.2 times the gun's reload time, however long it is (feature 09).
func reload_time() -> float:
	var t := float(stats.get("reload_time", 2.4)) * handling_scale()
	if loose():
		return maxf(0.22, t * 2.2 / maxf(full_mag() * (2 if lanes else 1), 1))
	return t * (1.15 if int(state["chamber"]) == 0 else 1.0)

## Tubes are filled round by round, and firing stops it: what is in is in.
func loose() -> bool:
	return PartDB.tags_of(unit["children"].get("feed", {}).get("id", "")).has("feed:tube") or layout in ["pump", "lever"]

func load_one() -> void:
	if int(state["chamber"]) == 0:
		state["chamber"] = 1
	elif int(state["mag"]) < full_mag():
		state["mag"] = int(state["mag"]) + 1
	elif other_short():                      # the lane that feeds comes first
		state["other"] = int(state["other"]) + 1
	if int(state["mag"]) >= full_mag():
		free_left = free_clears

## A cylinder or a breech is chamber and magazine in one; a box gun takes a full magazine on top of the round in the chamber.
func full_mag() -> int:
	return capacity - 1 if layout in ["revolver", "break_action"] or capacity == 1 else capacity

func can_reload() -> bool:
	return not jammed() and missing() > 0

func other_short() -> bool:
	return lanes and int(state["other"]) < capacity

## Rounds that still go in, the second lane included.
func missing() -> int:
	return maxi(0, full_mag() - int(state["mag"])) + 1 - int(state["chamber"]) + (capacity - int(state["other"]) if other_short() else 0)

func reload() -> void:
	free_left = free_clears
	if lanes:
		state["other"] = maxi(capacity, int(state["other"]))
	state["mag"] = full_mag()
	if int(state["chamber"]) == 0:
		state["mag"] = capacity - 1
		state["chamber"] = 1

func clean() -> void:
	state["foul"] = 0.0
	state["heat"] = 0.0

func _cool(seconds: float) -> void:
	state["heat"] = float(state["heat"]) * pow(2.0, -minf(seconds, 9999.0) * cool_mult / 14.0)
	if float(state["heat"]) < 0.5:
		state["heat"] = 0.0

## A hot barrel shoots wider (feature 06 rule 19).
func heat_spread() -> float:
	return 1.30 if float(state["heat"]) >= CRITICAL else 1.18 if float(state["heat"]) >= HOT else 1.0

func tick(delta: float) -> void:
	_cool(delta)
	state["heat"] = maxf(0.0, float(state["heat"]) - (bleed_s * delta if since < 1.0 else 0.0))
	state["at"] = Time.get_unix_time_from_system()
	since += delta
	if kicks_clear and state["stop"] == "stovepipe" and since > 0.3:
		clear()
	if foul_s > 0.0 and since > 5.0:
		state["foul"] = maxf(0.0, float(state["foul"]) - foul_s * delta)

## The ways this gun can fire, simplest first: what the receiver does, replaced by a selector's own list, plus what a trigger adds.
static func modes_of(build: Build) -> Array:
	var modes: Array = PartDB.get_part(build.root["id"]).get("cycle", {}).get("modes", ["semi"]).duplicate()
	var add := []
	for n in build.all_nodes():
		var c: Dictionary = PartDB.get_part(n["id"]).get("cycle", {})
		if PartDB.get_part(n["id"])["category"] == "selector" and c.has("modes"):
			modes = modes + c["modes"]
		add.append_array(c.get("modes_add", []))
	if "manual" in modes:                   # one pull, one shot, whatever hangs on the trigger
		return ["manual"]
	modes = modes + add
	return ["semi", "burst", "auto"].filter(func(m): return m in modes)
