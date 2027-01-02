class_name TravelerRenderer
extends RefCounted
## 高對比東方旅人剪影：深墨靛藍斗篷＋暖金領緣＋隨風長曳硃砂飄帶，一眼自素白石面躍出並具自然呼吸與動態感


static func draw_traveler(
	canvas: CanvasItem,
	pos: Vector2,
	facing: Vector2,
	trail: Array[Vector2],
	walk_phase: float,
	carrying_icon: String,
	accent_col: Color,
	gold_col: Color,
	ink_col: Color,
	time_sec: float,
	is_reflection: bool = false,
	is_echo: bool = false,
	cast_pulse: float = 0.0
) -> void:
	var alpha := 0.88 if is_echo else (0.46 if is_reflection else 1.0)
	var f := facing.normalized() if facing.length_squared() > 0.01 else Vector2(0.0, 1.0)
	var is_carrying := carrying_icon != ""
	var bob := absf(sin(walk_phase * 5.2)) * (2.6 if not is_carrying else 1.9)
	var breath := sin(time_sec * 2.3) * 0.85
	var step_sway := sin(walk_phase * 5.2)
	var idle_tilt := sin(time_sec * 1.15) * 0.65

	# 判斷朝向姿態：背面（北／上）、正面（南／下）、左右側身（東／西）
	var view_mode := "side"
	if f.y < -0.42:
		view_mode = "back"
	elif f.y > 0.42:
		view_mode = "front"
	var dir_x := 1.0 if f.x >= 0.0 else -1.0

	# 1. 柔和腳下暖暈與立體斜向接地影（拉出立體站姿，絕不浮飄）
	if not is_reflection or is_echo:
		var aura_c := Color(0.98, 0.84, 0.45, 0.22) if is_echo else Color(0.99, 0.86, 0.58, 0.14)
		canvas.draw_circle(pos + Vector2(0.0, -2.0), 28.0, aura_c)
		_draw_ellipse(canvas, pos + Vector2(3.5, 4.2), 13.5, 6.2, Color(ink_col.r, ink_col.g, ink_col.b, 0.26 if is_echo else 0.24))

	# 2. 輕盈漸細墨韻足跡飄帶
	if trail.size() >= 2 and not is_reflection:
		for i in range(trail.size() - 1):
			var tf := float(i) / float(trail.size() - 1)
			var w := lerpf(1.2, 4.8, tf)
			var a := lerpf(0.02, 0.26, tf)
			var p0 := trail[i] - Vector2(0.0, 5.5)
			var p1 := trail[i + 1] - Vector2(0.0, 5.5)
			var tr_c := Color(0.94, 0.72, 0.34, a) if is_echo else Color(0.32, 0.48, 0.56, a)
			canvas.draw_line(p0, p1, tr_c, w, true)

	# 3. 優先以精繪三視圖精靈渲染行者（支援四向鏡射、步行微傾彈性呼吸、分身鎏金光暈與水鏡倒影），缺檔時自動回退程式剪影
	var carry_lean := 1.8 if is_carrying else 0.0
	var body_c := pos + Vector2(0.0, -12.4 - bob + breath * 0.45 + carry_lean)
	var sprite_key := "traveler_back" if view_mode == "back" else ("traveler_front" if view_mode == "front" else "traveler_side")
	var tr_tex := SpriteKit.get_tex(sprite_key)
	if tr_tex != null:
		# 精繪 PNG 尺寸 256x256（頭頂 y=12, 腳底 y=244），拉升至 68px 清晰呈現髮簪、切面與紅腰帶細節
		var base_sz := 68.0
		var walk_squash := absf(sin(walk_phase * 5.2))
		var cast_lift := sin(clampf(cast_pulse, 0.0, 1.0) * PI)
		var sx := base_sz * (1.0 - walk_squash * 0.045 + breath * 0.012 - cast_lift * 0.06)
		var sy := base_sz * (1.0 + walk_squash * 0.055 - breath * 0.012 + cast_lift * 0.08)
		var tilt := step_sway * 0.055 if view_mode != "side" else (step_sway * 0.045 * dir_x)
		# traveler_side.png 原始面向左側（-X），故面向右側（dir_x > 0）時水平翻轉
		var flip_x := (view_mode == "side" and dir_x > 0.0)
		var spr_center := pos + Vector2(0.0, -sy * 0.43 - bob * 1.15 - cast_lift * 5.5 + breath * 0.35 + carry_lean * 0.5)
		var spr_mod := Color(1.04 + cast_lift * 0.14, 1.03 + cast_lift * 0.10, 1.01, alpha)
		if is_echo:
			spr_mod = Color(1.24, 0.96, 0.52, alpha)
		elif is_reflection:
			spr_mod = Color(0.84, 0.94, 0.99, alpha)
		SpriteKit.draw_sprite_quad(canvas, tr_tex, spr_center, Vector2(sx, sy), tilt, flip_x, spr_mod)
		# 施法／執器瞬間衣袂流光弧與金墨環
		if cast_lift > 0.05 and not is_reflection:
			canvas.draw_arc(spr_center + Vector2(0.0, 6.0), lerpf(18.0, 32.0, cast_pulse), -PI * 0.85, -PI * 0.15, 16, Color(gold_col.r, gold_col.g, gold_col.b, 0.72 * cast_lift), 2.2, true)
	else:
		var robe_hi := Color(0.99, 0.90, 0.62, alpha) if is_echo else Color(0.24, 0.35, 0.44, alpha)
		var robe_mid := Color(0.90, 0.72, 0.38, alpha) if is_echo else Color(0.16, 0.24, 0.33, alpha)
		var robe_lo := Color(0.76, 0.54, 0.24, alpha) if is_echo else Color(0.11, 0.17, 0.24, alpha)
		var inner_col := Color(1.0, 0.96, 0.85, alpha) if is_echo else Color(0.95, 0.92, 0.85, alpha)
		var sash_col := Color(0.92, 0.35, 0.24, 0.98 * alpha) if not is_echo else Color(accent_col.r, accent_col.g, accent_col.b, 0.96 * alpha)
		var skin_col := Color(0.985, 0.940, 0.880, alpha)
		var hair_col := Color(0.10, 0.12, 0.16, 0.98 * alpha)
		var outline_c := Color(0.08, 0.11, 0.15, 0.62 * alpha if is_echo else 0.72 * alpha)
		var gold_a := Color(gold_col.r, gold_col.g, gold_col.b, 0.94 * alpha)

		match view_mode:
			"back":
				_draw_back_pose(canvas, pos, body_c, bob, step_sway, time_sec, robe_hi, robe_mid, robe_lo, inner_col, sash_col, hair_col, outline_c, gold_a)
			"front":
				_draw_front_pose(canvas, pos, body_c, bob, step_sway, idle_tilt, time_sec, robe_hi, robe_mid, robe_lo, inner_col, sash_col, skin_col, hair_col, outline_c, gold_a)
			_:
				_draw_side_pose(canvas, pos, body_c, dir_x, bob, step_sway, time_sec, robe_hi, robe_mid, robe_lo, inner_col, sash_col, skin_col, hair_col, outline_c, gold_a)

	# 4. 手持古器時身側懸浮之純符號微圖騰＋暖金共鳴絲線＋環繞靈塵微粒
	if is_carrying and not is_reflection:
		var side_s := -dir_x if view_mode == "side" else (1.0 if f.x >= -0.1 else -1.0)
		var orb_p := body_c + Vector2(21.0 * side_s, -11.0 + sin(time_sec * 3.5) * 2.4)
		canvas.draw_line(body_c + Vector2(6.0 * side_s, -2.0), orb_p, Color(gold_col.r, gold_col.g, gold_col.b, 0.42), 1.5, true)
		canvas.draw_arc(orb_p, 13.5 + sin(time_sec * 4.2) * 1.2, time_sec * 1.4, time_sec * 1.4 + PI * 1.35, 18, Color(gold_col.r, gold_col.g, gold_col.b, 0.48), 1.2, true)
		for k in range(3):
			var ang_m := time_sec * 2.1 + float(k) * (TAU / 3.0)
			var mp := orb_p + Vector2(cos(ang_m) * 15.0, sin(ang_m) * 9.0)
			canvas.draw_circle(mp, 1.7, Color(1.0, 0.96, 0.80, 0.65))
		ArtifactDrawKit.draw_carried_mini_icon(canvas, orb_p, carrying_icon, gold_col, accent_col, ink_col, time_sec)


## 流動長飄帶（多段貝茲波動，賦予行者微風拂動的生命力）
static func _draw_flowing_scarf(canvas: CanvasItem, root: Vector2, wind_dir: Vector2, length: float, t: float, sway: float, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	var perp := Vector2(-wind_dir.y, wind_dir.x)
	for i in range(6):
		var u := float(i) / 5.0
		var wave := sin(t * 4.4 - u * 3.8 + sway * 1.4) * (2.6 + u * 4.2)
		pts.append(root + wind_dir * (length * u) + perp * wave)
	canvas.draw_polyline(pts, col, width, true)
	# 飄帶尾端金線點綴
	if pts.size() >= 2:
		canvas.draw_circle(pts[pts.size() - 1], width * 0.52, Color(0.95, 0.78, 0.42, col.a * 0.85))


## 背面姿態（向北行走）：深墨靛藍流線披風＋暖金肩緣＋長曳雙條硃砂飄帶＋玄墨髮髻玉簪
static func _draw_back_pose(
	canvas: CanvasItem, pos: Vector2, body_c: Vector2, bob: float, sway: float, t: float,
	robe_hi: Color, robe_mid: Color, robe_lo: Color, inner_col: Color, sash_col: Color, hair_col: Color, outline_c: Color, gold_a: Color
) -> void:
	# 下襬微露素白內衫，拉出衣擺層次
	var hem := PackedVector2Array([
		pos + Vector2(-9.5 + sway * 0.7, 1.6 - bob * 0.2),
		pos + Vector2(9.5 + sway * 0.7, 1.6 - bob * 0.2),
		pos + Vector2(6.5, 5.8 - bob * 0.15),
		pos + Vector2(-6.5, 5.8 - bob * 0.15),
	])
	canvas.draw_colored_polygon(hem, inner_col)

	# 高對比鐘形深靛披風
	var cape := PackedVector2Array([
		body_c + Vector2(-9.2, -5.8),
		body_c + Vector2(9.2, -5.8),
		pos + Vector2(13.6 + sway * 1.1, 2.8 - bob * 0.3),
		pos + Vector2(0.0, 5.2 - bob * 0.2),
		pos + Vector2(-13.6 + sway * 1.1, 2.8 - bob * 0.3),
	])
	canvas.draw_polygon(cape, PackedColorArray([robe_hi, robe_mid, robe_lo, robe_mid, robe_hi]))
	canvas.draw_polyline(PackedVector2Array([cape[0], cape[1], cape[2], cape[3], cape[4], cape[0]]), outline_c, 1.35, true)
	# 金線肩領與披風中摺
	canvas.draw_line(body_c + Vector2(-8.0, -5.2), body_c + Vector2(8.0, -5.2), gold_a, 1.5, true)
	canvas.draw_line(body_c + Vector2(0.0, -4.4), pos + Vector2(sway * 0.8, 3.6), Color(1.0, 1.0, 1.0, 0.12), 1.1, true)

	# 標誌性硃砂腰結與隨風長曳飄帶
	var knot := body_c + Vector2(0.0, 3.0)
	canvas.draw_line(body_c + Vector2(-9.8, 3.0), body_c + Vector2(9.8, 3.0), sash_col, 2.8, true)
	_draw_flowing_scarf(canvas, knot + Vector2(-2.2, 0.5), Vector2(-0.32, 0.94).normalized(), 17.5, t, sway, sash_col, 2.3)
	_draw_flowing_scarf(canvas, knot + Vector2(2.2, 0.5), Vector2(0.38, 0.92).normalized(), 21.0, t + 0.6, sway, sash_col, 2.1)
	canvas.draw_circle(knot, 2.8, sash_col)
	canvas.draw_circle(knot, 1.2, gold_a)

	# 背面頭部：玄墨後髮＋頂髻與鎏金玉簪
	var head_c := body_c + Vector2(0.0, -12.6)
	canvas.draw_circle(head_c, 7.2, hair_col)
	canvas.draw_arc(head_c + Vector2(0.0, 0.5), 5.8, -PI * 0.78, -PI * 0.22, 12, Color(1.0, 1.0, 1.0, 0.20), 1.2, true)
	var bun := head_c + Vector2(0.0, -7.0)
	canvas.draw_circle(bun, 3.7, hair_col)
	canvas.draw_line(bun + Vector2(-8.2, 0.0), bun + Vector2(8.2, 0.0), sash_col, 2.0, true)
	canvas.draw_circle(bun + Vector2(8.6, 0.0), 2.1, gold_a)
	canvas.draw_circle(bun + Vector2(-8.6, 0.0), 1.5, gold_a)


## 正面姿態（向南站立／行走）：深靛外披＋素白交領中衣＋暖金滾邊＋微動眼神與長飄帶
static func _draw_front_pose(
	canvas: CanvasItem, pos: Vector2, body_c: Vector2, bob: float, sway: float, idle_tilt: float, t: float,
	robe_hi: Color, robe_mid: Color, robe_lo: Color, inner_col: Color, sash_col: Color, skin_col: Color, hair_col: Color, outline_c: Color, gold_a: Color
) -> void:
	# 身後輕輕側曳出的一截硃砂風帶（正面也看得到風動！）
	_draw_flowing_scarf(canvas, body_c + Vector2(7.0, 2.2), Vector2(0.68, 0.73).normalized(), 19.0, t, sway, sash_col, 2.2)

	# 深靛外披斗篷
	var robe := PackedVector2Array([
		body_c + Vector2(-9.2, -5.8),
		body_c + Vector2(9.2, -5.8),
		pos + Vector2(13.4 - sway * 0.9, 2.8 - bob * 0.3),
		pos + Vector2(0.0, 5.4 - bob * 0.2),
		pos + Vector2(-13.4 - sway * 0.9, 2.8 - bob * 0.3),
	])
	canvas.draw_polygon(robe, PackedColorArray([robe_hi, robe_mid, robe_lo, robe_mid, robe_hi]))
	canvas.draw_polyline(PackedVector2Array([robe[0], robe[1], robe[2], robe[3], robe[4], robe[0]]), outline_c, 1.35, true)

	# 胸前素白中衣交領倒三角，讓正面極富書卷雅士氣息
	var collar := PackedVector2Array([
		body_c + Vector2(-4.4, -5.4),
		body_c + Vector2(4.4, -5.4),
		body_c + Vector2(0.0, 3.2),
	])
	canvas.draw_colored_polygon(collar, inner_col)
	canvas.draw_line(body_c + Vector2(-4.4, -5.4), body_c + Vector2(0.4, 3.2), gold_a, 1.35, true)
	canvas.draw_line(body_c + Vector2(4.4, -5.4), body_c + Vector2(-0.4, 3.2), gold_a, 1.15, true)

	# 正面硃砂腰帶與下垂玉穗
	canvas.draw_line(body_c + Vector2(-9.8, 3.2), body_c + Vector2(9.8, 3.2), sash_col, 2.9, true)
	canvas.draw_line(body_c + Vector2(-9.2, 1.5), body_c + Vector2(9.2, 1.5), Color(gold_a.r, gold_a.g, gold_a.b, 0.72), 1.1, true)
	canvas.draw_line(body_c + Vector2(3.8, 3.8), body_c + Vector2(4.6, 12.2), sash_col, 1.9, true)
	canvas.draw_circle(body_c + Vector2(4.6, 12.6), 1.5, gold_a)

	# 正面頭部：溫潤臉龐＋墨髮劉海＋自然眨眼活人感
	var head_c := body_c + Vector2(idle_tilt * 0.4, -12.6)
	var bun := head_c + Vector2(0.0, -7.2)
	canvas.draw_line(bun + Vector2(-7.8, 0.2), bun + Vector2(7.8, 0.2), sash_col, 1.9, true)
	canvas.draw_circle(bun + Vector2(8.0, 0.2), 2.0, gold_a)
	canvas.draw_circle(bun, 3.5, hair_col)
	canvas.draw_circle(head_c, 7.1, skin_col)
	_draw_semicircle(canvas, head_c + Vector2(0.0, -0.9), 7.1, PI * 1.04, PI * 1.96, hair_col)
	canvas.draw_arc(head_c, 7.1, 0.0, TAU, 24, outline_c, 1.1, true)
	# 每 4.5 秒輕眨眼一次，賦予生動氣息
	var blink := fmod(t, 4.6) > 4.44
	if blink:
		canvas.draw_line(head_c + Vector2(-3.5, 1.3), head_c + Vector2(-1.4, 1.3), hair_col, 1.2, true)
		canvas.draw_line(head_c + Vector2(1.4, 1.3), head_c + Vector2(3.5, 1.3), hair_col, 1.2, true)
	else:
		canvas.draw_circle(head_c + Vector2(-2.5, 1.3), 1.18, hair_col)
		canvas.draw_circle(head_c + Vector2(2.5, 1.3), 1.18, hair_col)


## 左右側身姿態（向東／向西行走）：前傾深靛斗篷＋長曳硃砂風帶＋鮮明側臉
static func _draw_side_pose(
	canvas: CanvasItem, pos: Vector2, body_c: Vector2, dir_x: float, bob: float, sway: float, t: float,
	robe_hi: Color, robe_mid: Color, robe_lo: Color, inner_col: Color, sash_col: Color, skin_col: Color, hair_col: Color, outline_c: Color, gold_a: Color
) -> void:
	# 後曳長飄動硃砂圍巾（側面奔行極具《風之旅人》飄逸感！）
	_draw_flowing_scarf(canvas, body_c + Vector2(-dir_x * 5.2, -1.8), Vector2(-dir_x * 0.94, 0.34).normalized(), 24.0, t, sway, sash_col, 2.6)

	var stride := sway * 1.7
	# 素白內擺微露
	canvas.draw_line(pos + Vector2(-dir_x * 5.0, 4.5 - bob * 0.2), pos + Vector2(dir_x * 6.0, 4.5 - bob * 0.2), inner_col, 2.8, true)

	# 不對稱前傾流線深靛斗篷
	var cape := PackedVector2Array([
		body_c + Vector2(-dir_x * 5.6, -6.0),
		body_c + Vector2(dir_x * 6.8, -5.2),
		pos + Vector2(dir_x * (8.8 + stride), 3.4 - bob * 0.3),
		pos + Vector2(-dir_x * (13.6 - stride * 0.6), 3.8 - bob * 0.3),
	])
	var c_front := robe_hi if dir_x < 0.0 else robe_mid
	var c_back := robe_lo if dir_x < 0.0 else robe_hi
	canvas.draw_polygon(cape, PackedColorArray([c_back, c_front, c_front, c_back]))
	canvas.draw_polyline(PackedVector2Array([cape[0], cape[1], cape[2], cape[3], cape[0]]), outline_c, 1.35, true)
	# 金線肩緣＋側面硃砂腰帶
	canvas.draw_line(body_c + Vector2(-dir_x * 5.2, -5.6), body_c + Vector2(dir_x * 6.2, -4.8), gold_a, 1.4, true)
	canvas.draw_line(body_c + Vector2(-dir_x * 7.6, 3.2), body_c + Vector2(dir_x * 7.4, 2.6), sash_col, 2.8, true)
	_draw_ellipse(canvas, body_c + Vector2(dir_x * (2.2 + stride * 0.5), 1.2), 4.4, 6.2, robe_hi)

	# 側面頭部與後束髮髻
	var head_c := body_c + Vector2(dir_x * 1.8, -12.4)
	var bun := head_c + Vector2(-dir_x * 4.0, -6.4)
	canvas.draw_circle(bun, 3.5, hair_col)
	canvas.draw_line(bun + Vector2(-dir_x * 6.6, -1.4), bun + Vector2(dir_x * 4.4, 1.4), sash_col, 1.9, true)
	canvas.draw_circle(bun + Vector2(-dir_x * 6.8, -1.5), 2.0, gold_a)

	canvas.draw_circle(head_c, 6.9, skin_col)
	if dir_x > 0.0:
		_draw_semicircle(canvas, head_c, 6.9, PI * 0.58, PI * 1.72, hair_col)
		canvas.draw_circle(head_c + Vector2(3.4, 0.9), 1.18, hair_col)
	else:
		_draw_semicircle(canvas, head_c, 6.9, -PI * 0.72, PI * 0.42, hair_col)
		canvas.draw_circle(head_c + Vector2(-3.4, 0.9), 1.18, hair_col)
	canvas.draw_arc(head_c, 6.9, 0.0, TAU, 24, outline_c, 1.1, true)


static func _draw_ellipse(canvas: CanvasItem, center: Vector2, rx: float, ry: float, col: Color) -> void:
	ObliqueDrawKit.draw_ellipse(canvas, center, rx, ry, col)


static func _draw_semicircle(canvas: CanvasItem, center: Vector2, rad: float, a0: float, a1: float, col: Color) -> void:
	ObliqueDrawKit.draw_semicircle(canvas, center, rad, a0, a1, col, 16)
