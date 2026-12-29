class_name Words
extends RefCounted
## The data speaks in ids ("recoil_v", "fam:pistol", {"stance": "prone"}); this says them in plain words for the player.

const STATS := {
	"damage": "Damage", "fire_rate": "Fire rate", "velocity": "Velocity", "spread": "Spread", "recoil_v": "Recoil",
	"recoil_h": "Side recoil", "range": "Range", "penetration": "Penetration", "noise": "Noise", "heat_gain": "Heat per shot",
	"durability": "Durability", "reliability": "Reliability", "magazine_size": "Capacity", "reload_time": "Reload time",
	"weight": "Weight", "handling": "Handling", "steadiness": "Steadiness", "complexity": "Complexity", "price": "Price",
}
const UNITS := {"fire_rate": " rpm", "velocity": " m/s", "spread": " mrad", "reload_time": " s", "weight": " kg"}
const _DIGITS := {"spread": 1, "reload_time": 1, "weight": 2}

const FAMILIES := {"rim": "Rimfire", "pistol": "Pistol", "smg": "Submachine gun", "inter": "Rifle", "full": "Full-power rifle", "mag": "Magnum", "shot": "Shotgun",
	"special": "Special"}

static func stat(id: String) -> String:
	return STATS.get(id, plain(id))

static func plain(id: String) -> String:
	return id.replace("_", " ").replace(":", " ")

## A change with its sign and no trailing zeros: +3, -7.5 (GDScript has no %g).
static func signed(v: float) -> String:
	return ("+" if v >= 0.0 else "") + number(v)

static func number(v: float) -> String:
	return String.num(v, 2).trim_suffix(".0")

## A stat as it stands on the whole gun: "780 m/s".
static func value(id: String, v: float) -> String:
	return String.num(v, _DIGITS.get(id, 0)).trim_suffix(".0") + UNITS.get(id, "")

static func good(id: String, change: float) -> bool:
	return (change > 0.0) == (PartDB.stats_def.get(id, {}).get("good", "up") == "up")

# ---------------------------------------------------------------- tags

const _TAGS := {
	"belt_cover": "a belt cover", "top_cover": "a top cover", "tube_under": "a tube under the barrel", "tube_side": "a side tube",
	"tube_stock": "a tube in the stock", "clip_bridge": "a clip guide", "optic_unity": "a red dot or 1x optic",
	"stock_mount": "a stock mount", "buf_tube": "a buffer tube", "bipod_ready": "a bipod mount", "precision": "a precision receiver",
	"mounted": "a mounted gun", "hammer_fired": "a hammer", "heat_gauge": "a heat gauge", "rail_fwd": "a forward rail",
	"heavy_bullet": "a heavy bullet load", "mag_rail_slot": "a rail on the magazine", "rk_scope": "a scope", "rk_long": "a long-range scope",
	"rk_closevar": "a close-range variable optic", "rk_dot": "a red dot", "rk_thermal": "a thermal optic",
	"cat:safety": "a safety", "cat:trigger_group": "a trigger group", "cat:stock": "a stock", "feed:enbloc": "a clip feed",
	"feed:internal": "an internal magazine", "feed:break": "a break action", "feed:cluster": "a barrel cluster",
	"fam:rim": "rimfire ammo", "fam:inter": "rifle ammo", "fam:full": "full-power ammo", "fam:shot": "shotgun ammo",
	"fam:pistol": "pistol ammo", "fam:mag": "magnum ammo", "layout:bullpup": "a bullpup layout",
	"mode:auto": "full auto", "mode:semi": "semi auto", "mode:burst": "a burst mode",
	"rail_under": "a rail underneath", "rail_any": "a rail", "rail_top": "a top rail", "fu_bay": "room for a second barrel",
	"cheek_slot": "room for a cheek rest", "muzzle_mount": "a mount at the muzzle", "speedloader_slot": "room for a speedloader",
	"barrel_nut": "a barrel nut", "scope_tube": "a tube scope", "reticle_slot": "a swappable reticle", "dual_ammo": "a two-ammo barrel",
	"fold_hinge": "a folding hinge", "cycle:manual": "an action worked by hand", "cycle:gas": "a gas action",
	"multi_unit": "a frame of several barrels", "cat:handguard": "a handguard", "cat:muzzle_device": "a muzzle device",
	"cat:foregrip": "a foregrip", "cat:cheek_rest": "a cheek rest", "long_barrel": "a long barrel", "mid_barrel": "a mid-length barrel",
	"short_barrel": "a short barrel", "barrel:short": "a short barrel", "heavy_barrel": "a heavy barrel", "optic_glass": "a glass optic",
	"choke_thread": "a choke thread", "muzzle_devices": "muzzle devices", "ambi_controls": "controls on both sides",
	"shuttle": "another swap shuttle", "light_frame": "a light frame", "thr_s": "the small muzzle thread", "thr_m": "the medium muzzle thread",
	"free_float": "a free-floating handguard", "suppressor_ready": "a quick-fit suppressor mount", "suppressor": "a suppressor",
	"compact_state": "a folded stock", "cheap": "budget ammo", "cheek_low": "a low cheek rest", "electronic": "an electronic add-on",
	"load:match": "match ammo", "glow_front": "a glowing front sight", "notch_rear": "a notch rear sight",
	"aperture_rear": "a ring rear sight", "heavy_optic": "a heavy optic", "match_trigger": "a match trigger",
	"ring_pairing": "a matching ring sight", "own_well": "a magazine made for this receiver", "well_r": "a rifle-size mag well",
	"well_s": "a small mag well",
}

## A tag as a thing: "a gas action", "a pistol receiver".
static func tag(t: String) -> String:
	if _TAGS.has(t):
		return _TAGS[t]
	if t.begins_with("chain:"):
		return "another %s" % PartDB.get_part(t.get_slice(":", 1)).get("name", "one like it")
	var v := plain(t.get_slice(":", 1) if t.contains(":") else t.trim_suffix("_class"))
	if t.begins_with("class:") or t.ends_with("_class"):
		return "%s %s receiver" % ["an" if v in ["smg", "exotic"] else "a", {"smg": "SMG", "dmr": "DMR", "pdw": "PDW", "bolt": "bolt-action"}.get(v, v)]
	if t.begins_with("cycle:"):
		return "a %s action" % v
	if t.begins_with("feed:"):
		return "a %s feed" % v
	return v

const _SCOPE := {"host": "on the part it goes on", "build": "on this gun", "fire_unit": "with this barrel", "ancestors": "behind it",
	"self": "", "children": "on it", "subtree": "on it"}

static func entry_tag(e) -> String:
	return e["tag"] if e is Dictionary else String(e)

## Why a part does not go in, from the validator's own wording ("Needs cycle:lever (host)").
static func reason(text: String) -> String:
	var who := ""
	var rest := text
	if text.contains(": "):                    # the audit names the part first
		who = text.get_slice(": ", 0) + ": "
		rest = text.substr(who.length())
	var m := RegEx.create_from_string("^Needs (.+) \\((\\w+)\\)$").search(rest)
	if m != null and _SCOPE.has(m.get_string(2)):
		return who + ("Needs %s %s" % [" or ".join(Array(m.get_string(1).split(" or ")).map(tag)), _SCOPE[m.get_string(2)]]).strip_edges()
	m = RegEx.create_from_string("^Blocked by (.+) \\(([\\w:]+)\\)$").search(rest)
	if m != null:
		var by := m.get_string(1)
		return who + ("Won't go together with %s" % tag(m.get_string(2)) if by == who.trim_suffix(": ") else "%s won't go together with %s" % [by, tag(m.get_string(2))])
	if rest.begins_with("Wrong kind of part"):
		return who + "Wrong kind of part for this slot"
	if rest.begins_with("Does not fit this connector"):
		return who + "Its connector is a different size"
	return text

# ---------------------------------------------------------------- conditions

const _STATES := {
	"ads_s=<=": "in the first %s s on the sights", "ads_s=>=": "after %s s on the sights", "action=half_charge": "after a half charge",
	"attach_mass_kg=>": "with over %s kg of add-ons", "backdrop=busy": "against a busy background", "backup_deployed=true": "with the backup sight up",
	"battery=dead": "with a dead battery", "beat_gap_s=<=": "when you fire on the beat", "beat_shots==": "every %s shots on the beat",
	"braced=true": "when braced", "braced=false": "when not braced", "burst_chain=>=": "after %s bursts in a row",
	"cal_family=mag": "with magnum ammo", "cam_family_match=false": "with ammo it is not set for", "charged=true": "when charged",
	"cocked=false": "when not cocked", "cover=light": "through light cover", "cover_rest=true": "when rested on cover",
	"deployed=true": "when deployed", "dual_wield=true": "with one in each hand", "event=drop_hard": "after a hard drop",
	"first_after=pause": "on the first shot after a pause", "first_after=pump": "on the first shot after a pump",
	"first_after=reload": "on the first shot after a reload", "fold=folded": "when folded", "foul_band=!=": "when dirty",
	"hands=one": "in one hand", "hands=shouldered": "when shouldered", "hands=two": "in two hands", "heat=>=": "above %s heat",
	"heat=<": "below %s heat", "hip=true": "from the hip", "hit_class=barrier": "against barriers", "hit_class=target": "on a target hit",
	"hit_streak=>=": "after %s hits in a row", "indoors=true": "indoors", "jammed=true": "when jammed",
	"ladder_match=true": "with the ladder set to the range", "lamp=true": "with its light on", "ir_lamp=true": "under infrared light", "light_level=day": "by day", "light_level=dim": "in dim light",
	"light_level=dusk": "at dusk", "light_level=night": "at night", "link=both": "when both barrels fire together",
	"linked_fire=true": "when both barrels fire together", "load_power=hot": "with hot loads", "load_power=hush": "with quiet loads",
	"mag_fill=>=": "while the magazine is over %s%% full", "mag_fill=<": "while the magazine is under %s%% full",
	"mode=auto": "in full auto", "mode=burst": "in bursts", "mode=semi": "in semi auto", "moving=true": "on the move",
	"nv=true": "with night vision", "part_reloads=>=": "from reload %s on", "part_shots=>=": "from shot %s on",
	"part_shots=<=": "for its first %s shots", "pinged=true": "after a ping", "polarity_match=true": "with the right polarity",
	"rail_attachments=>=": "with %s or more rail add-ons", "range_band=close": "up close", "range_band=mid": "at middle range",
	"range_band=long": "at long range", "range_m=<=": "within %s m", "range_marked=true": "on a marked range",
	"ranged=true": "after ranging", "seated=partial": "when not fully seated", "shot_even=true": "on every second shot",
	"shot_in_string==": "on shot %s of a string", "shot_in_string=>=": "from shot %s of a string", "shot_in_string=<=": "for the first %s shots of a string",
	"sight=iron": "on iron sights", "since_shot_s=<": "within %s s of the last shot", "smoke=true": "through smoke",
	"stance=crouch": "when crouched", "stance=prone": "when prone", "still_s=>=": "after standing still for %s s",
	"string_s=>=": "after %s s of firing", "target=armored": "against armor", "target_held_s=>=": "after %s s on one target",
	"target_marked=true": "on marked targets", "target_moving=away": "on targets moving away", "target_moving=true": "on moving targets",
	"target_size=large": "on large targets", "target_switch=true": "right after switching targets", "terrain=foliage": "in foliage",
	"turning_fast=true": "when turning fast", "varied_background=true": "against a mixed background", "wall_hold_s=>=": "after a held trigger wall",
	"warm_s=>=": "after %s s of warming up", "warm_s=<": "in the first %s s", "weather=cold": "in the cold", "weather=dirt": "in dirt",
	"weather=wet": "in the wet", "zoom=>=": "at %sx or more", "zoom=<=": "at %sx or less", "zoom=<": "under %sx", "zoom_changed=true": "right after a zoom change",
	"stance=!=crouch": "when not crouched", "range_band=!=long": "short of long range", "range_band=!=close": "beyond close range",
	"range_band=!=mid": "away from middle range",
}
const _OPS := {"gte": ">=", "lte": "<=", "gt": ">", "lt": "<", "eq": "=", "ne": "!="}

## The catalog puts this part's special effect off, and nothing here makes up for it.
static func later(rec: Dictionary) -> bool:
	return rec["id"] in RangeTricks.IDLE or rec.get("deferred", []).any(func(d): return String(d).begins_with("deferred:")) and not rec["id"] in RangeTricks.WORKS

static func later_note(rec: Dictionary) -> String:
	if not later(rec):
		return ""
	return "  [color=#889](%s in the game yet)[/color]" % ("only partly" if rec["id"] in RangeTricks.PARTLY else "not")

## A modifier's runtime condition: "when shouldered", "from shot 4 of a string".
static func state(s: Dictionary) -> String:
	var out := []
	for k in s:
		var v = s[k]
		if v is Dictionary:
			for op in v:
				var x = v[op]
				var num := number(float(x) * (100.0 if k == "mag_fill" else 1.0)) if x is float or x is int else ""
				if op == "gte" and num == "0.99" or k == "mag_fill" and num == "99":
					out.append("with a full magazine")
					continue
				var t: String = _STATES.get("%s=%s%s" % [k, _OPS.get(op, op), x if num == "" else ""], _STATES.get("%s=%s" % [k, _OPS.get(op, op)], ""))
				if t == "":
					t = "%s %s %s" % [plain(k), _OPS.get(op, op), num if num != "" else plain(str(x))]
				elif t.contains("%s"):
					t = t % num
					if num == "1":
						t = t.replace("1 bursts", "a burst").replace("1 hits in a row", "a hit").replace("first 1 shots", "first shot")
				out.append(t.replace("%%", "%"))
		else:
			var w := str(v).trim_suffix("`")
			out.append(_STATES.get("%s=%s" % [k, w], "%s %s" % [plain(k), plain(w)]))
	return ", ".join(out)

## A modifier's build condition: "with a suppressor", "without rifle ammo".
static func when(w) -> String:
	if not (w is Dictionary):
		return ""
	var out := []
	for pair in [["has", "with %s", " and "], ["any", "with %s", " or "], ["none", "without %s", " or "]]:
		var l = w.get(pair[0], [])
		if l is String:
			l = [l]
		if not l.is_empty():
			out.append(pair[1] % pair[2].join(l.map(func(t): return tag(t))))
	if out.size() == 1 and out[0].ends_with(" a mounted gun"):
		return "when mounted" if out[0].begins_with("with ") else "when not mounted"
	return ", ".join(out)

## One modifier as a line: "Recoil -20%  when shouldered".
static func modifier(m: Dictionary) -> String:
	var v := float(m.get("value", 0.0))
	var t: String
	match m["op"]:
		"add": t = "%s %s" % [stat(m["stat"]), signed(v)]
		"mul_pct": t = "%s %s%%" % [stat(m["stat"]), signed(v)]
		"set": t = "%s %s" % [stat(m["stat"]), number(v)]
		_: t = "%s kept in bounds" % stat(m["stat"])
	if m.has("when"):
		t += "  " + when(m["when"])
	if m.has("state"):
		t += "  " + state(m["state"])
	return t

static var _wanted := {}

## The tags other parts ask for or react to, out of everything this part carries.
static func wanted_tags(rec: Dictionary) -> Array:
	if _wanted.is_empty():
		for p in PartDB.parts.values():
			for e in p.get("requires", []) + p.get("requires_any", []):
				_wanted[entry_tag(e)] = true
			for m in p.get("modifiers", []):
				if m.get("when") is Dictionary:
					for k in ["has", "any"]:
						var l = m["when"].get(k, [])
						for t in ([l] if l is String else l):
							_wanted[t] = true
	return rec.get("tags", []).filter(func(t): return _wanted.has(t) and _TAGS.has(t))
