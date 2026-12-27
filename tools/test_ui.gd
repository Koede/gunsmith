extends SceneTree
# Clicks slots in the Build tree with real mouse events and checks the tree survives.
# Run: godot --headless --path . -s tools/test_ui.gd
# The clicks run in a child process, so that errors the engine only prints (a bad format string, a script error) fail the test.

var failures := 0

func _initialize() -> void:
	if "--inner" in OS.get_cmdline_user_args():
		_run()
		return
	var out: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "-s", "tools/test_ui.gd", "--", "--inner"], out, true)
	var text := "".join(out)
	print(text)
	var bad := 0
	for line in text.split("\n"):
		if line.begins_with("SCRIPT ERROR") or line.contains("formatting error") or line.contains("Parse Error"):
			bad += 1
	print(("PASS  " if bad == 0 else "FAIL  ") + "no script or format errors while running (%d)" % bad)
	quit(1 if code != 0 or bad > 0 else 0)

func _check(ok: bool, what: String) -> void:
	print(("PASS  " if ok else "FAIL  ") + what)
	if not ok:
		failures += 1

func _frames(n: int) -> void:
	for i in n:
		await process_frame

func _click(pos: Vector2) -> void:
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = pos
		ev.global_position = pos
		root.push_input(ev, true)

## A finger, as the browser sends it: the touch itself for the camera, and the emulated mouse for the panels.
func _touch(from: Vector2, to := Vector2.INF) -> void:
	if to == Vector2.INF:
		to = from
	await _finger(from, from, true, false)
	if to != from:
		for i in 6:
			await _finger(from.lerp(to, i / 6.0), from.lerp(to, (i + 1) / 6.0), true, true)
	await _finger(to, to, false, false)
	await _frames(4)

func _finger(prev: Vector2, pos: Vector2, pressed: bool, drag: bool) -> void:
	var t: InputEvent
	var m: InputEvent
	if drag:
		t = InputEventScreenDrag.new()
		m = InputEventMouseMotion.new()
		t.relative = pos - prev
		m.relative = pos - prev
		m.button_mask = MOUSE_BUTTON_MASK_LEFT
	else:
		t = InputEventScreenTouch.new()
		m = InputEventMouseButton.new()
		t.pressed = pressed
		m.pressed = pressed
		m.button_index = MOUSE_BUTTON_LEFT
	t.position = pos
	m.position = pos
	m.global_position = pos
	m.device = InputEvent.DEVICE_ID_EMULATION
	root.push_input(t, true)
	root.push_input(m, true)
	await process_frame

func _card(bench: Node, state: int) -> int:
	for i in bench._shown.size():
		if bench._shown[i]["state"] == state and not bench._shown[i]["current"]:
			return i
	return -1

func _desktop_cards(bench: Node) -> void:
	_check(not bench.compact and bench._left_panel.visible and not bench._sheet.visible, "a wide screen keeps its side panels")
	bench._apply_preset("carbine")
	bench.selected_path = ["grip"]
	bench._rebuild()
	await _frames(3)
	var i := _card(bench, 0)
	bench.part_grid.reveal(i)
	await _frames(2)
	var pid: String = bench._shown[i]["id"]
	_click(bench.part_grid.rect_of(i).get_center())
	await _frames(3)
	_check(bench.build.root["children"]["grip"]["id"] == pid, "clicking a card puts '%s' on the gun" % pid)
	bench.undo()
	await _frames(2)

func _phone(bench: Node) -> void:
	root.size = Vector2i(412, 780)
	bench.force_size = Vector2(412, 780)
	bench._layout()
	bench._apply_preset("carbine")
	bench._rebuild()
	bench._frame_build()
	await _frames(4)
	_check(bench.compact and bench._sheet.visible and not bench._left_panel.visible, "a phone gets the sheet")
	var sheet: Rect2 = bench._sheet.get_global_rect()
	_check(sheet.position.y > 780 * 0.4 and absf(sheet.end.y - 780) < 2 and sheet.size.x <= 412.5, "the sheet sits in the lower part of the screen (%s)" % sheet)
	for key in bench._part_nodes:
		var p: Vector2 = bench.cam.unproject_position(bench._part_nodes[key].global_position)
		if p.y > sheet.position.y or p.x < 0 or p.x > 412:
			_check(false, "'%s' is hidden at %s" % [key, p])
	# pick a slot on the strip, by thumb
	var si := -1
	for i in bench._slots.size():
		if bench._slots[i]["path"] == ["stock"]:
			si = i
	bench.slot_strip.reveal(si)
	await _frames(2)
	await _touch(bench.slot_strip.rect_of(si).get_center())
	_check(bench.selected_path == ["stock"], "tapping a slot tile selects the slot")
	_check(bench._shown.any(func(r): return r["current"]), "the list marks the part that is on")
	# scroll without installing, then install by tap, then undo
	var before: Dictionary = bench.build.to_dict()
	bench.part_grid._scroll_to(0.0)
	var mid: Vector2 = bench.part_grid.get_global_rect().get_center()
	await _touch(mid + Vector2(0, 80), mid - Vector2(0, 80))
	_check(bench.part_grid.offset > 100.0 and str(bench.build.to_dict()) == str(before), "a swipe scrolls the list and changes nothing")
	bench.part_grid._velocity = 0.0
	var ci := _card(bench, 0)
	bench.part_grid.reveal(ci)
	await _frames(2)
	var pid: String = bench._shown[ci]["id"]
	await _touch(bench.part_grid.rect_of(ci).get_center())
	_check(bench.build.root["children"]["stock"]["id"] == pid, "tapping a card puts the part on the gun")
	_check(bench.note.text.contains(PartDB.get_part(pid)["name"]), "and says what it did")
	await _touch(bench._undo_btn.get_global_rect().get_center())
	_check(str(bench.build.to_dict()) == str(before), "Undo puts the old part back")
	await _touch(bench._remove_btn.get_global_rect().get_center())
	_check(not bench.build.root["children"].has("stock"), "Remove takes the part off")
	bench.undo()
	# a part that cannot fit explains itself instead
	var found := false
	for s in bench._slots.duplicate():
		bench.select_slot(s["path"])
		await _frames(3)
		var bi := _card(bench, 2)
		if bi >= 0:
			found = true
			before = bench.build.to_dict()
			bench.part_grid.reveal(bi)
			await _frames(2)
			await _touch(bench.part_grid.rect_of(bi).get_center())
			_check(str(bench.build.to_dict()) == str(before) and bench.note.text.contains("won't fit") and bench.note.text.contains(String(bench._shown[bi]["why"]).get_slice("\n", 0)), "a part that can't fit says why: %s" % bench._shown[bi]["why"])
			break
	_check(found, "some part does not fit somewhere")
	# filters
	bench.select_slot(["rail_top_a"] if bench.build.root["children"].has("rail_top_a") else bench._slots[1]["path"])
	await _frames(3)
	for c in bench._chips.duplicate():
		bench.set_filter(c["key"])
		var n := int(String(c["text"]).get_slice(" ", String(c["text"]).get_slice_count(" ") - 1))
		if bench._shown.size() != n:
			_check(false, "filter '%s' shows %d" % [c["text"], bench._shown.size()])
	# tap the gun: the slot under the finger is selected
	var node: Node3D = bench._part_nodes["grip"]
	bench.show_anchors = false
	bench._apply_xray()
	var box := AABB()
	for mi in bench._meshes_of(node):
		box = mi.global_transform * mi.mesh.get_aabb() if box.size == Vector3.ZERO else box.merge(mi.global_transform * mi.mesh.get_aabb())
	await _touch(bench.cam.unproject_position(box.get_center()))
	_check(bench.selected_path == ["grip"], "tapping the grip on the gun selects it (%s)" % [bench.selected_path])
	# every tab opens, and the handle puts the sheet away and brings it back
	for b in bench._tab_row.get_children():
		await _touch(b.get_global_rect().get_center())
		_check(bench._tab == b.text and bench._pages[b.text].is_visible_in_tree() and bench._pages[b.text].size.y > 150, "the %s tab opens" % b.text)
	bench.show_tab("Builds")
	await _frames(3)
	bench.build_grid.reveal(9)
	await _frames(2)
	await _touch(bench.build_grid.rect_of(9).get_center())
	_check(bench.build.root["id"] == bench.presets[9]["id"], "a build opens from its card")
	bench.show_tab("Parts")
	await _frames(2)
	await _touch(bench._grabber.get_global_rect().get_center())
	_check(bench._sheet.size.y < 100 and not bench._sheet_body.visible, "tapping the handle puts the sheet away")
	await _touch(bench._grabber.get_global_rect().get_center())
	_check(bench._sheet.size.y > 300 and bench._sheet_body.visible, "and brings it back")
	var g: Vector2 = bench._grabber.get_global_rect().get_center()
	await _touch(g, Vector2(g.x, 170))
	_check(bench._sheet.size.y > 600, "dragging the handle up makes the list taller")
	# held sideways
	root.size = Vector2i(820, 380)
	bench.force_size = Vector2(820, 380)
	bench._layout()
	await _frames(3)
	_check(bench._sheet.position.x > 380 and bench.part_grid.size.y > 110, "held sideways, the picker takes the right half")

## Every part has a picture, and parts offered in the same slot do not share a drawing.
func _pictures() -> void:
	var missing := []
	var same := []
	for key in PartDB.by_fit:
		var seen := {}
		for pid in PartDB.by_fit[key]:
			if PartPicture.render_id(pid) != "":
				continue
			var s := PartSketch.signature(pid)
			if seen.has(s):
				same.append([pid, seen[s]])
			seen[s] = pid
	for pid in PartDB.parts:
		if (PartPicture.render_id(pid) != "" and not PartDB.has_model(pid)) or PartSketch.of(pid)["ops"].is_empty():
			missing.append(pid)
	_check(missing.is_empty(), "every part has a picture %s" % [missing])
	_check(same.is_empty(), "parts for the same slot have different drawings %s" % [same])

func _run() -> void:
	root.size = Vector2i(1600, 900)
	var bench: Node = load("res://scenes/workbench.tscn").instantiate()
	bench.force_size = Vector2(1600, 900)   # the headless window is tiny; lay out as a desktop screen
	root.add_child(bench)
	await _frames(5)
	var tree: Tree = bench.tree
	var visible_items: Array = []
	for it in tree.get_root().get_first_child().get_children():
		if tree.get_item_area_rect(it, 0).end.y < tree.size.y and visible_items.size() < 2:
			visible_items.append(it)
	visible_items.reverse()
	_check(visible_items.size() >= 1, "a slot is visible in the tree")
	for item: TreeItem in visible_items:
		var path: Array = item.get_metadata(0)
		var label := item.get_text(0)
		_click(tree.global_position + tree.get_item_area_rect(item, 0).get_center())
		await _frames(5)
		_check(bench.selected_path == path, "click selects '%s'" % label)
		var rebuilt := tree.get_root().get_first_child() if tree.get_root() != null else null
		_check(rebuilt != null and rebuilt.get_child_count() > 1, "tree still filled after clicking '%s'" % label)
		var sel := tree.get_selected()
		_check(sel != null and sel.get_metadata(0) == path, "'%s' stays highlighted" % label)
	# every example build and a catalog receiver open from the list and draw
	for id in ["marksman", "compact", "heavy", "bare", "grove", "hive", "rcv_harrow_standard"]:
		bench._apply_preset(id)
		bench._rebuild()
		await _frames(2)
		_check(bench._part_nodes.size() == bench.build.all_nodes().size(), "'%s' opens with all %d parts drawn" % [id, bench.build.all_nodes().size()])
	# the details panel describes every part, with its stat changes written out
	for pid in PartDB.parts:
		bench._refresh_info(pid)
	bench._refresh_info("mag_kestrel_30")
	_check(bench.info.text.contains("magazine_size = 30\n"), "a set value reads '= 30'")
	bench._refresh_info("mz_port_brake")
	_check(bench.info.text.contains("recoil_v -20%\n") and bench.info.text.contains("noise +3\n"), "changes read '-20%' and '+3'")
	bench._refresh_info("mz_prong_flash")
	_check(bench.info.text.contains("muzzle device  ·  common") and bench.info.text.contains("muzzle flash -70%"), "rarity is a word and the flash change shows")
	bench._refresh_info("brl_longslide")
	_check(bench.info.text.contains("velocity +25\n") and bench.info.text.contains("handling -3\n"), "a catalog part's changes read the same way")
	# catalog and detailed parts share one list
	bench._apply_preset("carbine")
	bench.selected_path = ["stock"]
	bench._rebuild()
	await _frames(2)
	_check("stk_ridge_fixed" in bench._cand_ids and "stk_rampart_plate" in bench._cand_ids, "the stock list offers detailed and catalog parts")
	_check(bench.install_part("stk_rampart_plate"), "a catalog stock installs on the detailed receiver")
	await _frames(2)
	_check(bench.build.root["children"]["stock"]["id"] == "stk_rampart_plate", "and is on the gun")
	await _desktop_cards(bench)
	await _phone(bench)
	_pictures()
	print("failures: %d" % failures)
	quit(1 if failures > 0 else 0)
