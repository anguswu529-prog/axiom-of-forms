class_name CourtyardRenderReactions
extends RefCounted
## 第二幕＆第三幕（Ch11–Ch30）九大引擎級跨法則化學反應與新空間結構專屬視覺繪製器

static func draw_reactions(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	pal: Dictionary,
	off_y: Vector2,
	mist_col: Color,
	time_sec: float,
	y_items: Array[Dictionary],
	tt_anim_angle: float = 0.0,
	mono_slide: Dictionary = {}
) -> void:
	var rx: String = str(lv.get("reaction", ""))

	# 1. 可旋轉中庭石盤（turntable：Ch17, Ch20, Ch27, Ch30）
	if lv.has("turntable"):
		_draw_turntable(canvas, lv, st, pal, off_y, mist_col, time_sec, y_items, tt_anim_angle)

	if rx == "":
		return

	match rx:
		"mirror_well":
			_draw_mirror_well(canvas, lv, st, pal, off_y, time_sec)
		"echo_yin_yang":
			_draw_echo_yin_yang(canvas, lv, st, pal, off_y)
		"weighted_raft":
			_draw_weighted_raft_anchors(canvas, lv, st, pal, off_y, time_sec)
		"well_pylons":
			_draw_well_pylons_power(canvas, lv, st, pal, off_y, time_sec)
		"sun_portal":
			_draw_sun_portal_overlay(canvas, lv, st, pal, off_y, time_sec)
		"taiji_sun_invert":
			_draw_taiji_sun_stamp(canvas, lv, st, pal, off_y, time_sec)
		"echo_anti_tide":
			_draw_echo_anti_tide(canvas, lv, st, pal, off_y, time_sec)
		"push_monoliths":
			_draw_push_monoliths_overlay(canvas, lv, st, pal, off_y, time_sec, y_items, mono_slide)


static func _draw_turntable(
	canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary,
	off_y: Vector2, mist_col: Color, time_sec: float, y_items: Array[Dictionary],
	tt_anim_angle: float = 0.0
) -> void:
	var tt: Dictionary = lv["turntable"]
	var center: Vector2 = (tt["center"] as Vector2) + off_y
	var radius: float = float(tt.get("radius", 138.0))
	var rot := int(st.get("turntable_rot", 0))
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	var ink: Color = pal.get("ink", Color("#20323A"))
	var is_anim := absf(tt_anim_angle) > 0.002

	# 外環九宮轉盤金紋刻盤
	canvas.draw_circle(center, radius + 6.0, Color(gcol.r, gcol.g, gcol.b, 0.14 if is_anim else 0.08))
	canvas.draw_arc(center, radius + 4.0, 0.0, TAU, 48, Color(gcol.r, gcol.g, gcol.b, 0.78 if is_anim else 0.56), 2.6 if is_anim else 2.2, true)
	ObliqueDrawKit.draw_dashed_circle(canvas, center, radius - 6.0, Color(ink.r, ink.g, ink.b, 0.24), 1.3, 32)
	for k in range(4):
		var ang := float(k + rot) * PI * 0.5 + tt_anim_angle
		var p_in := center + Vector2(cos(ang), sin(ang)) * (radius - 10.0)
		var p_out := center + Vector2(cos(ang), sin(ang)) * (radius + 10.0)
		canvas.draw_line(p_in, p_out, Color(gcol.r, gcol.g, gcol.b, 0.85 if is_anim else 0.72), 2.4, true)

	# 依當前 rot（與 0.26s 旋轉補間角 tt_anim_angle）繪製盤面橋臂石台
	for fr in tt.get("floors", []):
		var r_rot := _rotate_rect_cw(fr as Rect2, rot)
		if is_anim:
			var corners := _rotated_rect_poly(center, r_rot, tt_anim_angle)
			var side_col: Color = pal.get("floor_side", Color("#A8BCBF"))
			var top_col: Color = pal.get("floor_top", Color("#F5F2EA"))
			var sh_poly := PackedVector2Array()
			for pt in corners:
				sh_poly.append(pt + Vector2(0.0, 34.0))
			canvas.draw_colored_polygon(sh_poly, Color(side_col.r, side_col.g, side_col.b, 0.86))
			canvas.draw_colored_polygon(corners, top_col)
			var rim_p := corners.duplicate(); rim_p.append(corners[0])
			canvas.draw_polyline(rim_p, Color(ink.r, ink.g, ink.b, 0.65), 1.8, true)
		else:
			var world_r := Rect2(center + r_rot.position, r_rot.size)
			ObliqueDrawKit.draw_terrace(
				canvas, world_r,
				pal.get("floor_top", Color("#F5F2EA")),
				pal.get("floor_side", Color("#A8BCBF")),
				pal.get("floor_deep", Color("#6F8A93")),
				mist_col, 34.0, ink, pal.get("floor_shade", Color("#EAE4D6"))
			)

	# 盤面隨轉隔牆推入 Y 佇列（動畫期間亦維持立體 28px 牆高與正確 Y-sort 遮擋）
	for wr in tt.get("walls", []):
		var w_rot := _rotate_rect_cw(wr as Rect2, rot)
		if is_anim:
			var w_poly := _rotated_rect_poly(center, w_rot, tt_anim_angle)
			var max_wy := maxf(maxf(w_poly[0].y, w_poly[1].y), maxf(w_poly[2].y, w_poly[3].y))
			y_items.append({
				"y": max_wy, "kind": "poly_wall", "poly": w_poly, "h": 28.0,
				"top": Color("#54707C"), "front": Color("#384E5A"), "ink": ink,
			})
		else:
			var world_w := Rect2(center + w_rot.position, w_rot.size)
			y_items.append({
				"y": world_w.end.y, "kind": "box", "rect": world_w, "h": 28.0,
				"top": Color("#54707C"), "front": Color("#384E5A"), "ink": ink, "win": false, "tiles": false,
			})

	# 中央旋樞八角青銅羅盤印（明確順時針箭頭與立體雙環，提示立此按 Q 順時針旋 90°）
	var pulse := 0.78 + 0.20 * sin(time_sec * 3.4)
	var base_rot_ang := float(rot) * PI * 0.5 + tt_anim_angle
	var oct := PackedVector2Array()
	for oi in range(8):
		var oa := float(oi) * (TAU / 8.0) + PI / 8.0 + base_rot_ang
		oct.append(center + Vector2(cos(oa), sin(oa)) * 25.0)
	canvas.draw_colored_polygon(oct, Color(0.95, 0.91, 0.80, 0.92))
	var oct_l := oct.duplicate(); oct_l.append(oct[0])
	canvas.draw_polyline(oct_l, Color(gcol.r, gcol.g, gcol.b, 0.92), 2.2, true)
	canvas.draw_circle(center, 18.0, Color(gcol.r, gcol.g, gcol.b, 0.20 * pulse))
	canvas.draw_arc(center, 13.5, -PI * 0.75 + base_rot_ang, PI * 0.65 + base_rot_ang, 22, ink, 2.4, true)
	# 順時針箭頭尖（與外環及八角座同步平滑順轉，絕不逆跳）
	var tip_ang := PI * 0.65 + base_rot_ang
	var tip := center + Vector2(cos(tip_ang), sin(tip_ang)) * 13.5
	var tang := Vector2(-sin(tip_ang), cos(tip_ang))
	var rad_v := Vector2(cos(tip_ang), sin(tip_ang))
	canvas.draw_colored_polygon(PackedVector2Array([
		tip + tang * 5.0, tip - tang * 3.5 + rad_v * 3.8, tip - tang * 3.5 - rad_v * 3.8,
	]), pal.get("accent", Color("#C94A38")))
	canvas.draw_circle(center, 3.6, gcol)


static func _rotated_rect_poly(center: Vector2, r: Rect2, angle: float) -> PackedVector2Array:
	return PackedVector2Array([
		center + r.position.rotated(angle),
		center + (r.position + Vector2(r.size.x, 0.0)).rotated(angle),
		center + r.end.rotated(angle),
		center + (r.position + Vector2(0.0, r.size.y)).rotated(angle),
	])


static func _rotate_rect_cw(r: Rect2, rot_steps: int) -> Rect2:
	var c0 := SpatialRulesReactions.rotate_cw_90(r.position, rot_steps)
	var c1 := SpatialRulesReactions.rotate_cw_90(r.position + Vector2(r.size.x, 0.0), rot_steps)
	var c2 := SpatialRulesReactions.rotate_cw_90(r.end, rot_steps)
	var c3 := SpatialRulesReactions.rotate_cw_90(r.position + Vector2(0.0, r.size.y), rot_steps)
	var min_x := minf(minf(c0.x, c1.x), minf(c2.x, c3.x))
	var min_y := minf(minf(c0.y, c1.y), minf(c2.y, c3.y))
	var max_x := maxf(maxf(c0.x, c1.x), maxf(c2.x, c3.x))
	var max_y := maxf(maxf(c0.y, c1.y), maxf(c2.y, c3.y))
	return Rect2(Vector2(min_x, min_y), Vector2(max_x - min_x, max_y - min_y))


static func _draw_mirror_well(canvas: CanvasItem, _lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, time_sec: float) -> void:
	var wc := SpatialRules.get_well_center(st)
	if wc.x < -9000.0:
		return
	var wr := SpatialRules.get_well_radius(st)
	var axis: String = str(st.get("mirror_axis", "horizontal"))
	var ref_c := SpatialRules.reflect_point(wc, axis) + off_y
	var real_c := wc + off_y
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	var rcol := Color(0.28, 0.68, 0.66, 0.78)
	# 實井與鏡中井之水月折射虛線
	ObliqueDrawKit.draw_dashed_line(canvas, real_c, ref_c, Color(gcol.r, gcol.g, gcol.b, 0.42), 1.6, 8.0)
	# 鏡中井光場圓環
	var pulse := 1.0 + 0.02 * sin(time_sec * 3.6)
	canvas.draw_circle(ref_c, wr * pulse, Color(rcol.r, rcol.g, rcol.b, 0.14))
	ObliqueDrawKit.draw_dashed_circle(canvas, ref_c, wr * pulse, rcol, 2.4, 40)
	canvas.draw_arc(ref_c, wr * 0.18, 0.0, TAU, 20, Color(gcol.r, gcol.g, gcol.b, 0.82), 1.8, true)


static func _draw_echo_yin_yang(canvas: CanvasItem, lv: Dictionary, _st: Dictionary, pal: Dictionary, off_y: Vector2) -> void:
	var wu_col := Color(0.16, 0.24, 0.34, 0.46)
	var rim := Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.48)
	for wr in lv.get("wu_rects", []):
		var r := Rect2((wr as Rect2).position + off_y, (wr as Rect2).size)
		canvas.draw_rect(r, wu_col, true)
		canvas.draw_rect(r, rim, false, 1.8)


static func _draw_weighted_raft_anchors(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, time_sec: float) -> void:
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	for rr in lv.get("high_tide_rafts", []):
		var r_raft: Rect2 = rr
		if SpatialRulesReactions.is_raft_weighted(st, r_raft):
			var wr := Rect2(r_raft.position + off_y, r_raft.size)
			if bool(st.get("tide_low", false)):
				# 退潮時仍浮起之被鎮浮筏實體繪製
				canvas.draw_rect(wr, Color("#C69C6D"), true)
				canvas.draw_rect(wr, Color("#6D4C2F"), false, 2.4)
			var a_p := 0.55 + 0.30 * sin(time_sec * 4.0)
			canvas.draw_rect(wr.grow(3.0), Color(gcol.r, gcol.g, gcol.b, a_p), false, 2.6)


static func _draw_well_pylons_power(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, time_sec: float) -> void:
	var wc := SpatialRules.get_well_center(st)
	if wc.x < -9000.0:
		return
	var wr := SpatialRules.get_well_radius(st) + 28.0
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	var jade := Color(0.24, 0.68, 0.62, 0.85)
	var pulse := 0.75 + 0.25 * sin(time_sec * 4.2)
	for fp in lv.get("fixed_pylons", []):
		var pv: Vector2 = fp
		if pv.distance_to(wc) <= wr:
			ObliqueDrawKit.draw_dashed_line(canvas, wc + off_y, pv + off_y, Color(gcol.r, gcol.g, gcol.b, 0.56 * pulse), 2.0, 7.0)
			canvas.draw_arc(pv + off_y, 20.0 * pulse, 0.0, TAU, 24, jade, 2.0, true)


static func _draw_sun_portal_overlay(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, time_sec: float) -> void:
	if lv.has("shaded_zone"):
		var sz: Rect2 = lv["shaded_zone"]
		var r_base := Rect2(sz.position + off_y, sz.size)
		# 三層羽化雲影遮日天幕，取代生硬死黑方塊
		canvas.draw_rect(r_base.grow(10.0), Color(0.08, 0.12, 0.20, 0.08), true)
		canvas.draw_rect(r_base, Color(0.07, 0.10, 0.18, 0.14), true)
		canvas.draw_rect(r_base.grow(-10.0), Color(0.06, 0.09, 0.16, 0.12), true)
	var lit := SpatialRulesReactions.is_sun_portal_radiating(lv, st)
	var gcol: Color = pal.get("gold", Color("#F4C86A"))
	if lit:
		var ps: Vector2 = (st["portal_sun"] as Vector2) + off_y
		var pm: Vector2 = (st["portal_moon"] as Vector2) + off_y
		var rad := float(lv.get("sun_portal_radius", 180.0))
		var pulse := 0.85 + 0.15 * sin(time_sec * 3.8)
		# 南庭陽環 -> 北庭月環 鎏金引光流線
		ObliqueDrawKit.draw_dashed_line(canvas, ps, pm, Color(1.0, 0.90, 0.54, 0.62 * pulse), 2.4, 9.0)
		canvas.draw_circle(pm, rad, Color(1.0, 0.90, 0.52, 0.16 * pulse))
		ObliqueDrawKit.draw_dashed_circle(canvas, pm, rad, Color(1.0, 0.88, 0.44, 0.72), 2.0, 40)
	for sb in lv.get("sun_bridges", []):
		var r_sb := Rect2((sb as Rect2).position + off_y, (sb as Rect2).size)
		var b_lit := lit and SpatialRulesReactions.is_point_lit_by_sun_portal(lv, st, (sb as Rect2).get_center())
		if b_lit:
			canvas.draw_rect(r_sb, Color(1.0, 0.89, 0.56, 0.88), true)
			canvas.draw_rect(r_sb, gcol, false, 2.4)
		else:
			canvas.draw_rect(r_sb, Color(0.18, 0.22, 0.30, 0.35), true)
			ObliqueDrawKit.draw_dashed_rect(canvas, r_sb, Color(0.55, 0.62, 0.74, 0.45), 1.4, 7.0)


static func _draw_taiji_sun_stamp(canvas: CanvasItem, _lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, time_sec: float) -> void:
	var cid: String = str(st.get("carrying_id", ""))
	for a in st.get("artifacts", []):
		var aid: String = str(a["id"])
		if aid == cid or not aid.begins_with("taiji"):
			continue
		var hs := float(a.get("half_size", 56.0))
		var c := (a["pos"] as Vector2) + off_y
		var r := Rect2(c - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		var pulse := 0.72 + 0.20 * sin(time_sec * 3.5)
		canvas.draw_rect(r, Color(0.24, 0.56, 0.54, 0.30 * pulse), true)
		canvas.draw_rect(r, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.85), false, 2.2)


static func _draw_echo_anti_tide(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, _time_sec: float) -> void:
	var low := bool(st.get("tide_low", false))
	var split_on := bool(st.get("split_active", false))
	var reef_col := Color("#78969C")
	var raft_col := Color("#C9A276")
	for rf in lv.get("low_tide_floors", []):
		var r: Rect2 = rf
		var is_east := r.get_center().x > 480.0
		var active_r := (not low) if (is_east and split_on) else low
		var wr := Rect2(r.position + off_y, r.size)
		canvas.draw_rect(wr, Color(reef_col.r, reef_col.g, reef_col.b, 0.88 if active_r else 0.18), true)
		if active_r:
			canvas.draw_rect(wr, pal["ink"], false, 1.8)
	for rt in lv.get("high_tide_rafts", []):
		var r2: Rect2 = rt
		var is_east2 := r2.get_center().x > 480.0
		var active_t := low if (is_east2 and split_on) else (not low)
		var wr2 := Rect2(r2.position + off_y, r2.size)
		canvas.draw_rect(wr2, Color(raft_col.r, raft_col.g, raft_col.b, 0.90 if active_t else 0.18), true)
		if active_t:
			canvas.draw_rect(wr2, Color("#6D4C2F"), false, 2.0)


static func _draw_push_monoliths_overlay(
	canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary,
	off_y: Vector2, time_sec: float, y_items: Array[Dictionary],
	mono_slide: Dictionary = {}
) -> void:
	var axis: String = str(st.get("mirror_axis", "horizontal"))
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	var pr := float(lv.get("plate_radius", 36.0))
	var slide_id: String = str(mono_slide.get("id", ""))
	var slide_t: float = float(mono_slide.get("t", 1.0))
	# 繪製北岸鏡面共鳴陣眼
	for pl in lv.get("plates", []):
		var pv := (pl as Vector2) + off_y
		var hit := false
		for a in st.get("artifacts", []):
			var ap: Vector2 = a["pos"]
			if ap.distance_to(pl as Vector2) <= pr or SpatialRules.reflect_point(ap, axis).distance_to(pl as Vector2) <= pr:
				hit = true
				break
		var pc := gcol if hit else Color(0.50, 0.62, 0.68, 0.72)
		canvas.draw_circle(pv, pr * 0.65, Color(pc.r, pc.g, pc.b, 0.34 if hit else 0.14))
		canvas.draw_arc(pv, pr * 0.72, 0.0, TAU, 28, pc, 2.4 if hit else 1.6, true)
	# 繪製稜鏡石碑與其水鏡倒影碑（含 0.16s 滑移補間）
	for a in st.get("artifacts", []):
		if not bool(a.get("pushable", false)):
			continue
		var ap: Vector2 = a["pos"]
		if slide_t < 1.0 and str(a.get("id", "")) == slide_id:
			var e_s := 1.0 - pow(1.0 - slide_t, 3.0)
			ap = (mono_slide["from"] as Vector2).lerp(mono_slide["to"] as Vector2, e_s)
		var rp := SpatialRules.reflect_point(ap, axis) + off_y
		var hs := float(a.get("half_size", 24.0))
		var r_real := Rect2(ap + off_y - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		var r_ref := Rect2(rp - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		canvas.draw_rect(r_ref, Color(0.32, 0.74, 0.72, 0.42), true)
		canvas.draw_rect(r_ref, Color(gcol.r, gcol.g, gcol.b, 0.85), false, 2.0)
		ObliqueDrawKit.draw_dashed_line(canvas, ap + off_y, rp, Color(gcol.r, gcol.g, gcol.b, 0.32), 1.4, 6.0)
		y_items.append({
			"y": r_real.end.y, "kind": "box", "rect": r_real, "h": 24.0,
			"top": Color("#E8D9B8"), "front": Color("#8B7658"), "ink": pal["ink"], "win": false, "tiles": false,
		})
		# 碑面四向推槽微光箭頭暗示（區隔不可推動之墨柱）
		var top_c := ap + off_y + Vector2(0.0, -24.0)
		var g_arr := Color(gcol.r, gcol.g, gcol.b, 0.86)
		for d_v: Vector2 in [Vector2(0, -1), Vector2(0, 1), Vector2(-1, 0), Vector2(1, 0)]:
			var p_a: Vector2 = top_c + d_v * 6.0
			var p_b: Vector2 = top_c + d_v * 14.0
			canvas.draw_line(p_a, p_b, g_arr, 1.8, true)
	# 北門玉閘（未開啟時繪製橫閘）
	if lv.has("gate_rect") and not bool(st.get("gate_open", false)):
		var gr: Rect2 = lv["gate_rect"]
		var wg := Rect2(gr.position + off_y, gr.size)
		var pulse := 0.80 + 0.16 * sin(time_sec * 3.0)
		canvas.draw_rect(wg, Color(0.76, 0.30, 0.24, 0.84 * pulse), true)
		canvas.draw_rect(wg, gcol, false, 2.0)
