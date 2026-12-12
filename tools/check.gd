extends SceneTree
## Headless content check: builds every part, reports triangle counts and timing, and validates data.
## Run: godot --headless --path . -s tools/check.gd
func _init() -> void:
	PartDB.ensure_loaded()
	Mats.load_finishes()
	var bad := 0
	for id in PartDB.parts:
		var t0 := Time.get_ticks_msec()
		var node := PartDB.make_node(id, "black_oxide")
		var rec := PartDB.get_part(id)
		var missing := []
		for o in rec.get("offers", []):
			if node.get_node_or_null(NodePath(String(o["anchor"]).replace(":", "_"))) == null:
				missing.append(o["anchor"])
		if node.get_node_or_null("mount") == null and rec["category"] != "receiver":
			missing.append("mount")
		print("%-26s tris=%7d  %4d ms  %s" % [id, node.get_meta("tris"), Time.get_ticks_msec() - t0, "MISSING ANCHORS " + str(missing) if missing.size() else "ok"])
		if missing.size():
			bad += 1
		node.free()
	print("parts: %d  problems: %d" % [PartDB.parts.size(), bad])
	quit(1 if bad else 0)
