class_name CourtyardRenderBase
extends RefCounted
## 第壹至肆章與雲頂藏經閣純無狀態場景渲染模組（與 CourtyardRenderExt 第伍至拾章對稱解耦）


static func draw_ch1(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	pal: Dictionary,
	off_y: Vector2,
	mist_col: Color,
	is_active: bool,
	time_sec: float,
	vis_ju_rot: float
) -> void:
	var b: Rect2 = lv["bounds"]
	for i in range(6):
		var wy := 190.0 + float(i) * 30.0 + sin(time_sec * 0.65 + float(i)) * 4.5
		canvas.draw_line(Vector2(b.position.x + 24.0, wy) + off_y, Vector2(b.end.x - 24.0, wy) + off_y, Color(1.0, 0.99, 0.95, 0.18), 1.4, true)

	var cid: String = str(st.get("carrying_id", ""))
	for a in st["artifacts"]:
		if str(a["id"]) == cid:
			continue
		if str(a["shape"]) == "circle":
			ObliqueDrawKit.draw_gui_field(canvas, (a["pos"] as Vector2) + off_y, float(a["radius"]), pal["gui_fill"], pal["gui_rim"], pal["gold"], time_sec, false)
		elif str(a["shape"]) == "square":
			ObliqueDrawKit.draw_ju_field(canvas, (a["pos"] as Vector2) + off_y, float(a["half_size"]), vis_ju_rot, pal["ju_fill"], pal["ju_rim"], pal["gold"], false)

	# 嚴格由北向南（依 end.y 由小至大）繪製所有石台（使用預排序快取零每幀排序）
	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], mist_col, 62.0, pal["ink"], pal["floor_shade"])

	for a in st["artifacts"]:
		if str(a["id"]) == cid:
			continue
		if str(a["shape"]) == "circle":
			canvas.draw_arc((a["pos"] as Vector2) + off_y, float(a["radius"]), 0.0, TAU, 64, Color(pal["gui_rim"].r, pal["gui_rim"].g, pal["gui_rim"].b, 0.56), 1.6, true)
		elif str(a["shape"]) == "square":
			var hs := float(a["half_size"])
			var c := (a["pos"] as Vector2) + off_y
			var cs := PackedVector2Array([
				c + Vector2(-hs, -hs).rotated(vis_ju_rot),
				c + Vector2(hs, -hs).rotated(vis_ju_rot),
				c + Vector2(hs, hs).rotated(vis_ju_rot),
				c + Vector2(-hs, hs).rotated(vis_ju_rot),
				c + Vector2(-hs, -hs).rotated(vis_ju_rot),
			])
			canvas.draw_polyline(cs, Color(pal["ju_rim"].r, pal["ju_rim"].g, pal["ju_rim"].b, 0.58), 1.6, true)

	if is_active and cid != "":
		var cart := SpatialRules.find_artifact(st, cid)
		var prev_p := SpatialRules.get_drop_preview_pos(lv, st) + off_y
		if str(cart.get("shape")) == "circle":
			ObliqueDrawKit.draw_gui_field(canvas, prev_p, float(cart["radius"]), pal["gui_fill"], pal["gui_rim"], pal["gold"], time_sec, true)
		elif str(cart.get("shape")) == "square":
			ObliqueDrawKit.draw_ju_field(canvas, prev_p, float(cart["half_size"]), vis_ju_rot, pal["ju_fill"], pal["ju_rim"], pal["gold"], true)
		if GameState.show_field_guides:
			var g_c := (lv["goal_pos"] as Vector2) + off_y
			var gc_col := Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.36)
			canvas.draw_line(prev_p + Vector2(-12.0, 0.0), prev_p + Vector2(12.0, 0.0), gc_col, 1.2, true)
			canvas.draw_line(prev_p + Vector2(0.0, -12.0), prev_p + Vector2(0.0, 12.0), gc_col, 1.2, true)
			if prev_p.distance_to(g_c) <= 136.0:
				ObliqueDrawKit.draw_dashed_line(canvas, prev_p, g_c, gc_col, 1.1, 5.0)


static func draw_ch2(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	pal: Dictionary,
	off_y: Vector2,
	mist_col: Color,
	time_sec: float,
	vis_well_r: float,
	y_items: Array[Dictionary]
) -> void:
	# 依 end.y 由北向南繪製多層階梯觀星台（使用預排序快取）
	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], mist_col, 62.0, pal["ink"], pal["floor_shade"])
	if int(lv.get("id", 2)) == 2:
		canvas.draw_rect(Rect2(Vector2(252.0, 212.0) + off_y, Vector2(456.0, 16.0)), pal["floor_top"], true)
		canvas.draw_rect(Rect2(Vector2(298.0, 394.0) + off_y, Vector2(364.0, 16.0)), pal["floor_top"], true)

	var w_center_local := SpatialRules.get_well_center(st)
	var w_center := w_center_local + off_y
	var w_rad := vis_well_r
	var cleared := bool(st.get("cleared", false)) or bool(st.get("bridge_preserved", false))
	var north_avenue := Rect2(432.0, 40.0, 96.0, 146.0)

	canvas.draw_circle(w_center, w_rad, Color(pal["well_fill"].r, pal["well_fill"].g, pal["well_fill"].b, 0.24))
	canvas.draw_circle(w_center - Vector2(w_rad * 0.12, w_rad * 0.14), w_rad * 0.58, Color(1.0, 0.99, 0.96, 0.12))

	# 實牆推入 Y 軸排序佇列（與行者正確前後遮擋！），消融牆繪於地面層
	for w in lv.get("walls", []):
		var r: Rect2 = w["rect"]
		var wtype: String = str(w["wall_type"])
		var horiz := r.size.x >= r.size.y
		var total_len := r.size.x if horiz else r.size.y
		var count := maxi(1, ceili(total_len / 6.0))
		var cur_start := 0
		var cur_solid := false
		for i in range(count + 1):
			var is_solid := false
			if i < count:
				var frac := (float(i) + 0.5) / float(count)
				var mid := Vector2(r.position.x + r.size.x * frac, r.position.y + r.size.y * 0.5) if horiz else Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * frac)
				if cleared and int(lv.get("id", 2)) in [2, 12] and north_avenue.has_point(mid):
					is_solid = false
				else:
					var in_well := mid.distance_to(w_center_local) <= w_rad
					is_solid = (wtype == "terracotta" and not in_well) or (wtype == "indigo" and in_well)
			if i == 0:
				cur_solid = is_solid
				continue
			if i == count or is_solid != cur_solid:
				var f0 := float(cur_start) / float(count)
				var f1 := float(i) / float(count)
				var run_rect: Rect2
				if horiz:
					run_rect = Rect2(r.position.x + r.size.x * f0, r.position.y + off_y.y, r.size.x * (f1 - f0), r.size.y)
				else:
					run_rect = Rect2(r.position.x, r.position.y + r.size.y * f0 + off_y.y, r.size.x, r.size.y * (f1 - f0))
				if cur_solid:
					var tc: Color = pal["terra_top"] if wtype == "terracotta" else pal["indigo_top"]
					var fc: Color = pal["terra_front"] if wtype == "terracotta" else pal["indigo_front"]
					var wall_item := {"y": run_rect.end.y, "kind": "box", "rect": run_rect, "h": 28.0, "top": tc, "front": fc, "ink": pal["ink"], "win": false, "tiles": true}
					if GameState.colorblind_marks:
						wall_item["emblem_motif"] = "circle" if wtype == "terracotta" else "diamond"
						wall_item["gold"] = pal["gold"]
					y_items.append(wall_item)
				else:
					var gcol: Color = pal["terra_front"] if wtype == "terracotta" else pal["indigo_front"]
					ObliqueDrawKit.draw_dissolved_wall_segment(canvas, run_rect, gcol, time_sec)
					# 暖陶融牆缺口處繪製柔光羽化邊緣，取代美工刀硬切感！
					if wtype == "terracotta" and cur_start > 0 and i < count:
						var edge_c: Color = pal["well_fill"]
						if horiz:
							for ex in [run_rect.position.x, run_rect.end.x]:
								canvas.draw_rect(Rect2(ex - 5.0, run_rect.position.y - 4.0, 10.0, run_rect.size.y + 8.0), Color(edge_c.r, edge_c.g, edge_c.b, 0.24), true)
								canvas.draw_line(Vector2(ex, run_rect.position.y - 6.0), Vector2(ex, run_rect.end.y + 2.0), Color(1.0, 0.96, 0.84, 0.56), 1.6, true)
						else:
							for ey in [run_rect.position.y, run_rect.end.y]:
								canvas.draw_rect(Rect2(run_rect.position.x - 4.0, ey - 5.0, run_rect.size.x + 8.0, 10.0), Color(edge_c.r, edge_c.g, edge_c.b, 0.24), true)
								canvas.draw_line(Vector2(run_rect.position.x - 4.0, ey), Vector2(run_rect.end.x + 4.0, ey), Color(1.0, 0.96, 0.84, 0.56), 1.6, true)
				cur_start = i
				cur_solid = is_solid

	# 井口青銅光環貼地繪製（不壓蓋立體高牆）
	canvas.draw_arc(w_center, w_rad + 3.0, 0.0, TAU, 72, Color(pal["well_fill"].r, pal["well_fill"].g, pal["well_fill"].b, 0.36), 5.0, true)
	canvas.draw_arc(w_center, w_rad, 0.0, TAU, 72, pal["well_rim"], 2.5, true)
	canvas.draw_arc(w_center, w_rad - 6.5, 0.0, TAU, 72, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.48), 1.1, true)
	if GameState.show_field_guides:
		for i in range(20):
			var a := time_sec * 0.14 + float(i) * (TAU / 20.0)
			var p0 := w_center + Vector2(cos(a), sin(a)) * (w_rad - 10.0)
			var p1 := w_center + Vector2(cos(a), sin(a)) * (w_rad - 2.0)
			canvas.draw_line(p0, p1, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.56), 1.2, true)
		var alt_r := 76.0 if bool(st.get("well_wide", false)) else 156.0
		ObliqueDrawKit.draw_dashed_circle(canvas, w_center, alt_r, Color(pal["well_rim"].r, pal["well_rim"].g, pal["well_rim"].b, 0.24), 1.1, 36)


static func draw_ch3(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	pal: Dictionary,
	off_y: Vector2,
	is_active: bool,
	time_sec: float,
	wstate: Dictionary,
	vis_facing: Vector2,
	walk_phase: float
) -> void:
	var wr: Rect2 = lv["water_rect"]
	var axis: String = str(st.get("mirror_axis", "horizontal"))

	var pads: Array = lv.get("lotus_pads", [])
	for idx in range(pads.size()):
		ObliqueDrawKit.draw_lotus_pad(canvas, (pads[idx] as Vector2) + off_y, time_sec, idx % 3 == 0, pal)

	for fl in lv.get("floors", []):
		var rfl := SpatialRules.reflect_rect(fl as Rect2, axis)
		_draw_reflected_slab(canvas, Rect2(rfl.position + off_y, rfl.size), pal["refl_fill"], pal["refl_rim"], pal["gold"], time_sec)

	var cid: String = str(st.get("carrying_id", ""))
	for a in st["artifacts"]:
		if str(a["id"]) == cid:
			continue
		var hs := float(a.get("half_size", 62.0))
		var r_real := Rect2((a["pos"] as Vector2) - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		var r_refl := SpatialRules.reflect_rect(r_real, axis)
		_draw_reflected_slab(canvas, Rect2(r_refl.position + off_y, r_refl.size), pal["refl_fill"], pal["refl_rim"], pal["gold"], time_sec)

	# 水月鏡軸繪於「倒影之上、實體石階之下」：波光橫貫湖面與倒影，絕不橫切實體石道！
	var wr_g := Rect2(wr.position + off_y, wr.size)
	var glow_a := 0.74 + 0.20 * sin(time_sec * 2.5)
	var p_start: Vector2
	var p_end: Vector2
	if axis == "horizontal":
		var y := SpatialRules.MIRROR_CENTER.y + off_y.y
		p_start = Vector2(wr_g.position.x + 36.0, y)
		p_end = Vector2(wr_g.end.x - 36.0, y)
	else:
		var x := SpatialRules.MIRROR_CENTER.x
		p_start = Vector2(x, wr_g.position.y + 34.0)
		p_end = Vector2(x, wr_g.end.y - 68.0) # 優雅止於南入水廊北側水面，絕不刺入石橋！
	canvas.draw_line(p_start, p_end, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, glow_a * 0.42), 8.0, true)
	canvas.draw_line(p_start, p_end, Color(1.0, 0.98, 0.92, glow_a), 2.2, true)
	for fin in [p_start, p_end]:
		canvas.draw_circle(fin, 6.5, Color(0.99, 0.97, 0.92, 0.98))
		canvas.draw_arc(fin, 6.5, 0.0, TAU, 24, pal["gold"], 2.0, true)
		canvas.draw_circle(fin, 2.4, pal["gold"])

	# 行者水月倒影繪於「倒影湖面之上、實體白石孤島之下」：確保水影真正沉映於鏡湖，絕不浮蓋於實體白石之上！
	var gp_ch3: Vector2 = wstate["player_pos"]
	var lp_ch3 := SpatialRules.to_local(gp_ch3, lv)
	if (lv["bounds"] as Rect2).has_point(lp_ch3):
		var rp_local := SpatialRules.reflect_point(lp_ch3, axis)
		var rp_global := SpatialRules.to_global(rp_local, lv)
		var rf_refl := Vector2(vis_facing.x, -vis_facing.y) if axis == "horizontal" else Vector2(-vis_facing.x, vis_facing.y)
		TravelerRenderer.draw_traveler(canvas, rp_global, rf_refl, [], walk_phase, "", pal["refl_rim"], pal["gold"], pal["ink"], time_sec, true)

	# 實體石台嚴格由北向南繪製（預排序快取）
	for r in ObliqueDrawKit.get_sorted_floors(lv):
		ObliqueDrawKit.draw_terrace(canvas, Rect2(r.position + off_y, r.size), pal["floor_top"], pal["floor_side"], pal["floor_deep"], pal["water_deep"], 24.0, pal["ink"], pal["floor_shade"])

	# 雙面代價「鏡阻墨柱」：即時繪製每一座墨柱跨越目前鏡軸之深黛幻柱倒影（附警示暗金框與斜紋，令玩家一眼識破阻路倒影！）
	var p_ink: Color = pal["ink"]
	for pil in lv.get("pillars", []):
		var r_pil := SpatialRules.reflect_rect(pil as Rect2, axis)
		var rg := Rect2(r_pil.position + off_y, r_pil.size)
		canvas.draw_rect(rg, Color(p_ink.r, p_ink.g, p_ink.b, 0.42), true)
		canvas.draw_rect(Rect2(rg.position - Vector2(0.0, 12.0), Vector2(rg.size.x, 12.0)), Color(p_ink.r, p_ink.g, p_ink.b, 0.24), true)
		var step_p := 14.0
		var span_p := rg.size.x + rg.size.y
		var d_p := step_p * 0.5
		while d_p < span_p:
			var x0 := rg.position.x + maxf(0.0, d_p - rg.size.y)
			var y0 := rg.position.y + minf(rg.size.y, d_p)
			var x1 := rg.position.x + minf(rg.size.x, d_p)
			var y1 := rg.position.y + maxf(0.0, d_p - rg.size.x)
			canvas.draw_line(Vector2(x0, y0), Vector2(x1, y1), Color(0.84, 0.36, 0.32, 0.36), 1.2, true)
			d_p += step_p
		canvas.draw_rect(rg, Color(0.82, 0.34, 0.30, 0.78), false, 1.8)
		ObliqueDrawKit.draw_dashed_rect(canvas, rg.grow(3.0), Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.38), 1.1, 5.0)

	for a in st["artifacts"]:
		if str(a["id"]) == cid:
			continue
		var hs := float(a.get("half_size", 62.0))
		var r_real := Rect2((a["pos"] as Vector2) - Vector2(hs, hs) + off_y, Vector2(hs * 2.0, hs * 2.0))
		ObliqueDrawKit.draw_terrace(canvas, r_real, pal["block_top"], pal["block_side"], pal["floor_deep"], pal["water_deep"], 20.0, pal["ink"])

	if is_active and cid != "":
		var cart := SpatialRules.find_artifact(st, cid)
		var hs := float(cart.get("half_size", 62.0))
		var dp := SpatialRules.get_drop_preview_pos(lv, st)
		var pr := Rect2(dp - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		var pr_g := Rect2(pr.position + off_y, pr.size)
		canvas.draw_rect(pr_g, Color(pal["block_top"].r, pal["block_top"].g, pal["block_top"].b, 0.24), true)
		ObliqueDrawKit.draw_dashed_rect(canvas, pr_g, pal["gold"], 1.8, 7.0)
		var pr_refl := SpatialRules.reflect_rect(pr, axis)
		var pr_rg := Rect2(pr_refl.position + off_y, pr_refl.size)
		canvas.draw_rect(pr_rg, Color(pal["refl_fill"].r, pal["refl_fill"].g, pal["refl_fill"].b, 0.26), true)
		ObliqueDrawKit.draw_dashed_rect(canvas, pr_rg, pal["refl_rim"], 1.8, 7.0)


static func _draw_reflected_slab(canvas: CanvasItem, r: Rect2, fill_c: Color, rim_c: Color, gold_c: Color, time_sec: float) -> void:
	# 賦予可踏水月影橋 5px 淺青玉實體厚邊＋踏階石紋，令玩家一眼分辨「此影可踏」而非純裝飾倒影！
	var ledge_h := 5.0
	canvas.draw_rect(Rect2(r.position.x, r.end.y, r.size.x, ledge_h), Color(rim_c.r, rim_c.g, rim_c.b, 0.78), true)
	canvas.draw_rect(Rect2(r.position.x, r.end.y + ledge_h, r.size.x, 4.0), Color(rim_c.darkened(0.28).r, rim_c.darkened(0.28).g, rim_c.darkened(0.28).b, 0.24), true)
	canvas.draw_rect(r, Color(fill_c.r, fill_c.g, fill_c.b, 0.84), true)
	var y := r.position.y + 18.0
	while y < r.end.y - 8.0:
		var sh := sin(time_sec * 1.5 + y * 0.08) * 5.0
		canvas.draw_line(Vector2(r.position.x + 12.0 + sh, y), Vector2(r.end.x - 12.0 + sh, y), Color(1.0, 1.0, 1.0, 0.44), 1.3, true)
		y += 22.0
	var sx := r.position.x + 36.0
	while sx < r.end.x - 16.0:
		canvas.draw_line(Vector2(sx, r.position.y + 6.0), Vector2(sx, r.end.y - 6.0), Color(rim_c.r, rim_c.g, rim_c.b, 0.16), 1.0, true)
		sx += 36.0
	canvas.draw_line(r.position, Vector2(r.end.x, r.position.y), Color(1.0, 0.99, 0.95, 0.72), 1.6, true)
	canvas.draw_rect(r, Color(rim_c.r, rim_c.g, rim_c.b, 0.90), false, 2.0)
	canvas.draw_rect(r.grow(-5.0), Color(gold_c.r, gold_c.g, gold_c.b, 0.44), false, 1.1)


static func draw_ch4(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	pal: Dictionary,
	off_y: Vector2,
	mist_col: Color,
	is_active: bool,
	time_sec: float,
	vis_wu_blend: float,
	wstate: Dictionary,
	pickable_id: String,
	y_items: Array[Dictionary]
) -> void:
	var b_local: Rect2 = lv["bounds"]
	var b := Rect2(b_local.position + off_y, b_local.size)
	var wu_h := lerpf(30.0, 0.0, vis_wu_blend)
	var you_h := lerpf(0.0, 24.0, vis_wu_blend)

	var wall_top_col: Color = (pal["you_top"] as Color).lerp(Color("#CBD3DC"), vis_wu_blend)
	var wall_front_col: Color = (pal["you_front"] as Color).lerp(Color("#8B99A9"), vis_wu_blend)
	ObliqueDrawKit.draw_terrace(canvas, b, wall_top_col, wall_front_col, pal["wu_front"], mist_col, 56.0, pal["ink"], pal["you_shade"])

	# 無態時統一抬升非青玉區斜紋高牆（支援任意自訂與硬核密室格局）
	if you_h > 1.0:
		ObliqueDrawKit.draw_extruded_box(canvas, b, you_h, wall_top_col, wall_front_col, pal["ink"], false, 1.0)
		var top_r := Rect2(b.position - Vector2(0.0, you_h), b.size)
		var hatch_c := Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.08 * vis_wu_blend)
		var step := 24.0
		var span := top_r.size.x + top_r.size.y
		var d := step
		while d < span:
			var x0 := top_r.position.x + maxf(0.0, d - top_r.size.y)
			var y0 := top_r.position.y + minf(top_r.size.y, d)
			var x1 := top_r.position.x + minf(top_r.size.x, d)
			var y1 := top_r.position.y + maxf(0.0, d - top_r.size.x)
			canvas.draw_line(Vector2(x0, y0), Vector2(x1, y1), hatch_c, 1.0, true)
			d += step

	var cid: String = str(st.get("carrying_id", ""))
	var jade_walk_col: Color = (pal["wu_top"] as Color).lerp(Color("#BDE3EA"), vis_wu_blend)
	var cliff_face_col := Color("#96A5B6")
	var is_wu_now := str(st.get("polarity", "you")) == "wu"

	if wu_h <= 1.2:
		var flat_wu_rects: Array[Rect2] = []
		for wr in lv.get("wu_rects", []):
			var r: Rect2 = wr
			flat_wu_rects.append(Rect2(r.position + off_y, r.size))
		for a in st["artifacts"]:
			if str(a["id"]) == cid:
				continue
			if str(a.get("stamp", "wu")) == "wu":
				var hs := float(a.get("half_size", 54.0))
				flat_wu_rects.append(Rect2((a["pos"] as Vector2) + off_y - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0)))

		for r in flat_wu_rects:
			canvas.draw_rect(r, jade_walk_col, true)
			var gx := r.position.x + 48.0
			while gx < r.end.x - 10.0:
				canvas.draw_line(Vector2(gx, r.position.y + 4.0), Vector2(gx, r.end.y - 4.0), Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.08), 1.0, true)
				gx += 48.0

		for r in flat_wu_rects:
			var segs := maxi(1, ceili(r.size.x / 16.0))
			for i in range(segs):
				var sx := r.position.x + r.size.x * (float(i) / float(segs))
				var ex := r.position.x + r.size.x * (float(i + 1) / float(segs))
				var probe := Vector2((sx + ex) * 0.5, r.position.y - 6.0)
				if b.has_point(probe) and not _point_in_rect_array(probe, flat_wu_rects):
					var cliff_h := minf(16.0, r.size.y * 0.28)
					canvas.draw_rect(Rect2(sx, r.position.y, ex - sx + 0.5, cliff_h), cliff_face_col, true)
					canvas.draw_line(Vector2(sx, r.position.y), Vector2(ex, r.position.y), Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.42), 1.4, true)
					canvas.draw_rect(Rect2(sx, r.position.y + cliff_h, ex - sx + 0.5, 6.0), Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.14), true)
			canvas.draw_line(Vector2(r.position.x, r.end.y), r.end, Color(1.0, 1.0, 1.0, 0.72), 1.6, true)

		# 無態下「有」印石高聳為牆，推入 Y 軸排序佇列！
		for a in st["artifacts"]:
			if str(a["id"]) == cid or str(a.get("stamp", "wu")) == "wu":
				continue
			var hs := float(a.get("half_size", 54.0))
			var apos_g := (a["pos"] as Vector2) + off_y
			var r := Rect2(apos_g - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
			y_items.append({
				"y": r.end.y, "kind": "taiji_box", "rect": r, "h": you_h,
				"top": wall_top_col, "front": wall_front_col, "ink": pal["ink"], "tiles": false,
				"apos_g": apos_g, "art": a, "rcol": pal["gold"], "gold": pal["gold"], "accent": pal["accent"],
				"in_reach": (pickable_id != "" and str(a["id"]) == pickable_id), "is_wu": is_wu_now,
			})
	else:
		var sorted_wu: Array[Rect2] = []
		for wr in lv.get("wu_rects", []):
			sorted_wu.append(Rect2((wr as Rect2).position + off_y, (wr as Rect2).size))
		sorted_wu.sort_custom(func(a: Rect2, bb: Rect2) -> bool: return a.end.y < bb.end.y)
		for rg in sorted_wu:
			y_items.append({"y": rg.end.y, "kind": "box", "rect": rg, "h": wu_h, "top": pal["wu_top"], "front": pal["wu_front"], "ink": pal["ink"], "win": false, "tiles": false})
		for a in st["artifacts"]:
			if str(a["id"]) == cid:
				continue
			var hs := float(a.get("half_size", 54.0))
			var apos_g := (a["pos"] as Vector2) + off_y
			var r := Rect2(apos_g - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
			if str(a.get("stamp", "wu")) == "wu":
				y_items.append({
					"y": r.end.y, "kind": "taiji_box", "rect": r, "h": wu_h,
					"top": pal["wu_top"], "front": pal["wu_front"], "ink": pal["ink"], "tiles": false,
					"apos_g": apos_g, "art": a, "rcol": pal["gold"], "gold": pal["gold"], "accent": pal["accent"],
					"in_reach": (pickable_id != "" and str(a["id"]) == pickable_id), "is_wu": is_wu_now,
				})
			else:
				canvas.draw_rect(r, pal["you_top"], true)
				canvas.draw_rect(r, pal["gold"], false, 1.8)

	var p_local := SpatialRules.to_local(wstate["player_pos"], lv)
	for th in lv.get("thresholds", []):
		var tr_l: Rect2 = th
		var tr := Rect2(tr_l.position + off_y, tr_l.size)
		var on_th := tr_l.has_point(p_local)
		if wu_h > 1.2:
			var th_y := off_y.y + compute_threshold_max_wu_y(lv, tr_l, wu_h) + 0.5
			y_items.append({"y": th_y, "kind": "threshold", "rect": tr, "is_wu": is_wu_now, "on_th": on_th, "pal": pal})
		else:
			ArtifactDrawKit.draw_threshold_fulcrum(canvas, tr, is_wu_now, on_th, pal, time_sec)

	if is_active and cid != "":
		var cart := SpatialRules.find_artifact(st, cid)
		var hs := float(cart.get("half_size", 54.0))
		var st_p4 := st.duplicate(false)
		st_p4["player_pos"] = p_local
		st_p4["facing"] = wstate.get("facing", Vector2(0.0, -1.0))
		var dp := SpatialRules.get_drop_preview_pos(lv, st_p4) + off_y
		var pr := Rect2(dp - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		var valid_d4 := SpatialRules.is_drop_preview_valid(lv, st_p4)
		var warn_c := Color("#C94A38")
		var preview_col: Color = (pal["wu_top"] if str(st["polarity"]) == "you" else pal["you_top"]) if valid_d4 else warn_c
		var rim_col: Color = pal["gold"] if valid_d4 else warn_c
		canvas.draw_rect(pr, Color(preview_col.r, preview_col.g, preview_col.b, 0.28), true)
		ObliqueDrawKit.draw_dashed_rect(canvas, pr, rim_col, 2.0 if not valid_d4 else 1.8, 7.0)
		if not valid_d4:
			var pad := 14.0
			canvas.draw_line(pr.position + Vector2(pad, pad), pr.end - Vector2(pad, pad), Color(warn_c.r, warn_c.g, warn_c.b, 0.85), 2.2, true)
			canvas.draw_line(Vector2(pr.end.x - pad, pr.position.y + pad), Vector2(pr.position.x + pad, pr.end.y - pad), Color(warn_c.r, warn_c.g, warn_c.b, 0.85), 2.2, true)


static func draw_summit_pavilion(
	canvas: CanvasItem,
	lv_end: Dictionary,
	sky_pal: Dictionary,
	wstate: Dictionary,
	time_sec: float,
	y_items: Array[Dictionary]
) -> void:
	if lv_end.is_empty():
		return
	var pal_end: Dictionary = lv_end["palette"]
	var sr := CourtyardLevels.SUMMIT_RECT
	var center := CourtyardLevels.SUMMIT_GOAL_POS
	var reached := bool(wstate.get("summit_reached", false))
	var gold_c: Color = pal_end["gold"]
	var ink_c: Color = pal_end["ink"]

	# 雲海金曦背後大光暈（營造登臨雲頂之遼闊儀式感）
	var halo_p := center + Vector2(0.0, -56.0)
	var pulse_h := 0.92 + 0.08 * sin(time_sec * 1.4)
	canvas.draw_circle(halo_p, 260.0 * pulse_h, Color(1.0, 0.93, 0.72, 0.14))
	canvas.draw_circle(halo_p, 168.0 * pulse_h, Color(1.0, 0.96, 0.82, 0.20))

	# 飛簷重閣後台高基座＋主白玉高台＋雙層登階
	var upper_plinth := Rect2(sr.position.x + 86.0, sr.position.y - 34.0, sr.size.x - 172.0, 62.0)
	ObliqueDrawKit.draw_terrace(canvas, upper_plinth, Color("#FCF7EE"), Color("#DFC9B5"), Color("#A58A7E"), sky_pal["sky_bottom"], 38.0, ink_c, Color("#F2E6D6"))
	ObliqueDrawKit.draw_terrace(canvas, sr, Color("#FAF4E8"), Color("#D5BEAA"), Color("#9F8278"), sky_pal["sky_bottom"], 72.0, ink_c, Color("#EFE3D2"))

	# 漢白玉雕花階梯（對接第拾章雲橋北端）
	for step_i in range(3):
		var sw := 116.0 - float(step_i) * 10.0
		var sy := sr.end.y - 14.0 - float(step_i) * 7.0
		canvas.draw_rect(Rect2(center.x - sw * 0.5, sy, sw, 5.5), Color("#EFE2CE"), true)
		canvas.draw_line(Vector2(center.x - sw * 0.5, sy), Vector2(center.x + sw * 0.5, sy), Color(gold_c.r, gold_c.g, gold_c.b, 0.55), 1.2, true)

	# 雲頂「飛簷重閣」建築剪影（位於高台最北緣，雙重歇山飛簷、朱漆六柱、鎏金寶頂與雕欄，絕不遮擋壇心行者！）
	var pav_x := center.x
	var pav_y := sr.position.y - 16.0
	var roof_dark := Color("#4A5D6A")
	var roof_mid := Color("#69818E")
	var roof_hi := Color("#8EA6B2")
	var pillar_red := Color("#A84B3C")
	# 六根朱漆柱與金邊捲雲匾額
	for px_off in [-118.0, -72.0, -28.0, 28.0, 72.0, 118.0]:
		var px := pav_x + float(px_off)
		canvas.draw_rect(Rect2(px - 3.5, pav_y - 38.0, 7.0, 44.0), pillar_red, true)
		canvas.draw_line(Vector2(px - 1.5, pav_y - 38.0), Vector2(px - 1.5, pav_y + 4.0), Color(1.0, 0.88, 0.74, 0.45), 1.2, true)
		canvas.draw_rect(Rect2(px - 5.5, pav_y + 2.0, 11.0, 5.0), Color("#E8DEC8"), true)
	# 鏤空暖金閣窗
	canvas.draw_rect(Rect2(pav_x - 104.0, pav_y - 32.0, 208.0, 28.0), Color(1.0, 0.92, 0.70, 0.34), true)
	canvas.draw_rect(Rect2(pav_x - 104.0, pav_y - 32.0, 208.0, 28.0), Color(gold_c.r, gold_c.g, gold_c.b, 0.65), false, 1.4)
	# 第一重廣簷（下重飛簷）
	var eave1 := PackedVector2Array([
		Vector2(pav_x - 166.0, pav_y - 36.0),
		Vector2(pav_x - 134.0, pav_y - 54.0),
		Vector2(pav_x + 134.0, pav_y - 54.0),
		Vector2(pav_x + 166.0, pav_y - 36.0),
		Vector2(pav_x + 148.0, pav_y - 28.0),
		Vector2(pav_x - 148.0, pav_y - 28.0),
	])
	canvas.draw_colored_polygon(eave1, roof_mid)
	canvas.draw_polyline(PackedVector2Array([eave1[0], eave1[1], eave1[2], eave1[3]]), gold_c, 2.0, true)
	canvas.draw_line(Vector2(pav_x - 148.0, pav_y - 28.0), Vector2(pav_x + 148.0, pav_y - 28.0), roof_dark, 2.2, true)
	# 上層閣樓朱牆
	canvas.draw_rect(Rect2(pav_x - 86.0, pav_y - 76.0, 172.0, 24.0), Color("#F6ECDC"), true)
	canvas.draw_rect(Rect2(pav_x - 86.0, pav_y - 76.0, 172.0, 24.0), Color(ink_c.r, ink_c.g, ink_c.b, 0.38), false, 1.2)
	for ux_off in [-68.0, -24.0, 24.0, 68.0]:
		canvas.draw_rect(Rect2(pav_x + float(ux_off) - 2.5, pav_y - 76.0, 5.0, 24.0), pillar_red, true)
	# 第二重飛簷歇山頂＋鎏金寶頂
	var eave2 := PackedVector2Array([
		Vector2(pav_x - 122.0, pav_y - 74.0),
		Vector2(pav_x - 82.0, pav_y - 98.0),
		Vector2(pav_x, pav_y - 110.0),
		Vector2(pav_x + 82.0, pav_y - 98.0),
		Vector2(pav_x + 122.0, pav_y - 74.0),
		Vector2(pav_x + 106.0, pav_y - 68.0),
		Vector2(pav_x - 106.0, pav_y - 68.0),
	])
	canvas.draw_colored_polygon(eave2, roof_hi)
	canvas.draw_polyline(PackedVector2Array([eave2[0], eave2[1], eave2[2], eave2[3], eave2[4]]), gold_c, 2.2, true)
	canvas.draw_circle(Vector2(pav_x, pav_y - 115.0), 5.5, gold_c)
	canvas.draw_circle(Vector2(pav_x, pav_y - 115.0), 2.5, Color("#FFF7DC"))

	# 十法星軌印記陣與昇空金芒
	var modes := [
		"fang_yuan", "well_sky", "mirror_moon", "yin_yang", "leaf_blind",
		"winding_path", "tide_stones", "split_unite", "wormhole_fold", "grand_synthesis",
	]
	var wing_offsets: Array[Vector2] = [
		Vector2(-106.0, -68.0),
		Vector2(-156.0, -42.0),
		Vector2(-176.0, 0.0),
		Vector2(-156.0, 42.0),
		Vector2(-106.0, 68.0),
		Vector2(106.0, -68.0),
		Vector2(156.0, -42.0),
		Vector2(176.0, 0.0),
		Vector2(156.0, 42.0),
		Vector2(106.0, 68.0),
	]
	var arc_col := Color(gold_c.r, gold_c.g, gold_c.b, 0.38)
	for k in range(4):
		canvas.draw_line(center + wing_offsets[k], center + wing_offsets[k + 1], arc_col, 1.4, true)
		canvas.draw_line(center + wing_offsets[k + 5], center + wing_offsets[k + 6], arc_col, 1.4, true)
	for i in range(modes.size()):
		var sp: Vector2 = center + wing_offsets[i]
		var ray_h := 28.0 + 10.0 * sin(time_sec * 1.8 + float(i) * 0.7)
		canvas.draw_line(sp, sp + Vector2(0.0, -ray_h), Color(gold_c.r, gold_c.g, gold_c.b, 0.24 if reached else 0.14), 2.0, true)
		ArtifactDrawKit.draw_summit_seal_medallion(canvas, sp, modes[i], pal_end, time_sec + float(i) * 0.65, 0.78)

	# 環繞壇心緩緩浮游之十頁金書殘頁（象徵十境文脈歸卷）
	for p_i in range(6):
		var ang_p := time_sec * 0.42 + float(p_i) * (TAU / 6.0)
		var pp := center + Vector2(cos(ang_p) * 84.0, sin(ang_p) * 44.0 - 12.0 - sin(time_sec * 1.8 + float(p_i)) * 5.0)
		var ux := Vector2(cos(ang_p), sin(ang_p)) * 6.5
		var uy := Vector2(-sin(ang_p), cos(ang_p)) * 4.0
		canvas.draw_colored_polygon(PackedVector2Array([pp - ux - uy, pp + ux - uy, pp + ux + uy, pp - ux + uy]), Color(1.0, 0.96, 0.86, 0.76 if reached else 0.42))
		canvas.draw_line(pp - ux * 0.5, pp + ux * 0.5, Color(0.80, 0.34, 0.24, 0.55), 1.0, true)

	ObliqueDrawKit.draw_goal_sanctuary(canvas, center, "summit", true, reached, pal_end, time_sec, {})
	y_items.append({"y": sr.position.y + 36.0, "kind": "lantern", "pos": sr.position + Vector2(36.0, 36.0), "ink": ink_c, "gold": gold_c})
	y_items.append({"y": sr.position.y + 36.0, "kind": "lantern", "pos": Vector2(sr.end.x - 36.0, sr.position.y + 36.0), "ink": ink_c, "gold": gold_c})
	y_items.append({"y": sr.position.y + 174.0, "kind": "tree", "pos": sr.position + Vector2(46.0, 174.0), "tree_kind": "plum", "scale": 0.96, "pal": pal_end})
	y_items.append({"y": sr.position.y + 174.0, "kind": "tree", "pos": Vector2(sr.end.x - 46.0, sr.position.y + 174.0), "tree_kind": "plum", "scale": 0.96, "pal": pal_end})


static func compute_threshold_max_wu_y(lv: Dictionary, tr_l: Rect2, wu_h: float = 30.0) -> float:
	var best_y := tr_l.end.y
	for wr in lv.get("wu_rects", []):
		var r: Rect2 = wr
		var extruded := Rect2(r.position.x, r.position.y - wu_h, r.size.x, r.size.y + wu_h).grow(2.0)
		if extruded.intersects(tr_l):
			best_y = maxf(best_y, r.end.y)
	return best_y


static func _point_in_rect_array(p: Vector2, arr: Array[Rect2]) -> bool:
	for r in arr:
		if r.has_point(p):
			return true
	return false
