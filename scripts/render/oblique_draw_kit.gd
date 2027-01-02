class_name ObliqueDrawKit
extends RefCounted
## 精雕東方粉彩 2.5D 建築、飛簷石牌坊、連境雲橋、石燈籠、松梅垂柳與星盤幾何光場繪製庫

static var _unit_circle_18: PackedVector2Array = PackedVector2Array()
static var _terrace_mesh_cache: Dictionary = {}
static var _box_mesh_cache: Dictionary = {}
static var _bridge_mesh_cache: Dictionary = {}
const MAX_MESH_CACHE := 384


static func _append_quad(verts: PackedVector2Array, cols: PackedColorArray, p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, c0: Color, c1: Color, c2: Color, c3: Color) -> void:
	verts.append(p0); verts.append(p1); verts.append(p2)
	verts.append(p0); verts.append(p2); verts.append(p3)
	cols.append(c0); cols.append(c1); cols.append(c2)
	cols.append(c0); cols.append(c2); cols.append(c3)


static func _append_rect(verts: PackedVector2Array, cols: PackedColorArray, r: Rect2, c: Color) -> void:
	var p0 := r.position
	var p1 := Vector2(r.end.x, r.position.y)
	var p2 := r.end
	var p3 := Vector2(r.position.x, r.end.y)
	_append_quad(verts, cols, p0, p1, p2, p3, c, c, c, c)


static func _append_rect_outline(verts: PackedVector2Array, cols: PackedColorArray, r: Rect2, c: Color, t: float = 1.0) -> void:
	_append_rect(verts, cols, Rect2(r.position.x, r.position.y, r.size.x, t), c)
	_append_rect(verts, cols, Rect2(r.position.x, r.end.y - t, r.size.x, t), c)
	_append_rect(verts, cols, Rect2(r.position.x, r.position.y + t, t, maxf(0.0, r.size.y - t * 2.0)), c)
	_append_rect(verts, cols, Rect2(r.end.x - t, r.position.y + t, t, maxf(0.0, r.size.y - t * 2.0)), c)


static func _build_mesh_from_arrays(verts: PackedVector2Array, cols: PackedColorArray) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if verts.is_empty():
		return mesh
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_COLOR] = cols
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## 以四條實心矩形條繪製軸向邊框（與實心多邊形共用三角形批次，零 OpenGL 批次中斷）
static func draw_rect_outline(canvas: CanvasItem, r: Rect2, col: Color, t: float = 1.0) -> void:
	canvas.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, t), col, true)
	canvas.draw_rect(Rect2(r.position.x, r.end.y - t, r.size.x, t), col, true)
	var mid_h := maxf(0.0, r.size.y - t * 2.0)
	if mid_h > 0.0:
		canvas.draw_rect(Rect2(r.position.x, r.position.y + t, t, mid_h), col, true)
		canvas.draw_rect(Rect2(r.end.x - t, r.position.y + t, t, mid_h), col, true)


static func _ensure_unit_circle() -> void:
	if not _unit_circle_18.is_empty():
		return
	for i in range(18):
		var a := float(i) / 18.0 * TAU
		_unit_circle_18.append(Vector2(cos(a), sin(a)))


static func draw_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	_ensure_unit_circle()
	var pts := PackedVector2Array()
	pts.resize(18)
	for i in range(18):
		var u := _unit_circle_18[i]
		pts[i] = Vector2(center.x + u.x * rx, center.y + u.y * ry)
	canvas.draw_colored_polygon(pts, col)


static func draw_rotated_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, rot: float, col: Color) -> void:
	_ensure_unit_circle()
	var c := cos(rot)
	var s := sin(rot)
	var pts := PackedVector2Array()
	pts.resize(18)
	for i in range(18):
		var u := _unit_circle_18[i]
		var lx := u.x * rx
		var ly := u.y * ry
		pts[i] = Vector2(center.x + lx * c - ly * s, center.y + lx * s + ly * c)
	canvas.draw_colored_polygon(pts, col)


static func draw_semicircle(canvas: CanvasItem, center: Vector2, rad: float, a0: float, a1: float, col: Color, segs: int = 16) -> void:
	var pts := PackedVector2Array([center])
	for i in range(segs + 1):
		var a := lerpf(a0, a1, float(i) / float(segs))
		pts.append(center + Vector2(cos(a) * rad, sin(a) * rad))
	canvas.draw_colored_polygon(pts, col)


static func get_sorted_floors(lv: Dictionary) -> Array[Rect2]:
	if lv.has("_sorted_floors"):
		return lv["_sorted_floors"] as Array[Rect2]
	var sorted_fl: Array[Rect2] = []
	for fl in lv.get("floors", []):
		sorted_fl.append(fl as Rect2)
	sorted_fl.sort_custom(func(a: Rect2, bb: Rect2) -> bool: return a.end.y < bb.end.y)
	if not lv.is_read_only():
		lv["_sorted_floors"] = sorted_fl
	return sorted_fl


static func draw_centered_text(canvas: CanvasItem, font: Font, center: Vector2, text: String, font_size: int, col: Color, box_w: float = 160.0) -> void:
	canvas.draw_string(font, Vector2(center.x - box_w * 0.5, center.y + font_size * 0.35), text, HORIZONTAL_ALIGNMENT_CENTER, box_w, font_size, col)


static func _draw_dynamic_arrays(canvas: CanvasItem, verts: PackedVector2Array, cols: PackedColorArray) -> void:
	var n := verts.size()
	var i := 0
	while i + 5 < n:
		# 連續兩組共邊三角形（_append_quad / _append_rect）合併為單一 4 頂點 draw_polygon，免建臨時 GPU ArrayMesh
		canvas.draw_polygon(
			PackedVector2Array([verts[i], verts[i + 1], verts[i + 2], verts[i + 5]]),
			PackedColorArray([cols[i], cols[i + 1], cols[i + 2], cols[i + 5]])
		)
		i += 6


static func _is_static_cacheable(pos: Vector2, h: float) -> bool:
	return absf(pos.x - roundf(pos.x)) < 0.02 and absf(pos.y - roundf(pos.y)) < 0.02 and absf(h - roundf(h)) < 0.02


## 精雕 2.5D 浮空石台：暖陽漸層石面、微差鋪石塊紋、回紋角飾、須彌座雕簷與融霧浮柱（靜態走單一 ArrayMesh 快取，動畫過渡免沖刷快取池）
static func draw_terrace(
	canvas: CanvasItem,
	rect: Rect2,
	top_col: Color,
	side_col: Color,
	deep_col: Color,
	mist_col: Color,
	cliff_h: float = 64.0,
	ink_col: Color = Color("#20323A"),
	shade_col: Color = Color(-1, 0, 0, 0)
) -> void:
	if not _is_static_cacheable(rect.position, cliff_h):
		var dverts := PackedVector2Array()
		var dcols := PackedColorArray()
		_emit_terrace_cliff_mesh(dverts, dcols, rect, side_col, deep_col, mist_col, cliff_h, ink_col)
		_emit_terrace_top_mesh(dverts, dcols, rect, top_col, ink_col, shade_col)
		_draw_dynamic_arrays(canvas, dverts, dcols)
		if rect.size.x >= 44.0 and rect.size.y >= 36.0:
			var d_stone := SpriteKit.get_tex("tile_courtyard_stone")
			if d_stone != null:
				SpriteKit.draw_tiled_rect(canvas, d_stone, rect.grow(-6.0), 208.0, Color(top_col.r, top_col.g, top_col.b, 0.38))
		return
	var key := "T|%.1f,%.1f,%.1f,%.1f|%.1f|%d|%d|%d|%d|%d|%d" % [
		rect.position.x, rect.position.y, rect.size.x, rect.size.y, cliff_h,
		top_col.to_rgba32(), side_col.to_rgba32(), deep_col.to_rgba32(), mist_col.to_rgba32() & 0xF8F8F8FF,
		ink_col.to_rgba32(), shade_col.to_rgba32() if shade_col.r >= 0.0 else -1
	]
	var mesh: ArrayMesh = _terrace_mesh_cache.get(key, null)
	if mesh == null:
		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		_emit_terrace_cliff_mesh(verts, cols, rect, side_col, deep_col, mist_col, cliff_h, ink_col)
		_emit_terrace_top_mesh(verts, cols, rect, top_col, ink_col, shade_col)
		mesh = _build_mesh_from_arrays(verts, cols)
		if _terrace_mesh_cache.size() >= MAX_MESH_CACHE:
			_terrace_mesh_cache.clear()
		_terrace_mesh_cache[key] = mesh
	canvas.draw_mesh(mesh, null)
	if rect.size.x >= 44.0 and rect.size.y >= 36.0:
		var stone_tex := SpriteKit.get_tex("tile_courtyard_stone")
		if stone_tex != null:
			SpriteKit.draw_tiled_rect(canvas, stone_tex, rect.grow(-6.0), 208.0, Color(top_col.r, top_col.g, top_col.b, 0.38))


static func _emit_terrace_cliff_mesh(
	verts: PackedVector2Array,
	cols: PackedColorArray,
	rect: Rect2,
	side_col: Color,
	deep_col: Color,
	mist_col: Color,
	cliff_h: float,
	ink_col: Color
) -> void:
	if cliff_h <= 0.5:
		return
	var mist_fade := Color(mist_col.r, mist_col.g, mist_col.b, 0.0)
	_append_quad(
		verts, cols,
		Vector2(rect.position.x, rect.end.y),
		Vector2(rect.end.x, rect.end.y),
		Vector2(rect.end.x, rect.end.y + cliff_h),
		Vector2(rect.position.x, rect.end.y + cliff_h),
		side_col, deep_col, mist_fade, mist_fade
	)
	var ao_h := minf(11.0, cliff_h * 0.30)
	_append_rect(verts, cols, Rect2(rect.position.x, rect.end.y, rect.size.x, ao_h), Color(ink_col.r, ink_col.g, ink_col.b, 0.34))
	if cliff_h >= 24.0:
		var band_y := rect.end.y + 13.0
		_append_rect(verts, cols, Rect2(rect.position.x + 2.0, band_y - 0.8, maxf(0.0, rect.size.x - 4.0), 1.8), Color(1.0, 0.99, 0.93, 0.44))
		_append_rect(verts, cols, Rect2(rect.position.x + 2.0, band_y + 1.6, maxf(0.0, rect.size.x - 4.0), 1.6), Color(ink_col.r, ink_col.g, ink_col.b, 0.22))
	var div_count := maxi(2, int(rect.size.x / 56.0))
	var rib_h1 := maxf(0.0, cliff_h * 0.62 - ao_h)
	var rib_h2 := maxf(0.0, cliff_h * 0.46 - ao_h)
	var c_rib1 := Color(ink_col.r, ink_col.g, ink_col.b, 0.16)
	var c_rib2 := Color(1.0, 1.0, 1.0, 0.20)
	for i in range(1, div_count):
		var lx := rect.position.x + rect.size.x * (float(i) / float(div_count))
		_append_rect(verts, cols, Rect2(lx - 0.55, rect.end.y + ao_h, 1.1, rib_h1), c_rib1)
		_append_rect(verts, cols, Rect2(lx + 0.7, rect.end.y + ao_h, 1.0, rib_h2), c_rib2)


static func _emit_terrace_top_mesh(
	verts: PackedVector2Array,
	cols: PackedColorArray,
	rect: Rect2,
	top_col: Color,
	ink_col: Color,
	shade_col: Color
) -> void:
	var s_col := top_col.darkened(0.105) if shade_col.r < 0.0 else shade_col
	var mid_col := top_col.lerp(s_col, 0.46)
	_append_quad(
		verts, cols,
		rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y),
		top_col.lightened(0.05), mid_col, s_col, mid_col
	)
	if rect.size.x >= 56.0 and rect.size.y >= 46.0:
		var inner := rect.grow(-8.0)
		var cw := 48.0
		var ch := 38.0
		var cols_n := int(inner.size.x / cw)
		var rows_n := int(inner.size.y / ch)
		var c_dark := Color(ink_col.r, ink_col.g, ink_col.b, 0.052)
		var c_lite := Color(1.0, 0.99, 0.94, 0.24)
		var c_row := Color(ink_col.r, ink_col.g, ink_col.b, 0.095)
		var c_vseam := Color(ink_col.r, ink_col.g, ink_col.b, 0.070)
		var c_bevel := Color(1.0, 0.99, 0.95, 0.22)
		for r_idx in range(rows_n):
			var sy := inner.position.y + float(r_idx) * ch
			var sh := minf(ch, inner.end.y - sy)
			var x_off := (cw * 0.5) if (r_idx % 2 == 1) else 0.0
			for c_idx in range(cols_n + 1):
				var sx := inner.position.x + float(c_idx) * cw - x_off
				var x0 := maxf(inner.position.x, sx)
				var x1 := minf(inner.end.x, sx + cw)
				if x1 - x0 < 6.0:
					continue
				var hash_v := fmod(sin(float(c_idx * 17 + r_idx * 31)) * 43758.5, 1.0)
				if hash_v > 0.54:
					_append_rect(verts, cols, Rect2(x0 + 1.0, sy + 1.0, x1 - x0 - 2.0, sh - 2.0), c_dark)
				elif hash_v < 0.24:
					_append_rect(verts, cols, Rect2(x0 + 1.0, sy + 1.0, x1 - x0 - 2.0, sh - 2.0), c_lite)
				if x0 > inner.position.x + 1.0:
					_append_rect(verts, cols, Rect2(x0 - 0.5, sy, 1.0, sh), c_vseam)
			if r_idx > 0:
				_append_rect(verts, cols, Rect2(inner.position.x, sy - 0.5, inner.size.x, 1.0), c_row)
				_append_rect(verts, cols, Rect2(inner.position.x, sy + 0.6, inner.size.x, 1.0), c_bevel)
	_append_rect(verts, cols, Rect2(rect.position.x, rect.position.y - 1.0, rect.size.x, 2.2), Color(1.0, 0.99, 0.94, 0.90))
	_append_rect(verts, cols, Rect2(rect.position.x - 0.8, rect.position.y, 1.8, rect.size.y), Color(1.0, 0.99, 0.94, 0.60))
	_append_rect(verts, cols, Rect2(rect.position.x, rect.end.y - 1.4, rect.size.x, 2.0), Color(ink_col.r, ink_col.g, ink_col.b, 0.36))
	_append_rect(verts, cols, Rect2(rect.end.x - 1.6, rect.position.y, 1.6, rect.size.y), Color(ink_col.r, ink_col.g, ink_col.b, 0.24))
	if rect.size.x >= 52.0 and rect.size.y >= 46.0:
		var inset := rect.grow(-7.0)
		_append_rect_outline(verts, cols, inset, Color(ink_col.r, ink_col.g, ink_col.b, 0.12), 1.0)
		# 暖陽內緣斜光亮邊（單次烘焙入靜態 ArrayMesh，每幀零成本拉出浮雕石板立體層次）
		_append_rect(verts, cols, Rect2(inset.position.x + 1.0, inset.position.y + 1.0, maxf(0.0, inset.size.x - 2.0), 1.4), Color(1.0, 0.98, 0.91, 0.34))
		_append_rect(verts, cols, Rect2(inset.position.x + 1.0, inset.position.y + 1.0, 1.4, maxf(0.0, inset.size.y - 2.0)), Color(1.0, 0.98, 0.91, 0.22))
		var fcol := Color(ink_col.r, ink_col.g, ink_col.b, 0.22)
		var gdot := Color(0.84, 0.67, 0.36, 0.36)
		var s := 10.0
		var flen := s - 3.0
		# Top-left, Top-right, Bottom-right, Bottom-left corner frets + subtle gilded corner pins
		_append_rect(verts, cols, Rect2(inset.position.x + 3.0, inset.position.y + 2.4, flen, 1.2), fcol)
		_append_rect(verts, cols, Rect2(inset.position.x + 2.4, inset.position.y + 3.0, 1.2, flen), fcol)
		_append_rect(verts, cols, Rect2(inset.position.x + 4.4, inset.position.y + 4.4, 2.2, 2.2), gdot)
		_append_rect(verts, cols, Rect2(inset.end.x - s, inset.position.y + 2.4, flen, 1.2), fcol)
		_append_rect(verts, cols, Rect2(inset.end.x - 3.6, inset.position.y + 3.0, 1.2, flen), fcol)
		_append_rect(verts, cols, Rect2(inset.end.x - 6.6, inset.position.y + 4.4, 2.2, 2.2), gdot)
		_append_rect(verts, cols, Rect2(inset.end.x - s, inset.end.y - 3.6, flen, 1.2), fcol)
		_append_rect(verts, cols, Rect2(inset.end.x - 3.6, inset.end.y - s, 1.2, flen), fcol)
		_append_rect(verts, cols, Rect2(inset.end.x - 6.6, inset.end.y - 6.6, 2.2, 2.2), gdot)
		_append_rect(verts, cols, Rect2(inset.position.x + 3.0, inset.end.y - 3.6, flen, 1.2), fcol)
		_append_rect(verts, cols, Rect2(inset.position.x + 2.4, inset.end.y - s, 1.2, flen), fcol)
		_append_rect(verts, cols, Rect2(inset.position.x + 4.4, inset.end.y - 6.6, 2.2, 2.2), gdot)


static func draw_terrace_cliff(
	canvas: CanvasItem,
	rect: Rect2,
	side_col: Color,
	deep_col: Color,
	mist_col: Color,
	cliff_h: float = 64.0,
	ink_col: Color = Color("#20323A")
) -> void:
	var mist_q: int = mist_col.to_rgba32() & 0xF8F8F8FF
	var key := "C|%.1f,%.1f,%.1f,%.1f|%.1f|%d|%d|%d|%d" % [
		rect.position.x, rect.position.y, rect.size.x, rect.size.y, cliff_h,
		side_col.to_rgba32(), deep_col.to_rgba32(), mist_q, ink_col.to_rgba32()
	]
	var mesh: ArrayMesh = _terrace_mesh_cache.get(key, null)
	if mesh == null:
		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		_emit_terrace_cliff_mesh(verts, cols, rect, side_col, deep_col, mist_col, cliff_h, ink_col)
		mesh = _build_mesh_from_arrays(verts, cols)
		if _terrace_mesh_cache.size() >= MAX_MESH_CACHE:
			_terrace_mesh_cache.clear()
		_terrace_mesh_cache[key] = mesh
	canvas.draw_mesh(mesh, null)


static func draw_terrace_top(
	canvas: CanvasItem,
	rect: Rect2,
	top_col: Color,
	ink_col: Color = Color("#20323A"),
	shade_col: Color = Color(-1, 0, 0, 0)
) -> void:
	var key := "P|%.1f,%.1f,%.1f,%.1f|%d|%d|%d" % [
		rect.position.x, rect.position.y, rect.size.x, rect.size.y,
		top_col.to_rgba32(), ink_col.to_rgba32(), shade_col.to_rgba32() if shade_col.r >= 0.0 else -1
	]
	var mesh: ArrayMesh = _terrace_mesh_cache.get(key, null)
	if mesh == null:
		var verts := PackedVector2Array()
		var cols := PackedColorArray()
		_emit_terrace_top_mesh(verts, cols, rect, top_col, ink_col, shade_col)
		mesh = _build_mesh_from_arrays(verts, cols)
		if _terrace_mesh_cache.size() >= MAX_MESH_CACHE:
			_terrace_mesh_cache.clear()
		_terrace_mesh_cache[key] = mesh
	canvas.draw_mesh(mesh, null)
	if rect.size.x >= 44.0 and rect.size.y >= 36.0:
		var stone_tex_top := SpriteKit.get_tex("tile_courtyard_stone")
		if stone_tex_top != null:
			SpriteKit.draw_tiled_rect(canvas, stone_tex_top, rect.grow(-6.0), 208.0, Color(top_col.r, top_col.g, top_col.b, 0.38))


## 精雕 2.5D 立體牆體與高柱（單一 ArrayMesh 保留式快取；半透明或動態高度轉場時自動走零批次中斷路徑）
static func draw_extruded_box(
	canvas: CanvasItem,
	footprint: Rect2,
	height_px: float,
	top_col: Color,
	front_col: Color,
	ink_col: Color,
	with_window: bool = false,
	alpha: float = 1.0,
	with_tiles: bool = false
) -> void:
	if height_px <= 0.8:
		var flat_col := Color(top_col.r, top_col.g, top_col.b, top_col.a * alpha)
		canvas.draw_rect(footprint, flat_col, true)
		draw_rect_outline(canvas, footprint, Color(ink_col.r, ink_col.g, ink_col.b, 0.14 * alpha), 1.0)
		return

	if alpha >= 0.99 and _is_static_cacheable(footprint.position, height_px):
		var key := "B|%.1f,%.1f,%.1f,%.1f|%.1f|%d|%d|%d|%d|%d" % [
			footprint.position.x, footprint.position.y, footprint.size.x, footprint.size.y, height_px,
			top_col.to_rgba32(), front_col.to_rgba32(), ink_col.to_rgba32(),
			1 if with_window else 0, 1 if with_tiles else 0
		]
		var mesh: ArrayMesh = _box_mesh_cache.get(key, null)
		if mesh == null:
			var verts := PackedVector2Array()
			var cols := PackedColorArray()
			_emit_extruded_box_mesh(verts, cols, footprint, height_px, top_col, front_col, ink_col, with_window, 1.0, with_tiles)
			mesh = _build_mesh_from_arrays(verts, cols)
			if _box_mesh_cache.size() >= MAX_MESH_CACHE:
				_box_mesh_cache.clear()
			_box_mesh_cache[key] = mesh
		canvas.draw_mesh(mesh, null)
		if footprint.size.x >= 20.0 and footprint.size.y >= 14.0:
			var w_stone := SpriteKit.get_tex("tile_courtyard_stone")
			if w_stone != null:
				var top_r_w := Rect2(footprint.position + Vector2(0.0, -height_px), footprint.size)
				SpriteKit.draw_tiled_rect(canvas, w_stone, top_r_w, 160.0, Color(top_col.r, top_col.g, top_col.b, 0.22))
				if height_px >= 12.0:
					var front_r_w := Rect2(footprint.position.x, footprint.end.y - height_px, footprint.size.x, height_px)
					SpriteKit.draw_tiled_rect(canvas, w_stone, front_r_w, 160.0, Color(front_col.r, front_col.g, front_col.b, 0.15))
		return

	var dverts := PackedVector2Array()
	var dcols := PackedColorArray()
	_emit_extruded_box_mesh(dverts, dcols, footprint, height_px, top_col, front_col, ink_col, with_window, alpha, with_tiles)
	_draw_dynamic_arrays(canvas, dverts, dcols)
	if alpha > 0.25 and footprint.size.x >= 20.0 and footprint.size.y >= 14.0:
		var dw_stone := SpriteKit.get_tex("tile_courtyard_stone")
		if dw_stone != null:
			var top_r_dw := Rect2(footprint.position + Vector2(0.0, -height_px), footprint.size)
			SpriteKit.draw_tiled_rect(canvas, dw_stone, top_r_dw, 160.0, Color(top_col.r, top_col.g, top_col.b, 0.22 * alpha))
			if height_px >= 12.0:
				var front_r_dw := Rect2(footprint.position.x, footprint.end.y - height_px, footprint.size.x, height_px)
				SpriteKit.draw_tiled_rect(canvas, dw_stone, front_r_dw, 160.0, Color(front_col.r, front_col.g, front_col.b, 0.15 * alpha))


static func _emit_extruded_box_mesh(
	verts: PackedVector2Array,
	cols: PackedColorArray,
	footprint: Rect2,
	height_px: float,
	top_col: Color,
	front_col: Color,
	ink_col: Color,
	with_window: bool,
	alpha: float,
	with_tiles: bool
) -> void:
	var sh_far := Vector2(height_px * 0.44, height_px * 0.48)
	var sh_near := Vector2(height_px * 0.24, height_px * 0.28)
	_append_rect(verts, cols, Rect2(footprint.position + sh_far, footprint.size), Color(ink_col.r, ink_col.g, ink_col.b, 0.065 * alpha))
	_append_rect(verts, cols, Rect2(footprint.position + sh_near, footprint.size), Color(ink_col.r, ink_col.g, ink_col.b, 0.11 * alpha))

	var front_rect := Rect2(Vector2(footprint.position.x, footprint.end.y - height_px), Vector2(footprint.size.x, height_px))
	var f_top := Color(front_col.r, front_col.g, front_col.b, alpha)
	var f_dark := front_col.darkened(0.16)
	var f_bot := Color(f_dark.r, f_dark.g, f_dark.b, alpha)
	_append_quad(verts, cols, front_rect.position, Vector2(front_rect.end.x, front_rect.position.y), front_rect.end, Vector2(front_rect.position.x, front_rect.end.y), f_top, f_top, f_bot, f_bot)
	_append_rect(verts, cols, Rect2(front_rect.position, Vector2(front_rect.size.x, minf(4.0, height_px * 0.2))), Color(ink_col.r, ink_col.g, ink_col.b, 0.18 * alpha))
	_append_rect(verts, cols, Rect2(Vector2(front_rect.position.x, front_rect.end.y - 3.0), Vector2(front_rect.size.x, 3.0)), Color(ink_col.r, ink_col.g, ink_col.b, 0.24 * alpha))

	if front_rect.size.x >= 56.0 and not with_window:
		var pil_h := maxf(0.0, front_rect.size.y - 7.0)
		var c_p1 := Color(ink_col.r, ink_col.g, ink_col.b, 0.14 * alpha)
		var c_p2 := Color(1.0, 1.0, 1.0, 0.16 * alpha)
		var px := front_rect.position.x + 36.0
		while px < front_rect.end.x - 16.0:
			_append_rect(verts, cols, Rect2(px - 0.5, front_rect.position.y + 4.0, 1.0, pil_h), c_p1)
			_append_rect(verts, cols, Rect2(px + 0.7, front_rect.position.y + 4.0, 1.0, pil_h), c_p2)
			px += 42.0

	var top_rect := Rect2(footprint.position - Vector2(0.0, height_px), footprint.size)
	var tl := top_col.lightened(0.05)
	var td := top_col.darkened(0.05)
	var tc_hi := Color(tl.r, tl.g, tl.b, alpha)
	var tc_lo := Color(td.r, td.g, td.b, alpha)
	_append_quad(verts, cols, top_rect.position, Vector2(top_rect.end.x, top_rect.position.y), top_rect.end, Vector2(top_rect.position.x, top_rect.end.y), tc_hi, tc_hi, tc_lo, tc_lo)
	_append_rect_outline(verts, cols, top_rect, Color(ink_col.r, ink_col.g, ink_col.b, 0.22 * alpha), 1.0)
	_append_rect(verts, cols, Rect2(top_rect.position.x, top_rect.position.y - 0.7, top_rect.size.x, 1.4), Color(1.0, 0.99, 0.96, 0.78 * alpha))

	if with_tiles and top_rect.size.x >= 28.0 and top_rect.size.y >= 16.0:
		var c_ridge := Color(1.0, 0.99, 0.95, 0.55 * alpha)
		var c_tile := Color(ink_col.r, ink_col.g, ink_col.b, 0.10 * alpha)
		if top_rect.size.x >= top_rect.size.y:
			var my := top_rect.position.y + top_rect.size.y * 0.5
			_append_rect(verts, cols, Rect2(top_rect.position.x + 3.0, my - 0.75, maxf(0.0, top_rect.size.x - 6.0), 1.5), c_ridge)
			var tx := top_rect.position.x + 16.0
			while tx < top_rect.end.x - 8.0:
				_append_rect(verts, cols, Rect2(tx - 0.5, top_rect.position.y + 2.0, 1.0, maxf(0.0, top_rect.size.y - 4.0)), c_tile)
				tx += 16.0
		else:
			var mx := top_rect.position.x + top_rect.size.x * 0.5
			_append_rect(verts, cols, Rect2(mx - 0.75, top_rect.position.y + 3.0, 1.5, maxf(0.0, top_rect.size.y - 6.0)), c_ridge)
			var ty := top_rect.position.y + 16.0
			while ty < top_rect.end.y - 8.0:
				_append_rect(verts, cols, Rect2(top_rect.position.x + 2.0, ty - 0.5, maxf(0.0, top_rect.size.x - 4.0), 1.0), c_tile)
				ty += 16.0
	elif top_rect.size.x >= 18.0 and top_rect.size.y >= 18.0:
		_append_rect_outline(verts, cols, top_rect.grow(-4.0), Color(ink_col.r, ink_col.g, ink_col.b, 0.12 * alpha), 1.0)

	if with_window and height_px >= 24.0 and footprint.size.x >= 20.0:
		var wx := footprint.position.x + footprint.size.x * 0.5 - 2.6
		var wy := footprint.end.y - height_px * 0.74
		var wh := height_px * 0.44
		_append_rect(verts, cols, Rect2(wx, wy, 5.2, wh), Color(ink_col.r, ink_col.g, ink_col.b, 0.52 * alpha))
		_append_rect(verts, cols, Rect2(wx - 1.5, wy + wh + 0.3, 8.2, 1.4), Color(0.95, 0.84, 0.62, 0.65 * alpha))


## 無縫多段連境石橋（統一融合成單一連續石面，支援「境成開橋」由南向北逐節凝雲顯化演出！）
static func draw_seamless_bridge_chain(
	canvas: CanvasItem,
	rects: Array,
	top_col: Color,
	side_col: Color,
	deep_col: Color,
	mist_col: Color,
	gold_col: Color,
	ink_col: Color,
	unlocked: bool,
	time_sec: float,
	y_items: Array[Dictionary],
	reveal_t: float = 1.0,
	north_lip_y: float = -999999.0
) -> void:
	if not unlocked or rects.is_empty():
		return

	var full_rects: Array[Rect2] = []
	var min_y := 999999.0
	var max_y := -999999.0
	for rr in rects:
		var r: Rect2 = rr
		full_rects.append(r)
		min_y = minf(min_y, r.position.y)
		max_y = maxf(max_y, r.end.y)

	var clip_top_y := maxf(min_y, north_lip_y - 2.0) if north_lip_y > -900000.0 else min_y
	var revealing := reveal_t < 0.995
	var rt := clampf(reveal_t, 0.0, 1.0)
	var ease_r := rt * rt * (3.0 - 2.0 * rt)
	var y_front := lerpf(max_y, clip_top_y, ease_r) if revealing else (clip_top_y - 10.0)

	var typed_rects: Array[Rect2] = []
	for r in full_rects:
		var top_limit := maxf(clip_top_y, y_front) if revealing else clip_top_y
		if r.end.y <= top_limit:
			continue
		var ny := maxf(r.position.y, top_limit)
		var nh := r.end.y - ny
		if nh > 2.0:
			typed_rects.append(Rect2(r.position.x, ny, r.size.x, nh))
	if typed_rects.is_empty():
		return

	var cliff_h := 44.0
	var mist_fade := Color(mist_col.r, mist_col.g, mist_col.b, 0.0)
	var s_col := top_col.darkened(0.05)
	var mid_col := top_col.lerp(s_col, 0.48)
	var north_cut := (north_lip_y + 4.0) if north_lip_y > -900000.0 else (min_y + 18.0)
	var south_cut := max_y - 16.0
	var rail_top := top_col.lightened(0.05)

	# 靜態已開通雲橋快取路徑：單次 ArrayMesh 繪製全橋石崖＋橋面＋玉帶＋台階，零每幀 16px 切片與 6px 欄杆步進！
	if not revealing:
		var mist_q: int = mist_col.to_rgba32() & 0xF8F8F8FF
		var bkey := "BR|%d|%.1f,%.1f|%.1f|%d|%d|%d|%d|%d|%d" % [
			typed_rects.size(), min_y, max_y, north_lip_y,
			top_col.to_rgba32(), side_col.to_rgba32(), deep_col.to_rgba32(),
			mist_q, gold_col.to_rgba32(), ink_col.to_rgba32()
		]
		var cached: Dictionary = _bridge_mesh_cache.get(bkey, {})
		if cached.is_empty():
			var bverts := PackedVector2Array()
			var bcols := PackedColorArray()
			for r in typed_rects:
				var segs_c := maxi(1, ceili(r.size.x / 16.0))
				for i in range(segs_c):
					var sx := r.position.x + r.size.x * (float(i) / float(segs_c))
					var ex := r.position.x + r.size.x * (float(i + 1) / float(segs_c))
					if _pt_in_rects(Vector2((sx + ex) * 0.5, r.end.y + 4.0), typed_rects):
						continue
					_append_quad(bverts, bcols,
						Vector2(sx, r.end.y), Vector2(ex + 0.5, r.end.y),
						Vector2(ex + 0.5, r.end.y + cliff_h), Vector2(sx, r.end.y + cliff_h),
						side_col, deep_col, mist_fade, mist_fade)
					_append_rect(bverts, bcols, Rect2(sx, r.end.y, ex - sx + 0.5, 6.0), Color(ink_col.r, ink_col.g, ink_col.b, 0.20))
			for r in typed_rects:
				_append_quad(bverts, bcols,
					r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y),
					top_col.lightened(0.02), mid_col, s_col, mid_col)
			for r in typed_rects:
				var vertical := r.size.y >= r.size.x
				if vertical:
					var mid_x := r.get_center().x
					_append_rect(bverts, bcols, Rect2(mid_x - 12.0, r.position.y + 4.0, 24.0, r.size.y - 8.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.09))
					var sy := r.position.y + 18.0
					var step_col := Color(ink_col.r, ink_col.g, ink_col.b, 0.075)
					while sy < r.end.y - 12.0:
						_append_rect(bverts, bcols, Rect2(r.position.x + 12.0, sy - 0.5, r.size.x - 24.0, 1.0), step_col)
						sy += 24.0
				else:
					var mid_y := r.get_center().y
					_append_rect(bverts, bcols, Rect2(r.position.x + 36.0, mid_y - 12.0, r.size.x - 72.0, 24.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.09))
					var sx := r.position.x + 24.0
					var step_col_h := Color(ink_col.r, ink_col.g, ink_col.b, 0.075)
					while sx < r.end.x - 20.0:
						if not _pt_in_rects(Vector2(sx, r.position.y - 6.0), typed_rects) and not _pt_in_rects(Vector2(sx, r.end.y + 6.0), typed_rects):
							_append_rect(bverts, bcols, Rect2(sx - 0.5, r.position.y + 12.0, 1.0, r.size.y - 24.0), step_col_h)
						sx += 24.0
			if north_lip_y > -900000.0:
				for r in typed_rects:
					if absf(r.position.y - clip_top_y) < 4.0:
						_append_rect(bverts, bcols, Rect2(r.position.x + 2.0, north_lip_y - 2.0, r.size.x - 4.0, 4.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.22))
						_append_rect(bverts, bcols, Rect2(r.position.x + 2.0, north_lip_y + 1.5, r.size.x - 4.0, 1.0), Color(ink_col.r, ink_col.g, ink_col.b, 0.14))
			var static_y_rails: Array[Dictionary] = []
			var static_draw_rails: Array[Rect2] = []
			for r in typed_rects:
				var vertical := r.size.y >= r.size.x
				if vertical:
					var y0 := maxf(r.position.y + 2.0, north_cut)
					var y1 := minf(r.end.y - 2.0, south_cut)
					if y1 > y0 + 4.0:
						_collect_vertical_rail_runs(typed_rects, r.position.x + 2.0, r.position.x - 6.0, y0, y1, static_draw_rails)
						_collect_vertical_rail_runs(typed_rects, r.end.x - 8.0, r.end.x + 6.0, y0, y1, static_draw_rails)
				else:
					_collect_horizontal_rail_runs(typed_rects, r.position.y + 2.0, r.position.y - 6.0, r.position.x + 2.0, r.end.x - 2.0, rail_top, side_col, ink_col, static_draw_rails, static_y_rails, false)
					_collect_horizontal_rail_runs(typed_rects, r.end.y - 8.0, r.end.y + 6.0, r.position.x + 2.0, r.end.x - 2.0, rail_top, side_col, ink_col, static_draw_rails, static_y_rails, true)
					_collect_vertical_rail_runs(typed_rects, r.position.x + 2.0, r.position.x - 6.0, r.position.y + 2.0, r.end.y - 2.0, static_draw_rails)
					_collect_vertical_rail_runs(typed_rects, r.end.x - 8.0, r.end.x + 6.0, r.position.y + 2.0, r.end.y - 2.0, static_draw_rails)
			for rr_b in static_draw_rails:
				_emit_extruded_box_mesh(bverts, bcols, rr_b, 10.0, rail_top, side_col, ink_col, false, 1.0, false)
			var bmesh := _build_mesh_from_arrays(bverts, bcols)
			if _bridge_mesh_cache.size() >= 64:
				_bridge_mesh_cache.clear()
			cached = {"mesh": bmesh, "y_rails": static_y_rails}
			_bridge_mesh_cache[bkey] = cached
		canvas.draw_mesh(cached["mesh"] as ArrayMesh, null)
		var br_stone_c := SpriteKit.get_tex("tile_courtyard_stone")
		if br_stone_c != null:
			for r in typed_rects:
				SpriteKit.draw_tiled_rect(canvas, br_stone_c, r, 180.0, Color(top_col.r, top_col.g, top_col.b, 0.30))
		for yr in cached["y_rails"]:
			y_items.append(yr)
		return

	# Pass 1：開橋動畫中（revealing == true）即時動態繪製
	for r in typed_rects:
		var segs := maxi(1, ceili(r.size.x / 16.0))
		for i in range(segs):
			var sx := r.position.x + r.size.x * (float(i) / float(segs))
			var ex := r.position.x + r.size.x * (float(i + 1) / float(segs))
			var probe := Vector2((sx + ex) * 0.5, r.end.y + 4.0)
			if _pt_in_rects(probe, typed_rects):
				continue
			var pts := PackedVector2Array([
				Vector2(sx, r.end.y),
				Vector2(ex + 0.5, r.end.y),
				Vector2(ex + 0.5, r.end.y + cliff_h),
				Vector2(sx, r.end.y + cliff_h),
			])
			canvas.draw_polygon(pts, PackedColorArray([side_col, deep_col, mist_fade, mist_fade]))
			canvas.draw_rect(Rect2(sx, r.end.y, ex - sx + 0.5, 6.0), Color(ink_col.r, ink_col.g, ink_col.b, 0.20), true)

	# Pass 2：統一平坦青石橋面（全段齊平無內縫、中央淡金玉帶與橫／縱青石板台階）
	for r in typed_rects:
		var top_pts := PackedVector2Array([
			r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y),
		])
		canvas.draw_polygon(top_pts, PackedColorArray([top_col.lightened(0.02), mid_col, s_col, mid_col]))
		var br_stone := SpriteKit.get_tex("tile_courtyard_stone")
		if br_stone != null:
			SpriteKit.draw_tiled_rect(canvas, br_stone, r, 180.0, Color(top_col.r, top_col.g, top_col.b, 0.30))

	# 橋面台階細紋與淡金中軸玉帶
	for r in typed_rects:
		var vertical := r.size.y >= r.size.x
		if vertical:
			var mid_x := r.get_center().x
			canvas.draw_rect(Rect2(mid_x - 12.0, r.position.y + 4.0, 24.0, r.size.y - 8.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.09), true)
			var sy := r.position.y + 18.0
			var step_col := Color(ink_col.r, ink_col.g, ink_col.b, 0.075)
			while sy < r.end.y - 12.0:
				canvas.draw_rect(Rect2(r.position.x + 12.0, sy - 0.5, r.size.x - 24.0, 1.0), step_col, true)
				sy += 24.0
		else:
			var mid_y := r.get_center().y
			canvas.draw_rect(Rect2(r.position.x + 36.0, mid_y - 12.0, r.size.x - 72.0, 24.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.09), true)
			var sx := r.position.x + 24.0
			var step_col_h := Color(ink_col.r, ink_col.g, ink_col.b, 0.075)
			while sx < r.end.x - 20.0:
				if not _pt_in_rects(Vector2(sx, r.position.y - 6.0), typed_rects) and not _pt_in_rects(Vector2(sx, r.end.y + 6.0), typed_rects):
					canvas.draw_rect(Rect2(sx - 0.5, r.position.y + 12.0, 1.0, r.size.y - 24.0), step_col_h, true)
				sx += 24.0

	# Pass 3：僅沿真實暴露於外部之橋緣繪製 3D 石欄干與望柱（北端齊平止於北境南門唇緣外側 4px，徹底根絕橋欄刺入北庭院地面！）
	if north_lip_y > -900000.0 and not revealing:
		for r in typed_rects:
			if absf(r.position.y - clip_top_y) < 4.0:
				canvas.draw_rect(Rect2(r.position.x + 2.0, north_lip_y - 2.0, r.size.x - 4.0, 4.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.22), true)
				canvas.draw_rect(Rect2(r.position.x + 2.0, north_lip_y + 1.5, r.size.x - 4.0, 1.0), Color(ink_col.r, ink_col.g, ink_col.b, 0.14), true)

	for r in typed_rects:
		var vertical := r.size.y >= r.size.x
		if vertical:
			var y0 := maxf(r.position.y + 2.0, north_cut)
			var y1 := minf(r.end.y - 2.0, south_cut)
			if y1 > y0 + 4.0:
				_emit_vertical_rail_runs(canvas, typed_rects, r.position.x + 2.0, r.position.x - 6.0, y0, y1, rail_top, side_col, ink_col)
				_emit_vertical_rail_runs(canvas, typed_rects, r.end.x - 8.0, r.end.x + 6.0, y0, y1, rail_top, side_col, ink_col)
		else:
			_emit_horizontal_rail_runs(canvas, typed_rects, r.position.y + 2.0, r.position.y - 6.0, r.position.x + 2.0, r.end.x - 2.0, rail_top, side_col, ink_col, y_items, false)
			_emit_horizontal_rail_runs(canvas, typed_rects, r.end.y - 8.0, r.end.y + 6.0, r.position.x + 2.0, r.end.x - 2.0, rail_top, side_col, ink_col, y_items, true)
			# 補齊橫向折角橋段暴露於外側之左右端頭短欄干（封閉 L/Z 轉角外緣缺口）
			_emit_vertical_rail_runs(canvas, typed_rects, r.position.x + 2.0, r.position.x - 6.0, r.position.y + 2.0, r.end.y - 2.0, rail_top, side_col, ink_col)
			_emit_vertical_rail_runs(canvas, typed_rects, r.end.x - 8.0, r.end.x + 6.0, r.position.y + 2.0, r.end.y - 2.0, rail_top, side_col, ink_col)

	# 境成開橋逐節凝雲成石之金霧前鋒與飄散光屑
	if revealing:
		var front_alpha := sin(clampf(reveal_t, 0.0, 1.0) * PI)
		for r in typed_rects:
			if absf(r.position.y - y_front) < 4.0:
				var cx := r.get_center().x
				canvas.draw_rect(Rect2(r.position.x - 6.0, y_front - 14.0, r.size.x + 12.0, 24.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.24 * front_alpha), true)
				canvas.draw_line(Vector2(r.position.x - 4.0, y_front), Vector2(r.end.x + 4.0, y_front), Color(1.0, 0.96, 0.80, 0.86 * front_alpha), 2.8, true)
				for k in range(7):
					var kf := (float(k) + 0.5) / 7.0
					var mx := lerpf(r.position.x + 4.0, r.end.x - 4.0, kf)
					var my := y_front - 6.0 - fmod(time_sec * 42.0 + float(k) * 9.3, 28.0)
					canvas.draw_circle(Vector2(mx, my), 2.4, Color(1.0, 0.95, 0.78, 0.78 * front_alpha))
				canvas.draw_arc(Vector2(cx, y_front), 26.0 + 18.0 * (1.0 - ease_r), 0.0, TAU, 28, Color(gold_col.r, gold_col.g, gold_col.b, 0.45 * front_alpha), 1.6, true)


static func _pt_in_rects(p: Vector2, rects: Array[Rect2]) -> bool:
	for r in rects:
		if r.has_point(p):
			return true
	return false


static func _collect_vertical_rail_runs(
	all_rects: Array[Rect2], rail_x: float, probe_x: float, y0: float, y1: float,
	out_rects: Array[Rect2]
) -> void:
	var step := 6.0
	var count := maxi(1, ceili((y1 - y0) / step))
	var in_run := false
	var run_start := y0
	for i in range(count):
		var seg_y0 := y0 + float(i) * step
		var seg_y1 := minf(y1, seg_y0 + step)
		var exposed := not _pt_in_rects(Vector2(probe_x, (seg_y0 + seg_y1) * 0.5), all_rects)
		if exposed and not in_run:
			in_run = true
			run_start = seg_y0
		elif not exposed and in_run:
			if seg_y0 - run_start >= 6.0:
				out_rects.append(Rect2(rail_x, run_start, 6.0, seg_y0 - run_start))
			in_run = false
	if in_run and y1 - run_start >= 6.0:
		out_rects.append(Rect2(rail_x, run_start, 6.0, y1 - run_start))


static func _collect_horizontal_rail_runs(
	all_rects: Array[Rect2], rail_y: float, probe_y: float, x0: float, x1: float,
	rail_top: Color, side_col: Color, ink_col: Color,
	out_rects: Array[Rect2], out_y_items: Array[Dictionary], push_to_y: bool
) -> void:
	var step := 6.0
	var count := maxi(1, ceili((x1 - x0) / step))
	var in_run := false
	var run_start := x0
	for i in range(count):
		var seg_x0 := x0 + float(i) * step
		var seg_x1 := minf(x1, seg_x0 + step)
		var exposed := not _pt_in_rects(Vector2((seg_x0 + seg_x1) * 0.5, probe_y), all_rects)
		if exposed and not in_run:
			in_run = true
			run_start = seg_x0
		elif not exposed and in_run:
			if seg_x0 - run_start >= 6.0:
				var r_run := Rect2(run_start, rail_y, seg_x0 - run_start, 6.0)
				if push_to_y:
					out_y_items.append({"y": r_run.end.y, "kind": "box", "rect": r_run, "h": 10.0, "top": rail_top, "front": side_col, "ink": ink_col, "win": false, "tiles": false})
				else:
					out_rects.append(r_run)
			in_run = false
	if in_run and x1 - run_start >= 6.0:
		var r_end := Rect2(run_start, rail_y, x1 - run_start, 6.0)
		if push_to_y:
			out_y_items.append({"y": r_end.end.y, "kind": "box", "rect": r_end, "h": 10.0, "top": rail_top, "front": side_col, "ink": ink_col, "win": false, "tiles": false})
		else:
			out_rects.append(r_end)


static func _emit_vertical_rail_runs(
	canvas: CanvasItem, all_rects: Array[Rect2], rail_x: float, probe_x: float, y0: float, y1: float,
	rail_top: Color, side_col: Color, ink_col: Color
) -> void:
	var step := 6.0
	var count := maxi(1, ceili((y1 - y0) / step))
	var in_run := false
	var run_start := y0
	for i in range(count + 1):
		var cy := lerpf(y0, y1, float(i) / float(count))
		var exposed := false
		if i < count:
			var mid_y := lerpf(y0, y1, (float(i) + 0.5) / float(count))
			exposed = not _pt_in_rects(Vector2(probe_x, mid_y), all_rects)
		if exposed and not in_run:
			in_run = true
			run_start = cy
		elif not exposed and in_run:
			in_run = false
			if cy - run_start >= 8.0:
				var rail_r := Rect2(rail_x, run_start, 6.0, cy - run_start)
				draw_extruded_box(canvas, rail_r, 10.0, rail_top, side_col, ink_col, false, 1.0)
				var py := run_start + 18.0
				while py < cy - 14.0:
					draw_extruded_box(canvas, Rect2(rail_x - 2.0, py - 5.0, 10.0, 10.0), 15.0, rail_top.lightened(0.03), side_col, ink_col, false, 1.0)
					py += 74.0


static func _emit_horizontal_rail_runs(
	canvas: CanvasItem, all_rects: Array[Rect2], rail_y: float, probe_y: float, x0: float, x1: float,
	rail_top: Color, side_col: Color, ink_col: Color, y_items: Array[Dictionary], push_to_ysort: bool
) -> void:
	var step := 6.0
	var count := maxi(1, ceili((x1 - x0) / step))
	var in_run := false
	var run_start := x0
	for i in range(count + 1):
		var cx := lerpf(x0, x1, float(i) / float(count))
		var exposed := false
		if i < count:
			var mid_x := lerpf(x0, x1, (float(i) + 0.5) / float(count))
			exposed = not _pt_in_rects(Vector2(mid_x, probe_y), all_rects)
		if exposed and not in_run:
			in_run = true
			run_start = cx
		elif not exposed and in_run:
			in_run = false
			if cx - run_start >= 8.0:
				var rail_r := Rect2(run_start, rail_y, cx - run_start, 6.0)
				if push_to_ysort:
					y_items.append({
						"y": rail_r.end.y,
						"kind": "box",
						"rect": rail_r,
						"h": 10.0,
						"top": rail_top,
						"front": side_col,
						"ink": ink_col,
						"win": false,
						"tiles": false,
					})
				else:
					draw_extruded_box(canvas, rail_r, 10.0, rail_top, side_col, ink_col, false, 1.0)


## 精雕東方飛簷石牌坊：拆分為「雙石柱基座」與「高挑飛簷屋頂」兩層，供行者自然穿行牌坊簷下零穿模！
static func draw_archway_pillars(
	canvas: CanvasItem,
	pos: Vector2,
	unlocked: bool,
	pal: Dictionary,
	time_sec: float
) -> void:
	var ink: Color = pal["ink"]
	var gold: Color = pal["gold"]
	var pillar_top: Color = pal.get("floor_top", pal.get("you_top", Color("#F5F2EA")))
	var pillar_front: Color = pal.get("floor_side", pal.get("you_front", Color("#A8BCBF")))

	var lx := pos.x - 56.0
	var rx := pos.x + 42.0
	var pil_tex := SpriteKit.get_tex("env_arch_pillars")
	if pil_tex != null:
		draw_ellipse(canvas, Vector2(pos.x - 46.0, pos.y + 8.0), 16.0, 6.5, Color(ink.r, ink.g, ink.b, 0.16))
		draw_ellipse(canvas, Vector2(pos.x + 46.0, pos.y + 8.0), 16.0, 6.5, Color(ink.r, ink.g, ink.b, 0.16))
		SpriteKit.draw_sprite_quad(canvas, pil_tex, pos + Vector2(0.0, -40.0), Vector2(156.0, 108.0), 0.0, false, Color.WHITE)
		if not unlocked:
			var pulse_s := 0.22 + 0.12 * sin(time_sec * 2.4)
			canvas.draw_rect(Rect2(lx + 14.0, pos.y - 44.0, rx - lx - 14.0, 44.0), Color(gold.r, gold.g, gold.b, pulse_s), true)
			draw_dashed_line(canvas, Vector2(lx + 14.0, pos.y - 20.0), Vector2(rx, pos.y - 20.0), Color(gold.r, gold.g, gold.b, 0.72), 1.6, 6.0)
		return
	draw_ellipse(canvas, Vector2(lx + 9.0, pos.y + 8.0), 14.0, 6.5, Color(ink.r, ink.g, ink.b, 0.13))
	draw_ellipse(canvas, Vector2(rx + 9.0, pos.y + 8.0), 14.0, 6.5, Color(ink.r, ink.g, ink.b, 0.13))
	for px_c in [lx, rx]:
		var col_r := Rect2(px_c, pos.y - 54.0, 14.0, 62.0)
		canvas.draw_polygon(
			PackedVector2Array([col_r.position, Vector2(col_r.end.x, col_r.position.y), col_r.end, Vector2(col_r.position.x, col_r.end.y)]),
			PackedColorArray([pillar_top, pillar_front, pillar_front.darkened(0.14), pillar_front])
		)
		draw_rect_outline(canvas, col_r, Color(ink.r, ink.g, ink.b, 0.22), 1.0)
		canvas.draw_rect(Rect2(px_c - 2.0, pos.y + 2.0, 18.0, 6.0), pillar_top.darkened(0.06), true)
		draw_rect_outline(canvas, Rect2(px_c - 2.0, pos.y + 2.0, 18.0, 6.0), Color(ink.r, ink.g, ink.b, 0.24), 1.0)

	if not unlocked:
		var pulse := 0.22 + 0.12 * sin(time_sec * 2.4)
		canvas.draw_rect(Rect2(lx + 14.0, pos.y - 44.0, rx - lx - 14.0, 44.0), Color(gold.r, gold.g, gold.b, pulse), true)
		draw_dashed_line(canvas, Vector2(lx + 14.0, pos.y - 20.0), Vector2(rx, pos.y - 20.0), Color(gold.r, gold.g, gold.b, 0.72), 1.6, 6.0)


static func draw_archway_roof(
	canvas: CanvasItem,
	pos: Vector2,
	mode: String,
	unlocked: bool,
	pal: Dictionary,
	time_sec: float
) -> void:
	var ink: Color = pal["ink"]
	var accent: Color = pal["accent"]
	var gold: Color = pal["gold"]
	var pillar_front: Color = pal.get("floor_side", pal.get("you_front", Color("#A8BCBF")))
	var lx := pos.x - 56.0
	var rx := pos.x + 42.0
	var roof_tex := SpriteKit.get_tex("env_arch_roof")
	if roof_tex != null:
		SpriteKit.draw_sprite_quad(canvas, roof_tex, pos + Vector2(0.0, -40.0), Vector2(156.0, 108.0), 0.0, false, Color.WHITE)
		var emblem_c := pos + Vector2(0.0, -61.5)
		ArtifactDrawKit.draw_chapter_emblem(canvas, emblem_c, mode, 7.6, pal, unlocked, time_sec, {"gui_ok": unlocked, "ju_ok": unlocked})
		var sway_r := sin(time_sec * 1.9) * 2.2
		for side_xr in [pos.x - 64.0, pos.x + 64.0]:
			var anchor_r := Vector2(side_xr, pos.y - 68.0)
			var lpos_r := anchor_r + Vector2(sway_r, 15.0)
			canvas.draw_line(anchor_r, lpos_r - Vector2(0.0, 5.0), Color(ink.r, ink.g, ink.b, 0.45), 1.0, true)
			if unlocked:
				canvas.draw_circle(lpos_r, 22.0, Color(1.0, 0.86, 0.56, 0.16))
				canvas.draw_circle(lpos_r, 11.0, Color(1.0, 0.88, 0.62, 0.30))
			canvas.draw_circle(lpos_r, 4.6, Color("#F6C973") if unlocked else Color(accent.r, accent.g, accent.b, 0.68))
			canvas.draw_arc(lpos_r, 4.6, 0.0, TAU, 16, accent, 1.2, true)
		return

	var lintel_y := pos.y - 54.0
	canvas.draw_rect(Rect2(lx - 4.0, lintel_y, rx - lx + 22.0, 10.0), Color(accent.r, accent.g, accent.b, 0.90), true)
	canvas.draw_rect(Rect2(lx - 4.0, lintel_y, rx - lx + 22.0, 10.0), Color(ink.r, ink.g, ink.b, 0.25), false, 1.0)

	var roof_y := lintel_y - 4.0
	var roof_pts := PackedVector2Array([
		Vector2(pos.x - 84.0, roof_y - 4.0),
		Vector2(pos.x - 62.0, roof_y - 12.0),
		Vector2(pos.x - 42.0, roof_y - 22.0),
		Vector2(pos.x + 42.0, roof_y - 22.0),
		Vector2(pos.x + 62.0, roof_y - 12.0),
		Vector2(pos.x + 84.0, roof_y - 4.0),
		Vector2(pos.x + 70.0, roof_y + 4.0),
		Vector2(pos.x - 70.0, roof_y + 4.0),
	])
	var roof_col: Color = ink.lerp(pillar_front, 0.42)
	canvas.draw_colored_polygon(roof_pts, roof_col)
	for i in range(-5, 6):
		var rx_t := pos.x + float(i) * 11.0
		canvas.draw_line(Vector2(rx_t * 0.96 + pos.x * 0.04, roof_y - 19.0), Vector2(rx_t, roof_y + 2.0), Color(1.0, 0.98, 0.94, 0.16), 1.0, true)
	canvas.draw_line(Vector2(pos.x - 44.0, roof_y - 22.0), Vector2(pos.x + 44.0, roof_y - 22.0), gold, 2.2, true)
	canvas.draw_circle(Vector2(pos.x - 44.0, roof_y - 22.0), 2.8, gold)
	canvas.draw_circle(Vector2(pos.x + 44.0, roof_y - 22.0), 2.8, gold)

	var plaque := Rect2(pos.x - 16.0, lintel_y - 8.0, 32.0, 22.0)
	canvas.draw_rect(plaque, Color(0.98, 0.96, 0.91, 0.96), true)
	canvas.draw_rect(plaque, gold, false, 1.6)
	ArtifactDrawKit.draw_chapter_emblem(canvas, plaque.get_center(), mode, 8.2, pal, unlocked, time_sec, {"gui_ok": unlocked, "ju_ok": unlocked})

	var sway := sin(time_sec * 1.9) * 2.2
	for side_x in [pos.x - 62.0, pos.x + 62.0]:
		var anchor := Vector2(side_x, roof_y + 3.0)
		var lpos := anchor + Vector2(sway, 15.0)
		canvas.draw_line(anchor, lpos - Vector2(0.0, 5.0), Color(ink.r, ink.g, ink.b, 0.45), 1.0, true)
		if unlocked:
			canvas.draw_circle(lpos, 22.0, Color(1.0, 0.86, 0.56, 0.15))
			canvas.draw_circle(lpos, 11.0, Color(1.0, 0.88, 0.62, 0.28))
		canvas.draw_circle(lpos, 4.6, Color("#F6C973") if unlocked else Color(accent.r, accent.g, accent.b, 0.65))
		canvas.draw_arc(lpos, 4.6, 0.0, TAU, 16, accent, 1.2, true)


## 精雕石燈籠（暖黃多層光暈灑落石面＋六角石座＋發光火袋＋寶蓋）
static func draw_stone_lantern(canvas: CanvasItem, pos: Vector2, ink_col: Color, gold_col: Color, time_sec: float, lit: bool = true) -> void:
	var flicker := 0.90 + 0.10 * sin(time_sec * 3.8 + pos.x * 0.05)
	if lit:
		# 灑落於地面石磚之暖金漸層光池
		canvas.draw_circle(pos, 52.0 * flicker, Color(1.0, 0.87, 0.60, 0.065))
		canvas.draw_circle(pos, 30.0 * flicker, Color(1.0, 0.88, 0.62, 0.115))
		canvas.draw_circle(pos, 14.0 * flicker, Color(1.0, 0.93, 0.74, 0.18))

	# 地面柔影與精繪石燈籠（縮為裝飾小比例並疊加暖金燈暈，與曲徑玉柱清晰區隔）
	canvas.draw_circle(pos + Vector2(3.0, 4.0), 8.5, Color(ink_col.r, ink_col.g, ink_col.b, 0.22))
	var lan_tex := SpriteKit.get_tex("env_lantern")
	if lan_tex != null:
		var l_mod := Color.WHITE if lit else Color(0.76, 0.80, 0.84, 1.0)
		SpriteKit.draw_sprite_quad(canvas, lan_tex, pos + Vector2(0.0, -15.0), Vector2(23.0, 38.0), 0.0, false, l_mod)
		if lit:
			canvas.draw_circle(pos + Vector2(0.0, -18.0), 7.5 * flicker, Color(1.0, 0.90, 0.58, 0.30))
		return
	canvas.draw_rect(Rect2(pos.x - 5.5, pos.y - 4.0, 11.0, 8.0), Color("#CFC9BE"), true)
	canvas.draw_rect(Rect2(pos.x - 3.0, pos.y - 16.0, 6.0, 13.0), Color("#DCD6CB"), true)
	# 發光火袋
	var box_r := Rect2(pos.x - 5.0, pos.y - 25.0, 10.0, 9.0)
	canvas.draw_rect(box_r, Color(1.0, 0.93, 0.72, 0.96) if lit else Color("#8D989E"), true)
	draw_rect_outline(canvas, box_r, Color(ink_col.r, ink_col.g, ink_col.b, 0.42), 1.0)
	# 弧形石燈寶蓋與寶珠
	var cap := PackedVector2Array([
		Vector2(pos.x - 9.5, pos.y - 24.5),
		Vector2(pos.x, pos.y - 31.0),
		Vector2(pos.x + 9.5, pos.y - 24.5),
	])
	canvas.draw_colored_polygon(cap, Color("#B9C1C3"))
	canvas.draw_polyline(PackedVector2Array([cap[0], cap[1], cap[2], cap[0]]), Color(ink_col.r, ink_col.g, ink_col.b, 0.35), 1.0, true)
	canvas.draw_circle(Vector2(pos.x, pos.y - 32.0), 2.0, gold_col)


## 宋畫級畫意東方植栽（支援石台接地影與浮空微型石嶼托底，杜絕樹木憑空浮於雲海）
static func draw_botanical(canvas: CanvasItem, pos: Vector2, kind: String, scale_f: float, pal: Dictionary, time_sec: float, on_ground: bool = true) -> void:
	var ink: Color = pal["ink"]
	var sway := sin(time_sec * 1.25 + pos.x * 0.02 + pos.y * 0.01) * 2.8 * scale_f

	if on_ground:
		# 雙層柔和地面樹影
		draw_ellipse(canvas, pos + Vector2(10.0 * scale_f, 7.0 * scale_f), 26.0 * scale_f, 10.5 * scale_f, Color(ink.r, ink.g, ink.b, 0.10))
		draw_ellipse(canvas, pos + Vector2(6.0 * scale_f, 5.0 * scale_f), 16.0 * scale_f, 7.0 * scale_f, Color(ink.r, ink.g, ink.b, 0.13))
	else:
		# 浮空樹改配微型雲崖石嶼托底，取代虛空落地影
		var f_top: Color = pal.get("floor_top", Color("#F0ECE2"))
		var f_side: Color = pal.get("floor_side", Color("#8FA4AA"))
		draw_ellipse(canvas, pos + Vector2(0.0, 12.0 * scale_f), 28.0 * scale_f, 10.0 * scale_f, Color(f_side.r, f_side.g, f_side.b, 0.24))
		draw_ellipse(canvas, pos + Vector2(0.0, 6.0 * scale_f), 22.0 * scale_f, 8.5 * scale_f, f_side.darkened(0.06))
		draw_ellipse(canvas, pos + Vector2(0.0, 2.5 * scale_f), 21.0 * scale_f, 7.5 * scale_f, f_top)
		draw_ellipse(canvas, pos + Vector2(2.0 * scale_f, 3.0 * scale_f), 12.0 * scale_f, 4.5 * scale_f, Color(ink.r, ink.g, ink.b, 0.14))

	var tree_key := "env_pine" if kind == "pine" else ("env_plum" if kind == "plum" else "env_willow")
	var tree_tex := SpriteKit.get_tex(tree_key)
	if tree_tex != null:
		var tw := 88.0 * scale_f
		var th := 84.0 * scale_f
		var wind_tilt := sin(time_sec * 1.25 + pos.x * 0.02 + pos.y * 0.01) * 0.028
		SpriteKit.draw_sprite_quad(canvas, tree_tex, pos + Vector2(0.0, -th * 0.44), Vector2(tw, th), wind_tilt, false, Color.WHITE)
		return

	if kind == "pine":
		# 樹根點綴一塊冷灰太湖石
		var rock_pts := PackedVector2Array([
			pos + Vector2(-12.0, 4.0) * scale_f,
			pos + Vector2(-8.0, -5.0) * scale_f,
			pos + Vector2(3.0, -4.0) * scale_f,
			pos + Vector2(9.0, 4.0) * scale_f,
		])
		canvas.draw_colored_polygon(rock_pts, Color("#9BA7AE"))
		canvas.draw_polyline(PackedVector2Array([rock_pts[0], rock_pts[1], rock_pts[2], rock_pts[3]]), Color(ink.r, ink.g, ink.b, 0.28), 1.0, true)

		# 雙折蒼勁主幹與橫斜松枝
		var p0 := pos + Vector2(-1.0, 2.0) * scale_f
		var p1 := pos + Vector2(-5.5, -13.0) * scale_f
		var p2 := pos + Vector2(1.5 * scale_f + sway * 0.35, -27.0 * scale_f)
		var bl := p1 + Vector2(-13.0 * scale_f + sway * 0.45, -7.0 * scale_f)
		var br := p2 + Vector2(14.0 * scale_f + sway * 0.55, 2.0 * scale_f)
		canvas.draw_line(p0, p1, Color(ink.r, ink.g, ink.b, 0.78), 4.4 * scale_f, true)
		canvas.draw_line(p1, p2, Color(ink.r, ink.g, ink.b, 0.74), 3.2 * scale_f, true)
		canvas.draw_line(p1, bl, Color(ink.r, ink.g, ink.b, 0.65), 2.3 * scale_f, true)
		canvas.draw_line(p2, br, Color(ink.r, ink.g, ink.b, 0.62), 2.1 * scale_f, true)

		# 6 片錯落有致的三層雲松松針冠（深松煙底影 -> 中青綠 -> 左上暖日亮邊）
		var fcol: Color = pal.get("foliage_a", Color("#4E7B73"))
		var pads := [
			[bl + Vector2(-4.0, 1.0) * scale_f, 15.0 * scale_f, 6.2 * scale_f],
			[bl + Vector2(7.0, -4.5) * scale_f, 12.5 * scale_f, 5.4 * scale_f],
			[br + Vector2(3.0, 0.5) * scale_f, 14.5 * scale_f, 6.0 * scale_f],
			[br + Vector2(-6.0, -5.0) * scale_f, 12.0 * scale_f, 5.2 * scale_f],
			[p2 + Vector2(-6.0 * scale_f + sway * 0.7, -7.5 * scale_f), 16.5 * scale_f, 6.8 * scale_f],
			[p2 + Vector2(5.5 * scale_f + sway * 0.8, -11.0 * scale_f), 14.0 * scale_f, 5.8 * scale_f],
		]
		for pd in pads:
			var c: Vector2 = pd[0]
			var rx: float = pd[1]
			var ry: float = pd[2]
			draw_ellipse(canvas, c + Vector2(1.0, 2.4), rx, ry, fcol.darkened(0.24))
			draw_ellipse(canvas, c, rx * 0.96, ry * 0.90, fcol)
			draw_ellipse(canvas, c + Vector2(-rx * 0.20, -ry * 0.28), rx * 0.58, ry * 0.44, fcol.lightened(0.26))
	elif kind == "plum":
		# 宋畫三折虬枝紅梅（粗細遞減書畫線條＋大小疏密錯落 15 朵半透明梅花簇）
		var p0 := pos + Vector2(0.0, 2.0) * scale_f
		var p1 := pos + Vector2(-5.0, -11.0) * scale_f
		var p2 := pos + Vector2(4.0 * scale_f + sway * 0.3, -24.0 * scale_f)
		var p3 := p2 + Vector2(-10.0 * scale_f + sway * 0.6, -12.0 * scale_f)
		var b_l := p1 + Vector2(-17.0 * scale_f + sway * 0.5, -10.0 * scale_f)
		var b_r := p2 + Vector2(18.0 * scale_f + sway * 0.7, -5.0 * scale_f)
		var b_t := p2 + Vector2(6.0 * scale_f + sway * 0.8, -15.0 * scale_f)
		var ink_b := Color(ink.r, ink.g, ink.b, 0.74)
		canvas.draw_line(p0, p1, ink_b, 4.0 * scale_f, true)
		canvas.draw_line(p1, p2, ink_b, 2.9 * scale_f, true)
		canvas.draw_line(p2, p3, Color(ink.r, ink.g, ink.b, 0.62), 1.9 * scale_f, true)
		canvas.draw_line(p1, b_l, Color(ink.r, ink.g, ink.b, 0.64), 2.1 * scale_f, true)
		canvas.draw_line(p2, b_r, Color(ink.r, ink.g, ink.b, 0.62), 2.0 * scale_f, true)
		canvas.draw_line(p2, b_t, Color(ink.r, ink.g, ink.b, 0.56), 1.5 * scale_f, true)

		var bcol: Color = pal.get("foliage_b", Color("#E29B96"))
		var blossoms := [
			[b_l + Vector2(-3.0, -2.0) * scale_f, 5.8],
			[b_l + Vector2(5.0, -6.0) * scale_f, 4.6],
			[b_l + Vector2(4.0, 3.0) * scale_f, 3.5],
			[b_l.lerp(p1, 0.45) + Vector2(0.0, -4.0) * scale_f, 4.2],
			[p3 + Vector2(-4.0, -2.0) * scale_f, 6.2],
			[p3 + Vector2(5.0, -5.0) * scale_f, 4.8],
			[p3 + Vector2(6.0, 3.0) * scale_f, 3.6],
			[b_t + Vector2(0.0, -2.0) * scale_f, 5.4],
			[b_t + Vector2(6.0, 2.0) * scale_f, 3.8],
			[b_r + Vector2(2.0, -3.0) * scale_f, 6.0],
			[b_r + Vector2(-6.0, -6.0) * scale_f, 4.4],
			[b_r + Vector2(-5.0, 4.0) * scale_f, 3.4],
			[b_r + Vector2(7.0, 2.0) * scale_f, 3.0],
			[p2 + Vector2(-3.0, -3.0) * scale_f, 4.8],
			[p2 + Vector2(5.0, 2.0) * scale_f, 3.2],
		]
		for bls in blossoms:
			var c: Vector2 = bls[0]
			var rad: float = float(bls[1]) * scale_f
			canvas.draw_circle(c, rad, Color(bcol.r, bcol.g, bcol.b, 0.84))
			canvas.draw_circle(c + Vector2(-rad * 0.25, -rad * 0.25), rad * 0.62, Color(1.0, 0.94, 0.93, 0.72))
			if rad >= 4.2 * scale_f:
				canvas.draw_circle(c + Vector2(0.8, 0.5), 1.3 * scale_f, pal["gold"])
	else:
		# 江南水岸垂柳（徹底廢除蘑菇蓋！微傾柳幹＋雙拱枝＋11 條多段曲線弧垂柳絲與梭形嫩葉）
		var w_deep: Color = pal.get("foliage_a", Color("#56857B")).darkened(0.08)
		var w_mid: Color = pal.get("foliage_a", Color("#6A9A8E")).lightened(0.10)
		var w_tip: Color = pal.get("foliage_a", Color("#8AB5A8")).lightened(0.28)

		var p0 := pos + Vector2(-2.0, 2.0) * scale_f
		var p1 := pos + Vector2(-6.0, -14.0) * scale_f
		var crown := pos + Vector2(-1.0 * scale_f + sway * 0.35, -30.0 * scale_f)
		var b_l := crown + Vector2(-16.0 * scale_f + sway * 0.5, 1.0 * scale_f)
		var b_r := crown + Vector2(18.0 * scale_f + sway * 0.55, 2.5 * scale_f)
		canvas.draw_line(p0, p1, Color(ink.r, ink.g, ink.b, 0.72), 4.0 * scale_f, true)
		canvas.draw_line(p1, crown, Color(ink.r, ink.g, ink.b, 0.66), 2.8 * scale_f, true)
		canvas.draw_line(crown, b_l, Color(ink.r, ink.g, ink.b, 0.52), 1.8 * scale_f, true)
		canvas.draw_line(crown, b_r, Color(ink.r, ink.g, ink.b, 0.52), 1.8 * scale_f, true)

		# 頂端鬆散柔墨柳葉簇（不規則散點，非實體硬橢圓）
		for k in range(7):
			var ka := float(k) / 6.0
			var kp := b_l.lerp(b_r, ka) + Vector2(0.0, -sin(ka * PI) * 8.0 * scale_f)
			canvas.draw_circle(kp, (5.5 + sin(ka * PI) * 2.5) * scale_f, Color(w_mid.r, w_mid.g, w_mid.b, 0.42))

		# 11 條長短參差、自然拱起再順風弧垂之柳絲（批次合併為單次 draw_multiline_colors，將 66 次線段呼叫壓縮為 1 次！）
		var w_pts := PackedVector2Array()
		var w_cols := PackedColorArray()
		var c_wd := Color(w_deep.r, w_deep.g, w_deep.b, 0.78)
		var c_wm := Color(w_mid.r, w_mid.g, w_mid.b, 0.72)
		var c_wt := Color(w_tip.r, w_tip.g, w_tip.b, 0.58)
		var c_wl := Color(w_mid.r, w_mid.g, w_mid.b, 0.68)
		for i in range(11):
			var frac := float(i) / 10.0
			var arch_x := lerpf(-19.0, 20.0, frac) * scale_f
			var arch_y := -sin(frac * PI) * 9.5 * scale_f
			var root := crown + Vector2(arch_x * 0.85, arch_y)
			var strand_len := (22.0 + sin(frac * PI) * 14.0 + fmod(float(i) * 7.3, 6.0)) * scale_f
			var f_sw := sin(time_sec * 1.65 + float(i) * 0.58) * 4.5 * scale_f
			var out_dir := (frac - 0.5) * 9.0 * scale_f

			var q1 := root + Vector2(out_dir * 0.6 + f_sw * 0.25, strand_len * 0.34)
			var q2 := root + Vector2(out_dir * 0.9 + f_sw * 0.65, strand_len * 0.68)
			var q3 := root + Vector2(out_dir * 0.8 + f_sw * 1.15, strand_len)

			w_pts.append(root); w_pts.append(q1); w_cols.append(c_wd)
			w_pts.append(q1); w_pts.append(q2); w_cols.append(c_wm)
			w_pts.append(q2); w_pts.append(q3); w_cols.append(c_wt)

			for lf_p in [q1, q2, q2.lerp(q3, 0.65)]:
				var lside := 1.0 if ((i + int(lf_p.y)) % 2 == 0) else -1.0
				w_pts.append(lf_p); w_pts.append(lf_p + Vector2(lside * 3.0 * scale_f, 3.2 * scale_f)); w_cols.append(c_wl)
		if not w_pts.is_empty():
			canvas.draw_multiline_colors(w_pts, w_cols, 1.25, true)


## 水月浮蓮（第參章碧玉湖面點綴）
static func draw_lotus_pad(canvas: CanvasItem, pos: Vector2, time_sec: float, with_flower: bool, pal: Dictionary) -> void:
	var bob := Vector2(sin(time_sec * 0.9 + pos.x * 0.05) * 1.8, cos(time_sec * 0.7 + pos.y * 0.04) * 1.2)
	var c := pos + bob
	var rad := 12.5
	canvas.draw_circle(c + Vector2(2.0, 3.0), rad, Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.14))
	# 缺口荷葉
	var pts := PackedVector2Array([c])
	for i in range(1, 18):
		var a := 0.35 + float(i) / 18.0 * (TAU - 0.6)
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	var leaf_c: Color = pal.get("foliage_a", Color("#5B877E"))
	canvas.draw_colored_polygon(pts, Color(leaf_c.r, leaf_c.g, leaf_c.b, 0.85))
	canvas.draw_arc(c, rad, 0.35, TAU - 0.25, 20, leaf_c.lightened(0.22), 1.0, true)
	if with_flower:
		var petal_c: Color = pal.get("foliage_b", Color("#E8A8B6"))
		for i in range(6):
			var a := float(i) * (TAU / 6.0) + time_sec * 0.08
			draw_ellipse(canvas, c + Vector2(cos(a), sin(a)) * 4.2, 4.2, 2.2, Color(petal_c.r, petal_c.g, petal_c.b, 0.92))
		canvas.draw_circle(c, 2.5, pal["gold"])


static func draw_dissolved_wall_segment(canvas: CanvasItem, rect: Rect2, col: Color, time_sec: float) -> void:
	var pulse := 0.14 + 0.06 * sin(time_sec * 2.6)
	canvas.draw_rect(rect, Color(col.r, col.g, col.b, pulse), true)
	draw_dashed_rect(canvas, rect, Color(col.r, col.g, col.b, 0.56), 1.3, 6.0)


static func draw_dashed_rect(canvas: CanvasItem, r: Rect2, col: Color, width: float = 1.4, dash: float = 7.0) -> void:
	var segs := PackedVector2Array()
	var pts: Array[Vector2] = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in range(4):
		var a := pts[i]
		var b := pts[(i + 1) % 4]
		var dist := a.distance_to(b)
		if dist < 1.0:
			continue
		var dir := (b - a) / dist
		var pos := 0.0
		while pos < dist:
			segs.append(a + dir * pos)
			segs.append(a + dir * minf(dist, pos + dash))
			pos += dash * 1.9
	if not segs.is_empty():
		canvas.draw_multiline(segs, col, width, true)


static func draw_dashed_line(canvas: CanvasItem, a: Vector2, b: Vector2, col: Color, width: float = 1.4, dash: float = 7.0) -> void:
	var dist := a.distance_to(b)
	if dist < 1.0:
		return
	var dir := (b - a) / dist
	var segs := PackedVector2Array()
	var pos := 0.0
	while pos < dist:
		segs.append(a + dir * pos)
		segs.append(a + dir * minf(dist, pos + dash))
		pos += dash * 1.9
	if not segs.is_empty():
		canvas.draw_multiline(segs, col, width, true)


static func draw_dashed_circle(canvas: CanvasItem, center: Vector2, radius: float, col: Color, width: float = 1.6, segs: int = 48) -> void:
	var step := TAU / float(segs)
	var pts := PackedVector2Array()
	for i in range(0, segs, 2):
		var a0 := float(i) * step
		var a1 := a0 + step * 0.85
		pts.append(center + Vector2(cos(a0), sin(a0)) * radius)
		pts.append(center + Vector2(cos(a1), sin(a1)) * radius)
	if not pts.is_empty():
		canvas.draw_multiline(pts, col, width, true)


## 第壹章：「規」天體青銅星盤圓域（立體玉盤底緣、同心分度、逆向旋轉星刻度與雲邊微光）
static func draw_gui_field(canvas: CanvasItem, center: Vector2, radius: float, fill_col: Color, rim_col: Color, gold_col: Color, time_sec: float, is_preview: bool = false) -> void:
	if is_preview:
		canvas.draw_circle(center, radius, Color(fill_col.r, fill_col.g, fill_col.b, 0.16))
		draw_dashed_circle(canvas, center, radius, Color(rim_col.r, rim_col.g, rim_col.b, 0.78), 1.8, 52)
		return

	# 外緣柔和青玉擴散光暈
	canvas.draw_arc(center, radius + 4.0, 0.0, TAU, 64, Color(fill_col.r, fill_col.g, fill_col.b, 0.35), 6.0, true)

	# 2.5D 玉盤立體側厚度
	var drop := 22.0
	var under_pts := PackedVector2Array()
	var segs := 48
	for i in range(segs + 1):
		var ang := float(i) / float(segs) * PI
		under_pts.append(center + Vector2(cos(ang) * radius, sin(ang) * radius))
	for i in range(segs, -1, -1):
		var ang := float(i) / float(segs) * PI
		under_pts.append(center + Vector2(cos(ang) * radius, sin(ang) * radius + drop))
	canvas.draw_colored_polygon(under_pts, Color(rim_col.darkened(0.18).r, rim_col.darkened(0.18).g, rim_col.darkened(0.18).b, 0.34))

	# 玉盤圓面＋漸層中心微亮
	canvas.draw_circle(center, radius, Color(fill_col.r, fill_col.g, fill_col.b, 0.90))
	canvas.draw_circle(center - Vector2(radius * 0.14, radius * 0.14), radius * 0.65, Color(1.0, 0.99, 0.96, 0.16))
	canvas.draw_arc(center, radius, 0.0, TAU, 64, rim_col, 2.4, true)
	canvas.draw_arc(center, radius - 7.5, 0.0, TAU, 64, Color(gold_col.r, gold_col.g, gold_col.b, 0.45), 1.1, true)
	canvas.draw_arc(center, radius * 0.62, 0.0, TAU, 48, Color(rim_col.r, rim_col.g, rim_col.b, 0.22), 1.0, true)

	# 緩慢旋轉星盤刻線（主十二分度＋細刻度，批次為 2 次 draw_multiline！）
	var base_a := time_sec * 0.16
	var maj_pts := PackedVector2Array()
	var min_pts := PackedVector2Array()
	for i in range(24):
		var a := base_a + float(i) * (TAU / 24.0)
		var major := (i % 2 == 0)
		var r0 := radius - (13.0 if major else 8.0)
		var dir_a := Vector2(cos(a), sin(a))
		if major:
			maj_pts.append(center + dir_a * r0)
			maj_pts.append(center + dir_a * (radius - 2.0))
		else:
			min_pts.append(center + dir_a * r0)
			min_pts.append(center + dir_a * (radius - 2.0))
	canvas.draw_multiline(maj_pts, Color(gold_col.r, gold_col.g, gold_col.b, 0.68), 1.4, true)
	canvas.draw_multiline(min_pts, Color(rim_col.r, rim_col.g, rim_col.b, 0.35), 1.0, true)


## 第壹章：「矩」暖砂鎏金曲尺方域（立體方盤底緣、四角曲尺金飾、內切規線與刻度）
static func draw_ju_field(canvas: CanvasItem, center: Vector2, half_size: float, rot_rad: float, fill_col: Color, rim_col: Color, gold_col: Color, is_preview: bool = false) -> void:
	var corners := PackedVector2Array([
		center + Vector2(-half_size, -half_size).rotated(rot_rad),
		center + Vector2(half_size, -half_size).rotated(rot_rad),
		center + Vector2(half_size, half_size).rotated(rot_rad),
		center + Vector2(-half_size, half_size).rotated(rot_rad),
	])
	if is_preview:
		canvas.draw_colored_polygon(corners, Color(fill_col.r, fill_col.g, fill_col.b, 0.18))
		for i in range(4):
			draw_dashed_line(canvas, corners[i], corners[(i + 1) % 4], Color(rim_col.r, rim_col.g, rim_col.b, 0.80), 1.8, 8.0)
		return

	# 2.5D 立體底厚投影
	var drop_pts := PackedVector2Array()
	for pt in corners:
		drop_pts.append(pt + Vector2(0.0, 18.0))
	canvas.draw_colored_polygon(drop_pts, Color(rim_col.darkened(0.18).r, rim_col.darkened(0.18).g, rim_col.darkened(0.18).b, 0.34))

	# 暖砂石面斜向受光漸層
	canvas.draw_polygon(corners, PackedColorArray([
		Color(fill_col.lightened(0.08).r, fill_col.lightened(0.08).g, fill_col.lightened(0.08).b, 0.92),
		Color(fill_col.r, fill_col.g, fill_col.b, 0.90),
		Color(fill_col.darkened(0.07).r, fill_col.darkened(0.07).g, fill_col.darkened(0.07).b, 0.90),
		Color(fill_col.r, fill_col.g, fill_col.b, 0.90),
	]))
	var outline := PackedVector2Array([corners[0], corners[1], corners[2], corners[3], corners[0]])
	canvas.draw_polyline(outline, rim_col, 2.4, true)

	# 內嵌直角曲尺金飾與輔助對角線
	var inner_hs := half_size - 9.0
	var in_c := PackedVector2Array([
		center + Vector2(-inner_hs, -inner_hs).rotated(rot_rad),
		center + Vector2(inner_hs, -inner_hs).rotated(rot_rad),
		center + Vector2(inner_hs, inner_hs).rotated(rot_rad),
		center + Vector2(-inner_hs, inner_hs).rotated(rot_rad),
		center + Vector2(-inner_hs, -inner_hs).rotated(rot_rad),
	])
	canvas.draw_polyline(in_c, Color(gold_col.r, gold_col.g, gold_col.b, 0.56), 1.2, true)
	canvas.draw_line(in_c[0], in_c[2], Color(rim_col.r, rim_col.g, rim_col.b, 0.14), 1.0, true)
	canvas.draw_line(in_c[1], in_c[3], Color(rim_col.r, rim_col.g, rim_col.b, 0.14), 1.0, true)
	# 四邊曲尺分度刻痕
	for edge_i in range(4):
		var a: Vector2 = corners[edge_i]
		var b: Vector2 = corners[(edge_i + 1) % 4]
		var inward := (center - a.lerp(b, 0.5)).normalized()
		for k in range(1, 6):
			var pt := a.lerp(b, float(k) / 6.0)
			canvas.draw_line(pt, pt + inward * (8.0 if k == 3 else 4.5), Color(rim_col.r, rim_col.g, rim_col.b, 0.48), 1.2, true)


## 精雕終點文境祭壇（純幾何機關互動核心、同心玉階、暖金光柱——零漢字貼字！）
static func draw_goal_sanctuary(
	canvas: CanvasItem,
	pos: Vector2,
	mode: String,
	unlocked: bool,
	cleared: bool,
	pal: Dictionary,
	time_sec: float,
	extra: Dictionary = {}
) -> void:
	var gold_col: Color = pal.get("gold", Color("#D49E52"))
	var accent_col: Color = pal.get("accent", Color("#C25138"))
	var ink_col: Color = pal.get("ink", Color("#20323A"))
	var pulse := 0.5 + 0.5 * sin(time_sec * 2.8)

	# 解封或通關時之多層柔和鎏金光池
	if unlocked or cleared:
		canvas.draw_circle(pos, 64.0 + 5.0 * pulse, Color(gold_col.r, gold_col.g, gold_col.b, 0.08))
		canvas.draw_circle(pos, 46.0 + 3.0 * pulse, Color(gold_col.r, gold_col.g, gold_col.b, 0.14))

	# 雙層旋轉天體星環（第壹／拾章若圓域單獨覆蓋，外環即先行亮起青玉提示！）
	var outer_r := 36.0 + (2.4 * pulse if unlocked else 0.0)
	var is_fy_like := (mode == "fang_yuan" or mode == "grand_synthesis")
	var gui_partial := (is_fy_like and bool(extra.get("gui_ok", false)))
	var gui_col: Color = pal.get("gui_rim", gold_col)
	var ring_col: Color = gold_col if unlocked else (gui_col if gui_partial else Color(ink_col.r, ink_col.g, ink_col.b, 0.34))
	canvas.draw_arc(pos, outer_r, 0.0, TAU, 56, ring_col, 2.4 if (unlocked or gui_partial) else 1.4, true)
	if unlocked:
		draw_dashed_circle(canvas, pos, outer_r + 8.0, Color(gold_col.r, gold_col.g, gold_col.b, 0.55), 1.3, 36)
		for i in range(8):
			var a := time_sec * 0.42 + float(i) * (TAU / 8.0)
			var p0 := pos + Vector2(cos(a), sin(a)) * (outer_r - 5.0)
			var p1 := pos + Vector2(cos(a), sin(a)) * (outer_r + 3.0)
			canvas.draw_line(p0, p1, Color(gold_col.r, gold_col.g, gold_col.b, 0.72), 1.4, true)

	# 內方玉座（第壹／拾章若方域單獨覆蓋，內方框即先行亮起琥珀金邊！）
	var ju_partial := (is_fy_like and bool(extra.get("ju_ok", false)))
	var sq := Rect2(pos - Vector2(23.0, 23.0), Vector2(46.0, 46.0))
	canvas.draw_rect(Rect2(sq.position + Vector2(2.0, 4.0), sq.size), Color(ink_col.r, ink_col.g, ink_col.b, 0.16), true)
	var fill_c := Color(0.995, 0.982, 0.946, 0.98) if unlocked else Color(0.945, 0.928, 0.892, 0.88)
	canvas.draw_rect(sq, fill_c, true)
	var ju_col: Color = pal.get("ju_rim", gold_col)
	var sq_border: Color = accent_col if unlocked else (ju_col if ju_partial else Color(ink_col.r, ink_col.g, ink_col.b, 0.36))
	canvas.draw_rect(sq, sq_border, false, 2.4 if (unlocked or ju_partial) else 1.6)
	canvas.draw_rect(sq.grow(-4.0), Color(gold_col.r, gold_col.g, gold_col.b, 0.48 if unlocked else 0.18), false, 1.0)

	# 上昇鎏金天柱與微光星
	if unlocked:
		var top_y := pos.y - 54.0 - 6.0 * pulse
		canvas.draw_line(pos - Vector2(0.0, 22.0), Vector2(pos.x, top_y), Color(gold_col.r, gold_col.g, gold_col.b, 0.24), 9.0, true)
		canvas.draw_line(pos - Vector2(0.0, 22.0), Vector2(pos.x, top_y), Color(1.0, 0.97, 0.86, 0.85), 2.2, true)
		canvas.draw_circle(Vector2(pos.x, top_y), 5.0, gold_col)
		canvas.draw_circle(Vector2(pos.x, top_y), 2.4, Color(1.0, 0.99, 0.94, 0.95))

	# 祭壇核心純幾何表意機關紋章（徹底取代舊版單字印章！）
	ArtifactDrawKit.draw_chapter_emblem(canvas, pos, mode, 17.0, pal, unlocked, time_sec, extra)
