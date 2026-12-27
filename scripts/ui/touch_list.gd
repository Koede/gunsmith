class_name TouchList
extends Control
## A list of drawn cells that scrolls by finger, mouse drag or wheel, with a fling. Works as a grid (scrolls up and down)
## or as a row (scrolls sideways). Only the cells in view exist, so a list of hundreds stays smooth: scrolling moves
## them, and a cell is redrawn only when it shows another item.
## `painter` is called as painter.call(cell: Control, index: int) from the cell's draw.

signal tapped(index: int)

const SLOP := 10.0              # px a finger may wander and still tap
const GAP := 6.0

var painter: Callable
var sideways := false
var count := 0
var cell_height := 114.0        # grid
var min_cell_width := 112.0     # grid: as many columns as fit
var widths: Array = []          # row: width of each cell
var offset := 0.0
var selected := -1

var _rects: Array = []
var _length := 0.0
var _cells := {}                # index -> Cell
var _spare: Array = []
var _down := false
var _dragging := false
var _down_pos := Vector2.ZERO
var _velocity := 0.0
var _last_ms := 0
var _bar: Control
var _pending := -1

class Cell extends Control:
	var list: TouchList
	var index := -1
	func _draw() -> void:
		if index >= 0 and index < list.count:
			list.painter.call(self, index)

func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP

func _ready() -> void:
	_bar = Control.new()
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.z_index = 1
	_bar.draw.connect(_draw_bar)
	add_child(_bar)
	resized.connect(relayout)
	visibility_changed.connect(relayout)
	relayout()

## Show `n` items. Keeps the scroll position unless `reset`.
func set_items(n: int, reset := false) -> void:
	count = n
	if reset:
		_pending = -1
		offset = 0.0
		_velocity = 0.0
	relayout()
	for c in _cells.values():
		c.queue_redraw()

func relayout() -> void:
	_rects.clear()
	_length = 0.0
	if sideways:
		var x := 0.0
		for i in count:
			_rects.append(Rect2(x, 0, widths[i], size.y))
			x += widths[i] + GAP
		_length = maxf(0.0, x - GAP)
	else:
		var cols := columns()
		var w := (size.x - GAP * (cols - 1)) / cols
		for i in count:
			_rects.append(Rect2((i % cols) * (w + GAP), (i / cols) * (cell_height + GAP), w, cell_height))
		if count > 0:
			_length = _rects[count - 1].end.y
	_scroll_to(offset)
	if _pending >= 0 and _view() > 0.0:
		var i := _pending
		_pending = -1
		reveal(i)

func columns() -> int:
	return maxi(1, int((size.x + GAP) / (min_cell_width + GAP)))

func _view() -> float:
	return size.x if sideways else size.y

func max_offset() -> float:
	return maxf(0.0, _length - _view())

func _scroll_to(v: float) -> void:
	offset = clampf(v, 0.0, max_offset())
	var view := Rect2(offset, 0, size.x, size.y) if sideways else Rect2(0, offset, size.x, size.y)
	var wanted := {}
	for i in _rects.size():
		if view.intersects(_rects[i]):
			wanted[i] = true
	for i in _cells.keys():
		if not wanted.has(i):
			_cells[i].visible = false
			_spare.append(_cells[i])
			_cells.erase(i)
	for i in wanted:
		var c: Cell
		if _cells.has(i):
			c = _cells[i]
		else:
			c = _spare.pop_back() if not _spare.is_empty() else _new_cell()
			_cells[i] = c
			c.visible = true
		if c.index != i or c.size != _rects[i].size:
			c.index = i
			c.size = _rects[i].size
			c.queue_redraw()
		c.position = _rects[i].position - view.position
	if _bar:
		_bar.size = size
		_bar.queue_redraw()

func _new_cell() -> Cell:
	var c := Cell.new()
	c.list = self
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	return c

## Scroll just enough to bring an item into view, with some room around it.
func reveal(i: int) -> void:
	if _view() <= 0.0 or not is_visible_in_tree():
		_pending = i             # not laid out yet
		return
	if i < 0 or i >= _rects.size():
		return
	var a: float = _rects[i].position.x if sideways else _rects[i].position.y
	var b: float = _rects[i].end.x if sideways else _rects[i].end.y
	if a < offset or b > offset + _view():
		_velocity = 0.0
		_scroll_to((a + b - _view()) * 0.5)

func redraw_all() -> void:
	for c in _cells.values():
		c.queue_redraw()

func rect_of(i: int) -> Rect2:
	var d := Vector2(offset, 0) if sideways else Vector2(0, offset)
	return Rect2(global_position + _rects[i].position - d, _rects[i].size)

func _draw_bar() -> void:
	var m := max_offset()
	if m <= 0.0 or sideways:
		return
	var h := maxf(28.0, size.y * size.y / _length)
	_bar.draw_rect(Rect2(size.x - 3.0, (size.y - h) * offset / m, 3.0, h), Color(1, 1, 1, 0.35))

func _index_at(p: Vector2) -> int:
	var q := p + (Vector2(offset, 0) if sideways else Vector2(0, offset))
	for i in _rects.size():
		if _rects[i].has_point(q):
			return i
	return -1

func _gui_input(ev: InputEvent) -> void:
	# Fingers arrive as emulated mouse events, so mouse and touch share this path.
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				_down = true
				_dragging = absf(_velocity) > 60.0       # a touch that stops a fling is not a tap
				_velocity = 0.0
				_down_pos = ev.position
				_last_ms = Time.get_ticks_msec()
			elif _down:
				_down = false
				if Time.get_ticks_msec() - _last_ms > 90:
					_velocity = 0.0
				if not _dragging:
					var i := _index_at(ev.position)
					if i >= 0:
						tapped.emit(i)
			accept_event()
		elif ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
			_scroll_to(offset - 60.0)
			accept_event()
		elif ev.pressed and ev.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
			_scroll_to(offset + 60.0)
			accept_event()
	elif ev is InputEventMouseMotion and _down:
		var d: float = ev.relative.x if sideways else ev.relative.y
		if not _dragging and (ev.position - _down_pos).length() > SLOP:
			_dragging = true
			d = (ev.position - _down_pos).x if sideways else (ev.position - _down_pos).y
		if _dragging:
			var now := Time.get_ticks_msec()
			var dt := maxf(0.008, (now - _last_ms) / 1000.0)
			_last_ms = now
			_velocity = clampf(lerpf(_velocity, -d / dt, 0.4), -4000.0, 4000.0)
			_scroll_to(offset - d)
		accept_event()

func _process(delta: float) -> void:
	if _down or absf(_velocity) < 8.0:
		return
	var before := offset
	_scroll_to(offset + _velocity * delta)
	_velocity *= exp(-delta * 3.2)
	if offset == before:
		_velocity = 0.0
