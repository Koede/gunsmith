class_name RangeDrill
extends RefCounted
## One challenge at the range (handoff feature 14, rule 29): a target, a distance, a start state, a limit and three medals.
## The records are in content/base/data/drills.json. This file keeps the clock and the result; the range does the shooting.

const MEDALS := ["Bronze", "Silver", "Gold"]
const READY := 3.0

static var file := "user://drills.json"  # tests point this elsewhere
static var _all: Array = []
static var _best := {}                 # drill id -> {"value", "medal", "gun"}
static var _read := false

var rec: Dictionary
var phase := "ready"                    # ready, run, done
var t := 0.0                            # counts down while getting ready, then up
var value := 0.0                        # seconds, points or hits
var medal := 0                          # 0 none, 1 bronze, 2 silver, 3 gold
var finished := false                   # false when the time ran out on a drill against the clock
var record := false
var beeps := 0

static func all() -> Array:
	if _all.is_empty():
		_all = JSON.parse_string(FileAccess.get_file_as_string(PartDB.CONTENT + "/data/drills.json"))["drills"]
	return _all

static func best(id: String) -> Dictionary:
	if not _read:
		_read = true
		var d = JSON.parse_string(FileAccess.get_file_as_string(file)) if FileAccess.file_exists(file) else null
		if d is Dictionary:
			for r in all():                    # the medal is worked out again: its limits may have changed
				var b = d.get(r["id"])
				if b is Dictionary and (b.get("value") is float or b.get("value") is int) and is_finite(float(b["value"])) and float(b["value"]) > 0.0:
					_best[r["id"]] = {"value": float(b["value"]), "medal": medal_for(r, float(b["value"])), "gun": str(b.get("gun", ""))}
	return _best.get(id, {})

static func medals_won() -> int:
	return all().filter(func(d): return int(best(d["id"]).get("medal", 0)) > 0).size()

func _init(r: Dictionary) -> void:
	rec = r
	t = READY

func timed() -> bool:
	return rec["scoring"] == "time_s"

func shots_left(fired: int) -> int:
	return maxi(0, int(rec["limit"].get("shots", 9999)) - fired)

static func medal_for(r: Dictionary, v: float) -> int:
	var m := 0
	for i in 3:
		if v <= float(r["medals"][i]) if r["scoring"] == "time_s" else v >= float(r["medals"][i]):
			m = i + 1
	return m

## The best medal that can still be had: what the screen shows against the clock.
func within_reach() -> int:
	return medal_for(rec, t)

func finish(v: float, done: bool, gun: String) -> void:
	phase = "done"
	value = v
	finished = done
	medal = medal_for(rec, v) if done else 0
	var old := best(rec["id"])
	record = done and v > 0.0 and (old.is_empty() or (v < float(old["value"]) if timed() else v > float(old["value"])))
	if record:
		_best[rec["id"]] = {"value": v, "medal": medal, "gun": gun}
		var f := FileAccess.open(file, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify(_best))

static func say(r: Dictionary, v: float) -> String:
	match r["scoring"]:
		"time_s": return "%.1f s" % v
		"hits": return "%d of %d hits" % [int(v), int(r["limit"].get("shots", r["limit"].get("count", 10)))]
	return "%d of %d" % [int(v), int(r["limit"]["shots"]) * 10]
