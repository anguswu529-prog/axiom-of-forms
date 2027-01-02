extends Node
## 全域進度、商業標配設定、12 枚文境成就印鑑與原子安全存檔單例（持久化至 user://axiom_save_v2.json）

const SAVE_PATH := "user://axiom_save_v2.json"
const TOTAL_CHAPTERS := 30
const DEMO_MAX_CHAPTER := 4
const IS_DEMO_BUILD := false
const MAX_SAVE_BYTES := 131072


static func is_demo_build() -> bool:
	return OS.has_feature("demo") or IS_DEMO_BUILD


static func get_playable_max_chapter() -> int:
	return mini(DEMO_MAX_CHAPTER, TOTAL_CHAPTERS) if is_demo_build() else TOTAL_CHAPTERS

const ACHIEVEMENT_DEFS: Array[Dictionary] = [
	{"id": "first_step", "seal": "初", "title": "初入方圓", "desc": "首度通關任意一境"},
	{"id": "half_journey", "seal": "半", "title": "涉水過半", "desc": "通關主線半數境域"},
	{"id": "summit_ascend", "seal": "頂", "title": "雲頂登臨", "desc": "全通主線並步上雲頂書閣"},
	{"id": "all_masters", "seal": "妙", "title": "天工妙手", "desc": "主線全境皆達基準步數"},
	{"id": "first_secret", "seal": "頁", "title": "殘頁初見", "desc": "尋獲首頁隱藏殘頁墨碑"},
	{"id": "all_secrets", "seal": "全", "title": "合卷大成", "desc": "收齊主線全數隱藏殘頁"},
	{"id": "zero_undo_clear", "seal": "定", "title": "落子無悔", "desc": "單境零悔步一次通關"},
	{"id": "speedrunner", "seal": "疾", "title": "行雲流水", "desc": "以全境速通計時模式登頂"},
	{"id": "forge_creator", "seal": "造", "title": "初試造景", "desc": "自訂庭院並完成作者自證"},
	{"id": "forge_challenger", "seal": "遊", "title": "品茗遊園", "desc": "通關任一道文境工坊關卡"},
	{"id": "beat_author", "seal": "藍", "title": "青出於藍", "desc": "於工坊關卡超越作者基準"},
	{"id": "ten_trials", "seal": "宗", "title": "十法宗師", "desc": "全數通關官方十法宗師試煉"},
]

signal settings_changed
signal input_device_changed(is_gamepad: bool)
signal progress_reset
signal achievement_unlocked(ach: Dictionary)

var unlocked_max: int = 1
var completed: Dictionary = {}        # chapter_id (String) -> { "best_actions": int, "cleared_at": String }
var secrets_found: Dictionary = {}    # chapter_id (String) -> true（十境隱藏殘頁墨碑探索紀錄）
var achievements: Dictionary = {}     # ach_id (String) -> true
var font_scale: float = 1.0           # 1.0 標準 | 1.12 放大
var show_grid_guide: bool = false     # 是否顯示庭院地板格線
var show_field_guides: bool = true    # 是否顯示幾何輔助導線與刻度
var rule_hint_mode: String = "quiet"  # "quiet" 沉浸淡出（預設） | "explicit" 常駐提示
var audio_enabled: bool = true        # 相容舊旗標（任一聲軌開啟即為 true）
var audio_volume: float = 0.85        # 相容舊總音量
var ambient_volume: float = 0.85      # 環境聲景（風聲／溪水／古琴散音）獨立音量
var sfx_volume: float = 0.85          # 互動擬音（步履／器物／法則／慶典）獨立音量
var display_mode: String = "windowed" # "windowed" | "borderless" | "fullscreen"
var reduce_motion: bool = false       # 減少動態（關閉鏡頭震動與法則頓幀彈衝）
var colorblind_marks: bool = false    # 色覺辨識強化紋樣與落點禁止符號
var show_par_challenge: bool = false  # 是否顯示步數計分挑戰（預設關閉）
var speedrun_timer_enabled: bool = false # 是否開啟十境速通計時
var best_speedrun_ms: int = 0         # 十境速通最快登頂紀錄（毫秒）
var use_gamepad_prompts: bool = false # 動態偵測最後有效輸入裝置（false=鍵盤 | true=手把）
var locale: String = "zh_TW"          # "zh_TW" | "en" | "ja" | "zh_CN"


func _ready() -> void:
	load_state()
	LocKit.set_locale(locale)
	apply_display_mode()


static func _safe_int(v: Variant, def_v: int) -> int:
	var t := typeof(v)
	if t != TYPE_INT and t != TYPE_FLOAT:
		return def_v
	var f := float(v)
	return int(round(clampf(f, -2147483000.0, 2147483000.0))) if is_finite(f) else def_v


static func _safe_float(v: Variant, def_v: float) -> float:
	var t := typeof(v)
	if t != TYPE_INT and t != TYPE_FLOAT:
		return def_v
	var f := float(v)
	return f if is_finite(f) else def_v


## 白名單清洗外部／歷史存檔之 completed 紀錄：僅保留合法章節 "1".."10" 與 best_actions >= 1
static func sanitize_completed_dict(raw: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return clean
	var src: Dictionary = raw
	for cid in range(1, TOTAL_CHAPTERS + 1):
		var key := str(cid)
		if not src.has(key) or typeof(src[key]) != TYPE_DICTIONARY:
			continue
		var entry: Dictionary = src[key]
		var best_i := _safe_int(entry.get("best_actions", -1), -1)
		if best_i < 1:
			continue
		var raw_at: Variant = entry.get("cleared_at", "")
		clean[key] = {
			"best_actions": mini(best_i, 99999),
			"cleared_at": (str(raw_at) if typeof(raw_at) == TYPE_STRING else "").left(32),
		}
	return clean


static func sanitize_secrets_dict(raw: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return clean
	var src: Dictionary = raw
	for cid in range(1, TOTAL_CHAPTERS + 1):
		var key := str(cid)
		if src.has(key) and typeof(src[key]) == TYPE_BOOL and bool(src[key]):
			clean[key] = true
	return clean


static func sanitize_achievements_dict(raw: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if typeof(raw) != TYPE_DICTIONARY:
		return clean
	var src: Dictionary = raw
	for def in ACHIEVEMENT_DEFS:
		var aid := str(def["id"])
		if src.has(aid) and typeof(src[aid]) == TYPE_BOOL and bool(src[aid]):
			clean[aid] = true
	return clean


var _load_corrupted: bool = false


func is_load_corrupted() -> bool:
	return _load_corrupted


func load_state() -> void:
	_load_corrupted = false
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null or file.get_length() > MAX_SAVE_BYTES:
		_load_corrupted = true
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		_load_corrupted = true
		return
	var d: Dictionary = parsed
	unlocked_max = clampi(_safe_int(d.get("unlocked_max", 1), 1), 1, TOTAL_CHAPTERS)
	completed = sanitize_completed_dict(d.get("completed", {}))
	secrets_found = sanitize_secrets_dict(d.get("secrets_found", {}))
	achievements = sanitize_achievements_dict(d.get("achievements", {}))
	font_scale = 1.12 if _safe_float(d.get("font_scale", 1.0), 1.0) > 1.05 else 1.0
	show_grid_guide = bool(d.get("show_grid_guide", false)) if typeof(d.get("show_grid_guide", false)) == TYPE_BOOL else false
	show_field_guides = bool(d.get("show_field_guides", true)) if typeof(d.get("show_field_guides", true)) == TYPE_BOOL else true
	var rmode_v: Variant = d.get("rule_hint_mode", "quiet")
	rule_hint_mode = "explicit" if (typeof(rmode_v) == TYPE_STRING and str(rmode_v) == "explicit") else "quiet"
	var legacy_on := bool(d.get("audio_enabled", true)) if typeof(d.get("audio_enabled", true)) == TYPE_BOOL else true
	audio_volume = clampf(_safe_float(d.get("audio_volume", 0.85 if legacy_on else 0.0), 0.85), 0.0, 1.0)
	ambient_volume = clampf(_safe_float(d.get("ambient_volume", audio_volume), audio_volume), 0.0, 1.0)
	sfx_volume = clampf(_safe_float(d.get("sfx_volume", audio_volume), audio_volume), 0.0, 1.0)
	audio_enabled = (ambient_volume > 0.01 or sfx_volume > 0.01)
	var dmode_v: Variant = d.get("display_mode", "windowed")
	var dmode_s := str(dmode_v) if typeof(dmode_v) == TYPE_STRING else "windowed"
	display_mode = dmode_s if dmode_s in ["windowed", "borderless", "fullscreen"] else "windowed"
	reduce_motion = bool(d.get("reduce_motion", false)) if typeof(d.get("reduce_motion", false)) == TYPE_BOOL else false
	colorblind_marks = bool(d.get("colorblind_marks", false)) if typeof(d.get("colorblind_marks", false)) == TYPE_BOOL else false
	show_par_challenge = bool(d.get("show_par_challenge", false)) if typeof(d.get("show_par_challenge", false)) == TYPE_BOOL else false
	speedrun_timer_enabled = bool(d.get("speedrun_timer_enabled", false)) if typeof(d.get("speedrun_timer_enabled", false)) == TYPE_BOOL else false
	best_speedrun_ms = clampi(_safe_int(d.get("best_speedrun_ms", 0), 0), 0, 86399999)
	var loc_v: Variant = d.get("locale", "zh_TW")
	var loc_s := str(loc_v) if typeof(loc_v) == TYPE_STRING else "zh_TW"
	locale = loc_s if loc_s in LocKit.SUPPORTED_LOCALES else "zh_TW"
	LocKit.set_locale(locale)


## 原子寫入（先寫 .tmp 再更名替換；若讀檔毀損則維持唯讀護盾絕不覆寫原檔，直至明確清除存檔）
func save_state() -> void:
	if _load_corrupted:
		return
	var payload := {
		"unlocked_max": unlocked_max,
		"completed": completed,
		"secrets_found": secrets_found,
		"achievements": achievements,
		"font_scale": font_scale,
		"show_grid_guide": show_grid_guide,
		"show_field_guides": show_field_guides,
		"rule_hint_mode": rule_hint_mode,
		"audio_enabled": audio_enabled,
		"audio_volume": maxf(ambient_volume, sfx_volume),
		"ambient_volume": ambient_volume,
		"sfx_volume": sfx_volume,
		"display_mode": display_mode,
		"reduce_motion": reduce_motion,
		"colorblind_marks": colorblind_marks,
		"show_par_challenge": show_par_challenge,
		"speedrun_timer_enabled": speedrun_timer_enabled,
		"best_speedrun_ms": best_speedrun_ms,
		"locale": locale,
	}
	var tmp_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		return
	var json_str := JSON.stringify(payload, "\t")
	file.store_string(json_str)
	file.flush()
	file.close()
	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	var abs_dst := ProjectSettings.globalize_path(SAVE_PATH)
	if DirAccess.rename_absolute(abs_tmp, abs_dst) != OK:
		var fb := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if fb != null:
			fb.store_string(json_str)
			fb.flush()
			fb.close()
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(abs_tmp)
	var sb := get_node_or_null("/root/SteamBridge")
	if sb != null and sb.has_method("sync_save_to_cloud"):
		sb.call("sync_save_to_cloud", "axiom_save_v2.json", json_str)


func apply_display_mode() -> void:
	if DisplayServer.get_name() == "headless":
		return
	match display_mode:
		"fullscreen":
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		"borderless":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)


func cycle_display_mode_hotkey() -> void:
	var next_m := "borderless" if display_mode == "windowed" else "windowed"
	set_display_mode(next_m)


func cycle_display_mode_all() -> void:
	var order: Array[String] = ["windowed", "borderless", "fullscreen"]
	var idx := order.find(display_mode)
	set_display_mode(order[(idx + 1) % order.size()])


func set_display_mode(mode: String) -> void:
	if not (mode in ["windowed", "borderless", "fullscreen"]):
		mode = "windowed"
	display_mode = mode
	apply_display_mode()
	save_state()
	settings_changed.emit()


func mark_chapter_cleared(chapter_id: int, actions: int, undo_used: bool = true) -> void:
	if chapter_id < 1 or chapter_id > TOTAL_CHAPTERS:
		return
	var key := str(chapter_id)
	var prev_best := 999999
	if completed.has(key) and typeof(completed[key]) == TYPE_DICTIONARY:
		var raw_prev := _safe_int((completed[key] as Dictionary).get("best_actions", 999999), 999999)
		if raw_prev >= 1:
			prev_best = raw_prev
	var dt := Time.get_datetime_dict_from_system()
	var stamp := "%04d-%02d-%02d %02d:%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute]
	completed[key] = {
		"best_actions": mini(prev_best, maxi(1, actions)),
		"cleared_at": stamp,
	}
	if chapter_id < TOTAL_CHAPTERS:
		unlocked_max = maxi(unlocked_max, chapter_id + 1)
	unlock_achievement("first_step", false)
	if get_cleared_count() >= int(TOTAL_CHAPTERS / 2):
		unlock_achievement("half_journey", false)
	if not undo_used:
		unlock_achievement("zero_undo_clear", false)
	save_state()


func is_chapter_cleared(chapter_id: int) -> bool:
	var key := str(chapter_id)
	return completed.has(key) and typeof(completed[key]) == TYPE_DICTIONARY


func get_continue_chapter() -> int:
	var max_ch := get_playable_max_chapter()
	for i in range(1, max_ch + 1):
		if not is_chapter_cleared(i):
			return i
	return 1


func get_cleared_count() -> int:
	var count := 0
	for i in range(1, TOTAL_CHAPTERS + 1):
		if is_chapter_cleared(i):
			count += 1
	return count


## 依最佳空間操作步數與本章基準步數評定雅評等級（天工妙手／巧構圓融／初悟文心）
func get_chapter_rating(chapter_id: int, par_actions: int) -> Dictionary:
	var key := str(chapter_id)
	if not completed.has(key) or typeof(completed[key]) != TYPE_DICTIONARY:
		return {"tier": "none", "title": "", "best": 0, "par": par_actions}
	var best := _safe_int((completed[key] as Dictionary).get("best_actions", 999), 999)
	return rate_actions(best, par_actions)


static func rate_actions(actions: int, par_actions: int) -> Dictionary:
	if actions <= par_actions:
		return {"tier": "master", "title": "天工妙手", "best": actions, "par": par_actions}
	if actions <= par_actions + 4:
		return {"tier": "adept", "title": "巧構圓融", "best": actions, "par": par_actions}
	return {"tier": "cleared", "title": "初悟文心", "best": actions, "par": par_actions}


func set_font_scale(scale_val: float) -> void:
	font_scale = 1.12 if scale_val > 1.05 else 1.0
	save_state()
	settings_changed.emit()


func set_locale(loc: String) -> void:
	var target := loc if loc in LocKit.SUPPORTED_LOCALES else "zh_TW"
	if locale == target:
		return
	locale = target
	LocKit.set_locale(locale)
	save_state()
	settings_changed.emit()


func cycle_locale() -> void:
	var idx := LocKit.SUPPORTED_LOCALES.find(locale)
	var nxt := LocKit.SUPPORTED_LOCALES[(idx + 1) % LocKit.SUPPORTED_LOCALES.size()]
	set_locale(nxt)


func set_grid_guide(enabled: bool) -> void:
	show_grid_guide = enabled
	save_state()
	settings_changed.emit()


func set_field_guides(enabled: bool) -> void:
	show_field_guides = enabled
	save_state()
	settings_changed.emit()


func set_rule_hint_mode(mode: String) -> void:
	rule_hint_mode = "explicit" if mode == "explicit" else "quiet"
	save_state()
	settings_changed.emit()


func set_audio_volume(vol: float) -> void:
	var c := clampf(vol, 0.0, 1.0)
	audio_volume = c
	ambient_volume = c
	sfx_volume = c
	audio_enabled = c > 0.01
	save_state()
	settings_changed.emit()


func set_ambient_volume(vol: float) -> void:
	ambient_volume = clampf(vol, 0.0, 1.0)
	audio_volume = maxf(ambient_volume, sfx_volume)
	audio_enabled = audio_volume > 0.01
	save_state()
	settings_changed.emit()


func set_sfx_volume(vol: float) -> void:
	sfx_volume = clampf(vol, 0.0, 1.0)
	audio_volume = maxf(ambient_volume, sfx_volume)
	audio_enabled = audio_volume > 0.01
	save_state()
	settings_changed.emit()


func set_reduce_motion(enabled: bool) -> void:
	reduce_motion = enabled
	save_state()
	settings_changed.emit()


func set_colorblind_marks(enabled: bool) -> void:
	colorblind_marks = enabled
	save_state()
	settings_changed.emit()


func set_par_challenge(enabled: bool) -> void:
	show_par_challenge = enabled
	save_state()
	settings_changed.emit()


func set_speedrun_timer(enabled: bool) -> void:
	speedrun_timer_enabled = enabled
	save_state()
	settings_changed.emit()


func record_speedrun_clear(elapsed_ms: int) -> void:
	if elapsed_ms <= 0:
		return
	if best_speedrun_ms <= 0 or elapsed_ms < best_speedrun_ms:
		best_speedrun_ms = elapsed_ms
	unlock_achievement("speedrunner", false)
	save_state()


func set_input_device_gamepad(is_gp: bool) -> void:
	if use_gamepad_prompts == is_gp:
		return
	use_gamepad_prompts = is_gp
	input_device_changed.emit(is_gp)


func get_master_count(all_levels: Array) -> int:
	var cnt := 0
	for lv in all_levels:
		var cid: int = int(lv["id"])
		var r := get_chapter_rating(cid, int(lv.get("par_actions", 8)))
		if str(r["tier"]) == "master":
			cnt += 1
	return cnt


func get_first_non_master_chapter(all_levels: Array) -> int:
	for lv in all_levels:
		var cid: int = int(lv["id"])
		var r := get_chapter_rating(cid, int(lv.get("par_actions", 8)))
		if str(r["tier"]) != "master":
			return cid
	return 1


func mark_secret_found(chapter_id: int) -> bool:
	if chapter_id < 1 or chapter_id > TOTAL_CHAPTERS:
		return false
	var key := str(chapter_id)
	if bool(secrets_found.get(key, false)):
		return false
	secrets_found[key] = true
	unlock_achievement("first_secret", false)
	if get_secrets_count() >= TOTAL_CHAPTERS:
		unlock_achievement("all_secrets", false)
	save_state()
	return true


func is_secret_found(chapter_id: int) -> bool:
	return bool(secrets_found.get(str(chapter_id), false))


func get_secrets_count() -> int:
	var cnt := 0
	for i in range(1, TOTAL_CHAPTERS + 1):
		if is_secret_found(i):
			cnt += 1
	return cnt


func unlock_achievement(ach_id: String, persist: bool = true) -> bool:
	if bool(achievements.get(ach_id, false)):
		return false
	for def in ACHIEVEMENT_DEFS:
		if str(def["id"]) == ach_id:
			achievements[ach_id] = true
			if persist:
				save_state()
			achievement_unlocked.emit(def)
			return true
	return false


func is_achievement_unlocked(ach_id: String) -> bool:
	return bool(achievements.get(ach_id, false))


func get_achievements_count() -> int:
	var cnt := 0
	for def in ACHIEVEMENT_DEFS:
		if is_achievement_unlocked(str(def["id"])):
			cnt += 1
	return cnt


func evaluate_campaign_achievements(all_levels: Array) -> void:
	if get_cleared_count() >= 1:
		unlock_achievement("first_step", false)
	if get_cleared_count() >= int(TOTAL_CHAPTERS / 2):
		unlock_achievement("half_journey", false)
	if get_master_count(all_levels) >= TOTAL_CHAPTERS:
		unlock_achievement("all_masters", false)
	if get_secrets_count() >= 1:
		unlock_achievement("first_secret", false)
	if get_secrets_count() >= TOTAL_CHAPTERS:
		unlock_achievement("all_secrets", false)
	save_state()


func reset_all_progress() -> void:
	_load_corrupted = false
	unlocked_max = 1
	completed.clear()
	secrets_found.clear()
	achievements.clear()
	best_speedrun_ms = 0
	save_state()
	progress_reset.emit()
