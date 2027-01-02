class_name ArtifactDrawKit
extends RefCounted
## 四章與雲頂純符號精雕古器繪製庫（零漢字貼字！以純幾何器型、動態機關與表意浮雕讓玩家直覺領會空間法則）


## 統一調度各章專屬古器外觀（傳入當境動態參數：矩轉角、井口開合比例、太極翻轉狀態）
static func draw_artifact(
	canvas: CanvasItem,
	pos: Vector2,
	art: Dictionary,
	rim_col: Color,
	gold_col: Color,
	accent_col: Color,
	ink_col: Color,
	in_reach: bool,
	time_sec: float,
	is_inverted_wu: bool = false,
	ju_rot: float = 0.0,
	well_wide_ratio: float = 1.0
) -> void:
	var shape: String = str(art.get("shape", "circle"))
	var art_id: String = str(art.get("id", ""))
	var stamp: String = str(art.get("stamp", "wu"))
	var bob := sin(time_sec * 2.6 + pos.x * 0.02) * 2.4
	var c := pos + Vector2(0.0, bob)

	# 觸及範圍鎏金星盤呼應環
	if in_reach:
		var pulse_r := 32.0 + 3.5 * sin(time_sec * 4.4)
		canvas.draw_circle(pos, pulse_r, Color(gold_col.r, gold_col.g, gold_col.b, 0.12))
		canvas.draw_arc(pos, pulse_r, 0.0, TAU, 40, Color(gold_col.r, gold_col.g, gold_col.b, 0.86), 2.0, true)
		ObliqueDrawKit.draw_dashed_circle(canvas, pos, pulse_r + 5.0, Color(accent_col.r, accent_col.g, accent_col.b, 0.45), 1.2, 24)

	# 優先使用精繪 2D 古器精靈，並配搭實體 3D 玉石托盤底台與斜向接地影，令古器穩重釘於石面、不再飄浮單薄
	var spr_key := SpriteKit.resolve_artifact_sprite_key(art)
	if spr_key != "":
		var art_tex := SpriteKit.get_tex(spr_key)
		if art_tex != null:
			var is_tall_prop := spr_key in ["art_pier", "art_censer", "art_pylon"]
			canvas.draw_circle(pos + Vector2(5.5, 9.0), 25.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.26))
			canvas.draw_circle(c, 30.0, Color(rim_col.r, rim_col.g, rim_col.b, 0.16))
			if not is_tall_prop:
				if spr_key == "art_ju":
					var hs_p := 22.0
					var b_pts := _rot_rect_pts(c + Vector2(0.0, 5.0), Vector2(-hs_p, -hs_p), Vector2(hs_p * 2.0, hs_p * 2.0), ju_rot)
					canvas.draw_colored_polygon(b_pts, rim_col.darkened(0.32))
					var p_pts := _rot_rect_pts(c, Vector2(-hs_p, -hs_p), Vector2(hs_p * 2.0, hs_p * 2.0), ju_rot)
					canvas.draw_colored_polygon(p_pts, Color(0.985, 0.962, 0.915, 0.96))
					var p_line := p_pts.duplicate()
					p_line.append(p_pts[0])
					canvas.draw_polyline(p_line, rim_col, 2.2, true)
				else:
					canvas.draw_circle(c + Vector2(0.0, 5.0), 24.0, rim_col.darkened(0.30))
					canvas.draw_circle(c, 24.0, Color(0.975, 0.965, 0.935, 0.96))
					canvas.draw_arc(c, 24.0, 0.0, TAU, 40, rim_col, 2.4, true)
					canvas.draw_arc(c, 20.0, 0.0, TAU, 36, Color(gold_col.r, gold_col.g, gold_col.b, 0.56), 1.1, true)
			var spr_rot := ju_rot if spr_key == "art_ju" else (sin(time_sec * 1.8) * 0.05 if spr_key == "art_leaf" else 0.0)
			var spr_sz := 54.0 if is_tall_prop else 44.0
			var spr_pos := (c + Vector2(0.0, -4.0)) if is_tall_prop else c
			var spr_col := Color(0.96, 0.99, 1.0, 1.0) if (spr_key == "art_taiji" and is_inverted_wu) else Color.WHITE
			SpriteKit.draw_sprite_quad(canvas, art_tex, spr_pos, Vector2(spr_sz, spr_sz), spr_rot, false, spr_col)
			return

	match shape:
		"circle":
			_draw_bronze_compass_gui(canvas, pos, c, rim_col, gold_col, accent_col, ink_col, time_sec)
		"square":
			_draw_gilded_carpenter_ju(canvas, pos, c, rim_col, gold_col, accent_col, ink_col, ju_rot)
		"orb":
			_draw_well_jade_orb(canvas, pos, c, rim_col, gold_col, ink_col, time_sec, well_wide_ratio)
		"block":
			_draw_mirror_relief_slab(canvas, pos, c, art_id == "flower_a", gold_col, ink_col, time_sec)
		"stamp_block":
			_draw_taiji_seal_block(canvas, pos, c, stamp, gold_col, ink_col, time_sec, is_inverted_wu)
		_:
			ArtifactDrawKitExt.draw_artifact_ext(canvas, pos, c, art, rim_col, gold_col, accent_col, ink_col, time_sec)


## 1. 第壹章青銅圓規星儀（實體 3D 玉石圓座＋斜向投影＋雙股青銅圓規與硃砂寶頂）
static func _draw_bronze_compass_gui(canvas: CanvasItem, base_p: Vector2, c: Vector2, rim_col: Color, gold_col: Color, accent_col: Color, ink_col: Color, t: float) -> void:
	# 統一斜向長影與 3D 玉座厚度（立於庭院石面之上，消滅扁平貼圖感）
	canvas.draw_circle(base_p + Vector2(5.5, 9.5), 24.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.22))
	canvas.draw_circle(c + Vector2(0.0, 5.5), 23.0, rim_col.darkened(0.28))
	canvas.draw_circle(c, 29.0, Color(rim_col.r, rim_col.g, rim_col.b, 0.15))

	var bronze := Color("#8C6738")
	var bronze_hi := Color("#E8C47E")
	# 溫玉圓底＋青玉圓域雙環（直覺對應青玉圓域）
	canvas.draw_circle(c, 23.0, Color(0.955, 0.975, 0.962, 0.96))
	canvas.draw_arc(c, 23.0, 0.0, TAU, 44, rim_col, 3.0, true)
	canvas.draw_arc(c, 18.8, 0.0, TAU, 40, Color(gold_col.r, gold_col.g, gold_col.b, 0.72), 1.3, true)
	canvas.draw_arc(c, 12.5, 0.0, TAU, 32, Color(rim_col.r, rim_col.g, rim_col.b, 0.34), 1.0, true)

	# 十二分度微星點與四隅青玉鉚珠
	for i in range(4):
		var a := float(i) * PI * 0.5 + t * 0.28
		var sp := c + Vector2(cos(a), sin(a)) * 23.0
		canvas.draw_circle(sp, 3.0, rim_col)
		canvas.draw_circle(sp, 1.3, Color(1.0, 0.99, 0.94, 0.92))

	# 精雕青銅圓規雙股（由頂端寶頂展開成畫圓姿態，足尖點於內切圓周）
	var apex := c + Vector2(0.0, -14.0)
	var foot_l := c + Vector2(-11.5, 13.0)
	var foot_r := c + Vector2(11.5, 13.0)
	canvas.draw_arc(apex, 18.5, PI * 0.28, PI * 0.72, 18, gold_col, 2.2, true)
	canvas.draw_line(apex, foot_l, bronze.darkened(0.22), 4.4, true)
	canvas.draw_line(apex, foot_l, bronze_hi, 1.9, true)
	canvas.draw_line(apex, foot_r, bronze.darkened(0.16), 4.4, true)
	canvas.draw_line(apex, foot_r, bronze_hi, 1.7, true)
	# 雙股尖端青玉畫針微光點
	canvas.draw_circle(foot_l, 2.1, rim_col)
	canvas.draw_circle(foot_r, 2.1, rim_col)
	# 頂端硃砂鎏金樞軸寶頂
	canvas.draw_circle(apex, 5.4, bronze)
	canvas.draw_circle(apex, 3.5, accent_col)
	canvas.draw_circle(apex + Vector2(-1.0, -1.0), 1.3, Color(1.0, 0.96, 0.88, 0.92))


## 2. 第壹章鎏金魯班曲尺（實體 3D 玉方台座＋斜向投影＋隨 Q 同步旋轉 0°/45°）
static func _draw_gilded_carpenter_ju(canvas: CanvasItem, base_p: Vector2, c: Vector2, rim_col: Color, gold_col: Color, accent_col: Color, ink_col: Color, rot: float) -> void:
	canvas.draw_circle(base_p + Vector2(5.5, 9.5), 24.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.22))
	canvas.draw_circle(c, 29.0, Color(gold_col.r, gold_col.g, gold_col.b, 0.15))

	# 實體立體方台厚底與隨 Q 同步旋轉之溫潤方形玉托台
	var hs := 20.5
	var base_pts := _rot_rect_pts(c + Vector2(0.0, 5.5), Vector2(-hs, -hs), Vector2(hs * 2.0, hs * 2.0), rot)
	canvas.draw_colored_polygon(base_pts, rim_col.darkened(0.30))
	var pad_pts := _rot_rect_pts(c, Vector2(-hs, -hs), Vector2(hs * 2.0, hs * 2.0), rot)
	canvas.draw_colored_polygon(pad_pts, Color(0.988, 0.964, 0.916, 0.97))
	var pad_line := pad_pts.duplicate()
	pad_line.append(pad_pts[0])
	canvas.draw_polyline(pad_line, rim_col, 2.5, true)

	var in_pts := _rot_rect_pts(c, Vector2(-16.0, -16.0), Vector2(32.0, 32.0), rot)
	var in_line := in_pts.duplicate()
	in_line.append(in_pts[0])
	canvas.draw_polyline(in_line, Color(gold_col.r, gold_col.g, gold_col.b, 0.56), 1.1, true)

	# 精雕 L 形青銅鎏金曲尺（隨 rot 旋轉）
	var brass := Color("#9A6B2F")
	var brass_hi := Color("#F2CE88")
	var v_arm := _rot_rect_pts(c, Vector2(-13.5, -13.5), Vector2(7.8, 27.0), rot)
	var h_arm := _rot_rect_pts(c, Vector2(-13.5, 5.7), Vector2(27.0, 7.8), rot)
	canvas.draw_colored_polygon(v_arm, brass)
	canvas.draw_colored_polygon(h_arm, brass)
	canvas.draw_line(c + Vector2(-12.2, -12.0).rotated(rot), c + Vector2(-12.2, 12.0).rotated(rot), brass_hi, 1.6, true)
	canvas.draw_line(c + Vector2(-12.0, 7.0).rotated(rot), c + Vector2(12.0, 7.0).rotated(rot), brass_hi, 1.6, true)

	# 曲尺雙臂精細寸分金刻度
	for i in range(1, 5):
		var ty := -13.5 + float(i) * 4.8
		canvas.draw_line(c + Vector2(-9.2, ty).rotated(rot), c + Vector2(-5.7, ty).rotated(rot), Color(1.0, 0.97, 0.86, 0.92), 1.1, true)
		var tx := -6.2 + float(i) * 4.6
		canvas.draw_line(c + Vector2(tx, 5.7).rotated(rot), c + Vector2(tx, 9.2).rotated(rot), Color(1.0, 0.97, 0.86, 0.92), 1.1, true)

	# 右上內嵌幾何直角方框（強化「矩生方域」視覺直覺！）
	var sq_pts := _rot_rect_pts(c, Vector2(-1.5, -11.5), Vector2(12.5, 12.5), rot)
	canvas.draw_colored_polygon(sq_pts, Color(gold_col.r, gold_col.g, gold_col.b, 0.24))
	var sq_line := sq_pts.duplicate()
	sq_line.append(sq_pts[0])
	canvas.draw_polyline(sq_line, rim_col, 1.5, true)
	# 直角樞點硃砂釘
	canvas.draw_circle(c + Vector2(-9.6, 9.6).rotated(rot), 2.6, accent_col)


## 3. 第貳章古井窺天玉樞（純符號零文字：八角古井欄＋陶靛雙極鑲扣＋隨 Q 開合之窺天光圈與流雲）
static func _draw_well_jade_orb(canvas: CanvasItem, base_p: Vector2, c: Vector2, rim_col: Color, gold_col: Color, ink_col: Color, t: float, wide_ratio: float) -> void:
	canvas.draw_circle(base_p + Vector2(2.0, 7.0), 25.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.20))
	canvas.draw_circle(c, 31.0, Color(rim_col.r, rim_col.g, rim_col.b, 0.16))

	# 八角古石井欄外座
	var oct := PackedVector2Array()
	for i in range(8):
		var a := float(i) * (TAU / 8.0) + PI / 8.0
		oct.append(c + Vector2(cos(a), sin(a)) * 24.0)
	canvas.draw_colored_polygon(oct, Color("#687C86"))
	var oct_line := oct.duplicate()
	oct_line.append(oct[0])
	canvas.draw_polyline(oct_line, Color("#354A54"), 2.2, true)

	# 井欄四隅交替鑲嵌「暖陶／青靛」雙色玉扣（暗示內融暖陶、外穿青靛之雙界法則！）
	var terra_c := Color("#D89476")
	var indigo_c := Color("#6E90B0")
	for i in range(8):
		var a := float(i) * (TAU / 8.0)
		var p0 := c + Vector2(cos(a), sin(a)) * 17.0
		var p1 := c + Vector2(cos(a), sin(a)) * 23.0
		canvas.draw_line(p0, p1, terra_c if i % 2 == 0 else indigo_c, 2.8, true)

	# 深邃井口天鏡（隨 Q 廣視／窄觀實時開合之金邊光圈！）
	canvas.draw_circle(c, 16.5, Color("#2D4A54"))
	var iris_r := lerpf(9.5, 15.2, clampf(wide_ratio, 0.0, 1.0))
	canvas.draw_circle(c, iris_r, rim_col.lightened(0.18))
	canvas.draw_circle(c + Vector2(-1.5, -1.5), iris_r * 0.72, Color(0.84, 0.96, 0.95, 0.82))
	# 鏡中緩緩飄流之微雲與天星
	var wa := t * 0.60
	canvas.draw_arc(c, iris_r * 0.68, wa, wa + 1.5, 14, Color(1.0, 0.99, 0.95, 0.86), 1.7, true)
	canvas.draw_arc(c, iris_r * 0.68, wa + PI, wa + PI + 1.3, 14, Color(1.0, 0.99, 0.95, 0.56), 1.4, true)
	canvas.draw_circle(c, 2.4, Color(1.0, 0.97, 0.84, 0.95))
	# 機械鎏金光圈環與四向開合微齒
	canvas.draw_arc(c, iris_r, 0.0, TAU, 32, gold_col, 2.0, true)
	for i in range(4):
		var a := float(i) * PI * 0.5 + PI * 0.25
		canvas.draw_circle(c + Vector2(cos(a), sin(a)) * iris_r, 1.8, gold_col)


## 4. 第參章鏡花／水月浮雕石碑（純符號零文字：八瓣珊瑚浮蓮 vs 雲月青銅古鏡）
static func _draw_mirror_relief_slab(canvas: CanvasItem, base_p: Vector2, c: Vector2, is_lotus: bool, gold_col: Color, ink_col: Color, t: float) -> void:
	var frame_r := Rect2(base_p - Vector2(38.0, 38.0), Vector2(76.0, 76.0))
	canvas.draw_rect(frame_r, Color(0.95, 0.88, 0.78, 0.45), true)
	canvas.draw_rect(frame_r, Color(gold_col.r, gold_col.g, gold_col.b, 0.78), false, 1.8)
	canvas.draw_rect(frame_r.grow(-5.5), Color(ink_col.r, ink_col.g, ink_col.b, 0.18), false, 1.0)
	for corner in [frame_r.position + Vector2(5.5, 5.5), Vector2(frame_r.end.x - 5.5, frame_r.position.y + 5.5), frame_r.end - Vector2(5.5, 5.5), Vector2(frame_r.position.x + 5.5, frame_r.end.y - 5.5)]:
		canvas.draw_circle(corner, 2.6, gold_col)

	# 浮雕圓鏡底座
	canvas.draw_circle(c + Vector2(1.5, 3.0), 25.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.14))
	canvas.draw_circle(c, 24.5, Color(0.988, 0.972, 0.940, 0.98))
	canvas.draw_arc(c, 24.5, 0.0, TAU, 40, gold_col, 2.4, true)
	canvas.draw_arc(c, 20.5, 0.0, TAU, 36, Color(gold_col.r, gold_col.g, gold_col.b, 0.45), 1.0, true)

	if is_lotus:
		# 純粹八瓣雙層珊瑚粉浮蓮（內綻金蕊，無任何文字干擾）
		var petal_outer := Color("#DC8078")
		var petal_inner := Color("#F9D8D2")
		for i in range(8):
			var a := float(i) * (TAU / 8.0) + t * 0.12
			_draw_rotated_ellipse(canvas, c + Vector2(cos(a), sin(a)) * 11.8, 8.2, 4.0, a, Color(petal_outer.r, petal_outer.g, petal_outer.b, 0.90))
			_draw_rotated_ellipse(canvas, c + Vector2(cos(a), sin(a)) * 8.6, 5.2, 2.5, a, Color(petal_inner.r, petal_inner.g, petal_inner.b, 0.88))
		canvas.draw_circle(c, 5.6, Color("#F5CA72"))
		canvas.draw_arc(c, 5.6, 0.0, TAU, 20, Color("#B57B32"), 1.3, true)
		for i in range(6):
			var sa := float(i) * (TAU / 6.0)
			canvas.draw_circle(c + Vector2(cos(sa), sin(sa)) * 2.6, 1.0, Color("#FFF7DC"))
	else:
		# 純粹深黛雲月青銅古鏡（鎏金鉤月＋三顆星輝＋雙縷祥雲，無任何文字干擾）
		canvas.draw_circle(c, 19.2, Color("#445D73"))
		canvas.draw_circle(c + Vector2(-2.2, -2.0), 11.2, Color("#F8DE97"))
		canvas.draw_circle(c + Vector2(3.6, -4.4), 9.8, Color("#445D73"))
		# 三點微星
		canvas.draw_circle(c + Vector2(8.5, -6.5), 1.6, Color("#FFF6D8"))
		canvas.draw_circle(c + Vector2(10.8, 0.5), 1.2, Color("#F8DE97"))
		canvas.draw_circle(c + Vector2(4.2, -11.5), 1.1, Color("#FFF6D8"))
		# 鏡下祥雲與水波微弧
		canvas.draw_arc(c + Vector2(-6.0, 9.2), 5.8, PI, TAU, 12, Color(0.98, 0.95, 0.88, 0.82), 1.8, true)
		canvas.draw_arc(c + Vector2(3.8, 10.2), 4.8, PI, TAU, 12, Color(0.98, 0.95, 0.88, 0.74), 1.6, true)


## 5. 第肆章太極陰陽覆斗石璽（純符號零文字：石座配色與四角玉釘呼應有／無極性，中央緩轉雙魚太極）
static func _draw_taiji_seal_block(canvas: CanvasItem, base_p: Vector2, c: Vector2, stamp: String, gold_col: Color, ink_col: Color, t: float, is_inverted_wu: bool) -> void:
	var outer_r := Rect2(base_p - Vector2(31.0, 31.0), Vector2(62.0, 62.0))
	canvas.draw_rect(Rect2(outer_r.position + Vector2(2.0, 4.0), outer_r.size), Color(ink_col.r, ink_col.g, ink_col.b, 0.16), true)
	var is_walkable_now := (stamp == "wu" and is_inverted_wu) or (stamp == "you" and not is_inverted_wu)
	var base_fill := Color("#EAF6F8") if is_walkable_now else Color("#365266")
	canvas.draw_rect(outer_r, base_fill, true)
	canvas.draw_rect(outer_r, gold_col, false, 2.2)
	canvas.draw_rect(outer_r.grow(-4.8), Color(gold_col.r, gold_col.g, gold_col.b, 0.48), false, 1.0)

	# 四角極性玉珠與可執搬鎏金角爪（明確區隔可移太極印石與靜態玄青牆體！）
	var gem_col := Color("#54A8B2") if is_walkable_now else gold_col
	var brk_r := outer_r.grow(3.5)
	var b_len := 11.0
	var brk_col := Color(gold_col.r, gold_col.g, gold_col.b, 0.94)
	canvas.draw_line(brk_r.position, brk_r.position + Vector2(b_len, 0.0), brk_col, 2.2, true)
	canvas.draw_line(brk_r.position, brk_r.position + Vector2(0.0, b_len), brk_col, 2.2, true)
	canvas.draw_line(Vector2(brk_r.end.x, brk_r.position.y), Vector2(brk_r.end.x - b_len, brk_r.position.y), brk_col, 2.2, true)
	canvas.draw_line(Vector2(brk_r.end.x, brk_r.position.y), Vector2(brk_r.end.x, brk_r.position.y + b_len), brk_col, 2.2, true)
	canvas.draw_line(brk_r.end, brk_r.end - Vector2(b_len, 0.0), brk_col, 2.2, true)
	canvas.draw_line(brk_r.end, brk_r.end - Vector2(0.0, b_len), brk_col, 2.2, true)
	canvas.draw_line(Vector2(brk_r.position.x, brk_r.end.y), Vector2(brk_r.position.x + b_len, brk_r.end.y), brk_col, 2.2, true)
	canvas.draw_line(Vector2(brk_r.position.x, brk_r.end.y), Vector2(brk_r.position.x, brk_r.end.y - b_len), brk_col, 2.2, true)
	for corner in [outer_r.position + Vector2(5.5, 5.5), Vector2(outer_r.end.x - 5.5, outer_r.position.y + 5.5), outer_r.end - Vector2(5.5, 5.5), Vector2(outer_r.position.x + 5.5, outer_r.end.y - 5.5)]:
		canvas.draw_circle(corner, 2.8, gem_col)

	# 中央建築級青銅玉雕陰陽日晷浮雕（以玉石浮雕與青銅環取代生硬黑白平面剪貼圖示）
	var rad := 16.5
	var yang_c := Color("#F4EDE0")
	var yin_c := Color("#3E6275")
	var rot := t * 0.24 + (PI if stamp == "you" else 0.0)
	# 內凹石槽陰影底圈
	canvas.draw_circle(c + Vector2(1.0, 2.2), rad + 2.0, Color(ink_col.r, ink_col.g, ink_col.b, 0.24))
	canvas.draw_circle(c, rad + 1.5, Color("#8E6E3E"))
	_draw_semicircle(canvas, c, rad, rot, rot + PI, yang_c)
	_draw_semicircle(canvas, c, rad, rot + PI, rot + TAU, yin_c)
	var head_a := c + Vector2(cos(rot), sin(rot)) * (rad * 0.48)
	var head_b := c - Vector2(cos(rot), sin(rot)) * (rad * 0.48)
	canvas.draw_circle(head_a, rad * 0.48, yang_c)
	canvas.draw_circle(head_b, rad * 0.48, yin_c)
	# 雙玉核心綴點（柔和玉青與鎏金，不再死黑死白）
	canvas.draw_circle(head_a, rad * 0.16, Color("#4D8B8E"))
	canvas.draw_circle(head_b, rad * 0.16, Color("#E7BA68"))
	canvas.draw_arc(c, rad, 0.0, TAU, 36, gold_col, 1.9, true)
	canvas.draw_arc(c, rad * 0.66, 0.0, TAU, 24, Color(gold_col.r, gold_col.g, gold_col.b, 0.28), 0.9, true)


## 6. 第肆章「正負翻轉支點金檻」（建築級帶南北短石階之中庸石台＋浮雕青銅星儀轉盤，消滅平面家電圖示感）
static func draw_threshold_fulcrum(canvas: CanvasItem, tr: Rect2, is_wu: bool, on_th: bool, pal: Dictionary, t: float) -> void:
	var ink: Color = pal["ink"]
	var gold: Color = pal["gold"]
	# 外圍石階基座與斜向落地陰影
	canvas.draw_rect(Rect2(tr.position + Vector2(4.0, 8.0), tr.size), Color(ink.r, ink.g, ink.b, 0.24), true)
	# 南北兩側三級短石階
	var step_top := Color("#E2C691")
	var step_side := Color("#B88F52")
	for s_idx in range(2):
		var dy_s := float(s_idx) * 3.5
		canvas.draw_rect(Rect2(tr.position.x + 10.0, tr.end.y - 7.0 + dy_s, tr.size.x - 20.0, 3.0), step_top if s_idx == 0 else step_side, true)
		canvas.draw_rect(Rect2(tr.position.x + 10.0, tr.position.y - 3.5 + dy_s * 0.5, tr.size.x - 20.0, 2.2), step_side, true)
	# 左右石護欄側頰
	canvas.draw_rect(Rect2(tr.position.x - 2.0, tr.position.y + 2.0, 5.0, tr.size.y - 6.0), Color("#D2AE70"), true)
	canvas.draw_rect(Rect2(tr.end.x - 3.0, tr.position.y + 2.0, 5.0, tr.size.y - 6.0), Color("#D2AE70"), true)
	canvas.draw_rect(Rect2(Vector2(tr.position.x, tr.end.y - 6.0), Vector2(tr.size.x, 6.0)), Color("#B88E50"), true)
	var top_th := Rect2(tr.position, Vector2(tr.size.x, tr.size.y - 6.0))
	canvas.draw_rect(top_th, pal["thresh_top"], true)
	canvas.draw_rect(top_th, gold if on_th else pal["thresh_rim"], false, 2.5 if on_th else 1.6)
	canvas.draw_rect(top_th.grow(-4.5), Color(1.0, 0.98, 0.90, 0.65 if on_th else 0.30), false, 1.0)

	# 中央浮雕青銅星儀圓樞（半玉白／半黛青浮雕盤＋雙星軌金珠，不再像平面重新整理圖示）
	var c := top_th.get_center()
	var disc_r := 13.0
	if on_th:
		canvas.draw_circle(c, disc_r + 8.5 + 2.0 * sin(t * 4.0), Color(gold.r, gold.g, gold.b, 0.24))
	canvas.draw_circle(c + Vector2(1.0, 2.0), disc_r + 1.5, Color(ink.r, ink.g, ink.b, 0.20))
	var flip_ang := (PI if is_wu else 0.0) + (sin(t * 2.5) * 0.16 if on_th else 0.0)
	_draw_semicircle(canvas, c, disc_r, flip_ang - PI * 0.5, flip_ang + PI * 0.5, Color("#F6EFE2"))
	_draw_semicircle(canvas, c, disc_r, flip_ang + PI * 0.5, flip_ang + PI * 1.5, Color("#4C788C"))
	canvas.draw_arc(c, disc_r, 0.0, TAU, 28, gold if on_th else Color("#8C6738"), 1.9, true)
	canvas.draw_circle(c, 3.0, gold if on_th else Color("#9C763E"))
	# 精緻青銅星軌外環與雙星珠（動態繞轉表達空間翻轉之樞紐）
	var orb_r := disc_r + 6.0
	var acc_c: Color = pal["accent"]
	var ring_c: Color = Color(gold.r, gold.g, gold.b, 0.86) if on_th else Color(ink.r, ink.g, ink.b, 0.34)
	canvas.draw_arc(c, orb_r, 0.0, TAU, 32, ring_c, 1.2, true)
	var orb_a := t * (1.8 if on_th else 0.45)
	canvas.draw_circle(c + Vector2(cos(orb_a), sin(orb_a)) * orb_r, 2.6, acc_c if on_th else gold)
	canvas.draw_circle(c - Vector2(cos(orb_a), sin(orb_a)) * orb_r, 2.4, Color("#4D8B8E"))


## 7. 四章＋雲頂通用純幾何表意紋章（共用供「祭壇核心」、「牌坊匾額」與「雲頂四隅玉印」，全場零漢字！）
static func draw_chapter_emblem(
	canvas: CanvasItem,
	c: Vector2,
	mode: String,
	radius: float,
	pal: Dictionary,
	unlocked: bool,
	time_sec: float,
	extra: Dictionary = {}
) -> void:
	var gold: Color = pal.get("gold", Color("#D49E52"))
	var accent: Color = pal.get("accent", Color("#C25138"))
	var ink: Color = pal.get("ink", Color("#20323A"))
	var dim_c := Color(ink.r, ink.g, ink.b, 0.34)

	match mode:
		"fang_yuan":
			# 天圓斜菱互鎖機關：外圓槽呼應青玉圓規、內 45° 斜菱方槽呼應按 Q 旋轉 45° 之暖砂曲尺！
			var gui_ok := bool(extra.get("gui_ok", unlocked))
			var ju_ok := bool(extra.get("ju_ok", unlocked))
			var gui_c: Color = pal.get("gui_rim", Color("#3C7D76"))
			var ju_c: Color = pal.get("ju_rim", Color("#B07339"))
			# 外圓玉槽
			if gui_ok:
				canvas.draw_circle(c, radius * 0.92, Color(gui_c.r, gui_c.g, gui_c.b, 0.20))
			canvas.draw_arc(c, radius * 0.90, 0.0, TAU, 36, gui_c if gui_ok else Color(gui_c.r, gui_c.g, gui_c.b, 0.44), maxf(1.6, radius * 0.14), true)
			# 內 45° 斜菱方金槽（一眼直覺召喚按 Q 旋轉曲尺 45°！）
			var dh := radius * 0.78
			var diam := PackedVector2Array([
				c + Vector2(0.0, -dh),
				c + Vector2(dh, 0.0),
				c + Vector2(0.0, dh),
				c + Vector2(-dh, 0.0),
			])
			if ju_ok:
				canvas.draw_colored_polygon(diam, Color(ju_c.r, ju_c.g, ju_c.b, 0.26))
			var d_line := diam.duplicate()
			d_line.append(diam[0])
			canvas.draw_polyline(d_line, ju_c if ju_ok else Color(ju_c.r, ju_c.g, ju_c.b, 0.56), maxf(1.6, radius * 0.14), true)
			# 方圓斜菱並合時中央綻放金心星輝
			if gui_ok and ju_ok:
				canvas.draw_circle(c, radius * 0.24, gold)
				canvas.draw_circle(c, radius * 0.11, Color("#FFFDF4"))
			else:
				canvas.draw_circle(c, radius * 0.14, dim_c)

		"well_sky":
			# 八角井口仰望八芒天日與雲氣
			var well_c: Color = pal.get("well_rim", Color("#347274"))
			canvas.draw_circle(c, radius * 0.88, Color(0.84, 0.95, 0.94, 0.72 if unlocked else 0.35))
			canvas.draw_arc(c, radius * 0.88, 0.0, TAU, 32, well_c if unlocked else dim_c, maxf(1.6, radius * 0.12), true)
			var ray_c := gold if unlocked else dim_c
			for i in range(8):
				var a := float(i) * (TAU / 8.0) + time_sec * 0.18
				canvas.draw_line(c + Vector2(cos(a), sin(a)) * (radius * 0.42), c + Vector2(cos(a), sin(a)) * (radius * 0.72), ray_c, maxf(1.2, radius * 0.09), true)
			canvas.draw_circle(c, radius * 0.32, accent if unlocked else dim_c)
			canvas.draw_circle(c, radius * 0.16, Color("#FFF7DC"))

		"mirror_moon":
			# 水月倒影銅鏡：上懸滿月／鉤月、中分鎏金鏡線、下映三道碧波倒影
			var rim_c: Color = pal.get("refl_rim", Color("#468B87"))
			canvas.draw_circle(c, radius * 0.88, Color("#496278") if unlocked else Color(ink.r, ink.g, ink.b, 0.22))
			canvas.draw_arc(c, radius * 0.88, 0.0, TAU, 32, gold if unlocked else dim_c, maxf(1.5, radius * 0.11), true)
			# 上半弦月
			var mp := c + Vector2(-radius * 0.12, -radius * 0.32)
			canvas.draw_circle(mp, radius * 0.30, Color("#F8DE97"))
			canvas.draw_circle(mp + Vector2(radius * 0.15, -radius * 0.08), radius * 0.25, Color("#496278") if unlocked else Color("#858996"))
			# 中央水平鏡線
			canvas.draw_line(c + Vector2(-radius * 0.78, radius * 0.05), c + Vector2(radius * 0.78, radius * 0.05), gold, maxf(1.2, radius * 0.08), true)
			# 下半水月波紋倒影
			for i in range(3):
				var wy := c.y + radius * (0.26 + float(i) * 0.19)
				var hw := radius * (0.52 - float(i) * 0.14)
				canvas.draw_line(Vector2(c.x - hw, wy), Vector2(c.x + hw, wy), Color(0.78, 0.95, 0.92, 0.88) if unlocked else rim_c, maxf(1.2, radius * 0.09), true)

		"yin_yang":
			# 純粹太極雙魚陰陽紋
			var rad := radius * 0.84
			var yang_c := Color("#FAF6EC")
			var yin_c := Color("#2D4859")
			var rot := time_sec * 0.22
			_draw_semicircle(canvas, c, rad, rot, rot + PI, yang_c)
			_draw_semicircle(canvas, c, rad, rot + PI, rot + TAU, yin_c)
			var ha := c + Vector2(cos(rot), sin(rot)) * (rad * 0.5)
			var hb := c - Vector2(cos(rot), sin(rot)) * (rad * 0.5)
			canvas.draw_circle(ha, rad * 0.5, yang_c)
			canvas.draw_circle(hb, rad * 0.5, yin_c)
			canvas.draw_circle(ha, rad * 0.16, yin_c)
			canvas.draw_circle(hb, rad * 0.16, yang_c)
			canvas.draw_arc(c, rad, 0.0, TAU, 32, gold if unlocked else dim_c, maxf(1.5, radius * 0.11), true)

		_:
			if ArtifactDrawKitExt.draw_chapter_emblem_ext(canvas, c, mode, radius, pal, unlocked, time_sec, extra):
				return
			# 雲頂終章「十境合璧蓮華天儀」
			for i in range(4):
				var a := float(i) * PI * 0.5 + time_sec * 0.15
				_draw_rotated_ellipse(canvas, c + Vector2(cos(a), sin(a)) * (radius * 0.44), radius * 0.46, radius * 0.22, a, Color(accent.r, accent.g, accent.b, 0.82))
			canvas.draw_arc(c, radius * 0.88, 0.0, TAU, 36, gold, maxf(1.8, radius * 0.12), true)
			canvas.draw_circle(c, radius * 0.34, Color("#9ED2CE"))
			canvas.draw_arc(c, radius * 0.34, 0.0, TAU, 24, gold, maxf(1.4, radius * 0.09), true)
			canvas.draw_circle(c, radius * 0.14, Color("#FFFDF4"))


## 8. 雲頂終章十境八角鎏金徽章（純幾何十境標誌，零漢字）
static func draw_summit_seal_medallion(canvas: CanvasItem, pos: Vector2, mode: String, pal: Dictionary, time_sec: float, scale_k: float = 1.0) -> void:
	var gold: Color = pal["gold"]
	var ink: Color = pal["ink"]
	var bob := sin(time_sec * 2.0 + pos.x * 0.02) * 1.6
	var c := pos + Vector2(0.0, bob)
	canvas.draw_circle(pos + Vector2(2.0, 5.0), 21.0 * scale_k, Color(ink.r, ink.g, ink.b, 0.14))
	canvas.draw_circle(c, 25.0 * scale_k, Color(gold.r, gold.g, gold.b, 0.12))

	var oct := PackedVector2Array()
	for i in range(8):
		var a := float(i) * (TAU / 8.0) + PI / 8.0
		oct.append(c + Vector2(cos(a), sin(a)) * (22.5 * scale_k))
	canvas.draw_colored_polygon(oct, Color("#FBF6EC"))
	var oct_line := oct.duplicate()
	oct_line.append(oct[0])
	canvas.draw_polyline(oct_line, gold, maxf(1.6, 2.2 * scale_k), true)
	draw_chapter_emblem(canvas, c, mode, 14.5 * scale_k, pal, true, time_sec, {"gui_ok": true, "ju_ok": true})


## 9. 行者手持古器時身側懸浮之純符號微圖騰（徹底取代漢字小圓牌！）
static func draw_carried_mini_icon(canvas: CanvasItem, orb_p: Vector2, icon_id: String, gold_col: Color, accent_col: Color, ink_col: Color, time_sec: float) -> void:
	canvas.draw_circle(orb_p, 15.5, Color(gold_col.r, gold_col.g, gold_col.b, 0.18))
	canvas.draw_circle(orb_p, 11.8, Color(0.99, 0.975, 0.935, 0.97))
	canvas.draw_arc(orb_p, 11.8, 0.0, TAU, 24, gold_col, 2.0, true)

	var mini_key := SpriteKit.resolve_carried_sprite_key(icon_id)
	if mini_key != "":
		var mini_tex := SpriteKit.get_tex(mini_key)
		if mini_tex != null:
			SpriteKit.draw_sprite_quad(canvas, mini_tex, orb_p, Vector2(19.0, 19.0), 0.0, false, Color.WHITE)
			return

	match icon_id:
		"gui":
			canvas.draw_arc(orb_p, 7.6, 0.0, TAU, 20, Color("#3C7D76"), 1.6, true)
			canvas.draw_line(orb_p + Vector2(0.0, -5.8), orb_p + Vector2(-4.8, 5.2), Color("#8C6738"), 2.0, true)
			canvas.draw_line(orb_p + Vector2(0.0, -5.8), orb_p + Vector2(4.8, 5.2), Color("#8C6738"), 2.0, true)
			canvas.draw_circle(orb_p + Vector2(0.0, -5.8), 2.0, accent_col)
		"ju":
			canvas.draw_rect(Rect2(orb_p + Vector2(-6.2, -6.2), Vector2(3.6, 12.4)), Color("#9A6B2F"), true)
			canvas.draw_rect(Rect2(orb_p + Vector2(-6.2, 2.6), Vector2(12.4, 3.6)), Color("#9A6B2F"), true)
			canvas.draw_rect(Rect2(orb_p + Vector2(-0.5, -5.5), Vector2(6.0, 6.0)), Color("#B07339"), false, 1.3)
		"well_orb":
			canvas.draw_circle(orb_p, 7.4, Color("#347274"))
			canvas.draw_circle(orb_p + Vector2(-1.2, -1.2), 4.6, Color("#B4DCD9"))
			canvas.draw_arc(orb_p, 7.4, 0.0, TAU, 20, gold_col, 1.2, true)
		"flower_a":
			for i in range(6):
				var a := float(i) * (TAU / 6.0) + time_sec * 0.4
				_draw_rotated_ellipse(canvas, orb_p + Vector2(cos(a), sin(a)) * 4.5, 3.6, 1.8, a, Color("#DC8078"))
			canvas.draw_circle(orb_p, 2.5, gold_col)
		"flower_b":
			canvas.draw_circle(orb_p, 8.2, Color("#445D73"))
			canvas.draw_circle(orb_p + Vector2(-1.2, -0.5), 5.0, Color("#F8DE97"))
			canvas.draw_circle(orb_p + Vector2(1.8, -1.6), 4.4, Color("#445D73"))
		_:
			if ArtifactDrawKitExt.draw_carried_mini_icon_ext(canvas, orb_p, icon_id, gold_col, accent_col):
				return
			var rot := time_sec * 0.4
			_draw_semicircle(canvas, orb_p, 8.2, rot, rot + PI, Color("#FAF6EC"))
			_draw_semicircle(canvas, orb_p, 8.2, rot + PI, rot + TAU, Color("#2B4454"))
			canvas.draw_arc(orb_p, 8.2, 0.0, TAU, 20, ink_col, 1.0, true)


## 場景內極簡立體鍵帽浮標（清透宣紙微膠囊托字，零髒濁黑霧、白地與水域皆具極高可讀性）
static func draw_world_key_prompt(canvas: CanvasItem, anchor_pos: Vector2, key_label: String, action_text: String, gold_col: Color, accent_col: Color, ink_col: Color, time_sec: float, is_law_q: bool = false, is_space_hi: bool = false, dark_backdrop: bool = false) -> void:
	var emphasized := is_law_q or is_space_hi
	var jade_col := Color("#2B776F")
	var theme_col: Color = accent_col if is_law_q else (jade_col if is_space_hi else ink_col)
	var bob := sin(time_sec * 3.4) * (2.2 if emphasized else 1.4)
	var center := anchor_pos + Vector2(0.0, -52.0 + bob)
	var txt_font: Font = FontKit.sans()
	var txt_sz := 13 if emphasized else 12
	var measured_w := txt_font.get_string_size(action_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, txt_sz).x
	var has_key := key_label != ""
	var key_w := (maxf(28.0 if emphasized else 26.0, float(key_label.length()) * 8.2 + 14.0)) if has_key else 0.0
	var gap := 7.0 if has_key else 0.0
	var total_w := key_w + gap + measured_w
	var left_x := center.x - total_w * 0.5
	var cap_h := 22.0 if emphasized else 20.0

	# 潔淨微透膠囊托底（淺境一律採溫潤微透宣紙白底配深色淨字，僅夜空第玖章採深靛底配月白字，徹底根除灰黑髒霧！）
	var pill_pad_x := 8.0
	var pill_h := cap_h + 6.0
	var pill_r := Rect2(left_x - pill_pad_x, center.y - pill_h * 0.5, total_w + pill_pad_x * 2.0, pill_h)
	var pill_bg := Color(0.10, 0.14, 0.24, 0.80) if dark_backdrop else Color(0.992, 0.986, 0.968, 0.86)
	var pill_rim := Color(0.84, 0.88, 0.96, 0.24) if dark_backdrop else Color(ink_col.r, ink_col.g, ink_col.b, 0.18)
	canvas.draw_rect(Rect2(pill_r.position + Vector2(0.0, 2.0), pill_r.size), Color(0.08, 0.12, 0.18, 0.12), true)
	canvas.draw_rect(pill_r, pill_bg, true)
	canvas.draw_rect(pill_r, pill_rim, false, 1.0)

	var txt_x := left_x + key_w + gap
	if has_key:
		var cap_r := Rect2(left_x, center.y - cap_h * 0.5, key_w, cap_h)
		if emphasized:
			var pulse_a := 0.16 + 0.10 * (0.5 + 0.5 * sin(time_sec * 4.2))
			var aura_c: Color = gold_col if is_law_q else jade_col
			canvas.draw_rect(cap_r.grow(2.5), Color(aura_c.r, aura_c.g, aura_c.b, pulse_a), true)
			canvas.draw_rect(Rect2(cap_r.position + Vector2(0.0, 2.2), cap_r.size), theme_col.darkened(0.34), true)
			canvas.draw_rect(cap_r, theme_col, true)
			canvas.draw_rect(cap_r, Color("#FFECC4") if is_law_q else Color("#D6F3EE"), false, 1.0)
			ObliqueDrawKit.draw_centered_text(canvas, FontKit.sans(), cap_r.get_center() + Vector2(0.0, 0.5), key_label, 11 if key_label.length() > 2 else 12, Color("#FFFDF8"), key_w)
		else:
			canvas.draw_rect(Rect2(cap_r.position + Vector2(0.0, 1.8), cap_r.size), Color(ink_col.r, ink_col.g, ink_col.b, 0.22), true)
			canvas.draw_rect(cap_r, Color(0.985, 0.978, 0.958, 0.92), true)
			canvas.draw_rect(cap_r, Color(ink_col.r, ink_col.g, ink_col.b, 0.48), false, 1.1)
			ObliqueDrawKit.draw_centered_text(canvas, FontKit.sans(), cap_r.get_center() + Vector2(0.0, 0.5), key_label, 11, ink_col, key_w)

	var asc := txt_font.get_ascent(txt_sz)
	var desc := txt_font.get_descent(txt_sz)
	var baseline_y := center.y + (asc - desc) * 0.5
	if dark_backdrop:
		canvas.draw_string(txt_font, Vector2(txt_x, baseline_y), action_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, txt_sz, Color("#FFFDF8"))
	else:
		var txt_col: Color = Color("#8C2416") if is_law_q else (Color("#144D46") if is_space_hi else Color("#1D2E36"))
		canvas.draw_string(txt_font, Vector2(txt_x, baseline_y), action_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, txt_sz, txt_col)


## 隱藏裏謎題「失落殘頁墨碑」（陸上配溫潤青石小座；懸於雲海／水面時改以暖金雲氣柔暈托浮，絕不踩在隱形玻璃上！）
static func draw_secret_stele(canvas: CanvasItem, pos: Vector2, found: bool, pal: Dictionary, t: float, on_ground: bool = true) -> void:
	var ink: Color = pal.get("ink", Color("#20323A"))
	var gold: Color = pal.get("gold", Color("#DDA245"))
	var accent: Color = pal.get("accent", Color("#C25138"))
	var pulse := 0.5 + 0.5 * sin(t * 3.1 + pos.x * 0.03)
	var hover_y := sin(t * 2.4 + pos.y * 0.02) * 3.2

	if on_ground:
		# 陸上：接地斜影與低調石座台基
		canvas.draw_circle(pos + Vector2(3.0, 5.0), 15.0, Color(ink.r, ink.g, ink.b, 0.18))
		var base_pts := PackedVector2Array([
			pos + Vector2(-12.0, 1.0), pos + Vector2(12.0, 1.0),
			pos + Vector2(14.0, 6.0), pos + Vector2(-14.0, 6.0),
		])
		canvas.draw_colored_polygon(base_pts, Color(0.56, 0.62, 0.65, 0.85))
		canvas.draw_rect(Rect2(pos + Vector2(-11.0, -2.0), Vector2(22.0, 4.0)), Color(0.95, 0.93, 0.88, 0.95), true)
	else:
		# 雲海／鏡面懸空：柔和微光雲氣暈圈托浮，絕無生硬暗灰接地影！
		canvas.draw_circle(pos + Vector2(0.0, -2.0), 18.0 + pulse * 3.5, Color(1.0, 0.97, 0.88, 0.22 + pulse * 0.08))
		canvas.draw_arc(pos + Vector2(0.0, -2.0), 13.0 + pulse * 2.5, 0.0, TAU, 24, Color(gold.r, gold.g, gold.b, 0.42), 1.2, true)
		canvas.draw_circle(pos + Vector2(0.0, -2.0), 5.5, Color(1.0, 0.98, 0.90, 0.55))

	# 懸浮發光暖金手札折頁（未發現時散發金色星點與呼吸光環，吸引好奇玩家探索！）
	var pc := pos + Vector2(0.0, -18.0 + hover_y)
	if not found:
		canvas.draw_circle(pc, 22.0 + pulse * 5.0, Color(gold.r, gold.g, gold.b, 0.14 + pulse * 0.10))
		canvas.draw_arc(pc, 15.0 + pulse * 3.0, 0.0, TAU, 28, Color(gold.r, gold.g, gold.b, 0.62), 1.5, true)
		for k in range(3):
			var a := t * 1.4 + float(k) * (TAU / 3.0)
			var mp := pc + Vector2(cos(a) * 16.0, sin(a) * 10.0)
			canvas.draw_circle(mp, 1.8, Color(1.0, 0.95, 0.72, 0.85))
		# 折頁宣紙主體＋硃砂細字紋
		var page := PackedVector2Array([
			pc + Vector2(-9.0, -11.0), pc + Vector2(0.0, -8.5), pc + Vector2(9.0, -11.0),
			pc + Vector2(9.0, 8.5), pc + Vector2(0.0, 11.0), pc + Vector2(-9.0, 8.5),
		])
		canvas.draw_colored_polygon(page, Color(1.0, 0.97, 0.89, 0.98))
		var p_ol := page.duplicate()
		p_ol.append(page[0])
		canvas.draw_polyline(p_ol, gold, 1.4, true)
		canvas.draw_line(pc + Vector2(0.0, -8.5), pc + Vector2(0.0, 11.0), Color(gold.r, gold.g, gold.b, 0.55), 1.0, true)
		canvas.draw_line(pc + Vector2(-6.0, -4.0), pc + Vector2(-2.0, -3.0), Color(accent.r, accent.g, accent.b, 0.78), 1.2, true)
		canvas.draw_line(pc + Vector2(2.0, -3.0), pc + Vector2(6.0, -4.0), Color(ink.r, ink.g, ink.b, 0.55), 1.1, true)
		canvas.draw_line(pc + Vector2(2.0, 2.0), pc + Vector2(6.0, 1.0), Color(ink.r, ink.g, ink.b, 0.55), 1.1, true)
	else:
		# 已收錄：化作清雅青玉微菱徽記靜靜守望
		var jade := Color("#469088")
		canvas.draw_circle(pc, 13.0, Color(jade.r, jade.g, jade.b, 0.14))
		var dm := PackedVector2Array([
			pc + Vector2(0.0, -8.5), pc + Vector2(6.5, 0.0),
			pc + Vector2(0.0, 8.5), pc + Vector2(-6.5, 0.0),
		])
		canvas.draw_colored_polygon(dm, Color(jade.r, jade.g, jade.b, 0.76))
		canvas.draw_circle(pc, 2.4, Color(1.0, 0.98, 0.90, 0.95))


static func _rot_rect_pts(c: Vector2, local_pos: Vector2, sz: Vector2, rot: float) -> PackedVector2Array:
	return PackedVector2Array([
		c + local_pos.rotated(rot),
		c + Vector2(local_pos.x + sz.x, local_pos.y).rotated(rot),
		c + (local_pos + sz).rotated(rot),
		c + Vector2(local_pos.x, local_pos.y + sz.y).rotated(rot),
	])


static func _draw_rotated_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, rot: float, col: Color) -> void:
	ObliqueDrawKit.draw_rotated_ellipse(canvas, center, rx, ry, rot, col)


static func _draw_semicircle(canvas: CanvasItem, center: Vector2, rad: float, a0: float, a1: float, col: Color) -> void:
	ObliqueDrawKit.draw_semicircle(canvas, center, rad, a0, a1, col, 20)
