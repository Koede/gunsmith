class_name PartPicture
extends RefCounted
## The picture of a part: a baked render when the part has a 3D model (tools/bake_previews.gd), otherwise a line drawing
## made from its data (PartSketch). The two sit on different backgrounds, so it shows which parts have a real model.

const DIR := "res://content/base/previews/"
const BG_MODEL := Color(0.27, 0.30, 0.35)
const BG_SKETCH := Color(0.09, 0.13, 0.20)

static var _pages := {}                # page number -> texture, loaded when first shown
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

static func _page(n: int) -> Texture2D:
	if not _pages.has(n):
		_pages[n] = null
		var img := Image.new()
		if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(DIR + "models_%d.bin" % n)) == OK:
			img.generate_mipmaps()
			_pages[n] = ImageTexture.create_from_image(img)
		else:
			push_error("PartPicture: picture page %d does not load" % n)
	return _pages[n]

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
	var tex := _page(int(_index[rid]) / _per_page)
	if tex == null:
		return
	var i: int = int(_index[rid]) % _per_page
	var src := Rect2(Vector2(i % _cols, i / _cols) * _cell, _cell)
	var k := minf(rect.size.x / _cell.x, rect.size.y / _cell.y)
	var size := _cell * k
	ci.draw_texture_rect_region(tex, Rect2(rect.get_center() - size * 0.5, size), src, Color(dim, dim, dim))
