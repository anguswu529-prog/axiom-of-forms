class_name ForgeBlueprintController
extends RefCounted
## 《文境造景・Axiom Forge》純邏輯藍圖控制器（單一職責解耦：表驅動 CRUD、24 步 Undo/Redo、四角縮放、旋轉 R、複製 Ctrl+D、鏡射 M、方向鍵微調與屬性切換）

const MAX_HISTORY_STEPS := 24
const TREE_KINDS: Array[String] = ["pine", "plum", "willow"]

const EXTRA_RECT_MAP := {
	"wu_rect": "wu_rects",
	"threshold": "thresholds",
	"mountain": "mountain_walls",
	"low_reef": "low_tide_floors",
	"high_raft": "high_tide_rafts",
	"divider": "divider_walls",
}

const EXTRA_POINT_MAP := {
	"fixed_pylon": "fixed_pylons",
	"zen_rock": "zen_rocks",
	"plate": "plates",
}

var bp: Dictionary = {}
var sel: Dictionary = {} # { "cat": String, "idx": int, "kind": "point"|"rect" }
var undo_history: Array[Dictionary] = []
var redo_history: Array[Dictionary] = []
var dirty: bool = false


func load_blueprint(raw_bp: Dictionary, preserve_history: bool = false) -> void:
	bp = ForgeSchema.sanitize_blueprint(raw_bp)
	if not preserve_history:
		undo_history.clear()
		redo_history.clear()
		dirty = false
	sel.clear()


func push_undo() -> void:
	push_snapshot(bp.duplicate(true))


func push_snapshot(snap: Dictionary) -> void:
	undo_history.append(snap)
	while undo_history.size() > MAX_HISTORY_STEPS:
		undo_history.pop_front()
	redo_history.clear()
	dirty = true


func can_undo() -> bool:
	return not undo_history.is_empty()


func can_redo() -> bool:
	return not redo_history.is_empty()


func undo() -> Dictionary:
	if undo_history.is_empty():
		return {"ok": false, "mode_changed": false, "remaining": 0}
	var prev_mode := str(bp.get("mode", ""))
	redo_history.append(bp.duplicate(true))
	while redo_history.size() > MAX_HISTORY_STEPS:
		redo_history.pop_front()
	bp = undo_history.pop_back()
	sel.clear()
	dirty = true
	return {"ok": true, "mode_changed": str(bp.get("mode", "")) != prev_mode, "remaining": undo_history.size()}


func redo() -> Dictionary:
	if redo_history.is_empty():
		return {"ok": false, "mode_changed": false, "remaining": 0}
	var prev_mode := str(bp.get("mode", ""))
	undo_history.append(bp.duplicate(true))
	while undo_history.size() > MAX_HISTORY_STEPS:
		undo_history.pop_front()
	bp = redo_history.pop_back()
	sel.clear()
	dirty = true
	return {"ok": true, "mode_changed": str(bp.get("mode", "")) != prev_mode, "remaining": redo_history.size()}


func invalidate_verification() -> bool:
	dirty = true
	if bool(bp.get("author_verified", false)):
		bp["author_verified"] = false
		bp["author_actions"] = 0
		bp["author_time_ms"] = 0
		bp["author_secret_cleared"] = false
		bp["verified_hash"] = ""
		bp["bench_seal"] = ""
		return true
	return false


func switch_mode(new_mode: String) -> bool:
	if not ForgeSchema.is_valid_mode(new_mode) or new_mode == str(bp.get("mode", "")):
		return false
	push_undo()
	var keep_id := str(bp.get("id", ""))
	var keep_author := str(bp.get("author", "旅人"))
	bp = ForgeSchema.create_starter_blueprint(new_mode)
	if keep_id != "" and not keep_id.begins_with("official_"):
		bp["id"] = keep_id
	bp["author"] = keep_author
	sel.clear()
	return true


func set_metadata(title_txt: String, author_txt: String, quote_txt: String, sec_title: String = "", sec_line: String = "") -> bool:
	var changed := false
	var ct := title_txt.strip_edges().left(18)
	if ct != "" and ct != str(bp.get("title", "")):
		bp["title"] = ct
		changed = true
	var ca := author_txt.strip_edges().left(12)
	if ca != "" and ca != str(bp.get("author", "")):
		bp["author"] = ca
		changed = true
	var cq := quote_txt.strip_edges().left(28)
	if cq != "" and cq != str(bp.get("quote", "")):
		bp["quote"] = cq
		changed = true
	var sec: Array = bp.get("secret", [])
	if sec.size() >= 4:
		var st := sec_title.strip_edges().left(14)
		var sl := sec_line.strip_edges().left(34)
		if st != "" and st != str(sec[2]):
			sec[2] = st
			changed = true
		if sl != "" and sl != str(sec[3]):
			sec[3] = sl
			changed = true
	if changed:
		dirty = true
	return changed


## 建立他人或官方關卡的一鍵改編複本（重置驗證並產生新 ID，絕不覆蓋原作品）
static func create_remix_blueprint(src_bp: Dictionary) -> Dictionary:
	var clean := ForgeSchema.sanitize_blueprint(src_bp)
	var base_title := str(clean.get("title", "庭院"))
	if base_title.begins_with("改編・"):
		base_title = base_title.trim_prefix("改編・")
	clean["id"] = "remix_%d_%d" % [Time.get_unix_time_from_system(), randi() % 9999]
	clean["title"] = ("改編・" + base_title).left(18)
	clean["author"] = "旅人"
	clean["author_verified"] = false
	clean["author_actions"] = 0
	clean["author_time_ms"] = 0
	clean["author_secret_cleared"] = false
	clean["verified_hash"] = ""
	clean["bench_seal"] = ""
	return ForgeSchema.sanitize_blueprint(clean)


## 查詢任意工具目前於藍圖中已放置的數量（供工具列配額計數器使用）
func get_tool_count(tool_id: String) -> int:
	if bp.is_empty():
		return 0
	var ex: Dictionary = bp.get("extra", {})
	match tool_id:
		"floor":
			return (bp.get("floors", []) as Array).size()
		"wall_terra", "wall_indigo":
			return (bp.get("walls", []) as Array).size()
		"pillar":
			return (bp.get("pillars", []) as Array).size()
		"lantern":
			return (bp.get("lanterns", []) as Array).size()
		"tree":
			return (bp.get("trees", []) as Array).size()
		"secret":
			return 1 if (bp.get("secret", []) as Array).size() >= 2 else 0
		_:
			if EXTRA_RECT_MAP.has(tool_id):
				return (ex.get(str(EXTRA_RECT_MAP[tool_id]), []) as Array).size()
			if EXTRA_POINT_MAP.has(tool_id):
				return (ex.get(str(EXTRA_POINT_MAP[tool_id]), []) as Array).size()
			if tool_id.begins_with("art_"):
				var aarr: Array = bp.get("artifacts", [])
				var singleton_map := {"art_gui": "gui", "art_ju": "ju", "art_well": "well_orb"}
				if singleton_map.has(tool_id):
					var target_t := str(singleton_map[tool_id])
					var cnt := 0
					for a in aarr:
						if (a as Array).size() >= 1 and str(a[0]) == target_t:
							cnt += 1
					return cnt
				return aarr.size()
			return 0


func place_entity(tool_id: String, td: Dictionary, pt: Vector2) -> Dictionary:
	if td.is_empty():
		return {"ok": false, "msg": "", "changed": false}
	var cap := ForgeSchema.get_tool_limit(tool_id)
	var tlabel := str(td.get("label", "物件"))
	var ex: Dictionary = bp["extra"]

	# 上限預檢
	if tool_id == "floor" or tool_id == "wall_terra" or tool_id == "wall_indigo" or tool_id == "pillar" or tool_id == "lantern" or tool_id == "tree" or EXTRA_RECT_MAP.has(tool_id) or EXTRA_POINT_MAP.has(tool_id):
		if get_tool_count(tool_id) >= cap:
			return {"ok": false, "msg": "「%s」已達上限（%d），請先移除部分物件再放置。" % [tlabel, cap], "changed": false}
	elif str(td.get("kind", "")) == "artifact":
		var atype_chk := str(td["art_type"])
		var aarr_chk: Array = bp["artifacts"]
		var already_idx := -1
		if ForgeSchema.is_singleton_artifact(atype_chk):
			for i in range(aarr_chk.size()):
				if str(aarr_chk[i][0]) == atype_chk:
					already_idx = i
					break
		if already_idx < 0 and aarr_chk.size() >= ForgeSchema.MAX_ARTIFACTS:
			return {"ok": false, "msg": "古器總數已達上限（%d 件），請先移除部分古器再放置。" % ForgeSchema.MAX_ARTIFACTS, "changed": false}

	push_undo()
	var toast_msg := ""
	match tool_id:
		"start":
			bp["start"] = [int(pt.x), int(pt.y)]
			sel = {"cat": "start", "idx": 0, "kind": "point"}
		"goal":
			bp["goal"] = [int(pt.x), int(pt.y)]
			sel = {"cat": "goal", "idx": 0, "kind": "point"}
		"secret":
			var sec: Array = bp["secret"]
			if sec.size() >= 2 and Vector2(float(sec[0]), float(sec[1])).distance_to(pt) < 28.0:
				bp["secret"] = []
				sel.clear()
				toast_msg = "已移除本庭院隱藏殘頁。"
			else:
				var old_t := str(sec[2]) if sec.size() >= 3 else "自造《殘頁》"
				var old_l := str(sec[3]) if sec.size() >= 4 else "踏出尋常步履，方見造境匠心。"
				bp["secret"] = [int(pt.x), int(pt.y), old_t, old_l]
				sel = {"cat": "secret", "idx": 0, "kind": "point"}
		"floor":
			var sz: Vector2 = td.get("default_size", Vector2(160, 96))
			var arr: Array = bp["floors"]
			arr.append(_clamp_new_rect(pt, sz))
			sel = {"cat": "floors", "idx": arr.size() - 1, "kind": "rect"}
		"wall_terra", "wall_indigo":
			var szw: Vector2 = td.get("default_size", Vector2(160, 20))
			var warr: Array = bp["walls"]
			var wt := "i" if tool_id == "wall_indigo" else "t"
			var crw := _clamp_new_rect(pt, szw)
			crw.append(wt)
			warr.append(crw)
			sel = {"cat": "walls", "idx": warr.size() - 1, "kind": "rect"}
		"pillar":
			var parr: Array = bp["pillars"]
			parr.append(_clamp_new_rect(pt, Vector2(24, 24)))
			sel = {"cat": "pillars", "idx": parr.size() - 1, "kind": "rect"}
		"lantern":
			var larr: Array = bp["lanterns"]
			larr.append([int(pt.x), int(pt.y)])
			sel = {"cat": "lanterns", "idx": larr.size() - 1, "kind": "point"}
		"tree":
			var tarr: Array = bp["trees"]
			var tk: String = TREE_KINDS[tarr.size() % TREE_KINDS.size()]
			tarr.append([int(pt.x), int(pt.y), tk])
			sel = {"cat": "trees", "idx": tarr.size() - 1, "kind": "point"}
		"gate":
			var gsz: Vector2 = td.get("default_size", Vector2(220, 18))
			ex["gate_rect"] = _clamp_new_rect(pt, gsz)
			sel = {"cat": "extra:gate_rect", "idx": 0, "kind": "rect"}
		_:
			if EXTRA_RECT_MAP.has(tool_id):
				var ek := str(EXTRA_RECT_MAP[tool_id])
				if not ex.has(ek):
					ex[ek] = []
				var earr: Array = ex[ek]
				var esz: Vector2 = td.get("default_size", Vector2(144, 64))
				earr.append(_clamp_new_rect(pt, esz))
				sel = {"cat": "extra:" + ek, "idx": earr.size() - 1, "kind": "rect"}
			elif EXTRA_POINT_MAP.has(tool_id):
				var pk := str(EXTRA_POINT_MAP[tool_id])
				if not ex.has(pk):
					ex[pk] = []
				var parr2: Array = ex[pk]
				if tool_id == "zen_rock":
					parr2.append([int(pt.x), int(pt.y), 36])
				else:
					parr2.append([int(pt.x), int(pt.y)])
				sel = {"cat": "extra:" + pk, "idx": parr2.size() - 1, "kind": "point"}
			elif str(td.get("kind", "")) == "artifact":
				var atype := str(td["art_type"])
				var aarr: Array = bp["artifacts"]
				var moved := false
				if ForgeSchema.is_singleton_artifact(atype):
					for i in range(aarr.size()):
						if str(aarr[i][0]) == atype:
							aarr[i][1] = int(pt.x)
							aarr[i][2] = int(pt.y)
							sel = {"cat": "artifacts", "idx": i, "kind": "point"}
							moved = true
							toast_msg = "已將「%s」移至新位置（單例核心）。" % tlabel
							break
				if not moved:
					aarr.append([atype, int(pt.x), int(pt.y)])
					sel = {"cat": "artifacts", "idx": aarr.size() - 1, "kind": "point"}

	invalidate_verification()
	return {"ok": true, "msg": toast_msg, "changed": true}


static func _clamp_new_rect(center: Vector2, sz: Vector2) -> Array:
	var b := ForgeSchema.SAFE_BOUNDS
	var w := minf(sz.x, b.size.x)
	var h := minf(sz.y, b.size.y)
	var x := clampf(center.x - w * 0.5, b.position.x, b.end.x - w)
	var y := clampf(center.y - h * 0.5, b.position.y, b.end.y - h)
	return [int(round(x)), int(round(y)), int(round(w)), int(round(h))]


func pick_entity_at(loc: Vector2) -> Dictionary:
	if Vector2(float(bp["start"][0]), float(bp["start"][1])).distance_to(loc) <= 22.0:
		return {"cat": "start", "idx": 0, "kind": "point"}
	if Vector2(float(bp["goal"][0]), float(bp["goal"][1])).distance_to(loc) <= 28.0:
		return {"cat": "goal", "idx": 0, "kind": "point"}
	var sec: Array = bp["secret"]
	if sec.size() >= 2 and Vector2(float(sec[0]), float(sec[1])).distance_to(loc) <= 24.0:
		return {"cat": "secret", "idx": 0, "kind": "point"}
	var arts: Array = bp["artifacts"]
	for i in range(arts.size() - 1, -1, -1):
		if Vector2(float(arts[i][1]), float(arts[i][2])).distance_to(loc) <= 26.0:
			return {"cat": "artifacts", "idx": i, "kind": "point"}
	var ex: Dictionary = bp["extra"]
	if ex.has("star_switch"):
		var sw: Array = ex["star_switch"]
		if sw.size() >= 2 and Vector2(float(sw[0]), float(sw[1])).distance_to(loc) <= 24.0:
			return {"cat": "extra:star_switch", "idx": 0, "kind": "point"}
	for pk in ["plates", "fixed_pylons", "zen_rocks"]:
		if ex.has(pk):
			var arr_p: Array = ex[pk]
			for i in range(arr_p.size() - 1, -1, -1):
				var rad := float(arr_p[i][2]) if pk == "zen_rocks" else 24.0
				if Vector2(float(arr_p[i][0]), float(arr_p[i][1])).distance_to(loc) <= rad:
					return {"cat": "extra:" + pk, "idx": i, "kind": "point"}
	var lans: Array = bp["lanterns"]
	for i in range(lans.size() - 1, -1, -1):
		if Vector2(float(lans[i][0]), float(lans[i][1])).distance_to(loc) <= 18.0:
			return {"cat": "lanterns", "idx": i, "kind": "point"}
	var trs: Array = bp["trees"]
	for i in range(trs.size() - 1, -1, -1):
		if Vector2(float(trs[i][0]), float(trs[i][1])).distance_to(loc) <= 22.0:
			return {"cat": "trees", "idx": i, "kind": "point"}

	for cat_r in ["pillars", "walls"]:
		var arr_r: Array = bp[cat_r]
		for i in range(arr_r.size() - 1, -1, -1):
			var r := Rect2(float(arr_r[i][0]), float(arr_r[i][1]), float(arr_r[i][2]), float(arr_r[i][3]))
			if r.grow(4.0).has_point(loc):
				return {"cat": cat_r, "idx": i, "kind": "rect"}
	if ex.has("gate_rect"):
		var gr: Array = ex["gate_rect"]
		if gr.size() >= 4 and Rect2(float(gr[0]), float(gr[1]), float(gr[2]), float(gr[3])).grow(4.0).has_point(loc):
			return {"cat": "extra:gate_rect", "idx": 0, "kind": "rect"}
	if ex.has("star_gate_blocker"):
		var sgb: Array = ex["star_gate_blocker"]
		if sgb.size() >= 4 and Rect2(float(sgb[0]), float(sgb[1]), float(sgb[2]), float(sgb[3])).grow(4.0).has_point(loc):
			return {"cat": "extra:star_gate_blocker", "idx": 0, "kind": "rect"}
	for ek in ["thresholds", "divider_walls", "mountain_walls", "high_tide_rafts", "low_tide_floors", "wu_rects", "sun_bridges", "inner_gates", "portal_blockers"]:
		if ex.has(ek):
			var arr_e: Array = ex[ek]
			for i in range(arr_e.size() - 1, -1, -1):
				var r := Rect2(float(arr_e[i][0]), float(arr_e[i][1]), float(arr_e[i][2]), float(arr_e[i][3]))
				if r.grow(4.0).has_point(loc):
					return {"cat": "extra:" + ek, "idx": i, "kind": "rect"}
	var fls: Array = bp["floors"]
	for i in range(fls.size() - 1, -1, -1):
		var r := Rect2(float(fls[i][0]), float(fls[i][1]), float(fls[i][2]), float(fls[i][3]))
		if r.has_point(loc):
			return {"cat": "floors", "idx": i, "kind": "rect"}
	return {}


func _get_rect_array_ref(cat: String, idx: int) -> Array:
	if cat == "extra:gate_rect":
		return bp["extra"].get("gate_rect", [])
	if cat == "extra:star_gate_blocker":
		return bp["extra"].get("star_gate_blocker", [])
	if cat.begins_with("extra:"):
		var arr: Array = bp["extra"].get(cat.trim_prefix("extra:"), [])
		return arr[idx] if (idx >= 0 and idx < arr.size()) else []
	var arr_c: Array = bp.get(cat, [])
	return arr_c[idx] if (idx >= 0 and idx < arr_c.size()) else []


func get_selected_rect() -> Rect2:
	if sel.is_empty() or str(sel.get("kind", "")) != "rect":
		return Rect2()
	var raw := _get_rect_array_ref(str(sel["cat"]), int(sel["idx"]))
	if raw.size() < 4:
		return Rect2()
	return Rect2(float(raw[0]), float(raw[1]), float(raw[2]), float(raw[3]))


func get_selected_origin() -> Vector2:
	if sel.is_empty():
		return Vector2.ZERO
	if str(sel.get("kind", "")) == "rect":
		return get_selected_rect().position
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	if cat == "start":
		return Vector2(float(bp["start"][0]), float(bp["start"][1]))
	if cat == "goal":
		return Vector2(float(bp["goal"][0]), float(bp["goal"][1]))
	if cat == "secret" and (bp["secret"] as Array).size() >= 2:
		return Vector2(float(bp["secret"][0]), float(bp["secret"][1]))
	if cat == "artifacts":
		var arts: Array = bp.get("artifacts", [])
		if idx >= 0 and idx < arts.size():
			return Vector2(float(arts[idx][1]), float(arts[idx][2]))
	if cat == "extra:star_switch":
		var sw: Array = bp["extra"].get("star_switch", [])
		if sw.size() >= 2:
			return Vector2(float(sw[0]), float(sw[1]))
		return Vector2.ZERO
	if cat.begins_with("extra:"):
		var arr: Array = bp["extra"].get(cat.trim_prefix("extra:"), [])
		if idx >= 0 and idx < arr.size():
			return Vector2(float(arr[idx][0]), float(arr[idx][1]))
	var arr_p: Array = bp.get(cat, [])
	if idx >= 0 and idx < arr_p.size():
		return Vector2(float(arr_p[idx][0]), float(arr_p[idx][1]))
	return Vector2.ZERO


func move_selected_to(snapped_pt: Vector2) -> bool:
	if sel.is_empty():
		return false
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	var b := ForgeSchema.SAFE_BOUNDS
	if str(sel["kind"]) == "rect":
		var raw := _get_rect_array_ref(cat, idx)
		if raw.size() < 4:
			sel.clear()
			return false
		var nx := int(round(clampf(snapped_pt.x, b.position.x, b.end.x - float(raw[2]))))
		var ny := int(round(clampf(snapped_pt.y, b.position.y, b.end.y - float(raw[3]))))
		if int(raw[0]) == nx and int(raw[1]) == ny:
			return false
		raw[0] = nx
		raw[1] = ny
	else:
		var ix := int(round(clampf(snapped_pt.x, b.position.x + 12.0, b.end.x - 12.0)))
		var iy := int(round(clampf(snapped_pt.y, b.position.y + 12.0, b.end.y - 12.0)))
		if cat == "start":
			if int(bp["start"][0]) == ix and int(bp["start"][1]) == iy:
				return false
			bp["start"] = [ix, iy]
		elif cat == "goal":
			if int(bp["goal"][0]) == ix and int(bp["goal"][1]) == iy:
				return false
			bp["goal"] = [ix, iy]
		elif cat == "secret" and (bp["secret"] as Array).size() >= 2:
			if int(bp["secret"][0]) == ix and int(bp["secret"][1]) == iy:
				return false
			bp["secret"][0] = ix
			bp["secret"][1] = iy
		elif cat == "artifacts":
			var arts: Array = bp.get("artifacts", [])
			if idx < 0 or idx >= arts.size():
				sel.clear()
				return false
			if int(arts[idx][1]) == ix and int(arts[idx][2]) == iy:
				return false
			arts[idx][1] = ix
			arts[idx][2] = iy
		elif cat == "extra:star_switch":
			var sw: Array = bp["extra"].get("star_switch", [])
			if sw.size() < 2:
				sel.clear()
				return false
			if int(sw[0]) == ix and int(sw[1]) == iy:
				return false
			sw[0] = ix
			sw[1] = iy
		elif cat.begins_with("extra:"):
			var arr_e: Array = bp["extra"].get(cat.trim_prefix("extra:"), [])
			if idx < 0 or idx >= arr_e.size():
				sel.clear()
				return false
			if int(arr_e[idx][0]) == ix and int(arr_e[idx][1]) == iy:
				return false
			arr_e[idx][0] = ix
			arr_e[idx][1] = iy
		else:
			var arr_p: Array = bp.get(cat, [])
			if idx < 0 or idx >= arr_p.size():
				sel.clear()
				return false
			if int(arr_p[idx][0]) == ix and int(arr_p[idx][1]) == iy:
				return false
			arr_p[idx][0] = ix
			arr_p[idx][1] = iy
	invalidate_verification()
	return true


## 支援四角自由縮放（"tl" | "tr" | "bl" | "br"）
func resize_selected_corner(corner: String, snapped_pt: Vector2) -> bool:
	if sel.is_empty() or str(sel.get("kind", "")) != "rect":
		return false
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	var raw := _get_rect_array_ref(cat, idx)
	if raw.size() < 4:
		sel.clear()
		return false
	var b := ForgeSchema.SAFE_BOUNDS
	var min_s := 40.0
	if cat == "walls" or cat == "pillars" or cat == "extra:divider_walls" or cat == "extra:portal_blockers" or cat == "extra:inner_gates" or cat == "extra:star_gate_blocker":
		min_s = 18.0
	elif cat == "extra:gate_rect":
		min_s = 32.0
	elif cat == "extra:thresholds":
		min_s = 48.0
	var x0 := float(raw[0])
	var y0 := float(raw[1])
	var x1 := x0 + float(raw[2])
	var y1 := y0 + float(raw[3])
	match corner:
		"br":
			x1 = clampf(maxf(x0 + min_s, snapped_pt.x), b.position.x + min_s, b.end.x)
			y1 = clampf(maxf(y0 + min_s, snapped_pt.y), b.position.y + min_s, b.end.y)
		"tl":
			x0 = clampf(minf(x1 - min_s, snapped_pt.x), b.position.x, b.end.x - min_s)
			y0 = clampf(minf(y1 - min_s, snapped_pt.y), b.position.y, b.end.y - min_s)
		"tr":
			x1 = clampf(maxf(x0 + min_s, snapped_pt.x), b.position.x + min_s, b.end.x)
			y0 = clampf(minf(y1 - min_s, snapped_pt.y), b.position.y, b.end.y - min_s)
		"bl":
			x0 = clampf(minf(x1 - min_s, snapped_pt.x), b.position.x, b.end.x - min_s)
			y1 = clampf(maxf(y0 + min_s, snapped_pt.y), b.position.y + min_s, b.end.y)
		_:
			return false
	var nx := int(round(x0))
	var ny := int(round(y0))
	var nw := int(round(x1 - x0))
	var nh := int(round(y1 - y0))
	if int(raw[0]) == nx and int(raw[1]) == ny and int(raw[2]) == nw and int(raw[3]) == nh:
		return false
	raw[0] = nx
	raw[1] = ny
	raw[2] = nw
	raw[3] = nh
	invalidate_verification()
	return true


func nudge_selected(delta: Vector2) -> bool:
	if sel.is_empty():
		return false
	var target := get_selected_origin() + delta
	var pre_snap := bp.duplicate(true)
	if not move_selected_to(target):
		return false
	push_snapshot(pre_snap)
	return true


## R 鍵旋轉 90°（對調選中矩形之寬高並以原中心對齊）
func rotate_selected() -> Dictionary:
	if sel.is_empty() or str(sel.get("kind", "")) != "rect":
		return {"ok": false, "msg": "請先選取矩形石台或牆體再旋轉 90°。"}
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	var raw := _get_rect_array_ref(cat, idx)
	if raw.size() < 4:
		return {"ok": false, "msg": ""}
	var cx := float(raw[0]) + float(raw[2]) * 0.5
	var cy := float(raw[1]) + float(raw[3]) * 0.5
	var nw := float(raw[3])
	var nh := float(raw[2])
	var b := ForgeSchema.SAFE_BOUNDS
	nw = minf(nw, b.size.x)
	nh = minf(nh, b.size.y)
	var nx := int(round(clampf(cx - nw * 0.5, b.position.x, b.end.x - nw)))
	var ny := int(round(clampf(cy - nh * 0.5, b.position.y, b.end.y - nh)))
	if nx == int(raw[0]) and ny == int(raw[1]) and int(round(nw)) == int(raw[2]) and int(round(nh)) == int(raw[3]):
		return {"ok": false, "msg": "正方形物件旋轉前後尺寸相同。"}
	push_undo()
	raw[0] = nx
	raw[1] = ny
	raw[2] = int(round(nw))
	raw[3] = int(round(nh))
	invalidate_verification()
	return {"ok": true, "msg": "已旋轉 90°（%d×%d）。" % [int(raw[2]), int(raw[3])]}


## Ctrl+D 複製選中物件（向東南平移 24px 並遵守配額與單例規則）
func duplicate_selected() -> Dictionary:
	if sel.is_empty():
		return {"ok": false, "msg": "請先選取要複製的物件。"}
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	if cat in ["start", "goal", "secret", "extra:gate_rect", "extra:star_switch", "extra:star_gate_blocker"]:
		return {"ok": false, "msg": "起點、終點、殘頁、星盤與北門為單一核心，無法複製。"}
	var b := ForgeSchema.SAFE_BOUNDS
	if cat == "artifacts":
		var arts: Array = bp["artifacts"]
		if idx < 0 or idx >= arts.size():
			return {"ok": false, "msg": ""}
		var atype := str(arts[idx][0])
		if ForgeSchema.is_singleton_artifact(atype):
			return {"ok": false, "msg": "此器物為單例核心，無法重複複製。"}
		if arts.size() >= ForgeSchema.MAX_ARTIFACTS:
			return {"ok": false, "msg": "古器總數已達上限（%d 件）。" % ForgeSchema.MAX_ARTIFACTS}
		push_undo()
		var copy_a: Array = (arts[idx] as Array).duplicate(true)
		copy_a[1] = int(clampf(float(copy_a[1]) + 24.0, b.position.x + 12.0, b.end.x - 12.0))
		copy_a[2] = int(clampf(float(copy_a[2]) + 24.0, b.position.y + 12.0, b.end.y - 12.0))
		arts.append(copy_a)
		sel = {"cat": "artifacts", "idx": arts.size() - 1, "kind": "point"}
		invalidate_verification()
		return {"ok": true, "msg": "已複製選中器物。"}

	var arr: Array = bp["extra"].get(cat.trim_prefix("extra:"), []) if cat.begins_with("extra:") else bp.get(cat, [])
	if idx < 0 or idx >= arr.size():
		return {"ok": false, "msg": ""}
	var limit := _limit_for_cat(cat)
	if arr.size() >= limit:
		return {"ok": false, "msg": "此類物件已達上限（%d），無法繼續複製。" % limit}
	push_undo()
	var item: Array = (arr[idx] as Array).duplicate(true)
	if str(sel["kind"]) == "rect":
		item[0] = int(clampf(float(item[0]) + 24.0, b.position.x, b.end.x - float(item[2])))
		item[1] = int(clampf(float(item[1]) + 24.0, b.position.y, b.end.y - float(item[3])))
	else:
		item[0] = int(clampf(float(item[0]) + 24.0, b.position.x + 12.0, b.end.x - 12.0))
		item[1] = int(clampf(float(item[1]) + 24.0, b.position.y + 12.0, b.end.y - 12.0))
	arr.append(item)
	sel = {"cat": cat, "idx": arr.size() - 1, "kind": str(sel["kind"])}
	invalidate_verification()
	return {"ok": true, "msg": "已複製選中物件。"}


## M 鍵左右鏡射對稱（沿庭院中軸 x=480 翻轉座標，造鏡花水月／雙影／天鏡關卡極速省力！）
func mirror_selected_x() -> Dictionary:
	if sel.is_empty():
		return {"ok": false, "msg": "請先選取要左右鏡射的物件。"}
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	var b := ForgeSchema.SAFE_BOUNDS
	if str(sel["kind"]) == "rect":
		var raw := _get_rect_array_ref(cat, idx)
		if raw.size() < 4:
			return {"ok": false, "msg": ""}
		var nx := int(round(clampf(960.0 - (float(raw[0]) + float(raw[2])), b.position.x, b.end.x - float(raw[2]))))
		if nx == int(raw[0]):
			return {"ok": false, "msg": "此物件已置中於庭院中軸（x=480），無需鏡射。"}
		push_undo()
		raw[0] = nx
	else:
		var orig := get_selected_origin()
		var mx := clampf(960.0 - orig.x, b.position.x + 12.0, b.end.x - 12.0)
		if absf(mx - orig.x) < 0.5:
			return {"ok": false, "msg": "此物件已置中於庭院中軸（x=480），無需鏡射。"}
		var pre_snap := bp.duplicate(true)
		if not move_selected_to(Vector2(mx, orig.y)):
			return {"ok": false, "msg": "此物件已置中於庭院中軸（x=480），無需鏡射。"}
		push_snapshot(pre_snap)
		return {"ok": true, "msg": "已沿庭院中軸（x=480）左右鏡射。"}
	invalidate_verification()
	return {"ok": true, "msg": "已沿庭院中軸（x=480）左右鏡射。"}


## 切換選中物件之專屬屬性（雙色牆切換 t<->i、花木切換松／梅／柳、太湖石調整半徑）
func cycle_selected_property(delta: int = 1) -> Dictionary:
	if sel.is_empty():
		return {"ok": false, "msg": ""}
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	if cat == "walls":
		var ws: Array = bp.get("walls", [])
		if idx >= 0 and idx < ws.size() and (ws[idx] as Array).size() >= 5:
			push_undo()
			ws[idx][4] = "t" if str(ws[idx][4]) == "i" else "i"
			invalidate_verification()
			var nm := ForgeSchema.get_entity_display_name("walls", str(bp["mode"]), bp, idx)
			return {"ok": true, "msg": "已切換牆體為「%s」。" % nm}
	elif cat == "trees":
		var trs: Array = bp.get("trees", [])
		if idx >= 0 and idx < trs.size() and (trs[idx] as Array).size() >= 3:
			push_undo()
			var cur_i := TREE_KINDS.find(str(trs[idx][2]))
			var nxt_k: String = TREE_KINDS[posmod(cur_i + delta, TREE_KINDS.size())]
			trs[idx][2] = nxt_k
			invalidate_verification()
			var zh := {"pine": "青松", "plum": "紅梅", "willow": "垂柳"}
			return {"ok": true, "msg": "已更換樹種為「%s」。" % str(zh.get(nxt_k, nxt_k))}
	elif cat == "extra:zen_rocks":
		var zrs: Array = bp["extra"].get("zen_rocks", [])
		if idx >= 0 and idx < zrs.size() and (zrs[idx] as Array).size() >= 3:
			var nr := clampi(int(zrs[idx][2]) + delta * 6, 22, 54)
			if nr == int(zrs[idx][2]):
				return {"ok": false, "msg": "太湖奇岩半徑已達上下限（%dpx）。" % nr}
			push_undo()
			zrs[idx][2] = nr
			invalidate_verification()
			return {"ok": true, "msg": "已調整太湖奇岩半徑為 %dpx。" % nr}
	return {"ok": false, "msg": LocForge.tr_f("此物件無額外可切換屬性。")}


func get_selected_property_label() -> String:
	if sel.is_empty():
		return ""
	var cat := str(sel["cat"])
	if cat == "walls":
		return LocForge.tr_f("切換牆色 (T)")
	if cat == "trees":
		return LocForge.tr_f("更換樹種 (T)")
	if cat == "extra:zen_rocks":
		return LocForge.tr_f("岩徑調整 (±)")
	return ""


func delete_selected() -> Dictionary:
	if sel.is_empty():
		return {"ok": false, "msg": ""}
	var cat := str(sel["cat"])
	var idx := int(sel["idx"])
	if cat == "start" or cat == "goal" or cat == "extra:gate_rect":
		return {"ok": false, "msg": "起點、終點與北門為核心機關，不可移除（可直接拖曳改位）。"}
	if cat == "floors" and (bp["floors"] as Array).size() <= 1 and str(bp["mode"]) != "yin_yang":
		return {"ok": false, "msg": "至少須保留一座基礎石台。"}
	if str(bp["mode"]) == "yin_yang":
		if cat == "extra:wu_rects" and (bp["extra"].get("wu_rects", []) as Array).size() <= 1:
			return {"ok": false, "msg": "有無相生境至少須保留一座無域石台。"}
		if cat == "extra:thresholds" and (bp["extra"].get("thresholds", []) as Array).size() <= 1:
			return {"ok": false, "msg": "有無相生境至少須保留一座陰陽轉樞。"}
	push_undo()
	if cat == "secret":
		bp["secret"] = []
	elif cat == "extra:star_switch":
		bp["extra"].erase("star_switch")
	elif cat == "extra:star_gate_blocker":
		bp["extra"].erase("star_gate_blocker")
	elif cat.begins_with("extra:"):
		var arr: Array = bp["extra"].get(cat.trim_prefix("extra:"), [])
		if idx >= 0 and idx < arr.size():
			arr.remove_at(idx)
	else:
		var arr2: Array = bp.get(cat, [])
		if idx >= 0 and idx < arr2.size():
			arr2.remove_at(idx)
	sel.clear()
	invalidate_verification()
	return {"ok": true, "msg": "已移除選中物件。"}


static func _limit_for_cat(cat: String) -> int:
	match cat:
		"floors", "extra:low_tide_floors", "extra:high_tide_rafts", "extra:sun_bridges":
			return ForgeSchema.MAX_FLOORS
		"walls", "extra:wu_rects", "extra:mountain_walls", "extra:divider_walls", "extra:portal_blockers":
			return ForgeSchema.MAX_WALLS
		"extra:inner_gates":
			return 6
		"extra:thresholds":
			return ForgeSchema.MAX_THRESHOLDS
		"pillars":
			return ForgeSchema.MAX_PILLARS
		"lanterns":
			return ForgeSchema.MAX_LANTERNS
		"trees":
			return ForgeSchema.MAX_TREES
		"extra:fixed_pylons":
			return ForgeSchema.MAX_FIXED_PYLONS
		"extra:zen_rocks":
			return ForgeSchema.MAX_ZEN_ROCKS
		"extra:plates":
			return ForgeSchema.MAX_PLATES
		"artifacts":
			return ForgeSchema.MAX_ARTIFACTS
	return 16
