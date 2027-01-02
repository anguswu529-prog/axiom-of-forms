class_name SpatialRules
extends RefCounted
## 連續 2D 開放庭院空間規則引擎（支援單章局部規則＋四境無縫連通雲橋全域世界模擬）

const WORLD_H := 560.0
const PLAYER_R := 11.0
const REACH_RADIUS := 152.0
const MIRROR_CENTER := Vector2(480.0, 280.0)
const BODY_R := 8.58 # PLAYER_R * 0.78

enum ModeId {
	UNKNOWN = 0,
	FANG_YUAN = 1,
	WELL_SKY = 2,
	MIRROR_MOON = 3,
	YIN_YANG = 4,
	LEAF_BLIND = 5,
	WINDING_PATH = 6,
	TIDE_STONES = 7,
	SPLIT_UNITE = 8,
	WORMHOLE_FOLD = 9,
	GRAND_SYNTHESIS = 10,
}

static func mode_to_id(mode: String) -> int:
	match mode:
		"fang_yuan": return ModeId.FANG_YUAN
		"well_sky": return ModeId.WELL_SKY
		"mirror_moon": return ModeId.MIRROR_MOON
		"yin_yang": return ModeId.YIN_YANG
		"leaf_blind": return ModeId.LEAF_BLIND
		"winding_path": return ModeId.WINDING_PATH
		"tide_stones": return ModeId.TIDE_STONES
		"split_unite": return ModeId.SPLIT_UNITE
		"wormhole_fold": return ModeId.WORMHOLE_FOLD
		"grand_synthesis": return ModeId.GRAND_SYNTHESIS
		_: return ModeId.UNKNOWN
const BODY_OFFSETS: Array[Vector2] = [
	Vector2(0.0, 0.0),
	Vector2(8.58, 0.0),
	Vector2(6.066976, 6.066976),
	Vector2(0.0, 8.58),
	Vector2(-6.066976, 6.066976),
	Vector2(-8.58, 0.0),
	Vector2(-6.066976, -6.066976),
	Vector2(0.0, -8.58),
	Vector2(6.066976, -6.066976),
]

const GRID_CELL := 8.0
const GRID_W := 120
const GRID_H := 70
const G_FLOOR_IN := 1
const G_FLOOR_OUT := 2
const G_NO_OBS := 4
const G_NO_WALL := 8
static var _static_grid_cache: Dictionary = {} # cid (1..30) -> PackedByteArray (8.4KB L1)


static func _get_static_grid(level: Dictionary) -> PackedByteArray:
	var cid: int = int(level.get("id", -1))
	if cid < 1 or cid > 30:
		return PackedByteArray()
	if _static_grid_cache.has(cid):
		return _static_grid_cache[cid] as PackedByteArray
	var grid := PackedByteArray()
	grid.resize(GRID_W * GRID_H)
	var floors: Array = level.get("floors", [])
	var pillars: Array = level.get("pillars", [])
	var trees: Array = level.get("trees", [])
	var walls: Array = level.get("walls", [])
	for gy in range(GRID_H):
		var cy := float(gy) * GRID_CELL
		var row_off := gy * GRID_W
		for gx in range(GRID_W):
			var cx := float(gx) * GRID_CELL
			var cell_r := Rect2(cx, cy, GRID_CELL, GRID_CELL)
			var flags := G_NO_OBS | G_NO_WALL
			# 1. Floors 3-state (strictly inside / strictly outside / boundary)
			var all_in := false
			var any_hit := false
			for fr in floors:
				var f_r: Rect2 = fr
				if f_r.intersects(cell_r, true):
					any_hit = true
					if f_r.position.x <= cx and f_r.position.y <= cy and f_r.end.x >= cx + GRID_CELL and f_r.end.y >= cy + GRID_CELL:
						all_in = true
						break
			if all_in:
				flags |= G_FLOOR_IN
			elif not any_hit:
				flags |= G_FLOOR_OUT
			# 2. Pillars & Trees (radius 7px)
			var obs_hit := false
			for pr in pillars:
				if (pr as Rect2).intersects(cell_r, true):
					obs_hit = true
					break
			if not obs_hit:
				var cell_exp := cell_r.grow(7.5)
				for tr in trees:
					if cell_exp.has_point(tr["pos"] as Vector2):
						obs_hit = true
						break
			if obs_hit:
				flags &= ~G_NO_OBS
			# 3. Dual-law / well walls
			for w in walls:
				if (w["rect"] as Rect2).intersects(cell_r, true):
					flags &= ~G_NO_WALL
					break
			grid[row_off + gx] = flags
	_static_grid_cache[cid] = grid
	return grid


static func create_initial_state(level: Dictionary) -> Dictionary:
	var artifacts: Array = []
	for a in level.get("artifacts", []):
		artifacts.append((a as Dictionary).duplicate(true))
	var st := {
		"player_pos": (level["start_pos"] as Vector2),
		"facing": Vector2(0.0, -1.0),
		"carrying_id": "",
		"artifacts": artifacts,
		"well_wide": false,
		"mirror_axis": "horizontal",
		"polarity": "you",
		"ju_rotated": false,
		"actions": 0,
		"carry_uses": 0,
		"q_uses": 0,
		"cleared": false,
		"goal_unlocked": str(level["mode"]) != "fang_yuan",
	}
	SpatialRulesExt.init_extra_state(level, st)
	return st


## 建立貫通全部四境＋終章登高台之無縫全域狀態
static func create_seamless_world_state(levels: Array[Dictionary]) -> Dictionary:
	var chapters: Dictionary = {}
	for lv in levels:
		var cid: int = int(lv["id"])
		chapters[cid] = create_initial_state(lv)
	var start_local: Vector2 = levels[0]["start_pos"]
	var start_global := Vector2(start_local.x, start_local.y + float(levels[0]["base_y"]))
	return {
		"player_pos": start_global,
		"facing": Vector2(0.0, -1.0),
		"active_chapter": 1,
		"chapters": chapters,
		"summit_reached": false,
		"total_actions": 0,
	}


static func to_local(global_pos: Vector2, level: Dictionary) -> Vector2:
	return Vector2(global_pos.x, global_pos.y - float(level["base_y"]))


static func to_global(local_pos: Vector2, level: Dictionary) -> Vector2:
	return Vector2(local_pos.x, local_pos.y + float(level["base_y"]))


static func find_artifact(state: Dictionary, aid: String) -> Dictionary:
	for a in state["artifacts"]:
		if str(a["id"]) == aid:
			return a
	return {}


static func get_well_radius(state: Dictionary) -> float:
	return 156.0 if bool(state.get("well_wide", true)) else 76.0


static func get_well_center(state: Dictionary) -> Vector2:
	var orb := find_artifact(state, "well_orb")
	if orb.is_empty():
		return Vector2(-9999.0, -9999.0)
	if str(state.get("carrying_id", "")) == "well_orb":
		return state["player_pos"]
	return orb["pos"]


static func point_in_rotated_square(p: Vector2, center: Vector2, half_size: float, rot_rad: float) -> bool:
	var d := p - center
	var c := cos(-rot_rad)
	var s := sin(-rot_rad)
	var lx := d.x * c - d.y * s
	var ly := d.x * s + d.y * c
	return absf(lx) <= half_size and absf(ly) <= half_size


static func point_in_any_rect(p: Vector2, rects: Array) -> bool:
	for r in rects:
		if (r as Rect2).has_point(p):
			return true
	return false


static func reflect_point(p: Vector2, axis: String) -> Vector2:
	if axis == "horizontal":
		return Vector2(p.x, MIRROR_CENTER.y * 2.0 - p.y)
	return Vector2(MIRROR_CENTER.x * 2.0 - p.x, p.y)


static func reflect_rect(r: Rect2, axis: String) -> Rect2:
	if axis == "horizontal":
		var ny := MIRROR_CENTER.y * 2.0 - (r.position.y + r.size.y)
		return Rect2(Vector2(r.position.x, ny), r.size)
	var nx := MIRROR_CENTER.x * 2.0 - (r.position.x + r.size.x)
	return Rect2(Vector2(nx, r.position.y), r.size)


## 單章局部座標單點通行判定（含 8.4KB L1 三態位元格網 $O(1)$ 快速剔除與石柱／樹幹防穿模碰撞）
static func is_point_walkable(level: Dictionary, state: Dictionary, p: Vector2, ignore_artifact_id: String = "") -> bool:
	var bounds: Rect2 = level["bounds"]
	if not bounds.has_point(p):
		return false
	var cell_flags := 0
	var grid := _get_static_grid(level)
	if not grid.is_empty():
		var gx := int(p.x * 0.125)
		var gy := int(p.y * 0.125)
		if gx >= 0 and gx < GRID_W and gy >= 0 and gy < GRID_H:
			cell_flags = grid[gy * GRID_W + gx]
	if (cell_flags & G_NO_OBS) == 0:
		for pillar in level.get("pillars", []):
			if (pillar as Rect2).has_point(p):
				return false
		for tr in level.get("trees", []):
			var tpos: Vector2 = tr["pos"]
			if p.distance_squared_to(tpos) <= 49.0:
				return false

	if level.has("turntable"):
		var tt_v := SpatialRulesReactions.eval_turntable_point(level, state, p)
		if tt_v == -1:
			return false
		if tt_v == 1:
			if (cell_flags & G_NO_WALL) == 0 and level.has("dual_law") and _dual_law_blocks(level, state, p):
				return false
			return true
	var mid: int = int(level.get("mode_id", -1))
	if mid < 0:
		mid = mode_to_id(str(level["mode"]))
	var ok := false
	match mid:
		ModeId.FANG_YUAN:
			ok = ((cell_flags & G_FLOOR_IN) != 0) or _walkable_fang_yuan(level, state, p, ignore_artifact_id)
		ModeId.WELL_SKY:
			ok = ((cell_flags & G_FLOOR_OUT) == 0) and _walkable_well_sky(level, state, p)
		ModeId.MIRROR_MOON:
			ok = ((cell_flags & G_FLOOR_IN) != 0) or _walkable_mirror_moon(level, state, p, ignore_artifact_id)
		ModeId.YIN_YANG:
			ok = _walkable_yin_yang(level, state, p, ignore_artifact_id)
		ModeId.LEAF_BLIND, ModeId.WINDING_PATH, ModeId.TIDE_STONES, ModeId.SPLIT_UNITE, ModeId.WORMHOLE_FOLD, ModeId.GRAND_SYNTHESIS:
			ok = SpatialRulesExt.is_point_walkable_ext(level, state, p, ignore_artifact_id)
		_:
			ok = ((cell_flags & G_FLOOR_IN) != 0) or (((cell_flags & G_FLOOR_OUT) == 0) and point_in_any_rect(p, level.get("floors", [])))
	if not ok:
		return false
	if (cell_flags & G_NO_WALL) == 0 and level.has("dual_law") and _dual_law_blocks(level, state, p):
		return false
	return true


## 引擎級跨法則耦合約束（雙法則同時於同一庭院生效，例如：方圓×坐井、鏡月×坐井、曲徑×坐井、星海×坐井）
static func _dual_law_blocks(level: Dictionary, state: Dictionary, p: Vector2) -> bool:
	var dl: String = str(level.get("dual_law", ""))
	if dl != "well_walls" and dl != "mirror_well":
		return false
	var walls: Array = level.get("walls", [])
	if walls.is_empty():
		return false
	var use_mirror := (dl == "mirror_well") or (str(level.get("reaction", "")) == "mirror_well")
	var w_checked := false
	var w_center := Vector2.ZERO
	var w_rad_sq := 0.0
	for w in walls:
		var r: Rect2 = w["rect"]
		if r.has_point(p):
			var wtype: String = str(w["wall_type"])
			if wtype == "solid":
				return true
			var in_well := false
			if use_mirror:
				in_well = SpatialRulesReactions.is_point_in_mirror_well(level, state, p)
			else:
				if not w_checked:
					w_center = get_well_center(state)
					var wr := get_well_radius(state)
					w_rad_sq = wr * wr
					w_checked = true
				in_well = p.distance_squared_to(w_center) <= w_rad_sq
			if wtype == "terracotta" and not in_well:
				return true
			if wtype == "indigo" and in_well:
				return true
	return false


static func _walkable_fang_yuan(level: Dictionary, state: Dictionary, p: Vector2, ignore_id: String) -> bool:
	if point_in_any_rect(p, level.get("floors", [])):
		return true
	var cid: String = str(state.get("carrying_id", ""))
	for a in state["artifacts"]:
		var aid: String = str(a["id"])
		if aid == cid or aid == ignore_id:
			continue
		var center: Vector2 = a["pos"]
		if str(a["shape"]) == "circle":
			if p.distance_to(center) <= float(a["radius"]):
				return true
		elif str(a["shape"]) == "square":
			var rot := PI * 0.25 if bool(state.get("ju_rotated", false)) else 0.0
			if point_in_rotated_square(p, center, float(a["half_size"]), rot):
				return true
	return false


static func _walkable_well_sky(level: Dictionary, state: Dictionary, p: Vector2) -> bool:
	if not point_in_any_rect(p, level.get("floors", [])):
		return false
	# 第貳章通關或復位保橋後：北側中軸大道（x: 432..528, y: 40..176）重牆沉降退散，直通北門雲橋（僅限官方第貳章！）
	if (bool(state.get("cleared", false)) or bool(state.get("bridge_preserved", false))) and int(level.get("id", 2)) in [2, 12]:
		if Rect2(432.0, 40.0, 96.0, 146.0).has_point(p):
			return true

	var walls: Array = level.get("walls", [])
	if walls.is_empty():
		return true
	var w_checked := false
	var w_center := Vector2.ZERO
	var w_rad_sq := 0.0
	for w in walls:
		var r: Rect2 = w["rect"]
		if r.has_point(p):
			var wtype: String = str(w["wall_type"])
			if wtype == "solid":
				return false
			if not w_checked:
				w_center = get_well_center(state)
				var wr := get_well_radius(state)
				w_rad_sq = wr * wr
				w_checked = true
			var in_well := p.distance_squared_to(w_center) <= w_rad_sq
			if wtype == "terracotta" and not in_well:
				return false
			if wtype == "indigo" and in_well:
				return false
	return true


static func _walkable_mirror_moon(level: Dictionary, state: Dictionary, p: Vector2, ignore_id: String) -> bool:
	if str(level.get("reaction", "")) == "push_monoliths" and level.has("gate_rect"):
		if not bool(state.get("gate_open", false)) and (level["gate_rect"] as Rect2).has_point(p):
			return false
	var axis: String = str(state.get("mirror_axis", "horizontal"))
	var rp := reflect_point(p, axis)

	# 雙面代價「鏡阻墨柱」：對岸墨柱之水月倒影亦成阻擋幻柱，須藉切軸避開倒影阻路
	for pil in level.get("pillars", []):
		if (pil as Rect2).has_point(rp):
			return false

	if point_in_any_rect(p, level.get("floors", [])):
		return true
	if point_in_any_rect(rp, level.get("floors", [])):
		return true

	var cid: String = str(state.get("carrying_id", ""))
	for a in state["artifacts"]:
		var aid: String = str(a["id"])
		if aid == cid or aid == ignore_id:
			continue
		var hs := float(a.get("half_size", 62.0))
		var c: Vector2 = a["pos"]
		if (absf(p.x - c.x) <= hs and absf(p.y - c.y) <= hs) or (absf(rp.x - c.x) <= hs and absf(rp.y - c.y) <= hs):
			return true
	return false


static func _walkable_yin_yang(level: Dictionary, state: Dictionary, p: Vector2, ignore_id: String) -> bool:
	if point_in_any_rect(p, level.get("thresholds", [])):
		return true
	var is_wu := point_in_any_rect(p, level.get("wu_rects", []))
	var cid: String = str(state.get("carrying_id", ""))
	for a in state["artifacts"]:
		var aid: String = str(a["id"])
		if aid == cid or aid == ignore_id:
			continue
		var hs := float(a.get("half_size", 54.0))
		var c: Vector2 = a["pos"]
		if absf(p.x - c.x) <= hs and absf(p.y - c.y) <= hs:
			is_wu = str(a.get("stamp", "wu")) == "wu"
	var pol: String = str(state.get("polarity", "you"))
	return is_wu if pol == "wu" else (not is_wu)


static func is_body_valid(level: Dictionary, state: Dictionary, pos: Vector2, ignore_artifact_id: String = "") -> bool:
	var mode: String = str(level["mode"])
	if mode == "split_unite":
		return SpatialRulesExt.is_split_body_valid_fast(level, state, pos)
	if mode == "grand_synthesis" and not level.has("turntable"):
		return SpatialRulesExt.is_grand_synthesis_body_valid_fast(level, state, pos, ignore_artifact_id)
	for off in BODY_OFFSETS:
		if not is_point_walkable(level, state, pos + off, ignore_artifact_id):
			return false
	return true


## 無縫全域世界單點通行判定（真 O(1) 串流最佳化：僅檢查常駐視窗至多 3 境與其直接相接雲橋，徹底消除每點 100 次全橋掃描！）
static func is_global_point_walkable(resident_levels: Array[Dictionary], wstate: Dictionary, gp: Vector2) -> bool:
	var chapters: Dictionary = wstate["chapters"]
	var cleared_map: Dictionary = wstate.get("cleared_map", {})
	var bridges := CourtyardLevels.get_seamless_bridges()
	var br_count := bridges.size()

	# 0. 僅檢查常駐章節對應之牌坊石柱基座（O(3) 取代 O(50)）
	for lv_p in resident_levels:
		var cid_p: int = int(lv_p["id"])
		var bidx_p := cid_p - 1
		if bidx_p >= 0 and bidx_p < br_count:
			var ap: Vector2 = bridges[bidx_p]["arch_pos"]
			if gp.y >= ap.y - 6.0 and gp.y <= ap.y + 8.0:
				if (gp.x >= ap.x - 56.0 and gp.x <= ap.x - 42.0) or (gp.x >= ap.x + 42.0 and gp.x <= ap.x + 56.0):
					return false

	# 1. 僅檢查視窗內已常駐之境域（至多 3 境）
	for lv in resident_levels:
		var cid: int = int(lv["id"])
		if not chapters.has(cid):
			continue
		var lp := to_local(gp, lv)
		var b: Rect2 = lv["bounds"]
		if b.has_point(lp):
			if is_point_walkable(lv, chapters[cid], lp):
				return true

	# 2. 僅檢查與常駐章節直接相接之雲橋（cid - 1 與 cid - 2，O(3) 取代 O(50)）
	var bridge_map: Dictionary = wstate.get("bridge_unlocked_map", {})
	for lv_b in resident_levels:
		var cid_b: int = int(lv_b["id"])
		for off_b in [cid_b - 1, cid_b - 2]:
			if off_b < 0 or off_b >= br_count:
				continue
			var br: Dictionary = bridges[off_b]
			var from_id: int = int(br["from_chapter"])
			var is_from_cleared := bool(cleared_map.get(from_id, false)) or bool(bridge_map.get(from_id, false))
			if not is_from_cleared and chapters.has(from_id):
				is_from_cleared = bool((chapters[from_id] as Dictionary).get("cleared", false))
			if is_from_cleared:
				for rr in br["rects"]:
					if _inset_bridge_walk_rect(rr as Rect2).has_point(gp):
						return true

	# 3. 終章雲頂登高台（僅於最後一章常駐且通關後啟用）
	var last_cid := GameState.TOTAL_CHAPTERS
	var last_cleared := bool(cleared_map.get(last_cid, false)) or bool(bridge_map.get(last_cid, false))
	if not last_cleared and chapters.has(last_cid):
		last_cleared = bool((chapters[last_cid] as Dictionary).get("cleared", false))
	if last_cleared and CourtyardLevels.SUMMIT_RECT.has_point(gp):
		return true

	return false


## 計算連境雲橋之內縮防欄干穿模通行區（僅對外側有石欄干之邊內縮 9px，接境端點與轉角交會口維持全寬連通）
static func _inset_bridge_walk_rect(r: Rect2) -> Rect2:
	var pad := 9.0
	if r.size.y >= r.size.x:
		# 縱向橋段：左右皆為欄干邊，南北兩端銜接庭院或轉角不內縮
		return Rect2(r.position.x + pad, r.position.y, r.size.x - pad * 2.0, r.size.y)
	# 橫向轉折橋段：上下與左右外側皆內縮 9px（轉角仍與縱向橋段完美重疊連通）
	return Rect2(r.position.x + pad, r.position.y + pad, r.size.x - pad * 2.0, r.size.y - pad * 2.0)


static func is_global_body_valid(resident_levels: Array[Dictionary], wstate: Dictionary, gp: Vector2) -> bool:
	for off in BODY_OFFSETS:
		if not is_global_point_walkable(resident_levels, wstate, gp + off):
			return false
	return true


## 檢查目標候選位置是否合法（於 split_unite 模式下同步以候選位置評估感應樞／共鳴台，杜絕跨出開關瞬間內門夾死行者）
static func _is_body_valid_at_candidate(level: Dictionary, state: Dictionary, cand: Vector2) -> bool:
	if str(level.get("mode", "")) == "split_unite":
		var saved_p: Vector2 = state["player_pos"]
		state["player_pos"] = cand
		var ok := is_body_valid(level, state, cand)
		state["player_pos"] = saved_p
		return ok
	return is_body_valid(level, state, cand)


static func _is_global_body_valid_at_candidate(levels: Array[Dictionary], wstate: Dictionary, gp: Vector2) -> bool:
	var chapters: Dictionary = wstate["chapters"]
	var saved_cid := -1
	var saved_p := Vector2.ZERO
	for lv in levels:
		if str(lv.get("mode", "")) == "split_unite":
			var cid: int = int(lv["id"])
			if chapters.has(cid):
				var lp := to_local(gp, lv)
				if (lv["bounds"] as Rect2).has_point(lp):
					saved_cid = cid
					saved_p = (chapters[cid] as Dictionary)["player_pos"]
					(chapters[cid] as Dictionary)["player_pos"] = lp
					break
	var ok := is_global_body_valid(levels, wstate, gp)
	if saved_cid != -1 and chapters.has(saved_cid):
		(chapters[saved_cid] as Dictionary)["player_pos"] = saved_p
	return ok


## 緊急安全退讓搜尋（收斂半徑 <= 14px 並驗中繼點，嚴防沿推牆方向瞬移穿過 16-20px 薄牆）
static func find_safe_nudge_pos(level: Dictionary, state: Dictionary, p: Vector2, max_radius: float = 14.0, pref_dir: Vector2 = Vector2.ZERO, require_rect: Rect2 = Rect2()) -> Dictionary:
	if _is_body_valid_at_candidate(level, state, p) and (require_rect.size == Vector2.ZERO or require_rect.has_point(p)):
		return {"ok": true, "pos": p}
	var cap_r := minf(max_radius, 14.0)
	var base_ang := pref_dir.angle() if pref_dir.length_squared() > 0.01 else 0.0
	for dist in [2.5, 5.0, 8.0, 11.0, 14.0]:
		if float(dist) > cap_r:
			break
		for i in range(16):
			var step_i := (i + 1) / 2
			var sgn := 1.0 if (i % 2 == 0) else -1.0
			var ang := base_ang + sgn * float(step_i) * (TAU / 16.0)
			var cand := p + Vector2(cos(ang), sin(ang)) * float(dist)
			if require_rect.size != Vector2.ZERO and not require_rect.has_point(cand):
				continue
			if not _is_body_valid_at_candidate(level, state, cand):
				continue
			# 中繼點防穿牆：若距離 > 6px，確保路徑三分之二處亦為可通行點，絕不跳越薄牆
			if float(dist) > 6.0 and not is_point_walkable(level, state, p.lerp(cand, 0.55)):
				continue
			return {"ok": true, "pos": cand}
	return {"ok": false, "pos": p}


static func _find_global_escape_pos(levels: Array[Dictionary], wstate: Dictionary, gp: Vector2, pref_dir: Vector2) -> Dictionary:
	if _is_global_body_valid_at_candidate(levels, wstate, gp):
		return {"ok": true, "pos": gp}
	var base_ang := pref_dir.angle() if pref_dir.length_squared() > 0.01 else 0.0
	for dist in [2.5, 5.0, 8.0, 11.0, 14.0]:
		for i in range(16):
			var step_i := (i + 1) / 2
			var sgn := 1.0 if (i % 2 == 0) else -1.0
			var ang := base_ang + sgn * float(step_i) * (TAU / 16.0)
			var cand := gp + Vector2(cos(ang), sin(ang)) * float(dist)
			if not _is_global_body_valid_at_candidate(levels, wstate, cand):
				continue
			if float(dist) > 6.0 and not is_global_point_walkable(levels, wstate, gp.lerp(cand, 0.55)):
				continue
			return {"ok": true, "pos": cand}
	return {"ok": false, "pos": gp}


## 單章移動（保留供單章測試與相容）
static func try_move_player(level: Dictionary, state: Dictionary, delta_move: Vector2) -> Dictionary:
	var cur: Vector2 = state["player_pos"]
	if delta_move.length_squared() < 0.00001:
		return {"pos": cur, "blocked": false}

	# 防卡牆自動脫困安全網：若角色不慎輕微嵌入動態牆體，立即推離至最近合法位置（限 <= 14px 且嚴禁穿牆）
	if not _is_body_valid_at_candidate(level, state, cur):
		var esc := find_safe_nudge_pos(level, state, cur, 14.0, delta_move.normalized())
		if bool(esc["ok"]):
			cur = esc["pos"] as Vector2
			state["player_pos"] = cur

	var max_step := 4.5
	var steps := maxi(1, ceili(delta_move.length() / max_step))
	var step_v := delta_move / float(steps)
	var blocked := false

	for _s in range(steps):
		var cand := cur + step_v
		if _is_body_valid_at_candidate(level, state, cand):
			cur = cand
			continue
		blocked = true
		var cx := cur + Vector2(step_v.x, 0.0)
		var cy := cur + Vector2(0.0, step_v.y)
		var ok_x := absf(step_v.x) > 0.001 and _is_body_valid_at_candidate(level, state, cx)
		var ok_y := absf(step_v.y) > 0.001 and _is_body_valid_at_candidate(level, state, cy)
		if ok_x and ok_y:
			cur = cx if absf(step_v.x) >= absf(step_v.y) else cy
		elif ok_x:
			cur = cx
		elif ok_y:
			cur = cy
		else:
			var slid := false
			for ang in [0.55, -0.55, 1.05, -1.05]:
				var rot_v := step_v.rotated(ang) * 0.72
				if _is_body_valid_at_candidate(level, state, cur + rot_v):
					cur += rot_v
					slid = true
					break
			if not slid:
				break

	state["player_pos"] = cur
	if delta_move.length_squared() > 0.00001:
		state["facing"] = delta_move.normalized()
	_refresh_goal_state(level, state)
	return {"pos": cur, "blocked": blocked}


## 無縫跨四境全域移動（滑牆、跨橋切換 active_chapter、即時觸發境成與雲頂終章）
static func try_move_seamless(levels: Array[Dictionary], wstate: Dictionary, delta_move: Vector2) -> Dictionary:
	var cur: Vector2 = wstate["player_pos"]
	var newly_cleared: int = 0
	var chapter_changed_to: int = 0
	var just_summit := false
	if delta_move.length_squared() < 0.00001:
		return {"pos": cur, "blocked": false, "newly_cleared": 0, "chapter_changed": 0, "summit": false}

	# 全域防卡牆自動脫困安全網：確保任何動態牆體／機關切換都不會令行者永久動彈不得
	if not _is_global_body_valid_at_candidate(levels, wstate, cur):
		var gesc := _find_global_escape_pos(levels, wstate, cur, delta_move.normalized())
		if bool(gesc["ok"]):
			cur = gesc["pos"] as Vector2
			wstate["player_pos"] = cur

	var max_step := 4.5
	var steps := maxi(1, ceili(delta_move.length() / max_step))
	var step_v := delta_move / float(steps)
	var blocked := false

	for _s in range(steps):
		var cand := cur + step_v
		if _is_global_body_valid_at_candidate(levels, wstate, cand):
			cur = cand
			continue
		blocked = true
		var cx := cur + Vector2(step_v.x, 0.0)
		var cy := cur + Vector2(0.0, step_v.y)
		var ok_x := absf(step_v.x) > 0.001 and _is_global_body_valid_at_candidate(levels, wstate, cx)
		var ok_y := absf(step_v.y) > 0.001 and _is_global_body_valid_at_candidate(levels, wstate, cy)
		if ok_x and ok_y:
			cur = cx if absf(step_v.x) >= absf(step_v.y) else cy
		elif ok_x:
			cur = cx
		elif ok_y:
			cur = cy
		else:
			var slid := false
			for ang in [0.55, -0.55, 1.05, -1.05]:
				var rot_v := step_v.rotated(ang) * 0.72
				if _is_global_body_valid_at_candidate(levels, wstate, cur + rot_v):
					cur += rot_v
					slid = true
					break
			if not slid:
				break

	wstate["player_pos"] = cur
	if delta_move.length_squared() > 0.00001:
		wstate["facing"] = delta_move.normalized()

	# 依全域 Y 座標於常駐視窗內判定所處境域，並同步該境局部行者位置
	var prev_chap: int = int(wstate["active_chapter"])
	var next_chap := _detect_chapter_from_y(levels, cur.y, prev_chap)
	if next_chap != prev_chap:
		wstate["active_chapter"] = next_chap
		chapter_changed_to = next_chap

	var active_lv: Dictionary = {}
	for lv in levels:
		if int(lv["id"]) == int(wstate["active_chapter"]):
			active_lv = lv
			break
	if active_lv.is_empty() and not levels.is_empty():
		active_lv = levels[0]
	if not active_lv.is_empty() and (wstate["chapters"] as Dictionary).has(int(active_lv["id"])):
		var active_st: Dictionary = wstate["chapters"][int(active_lv["id"])]
		active_st["player_pos"] = to_local(cur, active_lv)
		active_st["facing"] = wstate["facing"]
		var was_cleared := bool(active_st.get("cleared", false))
		_refresh_goal_state(active_lv, active_st)
		if not was_cleared and bool(active_st.get("cleared", false)):
			newly_cleared = int(active_lv["id"])

	# 雲頂終章登高台判定
	if not bool(wstate.get("summit_reached", false)) and cur.distance_to(CourtyardLevels.SUMMIT_GOAL_POS) <= 42.0:
		wstate["summit_reached"] = true
		just_summit = true

	return {
		"pos": cur,
		"blocked": blocked,
		"newly_cleared": newly_cleared,
		"chapter_changed": chapter_changed_to,
		"summit": just_summit,
	}


static func _detect_chapter_from_y(levels: Array[Dictionary], gy: float, fallback_id: int) -> int:
	for lv in levels:
		var by := float(lv["base_y"])
		if gy >= by + 2.0 and gy <= by + WORLD_H - 2.0:
			return int(lv["id"])
	return fallback_id


## 查詢手持器物安放落點與磁性吸附錨點（近北壇核心或雙共鳴台自動輕柔吸合，消滅像素微調焦慮）
static func get_drop_snap_info(level: Dictionary, state: Dictionary) -> Dictionary:
	var mode: String = str(level["mode"])
	var p: Vector2 = state["player_pos"]
	var f: Vector2 = state["facing"]
	if f.length_squared() < 0.01:
		f = Vector2(0.0, -1.0)
	else:
		f = f.normalized()
	match mode:
		"fang_yuan":
			var gpos: Vector2 = level["goal_pos"]
			if p.distance_to(gpos) <= 24.0:
				return {"pos": gpos, "snapped": true}
			return {"pos": p, "snapped": false}
		"grand_synthesis":
			return {"pos": p, "snapped": false}
		"well_sky":
			return {"pos": p, "snapped": false}
		"split_unite":
			for pl in level.get("plates", []):
				var pc: Vector2 = pl
				if p.distance_to(pc) <= 34.0:
					return {"pos": pc, "snapped": true}
			return {"pos": p, "snapped": false}
		"mirror_moon":
			var tgt := p + f * 52.0
			var b: Rect2 = level["bounds"]
			return {"pos": Vector2(clampf(tgt.x, b.position.x + 62.0, b.end.x - 62.0), clampf(tgt.y, b.position.y + 62.0, b.end.y - 62.0)), "snapped": false}
		"tide_stones":
			var tgt_t := p + f * 48.0
			var b_t: Rect2 = level["bounds"]
			return {"pos": Vector2(clampf(tgt_t.x, b_t.position.x + 52.0, b_t.end.x - 52.0), clampf(tgt_t.y, b_t.position.y + 52.0, b_t.end.y - 52.0)), "snapped": false}
		"yin_yang":
			var tgt := p + f * 72.0
			var b: Rect2 = level["bounds"]
			return {"pos": Vector2(clampf(tgt.x, b.position.x + 56.0, b.end.x - 56.0), clampf(tgt.y, b.position.y + 56.0, b.end.y - 56.0)), "snapped": false}
		_:
			return {"pos": p, "snapped": false}


static func get_drop_preview_pos(level: Dictionary, state: Dictionary) -> Vector2:
	return get_drop_snap_info(level, state)["pos"] as Vector2


## 檢查當前手持器物於 get_drop_preview_pos(level, state) 安放是否合法（供世界常駐紅綠落點預覽與測試共用）
static func is_drop_preview_valid(level: Dictionary, state: Dictionary) -> bool:
	var cid: String = str(state.get("carrying_id", ""))
	if cid == "":
		return true
	var art := find_artifact(state, cid)
	if art.is_empty():
		return true
	var mode: String = str(level["mode"])
	var drop_pos := get_drop_preview_pos(level, state)
	if mode == "winding_path":
		# 雙面代價「實石立樁」：翠玉樁僅可扎根於實體石台，杜絕懸空弧線爬行
		return point_in_any_rect(drop_pos, level.get("floors", []))
	if mode == "leaf_blind":
		var old_lp: Vector2 = art["pos"]
		art["pos"] = drop_pos
		state["carrying_id"] = ""
		var leaf_ok := is_body_valid(level, state, state["player_pos"] as Vector2)
		art["pos"] = old_lp
		state["carrying_id"] = cid
		return leaf_ok
	if mode == "yin_yang":
		var hs := float(art.get("half_size", 54.0))
		var drop_rect := Rect2(drop_pos - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
		for th in level.get("thresholds", []):
			if drop_rect.intersects(th as Rect2):
				return false
		var old_pos: Vector2 = art["pos"]
		var old_stamp: String = str(art.get("stamp", "wu"))
		art["pos"] = drop_pos
		art["stamp"] = "wu" if str(state.get("polarity", "you")) == "you" else "you"
		state["carrying_id"] = ""
		var ok := is_body_valid(level, state, state["player_pos"] as Vector2)
		art["pos"] = old_pos
		art["stamp"] = old_stamp
		state["carrying_id"] = cid
		return ok
	return true


## 輕量深拷貝單章狀態供「退墨悔步（Z）」狀態堆疊使用
static func clone_chapter_state(st: Dictionary) -> Dictionary:
	var copy := st.duplicate(false)
	var arts_copy: Array[Dictionary] = []
	for a in st.get("artifacts", []):
		arts_copy.append((a as Dictionary).duplicate(true))
	copy["artifacts"] = arts_copy
	return copy


## 內凹石台轉角安全微滑檢測：若中心點已於安全地面，允許向內微滑 <= 7.5px 即可順暢拾起，消滅卡角挫折
static func _is_on_solid_stone(level: Dictionary, state: Dictionary, p: Vector2) -> bool:
	if point_in_any_rect(p, level.get("floors", [])):
		return true
	return level.has("turntable") and SpatialRulesReactions.eval_turntable_point(level, state, p) == 1


static func find_safe_pickup_pos(level: Dictionary, test_state: Dictionary, p: Vector2, require_solid_floor: bool = false) -> Dictionary:
	if is_body_valid(level, test_state, p) and (not require_solid_floor or _is_on_solid_stone(level, test_state, p)):
		return {"ok": true, "pos": p}
	if not is_point_walkable(level, test_state, p):
		return {"ok": false, "pos": p}
	for dist in [3.5, 7.5]:
		for i in range(8):
			var ang := float(i) * PI * 0.25
			var cand := p + Vector2(cos(ang), sin(ang)) * float(dist)
			if is_body_valid(level, test_state, cand) and (not require_solid_floor or _is_on_solid_stone(level, test_state, cand)):
				return {"ok": true, "pos": cand}
	return {"ok": false, "pos": p}


## 內部單一真理來源：依距離與朝向評分並檢測轉角安全微滑，回傳可執取之古器、微滑落點與最近受阻器物
static func _resolve_pickup_candidate(level: Dictionary, state: Dictionary) -> Dictionary:
	var p: Vector2 = state["player_pos"]
	var mode: String = str(level["mode"])
	# 雙面代價「實石執器」：方圓與大道至簡中，須立於實體石台方可收回遠處器物，徹底封堵無限魔毯連步
	var need_solid := (mode == "fang_yuan" or mode == "grand_synthesis")
	var facing: Vector2 = state.get("facing", Vector2(0.0, -1.0))
	if facing.length_squared() < 0.01:
		facing = Vector2(0.0, -1.0)
	else:
		facing = facing.normalized()
	var candidates: Array[Dictionary] = []
	for a in state.get("artifacts", []):
		var diff: Vector2 = (a["pos"] as Vector2) - p
		var d := diff.length()
		if d <= REACH_RADIUS:
			var align := facing.dot(diff.normalized()) if d > 2.0 else 1.0
			candidates.append({"art": a, "score": d - 58.0 * align})
	if candidates.is_empty():
		return {"has_any": false, "chosen": {}, "safe_pos": p, "blocked_first": {}, "solid_blocked": false}
	candidates.sort_custom(func(x, y): return float(x["score"]) < float(y["score"]))
	var blocked_first: Dictionary = candidates[0]["art"]
	var solid_blocked := false
	for item in candidates:
		var cand_art: Dictionary = item["art"]
		var test_state: Dictionary = state.duplicate(false)
		test_state["carrying_id"] = str(cand_art["id"])
		var safe := find_safe_pickup_pos(level, test_state, p, need_solid)
		if bool(safe["ok"]):
			return {"has_any": true, "chosen": cand_art, "safe_pos": safe["pos"] as Vector2, "blocked_first": blocked_first, "solid_blocked": false}
		if need_solid and bool(find_safe_pickup_pos(level, test_state, p, false)["ok"]):
			solid_blocked = true
	return {"has_any": true, "chosen": {}, "safe_pos": p, "blocked_first": blocked_first, "solid_blocked": solid_blocked}


## 查詢目前身位實際可安全執取之最佳古器（供世界浮標、底座亮燈與 Space 互動共用單一真理來源）
static func find_pickable_artifact(level: Dictionary, state: Dictionary) -> Dictionary:
	if str(state.get("carrying_id", "")) != "":
		return {}
	return _resolve_pickup_candidate(level, state)["chosen"] as Dictionary


## 查詢身旁觸及範圍內最近古器（即使因正借該器立足而暫不可拾，亦回傳供柔和提示「移步可執起」）
static func find_nearest_artifact_in_reach(state: Dictionary) -> Dictionary:
	if str(state.get("carrying_id", "")) != "":
		return {}
	var p: Vector2 = state["player_pos"]
	var best: Dictionary = {}
	var best_d := REACH_RADIUS
	for a in state.get("artifacts", []):
		var d := p.distance_to(a["pos"] as Vector2)
		if d <= best_d:
			best_d = d
			best = a
	return best


static func perform_primary_action(level: Dictionary, state: Dictionary) -> Dictionary:
	var cid: String = str(state.get("carrying_id", ""))
	var p: Vector2 = state["player_pos"]
	var mode: String = str(level["mode"])
	var rx: String = str(level.get("reaction", ""))
	if rx == "push_monoliths" and cid == "":
		var push_res := SpatialRulesReactions.try_push_monolith(level, state)
		if bool(push_res.get("ok", false)):
			_refresh_goal_state(level, state)
		return push_res
	if rx == "echo_anti_tide" and cid == "":
		var prev_tl := bool(state.get("tide_low", false))
		state["tide_low"] = not prev_tl
		if not is_body_valid(level, state, p):
			state["tide_low"] = prev_tl
			return {"ok": false, "msg": "潮汐切換後真身或分身將落水，請先移至交會石台。"}
		state["actions"] = int(state.get("actions", 0)) + 1
		_refresh_goal_state(level, state)
		return {"ok": true, "msg": "潮汐已切換（真身與分身互為反相潮汐）。"}
	if mode == "wormhole_fold":
		return SpatialRulesExt.perform_wormhole_primary(level, state)

	if cid != "":
		var art := find_artifact(state, cid)
		if art.is_empty():
			return {"ok": false, "msg": ""}
		var drop_pos := get_drop_preview_pos(level, state)

		if mode == "winding_path":
			if not point_in_any_rect(drop_pos, level.get("floors", [])):
				return {"ok": false, "msg": "翠玉樁須扎根於實體石台，不可懸空立於雲霧曲徑之上。"}

		if mode == "leaf_blind":
			var old_lpos: Vector2 = art["pos"]
			art["pos"] = drop_pos
			state["carrying_id"] = ""
			var leaf_safe := is_body_valid(level, state, p)
			art["pos"] = old_lpos
			state["carrying_id"] = cid
			if not leaf_safe:
				return {"ok": false, "msg": "落葉之影將熄滅腳下曜光浮橋，請先立於實體石台再立葉屏。"}

		if mode == "yin_yang":
			var hs := float(art.get("half_size", 54.0))
			var drop_rect := Rect2(drop_pos - Vector2(hs, hs), Vector2(hs * 2.0, hs * 2.0))
			for th in level.get("thresholds", []):
				if drop_rect.intersects(th as Rect2):
					return {"ok": false, "msg": "轉樞台乃正負支點，請稍離轉樞再安放印石。"}
			var old_pos: Vector2 = art["pos"]
			var old_stamp: String = str(art.get("stamp", "wu"))
			var new_stamp := "wu" if str(state.get("polarity", "you")) == "you" else "you"
			art["pos"] = drop_pos
			art["stamp"] = new_stamp
			state["carrying_id"] = ""
			var still_safe := is_body_valid(level, state, p)
			if not still_safe:
				art["pos"] = old_pos
				art["stamp"] = old_stamp
				state["carrying_id"] = cid
				return {"ok": false, "msg": "安放處將覆及身位，請朝空曠方向側身再放。"}
			state["actions"] = int(state["actions"]) + 1
			_refresh_goal_state(level, state)
			var desc := "化作玄青「無」石（切至無態即成青玉浮橋）。" if new_stamp == "wu" else "化作月白「有」石（切回有態即成穿牆石門）。"
			return {"ok": true, "msg": "已安放「%s」：%s" % [str(art["label"]), desc], "dropped_id": cid, "dropped_pos": drop_pos}

		var prev_art_pos: Vector2 = art["pos"]
		art["pos"] = drop_pos
		state["carrying_id"] = ""
		if not is_body_valid(level, state, p):
			art["pos"] = prev_art_pos
			state["carrying_id"] = cid
			return {"ok": false, "msg": "安放器物後將與牆壁或險境重疊，請稍移步至開闊處再放。"}
		state["actions"] = int(state["actions"]) + 1
		_refresh_goal_state(level, state)
		var drop_msg := "已安放器物。"
		if mode == "fang_yuan":
			drop_msg = "規圓矩方已於問道台相合：北側「圓」壇與連境雲橋豁然開啟。" if bool(state["goal_unlocked"]) else ("已定錨「%s」：幾何光域內之霧海已凝實成地。" % str(art["label"]))
		elif mode == "well_sky":
			drop_msg = "已定錨「井心玉樞」：走出天環之外即可穿行青黛天壁。"
		elif mode == "mirror_moon":
			drop_msg = "已安放雕碑：水月對岸同步凝出可踏倒影石台。"
		elif mode == "leaf_blind":
			drop_msg = "已立起銀杏葉屏：落於葉影中之山障已隨之隱去。"
		elif mode == "winding_path":
			drop_msg = "已安放翠玉樁：鄰近玉樁間自動織成弧形曲徑。"
		elif mode == "tide_stones":
			drop_msg = "已立起高墩石柱：漲潮退潮皆可安穩立足。"
		elif mode == "split_unite":
			drop_msg = "雙共鳴台齊鎮，北門玉鎖已開！" if bool(state.get("gate_open", false)) else "已安放青銅香鼎。"
		elif mode == "grand_synthesis":
			drop_msg = "方圓歸一：終章北門已豁然洞開，沿最終雲橋登臨雲頂！" if bool(state["goal_unlocked"]) else "已定錨器物：霧海凝實且對應色牆隨之消融。"
		return {"ok": true, "msg": drop_msg, "dropped_id": cid, "dropped_pos": drop_pos}

	var pick := _resolve_pickup_candidate(level, state)
	if not bool(pick["has_any"]):
		return {"ok": false, "msg": "身旁無可執取之幾何器物，請以 WASD 走近後再按空白鍵。"}
	var chosen: Dictionary = pick["chosen"]
	var chosen_pos: Vector2 = pick["safe_pos"]
	var blocked_first: Dictionary = pick["blocked_first"]

	if chosen.is_empty():
		if bool(pick.get("solid_blocked", false)):
			return {"ok": false, "msg": "須立足於實體石台，方可凌空收回「%s」。" % str(blocked_first["label"]), "blocked_pos": blocked_first["pos"]}
		if mode == "well_sky":
			return {"ok": false, "msg": "此刻身處青黛天壁之內，須先移至空地再收回井心玉樞。", "blocked_pos": blocked_first["pos"]}
		return {"ok": false, "msg": "腳下正藉「%s」成地，請先移步他處安全石面再收回。" % str(blocked_first["label"]), "blocked_pos": blocked_first["pos"]}

	state["player_pos"] = chosen_pos
	state["carrying_id"] = str(chosen["id"])
	state["actions"] = int(state["actions"]) + 1
	state["carry_uses"] = int(state.get("carry_uses", 0)) + 1
	_refresh_goal_state(level, state)
	if mode == "well_sky":
		return {"ok": true, "msg": "已攜起「井心玉樞」：天環隨行，可逕穿暖陶實壁。", "picked_id": str(chosen["id"]), "picked_pos": chosen["pos"]}
	return {"ok": true, "msg": "已執起「%s」：移動選址後按空白鍵即可定錨。" % str(chosen["label"]), "picked_id": str(chosen["id"]), "picked_pos": chosen["pos"]}


static func perform_secondary_action(level: Dictionary, state: Dictionary) -> Dictionary:
	var mode: String = str(level["mode"])
	var p: Vector2 = state["player_pos"]
	if level.has("turntable"):
		var sw_p: Vector2 = (level["turntable"] as Dictionary).get("switch_pos", Vector2(-9999.0, -9999.0))
		if p.distance_to(sw_p) <= 56.0:
			var tt_res := SpatialRulesReactions.rotate_turntable_90(level, state)
			if bool(tt_res.get("ok", false)):
				_refresh_goal_state(level, state)
			return tt_res

	match mode:
		"fang_yuan":
			var prev_rot := bool(state.get("ju_rotated", false))
			state["ju_rotated"] = not prev_rot
			if not is_body_valid(level, state, p):
				state["ju_rotated"] = prev_rot
				return {"ok": false, "msg": "腳下正踏於矩域邊角，請向內移步半尺再轉矩向。"}
			state["actions"] = int(state["actions"]) + 1
			state["q_uses"] = int(state.get("q_uses", 0)) + 1
			_refresh_goal_state(level, state)
			var mode_str := "斜菱方（45°・可契合北壇菱槽）" if bool(state["ju_rotated"]) else "正四方（0°）"
			return {"ok": true, "msg": "「矩」域轉為%s。" % mode_str}

		"well_sky":
			var prev_wide := bool(state.get("well_wide", false))
			state["well_wide"] = not prev_wide
			if not is_body_valid(level, state, p):
				state["well_wide"] = prev_wide
				return {"ok": false, "msg": "此刻身位與牆壁重疊，請移至開闊處再調整井口廣窄。"}
			state["actions"] = int(state["actions"]) + 1
			state["q_uses"] = int(state.get("q_uses", 0)) + 1
			_refresh_goal_state(level, state)
			var desc := "井口展為「廣視（闊天）」：遠方暖陶內壁隨之消融。" if bool(state["well_wide"]) else "井口收為「窄觀（窺井）」：外圍青黛天壁退散。"
			return {"ok": true, "msg": desc}

		"mirror_moon":
			var prev_axis: String = str(state.get("mirror_axis", "horizontal"))
			state["mirror_axis"] = "vertical" if prev_axis == "horizontal" else "horizontal"
			if not is_body_valid(level, state, p):
				state["mirror_axis"] = prev_axis
				return {"ok": false, "msg": "切換鏡軸後腳下將化為深水或受墨柱倒影阻擋，請先移至安全處再切換。"}
			state["actions"] = int(state["actions"]) + 1
			state["q_uses"] = int(state.get("q_uses", 0)) + 1
			_refresh_goal_state(level, state)
			var mname := "豎銅鏡（東西左右倒映）" if state["mirror_axis"] == "vertical" else "橫水鏡（南北上下倒映）"
			return {"ok": true, "msg": "鏡軸轉為%s。" % mname}

		"yin_yang":
			var hit_th := Rect2()
			var on_th := false
			for th in level.get("thresholds", []):
				var tr: Rect2 = th
				if tr.has_point(p):
					hit_th = tr
					on_th = true
					break
			if not on_th:
				return {"ok": false, "msg": "須駐足鎏金陰陽轉樞之上，方能發動正負翻轉。"}
			var prev_pol: String = str(state["polarity"])
			state["polarity"] = "wu" if prev_pol == "you" else "you"
			if not is_body_valid(level, state, p):
				var pref := (hit_th.get_center() - p).normalized()
				var nudged := find_safe_nudge_pos(level, state, p, 14.0, pref, hit_th)
				if bool(nudged["ok"]):
					state["player_pos"] = nudged["pos"] as Vector2
				else:
					state["polarity"] = prev_pol
					return {"ok": false, "msg": "身位過於貼近轉樞邊牆，請往轉樞中央移步半尺再翻轉。"}
			state["actions"] = int(state["actions"]) + 1
			state["q_uses"] = int(state.get("q_uses", 0)) + 1
			_refresh_goal_state(level, state)
			var pmsg := "空間已翻轉：玄青厚壁降為青玉通途，素石廳室隆起為斜紋高牆。" if state["polarity"] == "wu" else "空間已歸復：素石廳室重展，玄青高牆再立。"
			return {"ok": true, "msg": pmsg}

		"leaf_blind", "winding_path", "tide_stones", "split_unite", "wormhole_fold", "grand_synthesis":
			var ext_res := SpatialRulesExt.perform_secondary_action_ext(level, state)
			if bool(ext_res.get("ok", false)):
				state["q_uses"] = int(state.get("q_uses", 0)) + 1
				_refresh_goal_state(level, state)
			return ext_res

	return {"ok": false, "msg": ""}


static func _refresh_goal_state(level: Dictionary, state: Dictionary) -> void:
	var mode: String = str(level["mode"])
	var gpos: Vector2 = level["goal_pos"]

	if str(level.get("reaction", "")) == "push_monoliths":
		if SpatialRulesReactions.are_mirror_plates_satisfied(level, state):
			state["gate_open"] = true
		state["goal_unlocked"] = bool(state.get("gate_open", false))
	elif str(level.get("reaction", "")) in ["echo_yin_yang", "echo_anti_tide"]:
		if bool(state.get("split_active", false)):
			state["echo_pos"] = SpatialRulesExt.compute_echo_pos(state["player_pos"] as Vector2)
		if SpatialRulesExt.are_plates_satisfied(level, state):
			state["gate_open"] = true
		state["goal_unlocked"] = bool(state.get("gate_open", false))
	elif mode == "fang_yuan":
		var cid: String = str(state.get("carrying_id", ""))
		var gui := find_artifact(state, "gui")
		var ju := find_artifact(state, "ju")
		var gui_ok := cid != "gui" and not gui.is_empty() and gpos.distance_to(gui["pos"] as Vector2) <= float(gui["radius"])
		var ju_rot_on := bool(state.get("ju_rotated", false))
		var rot := PI * 0.25 if ju_rot_on else 0.0
		var ju_ok := ju_rot_on and cid != "ju" and not ju.is_empty() and point_in_rotated_square(gpos, ju["pos"] as Vector2, float(ju["half_size"]), rot)
		state["goal_unlocked"] = gui_ok and ju_ok
	elif mode in ["leaf_blind", "winding_path", "tide_stones", "split_unite", "wormhole_fold", "grand_synthesis"]:
		SpatialRulesExt.refresh_goal_ext(level, state)
	else:
		state["goal_unlocked"] = true

	if bool(state["goal_unlocked"]) and not bool(state["cleared"]):
		var p: Vector2 = state["player_pos"]
		if p.distance_to(gpos) <= float(level.get("goal_radius", 32.0)):
			state["cleared"] = true
