class_name SpatialRulesExt
extends RefCounted
## 第伍至拾章連續空間法則擴充引擎（一葉障目、曲徑通幽、水落石出、一分為二、咫尺天涯、大道至簡）

static var _pylon_curve_cache: Dictionary = {}
const MAX_CURVE_CACHE := 48


static func init_extra_state(level: Dictionary, state: Dictionary) -> void:
	state["sun_side"] = "east"
	state["curve_sign"] = 1.0
	state["tide_low"] = false
	state["split_active"] = false
	state["echo_pos"] = (level["start_pos"] as Vector2)
	state["gate_open"] = false
	state["has_sun"] = false
	state["has_moon"] = false
	state["portal_sun"] = Vector2(-9999.0, -9999.0)
	state["portal_moon"] = Vector2(-9999.0, -9999.0)
	state["star_switch_activated"] = false
	if str(level["mode"]) == "grand_synthesis":
		state["goal_unlocked"] = false
	SpatialRulesReactions.init_reaction_state(level, state)


static func get_sun_pos(state: Dictionary) -> Vector2:
	return Vector2(930.0, 480.0) if str(state.get("sun_side", "east")) == "east" else Vector2(30.0, 480.0)


## 第伍章：計算某點是否落於任意已安放銀杏葉屏之日影錐中（可選傳入平滑插值日輪位置供視覺過渡同步）
static func is_point_in_leaf_shadow(state: Dictionary, p: Vector2, ignore_id: String = "", sun_override: Vector2 = Vector2.INF) -> bool:
	var sun := get_sun_pos(state) if sun_override == Vector2.INF else sun_override
	var cid: String = str(state.get("carrying_id", ""))
	for a in state.get("artifacts", []):
		var aid: String = str(a["id"])
		if aid == cid or aid == ignore_id or aid.begins_with("taiji"):
			continue
		var lp: Vector2 = a["pos"]
		var v_l := lp - sun
		var d_l := v_l.length()
		if d_l < 1.0:
			continue
		var dir := v_l / d_l
		var v_p := p - sun
		var proj := v_p.dot(dir)
		if proj >= d_l - 8.0 and proj <= d_l + 240.0:
			var perp := absf(v_p.x * dir.y - v_p.y * dir.x)
			var half_w := clampf(float(a.get("radius", 28.0)) * (proj / maxf(110.0, d_l)), 28.0, 72.0)
			if perp <= half_w:
				return true
	return false


## 第陸章：計算所有相距於跨度內之玉樁所織成的二次貝茲弧形曲徑（含離散折線與 AABB 簽章快取，免除每幀重複計算）
static func get_active_pylon_curves(level: Dictionary, state: Dictionary, ignore_id: String = "") -> Array[Dictionary]:
	var pts: Array[Vector2] = []
	var cid: String = str(state.get("carrying_id", ""))
	var max_span := float(level.get("max_span", 268.0))
	var c_sign := float(state.get("curve_sign", 1.0))
	var is_well_pylons := str(level.get("reaction", "")) == "well_pylons"
	var wc_sig := SpatialRules.get_well_center(state) if is_well_pylons else Vector2.ZERO
	var wr_sig := SpatialRules.get_well_radius(state) if is_well_pylons else 0.0
	var sig := "%d|%.1f|%.1f|%s|%s|%.0f,%.0f,%.0f" % [int(level.get("id", 0)), max_span, c_sign, cid, ignore_id, wc_sig.x, wc_sig.y, wr_sig]
	for a in state.get("artifacts", []):
		var aid: String = str(a["id"])
		if aid == cid or aid == ignore_id or aid == "well_orb":
			continue
		var ap: Vector2 = a["pos"]
		pts.append(ap)
		sig += "|%.1f,%.1f" % [ap.x, ap.y]
	for fp in level.get("fixed_pylons", []):
		var fpv: Vector2 = fp
		pts.append(fpv)
		sig += "|F%.1f,%.1f" % [fpv.x, fpv.y]

	var is_custom_lv := int(level.get("id", 0)) == ForgeSchema.CUSTOM_CHAPTER_ID
	if not is_custom_lv and _pylon_curve_cache.has(sig):
		return _pylon_curve_cache[sig] as Array[Dictionary]

	var out: Array[Dictionary] = []
	for i in range(pts.size()):
		for j in range(i + 1, pts.size()):
			var a := pts[i]
			var b := pts[j]
			var d := a.distance_to(b)
			if d < 36.0 or d > max_span:
				continue
			if _same_floor_rect(level, a, b):
				continue
			if is_well_pylons and not SpatialRulesReactions.is_curve_powered_by_well(state, a, b):
				continue
			# 依南向北順序固定法線方向：curve_sign=+1 恆向左（西）彎、-1 恆向右（東）彎
			var p0 := a
			var p2 := b
			if p0.y < p2.y or (is_equal_approx(p0.y, p2.y) and p0.x > p2.x):
				p0 = b
				p2 = a
			var seg_dir := (p2 - p0) / d
			var perp := Vector2(seg_dir.y, -seg_dir.x) * c_sign
			var p1 := (p0 + p2) * 0.5 + perp * (d * 0.36)
			var poly := PackedVector2Array()
			poly.resize(13)
			var min_x := p0.x; var max_x := p0.x; var min_y := p0.y; var max_y := p0.y
			for k in range(13):
				var pt := eval_quad_bezier(p0, p1, p2, float(k) / 12.0)
				poly[k] = pt
				min_x = minf(min_x, pt.x); max_x = maxf(max_x, pt.x)
				min_y = minf(min_y, pt.y); max_y = maxf(max_y, pt.y)
			var aabb := Rect2(min_x - 34.0, min_y - 34.0, (max_x - min_x) + 68.0, (max_y - min_y) + 68.0)
			out.append({"p0": p0, "p1": p1, "p2": p2, "poly": poly, "aabb": aabb})
	if not is_custom_lv:
		if _pylon_curve_cache.size() >= MAX_CURVE_CACHE:
			_pylon_curve_cache.clear()
		_pylon_curve_cache[sig] = out
	return out


static func eval_quad_bezier(p0: Vector2, p1: Vector2, p2: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return p0 * (u * u) + p1 * (2.0 * u * t) + p2 * (t * t)


static func _dist_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


static func is_point_on_any_curve(level: Dictionary, state: Dictionary, p: Vector2, ignore_id: String = "") -> bool:
	var curves := get_active_pylon_curves(level, state, ignore_id)
	for c in curves:
		if not (c["aabb"] as Rect2).has_point(p):
			continue
		var poly: PackedVector2Array = c["poly"]
		var prev := poly[0]
		for k in range(1, poly.size()):
			var cur := poly[k]
			if _dist_to_segment(p, prev, cur) <= 32.0:
				return true
			prev = cur
	return false


## 第捌章：對稱分影座標與雙共鳴台啟動判定
static func compute_echo_pos(p: Vector2) -> Vector2:
	return Vector2(960.0 - p.x, p.y)


static func are_plates_satisfied(level: Dictionary, state: Dictionary) -> bool:
	var plates: Array = level.get("plates", [])
	if plates.is_empty():
		return true
	var pr := float(level.get("plate_radius", 34.0))
	var cid: String = str(state.get("carrying_id", ""))
	var ppos: Vector2 = state["player_pos"]
	var split_on := bool(state.get("split_active", false))
	var epos := compute_echo_pos(ppos)
	for pl in plates:
		var pl_v: Vector2 = pl
		var hit := ppos.distance_to(pl_v) <= pr
		if not hit and split_on and epos.distance_to(pl_v) <= pr:
			hit = true
		if not hit:
			for a in state.get("artifacts", []):
				if str(a["id"]) == cid:
					continue
				if (a["pos"] as Vector2).distance_to(pl_v) <= pr:
					hit = true
					break
		if not hit:
			return false
	return true


static func are_plates_permanently_weighted(level: Dictionary, state: Dictionary) -> bool:
	var plates: Array = level.get("plates", [])
	if plates.is_empty():
		return true
	var pr := float(level.get("plate_radius", 34.0))
	var cid: String = str(state.get("carrying_id", ""))
	for pl in plates:
		var pl_v: Vector2 = pl
		var hit := false
		for a in state.get("artifacts", []):
			if str(a["id"]) == cid:
				continue
			if (a["pos"] as Vector2).distance_to(pl_v) <= pr:
				hit = true
				break
		if not hit:
			return false
	return true


## 線段與軸對齊矩形相交檢測（Liang-Barsky 精準裁剪法，供第玖章阻星石屏判定）
static func segment_intersects_rect(a: Vector2, b: Vector2, r: Rect2) -> bool:
	var d := b - a
	var tmin := 0.0
	var tmax := 1.0
	if absf(d.x) < 0.00001:
		if a.x < r.position.x or a.x > r.end.x:
			return false
	else:
		var inv_x := 1.0 / d.x
		var tx1 := (r.position.x - a.x) * inv_x
		var tx2 := (r.end.x - a.x) * inv_x
		tmin = maxf(tmin, minf(tx1, tx2))
		tmax = minf(tmax, maxf(tx1, tx2))
		if tmin > tmax:
			return false
	if absf(d.y) < 0.00001:
		if a.y < r.position.y or a.y > r.end.y:
			return false
	else:
		var inv_y := 1.0 / d.y
		var ty1 := (r.position.y - a.y) * inv_y
		var ty2 := (r.end.y - a.y) * inv_y
		tmin = maxf(tmin, minf(ty1, ty2))
		tmax = minf(tmax, maxf(ty1, ty2))
		if tmin > tmax:
			return false
	return tmax >= tmin and tmax >= 0.0 and tmin <= 1.0


static func get_active_portal_blockers(level: Dictionary, state: Dictionary) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for blk in level.get("portal_blockers", []):
		out.append(blk as Rect2)
	if not bool(state.get("star_switch_activated", false)) and level.has("star_gate_blocker"):
		var sgb: Rect2 = level["star_gate_blocker"]
		if sgb.size.x > 1.0 and sgb.size.y > 1.0:
			out.append(sgb)
	return out


## 第玖章：計算凌空投環之星海落點準星（偵測阻星石屏與星樞光閘截斷，自動微調 170..235px）
static func get_portal_cast_target(level: Dictionary, state: Dictionary) -> Dictionary:
	var p: Vector2 = state["player_pos"]
	var f: Vector2 = state.get("facing", Vector2(0.0, -1.0))
	f = f.normalized() if f.length_squared() > 0.01 else Vector2(0.0, -1.0)
	var base_d := float(level.get("cast_dist", 215.0))
	var blockers := get_active_portal_blockers(level, state)
	var blocked_any := false
	var offsets := [0.0, -20.0, 20.0, -40.0, 35.0, -60.0]
	for off in offsets:
		var cand := p + f * (base_d + float(off))
		var hit_blk := false
		for blk in blockers:
			if segment_intersects_rect(p, cand, blk):
				hit_blk = true
				blocked_any = true
				break
		if hit_blk:
			continue
		if SpatialRules.is_body_valid(level, state, cand):
			return {"pos": cand, "valid": true, "blocked": false}
	return {"pos": p + f * base_d, "valid": false, "blocked": blocked_any}


static func _same_floor_rect(level: Dictionary, a: Vector2, b: Vector2) -> bool:
	for fl in level.get("floors", []):
		var r: Rect2 = fl
		if r.has_point(a) and r.has_point(b):
			return true
	return false


## 統一單點通行判定分派（第伍至拾章）
static func is_point_walkable_ext(level: Dictionary, state: Dictionary, p: Vector2, ignore_id: String = "") -> bool:
	var mode: String = str(level["mode"])
	match mode:
		"leaf_blind":
			# 雙面代價「曜光浮橋」＋「鏡影遮山」＋「太極墨印反轉山岩與陽橋（taiji_sun_invert）」
			var has_ml := str(level.get("dual_law", "")) == "mirror_leaf"
			var shadowed := is_point_in_leaf_shadow(state, p, ignore_id) or (has_ml and is_point_in_leaf_shadow(state, SpatialRules.reflect_point(p, "horizontal"), ignore_id))
			var in_taiji := false
			if str(level.get("reaction", "")) == "taiji_sun_invert":
				var cid_t: String = str(state.get("carrying_id", ""))
				for a_t in state.get("artifacts", []):
					var aid_t: String = str(a_t["id"])
					if aid_t == cid_t or aid_t == ignore_id or not aid_t.begins_with("taiji"):
						continue
					var hs_t := float(a_t.get("half_size", 62.0))
					var ct: Vector2 = a_t["pos"]
					if absf(p.x - ct.x) <= hs_t and absf(p.y - ct.y) <= hs_t:
						in_taiji = true
						break
			var on_stone := SpatialRules.point_in_any_rect(p, level.get("floors", []))
			var sun_lit := (not shadowed) if not in_taiji else shadowed
			var on_sun_br := (not on_stone) and SpatialRules.point_in_any_rect(p, level.get("sun_bridges", [])) and sun_lit
			var on_taiji_mt := false
			for mw in level.get("mountain_walls", []):
				if (mw as Rect2).has_point(p):
					if in_taiji:
						on_taiji_mt = true
					elif not shadowed:
						return false
			return on_stone or on_sun_br or on_taiji_mt

		"winding_path":
			for rock in level.get("zen_rocks", []):
				if p.distance_to(rock["pos"] as Vector2) <= float(rock["radius"]):
					return false
			if SpatialRules.point_in_any_rect(p, level.get("floors", [])):
				return true
			return is_point_on_any_curve(level, state, p, ignore_id)

		"tide_stones":
			if SpatialRules.point_in_any_rect(p, level.get("floors", [])):
				return true
			var cid: String = str(state.get("carrying_id", ""))
			for a in state.get("artifacts", []):
				var aid: String = str(a["id"])
				if aid == cid or aid == ignore_id:
					continue
				var hs := float(a.get("half_size", 46.0))
				var c: Vector2 = a["pos"]
				if absf(p.x - c.x) <= hs and absf(p.y - c.y) <= hs:
					return true
			if bool(state.get("tide_low", false)):
				if SpatialRules.point_in_any_rect(p, level.get("low_tide_floors", [])):
					return true
				if str(level.get("reaction", "")) == "weighted_raft":
					for rr in level.get("high_tide_rafts", []):
						var r_raft: Rect2 = rr
						if r_raft.has_point(p) and SpatialRulesReactions.is_raft_weighted(state, r_raft):
							return true
				return false
			return SpatialRules.point_in_any_rect(p, level.get("high_tide_rafts", []))

		"split_unite":
			if not _is_split_single_point_free(level, state, p, false):
				return false
			if bool(state.get("split_active", false)):
				var ep := compute_echo_pos(p)
				if not _is_split_single_point_free(level, state, ep, true):
					return false
			return true

		"wormhole_fold":
			var on_fl_w := SpatialRules.point_in_any_rect(p, level.get("floors", []))
			if str(level.get("reaction", "")) == "sun_portal":
				var sh_w := is_point_in_leaf_shadow(state, p, ignore_id)
				var on_sb_w := (not on_fl_w) and SpatialRules.point_in_any_rect(p, level.get("sun_bridges", [])) and SpatialRulesReactions.is_point_lit_by_sun_portal(level, state, p) and (not sh_w)
				if not (on_fl_w or on_sb_w):
					return false
				for mw_w in level.get("mountain_walls", []):
					if (mw_w as Rect2).has_point(p) and not sh_w:
						return false
				return true
			return on_fl_w

		"grand_synthesis":
			var on_ground := SpatialRules.point_in_any_rect(p, level.get("floors", []))
			var cid_g: String = str(state.get("carrying_id", ""))
			var in_gui := false
			var in_ju := false
			var ju_rot_on := bool(state.get("ju_rotated", false))
			var rot := PI * 0.25 if ju_rot_on else 0.0
			# 終章三機制合流（方圓造地＋雙色破壁＋雙軸天鏡倒影）：0° 採豎天鏡（左右映）、按 Q 轉 45° 同時切橫天鏡（南北映）！
			var m_axis := "horizontal" if ju_rot_on else "vertical"
			for a in state.get("artifacts", []):
				var aid: String = str(a["id"])
				if aid == cid_g or aid == ignore_id:
					continue
				var c: Vector2 = a["pos"]
				var mc := SpatialRules.reflect_point(c, m_axis)
				if str(a["shape"]) == "circle":
					var r_g := float(a["radius"])
					if p.distance_to(c) <= r_g or p.distance_to(mc) <= r_g:
						in_gui = true
				elif str(a["shape"]) == "square":
					var hs_j := float(a["half_size"])
					if SpatialRules.point_in_rotated_square(p, c, hs_j, rot) or SpatialRules.point_in_rotated_square(p, mc, hs_j, rot):
						in_ju = true
			if not (on_ground or in_gui or in_ju):
				return false
			for w in level.get("walls", []):
				if (w["rect"] as Rect2).has_point(p):
					var wt: String = str(w["wall_type"])
					if wt == "terracotta" and not in_gui:
						return false
					if wt == "indigo" and not in_ju:
						return false
			return true

	return false


static func is_inner_gate_open(level: Dictionary, state: Dictionary, gate: Dictionary) -> bool:
	if bool(state.get("cleared", false)):
		return true
	var trig: Vector2 = gate["trigger_pos"]
	var tr_r := float(gate.get("trigger_radius", 32.0))
	var ppos: Vector2 = state["player_pos"]
	if ppos.distance_to(trig) <= tr_r:
		return true
	if bool(state.get("split_active", false)) and compute_echo_pos(ppos).distance_to(trig) <= tr_r:
		return true
	var cid: String = str(state.get("carrying_id", ""))
	for a in state.get("artifacts", []):
		if str(a["id"]) == cid:
			continue
		if (a["pos"] as Vector2).distance_to(trig) <= tr_r:
			return true
	return false


static func _is_split_single_point_free(level: Dictionary, state: Dictionary, p: Vector2, is_echo: bool = false) -> bool:
	if not (level["bounds"] as Rect2).has_point(p):
		return false
	var rx_s: String = str(level.get("reaction", ""))
	if rx_s == "echo_yin_yang" or rx_s == "echo_anti_tide":
		if not SpatialRulesReactions.is_echo_reaction_walkable(level, state, p, is_echo):
			return false
	elif not SpatialRules.point_in_any_rect(p, level.get("floors", [])):
		return false
	for pil in level.get("pillars", []):
		if (pil as Rect2).has_point(p):
			return false
	for tr in level.get("trees", []):
		if p.distance_to(tr["pos"] as Vector2) <= 7.0:
			return false
	for dw in level.get("divider_walls", []):
		if (dw as Rect2).has_point(p):
			return false
	for ig in level.get("inner_gates", []):
		var ig_d: Dictionary = ig
		if not is_inner_gate_open(level, state, ig_d) and (ig_d["rect"] as Rect2).has_point(p):
			return false
	var gate_open := bool(state.get("gate_open", false)) or bool(state.get("cleared", false)) or are_plates_satisfied(level, state)
	if not gate_open and (level["gate_rect"] as Rect2).has_point(p):
		return false
	return true


## 第捌章高速 9 點身體判定（單次預計算內門與北門狀態，消除 18 次重複字典與陣列掃描，加速約 15-25 倍）
static func is_split_body_valid_fast(level: Dictionary, state: Dictionary, pos: Vector2) -> bool:
	var bounds: Rect2 = level["bounds"]
	var floors: Array = level.get("floors", [])
	var pillars: Array = level.get("pillars", [])
	var trees: Array = level.get("trees", [])
	var dividers: Array = level.get("divider_walls", [])
	var split_on := bool(state.get("split_active", false))
	var gate_open := bool(state.get("gate_open", false)) or bool(state.get("cleared", false)) or are_plates_satisfied(level, state)
	var gate_r: Rect2 = level["gate_rect"]
	var closed_inner: Array[Rect2] = []
	for ig in level.get("inner_gates", []):
		var ig_d: Dictionary = ig
		if not is_inner_gate_open(level, state, ig_d):
			closed_inner.append(ig_d["rect"] as Rect2)

	var rx_sp: String = str(level.get("reaction", ""))
	var is_echo_rx := rx_sp == "echo_yin_yang" or rx_sp == "echo_anti_tide"
	for off in SpatialRules.BODY_OFFSETS:
		var pt := pos + off
		if is_echo_rx:
			if not bounds.has_point(pt) or not SpatialRulesReactions.is_echo_reaction_walkable(level, state, pt, false):
				return false
			if not gate_open and gate_r.has_point(pt):
				return false
			for dw in dividers:
				if (dw as Rect2).has_point(pt): return false
			for pil in pillars:
				if (pil as Rect2).has_point(pt): return false
			for tr in trees:
				if pt.distance_to(tr["pos"] as Vector2) <= 7.0: return false
			for ci_r in closed_inner:
				if ci_r.has_point(pt): return false
		else:
			if not _is_split_point_free_precomp(pt, bounds, floors, pillars, trees, dividers, closed_inner, gate_open, gate_r):
				return false
		if split_on:
			var ep := Vector2(960.0 - pt.x, pt.y)
			if is_echo_rx:
				if not bounds.has_point(ep) or not SpatialRulesReactions.is_echo_reaction_walkable(level, state, ep, true):
					return false
				if not gate_open and gate_r.has_point(ep):
					return false
				for dw in dividers:
					if (dw as Rect2).has_point(ep): return false
				for pil in pillars:
					if (pil as Rect2).has_point(ep): return false
				for tr in trees:
					if ep.distance_to(tr["pos"] as Vector2) <= 7.0: return false
				for ci_r in closed_inner:
					if ci_r.has_point(ep): return false
			else:
				if not _is_split_point_free_precomp(ep, bounds, floors, pillars, trees, dividers, closed_inner, gate_open, gate_r):
					return false
	return true


static func _is_split_point_free_precomp(
	p: Vector2, bounds: Rect2, floors: Array, pillars: Array, trees: Array,
	dividers: Array, closed_inner: Array[Rect2], gate_open: bool, gate_r: Rect2
) -> bool:
	if not bounds.has_point(p):
		return false
	var on_fl := false
	for fl in floors:
		if (fl as Rect2).has_point(p):
			on_fl = true
			break
	if not on_fl:
		return false
	if not gate_open and gate_r.has_point(p):
		return false
	for dw in dividers:
		if (dw as Rect2).has_point(p):
			return false
	for ig_r in closed_inner:
		if ig_r.has_point(p):
			return false
	for pil in pillars:
		if (pil as Rect2).has_point(p):
			return false
	for tr in trees:
		if p.distance_squared_to(tr["pos"] as Vector2) <= 49.0:
			return false
	return true


## 第拾章高速 9 點身體判定（單次預計算圓規／曲尺實影座標與旋轉角，消除 9 倍重複查表）
static func is_grand_synthesis_body_valid_fast(level: Dictionary, state: Dictionary, pos: Vector2, ignore_id: String = "") -> bool:
	var bounds: Rect2 = level["bounds"]
	var floors: Array = level.get("floors", [])
	var pillars: Array = level.get("pillars", [])
	var trees: Array = level.get("trees", [])
	var walls: Array = level.get("walls", [])
	var cid_g: String = str(state.get("carrying_id", ""))
	var ju_rot_on := bool(state.get("ju_rotated", false))
	var m_axis := "horizontal" if ju_rot_on else "vertical"

	var has_gui := false
	var gui_c := Vector2.ZERO
	var gui_mc := Vector2.ZERO
	var gui_r2 := 0.0
	var has_ju := false
	var ju_c := Vector2.ZERO
	var ju_mc := Vector2.ZERO
	var ju_hs := 0.0
	for a in state.get("artifacts", []):
		var aid: String = str(a["id"])
		if aid == cid_g or aid == ignore_id:
			continue
		var c: Vector2 = a["pos"]
		var mc := SpatialRules.reflect_point(c, m_axis)
		var sh: String = str(a["shape"])
		if sh == "circle":
			has_gui = true
			gui_c = c
			gui_mc = mc
			var rg := float(a["radius"])
			gui_r2 = rg * rg
		elif sh == "square":
			has_ju = true
			ju_c = c
			ju_mc = mc
			ju_hs = float(a["half_size"])

	var inv_sqrt2 := 0.70710678118
	for off in SpatialRules.BODY_OFFSETS:
		var p := pos + off
		if not bounds.has_point(p):
			return false
		for pil in pillars:
			if (pil as Rect2).has_point(p):
				return false
		for tr in trees:
			if p.distance_squared_to(tr["pos"] as Vector2) <= 49.0:
				return false
		var in_gui := has_gui and (p.distance_squared_to(gui_c) <= gui_r2 or p.distance_squared_to(gui_mc) <= gui_r2)
		var in_ju := false
		if has_ju:
			if ju_rot_on:
				var d1 := p - ju_c
				if absf((d1.x + d1.y) * inv_sqrt2) <= ju_hs and absf((-d1.x + d1.y) * inv_sqrt2) <= ju_hs:
					in_ju = true
				else:
					var d2 := p - ju_mc
					if absf((d2.x + d2.y) * inv_sqrt2) <= ju_hs and absf((-d2.x + d2.y) * inv_sqrt2) <= ju_hs:
						in_ju = true
			else:
				if (absf(p.x - ju_c.x) <= ju_hs and absf(p.y - ju_c.y) <= ju_hs) or (absf(p.x - ju_mc.x) <= ju_hs and absf(p.y - ju_mc.y) <= ju_hs):
					in_ju = true
		var ok_ground := in_gui or in_ju
		if not ok_ground:
			for fl in floors:
				if (fl as Rect2).has_point(p):
					ok_ground = true
					break
		if not ok_ground:
			return false
		for w in walls:
			if (w["rect"] as Rect2).has_point(p):
				var wt: String = str(w["wall_type"])
				if wt == "terracotta" and not in_gui:
					return false
				if wt == "indigo" and not in_ju:
					return false
	return true


## 第玖章專屬 Space 主互動（於腳下定立暖陽玉環，並柔順內縮防玉環懸出浮台邊崖）
static func perform_wormhole_primary(level: Dictionary, state: Dictionary) -> Dictionary:
	var p: Vector2 = state["player_pos"]
	var clamped_sun := p
	for fl in level.get("floors", []):
		var r: Rect2 = fl
		if r.has_point(p):
			var inner := r.grow(-22.0)
			if inner.size.x > 4.0 and inner.size.y > 4.0:
				var cand := Vector2(clampf(p.x, inner.position.x, inner.end.x), clampf(p.y, inner.position.y, inner.end.y))
				if cand.distance_to(p) <= 24.0 and SpatialRules.is_body_valid(level, state, cand):
					clamped_sun = cand
			break
	state["has_sun"] = true
	state["portal_sun"] = clamped_sun
	# 若舊清月玉環與新陽環位於同一座浮台，自動收回清月環以便直接按 Q 向前投環！
	if bool(state.get("has_moon", false)) and _same_floor_rect(level, clamped_sun, state["portal_moon"] as Vector2):
		state["has_moon"] = false
	state["actions"] = int(state["actions"]) + 1
	return {"ok": true, "msg": "已於腳畔定立暖陽玉環：面向彼岸浮台按 Q 可投出清月玉環。"}


## 第玖章智慧判別：當行者立於已配對玉環內卻明確面朝「第三座未連通浮島」時，優先改投新月環免除進出環碎步！
static func check_wormhole_recast_intent(level: Dictionary, state: Dictionary) -> Dictionary:
	if not bool(state.get("has_sun", false)) or not bool(state.get("has_moon", false)):
		return {"recast": false}
	var p: Vector2 = state["player_pos"]
	var p_sun: Vector2 = state["portal_sun"]
	var p_moon: Vector2 = state["portal_moon"]
	var pr := float(level.get("portal_radius", 32.0))
	var other := p_moon if p.distance_to(p_sun) <= pr else (p_sun if p.distance_to(p_moon) <= pr else Vector2.INF)
	if other == Vector2.INF:
		return {"recast": false}
	var cast := get_portal_cast_target(level, state)
	if not bool(cast["valid"]):
		return {"recast": false}
	var cpos: Vector2 = cast["pos"]
	if not SpatialRules.point_in_any_rect(cpos, level.get("floors", [])):
		return {"recast": false}
	if not _same_floor_rect(level, p, cpos) and not _same_floor_rect(level, other, cpos):
		return {"recast": true, "pos": cpos}
	return {"recast": false}


## 第伍至拾章 Q 副互動分派
static func perform_secondary_action_ext(level: Dictionary, state: Dictionary) -> Dictionary:
	var mode: String = str(level["mode"])
	var p: Vector2 = state["player_pos"]

	match mode:
		"leaf_blind":
			var prev_s: String = str(state.get("sun_side", "east"))
			state["sun_side"] = "west" if prev_s == "east" else "east"
			if not SpatialRules.is_body_valid(level, state, p):
				state["sun_side"] = prev_s
				return {"ok": false, "msg": "切換日照後身位將受山障阻隔或曜光浮橋熄滅，請先移至實體石台再切換日照。"}
			state["actions"] = int(state["actions"]) + 1
			var s_desc := "西斜日照（長影向東北投射）" if state["sun_side"] == "west" else "東昇日照（長影向西北投射）"
			return {"ok": true, "msg": "日輪轉為%s。" % s_desc}

		"winding_path":
			var prev_c := float(state.get("curve_sign", 1.0))
			var prev_w := bool(state.get("well_wide", false))
			state["curve_sign"] = -prev_c
			if str(level.get("reaction", "")) == "well_pylons":
				state["well_wide"] = not prev_w
			if not SpatialRules.is_body_valid(level, state, p):
				state["curve_sign"] = prev_c
				state["well_wide"] = prev_w
				return {"ok": false, "msg": "曲徑轉彎後腳下將懸空或觸岩，請先踏回安全石台再反轉彎弧。"}
			state["actions"] = int(state["actions"]) + 1
			var c_desc := "右彎（東弧）" if float(state["curve_sign"]) < 0.0 else "左彎（西弧）"
			return {"ok": true, "msg": "曲徑弧向已轉為%s。" % c_desc}

		"tide_stones":
			var prev_t := bool(state.get("tide_low", false))
			state["tide_low"] = not prev_t
			if not SpatialRules.is_body_valid(level, state, p):
				state["tide_low"] = prev_t
				return {"ok": false, "msg": "此刻腳下將受潮汐起落影響，請先立於高岸或高墩石柱再切換潮汐。"}
			state["actions"] = int(state["actions"]) + 1
			var t_desc := "退潮（水落石出，河底青礁浮現）" if bool(state["tide_low"]) else "漲潮（浮筏升起，暗礁沒水）"
			return {"ok": true, "msg": "河勢轉為%s。" % t_desc}

		"split_unite":
			var was_split := bool(state.get("split_active", false))
			var ep := compute_echo_pos(p)
			if not was_split:
				if absf(p.x - 480.0) < 26.0:
					return {"ok": false, "msg": "過於貼近中央琉璃幕，請稍離中軸再喚出分影。"}
				state["split_active"] = true
				if not SpatialRules.is_body_valid(level, state, p):
					state["split_active"] = false
					return {"ok": false, "msg": "對庭對應位置受石柱或玉欄阻擋，請略移身位再分影。"}
				state["echo_pos"] = ep
				state["actions"] = int(state["actions"]) + 1
				refresh_goal_ext(level, state)
				return {"ok": true, "msg": "一分為二：金色分影現於對庭同步同行，再按 Q 可越幕合一。"}
			else:
				# 雙面代價「禁攜鼎合一」：不可手提青銅香鼎直接越幕瞬移，迫使雙身協作
				if str(state.get("carrying_id", "")) != "":
					return {"ok": false, "msg": "青銅香鼎沉重不可隨影跨幕，請先放下香鼎再合二為一。"}
				var old_p: Vector2 = state["player_pos"]
				state["split_active"] = false
				state["player_pos"] = ep
				if not SpatialRules.is_body_valid(level, state, ep):
					state["player_pos"] = old_p
					if str(level.get("reaction", "")) in ["echo_yin_yang", "echo_anti_tide"] and SpatialRules.is_body_valid(level, state, old_p):
						state["echo_pos"] = old_p
						state["actions"] = int(state["actions"]) + 1
						refresh_goal_ext(level, state)
						return {"ok": true, "msg": "收影歸一：反相鏡影已收回真身。"}
					state["split_active"] = true
					return {"ok": false, "msg": "分影處暫不適宜合一落腳，請略移步再試。"}
				state["echo_pos"] = ep
				state["actions"] = int(state["actions"]) + 1
				refresh_goal_ext(level, state)
				return {"ok": true, "msg": "合二為一：真身已越過琉璃幕移至對庭。"}

		"wormhole_fold":
			var has_sun := bool(state.get("has_sun", false))
			var has_moon := bool(state.get("has_moon", false))
			var pr := float(level.get("portal_radius", 32.0))
			var p_sun: Vector2 = state["portal_sun"]
			var p_moon: Vector2 = state["portal_moon"]
			# 若雙環皆已成型且行者立於任一玉環內：先偵測是否明確面朝第三座未聯結浮島（自動優先投新月環），否則直接摺疊瞬移！
			if has_sun and has_moon:
				var recast := check_wormhole_recast_intent(level, state)
				if bool(recast["recast"]):
					# 若行者原本立於清月環內向前改投第三座浮島，自動將腳下清月環晉升為暖陽環，令原地再按 Q 即可續躍！
					if p.distance_to(p_moon) <= pr and p.distance_to(p_sun) > pr:
						state["portal_sun"] = p_moon
					state["portal_moon"] = recast["pos"]
					state["actions"] = int(state["actions"]) + 1
					return {"ok": true, "msg": "清月玉環已改投彼岸新浮台：原地再按 Q 即可摺疊渡空。"}
				if p.distance_to(p_sun) <= pr:
					if not SpatialRules.is_body_valid(level, state, p_moon):
						return {"ok": false, "msg": "彼岸清月玉環落點受阻，請重新投環。"}
					state["player_pos"] = p_moon
					state["actions"] = int(state["actions"]) + 1
					refresh_goal_ext(level, state)
					return {"ok": true, "msg": "咫尺天涯：已由暖陽玉環瞬息摺疊至清月玉環。"}
				if p.distance_to(p_moon) <= pr:
					if not SpatialRules.is_body_valid(level, state, p_sun):
						return {"ok": false, "msg": "彼岸暖陽玉環落點受阻，請重新定環。"}
					state["player_pos"] = p_sun
					state["actions"] = int(state["actions"]) + 1
					refresh_goal_ext(level, state)
					return {"ok": true, "msg": "咫尺天涯：已由清月玉環瞬息摺疊至暖陽玉環。"}
			# 否則：朝面朝方向凌空投出清月玉環
			var cast := get_portal_cast_target(level, state)
			if not bool(cast["valid"]):
				if bool(cast.get("blocked", false)):
					return {"ok": false, "msg": "星路遭「阻星石屏」截斷，請繞覓斜向縫隙或踏啟星樞。"}
				return {"ok": false, "msg": "前方星海無落點浮台，請行至台緣面朝鄰近浮島再按 Q 投環。"}
			state["has_moon"] = true
			state["portal_moon"] = cast["pos"]
			state["actions"] = int(state["actions"]) + 1
			return {"ok": true, "msg": "清月玉環已落於彼岸浮台：踏入暖陽玉環按 Q 即可摺疊渡空。"}

		"grand_synthesis":
			var prev_rot := bool(state.get("ju_rotated", false))
			state["ju_rotated"] = not prev_rot
			if not SpatialRules.is_body_valid(level, state, p):
				state["ju_rotated"] = prev_rot
				return {"ok": false, "msg": "轉軸後腳下將化為雲海，請先踏上實石或交會處再切換。"}
			state["actions"] = int(state["actions"]) + 1
			refresh_goal_ext(level, state)
			var mstr := "斜菱 45° ＋ 橫天鏡（南北倒映）" if bool(state["ju_rotated"]) else "正方 0° ＋ 豎天鏡（東西倒映）"
			return {"ok": true, "msg": "萬象轉樞：%s。" % mstr}

	return {"ok": false, "msg": ""}


static func refresh_goal_ext(level: Dictionary, state: Dictionary) -> void:
	var mode: String = str(level["mode"])
	if mode == "split_unite":
		if bool(state.get("split_active", false)):
			state["echo_pos"] = compute_echo_pos(state["player_pos"] as Vector2)
		if are_plates_permanently_weighted(level, state):
			state["gate_open"] = true
		state["goal_unlocked"] = bool(state.get("gate_open", false)) or are_plates_satisfied(level, state)
	elif mode == "grand_synthesis":
		var gpos: Vector2 = level["goal_pos"]
		var cid: String = str(state.get("carrying_id", ""))
		var gui := SpatialRules.find_artifact(state, "gui")
		var ju := SpatialRules.find_artifact(state, "ju")
		var ju_rot_on := bool(state.get("ju_rotated", false))
		var rot := PI * 0.25 if ju_rot_on else 0.0
		var m_axis := "horizontal" if ju_rot_on else "vertical"
		var gui_ok := false
		if cid != "gui" and not gui.is_empty():
			var gc: Vector2 = gui["pos"]
			var gmc := SpatialRules.reflect_point(gc, m_axis)
			var gr := float(gui["radius"])
			gui_ok = gpos.distance_to(gc) <= gr or gpos.distance_to(gmc) <= gr
		var ju_ok := false
		if ju_rot_on and cid != "ju" and not ju.is_empty():
			var jc: Vector2 = ju["pos"]
			var jmc := SpatialRules.reflect_point(jc, m_axis)
			var jhs := float(ju["half_size"])
			ju_ok = SpatialRules.point_in_rotated_square(gpos, jc, jhs, rot) or SpatialRules.point_in_rotated_square(gpos, jmc, jhs, rot)
		state["goal_unlocked"] = gui_ok and ju_ok
	elif mode == "wormhole_fold":
		if level.has("star_switch"):
			var sw: Vector2 = level["star_switch"]
			if sw != Vector2.INF and (state["player_pos"] as Vector2).distance_to(sw) <= 30.0:
				state["star_switch_activated"] = true
		state["goal_unlocked"] = true
	else:
		state["goal_unlocked"] = true
