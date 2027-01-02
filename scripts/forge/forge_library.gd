class_name ForgeLibrary
extends RefCounted
## 《文境造景・Axiom Forge》本機工坊卷軸書架（持久化至 user://axiom_forge_library.json，與主線存檔隔離）
## 內建涵蓋全十種空間法則之 10 道原創「官方宗師試煉」，採緊湊 JSON 原子寫入與壞檔唯讀保護

const LIB_PATH := "user://axiom_forge_library.json"
const MAX_LIB_BYTES := 1048576
const MAX_CUSTOM_ENTRIES := 48

static var _cached_entries: Array[Dictionary] = []
static var _builtin_records: Dictionary = {} # official_id -> { player_best_actions, player_best_time_ms, player_secret_found }
static var _builtin_blueprints_cache: Array[Dictionary] = []
static var _loaded: bool = false
static var _load_corrupted: bool = false


static func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_load_from_disk()


static func is_load_corrupted() -> bool:
	_ensure_loaded()
	return _load_corrupted


static func reset_corrupted_library() -> void:
	_loaded = true
	_load_corrupted = false
	_cached_entries.clear()
	_builtin_records.clear()
	_save_to_disk()


static func get_all_entries() -> Array[Dictionary]:
	_ensure_loaded()
	var out: Array[Dictionary] = []
	for b in get_builtin_entries():
		out.append(b)
	for e in _cached_entries:
		out.append(e.duplicate(true))
	return out


static func get_official_total_count() -> int:
	_ensure_loaded()
	if _builtin_blueprints_cache.is_empty():
		_builtin_blueprints_cache = _build_builtin_blueprints()
	return _builtin_blueprints_cache.size()


static func get_official_cleared_count() -> int:
	_ensure_loaded()
	if _builtin_blueprints_cache.is_empty():
		_builtin_blueprints_cache = _build_builtin_blueprints()
	var cnt := 0
	for b in _builtin_blueprints_cache:
		var bid := str(b["id"])
		var rec: Dictionary = _builtin_records.get(bid, {})
		if int(rec.get("player_best_time_ms", 0)) > 0:
			cnt += 1
	return cnt


static func save_entry(raw_bp: Dictionary, is_imported: bool = false) -> Dictionary:
	_ensure_loaded()
	var bp := ForgeSchema.sanitize_blueprint(raw_bp)
	var eid := str(bp["id"])
	if eid.begins_with("official_"):
		eid = "custom_%d_%d" % [Time.get_unix_time_from_system(), randi() % 9999]
		bp["id"] = eid

	var dt := Time.get_datetime_dict_from_system()
	var stamp := "%04d-%02d-%02d %02d:%02d" % [dt.year, dt.month, dt.day, dt.hour, dt.minute]

	var found_idx := -1
	for i in range(_cached_entries.size()):
		if str(_cached_entries[i].get("id", "")) == eid:
			found_idx = i
			break

	var entry: Dictionary = {
		"id": eid,
		"builtin": false,
		"imported": is_imported,
		"updated_at": stamp,
		"blueprint": bp,
		"player_best_actions": 0,
		"player_best_time_ms": 0,
		"player_secret_found": false,
	}
	if found_idx >= 0:
		var prev: Dictionary = _cached_entries[found_idx]
		entry["imported"] = bool(prev.get("imported", is_imported))
		var prev_bp: Dictionary = prev.get("blueprint", {})
		if ForgeSchema.compute_blueprint_hash(prev_bp) == ForgeSchema.compute_blueprint_hash(bp):
			entry["player_best_actions"] = int(prev.get("player_best_actions", 0))
			entry["player_best_time_ms"] = int(prev.get("player_best_time_ms", 0))
			entry["player_secret_found"] = bool(prev.get("player_secret_found", false))
		_cached_entries[found_idx] = entry
	else:
		_cached_entries.push_front(entry)
		while _cached_entries.size() > MAX_CUSTOM_ENTRIES:
			_cached_entries.pop_back()
	_save_to_disk()
	return entry.duplicate(true)


static func delete_entry(entry_id: String) -> bool:
	_ensure_loaded()
	if entry_id.begins_with("official_"):
		return false
	for i in range(_cached_entries.size()):
		if str(_cached_entries[i].get("id", "")) == entry_id:
			_cached_entries.remove_at(i)
			_save_to_disk()
			return true
	return false


static func record_play_clear(entry_id: String, actions: int, time_ms: int, secret_found: bool) -> void:
	_ensure_loaded()
	if entry_id.begins_with("official_"):
		var prev_b: Dictionary = _builtin_records.get(entry_id, {})
		var prev_ba := int(prev_b.get("player_best_actions", 0))
		var prev_bt := int(prev_b.get("player_best_time_ms", 0))
		var prev_bs := bool(prev_b.get("player_secret_found", false))
		_builtin_records[entry_id] = {
			"player_best_actions": actions if prev_bt <= 0 else mini(prev_ba, actions),
			"player_best_time_ms": time_ms if prev_bt <= 0 else mini(prev_bt, time_ms),
			"player_secret_found": prev_bs or secret_found,
		}
		_save_to_disk()
		return
	for i in range(_cached_entries.size()):
		if str(_cached_entries[i].get("id", "")) == entry_id:
			var e: Dictionary = _cached_entries[i]
			var prev_a := int(e.get("player_best_actions", 0))
			var prev_t := int(e.get("player_best_time_ms", 0))
			e["player_best_actions"] = actions if prev_t <= 0 else mini(prev_a, actions)
			e["player_best_time_ms"] = time_ms if prev_t <= 0 else mini(prev_t, time_ms)
			if secret_found:
				e["player_secret_found"] = true
			_cached_entries[i] = e
			_save_to_disk()
			return


static func _load_from_disk() -> void:
	_cached_entries.clear()
	_builtin_records.clear()
	_load_corrupted = false
	if not FileAccess.file_exists(LIB_PATH):
		return
	var f := FileAccess.open(LIB_PATH, FileAccess.READ)
	if f == null or f.get_length() > MAX_LIB_BYTES:
		_load_corrupted = true
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	var raw_list: Array = []
	if typeof(parsed) == TYPE_ARRAY:
		raw_list = parsed as Array
	elif typeof(parsed) == TYPE_DICTIONARY:
		var root_d: Dictionary = parsed
		if root_d.has("entries"):
			if typeof(root_d["entries"]) != TYPE_ARRAY:
				_load_corrupted = true
				return
			raw_list = root_d["entries"] as Array
		if root_d.has("builtin_records"):
			if typeof(root_d["builtin_records"]) != TYPE_DICTIONARY:
				_load_corrupted = true
				return
			var raw_br: Dictionary = root_d["builtin_records"]
			for k in raw_br.keys():
				var ks := str(k)
				if ks.begins_with("official_") and typeof(raw_br[k]) == TYPE_DICTIONARY:
					var rd: Dictionary = raw_br[k]
					_builtin_records[ks] = {
						"player_best_actions": clampi(ForgeSchema.safe_int(rd.get("player_best_actions", 0), 0), 0, 9999),
						"player_best_time_ms": clampi(ForgeSchema.safe_int(rd.get("player_best_time_ms", 0), 0), 0, 3599999),
						"player_secret_found": bool(rd.get("player_secret_found", false)),
					}
	else:
		_load_corrupted = true
		return

	for raw_e in raw_list:
		if _cached_entries.size() >= MAX_CUSTOM_ENTRIES:
			break
		if typeof(raw_e) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = raw_e
		var bp := ForgeSchema.sanitize_blueprint(d.get("blueprint", {}))
		var eid := str(bp["id"])
		if eid.begins_with("official_"):
			continue
		_cached_entries.append({
			"id": eid,
			"builtin": false,
			"imported": bool(d.get("imported", false)),
			"updated_at": str(d.get("updated_at", "")).left(24),
			"blueprint": bp,
			"player_best_actions": clampi(ForgeSchema.safe_int(d.get("player_best_actions", 0), 0), 0, 9999),
			"player_best_time_ms": clampi(ForgeSchema.safe_int(d.get("player_best_time_ms", 0), 0), 0, 3599999),
			"player_secret_found": bool(d.get("player_secret_found", false)),
		})


## 無縮排緊湊 JSON＋原子寫入（48 關全滿仍遠小於 1MB，且讀檔毀損時絕不覆寫原檔）
static func _save_to_disk() -> void:
	if _load_corrupted:
		return
	var payload := {
		"v": 2,
		"entries": _cached_entries,
		"builtin_records": _builtin_records,
	}
	var raw_json := JSON.stringify(payload)
	var tmp_path := LIB_PATH + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(raw_json)
	f.flush()
	f.close()
	var abs_tmp := ProjectSettings.globalize_path(tmp_path)
	var abs_dst := ProjectSettings.globalize_path(LIB_PATH)
	if DirAccess.rename_absolute(abs_tmp, abs_dst) != OK:
		var fb := FileAccess.open(LIB_PATH, FileAccess.WRITE)
		if fb != null:
			fb.store_string(raw_json)
			fb.flush()
			fb.close()
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(abs_tmp)


static func _seal_official_bp(bp: Dictionary, actions: int, time_ms: int, secret_ok: bool) -> Dictionary:
	var clean := ForgeSchema.sanitize_blueprint(bp)
	var v_hash := ForgeSchema.compute_blueprint_hash(clean)
	clean["author_verified"] = true
	clean["author_actions"] = actions
	clean["author_time_ms"] = time_ms
	clean["author_secret_cleared"] = secret_ok
	clean["verified_hash"] = v_hash
	clean["bench_seal"] = ForgeSchema.compute_benchmark_seal(v_hash, actions, time_ms, secret_ok)
	return clean


static func _wrap_builtin(bp: Dictionary) -> Dictionary:
	_ensure_loaded()
	var bid := str(bp["id"])
	var rec: Dictionary = _builtin_records.get(bid, {})
	return {
		"id": bid,
		"builtin": true,
		"imported": false,
		"updated_at": "十法宗師試煉",
		"blueprint": bp,
		"player_best_actions": int(rec.get("player_best_actions", 0)),
		"player_best_time_ms": int(rec.get("player_best_time_ms", 0)),
		"player_secret_found": bool(rec.get("player_secret_found", false)),
	}


## 全十法 10 道原創「官方宗師試煉」（每種空間法則各一關，全數具反逃課幾何、隱藏殘頁與實證基準；快取藍圖避免重複雜湊）
static func get_builtin_entries() -> Array[Dictionary]:
	if _builtin_blueprints_cache.is_empty():
		_builtin_blueprints_cache = _build_builtin_blueprints()
	var out: Array[Dictionary] = []
	for bp in _builtin_blueprints_cache:
		out.append(_wrap_builtin(bp.duplicate(true)))
	return out


static func _build_builtin_blueprints() -> Array[Dictionary]:
	# 壹・方圓造地：《方圓錯步》（實石執器下三段 128px 雲海接力，須每段攜雙器登島回收並於西北孤嶼另行雙器西渡！）
	var bp_01 := _seal_official_bp({
		"v": 1,
		"id": "official_fangyuan_steps",
		"mode": "fang_yuan",
		"title": "方圓錯步",
		"author": "文境工坊・宗師",
		"quote": "實石立身，方圓接力，三段錯步渡雲海。",
		"start": [160, 444],
		"goal": [760, 124],
		"floors": [
			[80, 384, 196, 108],
			[398, 376, 136, 112],
			[398, 162, 136, 92],
			[656, 64, 180, 128],
			[184, 148, 92, 92],
		],
		"walls": [],
		"artifacts": [
			["gui", 232, 436],
			["ju", 128, 436],
		],
		"pillars": [[96, 464, 22, 22], [812, 76, 22, 22]],
		"lanterns": [[144, 404], [472, 468], [472, 172], [700, 88], [816, 168]],
		"trees": [[112, 408, "pine"], [816, 156, "plum"]],
		"secret": [228, 194, "宗師《錯步》", "立於中島實石再行雙器西渡，方得雲外殘頁。"],
		"extra": {},
	}, 15, 24000, true)

	# 貳・坐井觀天：《雙井迷垣》（南北陶黛雙鎖氣閘＋東側同距雙牆秘室：窄環精準定錨同融陶黛二壁！）
	var bp_02 := _seal_official_bp({
		"v": 1,
		"id": "official_twin_well_maze",
		"mode": "well_sky",
		"title": "雙井迷垣",
		"author": "文境工坊・宗師",
		"quote": "咫尺之間，內融暖陶而外開青黛。",
		"start": [240, 444],
		"goal": [480, 108],
		"floors": [
			[160, 384, 640, 112],
			[160, 216, 640, 176],
			[288, 64, 384, 160],
		],
		"walls": [
			[160, 368, 640, 22, "t"],
			[288, 224, 384, 22, "i"],
			[288, 156, 384, 22, "t"],
			[648, 216, 22, 152, "t"],
			[704, 216, 22, 152, "i"],
		],
		"artifacts": [
			["well_orb", 336, 444],
		],
		"pillars": [[176, 468, 22, 22], [764, 468, 22, 22]],
		"lanterns": [[240, 476], [720, 476], [344, 88], [616, 88]],
		"trees": [[192, 264, "plum"], [320, 104, "pine"], [640, 104, "willow"]],
		"secret": [756, 292, "宗師《氣閘》", "窄環精準定錨於陶黛之間，兩重異壁方能同時洞開。"],
		"extra": {},
	}, 6, 15200, true)

	# 參・鏡花水月：《十字鏡花》（單枚花影石＋鏡阻墨柱雙軸幻陣：避開墨柱倒影，豎鏡東渡、橫鏡北昇！）
	var bp_03 := _seal_official_bp({
		"v": 1,
		"id": "official_cross_mirror",
		"mode": "mirror_moon",
		"title": "十字鏡花",
		"author": "文境工坊・宗師",
		"quote": "豎鏡避柱東渡，橫鏡自映北昇。",
		"start": [176, 440],
		"goal": [752, 112],
		"floors": [
			[96, 384, 176, 112],
			[344, 360, 144, 136],
			[672, 360, 160, 136],
			[672, 64, 160, 136],
		],
		"walls": [],
		"artifacts": [
			["flower", 224, 440],
		],
		"pillars": [
			[112, 468, 20, 20],
			[756, 168, 76, 24],
		],
		"lanterns": [[144, 404], [416, 384], [752, 476], [704, 88]],
		"trees": [[128, 408, "willow"], [796, 452, "plum"]],
		"secret": [416, 118, "宗師《十字》", "由中嶼置花切橫鏡，自可踏倒影直取北岸孤頁。"],
		"extra": {},
	}, 8, 17200, true)

	# 肆・有無相生：《玄關鑿門》（十字分割四象庭院＋西北陰龕殘頁）
	var bp_04 := _seal_official_bp({
		"v": 1,
		"id": "official_yinyang_carve",
		"mode": "yin_yang",
		"title": "玄關鑿門",
		"author": "文境工坊・宗師",
		"quote": "於無處立橋，於有處鑿門。",
		"start": [260, 462],
		"goal": [720, 112],
		"floors": [],
		"walls": [],
		"artifacts": [
			["taiji", 256, 360],
			["taiji", 140, 436],
		],
		"pillars": [[64, 480, 22, 22], [824, 480, 22, 22]],
		"lanterns": [[208, 488], [360, 488], [648, 80], [792, 80]],
		"trees": [[128, 344, "plum"], [808, 368, "pine"], [116, 112, "willow"]],
		"secret": [272, 116, "宗師《鑿空》", "先以陽印鑿穿西壁，再攜陰印接駁中軸孤龕，虛實互用無礙。"],
		"extra": {
			"wu_rects": [
				[444, 40, 72, 480],
				[48, 224, 864, 68],
				[620, 48, 220, 128],
				[200, 64, 144, 104],
			],
			"thresholds": [
				[356, 320, 96, 60],
				[508, 152, 84, 60],
			],
		},
	}, 6, 16800, true)

	# 伍・一葉障目：《雙暉斷嶺》（雙面曜光浮橋＋橫豎泰山重障：東昇穿南嶺、西斜破北垣而不熄滅曜光橋！）
	var bp_05 := _seal_official_bp({
		"v": 1,
		"id": "official_twin_sun_ridge",
		"mode": "leaf_blind",
		"title": "雙暉斷嶺",
		"author": "文境工坊・宗師",
		"quote": "葉影破雙嶺，曜橋須沐陽。",
		"start": [528, 448],
		"goal": [688, 116],
		"floors": [
			[368, 384, 400, 112],
			[176, 176, 256, 224],
			[476, 160, 48, 188],
			[512, 64, 288, 192],
			[176, 64, 192, 128],
		],
		"walls": [],
		"artifacts": [
			["leaf", 640, 424],
			["leaf", 448, 448],
		],
		"pillars": [[736, 468, 22, 22], [768, 80, 22, 22]],
		"lanterns": [[416, 476], [704, 476], [216, 216], [592, 88], [752, 216]],
		"trees": [[720, 404, "pine"], [208, 368, "plum"], [752, 144, "willow"]],
		"secret": [256, 112, "宗師《雙暉》", "東昇破南嶺、西斜穿豎垣且避曜橋，二暉交替始窺全山。"],
		"extra": {
			"mountain_walls": [
				[368, 352, 96, 32],
				[512, 160, 32, 96],
				[176, 168, 192, 28],
			],
			"sun_bridges": [
				[428, 292, 54, 56],
			],
		},
	}, 7, 16400, true)

	# 陸・曲徑通幽：《雙岩迴廊》（實石立樁＋三石錯位逼出真 S 形三折，開局零自動連橋！）
	var bp_06 := _seal_official_bp({
		"v": 1,
		"id": "official_twin_rock_s_curve",
		"mode": "winding_path",
		"title": "雙岩迴廊",
		"author": "文境工坊・宗師",
		"quote": "實石立樁，一折避南石，再折繞北峰。",
		"start": [480, 476],
		"goal": [524, 92],
		"floors": [
			[400, 424, 160, 84],
			[360, 224, 128, 76],
			[424, 52, 200, 92],
			[84, 212, 108, 92],
		],
		"walls": [],
		"artifacts": [
			["pylon", 424, 488],
			["pylon", 536, 488],
		],
		"pillars": [[412, 484, 18, 18], [532, 484, 18, 18]],
		"lanterns": [[380, 244], [468, 244], [448, 74], [596, 74]],
		"trees": [[452, 114, "plum"], [108, 232, "pine"]],
		"secret": [136, 258, "宗師《迴廊》", "中嶼西緣再立翠玉樁，方能越霧探得西嶼花影。"],
		"extra": {
			"max_span": 228,
			"fixed_pylons": [[408, 250], [580, 96], [172, 258]],
			"zen_rocks": [[404, 354, 36], [568, 188, 36], [274, 212, 32]],
		},
	}, 8, 17800, true)

	# 柒・水落石出：《潮汐三渡》（零重疊漲→退→漲三段交互潮渡，須借高墩石柱為候潮中繼站，並分道探西北秘洲！）
	var bp_07 := _seal_official_bp({
		"v": 1,
		"id": "official_tide_three_fords",
		"mode": "tide_stones",
		"title": "潮汐三渡",
		"author": "文境工坊・宗師",
		"quote": "礁筏互不相接，借石候三潮方知通途。",
		"start": [208, 468],
		"goal": [672, 108],
		"floors": [
			[144, 432, 304, 72],
			[528, 64, 288, 88],
			[112, 64, 144, 88],
		],
		"walls": [],
		"artifacts": [
			["pier", 288, 468],
			["pier", 384, 468],
		],
		"pillars": [[160, 478, 20, 20], [784, 80, 20, 20]],
		"lanterns": [[240, 444], [576, 84], [752, 84], [144, 84]],
		"trees": [[420, 456, "willow"], [768, 124, "plum"]],
		"secret": [184, 108, "宗師《三渡》", "退潮行中礁、立石候漲潮，西岸浮筏即連秘洲。"],
		"extra": {
			"low_tide_floors": [
				[368, 240, 200, 88],
			],
			"high_tide_rafts": [
				[224, 344, 104, 96],
				[600, 144, 112, 88],
				[176, 144, 120, 96],
			],
		},
	}, 9, 19200, true)

	# 捌・一分為二：《雙影隔江》（禁攜鼎合一＋雙身連動內門宗師版：東西各一鼎互鎖對岸內門，四幕雙身協作！）
	var bp_08 := _seal_official_bp({
		"v": 1,
		"id": "official_twin_echo_rift",
		"mode": "split_unite",
		"title": "雙影隔江",
		"author": "文境工坊・宗師",
		"quote": "鼎不可隨影渡，唯藉分影跨岸開鎖。",
		"start": [256, 448],
		"goal": [480, 104],
		"floors": [
			[112, 160, 320, 336],
			[528, 160, 320, 336],
			[288, 64, 384, 104],
		],
		"walls": [],
		"artifacts": [
			["censer", 168, 368],
			["censer", 632, 368],
		],
		"pillars": [[304, 296, 28, 28], [608, 224, 28, 28], [128, 468, 20, 20]],
		"lanterns": [[160, 192], [800, 192], [352, 84], [608, 84]],
		"trees": [[144, 444, "plum"], [816, 432, "pine"]],
		"secret": [768, 456, "宗師《隔江》", "分影越壑不獨為開門，東庭南隅亦藏故人手澤。"],
		"extra": {
			"divider_walls": [
				[112, 152, 176, 18],
				[672, 152, 176, 18],
				[224, 312, 18, 116],
				[112, 412, 130, 18],
				[664, 160, 18, 116],
			],
			"gate_rect": [288, 152, 384, 18],
			"plates": [[224, 212], [736, 212]],
			"inner_gates": [
				[112, 312, 112, 18, 760, 368],
				[682, 258, 166, 18, 224, 268],
			],
		},
	}, 11, 22400, true)

	# 玖・咫尺天涯：《星海三躍》（阻星石屏＋螺旋留環星樞宗師試煉：啟西北星樞降下北閘並折返，極東星礁藏第四躍殘頁！）
	var bp_09 := _seal_official_bp({
		"v": 1,
		"id": "official_starlight_leaps",
		"mode": "wormhole_fold",
		"title": "星海三躍",
		"author": "文境工坊・宗師",
		"quote": "屏隔星海，留環為錨，啟樞方貫極東。",
		"start": [712, 466],
		"goal": [656, 108],
		"floors": [
			[592, 424, 240, 84],
			[176, 408, 224, 84],
			[128, 100, 224, 116],
			[544, 56, 224, 108],
			[832, 64, 76, 84],
		],
		"walls": [],
		"artifacts": [],
		"pillars": [[800, 476, 20, 20], [192, 460, 20, 20], [144, 116, 20, 20]],
		"lanterns": [[648, 484], [768, 484], [288, 472], [240, 124], [600, 78], [712, 78]],
		"trees": [[788, 444, "plum"], [208, 428, "pine"], [168, 184, "willow"]],
		"secret": [870, 106, "宗師《星軌》", "破閘登北星壇後，再向極東多投一環方見星海盡處。"],
		"extra": {
			"portal_blockers": [
				[464, 344, 18, 122],
				[532, 224, 256, 18],
			],
			"star_switch": [224, 158],
			"star_gate_blocker": [416, 64, 18, 152],
		},
	}, 10, 21000, true)

	# 拾・三合天鏡：《雙軸鏡廊》（實石執器＋南庭雙翼互鎖＋偏東非對稱祭壇，橫鏡破東壁、橫鏡西渡取殘頁！）
	var bp_10 := _seal_official_bp({
		"v": 1,
		"id": "official_twin_mirror_gallery",
		"mode": "grand_synthesis",
		"title": "雙軸鏡廊",
		"author": "文境工坊・宗師",
		"quote": "豎鏡解南鎖，橫鏡渡東殿與西亭。",
		"start": [480, 452],
		"goal": [656, 108],
		"floors": [
			[208, 392, 608, 108],
			[576, 360, 160, 40],
			[256, 360, 96, 40],
			[496, 56, 320, 176],
			[256, 96, 104, 100],
		],
		"walls": [
			[344, 392, 20, 108, "i"],
			[596, 392, 20, 108, "t"],
			[496, 204, 320, 20, "t"],
			[560, 144, 192, 20, "i"],
			[560, 56, 20, 108, "i"],
			[732, 56, 20, 108, "i"],
		],
		"artifacts": [
			["gui", 272, 444],
			["ju", 688, 444],
		],
		"pillars": [[224, 472, 22, 22], [784, 472, 22, 22]],
		"lanterns": [[432, 476], [540, 476], [596, 84], [716, 84]],
		"trees": [[228, 412, "pine"], [784, 412, "plum"], [520, 160, "willow"]],
		"secret": [308, 146, "宗師《雙軸》", "移圓規至西觀鏡台切橫鏡，倒影即自雲海直通西亭殘頁。"],
		"extra": {},
	}, 9, 20400, true)

	# 拾壹・雙法宗師：《規矩破壁》（方圓 × 坐井陶壁：雙器折渡西階並攜玉樞消融北壇陶壁）
	var bp_11 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_fangyuan_well",
		"mode": "fang_yuan",
		"title": "規矩破壁",
		"author": "文境工坊・雙法宗師",
		"quote": "方圓折渡西階，玉樞直破北垣。",
		"start": [480, 464],
		"goal": [480, 96],
		"floors": [
			[320, 424, 320, 84],
			[190, 250, 148, 86],
			[352, 48, 256, 102],
			[696, 268, 92, 84],
		],
		"walls": [[352, 134, 256, 18, "t"]],
		"artifacts": [
			["gui", 408, 460],
			["ju", 552, 460],
			["well_orb", 480, 438],
		],
		"pillars": [[336, 478, 22, 22], [602, 478, 22, 22]],
		"lanterns": [[344, 434], [616, 434], [380, 134], [580, 134]],
		"trees": [[144, 456, "pine"], [806, 456, "plum"]],
		"secret": [742, 310, "雙法《破壁》", "方圓與坐井同運，雙法相成方見雲海極處。"],
		"extra": {"dual_law": "well_walls"},
	}, 12, 22000, true)

	# 拾貳・雙法宗師：《鏡月融垣》（鏡月 × 坐井陶壁：以鏡月花連架雙橋，攜玉樞直融北岸陶壁）
	var bp_12 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_mirror_well",
		"mode": "mirror_moon",
		"title": "鏡月融垣",
		"author": "文境工坊・雙法宗師",
		"quote": "水鏡一花架雙橋，玉樞過海融北壁。",
		"start": [480, 466],
		"goal": [480, 96],
		"floors": [
			[300, 412, 360, 96],
			[360, 236, 240, 84],
			[320, 48, 320, 102],
			[650, 236, 108, 84],
		],
		"walls": [[320, 132, 320, 18, "t"]],
		"artifacts": [
			["flower", 424, 434],
			["well_orb", 480, 438],
		],
		"pillars": [[318, 476, 22, 22], [620, 476, 22, 22]],
		"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
		"trees": [[126, 440, "willow"], [830, 112, "plum"]],
		"secret": [708, 276, "雙法《鏡垣》", "水中映月為路，手中抱井破牆。"],
		"extra": {"dual_law": "well_walls"},
	}, 8, 17500, true)

	# 拾參・雙法宗師：《鏡葉雙山》（一葉障目 × 鏡影遮山：借日渡橋、借葉影與鏡影雙消岩壁）
	var bp_13 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_leaf_mirror",
		"mode": "leaf_blind",
		"title": "鏡葉雙山",
		"author": "文境工坊・雙法宗師",
		"quote": "一葉生雙影，晴橋與重山俱在掌中。",
		"start": [480, 468],
		"goal": [480, 96],
		"floors": [
			[280, 422, 400, 86],
			[280, 48, 400, 282],
			[676, 244, 144, 86],
		],
		"walls": [],
		"artifacts": [
			["leaf", 420, 452],
		],
		"pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
		"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
		"trees": [[122, 444, "plum"], [834, 444, "pine"]],
		"secret": [772, 280, "雙法《鏡葉》", "真影遮北峰，轉日消東岩，一葉足蔽重山。"],
		"extra": {
			"dual_law": "mirror_leaf",
			"sun_bridges": [[416, 322, 128, 108]],
			"mountain_walls": [[280, 178, 400, 26], [692, 242, 24, 90]],
		},
	}, 6, 15000, true)

	# 拾肆・雙法宗師：《曲徑破陶》（曲徑 × 坐井陶壁：雙岩反弧曲徑＋攜玉樞破北陶壁）
	var bp_14 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_curve_well",
		"mode": "winding_path",
		"title": "曲徑破陶",
		"author": "文境工坊・雙法宗師",
		"quote": "反弧繞雙岩，抱井入北壇。",
		"start": [480, 466],
		"goal": [480, 96],
		"floors": [
			[320, 420, 320, 88],
			[360, 246, 240, 76],
			[320, 48, 320, 102],
			[156, 246, 92, 76],
		],
		"walls": [[320, 132, 320, 18, "t"]],
		"artifacts": [
			["pylon", 436, 440],
			["well_orb", 480, 438],
		],
		"pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
		"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
		"trees": [[124, 454, "willow"], [828, 118, "plum"]],
		"secret": [180, 280, "雙法《曲陶》", "曲徑避實石，井圈融虛牆。"],
		"extra": {
			"dual_law": "well_walls",
			"fixed_pylons": [[480, 284], [480, 120], [204, 284]],
			"zen_rocks": [[536, 362, 34], [424, 198, 34]],
		},
	}, 7, 16500, true)

	# 拾伍・雙法宗師：《潮汐融壁》（水落石出 × 坐井陶壁：先以潮墩架北渡，再返南攜玉樞跨潮融壁）
	var bp_15 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_tide_well",
		"mode": "tide_stones",
		"title": "潮汐融壁",
		"author": "文境工坊・雙法宗師",
		"quote": "一渡架潮墩，二渡攜玉樞，潮平壁自開。",
		"start": [480, 468],
		"goal": [480, 96],
		"floors": [
			[300, 424, 360, 84],
			[300, 48, 360, 102],
			[222, 236, 108, 82],
		],
		"walls": [[300, 132, 360, 18, "t"]],
		"artifacts": [
			["pier", 536, 456],
			["well_orb", 424, 456],
		],
		"pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
		"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
		"trees": [[122, 448, "willow"], [830, 448, "willow"]],
		"secret": [276, 276, "雙法《潮壁》", "潮漲浮筏渡玉樞，潮落踏礁見天門。"],
		"extra": {
			"dual_law": "well_walls",
			"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 52], [322, 250, 118, 56]],
			"high_tide_rafts": [[412, 214, 136, 130]],
		},
	}, 10, 21000, true)

	# 拾陸・高階宗師：《三關問天》（坐井觀天：西起點＋南陶中青北陶三重窄闊悖論）
	var bp_16 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_triple_well",
		"mode": "well_sky",
		"title": "三關問天",
		"author": "文境工坊・高階宗師",
		"quote": "窄觀越近檻，闊視破遠牆，三關一氣通。",
		"start": [360, 468],
		"goal": [480, 96],
		"floors": [[128, 48, 704, 460]],
		"walls": [
			[128, 340, 704, 18, "t"],
			[128, 204, 704, 18, "i"],
			[128, 158, 704, 18, "t"],
		],
		"artifacts": [["well_orb", 480, 486]],
		"pillars": [[260, 444, 22, 22], [678, 444, 22, 22]],
		"lanterns": [[380, 448], [580, 448], [380, 118], [580, 118]],
		"trees": [[94, 460, "willow"], [860, 110, "pine"]],
		"secret": [776, 112, "高階《三關》", "收放自如，三道異壁便如平地。"],
		"extra": {},
	}, 6, 15500, true)

	# 拾柒・高階宗師：《錯樞玄門》（有無相生：東西錯位雙轉樞＋太極石鑿門）
	var bp_17 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_offset_yinyang",
		"mode": "yin_yang",
		"title": "錯樞玄門",
		"author": "文境工坊・高階宗師",
		"quote": "東西錯樞轉虛實，太極一石鑿玄門。",
		"start": [480, 466],
		"goal": [480, 96],
		"floors": [[260, 414, 440, 94], [260, 48, 440, 102]],
		"walls": [],
		"artifacts": [["taiji", 568, 456]],
		"pillars": [[278, 476, 22, 22], [660, 476, 22, 22]],
		"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
		"trees": [[128, 456, "pine"], [824, 118, "pine"]],
		"secret": [772, 344, "高階《錯樞》", "借無鑿有，錯位之間自有通途。"],
		"extra": {
			"wu_rects": [[40, 294, 880, 104], [40, 180, 880, 76]],
			"thresholds": [[336, 384, 96, 62], [528, 250, 96, 50]],
		},
	}, 8, 17800, true)

	# 拾捌・高階宗師：《東啟雙影》（一分為二：東側啟步＋西封隔屏＋雙香鼎開北門）
	var bp_18 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_east_split",
		"mode": "split_unite",
		"title": "東啟雙影",
		"author": "文境工坊・高階宗師",
		"quote": "東庭起影越琉璃，雙鼎鎮樞北門開。",
		"start": [640, 474],
		"goal": [480, 96],
		"floors": [[144, 48, 672, 460]],
		"walls": [],
		"artifacts": [["censer", 312, 404], ["censer", 720, 404]],
		"pillars": [[162, 476, 22, 22], [776, 476, 22, 22]],
		"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
		"trees": [[94, 452, "pine"], [860, 114, "plum"]],
		"secret": [764, 98, "高階《東影》", "真身與鏡影各守東西，方能共啟玄關。"],
		"extra": {
			"divider_walls": [[471, 152, 18, 304], [144, 438, 345, 18]],
			"gate_rect": [144, 152, 672, 20],
			"plates": [[312, 286], [648, 286]],
		},
	}, 9, 19200, true)

	# 拾玖・高階宗師：《星海雙樞》（咫尺天涯：避東星障、啟東星樞、西島殘頁三連躍）
	var bp_19 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_astral_switch",
		"mode": "wormhole_fold",
		"title": "星海雙樞",
		"author": "文境工坊・高階宗師",
		"quote": "避障西躍啟星樞，三環折疊登天壇。",
		"start": [480, 466],
		"goal": [480, 96],
		"floors": [
			[300, 418, 360, 90],
			[320, 232, 320, 92],
			[320, 48, 320, 102],
			[136, 240, 96, 82],
		],
		"walls": [],
		"artifacts": [],
		"pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
		"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
		"trees": [[124, 456, "pine"], [830, 112, "pine"]],
		"secret": [184, 280, "高階《星樞》", "星海無涯，唯轉身借光者能至。"],
		"extra": {
			"portal_blockers": [[528, 360, 120, 18]],
			"star_switch": [584, 278],
			"star_gate_blocker": [280, 180, 400, 18],
		},
	}, 7, 16800, true)

	# 貳拾・終極宗師：《太虛合璧》（萬象歸一：天鏡雙軸＋北垣陶壁＋極東孤嶼殘頁終極試煉）
	var bp_20 := _seal_official_bp({
		"v": 1,
		"id": "official_dl_apex_void",
		"mode": "grand_synthesis",
		"title": "太虛合璧",
		"author": "文境工坊・終極宗師",
		"quote": "三十境終章，方圓天鏡同歸太虛。",
		"start": [480, 466],
		"goal": [480, 96],
		"floors": [
			[280, 416, 400, 92],
			[340, 238, 280, 82],
			[320, 48, 320, 102],
			[716, 82, 92, 72],
		],
		"walls": [[320, 132, 320, 18, "t"]],
		"artifacts": [["gui", 374, 454], ["ju", 586, 454]],
		"pillars": [[298, 476, 22, 22], [640, 476, 22, 22]],
		"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
		"trees": [[122, 454, "plum"], [832, 454, "pine"]],
		"secret": [764, 118, "終極《太虛》", "全境盡破，方圓之道已在掌中。"],
		"extra": {},
	}, 10, 22500, true)

	return [
		bp_01,
		bp_02,
		bp_03,
		bp_04,
		bp_05,
		bp_06,
		bp_07,
		bp_08,
		bp_09,
		bp_10,
		bp_11,
		bp_12,
		bp_13,
		bp_14,
		bp_15,
		bp_16,
		bp_17,
		bp_18,
		bp_19,
		bp_20,
	]
