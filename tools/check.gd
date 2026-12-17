extends SceneTree
## Content checker (handoff feature 13 rule 24): ids, fits, standards, slots, placeholders. Errors fail the run.
## Run: godot --headless --path . -s tools/check.gd   (add `-- --models` to also build every placeholder model)
func _init() -> void:
	PartDB.ensure_loaded()
	Mats.load_finishes()
	var errors := 0
	var warns := 0
	var id_re := RegEx.create_from_string("^[a-z][a-z0-9_]{2,47}$")
	var slot_keys := {}
	var fit_keys := {}
	for id in PartDB.parts:
		var rec: Dictionary = PartDB.parts[id]
		if id_re.search(id) == null:
			print("ERROR bad id format: ", id)
			errors += 1
		if rec["category"] != "receiver" and not rec.has("fits"):
			print("ERROR no fits: ", id)
			errors += 1
		for m in rec.get("modifiers", []):
			if not PartDB.stats_def.has(m["stat"]) or not m.has("label"):
				print("ERROR bad modifier on ", id, ": ", m)
				errors += 1
		for o in rec.get("offers", []):
			if o["type"] == "" or o["standard"] == "":
				print("ERROR offer without type or standard: ", id, " ", o["id"])
				errors += 1
			slot_keys["%s|%s" % [o["type"], o["standard"]]] = id
			for a in o.get("also_accepts", []):
				slot_keys["%s|%s" % [o["type"], a]] = id
		if rec.has("fits"):
			fit_keys["%s|%s" % [rec["fits"]["type"], rec["fits"]["standard"]]] = id
		for c in PartDB.accepted_calibers(rec):
			if not PartDB.calibers.has(c):
				print("ERROR unknown caliber ", c, " on ", id)
				errors += 1
	for k in slot_keys:
		if not PartDB.by_fit.has(k):
			print("WARN dead-end slot (nothing fits) ", k, " offered by ", slot_keys[k])
			warns += 1
	for k in fit_keys:
		if not slot_keys.has(k):
			print("WARN no slot offers ", k, " (e.g. ", fit_keys[k], ")")
			warns += 1
	var tris := 0
	if "--models" in OS.get_cmdline_user_args():
		for id in PartDB.parts:
			var node := PartDB.make_node(id, "black_oxide")
			var rec: Dictionary = PartDB.parts[id]
			for s in PartDB.slots_of(id):
				if node.get_node_or_null(NodePath(s["anchor"])) == null:
					print("ERROR missing anchor ", s["anchor"], " on ", id)
					errors += 1
			if node.get_node_or_null("mount") == null:
				print("ERROR no mount on ", id)
				errors += 1
			tris += int(node.get_meta("tris"))
			node.free()
	print("parts %d  calibers %d  loads %d  errors %d  warnings %d  placeholder tris %d" % [PartDB.parts.size(), PartDB.calibers.size(), PartDB.loads.size(), errors, warns, tris])
	quit(1 if errors else 0)
