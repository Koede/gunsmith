class_name Validator
extends RefCounted
## The single referee for "does this part go here, and is the build sound?" (handoff feature 02).
## Stages run in the fixed order: slot type, standard (and roles), requires/forbids with scope, caliber chain (soft).
## Every result carries a code and a reason text from content/base/data/reasons.json. Data only: no part ids appear here.

static func reason(key: String, params: Dictionary = {}) -> String:
	var t: String = PartDB.reasons.get(key, key)
	for k in params:
		t = t.replace("{%s}" % k, str(params[k]))
	return t

static func _issue(res: Dictionary, code: String, key: String, params: Dictionary, hard: bool) -> void:
	var text := reason(key, params)
	if hard:
		res["ok"] = false
		res["reasons"].append(text)
		res["codes"].append(code)
	else:
		res["warnings"].append(text)

# ---------------------------------------------------------------- tag scope helpers

static func _parent_map(build: Build) -> Dictionary:
	return build.once("parents", _find_parents.bind(build))

static func _find_parents(build: Build) -> Dictionary:
	var pm := {}
	build.walk(func(n, _p):
		for c in n["children"].values():
			pm[c["uid"]] = n)
	return pm

static func _unit_root(build: Build, pm: Dictionary, node: Dictionary) -> Dictionary:
	# the fire unit that contains `node`, or {} for a part that all units share (a rail, a riser, the stock)
	var cur := node
	while pm.has(cur["uid"]):
		if PartDB.is_unit(PartDB.get_part(cur["id"])):
			return cur
		cur = pm[cur["uid"]]
	return {}

static func _subtree_tags(node: Dictionary, skip_uid: int, into: Dictionary) -> void:
	if node["uid"] == skip_uid:
		return
	for t in PartDB.tags_of(node["id"]):
		into[t] = true
	for c in node["children"].values():
		_subtree_tags(c, skip_uid, into)

static func _scope_tags(build: Build, pm: Dictionary, parent: Dictionary, scope: String, old_uid: int, cand_tags: Dictionary) -> Dictionary:
	var t := {}
	match scope:
		"self":
			return cand_tags
		"host":
			var h := parent
			while PartDB.is_connector(PartDB.get_part(h["id"])) and pm.has(h["uid"]):
				h = pm[h["uid"]]
			for x in PartDB.tags_of(h["id"]):
				t[x] = true
			# a fire-unit bundle is only the frame for one barrel's parts: what hangs on it is hosted by the receiver too
			if PartDB.get_part(h["id"]).get("fits", {}).get("type", "") == "fire_unit" and pm.has(h["uid"]):
				for x in PartDB.tags_of(pm[h["uid"]]["id"]):
					t[x] = true
		"ancestors":
			var cur := parent
			while true:
				var is_conn := PartDB.is_connector(PartDB.get_part(cur["id"]))
				if not is_conn:
					for x in PartDB.tags_of(cur["id"]):
						t[x] = true
				if not pm.has(cur["uid"]):
					break
				cur = pm[cur["uid"]]
		"fire_unit":
			var ur := _unit_root(build, pm, parent)
			if ur.is_empty():
				t = build.tags_without(_find(build, old_uid))
				for u in build.fire_units():
					for x in ammo_tags(build, u["node"]):
						t[x] = true
				return t
			_subtree_tags(ur, old_uid, t)
			for x in ammo_tags(build, ur):
				t[x] = true
		"children", "subtree":
			pass
		_:
			return build.tags_without(_find(build, old_uid))
	return t

## Tags of the round a unit fires right now (glossary 6.5: caliber and load tags count in `fire_unit` scope, D-233).
static func ammo_tags(build: Build, unit: Dictionary) -> Array:
	var out: Array = []
	var cal := active_caliber(build, unit)
	out.append_array(PartDB.calibers.get(cal, {}).get("tags", []))
	out.append_array(PartDB.loads.get(active_load(build, unit), {}).get("tags", []))
	return out

## The round the player chose for this unit if the chain takes it, else the first one that works.
static func active_caliber(build: Build, unit: Dictionary) -> String:
	var ch := unit_chain(build, unit)
	var u: Array = ch["usable"]
	if unit.get("caliber", "") in u:
		return unit["caliber"]
	return u[0] if not u.is_empty() else ""

const CENTERFIRE := ["pistol", "smg", "inter", "full", "mag"]

static func load_suits(load_id: String, fam: String) -> bool:
	var fams: Array = PartDB.loads.get(load_id, {}).get("requires_families", [])
	return fam in fams or "centerfire" in fams and fam in CENTERFIRE

## The load the player chose, as long as it still suits the round.
static func active_load(build: Build, unit: Dictionary) -> String:
	var l: String = unit.get("load", "")
	if l == "":
		return ""
	return l if l in loads_for(build, unit) else ""

## Loads that suit a round: made for its family, and with what they ask for in the barrel (feature 03).
static func loads_for(build: Build, unit: Dictionary) -> Array:
	var cal: Dictionary = PartDB.calibers.get(active_caliber(build, unit), {})
	var fam: String = cal.get("caliber_family", "")
	var out: Array = []
	var tags := {}
	_subtree_tags(unit, -1, tags)
	for x in cal.get("tags", []):
		tags[x] = true
	for id in PartDB.loads:
		var l: Dictionary = PartDB.loads[id]
		if not load_suits(id, fam):
			continue
		var need := String(l.get("needs_text", "")).get_slice("`", 1)
		if need != "" and not tags.has(need):
			continue
		out.append(id)
	return out

## Tags a condition of a seated part may look at (`when` of a modifier, feature 06 rule 9).
static func tags_in_scope(build: Build, pm: Dictionary, node: Dictionary, scope: String, whole: Dictionary) -> Dictionary:
	var t := {}
	match scope:
		"self":
			return PartDB.tags_of(node["id"])
		"host", "ancestors":
			return _scope_tags(build, pm, pm[node["uid"]], scope, -1, {}) if pm.has(node["uid"]) else {}
		"children":
			for c in node["children"].values():
				for x in PartDB.tags_of(c["id"]):
					t[x] = true
				if PartDB.get_part(c["id"]).get("fits", {}).get("standard", "") in PartDB.get_part(build.root["id"]).get("wells", []):
					t["own_well"] = true                # a magazine of the size this receiver was made for
			return t
		"subtree":
			_subtree_tags(node, -1, t)
			return t
		"fire_unit":
			var ur := _unit_root(build, pm, node)
			if not ur.is_empty():
				_subtree_tags(ur, -1, t)
				for x in ammo_tags(build, ur):
					t[x] = true
				return t
	return whole

static func _find(build: Build, uid: int) -> Dictionary:
	if uid < 0:
		return {}
	for n in build.all_nodes():      # not a lambda: those capture locals by value
		if n["uid"] == uid:
			return n
	return {}

static func _norm(entry, default_scope: String) -> Dictionary:
	if entry is Dictionary:
		return {"tag": entry["tag"], "scope": entry.get("scope", default_scope)}
	return {"tag": String(entry), "scope": default_scope}

static func _ancestor_uids(pm: Dictionary, node: Dictionary) -> Dictionary:
	var out := {node["uid"]: true}
	var cur := node
	while pm.has(cur["uid"]):
		cur = pm[cur["uid"]]
		out[cur["uid"]] = true
	return out

# ---------------------------------------------------------------- placement

## Can `part_id` go into `slot` (an entry of PartDB.slots_of) of `parent_node`?
## Returns {"ok", "reasons": [String], "codes": [String], "warnings": [String]}.
static func can_install(build: Build, parent_node: Dictionary, slot: Dictionary, part_id: String, stop_at_first := false) -> Dictionary:
	var res := {"ok": true, "reasons": [], "codes": [], "warnings": []}
	var part := PartDB.get_part(part_id)
	if part.is_empty():
		_issue(res, "MISSING_PART", "missing_part", {}, true)
		return res
	var offer: Dictionary = slot["offer"]
	var fits: Dictionary = part.get("fits", {})
	# 1. slot type
	if fits.get("type", "") != offer["type"]:
		_issue(res, "TYPE_MISMATCH", "type_mismatch", {"need": offer["type"], "have": fits.get("type", "none")}, true)
		return res
	# 2. standard (strict; an adapter part bridges standards by composition)
	var stds: Array = [fits.get("standard", "")]
	stds.append_array(fits.get("also_fits", []))
	var accepted: Array = [offer["standard"]]
	accepted.append_array(offer.get("also_accepts", []))
	var std_ok := false
	for s in stds:
		if s in accepted:
			std_ok = true
	if not std_ok:
		_issue(res, "STD_MISMATCH", "std_mismatch", {"need": offer["standard"], "have": fits.get("standard", "")}, true)
		return res
	var roles: Array = fits.get("roles", [])
	if not roles.is_empty() and not (offer.get("role", "") in roles) and offer.get("role", "") != "rail_lattice":
		_issue(res, "ROLE_MISMATCH", "role_mismatch", {}, true)
		return res
	# 3. requires / forbids with scope
	var old = parent_node["children"].get(slot["key"])
	var old_uid: int = old["uid"] if old != null else -1
	var pm := _parent_map(build)
	var cand_tags := PartDB.tags_of(part_id)
	var def_scope: String = part.get("scope", "build")
	for e in part.get("requires", []):
		var r := _norm(e, def_scope)
		var tags := _scope_tags(build, pm, parent_node, r["scope"], old_uid, cand_tags)
		if not tags.has(r["tag"]):
			_issue(res, "REQUIRES_MISSING", "requires_missing", {"tag": r["tag"], "scope": r["scope"]}, true)
			if stop_at_first:
				return res
	var any: Array = part.get("requires_any", [])
	if not any.is_empty():
		var hit := false
		for e in any:
			var r := _norm(e, def_scope)
			if _scope_tags(build, pm, parent_node, r["scope"], old_uid, cand_tags).has(r["tag"]):
				hit = true
		if not hit:
			_issue(res, "REQUIRES_MISSING", "requires_missing", {"tag": " or ".join(any.map(func(x): return _norm(x, def_scope)["tag"])), "scope": _norm(any[0], def_scope)["scope"]}, true)
	for e in part.get("forbids", []):
		var r := _norm(e, def_scope)
		var tags := _scope_tags(build, pm, parent_node, r["scope"], old_uid, cand_tags)
		if tags.has(r["tag"]):
			_issue(res, "FORBIDDEN_TAG", "forbidden_tag", {"tag": r["tag"], "by_part": part["name"]}, true)
	# installed parts may forbid what this part provides (both ways, 02 rule 5)
	var ancestors := _ancestor_uids(pm, parent_node)
	var skip := {}
	if old != null:
		build._collect(old, skip)
	for n in build.all_nodes():
		if skip.has(n["uid"]):
			continue
		var nrec := PartDB.get_part(n["id"])
		for e in nrec.get("forbids", []):
			var r := _norm(e, nrec.get("scope", "build"))
			if not cand_tags.has(r["tag"]):
				continue
			var applies := false
			match r["scope"]:
				"build":
					applies = true
				"host", "children":
					applies = n["uid"] == parent_node["uid"]
				"subtree":
					applies = ancestors.has(n["uid"])
				"fire_unit":
					var mine: int = _unit_root(build, pm, parent_node).get("uid", -1)
					applies = mine < 0 or mine == _unit_root(build, pm, n).get("uid", mine)
			if applies:
				_issue(res, "FORBIDDEN_TAG", "forbidden_tag", {"tag": r["tag"], "by_part": nrec["name"]}, true)
	# a slot kept for one kind of ammunition takes no frame made for another
	var kept_for: Array = offer.get("families", [])
	if not kept_for.is_empty() and PartDB.is_frame(part):
		if not part["offers"].any(func(o): return o.get("families", []).any(func(f): return f in kept_for)):
			_issue(res, "CALIBER_BLOCKED", "caliber_blocked", {}, true)
	# 5. caliber chain (soft: warn, never block; the barrel stays the final gate at fire time)
	if PartDB.has_ammo_gate(part) or part["category"] == "barrel":
		var warn := _chain_warning(build, parent_node, slot, part_id, old)
		if warn != "":
			res["warnings"].append(warn)
	return res

static func _chain_warning(build: Build, parent: Dictionary, slot: Dictionary, part_id: String, old) -> String:
	# build a scratch copy of the unit chain with the candidate seated
	var uid_parent: int = parent["uid"]
	var pm := _parent_map(build)
	var unit := _unit_root(build, pm, parent)
	if unit.is_empty():
		# a bolt on the receiver feeds every unit
		if PartDB.get_part(part_id)["category"] == "bolt" and parent["uid"] == build.root["uid"]:
			for u in build.fire_units():
				var ch := unit_chain(build, u["node"], old, part_id)
				if ch["state"] == "empty" and not ch["barrel"].is_empty():
					return reason("caliber_empty")
		return ""
	var accepted := unit_chain(build, unit, old, part_id)
	if accepted["state"] == "empty" and not accepted["barrel"].is_empty():
		return reason("caliber_empty")
	return ""

# ---------------------------------------------------------------- caliber chain (feature 03 gate)

## Chain parts of one unit: barrel, chamber, feed, the unit bolt, plus the receiver and the receiver bolt when they carry
## ammo data. B is the barrel's calibers; U is B intersected with every other chain part that lists any.
static func unit_chain(build: Build, unit: Dictionary, replacing = null, extra_id: String = "") -> Dictionary:
	if replacing == null and extra_id == "":
		return build.once("chain%d" % unit["uid"], _unit_chain.bind(build, unit, null, "")).duplicate()
	return _unit_chain(build, unit, replacing, extra_id)

static func _unit_chain(build: Build, unit: Dictionary, replacing, extra_id: String) -> Dictionary:
	var parts: Array = []     # [{id, accepts}]
	var barrel: Array = []
	var have_barrel := false
	var extra_rec := PartDB.get_part(extra_id) if extra_id != "" else {}
	var skip := {}
	if replacing != null:
		build._collect(replacing, skip)
	var visit := func(n: Dictionary, _p) -> void:
		pass
	var stack: Array = [unit]
	while not stack.is_empty():
		var n: Dictionary = stack.pop_back()
		if skip.has(n["uid"]):
			continue
		var rec := PartDB.get_part(n["id"])
		if rec.is_empty():
			continue
		if rec["category"] == "barrel":
			barrel = PartDB.accepted_calibers(rec)
			have_barrel = true
		elif PartDB.has_ammo_gate(rec):
			parts.append({"id": n["id"], "accepts": PartDB.accepted_calibers(rec)})
		for c in n["children"].values():
			stack.append(c)
	if not extra_rec.is_empty():
		if extra_rec["category"] == "barrel":
			barrel = PartDB.accepted_calibers(extra_rec)
			have_barrel = true
		elif PartDB.has_ammo_gate(extra_rec):
			parts.append({"id": extra_id, "accepts": PartDB.accepted_calibers(extra_rec)})
	var rroot := PartDB.get_part(build.root["id"])
	var slot_families: Array = []
	var framed := false
	for u in build.fire_units():
		if u["node"]["uid"] == unit["uid"]:
			slot_families = u["families"]
			framed = not u["frames"].is_empty()
	var mode := Build.setting_of(build.root)
	if mode.has("family"):                         # the receiver is in one of its forms: only that family is chambered
		slot_families = [mode["family"]]
	if not slot_families.is_empty():
		var cals: Array = []
		for f in slot_families:
			cals.append_array(PartDB.families.get(f, []))
		parts.append({"id": build.root["id"], "accepts": cals})
	if not framed and PartDB.has_ammo_gate(rroot):  # a multi-barrel frame brings its own breeches
		parts.append({"id": build.root["id"], "accepts": PartDB.accepted_calibers(rroot)})
	for c in build.root["children"].values():
		if not framed and not skip.has(c["uid"]) and PartDB.get_part(c["id"]).get("category", "") == "bolt" and PartDB.has_ammo_gate(PartDB.get_part(c["id"])):
			parts.append({"id": c["id"], "accepts": PartDB.accepted_calibers(PartDB.get_part(c["id"]))})
	var usable: Array = barrel.duplicate()
	var narrowed_by := ""
	for p in parts:
		var next: Array = []
		for c in usable:
			if c in p["accepts"]:
				next.append(c)
		if next.size() < usable.size() and narrowed_by == "":
			narrowed_by = p["id"]
		usable = next
	var state := "ok"
	if not have_barrel:
		state = "no_barrel"
	elif usable.is_empty():
		state = "empty"
	elif usable.size() < barrel.size():
		state = "narrowed"
	return {"barrel": barrel, "usable": usable, "state": state, "narrowed_by": narrowed_by}

## Old name kept for the workbench status line: usable calibers of the first unit.
static func usable_calibers(build: Build, _replacing, _extra: Dictionary = {}) -> Array:
	var units := build.fire_units()
	if units.is_empty():
		return []
	var out: Array = []
	var off := not_counted(build)
	for u in units:
		if unit_refused(u, off):
			continue
		for c in unit_chain(build, u["node"])["usable"]:
			if not (c in out):
				out.append(c)
	return out

# ---------------------------------------------------------------- whole-build audit

## Audit the whole build. Returns [{severity, code, part, path, text}] sorted by severity then path.
static func audit(build: Build) -> Array:
	var issues := []
	if build.root.is_empty():
		return issues
	build.walk(func(n, path):
		var p := PartDB.get_part(n["id"])
		if p.is_empty():
			issues.append(_row("flag", "MISSING_PART", n, path, reason("missing_part")))
			return
		var offered := build.slots_of_node(n)
		var by_key := {}
		for s in offered:
			by_key[s["key"]] = s
		for s in offered:
			if s["offer"].get("rule", "optional") == "required" and not n["children"].has(s["key"]) and s["pos"] == 1:
				issues.append(_row("info", "EMPTY_REQUIRED", n, path, "%s: empty required slot %s" % [p["name"], s["id"]]))
		for k in n["children"]:
			var child: Dictionary = n["children"][k]
			var crec := PartDB.get_part(child["id"])
			if not by_key.has(k):
				issues.append(_row("flag", "ORPHANED", child, path + [k], "%s: slot %s no longer exists" % [crec.get("name", child["id"]), k]))
				continue
			var r := can_install(build, n, by_key[k], child["id"])
			for i in r["reasons"].size():
				issues.append(_row("flag", r["codes"][i], child, path + [k], "%s: %s" % [crec.get("name", child["id"]), r["reasons"][i]]))
			for w in r["warnings"]:
				issues.append(_row("warn", "CALIBER_EMPTY", child, path + [k], "%s: %s" % [crec.get("name", child["id"]), w])))
	# fire units
	var units := build.fire_units()
	var rrec := PartDB.get_part(build.root["id"])
	if units.size() > unit_limit(build):
		issues.append(_row("warn", "FIREUNIT_OVER", build.root, [], reason("fireunit_over")))
	for u in units:
		var ch := unit_chain(build, u["node"])
		if ch["state"] == "empty":
			issues.append(_row("warn", "CALIBER_EMPTY", u["node"], u["path"], reason("caliber_empty")))
		elif ch["state"] == "narrowed":
			issues.append(_row("info", "CALIBER_NARROWED", u["node"], u["path"], "%s (%s)" % [reason("caliber_narrowed"), PartDB.get_part(ch["narrowed_by"]).get("name", "")]))
		elif ch["state"] == "no_barrel":
			issues.append(_row("info", "UNIT_EMPTY", u["node"], u["path"], reason("no_barrel")))
	var cpx := Stats.total(build, "complexity")
	var budget: int = int(rrec.get("complexity_budget", 100))
	if cpx > budget:
		issues.append(_row("warn", "COMPLEXITY_OVER", build.root, [], reason("complexity_over", {"total": int(cpx), "budget": budget})))
	var order := {"flag": 0, "warn": 1, "info": 2}
	issues.sort_custom(func(a, b):
		if order[a["severity"]] != order[b["severity"]]:
			return order[a["severity"]] < order[b["severity"]]
		return a["text"] < b["text"])
	return issues

## Units a gun carries without penalty: the receiver's own, plus what each multi-barrel frame adds.
static func unit_limit(build: Build) -> int:
	var n := int(PartDB.get_part(build.root["id"]).get("fire_unit_slots", 1))
	for x in build.all_nodes():
		var rec := PartDB.get_part(x["id"])
		if PartDB.is_frame(rec):
			n += rec["offers"].filter(func(o): return o["type"] == "fire_unit").size() - 1
	return n

## Seated parts that do not count (feature 06 rule 15): refused ones and everything on them. uid -> true.
static func not_counted(build: Build) -> Dictionary:
	var mine := build.hold()
	var out: Dictionary = build.once("off", _not_counted.bind(build)).duplicate()
	if mine:
		build.let_go()
	return out

static func _not_counted(build: Build) -> Dictionary:
	var out := {}
	build.walk(func(n, _path):
		if PartDB.get_part(n["id"]).is_empty():
			out[n["uid"]] = true
		var by_key := {}
		for s in build.slots_of_node(n):
			by_key[s["key"]] = s
		for k in n["children"]:
			var c: Dictionary = n["children"][k]
			if out.has(n["uid"]) or not by_key.has(k) or not can_install(build, n, by_key[k], c["id"], true)["ok"]:
				out[c["uid"]] = true)
	return out

## A unit whose own frame, bundle or barrel the rules refuse cannot fire.
static func unit_refused(unit: Dictionary, off: Dictionary) -> bool:
	return off.has(unit["node"]["uid"]) or off.has(unit["node"]["children"].get("barrel", {}).get("uid", -1)) \
		or unit["frames"].any(func(f): return off.has(f["uid"]))

static func _row(sev: String, code: String, node: Dictionary, path: Array, text: String) -> Dictionary:
	return {"severity": sev, "code": code, "part": node.get("id", ""), "path": path, "text": text}
