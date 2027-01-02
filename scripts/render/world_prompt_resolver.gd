class_name WorldPromptResolver
extends RefCounted
## 單幀互動探測快取與場內立體鍵帽浮標解析器（由 CourtyardWorld 與 GameplayHUD 共用，徹底消除每幀 3 次重複探測與上帝類別膨脹）


static func _gs() -> Node:
	var ml := Engine.get_main_loop()
	if ml is SceneTree:
		return (ml as SceneTree).root.get_node_or_null("GameState")
	return null


static func keycap_for(action_key: String) -> String:
	var gs := _gs()
	if gs == null or not bool(gs.get("use_gamepad_prompts")) or action_key == "":
		return action_key
	match action_key:
		"Space":
			return "A"
		"Q":
			return "X"
		"Z":
			return "B"
		"H":
			return "Y"
		_:
			return action_key


## 單幀唯讀互動探測：集中計算當幀可執取古器、最近受阻古器、安放吸附與合法性、星海投環與改投意圖
static func compute_frame_probe(lv: Dictionary, st: Dictionary, gp: Vector2, facing: Vector2, is_interactive: bool) -> Dictionary:
	var out := {
		"valid": false,
		"chapter_id": int(lv.get("id", 0)),
		"mode": str(lv.get("mode", "")),
		"p_local": Vector2.ZERO,
		"pickable_art": {},
		"pickable_id": "",
		"nearest_blocked": {},
		"drop_snap": {"pos": Vector2.ZERO, "snapped": false},
		"drop_valid": true,
		"portal_cast": {},
		"recast_intent": {},
	}
	if not is_interactive or lv.is_empty() or st.is_empty():
		return out
	var p_local := SpatialRules.to_local(gp, lv)
	out["p_local"] = p_local
	out["valid"] = true

	var st_probe := st.duplicate(false)
	st_probe["player_pos"] = p_local
	st_probe["facing"] = facing
	var mode: String = str(lv.get("mode", ""))
	var carry_id: String = str(st.get("carrying_id", ""))

	if mode == "wormhole_fold":
		out["portal_cast"] = SpatialRulesExt.get_portal_cast_target(lv, st_probe)
		out["recast_intent"] = SpatialRulesExt.check_wormhole_recast_intent(lv, st_probe)
		return out

	if carry_id == "":
		var arts: Array = st.get("artifacts", [])
		if not arts.is_empty():
			var pickable := SpatialRules.find_pickable_artifact(lv, st_probe)
			if not pickable.is_empty():
				out["pickable_art"] = pickable
				out["pickable_id"] = str(pickable.get("id", ""))
			else:
				out["nearest_blocked"] = SpatialRules.find_nearest_artifact_in_reach(st_probe)
	else:
		out["drop_snap"] = SpatialRules.get_drop_snap_info(lv, st_probe)
		out["drop_valid"] = SpatialRules.is_drop_preview_valid(lv, st_probe)
	return out


static func _get_artifact_elevation(mode: String, art: Dictionary, vis_wu_blend: float) -> float:
	if mode != "yin_yang":
		return 0.0
	if str(art.get("stamp", "wu")) == "wu":
		return lerpf(30.0, 0.0, vis_wu_blend)
	return lerpf(0.0, 24.0, vis_wu_blend)


static func _prompt_hits_solid_wall(lv: Dictionary, st: Dictionary, center_local: Vector2) -> bool:
	var probe := center_local + Vector2(0.0, -38.0)
	for pr in lv.get("pillars", []):
		var r: Rect2 = pr
		var elevated := Rect2(r.position.x - 6.0, r.position.y - 38.0, r.size.x + 12.0, r.size.y + 38.0)
		if elevated.has_point(probe):
			return true
	var mode: String = str(lv["mode"])
	if mode == "yin_yang":
		if str(st.get("polarity", "you")) == "you":
			for wr in lv.get("wu_rects", []):
				var r: Rect2 = wr
				var elevated := Rect2(r.position.x, r.position.y - 30.0, r.size.x, r.size.y + 30.0)
				if elevated.has_point(probe):
					return true
		return false
	if mode in ["well_sky", "leaf_blind", "grand_synthesis"]:
		for w in lv.get("walls", []):
			var r: Rect2 = w["rect"]
			var elevated := Rect2(r.position.x, r.position.y - 28.0, r.size.x, r.size.y + 28.0)
			if elevated.has_point(probe):
				var wall_mid := Vector2(clampf(probe.x, r.position.x + 2.0, r.end.x - 2.0), clampf(probe.y, r.position.y + 2.0, r.end.y - 2.0))
				if not SpatialRules.is_point_walkable(lv, st, wall_mid):
					return true
	return false


## 繪製雲頂漫步時之重讀終卷提示（行者走近中央祭壇時溫柔浮現）
static func draw_summit_stele_prompt(canvas: CanvasItem, gp: Vector2, pal: Dictionary, time_sec: float) -> void:
	var c := CourtyardLevels.SUMMIT_GOAL_POS
	if gp.distance_to(c) > 74.0:
		return
	var k_sp := keycap_for("Space")
	var gs := _gs()
	var all_sec := gs != null and int(gs.call("get_secrets_count")) >= GameState.TOTAL_CHAPTERS
	var txt := LocKit.tr_text("展讀三十頁合卷" if all_sec else "重溫終卷碑銘")
	ArtifactDrawKit.draw_world_key_prompt(canvas, c + Vector2(0.0, -34.0), k_sp, txt, pal["gold"], pal["accent"], pal["ink"], time_sec, false, true, false)


static func _resolve_law_anchor(lv: Dictionary, p_local: Vector2, official_pos: Vector2, custom_local: Vector2) -> Vector2:
	if not bool(lv.get("is_custom", false)):
		return official_pos
	var b: Rect2 = lv.get("bounds", Rect2(0, 0, 960, 560))
	var chosen := custom_local
	if chosen.distance_to(p_local) > 280.0:
		chosen = p_local + Vector2(64.0, -34.0)
	return Vector2(clampf(chosen.x, b.position.x + 84.0, b.end.x - 84.0), clampf(chosen.y, b.position.y + 68.0, b.end.y - 68.0))


static func draw_contextual_prompts(
	canvas: CanvasItem,
	lv: Dictionary,
	st: Dictionary,
	gp: Vector2,
	probe: Dictionary,
	time_sec: float,
	vis_well_r: float,
	vis_wu_blend: float
) -> void:
	var probe_match := bool(probe.get("valid", false)) and int(probe.get("chapter_id", -1)) == int(lv.get("id", 0))
	var p_local: Vector2 = (probe.get("p_local", Vector2.ZERO) as Vector2) if probe_match else SpatialRules.to_local(gp, lv)
	if not (lv["bounds"] as Rect2).has_point(p_local):
		return
	var pal: Dictionary = lv["palette"]
	var off_y := Vector2(0.0, float(lv["base_y"]))
	var mode: String = str(lv["mode"])
	var carry_id: String = str(st.get("carrying_id", ""))
	var q_uses := int(st.get("q_uses", 0))
	var k_q := keycap_for("Q")
	var k_sp := keycap_for("Space")

	var q_prompts: Array[Dictionary] = []
	var sp_prompt: Dictionary = {}

	var gs_ctx := _gs()
	var explicit_mode := gs_ctx != null and str(gs_ctx.get("rule_hint_mode")) == "explicit"
	match mode:
		"fang_yuan", "grand_synthesis":
			var on_tt_sw_p := false
			if lv.has("turntable"):
				var tt_sw: Vector2 = (lv["turntable"] as Dictionary).get("switch_pos", (lv["turntable"] as Dictionary).get("center", Vector2(480, 280)))
				if p_local.distance_to(tt_sw) <= 56.0:
					q_prompts.append({"pos": tt_sw + off_y + Vector2(0.0, -24.0), "key": k_q, "txt": "轉動石盤"})
					on_tt_sw_p = true
			if not on_tt_sw_p:
				var ju_rot_on := bool(st.get("ju_rotated", false))
				var ju_a := SpatialRules.find_artifact(st, "ju")
				var gpos_l: Vector2 = lv["goal_pos"]
				var ju_near_goal := (not ju_rot_on) and carry_id != "ju" and not ju_a.is_empty() and SpatialRules.point_in_rotated_square(gpos_l, ju_a["pos"] as Vector2, float(ju_a["half_size"]), 0.0)
				if ju_near_goal:
					q_prompts.append({"pos": gpos_l + off_y + Vector2(0.0, 14.0), "key": k_q, "txt": "轉 45°"})
				elif carry_id == "ju":
					q_prompts.append({"pos": gp + Vector2(0.0, -24.0), "key": k_q, "txt": "轉 0°" if ju_rot_on else "轉 45°"})
				elif not ju_a.is_empty() and (mode == "grand_synthesis" or p_local.distance_to(ju_a["pos"] as Vector2) <= 112.0):
					var j_anchor := (ju_a["pos"] as Vector2) + off_y + Vector2(0.0, -34.0)
					q_prompts.append({"pos": j_anchor, "key": k_q, "txt": "轉 0°" if ju_rot_on else "轉 45°"})
		"well_sky":
			var is_wide := bool(st.get("well_wide", false))
			var wc_l := SpatialRules.get_well_center(st)
			var rim_y := clampf(wc_l.y - vis_well_r + 24.0, 48.0, 486.0)
			var rim_anchor := Vector2(clampf(wc_l.x, 128.0, 832.0), rim_y) + off_y
			q_prompts.append({"pos": rim_anchor, "key": k_q, "txt": "收窄" if is_wide else "展闊", "dark": true})
		"mirror_moon":
			var m_anchor := _resolve_law_anchor(lv, p_local, Vector2(616.0, 286.0), Vector2(548.0, 280.0))
			q_prompts.append({"pos": m_anchor + off_y, "key": k_q, "txt": "轉鏡", "dark": true})
		"yin_yang":
			var on_any_th := false
			for th in lv.get("thresholds", []):
				var tr_l: Rect2 = th
				if tr_l.has_point(p_local):
					var dy_th := 94.0 if tr_l.position.y > 310.0 else -8.0
					q_prompts.append({"pos": tr_l.get_center() + off_y + Vector2(0.0, dy_th), "key": k_q, "txt": "翻轉", "dark": false})
					on_any_th = true
					break
			if not on_any_th and carry_id == "":
				var ths: Array = lv.get("thresholds", [])
				if not ths.is_empty():
					var best_th: Rect2 = ths[0]
					var best_td := 999999.0
					for th_c in ths:
						var rc_t: Rect2 = th_c
						var td := p_local.distance_to(rc_t.get_center())
						if td < best_td:
							best_td = td
							best_th = rc_t
					if explicit_mode or q_uses == 0 or best_td <= 150.0:
						q_prompts.append({"pos": best_th.get_center() + off_y + Vector2(0.0, 94.0), "key": k_q, "txt": "踏此翻轉", "dark": false})
		"leaf_blind":
			var is_east := str(st.get("sun_side", "east")) == "east"
			var sun_anchor := SpatialRulesExt.get_sun_pos(st) + off_y + Vector2(-46.0 if is_east else 46.0, -28.0)
			q_prompts.append({"pos": sun_anchor, "key": k_q, "txt": "轉日"})
		"winding_path":
			var w_cust := (lv.get("start_pos", Vector2(480.0, 440.0)) as Vector2) + Vector2(68.0, -34.0)
			var w_arts: Array = st.get("artifacts", [])
			if not w_arts.is_empty():
				w_cust = (w_arts[0]["pos"] as Vector2) + Vector2(64.0, -28.0)
			var w_anchor := _resolve_law_anchor(lv, p_local, Vector2(548.0, 422.0), w_cust)
			q_prompts.append({"pos": w_anchor + off_y, "key": k_q, "txt": "轉弧", "dark": true})
		"tide_stones":
			var is_low := bool(st.get("tide_low", false))
			var t_cust := (lv.get("start_pos", Vector2(480.0, 440.0)) as Vector2) + Vector2(0.0, -48.0)
			var t_anchor := _resolve_law_anchor(lv, p_local, Vector2(480.0, 412.0), t_cust)
			q_prompts.append({"pos": t_anchor + off_y, "key": k_q, "txt": "退潮" if not is_low else "漲潮", "dark": true})
		"split_unite":
			var sp_on := bool(st.get("split_active", false))
			var s_cust := Vector2(480.0, clampf(p_local.y - 36.0, 92.0, 452.0))
			var s_anchor := _resolve_law_anchor(lv, p_local, Vector2(480.0, 290.0), s_cust)
			q_prompts.append({"pos": s_anchor + off_y, "key": k_q, "txt": "合一" if sp_on else "分身"})
		"wormhole_fold":
			var has_sun := bool(st.get("has_sun", false))
			var has_moon := bool(st.get("has_moon", false))
			var pr := float(lv.get("portal_radius", 32.0))
			if has_sun and has_moon:
				var recast: Dictionary = probe.get("recast_intent", {})
				if bool(recast.get("recast", false)):
					ArtifactDrawKit.draw_world_key_prompt(canvas, (recast["pos"] as Vector2) + off_y, k_q, LocKit.tr_text("新月環"), pal["gold"], pal["accent"], pal["ink"], time_sec, true, false, true)
					return
				if p_local.distance_to(st["portal_sun"] as Vector2) <= pr or p_local.distance_to(st["portal_moon"] as Vector2) <= pr:
					ArtifactDrawKit.draw_world_key_prompt(canvas, gp + Vector2(0.0, -14.0), k_q, LocKit.tr_text("折躍"), pal["gold"], pal["accent"], pal["ink"], time_sec, true, false, true)
					return
				var cast_re: Dictionary = probe.get("portal_cast", {})
				if bool(cast_re.get("valid", false)):
					ArtifactDrawKit.draw_world_key_prompt(canvas, (cast_re["pos"] as Vector2) + off_y, k_q, LocKit.tr_text("投月環"), pal["gold"], pal["accent"], pal["ink"], time_sec, true, false, true)
					return
			elif not has_sun:
				ArtifactDrawKit.draw_world_key_prompt(canvas, gp + Vector2(0.0, -14.0), k_sp, LocKit.tr_text("定陽環"), pal["gold"], pal["accent"], pal["ink"], time_sec, false, true, true)
				return
			elif has_sun and not has_moon:
				var cast: Dictionary = probe.get("portal_cast", {})
				if bool(cast.get("valid", false)):
					ArtifactDrawKit.draw_world_key_prompt(canvas, (cast["pos"] as Vector2) + off_y, k_q, LocKit.tr_text("投月環"), pal["gold"], pal["accent"], pal["ink"], time_sec, true, false, true)
			return

	var suppress_space := (mode == "yin_yang" and SpatialRules.point_in_any_rect(p_local, lv.get("thresholds", [])))
	var rx_p: String = str(lv.get("reaction", ""))
	if not suppress_space and rx_p == "push_monoliths":
		var f_p: Vector2 = st.get("facing", Vector2(0.0, -1.0))
		if f_p.length_squared() < 0.01:
			f_p = Vector2(0.0, -1.0)
		var push_dir := Vector2(signf(f_p.x), 0.0) if absf(f_p.x) >= absf(f_p.y) else Vector2(0.0, signf(f_p.y))
		var near_m: Dictionary = {}
		var best_md := 64.0
		for a_m in st.get("artifacts", []):
			if not bool(a_m.get("pushable", false)):
				continue
			var to_m := (a_m["pos"] as Vector2) - p_local
			var md := to_m.length()
			if md < best_md and md > 0.1 and to_m.normalized().dot(push_dir) > 0.35:
				best_md = md
				near_m = a_m
		if not near_m.is_empty():
			sp_prompt = {"pos": (near_m["pos"] as Vector2) + off_y, "key": k_sp, "txt": "推碑", "hi": true}
	elif not suppress_space and rx_p == "echo_anti_tide":
		var is_lt_p := bool(st.get("tide_low", false))
		sp_prompt = {"pos": gp + Vector2(0.0, -24.0), "key": k_sp, "txt": "漲潮" if is_lt_p else "退潮", "hi": true}
	elif not suppress_space:
		if carry_id == "":
			var best_art: Dictionary = probe.get("pickable_art", {})
			if not best_art.is_empty():
				var elev := _get_artifact_elevation(mode, best_art, vis_wu_blend)
				var art_g := (best_art["pos"] as Vector2) + off_y - Vector2(0.0, elev)
				if p_local.distance_to(best_art["pos"] as Vector2) > 48.0:
					var pulse_t := 0.58 + 0.30 * sin(time_sec * 4.5)
					var tether_c := Color(0.24, 0.58, 0.54, pulse_t)
					ObliqueDrawKit.draw_dashed_line(canvas, gp + Vector2(0.0, -14.0), art_g, tether_c, 2.0, 6.0)
					var d_sz := 4.4
					canvas.draw_colored_polygon(PackedVector2Array([
						art_g + Vector2(0.0, -d_sz), art_g + Vector2(d_sz, 0.0),
						art_g + Vector2(0.0, d_sz), art_g + Vector2(-d_sz, 0.0),
					]), Color(0.24, 0.62, 0.58, pulse_t + 0.12))
				var sp_anchor := art_g
				if mode == "well_sky" and (best_art["pos"] as Vector2).y > 406.0:
					sp_anchor = art_g + Vector2(0.0, 96.0)
				sp_prompt = {"pos": sp_anchor, "key": k_sp, "txt": "執起", "hi": true}
			else:
				var near_blocked: Dictionary = probe.get("nearest_blocked", {})
				if not near_blocked.is_empty():
					var elev_b := _get_artifact_elevation(mode, near_blocked, vis_wu_blend)
					var amb_a := 0.56 + 0.28 * sin(time_sec * 4.2)
					canvas.draw_arc(gp, 18.0, 0.0, TAU, 28, Color(0.86, 0.58, 0.20, amb_a), 2.2, true)
					canvas.draw_arc(gp, 24.0, 0.0, TAU, 32, Color(0.86, 0.58, 0.20, amb_a * 0.45), 1.3, true)
					var nb_pos := (near_blocked["pos"] as Vector2) + off_y - Vector2(0.0, elev_b)
					if mode == "winding_path":
						nb_pos += Vector2(36.0, 14.0)
					sp_prompt = {"pos": nb_pos, "key": "", "txt": "移步可執起", "hi": false}
				elif int(st.get("carry_uses", 0)) == 0 and mode != "yin_yang":
					var arts: Array = st.get("artifacts", [])
					if not arts.is_empty():
						var closest: Dictionary = arts[0]
						var best_d := 99999.0
						for a in arts:
							var d := p_local.distance_to(a["pos"] as Vector2)
							if d < best_d:
								best_d = d
								closest = a
						var elev_c := _get_artifact_elevation(mode, closest, vis_wu_blend)
						sp_prompt = {"pos": (closest["pos"] as Vector2) + off_y - Vector2(0.0, elev_c), "key": k_sp, "txt": "近身執起", "hi": true}
		else:
			var cart := SpatialRules.find_artifact(st, carry_id)
			if not cart.is_empty():
				var probe_valid := bool(probe.get("valid", false)) and str(probe.get("mode", "")) == mode
				var snap_info: Dictionary = probe.get("drop_snap", {}) if probe_valid else {}
				if snap_info.is_empty() or (snap_info.get("pos", Vector2.ZERO) as Vector2) == Vector2.ZERO:
					var st_fb := st.duplicate(false)
					st_fb["player_pos"] = p_local
					snap_info = SpatialRules.get_drop_snap_info(lv, st_fb)
				var dp_g := (snap_info["pos"] as Vector2) + off_y
				var is_snapped := bool(snap_info.get("snapped", false))
				var anchor := dp_g + Vector2(0.0, -16.0) if dp_g.distance_to(gp) < 18.0 else dp_g
				var drop_ok := bool(probe.get("drop_valid", true)) if probe_valid else SpatialRules.is_drop_preview_valid(lv, st)
				if is_snapped and drop_ok:
					var sp_r := 26.0 + sin(time_sec * 6.0) * 2.5
					canvas.draw_arc(dp_g, sp_r, 0.0, TAU, 32, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.88), 2.4, true)
					canvas.draw_circle(dp_g, 5.0, Color(1.0, 0.96, 0.82, 0.88))
				sp_prompt = {"pos": anchor, "key": k_sp if drop_ok else "", "txt": ("契合安放" if is_snapped else "安放") if drop_ok else "此處禁放", "hi": drop_ok}

	var is_night := (mode == "wormhole_fold")
	if not sp_prompt.is_empty():
		var sp_p: Vector2 = sp_prompt["pos"]
		var sp_loc := sp_p - off_y
		var b_lim: Rect2 = lv["bounds"]
		if _prompt_hits_solid_wall(lv, st, sp_loc) and sp_loc.y + 84.0 <= b_lim.end.y - 12.0:
			sp_p = Vector2(sp_p.x, sp_p.y + 84.0)
			sp_prompt["pos"] = sp_p
		elif absf(sp_p.x - gp.x) < 76.0 and sp_p.y >= gp.y - 8.0 and sp_p.y <= gp.y + 52.0:
			sp_p = Vector2(sp_p.x, minf(sp_p.y, gp.y - 18.0))
			sp_prompt["pos"] = sp_p
		for qp in q_prompts:
			var qp_p: Vector2 = qp["pos"]
			if absf(qp_p.x - sp_p.x) < 142.0 and absf(qp_p.y - sp_p.y) < 38.0:
				qp["pos"] = Vector2(qp_p.x, minf(qp_p.y, sp_p.y) - 40.0)
		ArtifactDrawKit.draw_world_key_prompt(canvas, sp_p, str(sp_prompt["key"]), LocKit.tr_text(str(sp_prompt["txt"])), pal["gold"], pal["accent"], pal["ink"], time_sec, false, bool(sp_prompt.get("hi", true)), is_night)

	for qp in q_prompts:
		ArtifactDrawKit.draw_world_key_prompt(canvas, qp["pos"] as Vector2, str(qp["key"]), LocKit.tr_text(str(qp["txt"])), pal["gold"], pal["accent"], pal["ink"], time_sec, true, false, is_night)
