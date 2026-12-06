class_name ArtifactDrawKitExt
extends RefCounted
## 第伍至拾章零漢字精雕古器、純幾何機關紋章與行者隨身微圖騰擴充庫


static func draw_artifact_ext(
	canvas: CanvasItem,
	base_p: Vector2,
	c: Vector2,
	art: Dictionary,
	rim_col: Color,
	gold_col: Color,
	accent_col: Color,
	ink_col: Color,
	t: float
) -> bool:
	var shape: String = str(art.get("shape", ""))
	match shape:
		"ginkgo_leaf":
			_draw_ginkgo_fan(canvas, base_p, c, gold_col, accent_col, ink_col, t)
			return true
		"jade_pylon":
			_draw_jade_pylon(canvas, base_p, c, rim_col, gold_col, ink_col, t)
			return true
		"tide_pier":
			_draw_tide_pier_medallion(canvas, base_p, c, gold_col, ink_col, t)
			return true
		"censer":
			_draw_bronze_censer(canvas, base_p, c, gold_col, accent_col, ink_col, t)
			return true
	return false


## 第伍章：鎏金青銅銀杏葉屏（雙裂扇形金葉＋放射葉脈＋古銅柄座，零文字）
static func _draw_ginkgo_fan(canvas: CanvasItem, base_p: Vector2, c: Vector2, gold_col: Color, accent_col: Color, ink_col: Color, t: float) -> void:
	canvas.draw_circle(base_p + Vector2(2.0, 7.0), 22.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.18))
	canvas.draw_circle(c, 28.0, Color(gold_col.r, gold_col.g, gold_col.b, 0.16))

	# 溫潤圓形青銅座盤
	canvas.draw_circle(c, 21.0, Color(0.975, 0.955, 0.905, 0.94))
	canvas.draw_arc(c, 21.0, 0.0, TAU, 36, Color("#966B34"), 2.4, true)
	canvas.draw_arc(c, 17.5, 0.0, TAU, 32, Color(gold_col.r, gold_col.g, gold_col.b, 0.55), 1.0, true)

	# 銀杏扇葉主體（優雅中裂雙葉片＋微微搖曳感）
	var sway := sin(t * 2.0) * 0.06
	var stem_p := c + Vector2(0.0, 12.0)
	var leaf_pts := PackedVector2Array([stem_p])
	for i in range(15):
		var frac := float(i) / 14.0
		var ang := lerpf(-PI * 0.84, -PI * 0.16, frac) + sway
		var notch := 1.0 - 0.24 * exp(-pow((frac - 0.5) * 9.0, 2.0))
		leaf_pts.append(stem_p + Vector2(cos(ang), sin(ang)) * (25.0 * notch))
	canvas.draw_colored_polygon(leaf_pts, Color("#E7B454"))
	var outline := leaf_pts.duplicate()
	outline.append(stem_p)
	canvas.draw_polyline(outline, Color("#8F5E24"), 1.6, true)

	# 放射狀細金葉脈
	for k in range(5):
		var fa := lerpf(-PI * 0.74, -PI * 0.26, float(k) / 4.0) + sway
		canvas.draw_line(stem_p, stem_p + Vector2(cos(fa), sin(fa)) * 18.5, Color("#FFF3CC"), 1.1, true)
	# 葉柄與硃砂結飾
	canvas.draw_line(stem_p, stem_p + Vector2(0.0, 6.0), Color("#7D5220"), 2.6, true)
	canvas.draw_circle(stem_p, 2.6, accent_col)


## 第陸章：翠玉竹節連線樁（六角青玉石座＋發光玉髓核心＋鎏金竹節箍）
static func _draw_jade_pylon(canvas: CanvasItem, base_p: Vector2, c: Vector2, rim_col: Color, gold_col: Color, ink_col: Color, t: float) -> void:
	canvas.draw_circle(base_p + Vector2(2.0, 6.5), 20.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.18))
	var pulse := 25.0 + 2.5 * sin(t * 3.0)
	canvas.draw_arc(c, pulse, 0.0, TAU, 32, Color(rim_col.r, rim_col.g, rim_col.b, 0.35), 1.4, true)

	# 六角青玉蓮台
	var hex := PackedVector2Array()
	for i in range(6):
		var a := float(i) * (TAU / 6.0) + PI / 6.0
		hex.append(c + Vector2(cos(a), sin(a)) * 19.0)
	canvas.draw_colored_polygon(hex, Color("#DCEBE6"))
	var hline := hex.duplicate()
	hline.append(hex[0])
	canvas.draw_polyline(hline, rim_col, 2.2, true)

	# 立體圓柱玉樁與兩道鎏金竹節環
	var body := Rect2(c + Vector2(-7.0, -14.0), Vector2(14.0, 22.0))
	canvas.draw_rect(body, Color("#56968A"), true)
	canvas.draw_rect(Rect2(body.position, Vector2(5.0, 22.0)), Color("#84BCB1"), true)
	canvas.draw_rect(body, Color(ink_col.r, ink_col.g, ink_col.b, 0.35), false, 1.1)
	canvas.draw_line(c + Vector2(-7.5, -5.0), c + Vector2(7.5, -5.0), gold_col, 2.0, true)
	canvas.draw_line(c + Vector2(-7.5, 2.5), c + Vector2(7.5, 2.5), gold_col, 2.0, true)
	# 樁頂青玉明珠
	canvas.draw_circle(c + Vector2(0.0, -14.0), 6.2, Color("#A9DFD6"))
	canvas.draw_arc(c + Vector2(0.0, -14.0), 6.2, 0.0, TAU, 20, gold_col, 1.6, true)
	canvas.draw_circle(c + Vector2(-1.6, -15.6), 2.0, Color("#FFFFFF"))


## 第柒章：高墩石柱河波銅徽（鑲嵌於 92×92 高石墩正中，雙重青銅浪紋浮雕）
static func _draw_tide_pier_medallion(canvas: CanvasItem, base_p: Vector2, c: Vector2, gold_col: Color, ink_col: Color, _t: float) -> void:
	var frame := Rect2(base_p - Vector2(28.0, 28.0), Vector2(56.0, 56.0))
	canvas.draw_rect(frame, Color(0.95, 0.91, 0.84, 0.65), true)
	canvas.draw_rect(frame, gold_col, false, 1.8)
	canvas.draw_rect(frame.grow(-4.5), Color(ink_col.r, ink_col.g, ink_col.b, 0.16), false, 1.0)

	canvas.draw_circle(c, 18.5, Color("#4D7588"))
	canvas.draw_arc(c, 18.5, 0.0, TAU, 32, gold_col, 2.0, true)
	# 雙層浪濤托起巍然磐石
	var stone := PackedVector2Array([
		c + Vector2(-9.0, 2.0), c + Vector2(-4.5, -9.5), c + Vector2(4.5, -9.5), c + Vector2(9.0, 2.0)
	])
	canvas.draw_colored_polygon(stone, Color("#F6F0E4"))
	canvas.draw_arc(c + Vector2(-5.5, 6.0), 6.0, PI * 1.05, PI * 1.95, 12, Color("#BDE2E0"), 2.0, true)
	canvas.draw_arc(c + Vector2(5.5, 6.0), 6.0, PI * 1.05, PI * 1.95, 12, Color("#BDE2E0"), 2.0, true)
	canvas.draw_arc(c + Vector2(0.0, 11.0), 6.5, PI * 1.1, PI * 1.9, 12, Color("#EBF7F6"), 1.6, true)


## 第捌章：三足青銅香鼎（圓腹雙耳＋鎏金鏤空蓋＋嫋嫋輕煙，用以鎮壓東西共鳴台）
static func _draw_bronze_censer(canvas: CanvasItem, base_p: Vector2, c: Vector2, gold_col: Color, accent_col: Color, ink_col: Color, t: float) -> void:
	canvas.draw_circle(base_p + Vector2(2.0, 7.0), 21.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.18))
	canvas.draw_circle(c, 26.0, Color(gold_col.r, gold_col.g, gold_col.b, 0.14))

	var bronze := Color("#856343")
	var bronze_hi := Color("#D8B478")
	# 雙側拱形立耳
	canvas.draw_arc(c + Vector2(-14.0, -4.0), 5.5, PI * 0.4, PI * 1.6, 12, bronze, 2.8, true)
	canvas.draw_arc(c + Vector2(14.0, -4.0), 5.5, -PI * 0.6, PI * 0.6, 12, bronze, 2.8, true)
	# 三足
	canvas.draw_line(c + Vector2(-9.0, 8.0), c + Vector2(-11.0, 16.0), bronze.darkened(0.2), 3.0, true)
	canvas.draw_line(c + Vector2(0.0, 10.0), c + Vector2(0.0, 17.5), bronze.darkened(0.2), 3.0, true)
	canvas.draw_line(c + Vector2(9.0, 8.0), c + Vector2(11.0, 16.0), bronze.darkened(0.2), 3.0, true)
	# 圓潤鼎腹與鎏金回紋帶
	canvas.draw_circle(c + Vector2(0.0, 1.0), 13.5, bronze)
	canvas.draw_circle(c + Vector2(-3.0, -1.5), 9.0, bronze_hi)
	canvas.draw_line(c + Vector2(-12.5, 1.0), c + Vector2(12.5, 1.0), gold_col, 2.2, true)
	canvas.draw_arc(c + Vector2(0.0, 1.0), 13.5, 0.0, TAU, 28, Color(ink_col.r, ink_col.g, ink_col.b, 0.45), 1.3, true)
	# 頂蓋寶珠與微渺青煙
	canvas.draw_circle(c + Vector2(0.0, -11.5), 3.6, accent_col)
	var sw := sin(t * 2.4) * 3.0
	canvas.draw_line(c + Vector2(0.0, -15.5), c + Vector2(sw, -24.0), Color(1.0, 0.98, 0.93, 0.55), 1.6, true)


## 第伍至拾章純幾何機關紋章（供牌坊匾額、祭壇核心與雲頂十境星環徽章共用）
static func draw_chapter_emblem_ext(
	canvas: CanvasItem,
	c: Vector2,
	mode: String,
	radius: float,
	pal: Dictionary,
	unlocked: bool,
	time_sec: float,
	extra: Dictionary = {}
) -> bool:
	var gold: Color = pal.get("gold", Color("#D49E52"))
	var accent: Color = pal.get("accent", Color("#C25138"))
	var ink: Color = pal.get("ink", Color("#20323A"))
	var dim_c := Color(ink.r, ink.g, ink.b, 0.34)

	match mode:
		"leaf_blind":
			# 金色銀杏葉掩映雙峰山影
			var mt := PackedVector2Array([
				c + Vector2(-radius * 0.78, radius * 0.52),
				c + Vector2(-radius * 0.25, -radius * 0.36),
				c + Vector2(radius * 0.12, radius * 0.16),
				c + Vector2(radius * 0.42, -radius * 0.44),
				c + Vector2(radius * 0.78, radius * 0.52),
			])
			canvas.draw_colored_polygon(mt, Color("#60676E") if unlocked else dim_c)
			var leaf := PackedVector2Array([c + Vector2(0.0, radius * 0.45)])
			for i in range(9):
				var a := lerpf(-PI * 0.82, -PI * 0.18, float(i) / 8.0)
				leaf.append(c + Vector2(0.0, radius * 0.45) + Vector2(cos(a), sin(a)) * (radius * 0.92))
			canvas.draw_colored_polygon(leaf, gold if unlocked else Color(gold.r, gold.g, gold.b, 0.55))
			canvas.draw_arc(c, radius * 0.88, 0.0, TAU, 28, gold if unlocked else dim_c, maxf(1.3, radius * 0.10), true)
			return true

		"winding_path":
			# S 形曲徑連接南北雙玉點
			var pcol: Color = pal.get("path_rim", Color("#38786E")) if unlocked else dim_c
			var pts := PackedVector2Array()
			for i in range(13):
				var tf := float(i) / 12.0
				var sy := lerpf(radius * 0.65, -radius * 0.65, tf)
				var sx := sin(tf * TAU) * radius * 0.36
				pts.append(c + Vector2(sx, sy))
			canvas.draw_polyline(pts, pcol, maxf(2.0, radius * 0.18), true)
			canvas.draw_circle(pts[0], radius * 0.20, gold if unlocked else dim_c)
			canvas.draw_circle(pts[pts.size() - 1], radius * 0.20, accent if unlocked else dim_c)
			canvas.draw_arc(c, radius * 0.88, 0.0, TAU, 28, pcol, maxf(1.2, radius * 0.09), true)
			return true

		"tide_stones":
			# 雙重浪波托起高岸磐石
			var wc: Color = pal.get("reef_side", Color("#5B8E94")) if unlocked else dim_c
			canvas.draw_circle(c, radius * 0.86, Color(0.84, 0.93, 0.94, 0.72 if unlocked else 0.35))
			var st := PackedVector2Array([
				c + Vector2(-radius * 0.42, radius * 0.10),
				c + Vector2(-radius * 0.22, -radius * 0.50),
				c + Vector2(radius * 0.22, -radius * 0.50),
				c + Vector2(radius * 0.42, radius * 0.10),
			])
			canvas.draw_colored_polygon(st, Color("#7A6958") if unlocked else dim_c)
			canvas.draw_line(c + Vector2(-radius * 0.62, radius * 0.24), c + Vector2(radius * 0.62, radius * 0.24), wc, maxf(1.6, radius * 0.13), true)
			canvas.draw_line(c + Vector2(-radius * 0.42, radius * 0.48), c + Vector2(radius * 0.42, radius * 0.48), gold if unlocked else dim_c, maxf(1.4, radius * 0.11), true)
			canvas.draw_arc(c, radius * 0.86, 0.0, TAU, 28, gold if unlocked else dim_c, maxf(1.3, radius * 0.10), true)
			return true

		"split_unite":
			# 垂直金線分隔左右對稱雙半圓（分影合一）
			canvas.draw_line(c + Vector2(0.0, -radius * 0.78), c + Vector2(0.0, radius * 0.78), gold, maxf(1.5, radius * 0.11), true)
			canvas.draw_circle(c + Vector2(-radius * 0.40, 0.0), radius * 0.28, accent if unlocked else dim_c)
			canvas.draw_arc(c + Vector2(radius * 0.40, 0.0), radius * 0.28, 0.0, TAU, 20, gold if unlocked else dim_c, maxf(1.6, radius * 0.13), true)
			canvas.draw_arc(c, radius * 0.88, 0.0, TAU, 28, gold if unlocked else dim_c, maxf(1.2, radius * 0.09), true)
			return true

		"wormhole_fold":
			# 雙互扣星環（暖陽金環與清月青環相交摺疊）
			var sun_c: Color = pal.get("sun_ring", Color("#E29B44"))
			var moon_c: Color = pal.get("moon_ring", Color("#4D9DA0"))
			canvas.draw_arc(c + Vector2(-radius * 0.28, 0.0), radius * 0.46, 0.0, TAU, 24, sun_c if unlocked else dim_c, maxf(1.8, radius * 0.15), true)
			canvas.draw_arc(c + Vector2(radius * 0.28, 0.0), radius * 0.46, 0.0, TAU, 24, moon_c if unlocked else dim_c, maxf(1.8, radius * 0.15), true)
			canvas.draw_circle(c, radius * 0.14, Color("#FFFDF4"))
			return true

		"grand_synthesis":
			# 終章合流：天圓斜菱（45°）雙槽＋四向皇家金芒
			var gui_ok := bool(extra.get("gui_ok", unlocked))
			var ju_ok := bool(extra.get("ju_ok", unlocked))
			var gui_c: Color = pal.get("gui_rim", Color("#3C7D76"))
			var ju_c: Color = pal.get("ju_rim", Color("#B07339"))
			for i in range(4):
				var a := float(i) * PI * 0.5 + time_sec * 0.20
				canvas.draw_line(c + Vector2(cos(a), sin(a)) * (radius * 0.65), c + Vector2(cos(a), sin(a)) * (radius * 1.02), gold if (gui_ok and ju_ok) else dim_c, maxf(1.4, radius * 0.10), true)
			if gui_ok:
				canvas.draw_circle(c, radius * 0.88, Color(gui_c.r, gui_c.g, gui_c.b, 0.22))
			canvas.draw_arc(c, radius * 0.86, 0.0, TAU, 36, gui_c if gui_ok else Color(gui_c.r, gui_c.g, gui_c.b, 0.45), maxf(1.8, radius * 0.14), true)
			var dh := radius * 0.74
			var diam := PackedVector2Array([
				c + Vector2(0.0, -dh),
				c + Vector2(dh, 0.0),
				c + Vector2(0.0, dh),
				c + Vector2(-dh, 0.0),
			])
			if ju_ok:
				canvas.draw_colored_polygon(diam, Color(ju_c.r, ju_c.g, ju_c.b, 0.28))
			var d_line := diam.duplicate()
			d_line.append(diam[0])
			canvas.draw_polyline(d_line, ju_c if ju_ok else Color(ju_c.r, ju_c.g, ju_c.b, 0.58), maxf(1.8, radius * 0.14), true)
			canvas.draw_circle(c, radius * 0.22, gold if (gui_ok and ju_ok) else dim_c)
			return true

	return false


static func draw_carried_mini_icon_ext(canvas: CanvasItem, orb_p: Vector2, icon_id: String, gold_col: Color, accent_col: Color) -> bool:
	if icon_id.begins_with("leaf_"):
		var pts := PackedVector2Array([orb_p + Vector2(0.0, 6.0)])
		for i in range(7):
			var a := lerpf(-PI * 0.82, -PI * 0.18, float(i) / 6.0)
			pts.append(orb_p + Vector2(0.0, 6.0) + Vector2(cos(a), sin(a)) * 11.0)
		canvas.draw_colored_polygon(pts, Color("#E7B454"))
		return true
	if icon_id.begins_with("pylon_"):
		canvas.draw_rect(Rect2(orb_p + Vector2(-3.2, -5.5), Vector2(6.4, 11.0)), Color("#56968A"), true)
		canvas.draw_circle(orb_p + Vector2(0.0, -5.8), 3.0, gold_col)
		return true
	if icon_id.begins_with("pier_"):
		canvas.draw_rect(Rect2(orb_p + Vector2(-6.0, -6.0), Vector2(12.0, 12.0)), Color("#4D7588"), true)
		canvas.draw_rect(Rect2(orb_p + Vector2(-6.0, -6.0), Vector2(12.0, 12.0)), gold_col, false, 1.3)
		return true
	if icon_id.begins_with("censer_"):
		canvas.draw_circle(orb_p + Vector2(0.0, 1.5), 5.8, Color("#856343"))
		canvas.draw_line(orb_p + Vector2(-5.5, 1.5), orb_p + Vector2(5.5, 1.5), gold_col, 1.4, true)
		canvas.draw_circle(orb_p + Vector2(0.0, -5.5), 2.0, accent_col)
		return true
	return false
