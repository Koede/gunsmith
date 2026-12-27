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
	var pm := {}
	build.walk(func(n, _p):
		for c in n["children"].values():
			pm[c["uid"]] = n)
	return pm

static func _unit_root(build: Build, pm: Dictionary, node: Dictionary) -> Dictionary:
	# the child of the receiver that contains `node` (a fire-unit bundle or any top-level part)
	var cur := node
	while pm.has(cur["uid"]) and pm[cur["uid"]]["uid"] != build.root["uid"]:
		cur = pm[cur["uid"]]
	return cur if pm.has(cur["uid"]) else {}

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
			var ur := _unit_root(build, pm, parent) if parent["uid"] != build.root["uid"] else {}
			if ur.is_empty():
				return build.tags_without(_find(build, old_uid))
			_subtree_tags(ur, old_uid, t)
		"children", "subtree":
			pass
		_:
			return build.tags_without(_find(build, old_uid))
	return t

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
			_issue(res, "REQUIRES_MISSING", "requires_missing", {"tag": " or ".join(any.map(func(x): return _norm(x, def_scope)["tag"])), "scope": def_scope}, true)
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
					applies = _unit_root(build, pm, parent_node).get("uid", -1) == _unit_root(build, pm, n).get("uid", -2) or n["uid"] == build.root["uid"]
			if applies:
				_issue(res, "FORBIDDEN_TAG", "forbidden_tag", {"tag": r["tag"], "by_part": nrec["name"]}, true)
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
	var unit := _unit_root(build, pm, parent) if parent["uid"] != build.root["uid"] else {}
	if unit.is_empty():
		# a bolt on the receiver feeds every unit
		if PartDB.get_part(part_id)["category"] == "bolt":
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
	if PartDB.has_ammo_gate(rroot):
		parts.append({"id": build.root["id"], "accepts": PartDB.accepted_calibers(rroot)})
	for c in build.root["children"].values():
		if not skip.has(c["uid"]) and PartDB.get_part(c["id"])["category"] == "bolt" and PartDB.has_ammo_gate(PartDB.get_part(c["id"])):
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
	for u in units:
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
	if units.size() > int(rrec.get("fire_unit_slots", 1)):
		issues.append(_row("warn", "FIREUNIT_OVER", build.root, [], reason("fireunit_over")))
	for u in units:
		var ch := unit_chain(build, u["node"])
		if ch["state"] == "empty":
			issues.append(_row("warn", "CALIBER_EMPTY", u["node"], [u["key"]], "%s: %s" % [u["id"], reason("caliber_empty")]))
		elif ch["state"] == "narrowed":
			issues.append(_row("info", "CALIBER_NARROWED", u["node"], [u["key"]], "%s: %s (%s)" % [u["id"], reason("caliber_narrowed"), PartDB.get_part(ch["narrowed_by"]).get("name", "")]))
		elif ch["state"] == "no_barrel":
			issues.append(_row("info", "UNIT_EMPTY", u["node"], [u["key"]], "%s: %s" % [u["id"], reason("no_barrel")]))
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

static func _row(sev: String, code: String, node: Dictionary, path: Array, text: String) -> Dictionary:
	return {"severity": sev, "code": code, "part": node.get("id", ""), "path": path, "text": text}
