class_name SpatialRulesReactions
extends RefCounted
## 第二幕＆第三幕（Ch11–Ch30）引擎級跨法則化學反應與新空間結構模組
## 涵蓋：鏡中井、反極性分身、香鼎鎮浮筏、井圈喚曲徑、陽光穿星門、太極反轉山岩、可旋轉中庭石盤、異步潮汐分身、可推動稜鏡石碑

static func init_reaction_state(level: Dictionary, state: Dictionary) -> void:
	state["turntable_rot"] = 0
	var rx: String = str(level.get("reaction", ""))
	if rx == "push_monoliths" or rx == "echo_anti_tide" or rx == "echo_yin_yang":
		state["goal_unlocked"] = false


## 順時針旋轉向量 90° * steps（供可旋轉中庭石盤 O(1) 座標變換）
static func rotate_cw_90(v: Vector2, steps: int) -> Vector2:
	var s := posmod(steps, 4)
	match s:
		1: return Vector2(-v.y, v.x)
		2: return Vector2(-v.x, -v.y)
		3: return Vector2(v.y, -v.x)
		_: return v


## 1. 鏡中井（mirror_well）：井心玉樞同時在實岸與鏡像對岸投射雙重井圈光場
static func is_point_in_mirror_well(level: Dictionary, state: Dictionary, p: Vector2) -> bool:
	var w_center := SpatialRules.get_well_center(state)
	var wr := SpatialRules.get_well_radius(state)
	var wr_sq := wr * wr
	if p.distance_squared_to(w_center) <= wr_sq:
		return true
	var axis: String = str(state.get("mirror_axis", "horizontal"))
	var ref_c := SpatialRules.reflect_point(w_center, axis)
	return p.distance_squared_to(ref_c) <= wr_sq


## 2. 香鼎鎮浮筏（weighted_raft）：安放香鼎於浮筏上時，該浮筏於退潮時亦保持浮起不沉
static func is_raft_weighted(state: Dictionary, raft_rect: Rect2) -> bool:
	var cid: String = str(state.get("carrying_id", ""))
	for a in state.get("artifacts", []):
		var aid: String = str(a["id"])
		if aid == cid:
			continue
		if aid.begins_with("censer") or str(a.get("kind", "")) == "censer":
			if raft_rect.grow(8.0).has_point(a["pos"] as Vector2):
				return true
	return false


## 3. 井圈喚曲徑（well_pylons）：曲徑轉樞柱須有至少一端落於井圈光場內方能通電連線
static func is_curve_powered_by_well(state: Dictionary, p0: Vector2, p2: Vector2) -> bool:
	var wc := SpatialRules.get_well_center(state)
	var wr := SpatialRules.get_well_radius(state) + 28.0
	var wr_sq := wr * wr
	return p0.distance_squared_to(wc) <= wr_sq or p2.distance_squared_to(wc) <= wr_sq


## 4. 陽光穿星門（sun_portal）：陽環置於向陽南庭且未被青葉遮蔽時，月環於幽暗北庭化為新日照亮金陽橋
static func is_sun_portal_radiating(level: Dictionary, state: Dictionary) -> bool:
	if not bool(state.get("has_sun", false)) or not bool(state.get("has_moon", false)):
		return false
	var psun: Vector2 = state["portal_sun"]
	if level.has("shaded_zone") and (level["shaded_zone"] as Rect2).has_point(psun):
		return false
	if SpatialRulesExt.is_point_in_leaf_shadow(state, psun):
		return false
	return true


static func is_point_lit_by_sun_portal(level: Dictionary, state: Dictionary, p: Vector2) -> bool:
	if not is_sun_portal_radiating(level, state):
		return false
	var pmoon: Vector2 = state["portal_moon"]
	var r := float(level.get("sun_portal_radius", 168.0))
	return p.distance_squared_to(pmoon) <= r * r


## 5. 可旋轉中庭石盤（turntable）：判斷某點於當前旋轉角下是否位於盤面實體地板或盤面牆壁
static func eval_turntable_point(level: Dictionary, state: Dictionary, p: Vector2) -> int:
	# 回傳值：0 = 不在轉盤範圍 | 1 = 轉盤可步行橋臂 | -1 = 轉盤隔牆阻擋
	if not level.has("turntable"):
		return 0
	var tt: Dictionary = level["turntable"]
	var center: Vector2 = tt["center"]
	var radius: float = float(tt.get("radius", 124.0))
	var rel := p - center
	if rel.length_squared() > radius * radius:
		return 0
	var rot := int(state.get("turntable_rot", 0))
	var local_rel := rotate_cw_90(rel, -rot)
	for wr in tt.get("walls", []):
		if (wr as Rect2).has_point(local_rel):
			return -1
	for fr in tt.get("floors", []):
		if (fr as Rect2).has_point(local_rel):
			return 1
	return 0


static func rotate_turntable_90(level: Dictionary, state: Dictionary) -> Dictionary:
	if not level.has("turntable"):
		return {"ok": false, "msg": "本境無可旋轉石盤。"}
	var tt: Dictionary = level["turntable"]
	var center: Vector2 = tt["center"]
	var radius: float = float(tt.get("radius", 124.0))
	var prev_rot := int(state.get("turntable_rot", 0))
	var next_rot := (prev_rot + 1) % 4
	# 旋轉盤上所有已放置古器（未手持者）
	var cid: String = str(state.get("carrying_id", ""))
	var saved_pos: Array[Vector2] = []
	var arts: Array = state.get("artifacts", [])
	for a in arts:
		saved_pos.append(a["pos"] as Vector2)
	state["turntable_rot"] = next_rot
	for i in range(arts.size()):
		var a: Dictionary = arts[i]
		if str(a["id"]) == cid:
			continue
		var ap: Vector2 = a["pos"]
		if ap.distance_to(center) <= radius + 4.0:
			a["pos"] = center + rotate_cw_90(ap - center, 1)
	# 若玩家正立於轉盤上，亦隨石盤同步旋轉（防止卡牆！）
	var p_old: Vector2 = state["player_pos"]
	var p_new := p_old
	if p_old.distance_to(center) <= radius + 2.0:
		p_new = center + rotate_cw_90(p_old - center, 1)
	state["player_pos"] = p_new
	if not SpatialRules.is_body_valid(level, state, p_new):
		# 回滾防卡死
		state["turntable_rot"] = prev_rot
		state["player_pos"] = p_old
		for i in range(arts.size()):
			arts[i]["pos"] = saved_pos[i]
		return {"ok": false, "msg": "轉盤旋轉後將與石牆重疊，請先移步再轉。"}
	state["q_uses"] = int(state.get("q_uses", 0)) + 1
	state["actions"] = int(state.get("actions", 0)) + 1
	return {"ok": true, "msg": "中庭石盤順時針旋動 90°。"}


## 6. 反極性分身（echo_yin_yang）與 7. 異步潮汐分身（echo_anti_tide）之分身專屬步行判定
static func is_echo_reaction_walkable(level: Dictionary, state: Dictionary, p: Vector2, is_echo: bool) -> bool:
	var rx: String = str(level.get("reaction", ""))
	if rx == "echo_yin_yang":
		if not SpatialRules.point_in_any_rect(p, level.get("floors", [])):
			return false
		if SpatialRules.point_in_any_rect(p, level.get("thresholds", [])):
			return true
		var is_wu := SpatialRules.point_in_any_rect(p, level.get("wu_rects", []))
		var pol: String = str(state.get("polarity", "you"))
		# 分身與真身永遠處於相反極性！
		if is_echo:
			pol = "wu" if pol == "you" else "you"
		return is_wu if pol == "wu" else (not is_wu)
	if rx == "echo_anti_tide":
		if SpatialRules.point_in_any_rect(p, level.get("floors", [])):
			return true
		var low := bool(state.get("tide_low", false))
		# 分身與真身永遠處於相反潮汐相！
		if is_echo:
			low = not low
		if low:
			return SpatialRules.point_in_any_rect(p, level.get("low_tide_floors", []))
		return SpatialRules.point_in_any_rect(p, level.get("high_tide_rafts", []))
	return true


## 8. 可推動稜鏡石碑（push_monoliths）：貼身朝面朝方向推動 48px，倒影碑同步鏡像滑動
static func try_push_monolith(level: Dictionary, state: Dictionary) -> Dictionary:
	var ppos: Vector2 = state["player_pos"]
	var facing: Vector2 = (state.get("facing", Vector2(0.0, -1.0)) as Vector2).normalized()
	if facing.length_squared() < 0.01:
		facing = Vector2(0.0, -1.0)
	# 吸附至四正向（上下左右）確保精準推碑手感
	var push_dir := Vector2(signf(facing.x), 0.0) if absf(facing.x) >= absf(facing.y) else Vector2(0.0, signf(facing.y))
	var step_dist := float(level.get("push_step", 48.0))
	var best_idx := -1
	var best_d := 64.0
	var arts: Array = state.get("artifacts", [])
	for i in range(arts.size()):
		var a: Dictionary = arts[i]
		if not bool(a.get("pushable", false)):
			continue
		var ap: Vector2 = a["pos"]
		var to_a := ap - ppos
		var d := to_a.length()
		if d < best_d and to_a.normalized().dot(push_dir) > 0.35:
			best_d = d
			best_idx = i
	if best_idx < 0:
		return {"ok": false, "msg": "請面向稜鏡石碑貼近後再按 Space 推動。"}
	var mono: Dictionary = arts[best_idx]
	var old_pos: Vector2 = mono["pos"]
	var target: Vector2 = old_pos + push_dir * step_dist
	var mid_p: Vector2 = (old_pos + target) * 0.5
	var floors_m: Array = level.get("floors", [])
	# 保留四向 16px 邊距並檢核路徑中點，杜絕推至崖邊死角或穿透薄隙
	var target_safe := SpatialRules.point_in_any_rect(mid_p, floors_m)
	if target_safe:
		for mo in [Vector2.ZERO, Vector2(16.0, 0.0), Vector2(-16.0, 0.0), Vector2(0.0, 16.0), Vector2(0.0, -16.0)]:
			if not SpatialRules.point_in_any_rect(target + mo, floors_m):
				target_safe = false
				break
	if not target_safe:
		return {"ok": false, "msg": "前方已無石台可承托石碑。", "blocked_pos": target}
	for pil in level.get("pillars", []):
		var pil_g: Rect2 = (pil as Rect2).grow(12.0)
		if pil_g.has_point(target) or pil_g.has_point(mid_p):
			return {"ok": false, "msg": "前方墨柱阻擋，無法推動石碑。", "blocked_pos": target}
	for j in range(arts.size()):
		if j == best_idx:
			continue
		if (arts[j]["pos"] as Vector2).distance_to(target) < 34.0:
			return {"ok": false, "msg": "前方已有另一座器物阻擋。", "blocked_pos": target}
	mono["pos"] = target
	state["actions"] = int(state.get("actions", 0)) + 1
	state["carry_uses"] = int(state.get("carry_uses", 0)) + 1
	return {"ok": true, "msg": "已推動稜鏡石碑，水中倒影隨之滑移。", "dropped_pos": target, "pushed": true, "pushed_id": str(mono["id"]), "pushed_from": old_pos}


## 檢查所有陣眼是否被實碑或鏡像倒影碑（或真身／分身）完全覆蓋
static func are_mirror_plates_satisfied(level: Dictionary, state: Dictionary) -> bool:
	var plates: Array = level.get("plates", [])
	if plates.is_empty():
		return true
	var pr := float(level.get("plate_radius", 34.0))
	var axis: String = str(state.get("mirror_axis", "horizontal"))
	var cid: String = str(state.get("carrying_id", ""))
	for pl in plates:
		var pl_v: Vector2 = pl
		var hit := false
		for a in state.get("artifacts", []):
			if str(a["id"]) == cid:
				continue
			var ap: Vector2 = a["pos"]
			if ap.distance_to(pl_v) <= pr or SpatialRules.reflect_point(ap, axis).distance_to(pl_v) <= pr:
				hit = true
				break
		if not hit:
			return false
	return true
