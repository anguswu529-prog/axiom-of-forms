class_name ChapterStreamer
extends RefCounted
## 無縫世界三章滑動串流載入器：永遠僅常駐 [前一境, 當前境, 下一境]（預覽模式僅常駐 1 境），快取常駐清單與預排序地板

signal chapter_loaded(chapter_id: int, level: Dictionary)
signal chapter_unloaded(chapter_id: int)

var total_chapters: int = GameState.TOTAL_CHAPTERS
var active_chapter: int = 1
var window_radius: int = 1 # 1 = 遊玩模式 [前, 現, 後] 最多 3 章；0 = 標題／選關預覽模式僅 1 章

var resident_levels: Dictionary = {}   # int -> Dictionary（僅含視窗內章節）
var resident_states: Dictionary = {}   # int -> Dictionary（僅含視窗內章節）
var cleared_flags: Dictionary = {}     # int -> bool（輕量全旅通關表）
var preserved_bridges: Dictionary = {} # int -> bool（已通關章節按 R 復位後仍維持北門雲橋開放）
var action_records: Dictionary = {}    # int -> int（輕量步數／操作記錄）

var _cached_resident_array: Array[Dictionary] = []
var _resident_dirty: bool = true


func reset_streamer(start_chapter: int = 1, radius: int = 1) -> void:
	var old_ids := resident_levels.keys()
	for oid in old_ids:
		_evict_chapter(int(oid))
	cleared_flags.clear()
	preserved_bridges.clear()
	action_records.clear()
	_resident_dirty = true
	window_radius = clampi(radius, 0, 1)
	update_window(start_chapter)


## 依目前所在章節與串流半徑更新常駐視窗：自動載入新進相鄰章節，並即刻卸載並釋放視窗外章節
func update_window(center_chapter: int, radius_override: int = -1) -> void:
	active_chapter = clampi(center_chapter, 1, total_chapters)
	if radius_override >= 0:
		window_radius = clampi(radius_override, 0, 1)

	var keep: Dictionary = {}
	var lo := maxi(1, active_chapter - window_radius)
	var hi := mini(total_chapters, active_chapter + window_radius)
	for cid in range(lo, hi + 1):
		keep[cid] = true

	var current_ids := resident_levels.keys()
	for cid_v in current_ids:
		var cid: int = int(cid_v)
		if not keep.has(cid):
			_evict_chapter(cid)

	for cid in range(lo, hi + 1):
		if not resident_levels.has(cid):
			_load_chapter(cid)
		elif cid != active_chapter and is_bridge_unlocked(cid) and resident_states.has(cid):
			var mode_r := str((resident_levels[cid] as Dictionary).get("mode", ""))
			var st_r: Dictionary = resident_states[cid]
			if mode_r == "yin_yang":
				# 僅自北境（cid < active_chapter）南返時開北口（無態）；自南境（cid > active_chapter）北行須維持有態以暢通南門！
				st_r["polarity"] = "wu" if cid < active_chapter else "you"
			elif mode_r == "split_unite":
				st_r["gate_open"] = true


static func _attach_sorted_floors(lv: Dictionary) -> void:
	if lv.has("_sorted_floors") or lv.is_read_only():
		return
	var fls: Array[Rect2] = []
	for fl in lv.get("floors", []):
		fls.append(fl as Rect2)
	fls.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.end.y < b.end.y)
	lv["_sorted_floors"] = fls


func _load_chapter(cid: int) -> void:
	var lv := CourtyardLevels.get_level(cid)
	_attach_sorted_floors(lv)
	var st := SpatialRules.create_initial_state(lv)
	if bool(cleared_flags.get(cid, false)):
		st["cleared"] = true
		st["goal_unlocked"] = true
	elif bool(preserved_bridges.get(cid, false)):
		st["bridge_preserved"] = true
	if bool(cleared_flags.get(cid, false)) or bool(preserved_bridges.get(cid, false)):
		# 第肆境（有無相生）若已通關或已保留北橋，僅自第伍境南返重載時須維持北出口「無」態，自南境北上須維持「有」態！
		if str(lv.get("mode", "")) == "yin_yang":
			st["polarity"] = "wu" if cid < active_chapter else "you"
		elif str(lv.get("mode", "")) == "split_unite":
			st["gate_open"] = true
	if action_records.has(cid):
		st["actions"] = int(action_records[cid])
	resident_levels[cid] = lv
	resident_states[cid] = st
	_resident_dirty = true
	chapter_loaded.emit(cid, lv)


func _evict_chapter(cid: int) -> void:
	if resident_states.has(cid):
		var st: Dictionary = resident_states[cid]
		if bool(st.get("cleared", false)):
			cleared_flags[cid] = true
		action_records[cid] = int(st.get("actions", 0))
	resident_levels.erase(cid)
	resident_states.erase(cid)
	_resident_dirty = true
	chapter_unloaded.emit(cid)


func reload_chapter_clean(cid: int, preserve_bridge: bool = false) -> void:
	if cid == ForgeSchema.CUSTOM_CHAPTER_ID and resident_levels.has(cid):
		var lv_c: Dictionary = resident_levels[cid]
		resident_states[cid] = SpatialRules.create_initial_state(lv_c)
		cleared_flags[cid] = false
		action_records[cid] = 0
		return
	var keep_bridge := preserve_bridge and is_bridge_unlocked(cid)
	cleared_flags[cid] = false
	if keep_bridge:
		preserved_bridges[cid] = true
	else:
		preserved_bridges.erase(cid)
	action_records[cid] = 0
	if resident_levels.has(cid):
		var lv: Dictionary = resident_levels[cid]
		var fresh_st := SpatialRules.create_initial_state(lv)
		if keep_bridge:
			fresh_st["bridge_preserved"] = true
		resident_states[cid] = fresh_st
	else:
		update_window(cid)


func clear_progress_from(min_cid: int) -> void:
	for i in range(min_cid, total_chapters + 1):
		if resident_levels.has(i):
			resident_levels.erase(i)
			resident_states.erase(i)
			chapter_unloaded.emit(i)
		cleared_flags.erase(i)
		preserved_bridges.erase(i)
		action_records.erase(i)
	_resident_dirty = true


## 載入單獨自訂工坊關卡（支援同法則就地更新，免除拖曳編輯期間重複重建水鏡著色器節點）
func load_custom_level(lv: Dictionary, preserve_water_if_same_mode: bool = false) -> void:
	var cid := int(lv.get("id", ForgeSchema.CUSTOM_CHAPTER_ID))
	_attach_sorted_floors(lv)
	if preserve_water_if_same_mode and resident_levels.size() == 1 and resident_levels.has(cid):
		var prev_lv: Dictionary = resident_levels[cid]
		if str(prev_lv.get("mode", "")) == str(lv.get("mode", "")):
			active_chapter = cid
			window_radius = 0
			resident_levels[cid] = lv
			resident_states[cid] = SpatialRules.create_initial_state(lv)
			cleared_flags[cid] = false
			preserved_bridges.erase(cid)
			action_records[cid] = 0
			_resident_dirty = true
			return

	var old_ids := resident_levels.keys()
	for oid in old_ids:
		_evict_chapter(int(oid))
	active_chapter = cid
	window_radius = 0
	var st := SpatialRules.create_initial_state(lv)
	resident_levels[cid] = lv
	resident_states[cid] = st
	cleared_flags[cid] = false
	preserved_bridges.erase(cid)
	action_records[cid] = 0
	_resident_dirty = true
	chapter_loaded.emit(cid, lv)


func mark_cleared(cid: int, actions: int = -1) -> void:
	cleared_flags[cid] = true
	preserved_bridges[cid] = true
	if actions >= 0:
		action_records[cid] = actions
	if resident_states.has(cid):
		var st: Dictionary = resident_states[cid]
		st["cleared"] = true
		st["goal_unlocked"] = true
		if cid != active_chapter and resident_levels.has(cid):
			var mode_c := str((resident_levels[cid] as Dictionary).get("mode", ""))
			if mode_c == "yin_yang":
				st["polarity"] = "wu" if cid < active_chapter else "you"
			elif mode_c == "split_unite":
				st["gate_open"] = true


func is_cleared(cid: int) -> bool:
	if resident_states.has(cid) and bool((resident_states[cid] as Dictionary).get("cleared", false)):
		return true
	return bool(cleared_flags.get(cid, false))


func is_bridge_unlocked(cid: int) -> bool:
	return is_cleared(cid) or bool(preserved_bridges.get(cid, false))


func get_resident_ids() -> Array[int]:
	var ids: Array[int] = []
	for k in resident_levels.keys():
		ids.append(int(k))
	ids.sort()
	return ids


func get_resident_levels_array() -> Array[Dictionary]:
	if _resident_dirty:
		_cached_resident_array.clear()
		for cid in get_resident_ids():
			_cached_resident_array.append(resident_levels[cid])
		_resident_dirty = false
	return _cached_resident_array


func get_active_level() -> Dictionary:
	if not resident_levels.has(active_chapter):
		update_window(active_chapter)
	return resident_levels[active_chapter]


func get_active_state() -> Dictionary:
	if not resident_states.has(active_chapter):
		update_window(active_chapter)
	return resident_states[active_chapter]


func get_level_if_loaded(cid: int) -> Dictionary:
	return resident_levels.get(cid, {})


func get_state_if_loaded(cid: int) -> Dictionary:
	return resident_states.get(cid, {})
