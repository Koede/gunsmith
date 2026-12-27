extends SceneTree
## Renders one small picture of every part that has a 3D model, for the part picker, into atlas pages:
##   content/base/previews/models_<n>.bin (WebP images) and models.json ({cols, per_page, cell, ids}).
## Run it again after adding or changing a model. Until then the picker shows the part's line drawing, and tools/check.gd
## warns. If two branches both baked, take either version and bake again.
## Needs a renderer, so not --headless:
##   godot --path . --rendering-method gl_compatibility -s tools/bake_previews.gd [-- /abs/copy_%d.png]
## Parts without a model are drawn by scripts/ui/part_sketch.gd and need no baking.

const CELL := Vector2i(264, 160)
const COLS := 8
const PER_PAGE := 96            # keeps a page small enough for any phone's texture limit
const SCALE := 2                # rendered larger, then shrunk
const DIR := "res://content/base/previews/"
const FINISH := "storm_grey"

func _initialize() -> void:
	_bake.call_deferred()

func _bake() -> void:
	PartDB.ensure_loaded()
	Mats.load_finishes()
	var ids := []
	for id in PartDB.parts:
		if PartDB.has_model(id) and not PartDB.shared_models.has(id):
			ids.append(id)
	ids.sort()
	# the finished example builds get a picture too, for the Builds tab
	var bench: Node3D = load("res://scenes/workbench.tscn").instantiate()
	root.add_child(bench)
	var parts := ids.size()
	for p in bench.presets:
		if p.has("tree"):
			ids.append("preset:" + p["id"])
	var vp := SubViewport.new()
	vp.size = CELL * SCALE
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.75, 0.80, 0.9)
	sm.sky_horizon_color = Color(0.95, 0.96, 1.0)
	sm.ground_horizon_color = Color(0.5, 0.5, 0.52)
	sm.ground_bottom_color = Color(0.2, 0.2, 0.22)
	sky.sky_material = sm
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	for l in [[Vector3(-42, -28, 0), 1.5, Color.WHITE], [Vector3(-15, 150, 0), 1.0, Color(0.75, 0.85, 1.0)], [Vector3(20, 30, 0), 0.4, Color.WHITE]]:
		var dl := DirectionalLight3D.new()
		dl.rotation_degrees = l[0]
		dl.light_energy = l[1]
		dl.light_color = l[2]
		vp.add_child(dl)
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.01
	cam.far = 20.0
	vp.add_child(cam)
	cam.current = true
	var pages: Array[Image] = []
	for i in ids.size():
		var node: Node3D
		if i < parts:
			node = PartDB.build_model(ids[i], 1.0).build_node("p", FINISH, 0.0, 0.0, "lod0")
		else:
			bench.show_anchors = false
			bench.build = Build.new()
			bench._apply_preset(String(ids[i]).trim_prefix("preset:"))
			bench.selected_path = ["__none__"]
			bench._set_all_finish(FINISH)
			bench._rebuild()
			node = Node3D.new()
			for c in bench.model_root.get_children():
				if not c.is_queued_for_deletion():
					node.add_child(bench._clone(c))
			for mi in node.find_children("*", "MeshInstance3D", true, false):
				if mi.has_meta("gizmo") or mi.visibility_range_begin > 0.0:
					mi.free()
		vp.add_child(node)
		_frame(cam, node, PartDB.get_part(ids[i]))
		for n in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGBA8)
		img.resize(CELL.x, CELL.y, Image.INTERPOLATE_LANCZOS)
		var k := i % PER_PAGE
		if k == 0:
			var rows := int(ceil(mini(PER_PAGE, ids.size() - i) / float(COLS)))
			pages.append(Image.create(CELL.x * COLS, CELL.y * rows, false, Image.FORMAT_RGBA8))
		pages[-1].blit_rect(img, Rect2i(Vector2i.ZERO, CELL), Vector2i(k % COLS, k / COLS) * CELL)
		node.queue_free()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	for old in DirAccess.get_files_at(DIR):
		if old.ends_with(".bin"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR + old))
	for n in pages.size():
		var pf := FileAccess.open(DIR + "models_%d.bin" % n, FileAccess.WRITE)
		pf.store_buffer(pages[n].save_webp_to_buffer(true, 0.88))
		pf.close()
	var f := FileAccess.open(DIR + "models.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"cols": COLS, "per_page": PER_PAGE, "cell": [CELL.x, CELL.y], "ids": ids}))
	f.close()
	if OS.get_cmdline_user_args().size() > 0:
		for n in pages.size():
			pages[n].save_png(OS.get_cmdline_user_args()[0] % n)
	bench.queue_free()
	print("baked %d pictures on %d pages" % [ids.size(), pages.size()])
	quit()

## Three-quarter view from the shooter's right, fitted to the cell. Long parts keep some of their real length difference.
func _frame(cam: Camera3D, node: Node3D, rec: Dictionary) -> void:
	var cat: String = rec.get("category", "")
	var yaw := deg_to_rad(-24.0) if cat != "" else deg_to_rad(-14.0)
	var pitch := deg_to_rad(14.0)
	if cat in ["muzzle_device", "optic", "light", "laser"]:
		yaw = deg_to_rad(36.0)          # these read best by their front end
	elif cat == "barrel":
		yaw = deg_to_rad(-57.0)         # a long thin tube fills the cell better when it recedes
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	cam.basis = Basis.looking_at(-dir, Vector3.UP)
	var inv := cam.basis.inverse()
	var lo := Vector3.INF
	var hi := -Vector3.INF
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = mi.mesh
		for s in mesh.get_surface_count():
			for v in mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p: Vector3 = inv * (mi.global_transform * v)
				lo = lo.min(p)
				hi = hi.max(p)
	var size := hi - lo
	var aspect := float(CELL.x) / CELL.y
	var h := maxf(size.y, size.x / aspect) * 1.12
	if cat == "barrel":
		h = maxf(h, (0.09 + 0.70 * size.x) / aspect)
	cam.size = h
	cam.position = cam.basis * Vector3((lo.x + hi.x) * 0.5, (lo.y + hi.y) * 0.5, hi.z + 1.0)
