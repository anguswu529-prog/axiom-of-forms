class_name CourtyardRenderExt
extends RefCounted
## 第伍至拾章專屬場景渲染擴充模組（日影錐、貝茲曲徑、潮汐礁筏、琉璃分影、星海雙環、終章合流）


static func draw_chapter_ext(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	pal: Dictionary,
	off_y: Vector2,
	mist_col: Color,
	is_active: bool,
	time_sec: float,
	vis_ju_rot: float,
	vis_tide_blend: float,
	vis_facing: Vector2,
	walk_phase: float,
	y_items: Array[Dictionary],
	vis_extra: Dictionary = {}
) -> void:
	match str(lv["mode"]):
		"leaf_blind":
			_draw_ch5(canvas, lv, st, pal, off_y, mist_col, is_active, time_sec, y_items, vis_extra)
		"winding_path":
			_draw_ch6(canvas, lv, st, pal, off_y, mist_col, time_sec, y_items, vis_extra)
		"tide_stones":
			_draw_ch7(canvas, lv, st, pal, off_y, is_active, time_sec, vis_tide_blend)
		"split_unite":
			_draw_ch8(canvas, lv, st, pal, off_y, mist_col, time_sec, vis_facing, walk_phase, y_items, vis_extra)
		"wormhole_fold":
			_draw_ch9(canvas, lv, st, pal, off_y, mist_col, is_active, time_sec, vis_extra)
		"grand_synthesis":
			_draw_ch10(canvas, lv, st, pal, off_y, mist_col, is_active, time_sec, vis_ju_rot, y_items)


## 第伍章：《一葉障目，不見泰山》（含日輪高空弧線平滑移轉、雙面曜光浮橋與即時落影預覽）
static func _draw_ch5(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, mist_col: Color, is_active: bool, time_sec: float, y_items: Array[Dictionary], vis_extra: Dictionary = {}) -> void:
	# 嚴格由北向南繪製錯落山崖石台（使用預排序快取）
	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], mist_col, 62.0, pal["ink"], pal["floor_shade"])

	# 日輪光點平滑弧線過渡（東昇 sun_t=0 <-> 西斜 sun_t=1，切換時沿天際弧線優雅飛移）
	var default_sun_t := 1.0 if str(st.get("sun_side", "east")) == "west" else 0.0
	var sun_t := float(vis_extra.get("sun_t", default_sun_t))
	var sun_local := Vector2(lerpf(930.0, 30.0, sun_t), 480.0 - sin(sun_t * PI) * 140.0)
	var sun_g := sun_local + off_y

	# 雙面代價「曜光浮橋」：未受葉影覆蓋之處呈現溫潤琥珀光橋（可踏）；遭葉影掃過之處即時熄滅化虛（斷橋！）
	for sb in lv.get("sun_bridges", []):
		var r_sb: Rect2 = sb
		var horiz_s := r_sb.size.x >= r_sb.size.y
		var total_s := r_sb.size.x if horiz_s else r_sb.size.y
		var cnt_s := maxi(1, ceili(total_s / 8.0))
		var cur_st := 0
		var cur_lit := false
		for i in range(cnt_s + 1):
			var is_lit := false
			if i < cnt_s:
				var fr := (float(i) + 0.5) / float(cnt_s)
				var mid_s := Vector2(r_sb.position.x + r_sb.size.x * fr, r_sb.position.y + r_sb.size.y * 0.5) if horiz_s else Vector2(r_sb.position.x + r_sb.size.x * 0.5, r_sb.position.y + r_sb.size.y * fr)
				is_lit = not SpatialRulesExt.is_point_in_leaf_shadow(st, mid_s, "", sun_local)
			if i == 0:
				cur_lit = is_lit
				continue
			if i == cnt_s or is_lit != cur_lit:
				var f0 := float(cur_st) / float(cnt_s)
				var f1 := float(i) / float(cnt_s)
				var seg_r: Rect2
				if horiz_s:
					seg_r = Rect2(r_sb.position.x + r_sb.size.x * f0, r_sb.position.y + off_y.y, r_sb.size.x * (f1 - f0), r_sb.size.y)
				else:
					seg_r = Rect2(r_sb.position.x, r_sb.position.y + r_sb.size.y * f0 + off_y.y, r_sb.size.x, r_sb.size.y * (f1 - f0))
				if cur_lit:
					var glow_s := 0.88 + 0.12 * sin(time_sec * 2.6 + seg_r.position.x * 0.03)
					canvas.draw_rect(Rect2(seg_r.position.x, seg_r.end.y, seg_r.size.x, 7.0), Color("#B88432", 0.72), true)
					canvas.draw_rect(seg_r, Color("#F6DF9C", 0.90 * glow_s), true)
					canvas.draw_rect(seg_r.grow(-3.0), Color("#FFF7D6", 0.45), false, 1.2)
					canvas.draw_rect(seg_r, Color("#C48A2C", 0.85), false, 1.6)
				else:
					canvas.draw_rect(seg_r, Color(pal["shadow_fill"].r, pal["shadow_fill"].g, pal["shadow_fill"].b, 0.16), true)
					ObliqueDrawKit.draw_dashed_rect(canvas, seg_r, Color(0.82, 0.36, 0.28, 0.56), 1.4, 6.0)
				cur_st = i
				cur_lit = is_lit

	var pulse := 0.88 + 0.12 * sin(time_sec * 2.4)
	canvas.draw_circle(sun_g, 62.0 * pulse, Color(1.0, 0.89, 0.62, 0.18))
	canvas.draw_circle(sun_g, 32.0 * pulse, Color(1.0, 0.91, 0.68, 0.34))
	for i in range(8):
		var a := float(i) * (TAU / 8.0) + time_sec * 0.35
		canvas.draw_line(sun_g + Vector2(cos(a), sin(a)) * 17.0, sun_g + Vector2(cos(a), sin(a)) * 25.0, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.72), 1.8, true)
	canvas.draw_circle(sun_g, 13.0, Color("#FFF4CC"))
	canvas.draw_arc(sun_g, 16.0, 0.0, TAU, 28, pal["gold"], 2.2, true)

	# 繪製隨移動日輪即時掃動之青黛長影錐＋微細暖陽導引光束（令玩家一眼領悟日輪與葉屏之因果）
	var sh_col: Color = pal["shadow_fill"]
	var cid_l: String = str(st.get("carrying_id", ""))
	for a in st.get("artifacts", []):
		if str(a["id"]) == cid_l:
			continue
		var lp: Vector2 = a["pos"]
		var v_l := lp - sun_local
		var d_l := v_l.length()
		if d_l < 1.0:
			continue
		var dir := v_l / d_l
		var norm := Vector2(-dir.y, dir.x)
		# 自日輪流向銀杏葉屏之淡金暖光線
		var ray_start := sun_g + dir * 24.0
		var ray_end := (lp + off_y) - dir * 24.0
		canvas.draw_line(ray_start, ray_end, Color(1.0, 0.92, 0.66, 0.24), 1.6, true)
		var r0 := float(a.get("radius", 28.0))
		var far_dist := d_l + 240.0
		var r1 := clampf(r0 * (far_dist / maxf(110.0, d_l)), 28.0, 72.0)
		var p_far := sun_local + dir * far_dist
		var gq := PackedVector2Array([
			(lp - norm * r0) + off_y,
			(lp + norm * r0) + off_y,
			(p_far + norm * r1) + off_y,
			(p_far - norm * r1) + off_y,
		])
		canvas.draw_colored_polygon(gq, Color(sh_col.r, sh_col.g, sh_col.b, 0.24))
		canvas.draw_line(gq[0], gq[3], Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.42), 1.3, true)
		canvas.draw_line(gq[1], gq[2], Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.42), 1.3, true)

	# 攜葉移動時即時繪製柔和落影預覽錐（便於玩家精準控角避開曜光浮橋！）
	if is_active and cid_l != "":
		var cart_l := SpatialRules.find_artifact(st, cid_l)
		if not cart_l.is_empty():
			var lp_prev := SpatialRules.get_drop_preview_pos(lv, st)
			var vp_l := lp_prev - sun_local
			var dp_l := vp_l.length()
			if dp_l >= 1.0:
				var dir_p := vp_l / dp_l
				var nrm_p := Vector2(-dir_p.y, dir_p.x)
				var r0_p := float(cart_l.get("radius", 28.0))
				var far_p := dp_l + 240.0
				var r1_p := clampf(r0_p * (far_p / maxf(110.0, dp_l)), 28.0, 72.0)
				var p_f := sun_local + dir_p * far_p
				var ok_l := SpatialRules.is_drop_preview_valid(lv, st)
				var p_col := sh_col if ok_l else Color("#C94A38")
				var pq := PackedVector2Array([
					(lp_prev - nrm_p * r0_p) + off_y,
					(lp_prev + nrm_p * r0_p) + off_y,
					(p_f + nrm_p * r1_p) + off_y,
					(p_f - nrm_p * r1_p) + off_y,
				])
				canvas.draw_colored_polygon(pq, Color(p_col.r, p_col.g, p_col.b, 0.15))
				ObliqueDrawKit.draw_dashed_line(canvas, pq[0], pq[3], Color(p_col.r, p_col.g, p_col.b, 0.62), 1.5, 6.0)
				ObliqueDrawKit.draw_dashed_line(canvas, pq[1], pq[2], Color(p_col.r, p_col.g, p_col.b, 0.62), 1.5, 6.0)

	# 泰山巨障（雙向支援橫向與縱向山壁！）：僅於真正落於銀杏葉影內時消隱為虛影，影外維持 32px 黑岩山壁
	for mw in lv.get("mountain_walls", []):
		var r: Rect2 = mw
		var horiz := r.size.x >= r.size.y
		var total_len := r.size.x if horiz else r.size.y
		var count := maxi(1, ceili(total_len / 8.0))
		var cur_start := 0
		var cur_solid := false
		for i in range(count + 1):
			var is_solid := false
			if i < count:
				var frac := (float(i) + 0.5) / float(count)
				var mid := Vector2(r.position.x + r.size.x * frac, r.position.y + r.size.y * 0.5) if horiz else Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * frac)
				is_solid = not SpatialRulesExt.is_point_in_leaf_shadow(st, mid, "", sun_local)
			if i == 0:
				cur_solid = is_solid
				continue
			if i == count or is_solid != cur_solid:
				var f0 := float(cur_start) / float(count)
				var f1 := float(i) / float(count)
				var run_r: Rect2
				if horiz:
					run_r = Rect2(r.position.x + r.size.x * f0, r.position.y + off_y.y, r.size.x * (f1 - f0), r.size.y)
				else:
					run_r = Rect2(r.position.x, r.position.y + r.size.y * f0 + off_y.y, r.size.x, r.size.y * (f1 - f0))
				if cur_solid:
					y_items.append({"y": run_r.end.y, "kind": "box", "rect": run_r, "h": 32.0, "top": pal["wall_top"], "front": pal["wall_front"], "ink": pal["ink"], "win": false, "tiles": true})
				else:
					ObliqueDrawKit.draw_dissolved_wall_segment(canvas, run_r, pal["wall_front"], time_sec)
				cur_start = i
				cur_solid = is_solid


## 第陸章：《曲徑通幽處》（支援貝茲曲徑控制點彈性翻折補間）
static func _draw_ch6(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, mist_col: Color, time_sec: float, y_items: Array[Dictionary], vis_extra: Dictionary = {}) -> void:
	# 霧海柔光紋
	var b: Rect2 = lv["bounds"]
	for i in range(5):
		var wy := 180.0 + float(i) * 44.0 + sin(time_sec * 0.6 + float(i)) * 4.0
		canvas.draw_line(Vector2(b.position.x + 20.0, wy) + off_y, Vector2(b.end.x - 20.0, wy) + off_y, Color(1.0, 0.99, 0.95, 0.16), 1.4, true)

	# 禪院石台先繪製底部融霧石崖立面（使用預排序快取）
	var sorted_fl := ObliqueDrawKit.get_sorted_floors(lv)
	for r in sorted_fl:
		ObliqueDrawKit.draw_terrace_cliff(canvas, Rect2(r.position + off_y, r.size), pal["floor_side"], pal["floor_deep"], mist_col, 58.0, pal["ink"])

	# 依平滑插值 curve_sign 採三層聯集子通道繪製二次貝茲弧形竹石曲徑（底影 -> 外框＋圓端 -> 青玉石面＋圓匯樞），徹底消除多橋交會黑線切縫與平頭斷邊！
	var vis_st := st.duplicate(false)
	vis_st["curve_sign"] = float(vis_extra.get("curve_sign", float(st.get("curve_sign", 1.0))))
	var curves := SpatialRulesExt.get_active_pylon_curves(lv, vis_st)
	var pfill: Color = pal["path_fill"]
	var prim: Color = pal["path_rim"]
	var built_curves: Array[Dictionary] = []
	var zen_rocks: Array = lv.get("zen_rocks", [])
	for c in curves:
		var p0: Vector2 = (c["p0"] as Vector2) + off_y
		var p1: Vector2 = (c["p1"] as Vector2) + off_y
		var p2: Vector2 = (c["p2"] as Vector2) + off_y
		var pts := PackedVector2Array()
		var sh_pts := PackedVector2Array()
		var segs := 20
		var blocked_rock_hits: Array[Vector2] = []
		for k in range(segs + 1):
			var pt := SpatialRulesExt.eval_quad_bezier(p0, p1, p2, float(k) / float(segs))
			pts.append(pt)
			sh_pts.append(pt + Vector2(0.0, 11.0))
			if k >= 2 and k <= segs - 2:
				var pt_l := pt - off_y
				for rk in zen_rocks:
					var rk_p: Vector2 = rk["pos"]
					var rk_r: float = float(rk["radius"])
					if pt_l.distance_to(rk_p) < rk_r + 7.0:
						blocked_rock_hits.append(rk_p + off_y)
						break
		built_curves.append({"p0": p0, "p2": p2, "pts": pts, "sh_pts": sh_pts, "blocked": not blocked_rock_hits.is_empty(), "hits": blocked_rock_hits})

	var sh_col := Color(prim.darkened(0.25).r, prim.darkened(0.25).g, prim.darkened(0.25).b, 0.26)
	var blk_fill := pfill.lerp(mist_col, 0.46)
	var blk_rim := prim.lerp(mist_col, 0.42)
	# Sub-pass 1：全部曲徑底影與圓形端頭底影
	for bc in built_curves:
		canvas.draw_polyline(bc["sh_pts"] as PackedVector2Array, sh_col, 60.0, true)
		canvas.draw_circle((bc["p0"] as Vector2) + Vector2(0.0, 11.0), 30.0, sh_col)
		canvas.draw_circle((bc["p2"] as Vector2) + Vector2(0.0, 11.0), 30.0, sh_col)
	# Sub-pass 2：全部曲徑青玉外框與圓形端頭匯框（遇太湖石阻斷時自動轉為黯淡霧灰石框）
	for bc in built_curves:
		var rc := blk_rim if bool(bc["blocked"]) else prim
		canvas.draw_polyline(bc["pts"] as PackedVector2Array, rc, 64.0, true)
		canvas.draw_circle(bc["p0"] as Vector2, 32.0, rc)
		canvas.draw_circle(bc["p2"] as Vector2, 32.0, rc)
	# Sub-pass 3：全部曲徑平坦內石道、圓形匯樞、淡金中軸與阻石碎光警示
	for bc in built_curves:
		var pts: PackedVector2Array = bc["pts"]
		var fc := blk_fill if bool(bc["blocked"]) else pfill
		canvas.draw_polyline(pts, fc, 58.0, true)
		canvas.draw_circle(bc["p0"] as Vector2, 29.0, fc)
		canvas.draw_circle(bc["p2"] as Vector2, 29.0, fc)
	for bc in built_curves:
		var pts: PackedVector2Array = bc["pts"]
		if bool(bc["blocked"]):
			# 受太湖石阻斷之曲徑呈現斷裂琥珀警示中線與石緣雙層阻斷光環，一眼判讀須按 Q 反轉彎弧！
			for k in range(1, pts.size() - 1, 2):
				canvas.draw_line(pts[k - 1], pts[k], Color(0.82, 0.34, 0.22, 0.68), 2.3, true)
			var hits: Array = bc["hits"]
			if not hits.is_empty():
				var hp: Vector2 = hits[0]
				var pulse_r := sin(time_sec * 3.0) * 2.0
				canvas.draw_circle(hp, 41.0 + pulse_r, Color(0.86, 0.34, 0.22, 0.14))
				canvas.draw_arc(hp, 41.0 + pulse_r, 0.0, TAU, 36, Color(0.86, 0.34, 0.22, 0.80), 2.6, true)
				canvas.draw_arc(hp, 35.5 + pulse_r * 0.5, 0.0, TAU, 32, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.72), 1.6, true)
		else:
			canvas.draw_polyline(pts, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.46), 2.0, true)
			for k in range(2, pts.size() - 2):
				var prev := pts[k - 1]
				var cur := pts[k]
				var tan_v := (cur - prev).normalized()
				var nrm := Vector2(-tan_v.y, tan_v.x)
				canvas.draw_line(cur - nrm * 22.0, cur + nrm * 22.0, Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.10), 1.0, true)

	# 最後繪製四座禪院平坦石面頂部（令曲徑北端齊平銜接北禪院石面、零壓石崖！）
	for r in sorted_fl:
		ObliqueDrawKit.draw_terrace_top(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["ink"], pal["floor_shade"])

	# 浮島與北禪院定點青銅玉樞（不可搬動之接橋錨點）
	for fp in lv.get("fixed_pylons", []):
		var fpg := (fp as Vector2) + off_y
		canvas.draw_circle(fpg, 22.0, Color(prim.r, prim.g, prim.b, 0.18))
		canvas.draw_arc(fpg, 18.0, 0.0, TAU, 28, pal["gold"], 2.0, true)
		canvas.draw_circle(fpg, 11.0, Color("#56968A"))
		canvas.draw_circle(fpg, 5.0, Color("#E7F8F5"))

	# 居中阻道之太湖奇石（精雕多層疊翠青岩，排入 Y 軸排序佇列）
	for rock in lv.get("zen_rocks", []):
		var rp := (rock["pos"] as Vector2) + off_y
		var rr := float(rock["radius"])
		y_items.append({"y": rp.y + rr * 0.65, "kind": "zen_rock", "pos": rp, "radius": rr, "pal": pal})
	# 若開啟「幾何輔助導線」且正攜帶翠玉樁，顯示 268px 最大聯橋半徑虛線圓環
	if GameState.show_field_guides and str(st.get("carrying_id", "")) != "":
		var span_r := float(lv.get("max_span", 268.0))
		ObliqueDrawKit.draw_dashed_circle(canvas, (st["player_pos"] as Vector2) + off_y, span_r, Color(prim.r, prim.g, prim.b, 0.28), 1.2, 44)


## 第柒章：《水落石出》（所有出水石岸、暗礁、浮筏與石墩統一由北向南依 end.y 排序，杜絕石崖壓蓋浮筏／暗礁！）
static func _draw_ch7(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, is_active: bool, time_sec: float, tide_blend: float) -> void:
	# tide_blend: 0.0 = 漲潮（浮筏升起、暗礁沒水），1.0 = 退潮（水落石出、暗礁浮現、浮筏擱淺下沉）
	var raft_elev := 1.0 - tide_blend
	var raised_surfaces: Array[Dictionary] = []

	# 碧川游魚（三尾紅金錦鯉於淺水下緩游並拖出細微水紋，賦予湖境生氣）
	_draw_water_koi(canvas, off_y, time_sec, tide_blend)

	# 先繪製沒於水下之「深水折射剪影與上升水泡」（徹底取消白虛線框，杜絕與可通融牆的視覺語彙混淆！）
	for rf in lv.get("low_tide_floors", []):
		var r := Rect2((rf as Rect2).position + off_y, (rf as Rect2).size)
		if tide_blend > 0.45:
			raised_surfaces.append({"y": r.end.y, "kind": "reef", "rect": r})
		else:
			_draw_submerged_silhouette(canvas, r, Color("#244858"), time_sec, false)

	for raft in lv.get("high_tide_rafts", []):
		var r := Rect2((raft as Rect2).position + off_y, (raft as Rect2).size)
		if raft_elev > 0.45:
			raised_surfaces.append({"y": r.end.y, "kind": "raft", "rect": r})
		else:
			_draw_submerged_silhouette(canvas, r, Color("#564836"), time_sec, true)

	for fl in lv.get("floors", []):
		var r := Rect2((fl as Rect2).position + off_y, (fl as Rect2).size)
		raised_surfaces.append({"y": r.end.y, "kind": "shore", "rect": r})

	var cid: String = str(st.get("carrying_id", ""))
	for a in st.get("artifacts", []):
		if str(a["id"]) == cid:
			continue
		var hs := float(a.get("half_size", 46.0))
		var r_p := Rect2((a["pos"] as Vector2) - Vector2(hs, hs) + off_y, Vector2(hs * 2.0, hs * 2.0))
		raised_surfaces.append({"y": r_p.end.y + 0.5, "kind": "pier", "rect": r_p})

	raised_surfaces.sort_custom(func(a: Dictionary, bb: Dictionary) -> bool: return float(a["y"]) < float(bb["y"]))
	for surf in raised_surfaces:
		var r: Rect2 = surf["rect"]
		match str(surf["kind"]):
			"reef":
				ObliqueDrawKit.draw_terrace(canvas, r, pal["reef_top"], pal["reef_side"], pal["floor_deep"], pal["water_deep"], 18.0 * tide_blend, pal["ink"])
			"raft":
				var bob := sin(time_sec * 2.2 + r.position.x * 0.04) * 2.0
				var rr := Rect2(r.position + Vector2(0.0, bob), r.size)
				ObliqueDrawKit.draw_terrace(canvas, rr, pal["raft_top"], pal["raft_side"], pal["floor_deep"], pal["water_deep"], 14.0, pal["ink"])
				var rx := rr.position.x + 14.0
				while rx < rr.end.x - 6.0:
					canvas.draw_line(Vector2(rx, rr.position.y + 5.0), Vector2(rx, rr.end.y - 5.0), Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.16), 1.2, true)
					rx += 14.0
				canvas.draw_line(Vector2(rr.position.x + 6.0, rr.position.y + 18.0), Vector2(rr.end.x - 6.0, rr.position.y + 18.0), pal["gold"], 1.8, true)
				canvas.draw_line(Vector2(rr.position.x + 6.0, rr.end.y - 18.0), Vector2(rr.end.x - 6.0, rr.end.y - 18.0), pal["gold"], 1.8, true)
			"shore":
				ObliqueDrawKit.draw_terrace(canvas, r, pal["floor_top"], pal["floor_side"], pal["floor_deep"], pal["water_deep"], 24.0, pal["ink"], pal["floor_shade"])
			"pier":
				ObliqueDrawKit.draw_terrace(canvas, r, pal["pier_top"], pal["pier_side"], pal["floor_deep"], pal["water_deep"], 24.0, pal["ink"])

	if is_active and cid != "":
		var cart := SpatialRules.find_artifact(st, cid)
		var hs := float(cart.get("half_size", 46.0))
		var dp := SpatialRules.get_drop_preview_pos(lv, st) + off_y
		var pr := Rect2(dp - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		var valid_d := SpatialRules.is_drop_preview_valid(lv, st)
		var rim_d: Color = pal["gold"] if valid_d else Color("#C94A38")
		var fill_d: Color = pal["pier_top"] if valid_d else Color("#C94A38")
		canvas.draw_rect(pr, Color(fill_d.r, fill_d.g, fill_d.b, 0.28), true)
		ObliqueDrawKit.draw_dashed_rect(canvas, pr, rim_d, 1.8, 7.0)
		if not valid_d:
			var pad_d := 12.0
			canvas.draw_line(pr.position + Vector2(pad_d, pad_d), pr.end - Vector2(pad_d, pad_d), Color(rim_d.r, rim_d.g, rim_d.b, 0.86), 2.2, true)
			canvas.draw_line(Vector2(pr.end.x - pad_d, pr.position.y + pad_d), Vector2(pr.position.x + pad_d, pr.end.y - pad_d), Color(rim_d.r, rim_d.g, rim_d.b, 0.86), 2.2, true)


## 第捌章：《一分為二，合二為一》（雙子雲壑浮島＋中空懸光琉璃幕＋金色分影同步與越幕殘影）
static func _draw_ch8(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, mist_col: Color, time_sec: float, vis_facing: Vector2, walk_phase: float, y_items: Array[Dictionary], vis_extra: Dictionary = {}) -> void:
	# 雲壑深處柔霧絲光（穿過東西雙島中央 72px 懸崖峽谷）
	for i in range(5):
		var wy := 196.0 + float(i) * 44.0 + sin(time_sec * 0.7 + float(i)) * 4.0
		canvas.draw_line(Vector2(430.0, wy) + off_y, Vector2(530.0, wy) + off_y, Color(1.0, 0.96, 0.92, 0.28), 1.6, true)

	# 嚴格由北向南繪製所有懸空浮台（預排序快取）
	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], mist_col, 62.0, pal["ink"], pal["floor_shade"])
	# 西島與西南長廊齊平無縫銜接（僅官方第捌章適用）
	if int(lv.get("id", 8)) == 8:
		canvas.draw_rect(Rect2(Vector2(120.0, 406.0) + off_y, Vector2(322.0, 24.0)), pal["floor_top"], true)
		canvas.draw_rect(Rect2(Vector2(428.0, 448.0) + off_y, Vector2(22.0, 58.0)), pal["floor_top"], true)

	# 峽谷中軸懸空「琉璃光幕」對稱軸線（發光金絲懸於雲海之上，視覺直覺「以此軸鏡射分身」）
	var axis_p0 := Vector2(480.0, 168.0) + off_y
	var axis_p1 := Vector2(480.0, 434.0) + off_y
	var glow8 := 0.56 + 0.24 * sin(time_sec * 2.4)
	canvas.draw_line(axis_p0, axis_p1, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, glow8 * 0.34), 10.0, true)
	canvas.draw_line(axis_p0, axis_p1, Color(1.0, 0.96, 0.86, glow8), 2.0, true)
	for f8 in [axis_p0, axis_p1]:
		canvas.draw_circle(f8, 5.2, Color(1.0, 0.97, 0.90, 0.92))
		canvas.draw_arc(f8, 5.2, 0.0, TAU, 20, pal["gold"], 1.8, true)

	# 東西雙共鳴石台（純幾何同心圓花瓣，壓下即亮起硃砂金輝並拉出金線連往北門玉鎖！）
	var pr := float(lv.get("plate_radius", 34.0))
	var cid: String = str(st.get("carrying_id", ""))
	var ppos: Vector2 = st["player_pos"]
	var split_on := bool(st.get("split_active", false))
	var epos := SpatialRulesExt.compute_echo_pos(ppos)
	var gate_r: Rect2 = lv["gate_rect"]
	var gate_center := gate_r.get_center() + off_y

	for pl in lv.get("plates", []):
		var pl_l: Vector2 = pl
		var pl_g := pl_l + off_y
		var lit := ppos.distance_to(pl_l) <= pr or (split_on and epos.distance_to(pl_l) <= pr)
		if not lit:
			for a in st.get("artifacts", []):
				if str(a["id"]) != cid and (a["pos"] as Vector2).distance_to(pl_l) <= pr:
					lit = true
					break
		canvas.draw_circle(pl_g, pr, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.24 if lit else 0.08))
		canvas.draw_arc(pl_g, pr, 0.0, TAU, 36, pal["accent"] if lit else Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.36), 2.4 if lit else 1.5, true)
		canvas.draw_arc(pl_g, pr * 0.62, 0.0, TAU, 28, pal["gold"] if lit else Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.22), 1.4, true)
		if lit:
			ObliqueDrawKit.draw_dashed_line(canvas, pl_g, gate_center, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.65), 1.6, 6.0)

	# 中央琉璃金幕與東西玉屏（僅位於中軸 ±20px 之縱牆繪為琉璃對稱幕，其餘縱橫玉屏皆繪為獨立石屏！）
	var axis_x_s := float(lv.get("axis_x", 480.0))
	for dw in lv.get("divider_walls", []):
		var dr: Rect2 = dw
		var is_central := dr.size.y > dr.size.x and absf(dr.get_center().x - axis_x_s) <= 20.0
		var rg := Rect2(dr.position + off_y, dr.size)
		if is_central:
			var cx_m := dr.get_center().x
			canvas.draw_rect(Rect2(rg.position, Vector2(rg.size.x, 16.0)), pal["wall_front"], true)
			var trimmed := Rect2(rg.position + Vector2(0.0, 14.0), Vector2(rg.size.x, maxf(12.0, rg.size.y - 14.0)))
			y_items.append({"y": trimmed.end.y, "kind": "box", "rect": trimmed, "h": 16.0, "top": pal["wall_top"], "front": pal["wall_front"], "ink": pal["ink"], "win": false, "tiles": false})
			y_items.append({
				"y": trimmed.end.y + 0.3,
				"kind": "sym_crest",
				"p0": Vector2(cx_m, trimmed.position.y - 12.0),
				"p1": Vector2(cx_m, trimmed.end.y - 18.0),
				"gold": pal["gold"],
			})
		else:
			y_items.append({"y": rg.end.y, "kind": "box", "rect": rg, "h": 22.0, "top": pal["wall_top"], "front": pal["wall_front"], "ink": pal["ink"], "win": false, "tiles": false})

	# 雙身連動內門與彼岸感應樞（金碧光線清楚標示開關與內門因果，令四幕協奏無字可讀！）
	for ig in lv.get("inner_gates", []):
		var ig_d: Dictionary = ig
		var ir: Rect2 = ig_d["rect"]
		var trig_l: Vector2 = ig_d["trigger_pos"]
		var trig_g := trig_l + off_y
		var trig_r := float(ig_d.get("trigger_radius", 34.0))
		var ig_open := SpatialRulesExt.is_inner_gate_open(lv, st, ig_d)
		var ir_g := Rect2(ir.position + off_y, ir.size)
		var sw_c := Color("#469B8C") if ig_open else Color("#C88E46")
		canvas.draw_circle(trig_g, trig_r * 0.82, Color(sw_c.r, sw_c.g, sw_c.b, 0.24 if ig_open else 0.12))
		var diam_s := PackedVector2Array([
			trig_g + Vector2(0.0, -18.0), trig_g + Vector2(18.0, 0.0),
			trig_g + Vector2(0.0, 18.0), trig_g + Vector2(-18.0, 0.0), trig_g + Vector2(0.0, -18.0),
		])
		canvas.draw_polyline(diam_s, sw_c, 2.2 if ig_open else 1.7, true)
		canvas.draw_circle(trig_g, 5.5, sw_c if ig_open else Color(sw_c.r, sw_c.g, sw_c.b, 0.55))
		ObliqueDrawKit.draw_dashed_line(canvas, trig_g, ir_g.get_center(), Color(sw_c.r, sw_c.g, sw_c.b, 0.62 if ig_open else 0.32), 1.5, 6.0)
		if ig_open:
			ObliqueDrawKit.draw_dissolved_wall_segment(canvas, ir_g, Color("#469B8C"), time_sec)
		else:
			y_items.append({"y": ir_g.end.y, "kind": "box", "rect": ir_g, "h": 24.0, "top": Color("#7BB8A8"), "front": Color("#3F7C72"), "ink": pal["ink"], "win": false, "tiles": false})

	# 北側雙鎖玉門
	var gate_open := bool(st.get("gate_open", false)) or bool(st.get("cleared", false)) or SpatialRulesExt.are_plates_satisfied(lv, st)
	var gate_g := Rect2(gate_r.position + off_y, gate_r.size)
	if gate_open:
		ObliqueDrawKit.draw_dissolved_wall_segment(canvas, gate_g, pal["gold"], time_sec)
	else:
		y_items.append({"y": gate_g.end.y, "kind": "box", "rect": gate_g, "h": 26.0, "top": pal["accent"].lightened(0.28), "front": pal["accent"].darkened(0.10), "ink": pal["ink"], "win": false, "tiles": true})

	# 分影啟動時將「金色同步分影行者」推入 PASS 2 Y 軸深度佇列（與玉屏、樹木、石燈、真身精準前後遮擋！）
	var sp_alpha := float(vis_extra.get("split_alpha", 1.0 if split_on else 0.0))
	if sp_alpha > 0.03:
		var ep_g := epos + off_y
		var gp_g := ppos + off_y
		ObliqueDrawKit.draw_dashed_line(canvas, gp_g, ep_g, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.44 * sp_alpha), 1.4, 7.0)
		var ef := Vector2(-vis_facing.x, vis_facing.y)
		canvas.draw_circle(ep_g, 26.0 * (0.7 + 0.3 * sp_alpha), Color(pal["echo_col"].r, pal["echo_col"].g, pal["echo_col"].b, 0.24 * sp_alpha))
		canvas.draw_arc(ep_g, 18.0 + (1.0 - sp_alpha) * 28.0, 0.0, TAU, 32, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.55 * sp_alpha), 1.6, true)
		y_items.append({
			"y": ep_g.y,
			"kind": "echo_traveler",
			"pos": ep_g,
			"facing": ef,
			"walk_phase": walk_phase,
			"pal": pal,
		})


## 第玖章：《咫尺天涯》（含雙環摺疊星塵軌跡與共鳴光圈）
static func _draw_ch9(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, mist_col: Color, is_active: bool, time_sec: float, vis_extra: Dictionary = {}) -> void:
	# 深邃暮藍星海微星
	var b: Rect2 = lv["bounds"]
	for i in range(18):
		var sx := b.position.x + fmod(float(i) * 113.7, b.size.x)
		var sy := b.position.y + fmod(float(i) * 79.3, b.size.y)
		var sa := 0.25 + 0.35 * (0.5 + 0.5 * sin(time_sec * 1.9 + float(i)))
		canvas.draw_circle(Vector2(sx, sy) + off_y, 1.8, Color(1.0, 0.97, 0.88, sa))

	# 絕隔星海浮台（預排序快取）
	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], mist_col, 64.0, pal["ink"], pal["floor_shade"])

	# 雙面代價「阻星石屏」與「星樞光閘」：高對比深銅玄屏＋星紋禁射符，截斷投環路線一目了然！
	for blk in lv.get("portal_blockers", []):
		var br: Rect2 = blk
		var br_g := Rect2(br.position + off_y, br.size)
		canvas.draw_rect(Rect2(br_g.position.x, br_g.end.y, br_g.size.x, 8.0), Color("#1A2036", 0.52), true)
		canvas.draw_rect(br_g, Color("#343E63", 0.92), true)
		canvas.draw_rect(br_g.grow(-3.0), Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.45), false, 1.2)
		canvas.draw_rect(br_g, Color("#D6A758", 0.88), false, 1.8)
		var pulse_b := 0.55 + 0.35 * sin(time_sec * 3.0 + br_g.position.x * 0.02)
		if br_g.size.x >= br_g.size.y:
			canvas.draw_line(Vector2(br_g.position.x + 8.0, br_g.get_center().y), Vector2(br_g.end.x - 8.0, br_g.get_center().y), Color(0.95, 0.50, 0.42, pulse_b), 2.0, true)
		else:
			canvas.draw_line(Vector2(br_g.get_center().x, br_g.position.y + 8.0), Vector2(br_g.get_center().x, br_g.end.y - 8.0), Color(0.95, 0.50, 0.42, pulse_b), 2.0, true)

	var sw_active := bool(st.get("star_switch_activated", false))
	if lv.has("star_switch"):
		var sw_l: Vector2 = lv["star_switch"]
		if sw_l != Vector2.INF:
			var sw_g := sw_l + off_y
			var sw_col := Color("#5FD2C4") if sw_active else Color("#E5B45C")
			var sw_pulse := 1.0 + 0.08 * sin(time_sec * 3.2)
			canvas.draw_circle(sw_g, 26.0 * sw_pulse, Color(sw_col.r, sw_col.g, sw_col.b, 0.24 if sw_active else 0.16))
			canvas.draw_arc(sw_g, 24.0, 0.0, TAU, 32, sw_col, 2.4, true)
			for k in range(4):
				var ang_s := float(k) * (PI * 0.5) + time_sec * (0.9 if sw_active else 0.35)
				canvas.draw_line(sw_g + Vector2(cos(ang_s), sin(ang_s)) * 7.0, sw_g + Vector2(cos(ang_s), sin(ang_s)) * 18.0, sw_col, 1.8, true)
			canvas.draw_circle(sw_g, 6.0, Color("#FFF7DC") if sw_active else sw_col)
			if lv.has("star_gate_blocker"):
				var sgb: Rect2 = lv["star_gate_blocker"]
				if sgb.size.x > 1.0 and sgb.size.y > 1.0:
					var sgb_g := Rect2(sgb.position + off_y, sgb.size)
					ObliqueDrawKit.draw_dashed_line(canvas, sw_g, sgb_g.get_center(), Color(sw_col.r, sw_col.g, sw_col.b, 0.46 if not sw_active else 0.22), 1.5, 7.0)
					if sw_active:
						ObliqueDrawKit.draw_dissolved_wall_segment(canvas, sgb_g, Color("#5FD2C4"), time_sec)
					else:
						canvas.draw_rect(sgb_g, Color("#7A3240", 0.84), true)
						canvas.draw_rect(sgb_g, Color("#F0B45A", 0.92), false, 2.0)
						var shimmer_g := 0.60 + 0.35 * sin(time_sec * 4.2)
						canvas.draw_line(Vector2(sgb_g.position.x + 10.0, sgb_g.get_center().y), Vector2(sgb_g.end.x - 10.0, sgb_g.get_center().y), Color(1.0, 0.82, 0.56, shimmer_g), 2.4, true)

	# 已定立之暖陽玉環與清月玉環＋空間摺疊連線星軌
	var has_sun := bool(st.get("has_sun", false))
	var has_moon := bool(st.get("has_moon", false))
	var pr := float(lv.get("portal_radius", 32.0))
	var p_sun: Vector2 = (st["portal_sun"] as Vector2) + off_y
	var p_moon: Vector2 = (st["portal_moon"] as Vector2) + off_y
	if has_sun and has_moon:
		ObliqueDrawKit.draw_dashed_line(canvas, p_sun, p_moon, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.52), 1.8, 8.0)
	if has_sun:
		_draw_portal_ring(canvas, p_sun, pr, pal["sun_ring"], pal["gold"], time_sec, true)
	if has_moon:
		_draw_portal_ring(canvas, p_moon, pr, pal["moon_ring"], pal["gold"], time_sec, false)

	# 即時凌空投環弧線與落點準星預覽（優先複用單幀互動快取，避免每幀重複探測）
	if is_active:
		var p_local: Vector2 = st["player_pos"]
		var on_linked := has_sun and has_moon and (p_local.distance_to(st["portal_sun"] as Vector2) <= pr or p_local.distance_to(st["portal_moon"] as Vector2) <= pr)
		var recast_chk: Dictionary = vis_extra.get("recast_intent", {})
		if recast_chk.is_empty():
			recast_chk = SpatialRulesExt.check_wormhole_recast_intent(lv, st)
		if GameState.show_field_guides:
			var cast_r := float(lv.get("cast_dist", 215.0))
			ObliqueDrawKit.draw_dashed_circle(canvas, p_local + off_y, cast_r, Color(pal["moon_ring"].r, pal["moon_ring"].g, pal["moon_ring"].b, 0.22), 1.1, 44)
		if not on_linked or bool(recast_chk.get("recast", false)):
			var cast: Dictionary = vis_extra.get("portal_cast", {})
			if cast.is_empty():
				cast = SpatialRulesExt.get_portal_cast_target(lv, st)
			var dst_g := (cast["pos"] as Vector2) + off_y
			var src_g := p_local + off_y
			var valid := bool(cast["valid"])
			var arc_col: Color = (pal["moon_ring"] as Color) if valid else Color("#C94A38")
			var mid_arc := (src_g + dst_g) * 0.5 + Vector2(0.0, -34.0)
			var arc_pts := PackedVector2Array()
			for k in range(13):
				arc_pts.append(SpatialRulesExt.eval_quad_bezier(src_g, mid_arc, dst_g, float(k) / 12.0))
			canvas.draw_polyline(arc_pts, Color(arc_col.r, arc_col.g, arc_col.b, 0.62 if valid else 0.36), 2.0, true)
			ObliqueDrawKit.draw_dashed_circle(canvas, dst_g, pr * 0.85, Color(arc_col.r, arc_col.g, arc_col.b, 0.88 if valid else 0.52), 1.9, 28)
			if valid:
				canvas.draw_circle(dst_g, pr * 0.85, Color(arc_col.r, arc_col.g, arc_col.b, 0.16))
			elif GameState.colorblind_marks:
				var xr := 9.0
				canvas.draw_line(dst_g + Vector2(-xr, -xr), dst_g + Vector2(xr, xr), Color(arc_col.r, arc_col.g, arc_col.b, 0.90), 2.2, true)
				canvas.draw_line(dst_g + Vector2(xr, -xr), dst_g + Vector2(-xr, xr), Color(arc_col.r, arc_col.g, arc_col.b, 0.90), 2.2, true)


static func _draw_portal_ring(canvas: CanvasItem, c: Vector2, rad: float, ring_col: Color, gold_col: Color, t: float, is_sun: bool) -> void:
	canvas.draw_circle(c, rad, Color(ring_col.r, ring_col.g, ring_col.b, 0.20))
	canvas.draw_arc(c, rad, 0.0, TAU, 40, ring_col, 3.0, true)
	canvas.draw_arc(c, rad - 6.0, 0.0, TAU, 36, Color(gold_col.r, gold_col.g, gold_col.b, 0.72), 1.3, true)
	var dir := 1.0 if is_sun else -1.0
	for i in range(6):
		var a := t * 0.7 * dir + float(i) * (TAU / 6.0)
		canvas.draw_circle(c + Vector2(cos(a), sin(a)) * (rad - 3.0), 2.4, gold_col)
	if is_sun:
		canvas.draw_circle(c, 5.5, Color("#FFF4CC"))
	else:
		canvas.draw_circle(c, 6.0, Color("#D6F5F2"))
		canvas.draw_circle(c + Vector2(2.6, -1.2), 5.0, Color(ring_col.r, ring_col.g, ring_col.b, 0.85))


## 第拾章：《大道至簡・萬象歸一》（三機制合流：方圓凝霧造地＋雙色圓方破壁＋雙軸天鏡倒影投射）
static func _draw_ch10(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, mist_col: Color, is_active: bool, time_sec: float, vis_ju_rot: float, y_items: Array[Dictionary]) -> void:
	var b: Rect2 = lv["bounds"]
	for i in range(6):
		var wy := 240.0 + float(i) * 28.0 + sin(time_sec * 0.65 + float(i)) * 4.0
		canvas.draw_line(Vector2(b.position.x + 24.0, wy) + off_y, Vector2(b.end.x - 24.0, wy) + off_y, Color(1.0, 0.98, 0.92, 0.20), 1.4, true)

	var cid: String = str(st.get("carrying_id", ""))
	var gui_a := SpatialRules.find_artifact(st, "gui")
	var ju_a := SpatialRules.find_artifact(st, "ju")
	var gui_placed := (cid != "gui" and not gui_a.is_empty())
	var ju_placed := (cid != "ju" and not ju_a.is_empty())
	var ju_rot_on := bool(st.get("ju_rotated", false))
	var m_axis := "horizontal" if ju_rot_on else "vertical"

	# 先繪製實體與天鏡倒影之方圓光域（均可凝霧成地並消融對應色牆！）
	var gui_m_pos := Vector2.ZERO
	var ju_m_pos := Vector2.ZERO
	if gui_placed:
		var gp_l: Vector2 = gui_a["pos"]
		gui_m_pos = SpatialRules.reflect_point(gp_l, m_axis)
		ObliqueDrawKit.draw_gui_field(canvas, gp_l + off_y, float(gui_a["radius"]), pal["gui_fill"], pal["gui_rim"], pal["gold"], time_sec, false)
		if gui_m_pos.distance_to(gp_l) > 8.0:
			ObliqueDrawKit.draw_gui_field(canvas, gui_m_pos + off_y, float(gui_a["radius"]), pal["gui_fill"].lightened(0.08), pal["gui_rim"], pal["gold"], time_sec, true)
	if ju_placed:
		var jp_l: Vector2 = ju_a["pos"]
		ju_m_pos = SpatialRules.reflect_point(jp_l, m_axis)
		ObliqueDrawKit.draw_ju_field(canvas, jp_l + off_y, float(ju_a["half_size"]), vis_ju_rot, pal["ju_fill"], pal["ju_rim"], pal["gold"], false)
		if ju_m_pos.distance_to(jp_l) > 8.0:
			ObliqueDrawKit.draw_ju_field(canvas, ju_m_pos + off_y, float(ju_a["half_size"]), vis_ju_rot, pal["ju_fill"].lightened(0.08), pal["ju_rim"], pal["gold"], true)

	# 雙軸天鏡金線（深古銅底襯＋高對比璀璨金絲＋兩端立體銅鏡端柱，讓玩家進關一眼察覺雙軸天鏡存在！）
	var m_glow := 0.68 + 0.22 * sin(time_sec * 2.3)
	var mp0: Vector2
	var mp1: Vector2
	if m_axis == "horizontal":
		mp0 = Vector2(b.position.x + 28.0, SpatialRules.MIRROR_CENTER.y) + off_y
		mp1 = Vector2(b.end.x - 28.0, SpatialRules.MIRROR_CENTER.y) + off_y
	else:
		mp0 = Vector2(SpatialRules.MIRROR_CENTER.x, b.position.y + 18.0) + off_y
		mp1 = Vector2(SpatialRules.MIRROR_CENTER.x, b.end.y - 26.0) + off_y
	canvas.draw_line(mp0, mp1, Color(0.30, 0.21, 0.12, 0.36), 9.0, true)
	canvas.draw_line(mp0, mp1, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, m_glow * 0.62), 5.0, true)
	canvas.draw_line(mp0, mp1, Color(1.0, 0.98, 0.90, m_glow), 2.1, true)
	for mf in [mp0, mp1]:
		canvas.draw_circle(mf, 7.2, Color(0.32, 0.23, 0.14, 0.45))
		canvas.draw_circle(mf, 5.6, Color(1.0, 0.98, 0.92, 0.98))
		canvas.draw_arc(mf, 5.6, 0.0, TAU, 20, pal["gold"].darkened(0.18), 2.0, true)
		canvas.draw_circle(mf, 2.2, pal["accent"])

	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], mist_col, 62.0, pal["ink"], pal["floor_shade"])
	# 官方第拾章觀鏡凸台無縫融合（嚴格零劇透：移除舊版地板解答印記與虛線提示，由玩家自主悟出橫鏡合璧！）
	if int(lv.get("id", 10)) == 10:
		canvas.draw_rect(Rect2(Vector2(406.0, 382.0) + off_y, Vector2(148.0, 18.0)), pal["floor_top"], true)

	# 描出方圓纖細透亮金邊界於石面之上（含天鏡倒影虛線邊界）
	if gui_placed:
		var gr10 := float(gui_a["radius"])
		canvas.draw_arc((gui_a["pos"] as Vector2) + off_y, gr10, 0.0, TAU, 64, Color(pal["gui_rim"].r, pal["gui_rim"].g, pal["gui_rim"].b, 0.56), 1.6, true)
		if gui_m_pos.distance_to(gui_a["pos"] as Vector2) > 8.0:
			ObliqueDrawKit.draw_dashed_circle(canvas, gui_m_pos + off_y, gr10, Color(pal["gui_rim"].r, pal["gui_rim"].g, pal["gui_rim"].b, 0.48), 1.4, 40)
	if ju_placed:
		var hs := float(ju_a["half_size"])
		for pair in [{"c": (ju_a["pos"] as Vector2) + off_y, "a": 0.58}, {"c": ju_m_pos + off_y, "a": 0.42}]:
			var c: Vector2 = pair["c"]
			var cs := PackedVector2Array([
				c + Vector2(-hs, -hs).rotated(vis_ju_rot),
				c + Vector2(hs, -hs).rotated(vis_ju_rot),
				c + Vector2(hs, hs).rotated(vis_ju_rot),
				c + Vector2(-hs, hs).rotated(vis_ju_rot),
				c + Vector2(-hs, -hs).rotated(vis_ju_rot),
			])
			canvas.draw_polyline(cs, Color(pal["ju_rim"].r, pal["ju_rim"].g, pal["ju_rim"].b, float(pair["a"])), 1.5, true)

	# 雙色北殿內牆：預先計算三角函數避免內層每段重複呼叫 cos/sin
	var j_cos := cos(-vis_ju_rot)
	var j_sin := sin(-vis_ju_rot)
	var gui_pos_v: Vector2 = gui_a["pos"] if gui_placed else Vector2.ZERO
	var gui_rad_v: float = float(gui_a["radius"]) if gui_placed else 0.0
	var ju_pos_v: Vector2 = ju_a["pos"] if ju_placed else Vector2.ZERO
	var ju_hs_v: float = float(ju_a["half_size"]) if ju_placed else 0.0
	for w in lv.get("walls", []):
		var r: Rect2 = w["rect"]
		var wtype: String = str(w["wall_type"])
		var horiz := r.size.x >= r.size.y
		var total_len := r.size.x if horiz else r.size.y
		var count := maxi(1, ceili(total_len / 8.0))
		var cur_start := 0
		var cur_solid := false
		for i in range(count + 1):
			var is_solid := false
			if i < count:
				var frac := (float(i) + 0.5) / float(count)
				var mid := Vector2(r.position.x + r.size.x * frac, r.position.y + r.size.y * 0.5) if horiz else Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * frac)
				if wtype == "terracotta":
					var g_hit := gui_placed and (mid.distance_to(gui_pos_v) <= gui_rad_v or mid.distance_to(gui_m_pos) <= gui_rad_v)
					is_solid = not g_hit
				else:
					var j_hit := false
					if ju_placed:
						var d1 := mid - ju_pos_v
						if absf(d1.x * j_cos - d1.y * j_sin) <= ju_hs_v and absf(d1.x * j_sin + d1.y * j_cos) <= ju_hs_v:
							j_hit = true
						else:
							var d2 := mid - ju_m_pos
							if absf(d2.x * j_cos - d2.y * j_sin) <= ju_hs_v and absf(d2.x * j_sin + d2.y * j_cos) <= ju_hs_v:
								j_hit = true
					is_solid = not j_hit
			if i == 0:
				cur_solid = is_solid
				continue
			if i == count or is_solid != cur_solid:
				var f0 := float(cur_start) / float(count)
				var f1 := float(i) / float(count)
				var run_r: Rect2
				if horiz:
					run_r = Rect2(r.position.x + r.size.x * f0, r.position.y + off_y.y, r.size.x * (f1 - f0), r.size.y)
				else:
					run_r = Rect2(r.position.x, r.position.y + r.size.y * f0 + off_y.y, r.size.x, r.size.y * (f1 - f0))
				if cur_solid:
					var tc: Color = pal["terra_top"] if wtype == "terracotta" else pal["indigo_top"]
					var fc: Color = pal["terra_front"] if wtype == "terracotta" else pal["indigo_front"]
					var motif := "circle" if wtype == "terracotta" else "diamond"
					y_items.append({"y": run_r.end.y, "kind": "box", "rect": run_r, "h": 28.0, "top": tc, "front": fc, "ink": pal["ink"], "win": false, "tiles": true, "emblem_motif": motif, "gold": pal["gold"]})
				else:
					var gc: Color = pal["terra_front"] if wtype == "terracotta" else pal["indigo_front"]
					ObliqueDrawKit.draw_dissolved_wall_segment(canvas, run_r, gc, time_sec)
				cur_start = i
				cur_solid = is_solid

	if is_active and cid != "":
		var cart := SpatialRules.find_artifact(st, cid)
		var prev_l := SpatialRules.get_drop_preview_pos(lv, st)
		var prev_p := prev_l + off_y
		var prev_mp := SpatialRules.reflect_point(prev_l, m_axis) + off_y
		if str(cart.get("shape")) == "circle":
			ObliqueDrawKit.draw_gui_field(canvas, prev_p, float(cart["radius"]), pal["gui_fill"], pal["gui_rim"], pal["gold"], time_sec, true)
			ObliqueDrawKit.draw_dashed_circle(canvas, prev_mp, float(cart["radius"]), Color(pal["gui_rim"].r, pal["gui_rim"].g, pal["gui_rim"].b, 0.50), 1.5, 36)
		elif str(cart.get("shape")) == "square":
			ObliqueDrawKit.draw_ju_field(canvas, prev_p, float(cart["half_size"]), vis_ju_rot, pal["ju_fill"], pal["ju_rim"], pal["gold"], true)
			ObliqueDrawKit.draw_ju_field(canvas, prev_mp, float(cart["half_size"]), vis_ju_rot, pal["ju_fill"], pal["ju_rim"], pal["gold"], true)


## 水下沉沒暗礁與浮筏專屬深水折射剪影＋微氣泡（明確區別於可走之消融牆！）
static func _draw_submerged_silhouette(canvas: CanvasItem, r: Rect2, tint: Color, time_sec: float, is_raft: bool) -> void:
	canvas.draw_rect(r.grow(-2.0), Color(tint.r, tint.g, tint.b, 0.30), true)
	canvas.draw_rect(r.grow(-7.0), Color(tint.r, tint.g, tint.b, 0.22), true)
	# 柔和深水折射波線
	var wy := r.position.y + 18.0
	var idx := 0
	while wy < r.end.y - 10.0:
		var sway := sin(time_sec * 1.8 + float(idx) * 1.1 + r.position.x * 0.02) * 5.0
		canvas.draw_line(Vector2(r.position.x + 12.0 + sway, wy), Vector2(r.end.x - 12.0 + sway, wy), Color(0.74, 0.90, 0.94, 0.20), 1.3, true)
		wy += 22.0
		idx += 1
	if is_raft:
		var rx := r.position.x + 22.0
		while rx < r.end.x - 14.0:
			canvas.draw_line(Vector2(rx, r.position.y + 8.0), Vector2(rx, r.end.y - 8.0), Color(0.78, 0.72, 0.56, 0.16), 1.2, true)
			rx += 22.0
	# 上升微氣泡（傳達「沉沒於水面之下、不可踩踏」）
	for b in range(3):
		var seed_x := r.position.x + r.size.x * (0.24 + float(b) * 0.26)
		var phase := fposmod(time_sec * 0.38 + float(b) * 0.33 + r.position.x * 0.01, 1.0)
		var by := lerpf(r.end.y - 12.0, r.position.y + 12.0, phase)
		var ba := sin(phase * PI) * 0.44
		canvas.draw_arc(Vector2(seed_x + sin(time_sec * 2.2 + float(b)) * 3.0, by), 2.4 + float(b % 2) * 0.9, 0.0, TAU, 12, Color(0.88, 0.96, 0.98, ba), 1.1, true)


## 碧川游魚剪影（半透硃金錦鯉於水下蜿蜒游曳）
static func _draw_water_koi(canvas: CanvasItem, off_y: Vector2, t: float, tide_blend: float) -> void:
	var alpha := lerpf(0.42, 0.24, tide_blend)
	var paths := [
		{"c": Vector2(316.0, 294.0), "rx": 58.0, "ry": 26.0, "spd": 0.42, "ph": 0.4, "col": Color(0.84, 0.36, 0.24, alpha)},
		{"c": Vector2(648.0, 318.0), "rx": 52.0, "ry": 24.0, "spd": -0.36, "ph": 2.1, "col": Color(0.90, 0.62, 0.30, alpha)},
		{"c": Vector2(492.0, 232.0), "rx": 46.0, "ry": 20.0, "spd": 0.31, "ph": 4.2, "col": Color(0.86, 0.40, 0.28, alpha * 0.85)},
	]
	for p in paths:
		var ang := t * float(p["spd"]) + float(p["ph"])
		var c: Vector2 = (p["c"] as Vector2) + off_y
		var rx: float = float(p["rx"])
		var ry: float = float(p["ry"])
		var pos := c + Vector2(cos(ang) * rx, sin(ang) * ry)
		var tang := Vector2(-sin(ang) * rx, cos(ang) * ry).normalized() * signf(float(p["spd"]))
		var perp := Vector2(-tang.y, tang.x)
		var col: Color = p["col"]
		var tail_wag := sin(t * 7.5 + float(p["ph"])) * 2.4
		var body := PackedVector2Array([
			pos + tang * 7.5,
			pos + tang * 1.5 + perp * 3.0,
			pos - tang * 7.0 + perp * (0.9 + tail_wag * 0.4),
			pos - tang * 12.0 + perp * (3.2 + tail_wag),
			pos - tang * 10.5 + perp * (tail_wag * 0.6),
			pos - tang * 12.0 + perp * (-3.2 + tail_wag),
			pos - tang * 7.0 + perp * (-0.9 + tail_wag * 0.4),
			pos + tang * 1.5 - perp * 3.0,
		])
		canvas.draw_colored_polygon(body, col)
		canvas.draw_arc(pos - tang * 9.0, 5.0 + fmod(t * 8.0 + float(p["ph"]) * 4.0, 6.0), 0.0, TAU, 14, Color(0.90, 0.97, 0.98, alpha * 0.32), 0.9, true)


## 第陸章專屬精雕「太湖奇石」（層疊皺瘦漏透青石峰巒＋斜向日光投射影＋水墨皴裂紋理）
static func draw_taihu_zen_rock(canvas: CanvasItem, pos: Vector2, rad: float, pal: Dictionary) -> void:
	var ink: Color = pal["ink"]
	var rtop: Color = pal.get("rock_top", Color("#879A95"))
	var rfront: Color = pal.get("rock_front", Color("#516663"))
	var moss: Color = pal.get("foliage_a", Color("#4B7B6B"))
	# 統一方向（左上暖陽 -> 右下斜影）柔和投射影
	var shadow := PackedVector2Array([
		pos + Vector2(-rad * 0.72, rad * 0.44),
		pos + Vector2(rad * 0.68, rad * 0.14),
		pos + Vector2(rad * 1.24, rad * 0.56),
		pos + Vector2(rad * 0.42, rad * 0.86),
		pos + Vector2(-rad * 0.54, rad * 0.66),
	])
	canvas.draw_colored_polygon(shadow, Color(ink.r, ink.g, ink.b, 0.18))
	var rock_tex := SpriteKit.get_tex("env_taihu_rock")
	if rock_tex != null:
		var rsz := rad * 2.55
		SpriteKit.draw_sprite_quad(canvas, rock_tex, pos + Vector2(0.0, -rad * 0.25), Vector2(rsz, rsz), 0.0, false, Color.WHITE)
		return

	# 皺瘦漏透多折峰廓
	var body := PackedVector2Array([
		pos + Vector2(-rad * 0.86, rad * 0.48),
		pos + Vector2(-rad * 1.00, 0.04 * rad),
		pos + Vector2(-rad * 0.72, -rad * 0.56),
		pos + Vector2(-rad * 0.44, -rad * 0.98),
		pos + Vector2(-rad * 0.04, -rad * 1.24),
		pos + Vector2(rad * 0.32, -rad * 0.92),
		pos + Vector2(rad * 0.68, -rad * 0.58),
		pos + Vector2(rad * 0.96, -rad * 0.08),
		pos + Vector2(rad * 0.82, rad * 0.46),
		pos + Vector2(rad * 0.12, rad * 0.64),
	])
	canvas.draw_colored_polygon(body, rfront)

	# 受光左上山脊與次峰切面（拉出石塊立體稜角與層次）
	var hi := PackedVector2Array([
		pos + Vector2(-rad * 0.96, 0.02 * rad),
		pos + Vector2(-rad * 0.70, -rad * 0.54),
		pos + Vector2(-rad * 0.42, -rad * 0.96),
		pos + Vector2(-rad * 0.04, -rad * 1.20),
		pos + Vector2(rad * 0.24, -rad * 0.80),
		pos + Vector2(-rad * 0.06, -rad * 0.28),
		pos + Vector2(-rad * 0.48, rad * 0.16),
	])
	canvas.draw_colored_polygon(hi, rtop.lightened(0.11))

	var mid_facet := PackedVector2Array([
		pos + Vector2(-rad * 0.06, -rad * 0.28),
		pos + Vector2(rad * 0.24, -rad * 0.80),
		pos + Vector2(rad * 0.66, -rad * 0.56),
		pos + Vector2(rad * 0.86, -rad * 0.08),
		pos + Vector2(rad * 0.34, rad * 0.30),
	])
	canvas.draw_colored_polygon(mid_facet, rtop.darkened(0.08))

	# 細膩水墨皴線（仿宋畫斧劈皴，去除光滑塑膠感）
	var crack_c := Color(ink.r, ink.g, ink.b, 0.22)
	canvas.draw_line(pos + Vector2(-rad * 0.42, -rad * 0.84), pos + Vector2(-rad * 0.12, -rad * 0.32), crack_c, 1.2, true)
	canvas.draw_line(pos + Vector2(rad * 0.30, -rad * 0.74), pos + Vector2(rad * 0.48, -rad * 0.14), crack_c, 1.1, true)
	canvas.draw_line(pos + Vector2(-rad * 0.54, rad * 0.16), pos + Vector2(rad * 0.22, rad * 0.26), crack_c, 1.0, true)

	# 瘦透石孔（不規則淚滴形石洞＋深陷內壁陰影，不再像貼圓點！）
	var sky_mid: Color = pal.get("sky_mid", Color("#97B8AF"))
	var hole_rim := PackedVector2Array([
		pos + Vector2(-rad * 0.28, -rad * 0.20),
		pos + Vector2(-rad * 0.16, -rad * 0.42),
		pos + Vector2(rad * 0.02, -rad * 0.34),
		pos + Vector2(-rad * 0.02, -rad * 0.10),
		pos + Vector2(-rad * 0.20, -rad * 0.06),
	])
	canvas.draw_colored_polygon(hole_rim, rfront.darkened(0.26))
	var hole_in := PackedVector2Array([
		pos + Vector2(-rad * 0.23, -rad * 0.18),
		pos + Vector2(-rad * 0.14, -rad * 0.34),
		pos + Vector2(-rad * 0.02, -rad * 0.28),
		pos + Vector2(-rad * 0.05, -rad * 0.12),
		pos + Vector2(-rad * 0.18, -rad * 0.10),
	])
	canvas.draw_colored_polygon(hole_in, sky_mid.lightened(0.16))

	# 沿石脊點染之細碎蒼苔（多枚有機微點而非大圓貼紙）
	for mp in [Vector2(-0.36, -0.78), Vector2(-0.24, -0.72), Vector2(0.42, -0.34), Vector2(0.50, -0.24), Vector2(-0.56, 0.24)]:
		canvas.draw_circle(pos + mp * rad, rad * 0.075, Color(moss.r, moss.g, moss.b, 0.72))

	var outline := body.duplicate()
	outline.append(body[0])
	canvas.draw_polyline(outline, Color(ink.r, ink.g, ink.b, 0.38), 1.3, true)
