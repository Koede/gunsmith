class_name PartPicture
extends RefCounted
## The picture of a part: a baked render when the part has a 3D model (tools/bake_previews.gd), otherwise a line drawing
## made from its data (PartSketch). The two sit on different backgrounds, so it shows which parts have a real model.

const DIR := "res://content/base/previews/"
const BG_MODEL := Color(0.27, 0.30, 0.35)
const BG_SKETCH := Color(0.09, 0.13, 0.20)

static var _one_a_frame := DisplayServer.get_name() != "headless"
static var _pages := {}                # page number -> unpacked page
static var _cells := {}                # part id -> texture
static var _per_page := 96
static var _index := {}
static var _cell := Vector2(264, 160)
static var _cols := 8
static var _loaded := false

static func _load() -> void:
	_loaded = true
	var meta = JSON.parse_string(FileAccess.get_file_as_string(DIR + "models.json"))
	if meta == null:
		return
	_cols = int(meta["cols"])
	_cell = Vector2(meta["cell"][0], meta["cell"][1])
	_per_page = int(meta.get("per_page", 96))
	for i in meta["ids"].size():
		_index[meta["ids"][i]] = i

const KEEP_PAGES := 4                 # unpacked pages, about 16 MB each: a phone has no room for all of them
const KEEP_CELLS := 320
static var _unpacked_at := -1          # frame of the last unpacking

static func _page(n: int) -> Image:
	var img: Image = _pages.get(n)
	_pages.erase(n)                      # used just now: last in line to go
	if img == null:
		img = Image.new()
		if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(DIR + "models_%d.bin" % n)) != OK:
			push_error("PartPicture: picture page %d does not load" % n)
	_pages[n] = img
	if _pages.size() > KEEP_PAGES:
		_pages.erase(_pages.keys()[0])
	return img

## The picture of one part, cut from its page. Whoever draws it keeps a reference, so it may leave the cache any time.
static func _picture(rid: String) -> Texture2D:
	var tex: Texture2D = _cells.get(rid)
	_cells.erase(rid)
	if tex == null:
		var i: int = int(_index[rid]) % _per_page
		var at: int = int(_index[rid]) / _per_page
		if not _pages.has(at) and _one_a_frame:
			if _unpacked_at == Engine.get_process_frames():
				return null                          # unpacking takes a phone a tenth of a second: one page a frame
			_unpacked_at = Engine.get_process_frames()
		var page := _page(at)
		if page.is_empty():
			return null
		var img := page.get_region(Rect2i(Vector2i(i % _cols, i / _cols) * Vector2i(_cell), Vector2i(_cell)))
		img.generate_mipmaps()
		tex = ImageTexture.create_from_image(img)
	_cells[rid] = tex
	if _cells.size() > KEEP_CELLS:
		_cells.erase(_cells.keys()[0])
	return tex

## Id whose baked render shows this part, or "" when it is drawn as a sketch.
static func render_id(id: String) -> String:
	if not _loaded:
		_load()
	if _index.has(id):              # also "preset:<id>" for the example builds
		return id
	var twin: String = PartDB.shared_models.get(id, "")
	return twin if _index.has(twin) else ""

static func draw(ci: CanvasItem, id: String, rect: Rect2, dim := 1.0, with_mark := true) -> void:
	var rid := render_id(id)
	var bg := (BG_MODEL if rid != "" else BG_SKETCH) * Color(dim, dim, dim, 1.0)
	ci.draw_rect(rect, bg)
	if rid == "":
		PartSketch.draw(ci, id, rect, dim, with_mark)
		return
	var tex := _picture(rid)
	if tex == null:
		var tree := Engine.get_main_loop() as SceneTree
		if tree != null and not tree.process_frame.is_connected(ci.queue_redraw):
			tree.process_frame.connect(ci.queue_redraw, CONNECT_ONE_SHOT)
		return
	ci.set_meta("picture", tex)
	var k := minf(rect.size.x / _cell.x, rect.size.y / _cell.y)
	var size := _cell * k
	ci.draw_texture_rect(tex, Rect2(rect.get_center() - size * 0.5, size), false, Color(dim, dim, dim))
