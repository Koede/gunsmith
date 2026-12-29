extends SceneTree
## Picture sheet of single parts or whole guns, for looking every model over.
## Run (needs a display, software rendering is fine):
##   xvfb-run -a godot --path . --rendering-driver opengl3 -s tools/sheet.gd -- --out /abs/sheet.png --ids a,b,c
## --guns       draw the filled-in gun for each receiver id instead of the bare part
## --with r:a   put part `a` (and more, joined with +) on receiver `r` before drawing the gun
## --cols N  --cell WxH  --view yaw,pitch  --finish id  --xray  --anim 0..1  --explode 0..1  --lod 0..2

var opt := {"cols": "4", "cell": "480x300", "view": "-32,16", "finish": "storm_grey", "anim": "0", "lod": "0"}
var sights := []

func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size():
		var k := String(a[i]).trim_prefix("--")
		if i + 1 < a.size() and not String(a[i + 1]).begins_with("--"):
			opt[k] = String(a[i + 1])
			i += 1
		else:
			opt[k] = "1"
		i += 1
	PartDB.ensure_loaded()
	Mats.load_finishes()
	_run.call_deferred()

func _run() -> void:
	var ids: PackedStringArray = String(opt.get("ids", "")).split(",", false)
	var cell := Vector2i(int(String(opt["cell"]).split("x")[0]), int(String(opt["cell"]).split("x")[1]))
	var cols := int(opt["cols"])
	var vp := SubViewport.new()
	vp.size = cell
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	_stage(vp)
	var cam := Camera3D.new()
	cam.fov = 26
	cam.near = 0.01
	vp.add_child(cam)
	var label := Label.new()
	label.add_theme_font_size_override("font_size", 15)
	label.position = Vector2(8, 5)
	vp.add_child(label)
	var rows := int(ceil(float(ids.size()) / cols))
	var sheet := Image.create(cell.x * cols, cell.y * rows, false, Image.FORMAT_RGB8)
	for n in ids.size():
		var id := ids[n]
		var holder := Node3D.new()
		vp.add_child(holder)
		var pid := id.split(":")[0]
		if not PartDB.parts.has(pid):
			print("no such part ", pid)
			continue
		if opt.has("guns"):
			var build := Build.for_receiver(pid)
			var add := id.split(":")
			var late := []
			if add.size() > 1:
				for w in add[1].split("+"):
					if not _force(build, w):
						late.append(w)
			Autofill.fill(build)
			for w in late:                     # its slot belongs to a part that quick-fill chose
				if not _try(build, build.root, w, true):
					print("could not fit ", w)
			sights.clear()
			_place(build, build.root, holder, Transform3D.IDENTITY)
			PartDB.hitch_to_slide(holder.get_child(0), sights)
		else:
			holder.add_child(PartDB.make_node(pid, opt["finish"]))
		var bb := _finish_up(holder)
		var v: PackedStringArray = String(opt["view"]).split(",")
		var bs := Basis.from_euler(Vector3(-deg_to_rad(float(v[1])), deg_to_rad(float(v[0])), 0))
		var ctr := bb.get_center()
		var ext := Vector2.ZERO
		var depth := 0.0
		for c in 8:
			var l := bs.inverse() * (bb.get_endpoint(c) - ctr)
			ext = Vector2(maxf(ext.x, absf(l.x)), maxf(ext.y, absf(l.y)))
			depth = maxf(depth, l.z)
		var t := tan(deg_to_rad(cam.fov * 0.5))
		var d := maxf(ext.y / t, ext.x / (t * cell.x / cell.y)) * 1.06 + depth
		cam.transform = Transform3D(bs, ctr + bs.z * d)
		label.text = "%s  %d tris  %dx%dx%d mm" % [PartDB.parts[pid]["name"], int(holder.get_meta("tris", 0)), int(bb.size.x * 1000), int(bb.size.y * 1000), int(bb.size.z * 1000)]
		for f in 2:
			await process_frame
		await RenderingServer.frame_post_draw
		var img := vp.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		sheet.blit_rect(img, Rect2i(Vector2i.ZERO, cell), Vector2i((n % cols) * cell.x, (n / cols) * cell.y))
		holder.free()
	sheet.save_png(opt["out"])
	print("wrote ", opt["out"], " ", sheet.get_size())
	quit()

func _force(build: Build, pid: String) -> bool:
	# first slot anywhere in the tree that takes the part; missing fire units are filled first so barrels and feeds find theirs
	for slot in build.slots_of_node(build.root):
		if slot["offer"]["type"] == "fire_unit" and not build.root["children"].has(slot["key"]):
			var u := Autofill.pick(build, build.root, slot)
			if u != "":
				build.install(build.root, slot["key"], u)
	return _try(build, build.root, pid)

func _try(build: Build, node: Dictionary, pid: String, swap := false) -> bool:
	for slot in build.slots_of_node(node):
		var taken: bool = node["children"].has(slot["key"])
		if taken and _try(build, node["children"][slot["key"]], pid, swap):
			return true
		if (swap or not taken) and pid in PartDB.candidates(slot["offer"]["type"], slot["offer"]["standard"], slot["offer"].get("also_accepts", [])):
			build.install(node, slot["key"], pid)
			return true
	return false

func _place(build: Build, node: Dictionary, parent: Node3D, xf: Transform3D, parent_part: Node3D = null, key := "") -> void:
	var inst := PartDB.make_node(node["id"], opt["finish"])
	inst.transform = xf * PartDB.anchor_transform(inst, "mount").affine_inverse()
	parent.add_child(inst)
	var shell: bool = PartDB.parts[node["id"]]["category"] in ["receiver", "handguard"]
	inst.set_meta("shell", shell)
	for s in build.slots_of_node(node):
		if node["children"].has(s["key"]):
			var sx := PartDB.slot_transform(inst, s, parent_part, inst.transform, key)
			var ex := float(opt.get("explode", "0"))
			if ex > 0.0 and s["offer"]["type"] != "fire_unit":
				var o := sx.origin.normalized() if sx.origin.length() > 0.01 else Vector3.UP
				sx.origin += o * ex * 0.075
			_place(build, node["children"][s["key"]], inst, sx, inst, s["key"])
			PartDB.cover_own_part(parent if s["id"] == "pin" else inst, s["id"])
			if s["id"] == "feed" and parent_part != null:
				PartDB.share_feed(inst.get_child(-1), parent, parent_part, key)
			if s["id"] in PartDB.ON_SLIDE:
				sights.append(inst.get_child(-1))

func _finish_up(n: Node) -> AABB:
	var want := "lod" + String(opt["lod"])
	var out := AABB()
	var first := true
	var tris := 0
	var stack: Array = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is Node3D and c.has_meta("anim") and not (c.get_meta("anim") as Dictionary).is_empty():
			_pose(c, float(opt["anim"]))
		for k in c.get_children():
			stack.append(k)
		if c is MeshInstance3D:
			c.visibility_range_begin = 0
			c.visibility_range_end = 0
			c.visible = String(c.name).ends_with(want)
			if not c.visible:
				continue
			if opt.has("xray") and _in_shell(c):
				c.transparency = 0.8
			tris += c.mesh.surface_get_array_index_len(0) / 3
			var bb: AABB = c.global_transform * c.mesh.get_aabb()
			out = bb if first else out.merge(bb)
			first = false
	n.set_meta("tris", tris)
	return out

func _in_shell(c: Node) -> bool:
	while c != null:
		if c.has_meta("shell"):
			return c.get_meta("shell")
		c = c.get_parent()
	return false

func _pose(g: Node3D, t: float) -> void:
	var a: Dictionary = g.get_meta("anim")
	var keys: Array = a["keys"]
	var v: float = keys[0][1]
	for i in keys.size() - 1:
		if t >= keys[i][0]:
			v = lerpf(keys[i][1], keys[i + 1][1], clampf((t - keys[i][0]) / maxf(keys[i + 1][0] - keys[i][0], 1e-5), 0, 1))
	if a["type"] == "slide":
		g.position += (a["axis"] as Vector3) * float(a["amount"]) * v
	else:
		g.transform.basis = Basis(a["axis"], deg_to_rad(float(a["amount"]) * v)) * g.transform.basis

func _stage(vp: SubViewport) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.50, 0.58, 0.72)
	sm.sky_horizon_color = Color(0.95, 0.95, 0.97)
	sm.ground_horizon_color = Color(0.55, 0.55, 0.57)
	sm.ground_bottom_color = Color(0.22, 0.22, 0.24)
	sm.sky_energy_multiplier = 1.3
	sky.sky_material = sm
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.16, 0.18, 0.21)
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.72
	var we := WorldEnvironment.new()
	we.environment = env
	vp.add_child(we)
	# lights follow the camera's yaw, so both sides of a part are lit alike
	var yaw := float(String(opt["view"]).split(",")[0]) + 32.0
	for l in [[Vector3(-48, -35, 0), 1.9], [Vector3(-20, 140, 0), 0.8], [Vector3(-14, -62, 0), 0.8], [Vector3(-10, 8, 0), 0.6]]:
		var d := DirectionalLight3D.new()
		d.rotation_degrees = l[0] + Vector3(0, yaw, 0)
		d.light_energy = l[1]
		vp.add_child(d)
