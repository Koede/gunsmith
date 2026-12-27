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
	print("failures: %d" % failures)
	quit(1 if failures > 0 else 0)
