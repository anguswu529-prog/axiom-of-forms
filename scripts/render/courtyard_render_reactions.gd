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
	y_items: Array[Dictionary]
) -> void:
	var rx: String = str(lv.get("reaction", ""))

	# 1. 可旋轉中庭石盤（turntable：Ch17, Ch20, Ch27, Ch30）
	if lv.has("turntable"):
		_draw_turntable(canvas, lv, st, pal, off_y, mist_col, time_sec, y_items)

	if rx == "":
		return

	match rx:
		"mirror_well":
			_draw_mirror_well(canvas, lv, st, pal, off_y, time_sec)
		"echo_yin_yang":
			_draw_echo_yin_yang(canvas, lv, st, pal, off_y)
		"weighted_raft":
			_draw_weighted_raft_anchors(canvas, lv, st, pal, off_y, time_sec)
		"sun_portal":
			_draw_sun_portal_overlay(canvas, lv, st, pal, off_y, time_sec)
		"taiji_sun_invert":
			_draw_taiji_sun_stamp(canvas, lv, st, pal, off_y, time_sec)
		"echo_anti_tide":
			_draw_echo_anti_tide(canvas, lv, st, pal, off_y, time_sec)
		"push_monoliths":
			_draw_push_monoliths_overlay(canvas, lv, st, pal, off_y, time_sec, y_items)


static func _draw_turntable(
	canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary,
	off_y: Vector2, mist_col: Color, time_sec: float, y_items: Array[Dictionary]
) -> void:
	var tt: Dictionary = lv["turntable"]
	var center: Vector2 = (tt["center"] as Vector2) + off_y
	var radius: float = float(tt.get("radius", 138.0))
	var rot := int(st.get("turntable_rot", 0))
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	var ink: Color = pal.get("ink", Color("#20323A"))

	# 外環九宮轉盤金紋刻盤
	canvas.draw_circle(center, radius + 6.0, Color(gcol.r, gcol.g, gcol.b, 0.08))
	canvas.draw_arc(center, radius + 4.0, 0.0, TAU, 48, Color(gcol.r, gcol.g, gcol.b, 0.56), 2.2, true)
	ObliqueDrawKit.draw_dashed_circle(canvas, center, radius - 6.0, Color(ink.r, ink.g, ink.b, 0.24), 1.3, 32)
	for k in range(4):
		var ang := float(k + rot) * PI * 0.5
		var p_in := center + Vector2(cos(ang), sin(ang)) * (radius - 10.0)
		var p_out := center + Vector2(cos(ang), sin(ang)) * (radius + 10.0)
		canvas.draw_line(p_in, p_out, Color(gcol.r, gcol.g, gcol.b, 0.72), 2.4, true)

	# 依當前 rot 旋轉繪製盤面橋臂石台
	for fr in tt.get("floors", []):
		var r_rot := _rotate_rect_cw(fr as Rect2, rot)
		var world_r := Rect2(center + r_rot.position, r_rot.size)
		ObliqueDrawKit.draw_terrace(
			canvas, world_r,
			pal.get("floor_top", Color("#F5F2EA")),
			pal.get("floor_side", Color("#A8BCBF")),
			pal.get("floor_deep", Color("#6F8A93")),
			mist_col, 34.0, ink, pal.get("floor_shade", Color("#EAE4D6"))
		)

	# 盤面隨轉隔牆推入 Y 佇列
	for wr in tt.get("walls", []):
		var w_rot := _rotate_rect_cw(wr as Rect2, rot)
		var world_w := Rect2(center + w_rot.position, w_rot.size)
		y_items.append({
			"y": world_w.end.y, "kind": "box", "rect": world_w, "h": 28.0,
			"top": Color("#54707C"), "front": Color("#384E5A"), "ink": ink, "win": false, "tiles": false,
		})

	# 中央旋樞銅印（指示按 Q 順時針旋 90°）
	var pulse := 0.74 + 0.22 * sin(time_sec * 3.4)
	canvas.draw_circle(center, 22.0, Color(gcol.r, gcol.g, gcol.b, 0.24 * pulse))
	canvas.draw_arc(center, 22.0, 0.0, TAU, 28, Color(gcol.r, gcol.g, gcol.b, 0.90), 2.2, true)
	canvas.draw_arc(center, 13.0, -PI * 0.4, PI * 1.1, 18, ink, 2.0, true)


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


static func _draw_sun_portal_overlay(canvas: CanvasItem, lv: Dictionary, st: Dictionary, pal: Dictionary, off_y: Vector2, time_sec: float) -> void:
	if lv.has("shaded_zone"):
		var sz: Rect2 = lv["shaded_zone"]
		canvas.draw_rect(Rect2(sz.position + off_y, sz.size), Color(0.06, 0.09, 0.16, 0.28), true)
	var lit := SpatialRulesReactions.is_sun_portal_radiating(lv, st)
	var gcol: Color = pal.get("gold", Color("#F4C86A"))
	if lit:
		var pm: Vector2 = (st["portal_moon"] as Vector2) + off_y
		var rad := float(lv.get("sun_portal_radius", 180.0))
		var pulse := 0.85 + 0.15 * sin(time_sec * 3.8)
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
	off_y: Vector2, time_sec: float, y_items: Array[Dictionary]
) -> void:
	var axis: String = str(st.get("mirror_axis", "horizontal"))
	var gcol: Color = pal.get("gold", Color("#DFAA52"))
	var pr := float(lv.get("plate_radius", 36.0))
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
	# 繪製稜鏡石碑與其水鏡倒影碑
	for a in st.get("artifacts", []):
		if not bool(a.get("pushable", false)):
			continue
		var ap: Vector2 = a["pos"]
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
	# 北門玉閘（未開啟時繪製橫閘）
	if lv.has("gate_rect") and not bool(st.get("gate_open", false)):
		var gr: Rect2 = lv["gate_rect"]
		var wg := Rect2(gr.position + off_y, gr.size)
		var pulse := 0.80 + 0.16 * sin(time_sec * 3.0)
		canvas.draw_rect(wg, Color(0.76, 0.30, 0.24, 0.84 * pulse), true)
		canvas.draw_rect(wg, gcol, false, 2.0)
