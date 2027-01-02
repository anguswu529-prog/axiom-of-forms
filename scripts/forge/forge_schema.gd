class_name ForgeSchema
extends RefCounted
## 《文境造景・Axiom Forge》全十法自訂關卡藍圖資料模型、白名單安全清洗器與引擎編譯器

const CUSTOM_CHAPTER_ID := 101
const SCHEMA_VERSION := 1
const SAFE_BOUNDS := Rect2(48.0, 40.0, 864.0, 480.0)
const GRID_STEP := 16.0

const MAX_FLOORS := 18
const MAX_WALLS := 24
const MAX_PILLARS := 16
const MAX_TREES := 16
const MAX_LANTERNS := 12
const MAX_ARTIFACTS := 6
const MAX_THRESHOLDS := 6
const MAX_ZEN_ROCKS := 10
const MAX_PLATES := 4
const MAX_FIXED_PYLONS := 6

const SINGLETON_ARTIFACTS: Array[String] = ["gui", "ju", "well_orb"]

## 全十境空間法則元資料（100% 對應官方十境核心引擎與配色）
const MODE_CATALOG: Array[Dictionary] = [
	{
		"mode": "fang_yuan", "theme_cid": 1, "seal": "圓", "name": "方圓造地",
		"rule_short": "立於實石方能收器；圓規曲尺凝霧成地，按 Q 切 0° 正方與 45° 斜菱。",
		"quote": "不以規矩，不能成方圓。",
	},
	{
		"mode": "well_sky", "theme_cid": 2, "seal": "天", "name": "坐井觀天",
		"rule_short": "玉樞環內融暖陶、環外穿青黛；按 Q 切換窄觀（76）與廣視（156）。",
		"quote": "坐井而觀天，曰天小者，非天小也。",
	},
	{
		"mode": "mirror_moon", "theme_cid": 3, "seal": "鏡", "name": "鏡花水月",
		"rule_short": "石台與花影石映出影橋，墨柱亦映阻路幻柱；按 Q 切橫豎鏡軸。",
		"quote": "水中之月，鏡中之象。",
	},
	{
		"mode": "yin_yang", "theme_cid": 4, "seal": "道", "name": "有無相生",
		"rule_short": "踏鎏金轉樞按 Q 翻轉虛實；無態落石鑿有門，有態落石築無橋。",
		"quote": "有無相生，難易相成。",
	},
	{
		"mode": "leaf_blind", "theme_cid": 5, "seal": "葉", "name": "一葉障目",
		"rule_short": "葉影隱去泰山障，亦同時熄滅曜光浮橋；按 Q 切東昇／西斜日照。",
		"quote": "一葉蔽目，不見泰山。",
	},
	{
		"mode": "winding_path", "theme_cid": 6, "seal": "幽", "name": "曲徑通幽",
		"rule_short": "玉樁須扎根實石方能織弧橋；按 Q 反轉彎弧繞開太湖石。",
		"quote": "曲徑通幽處，禪房花木深。",
	},
	{
		"mode": "tide_stones", "theme_cid": 7, "seal": "潮", "name": "水落石出",
		"rule_short": "按 Q 切換退潮顯礁與漲潮升筏，立高墩石柱接駁兩岸。",
		"quote": "水落而石出者，山間之四時也。",
	},
	{
		"mode": "split_unite", "theme_cid": 8, "seal": "合", "name": "一分為二",
		"rule_short": "禁攜鼎合一；按 Q 喚分影同步踩動彼岸機關，雙鼎齊鎮開北門。",
		"quote": "萬物畢同畢異，一分為二，合二為一。",
	},
	{
		"mode": "wormhole_fold", "theme_cid": 9, "seal": "咫", "name": "咫尺天涯",
		"rule_short": "Space 定陽環、Q 投月環瞬移；留心阻星石屏與星樞光閘。",
		"quote": "縮地成寸，萬里猶咫尺。",
	},
	{
		"mode": "grand_synthesis", "theme_cid": 10, "seal": "一", "name": "三合天鏡",
		"rule_short": "實石執器；圓規融青壁、曲尺破金壁並隨天鏡倒影；按 Q 切 45°＋橫天鏡。",
		"quote": "大道至簡，方圓歸一。",
	},
]


static func get_mode_info(mode: String) -> Dictionary:
	for entry in MODE_CATALOG:
		if str(entry["mode"]) == mode:
			return entry
	return MODE_CATALOG[9]


static func is_valid_mode(mode: String) -> bool:
	for entry in MODE_CATALOG:
		if str(entry["mode"]) == mode:
			return true
	return false


static func is_singleton_artifact(atype: String) -> bool:
	return atype in SINGLETON_ARTIFACTS


## 各空間法則專屬允許之器物型別白名單（嚴防跨法則注入缺鍵器物引爆渲染或物理崩潰）
static func get_allowed_artifact_types(mode: String) -> Array[String]:
	match mode:
		"fang_yuan", "grand_synthesis":
			return ["gui", "ju"]
		"well_sky":
			return ["well_orb"]
		"mirror_moon":
			return ["flower"]
		"yin_yang":
			return ["taiji"]
		"leaf_blind":
			return ["leaf"]
		"winding_path":
			return ["pylon"]
		"tide_stones":
			return ["pier"]
		"split_unite":
			return ["censer"]
		"wormhole_fold":
			return []
	return []


## 嚴格數值型別防護：僅接受有限之整數或浮點數，徹底杜絕 Dictionary/Array/null/NaN/Inf 引發崩潰
static func safe_float(v: Variant, def_v: float) -> float:
	var t := typeof(v)
	if t != TYPE_INT and t != TYPE_FLOAT:
		return def_v
	var f := float(v)
	return f if is_finite(f) else def_v


static func safe_int(v: Variant, def_v: int) -> int:
	var t := typeof(v)
	if t != TYPE_INT and t != TYPE_FLOAT:
		return def_v
	var f := float(v)
	if not is_finite(f):
		return def_v
	return int(round(clampf(f, -2147483000.0, 2147483000.0)))


static func is_valid_number(v: Variant) -> bool:
	var t := typeof(v)
	return (t == TYPE_INT or t == TYPE_FLOAT) and is_finite(float(v))


## 單一真理上限表（供編輯器放置前檢查與白名單清洗共用，杜絕越界截斷）
static func get_tool_limit(tool_id: String) -> int:
	match tool_id:
		"floor", "low_reef", "high_raft":
			return MAX_FLOORS
		"wall_terra", "wall_indigo", "wu_rect", "mountain", "divider":
			return MAX_WALLS
		"threshold":
			return MAX_THRESHOLDS
		"pillar":
			return MAX_PILLARS
		"lantern":
			return MAX_LANTERNS
		"tree":
			return MAX_TREES
		"fixed_pylon":
			return MAX_FIXED_PYLONS
		"zen_rock":
			return MAX_ZEN_ROCKS
		"plate":
			return MAX_PLATES
		"art_gui", "art_ju", "art_well":
			return 1
		_:
			if tool_id.begins_with("art_"):
				return MAX_ARTIFACTS
			return 99


## 依所選空間法則回傳編輯器專屬分組工具清單（動態適配全十法，絕不顯示無關按鈕！）
static func get_tools_for_mode(mode: String, dual_law: String = "") -> Array[Dictionary]:
	var tools: Array[Dictionary] = [
		{"id": "select", "group": "core", "label": "選取移動", "kind": "select", "hint": "點選拖曳物件，拖曳右下角縮放"},
		{"id": "start", "group": "core", "label": "旅人起點", "kind": "point", "hint": "點按設定行者初始落腳處"},
		{"id": "goal", "group": "core", "label": "終點祭壇", "kind": "point", "hint": "點按設定通關祭壇位置"},
		{"id": "secret", "group": "core", "label": "隱藏殘頁", "kind": "point", "hint": "選設隱藏裏謎題殘頁（點同處移除）"},
	]
	match mode:
		"fang_yuan":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "白石浮台", "kind": "rect", "default_size": Vector2(160, 96)},
				{"id": "art_gui", "group": "mechanic", "label": "青銅圓規", "kind": "artifact", "art_type": "gui"},
				{"id": "art_ju", "group": "mechanic", "label": "鎏金曲尺", "kind": "artifact", "art_type": "ju"},
			])
		"well_sky":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "觀星石台", "kind": "rect", "default_size": Vector2(220, 140)},
				{"id": "wall_terra", "group": "mechanic", "label": "暖陶壁", "kind": "wall", "wall_type": "terracotta", "default_size": Vector2(160, 22)},
				{"id": "wall_indigo", "group": "mechanic", "label": "青黛壁", "kind": "wall", "wall_type": "indigo", "default_size": Vector2(160, 22)},
				{"id": "art_well", "group": "mechanic", "label": "井心玉樞", "kind": "artifact", "art_type": "well_orb"},
			])
		"mirror_moon":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "水鏡石嶼", "kind": "rect", "default_size": Vector2(160, 112)},
				{"id": "art_flower", "group": "mechanic", "label": "花影石", "kind": "artifact", "art_type": "flower"},
			])
		"yin_yang":
			tools.append_array([
				{"id": "wu_rect", "group": "mechanic", "label": "玄青無塊", "kind": "rect", "default_size": Vector2(180, 72)},
				{"id": "threshold", "group": "mechanic", "label": "鎏金轉樞", "kind": "rect", "default_size": Vector2(96, 60)},
				{"id": "art_taiji", "group": "mechanic", "label": "太極印石", "kind": "artifact", "art_type": "taiji"},
			])
		"leaf_blind":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "秋山石台", "kind": "rect", "default_size": Vector2(240, 128)},
				{"id": "mountain", "group": "mechanic", "label": "泰山重障", "kind": "rect", "default_size": Vector2(200, 32)},
				{"id": "art_leaf", "group": "mechanic", "label": "銀杏葉屏", "kind": "artifact", "art_type": "leaf"},
			])
		"winding_path":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "禪院浮島", "kind": "rect", "default_size": Vector2(176, 108)},
				{"id": "fixed_pylon", "group": "mechanic", "label": "定點玉樞", "kind": "point"},
				{"id": "zen_rock", "group": "mechanic", "label": "太湖奇岩", "kind": "point"},
				{"id": "art_pylon", "group": "mechanic", "label": "翠玉樁", "kind": "artifact", "art_type": "pylon"},
			])
		"tide_stones":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "常駐石岸", "kind": "rect", "default_size": Vector2(220, 80)},
				{"id": "low_reef", "group": "mechanic", "label": "退潮暗礁", "kind": "rect", "default_size": Vector2(128, 108)},
				{"id": "high_raft", "group": "mechanic", "label": "漲潮浮筏", "kind": "rect", "default_size": Vector2(112, 92)},
				{"id": "art_pier", "group": "mechanic", "label": "高墩石柱", "kind": "artifact", "art_type": "pier"},
			])
		"split_unite":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "雙影石台", "kind": "rect", "default_size": Vector2(240, 180)},
				{"id": "divider", "group": "mechanic", "label": "隔空玉屏", "kind": "rect", "default_size": Vector2(160, 18)},
				{"id": "gate", "group": "mechanic", "label": "雙鎖紅門", "kind": "rect", "default_size": Vector2(220, 18)},
				{"id": "plate", "group": "mechanic", "label": "共鳴石台", "kind": "point"},
				{"id": "art_censer", "group": "mechanic", "label": "青銅香鼎", "kind": "artifact", "art_type": "censer"},
			])
		"wormhole_fold":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "星海浮島", "kind": "rect", "default_size": Vector2(192, 108)},
			])
		"grand_synthesis":
			tools.append_array([
				{"id": "floor", "group": "mechanic", "label": "白石浮台", "kind": "rect", "default_size": Vector2(176, 96)},
				{"id": "wall_terra", "group": "mechanic", "label": "青玉圓壁", "kind": "wall", "wall_type": "terracotta", "default_size": Vector2(176, 20)},
				{"id": "wall_indigo", "group": "mechanic", "label": "鎏金方壁", "kind": "wall", "wall_type": "indigo", "default_size": Vector2(176, 20)},
				{"id": "art_gui", "group": "mechanic", "label": "青銅圓規", "kind": "artifact", "art_type": "gui"},
				{"id": "art_ju", "group": "mechanic", "label": "鎏金曲尺", "kind": "artifact", "art_type": "ju"},
			])
	if dual_law == "well_walls" and mode != "well_sky":
		var has_wt := false
		var has_wo := false
		for t_ex in tools:
			if str(t_ex.get("id", "")) == "wall_terra":
				has_wt = true
			elif str(t_ex.get("id", "")) == "art_well":
				has_wo = true
		if not has_wt:
			tools.append({"id": "wall_terra", "group": "mechanic", "label": "暖陶壁", "kind": "wall", "wall_type": "terracotta", "default_size": Vector2(160, 20)})
		if not has_wo:
			tools.append({"id": "art_well", "group": "mechanic", "label": "井心玉樞", "kind": "artifact", "art_type": "well_orb"})
	tools.append_array([
		{"id": "pillar", "group": "decor", "label": "青石高柱", "kind": "rect", "default_size": Vector2(24, 24)},
		{"id": "tree", "group": "decor", "label": "庭院花木", "kind": "point"},
		{"id": "lantern", "group": "decor", "label": "石燈籠", "kind": "point"},
		{"id": "erase", "group": "decor", "label": "橡皮移除", "kind": "erase", "hint": "點選任意物件移除"},
	])
	return tools


static func get_entity_display_name(cat: String, mode: String, bp: Dictionary, idx: int) -> String:
	return LocForge.tr_f(_get_entity_display_name_zh(cat, mode, bp, idx))


static func _get_entity_display_name_zh(cat: String, mode: String, bp: Dictionary, idx: int) -> String:
	match cat:
		"start":
			return "旅人起點"
		"goal":
			return "終點祭壇"
		"secret":
			return "隱藏殘頁"
		"floors":
			return "白石浮台"
		"walls":
			var ws: Array = bp.get("walls", [])
			if idx >= 0 and idx < ws.size() and (ws[idx] as Array).size() >= 5:
				var is_i := str(ws[idx][4]) == "i"
				if mode == "grand_synthesis":
					return "鎏金方壁" if is_i else "青玉圓壁"
				return "青黛壁" if is_i else "暖陶壁"
			return "庭院高牆"
		"pillars":
			return "青石高柱"
		"lanterns":
			return "石燈籠"
		"trees":
			return "庭院花木"
		"artifacts":
			var arts: Array = bp.get("artifacts", [])
			if idx >= 0 and idx < arts.size():
				var at := str(arts[idx][0])
				var names := {
					"gui": "青銅圓規", "ju": "鎏金曲尺", "well_orb": "井心玉樞",
					"flower": "花影石", "taiji": "太極印石", "leaf": "銀杏葉屏",
					"pylon": "翠玉樁", "pier": "高墩石柱", "censer": "青銅香鼎",
				}
				return str(names.get(at, "古器"))
			return "古器"
		"extra:wu_rects":
			return "玄青無塊"
		"extra:thresholds":
			return "鎏金轉樞"
		"extra:mountain_walls":
			return "泰山重障"
		"extra:fixed_pylons":
			return "定點玉樞"
		"extra:zen_rocks":
			return "太湖奇岩"
		"extra:low_tide_floors":
			return "退潮暗礁"
		"extra:high_tide_rafts":
			return "漲潮浮筏"
		"extra:divider_walls":
			return "隔空玉屏"
		"extra:gate_rect":
			return "雙鎖紅門"
		"extra:plates":
			return "共鳴石台"
		"extra:sun_bridges":
			return "日光金橋"
		"extra:inner_gates":
			return "雙影內門"
		"extra:portal_blockers":
			return "禁躍星屏"
		"extra:star_switch":
			return "星樞機關"
		"extra:star_gate_blocker":
			return "星閘禁屏"
	return "物件"


## 建立任意空間法則的潔淨可編輯起始模板（確保初開工坊即有一座優美庭院可微調！）
static func create_starter_blueprint(mode: String = "grand_synthesis") -> Dictionary:
	var m := mode if is_valid_mode(mode) else "grand_synthesis"
	var info := get_mode_info(m)
	var bp: Dictionary = {
		"v": SCHEMA_VERSION,
		"id": "custom_%d_%d" % [Time.get_unix_time_from_system(), randi() % 9999],
		"mode": m,
		"title": "自造・%s" % str(info["name"]),
		"author": "旅人",
		"quote": str(info["quote"]),
		"start": [480, 448],
		"goal": [480, 112],
		"floors": [[256, 384, 448, 112], [288, 64, 384, 128]],
		"walls": [],
		"artifacts": [],
		"pillars": [],
		"lanterns": [[384, 472], [576, 472], [384, 88], [576, 88]],
		"trees": [[280, 448, "pine"], [680, 448, "plum"]],
		"secret": [], # [] 或 [x, y, title, line]
		"extra": {},
		"author_verified": false,
		"author_actions": 0,
		"author_time_ms": 0,
		"author_secret_cleared": false,
		"verified_hash": "",
		"bench_seal": "",
	}
	match m:
		"fang_yuan":
			bp["artifacts"] = [["gui", 304, 432], ["ju", 656, 432]]
		"well_sky":
			bp["floors"] = [[208, 64, 544, 432]]
			bp["walls"] = [[208, 352, 544, 22, "t"], [288, 192, 384, 22, "i"], [352, 160, 256, 22, "t"]]
			bp["artifacts"] = [["well_orb", 416, 432]]
		"mirror_moon":
			bp["start"] = [320, 448]
			bp["goal"] = [736, 144]
			bp["floors"] = [[112, 288, 256, 192], [640, 80, 192, 192]]
			bp["artifacts"] = [["flower", 240, 384], ["flower", 240, 320]]
		"yin_yang":
			bp["start"] = [288, 432]
			bp["floors"] = []
			bp["extra"] = {
				"wu_rects": [[64, 288, 832, 64], [352, 48, 256, 112]],
				"thresholds": [[160, 336, 96, 60], [704, 256, 96, 60]],
			}
			bp["artifacts"] = [["taiji", 576, 432], ["taiji", 576, 208]]
		"leaf_blind":
			bp["floors"] = [[208, 64, 544, 432]]
			bp["extra"] = {"mountain_walls": [[208, 272, 544, 32]]}
			bp["artifacts"] = [["leaf", 640, 432], ["leaf", 320, 432]]
		"winding_path":
			bp["floors"] = [[272, 400, 416, 96], [112, 224, 160, 112], [304, 64, 352, 112]]
			bp["extra"] = {"fixed_pylons": [[192, 280], [480, 144]], "zen_rocks": [[384, 240, 38]]}
			bp["artifacts"] = [["pylon", 384, 448], ["pylon", 576, 448]]
		"tide_stones":
			bp["floors"] = [[256, 432, 448, 72], [384, 240, 192, 80], [304, 64, 352, 96]]
			bp["extra"] = {
				"low_tide_floors": [[272, 336, 128, 112], [288, 128, 144, 128]],
				"high_tide_rafts": [[304, 256, 112, 96]],
			}
			bp["artifacts"] = [["pier", 352, 464], ["pier", 608, 464]]
		"split_unite":
			bp["start"] = [480, 464]
			bp["floors"] = [[272, 64, 416, 104], [128, 160, 316, 256], [516, 160, 316, 256], [128, 408, 316, 96], [432, 446, 96, 58]]
			bp["extra"] = {
				"divider_walls": [[128, 152, 176, 18], [656, 152, 176, 18]],
				"gate_rect": [304, 152, 352, 18],
				"plates": [[240, 288], [720, 288]],
			}
			bp["artifacts"] = [["censer", 240, 352], ["censer", 720, 352]]
		"wormhole_fold":
			bp["floors"] = [[288, 416, 384, 88], [112, 224, 208, 112], [640, 224, 208, 112], [288, 64, 384, 104]]
		"grand_synthesis":
			bp["floors"] = [[144, 384, 672, 112], [400, 360, 160, 36], [256, 64, 448, 176]]
			bp["walls"] = [[256, 208, 448, 20, "t"], [352, 144, 256, 20, "i"]]
			bp["artifacts"] = [["gui", 256, 432], ["ju", 704, 432]]
	return sanitize_blueprint(bp)


static func sha256_prefix(bytes: PackedByteArray, hex_len: int = 16) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode().substr(0, hex_len)


## 計算所有參與物理碰撞與可解性欄位（含樹木！）之 SHA-256 64-bit 指紋雜湊
static func compute_blueprint_hash(bp: Dictionary) -> String:
	var sec_raw: Variant = bp.get("secret", [])
	var sec_pos: Array = []
	if typeof(sec_raw) == TYPE_ARRAY and (sec_raw as Array).size() >= 2:
		var sa: Array = sec_raw
		sec_pos = [safe_int(sa[0], 0), safe_int(sa[1], 0)]
	var canonical := {
		"v": safe_int(bp.get("v", SCHEMA_VERSION), SCHEMA_VERSION),
		"mode": str(bp.get("mode", "grand_synthesis")),
		"start": bp.get("start", [480, 448]),
		"goal": bp.get("goal", [480, 112]),
		"floors": bp.get("floors", []),
		"walls": bp.get("walls", []),
		"artifacts": bp.get("artifacts", []),
		"pillars": bp.get("pillars", []),
		"trees": bp.get("trees", []),
		"secret": sec_pos,
		"extra": bp.get("extra", {}),
	}
	return sha256_prefix(JSON.stringify(canonical, "", true).to_utf8_buffer(), 16)


## 作者基準成績完整性封印（綁定幾何指紋＋步數＋耗時＋殘頁，防不改幾何卻偽造 0 步紀錄）
static func compute_benchmark_seal(v_hash: String, actions: int, time_ms: int, secret_cleared: bool) -> String:
	var raw := "AXF1_BENCH|%s|%d|%d|%d" % [v_hash, actions, time_ms, 1 if secret_cleared else 0]
	return sha256_prefix(raw.to_utf8_buffer(), 12)


static func _clean_text(raw: Variant, max_len: int, fallback: String) -> String:
	var t := typeof(raw)
	if t != TYPE_STRING and t != TYPE_STRING_NAME:
		return fallback
	var s := str(raw).strip_edges()
	var out := ""
	for i in range(s.length()):
		var ch := s.unicode_at(i)
		if ch >= 32 and ch != 127:
			out += s[i]
		if out.length() >= max_len:
			break
	return out if out != "" else fallback


static func _clean_pt(raw: Variant, def_x: float, def_y: float) -> Array:
	if typeof(raw) != TYPE_ARRAY or (raw as Array).size() < 2:
		return [int(round(def_x)), int(round(def_y))]
	var a: Array = raw
	if not is_valid_number(a[0]) or not is_valid_number(a[1]):
		return [int(round(def_x)), int(round(def_y))]
	var x := clampf(safe_float(a[0], def_x), SAFE_BOUNDS.position.x + 12.0, SAFE_BOUNDS.end.x - 12.0)
	var y := clampf(safe_float(a[1], def_y), SAFE_BOUNDS.position.y + 12.0, SAFE_BOUNDS.end.y - 12.0)
	return [int(round(x)), int(round(y))]


static func _clean_pt_strict(raw: Variant) -> Array:
	if typeof(raw) != TYPE_ARRAY or (raw as Array).size() < 2:
		return []
	var a: Array = raw
	if not is_valid_number(a[0]) or not is_valid_number(a[1]):
		return []
	var x := clampf(safe_float(a[0], 480.0), SAFE_BOUNDS.position.x + 12.0, SAFE_BOUNDS.end.x - 12.0)
	var y := clampf(safe_float(a[1], 280.0), SAFE_BOUNDS.position.y + 12.0, SAFE_BOUNDS.end.y - 12.0)
	return [int(round(x)), int(round(y))]


static func _clean_rect_arr(raw: Variant, min_w: float = 16.0, min_h: float = 16.0) -> Array:
	if typeof(raw) != TYPE_ARRAY or (raw as Array).size() < 4:
		return []
	var a: Array = raw
	if not (is_valid_number(a[0]) and is_valid_number(a[1]) and is_valid_number(a[2]) and is_valid_number(a[3])):
		return []
	var x := clampf(safe_float(a[0], SAFE_BOUNDS.position.x), SAFE_BOUNDS.position.x, SAFE_BOUNDS.end.x - min_w)
	var y := clampf(safe_float(a[1], SAFE_BOUNDS.position.y), SAFE_BOUNDS.position.y, SAFE_BOUNDS.end.y - min_h)
	var w := clampf(safe_float(a[2], min_w), min_w, SAFE_BOUNDS.end.x - x)
	var h := clampf(safe_float(a[3], min_h), min_h, SAFE_BOUNDS.end.y - y)
	return [int(round(x)), int(round(y)), int(round(w)), int(round(h))]


## 嚴格白名單清洗外部匯入或存檔之藍圖（防畸形型別／NaN／超量 DoS／重複單例／偽造自證）
static func sanitize_blueprint(raw: Variant) -> Dictionary:
	var src: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	var mode := str(src.get("mode", "grand_synthesis")) if typeof(src.get("mode", "")) == TYPE_STRING else "grand_synthesis"
	if not is_valid_mode(mode):
		mode = "grand_synthesis"
	var info := get_mode_info(mode)

	var bp: Dictionary = {
		"v": SCHEMA_VERSION,
		"id": _clean_text(src.get("id", ""), 40, "custom_%d" % (randi() % 99999)),
		"mode": mode,
		"title": _clean_text(src.get("title", ""), 18, "自造・%s" % str(info["name"])),
		"author": _clean_text(src.get("author", ""), 12, "旅人"),
		"quote": _clean_text(src.get("quote", ""), 28, str(info["quote"])),
		"start": _clean_pt(src.get("start", [480, 448]), 480.0, 448.0),
		"goal": _clean_pt(src.get("goal", [480, 112]), 480.0, 112.0),
		"floors": [],
		"walls": [],
		"artifacts": [],
		"pillars": [],
		"lanterns": [],
		"trees": [],
		"secret": [],
		"extra": {},
	}

	var raw_floors: Variant = src.get("floors", [])
	if typeof(raw_floors) == TYPE_ARRAY:
		for rf in raw_floors:
			if (bp["floors"] as Array).size() >= MAX_FLOORS:
				break
			var cr := _clean_rect_arr(rf, 36.0, 36.0)
			if not cr.is_empty():
				(bp["floors"] as Array).append(cr)
	if mode != "yin_yang" and (bp["floors"] as Array).is_empty():
		bp["floors"] = [[256, 384, 448, 112], [288, 64, 384, 128]]

	var raw_walls: Variant = src.get("walls", [])
	if typeof(raw_walls) == TYPE_ARRAY:
		for rw in raw_walls:
			if (bp["walls"] as Array).size() >= MAX_WALLS:
				break
			if typeof(rw) == TYPE_ARRAY and (rw as Array).size() >= 5:
				var crw := _clean_rect_arr(rw, 16.0, 16.0)
				if not crw.is_empty():
					var raw_wt: Variant = (rw as Array)[4]
					var wt := "i" if (typeof(raw_wt) == TYPE_STRING and str(raw_wt).begins_with("i")) else "t"
					crw.append(wt)
					(bp["walls"] as Array).append(crw)

	var raw_ex_pre: Variant = src.get("extra", {})
	var dl_pre := ""
	if typeof(raw_ex_pre) == TYPE_DICTIONARY:
		var dl_v: Variant = (raw_ex_pre as Dictionary).get("dual_law", "")
		if typeof(dl_v) == TYPE_STRING and str(dl_v) in ["well_walls", "mirror_leaf"]:
			dl_pre = str(dl_v)

	var allowed_art_types: Array[String] = get_allowed_artifact_types(mode)
	if dl_pre == "well_walls" and not ("well_orb" in allowed_art_types):
		allowed_art_types.append("well_orb")
	var seen_singletons: Dictionary = {}
	var raw_arts: Variant = src.get("artifacts", [])
	if typeof(raw_arts) == TYPE_ARRAY:
		for ra in raw_arts:
			if (bp["artifacts"] as Array).size() >= MAX_ARTIFACTS:
				break
			if typeof(ra) == TYPE_ARRAY and (ra as Array).size() >= 3 and typeof((ra as Array)[0]) == TYPE_STRING:
				var atype := str((ra as Array)[0])
				if atype in allowed_art_types:
					if is_singleton_artifact(atype):
						if seen_singletons.has(atype):
							continue
						seen_singletons[atype] = true
					var pt := _clean_pt_strict([(ra as Array)[1], (ra as Array)[2]])
					if not pt.is_empty():
						(bp["artifacts"] as Array).append([atype, pt[0], pt[1]])

	var raw_pils: Variant = src.get("pillars", [])
	if typeof(raw_pils) == TYPE_ARRAY:
		for rp in raw_pils:
			if (bp["pillars"] as Array).size() >= MAX_PILLARS:
				break
			var crp := _clean_rect_arr(rp, 18.0, 18.0)
			if not crp.is_empty():
				(bp["pillars"] as Array).append(crp)

	var raw_lans: Variant = src.get("lanterns", [])
	if typeof(raw_lans) == TYPE_ARRAY:
		for rl in raw_lans:
			if (bp["lanterns"] as Array).size() >= MAX_LANTERNS:
				break
			var pl := _clean_pt_strict(rl)
			if not pl.is_empty():
				(bp["lanterns"] as Array).append(pl)

	var raw_trees: Variant = src.get("trees", [])
	if typeof(raw_trees) == TYPE_ARRAY:
		for rt in raw_trees:
			if (bp["trees"] as Array).size() >= MAX_TREES:
				break
			if typeof(rt) == TYPE_ARRAY and (rt as Array).size() >= 2:
				var pt_t := _clean_pt_strict([(rt as Array)[0], (rt as Array)[1]])
				if pt_t.is_empty():
					continue
				var tk := str((rt as Array)[2]) if ((rt as Array).size() >= 3 and typeof((rt as Array)[2]) == TYPE_STRING) else "pine"
				if not (tk in ["pine", "plum", "willow"]):
					tk = "pine"
				(bp["trees"] as Array).append([pt_t[0], pt_t[1], tk])

	var raw_sec: Variant = src.get("secret", [])
	if typeof(raw_sec) == TYPE_ARRAY and (raw_sec as Array).size() >= 2:
		var sa: Array = raw_sec
		var sp := _clean_pt_strict([sa[0], sa[1]])
		if not sp.is_empty():
			var st_t := _clean_text(sa[2] if sa.size() >= 3 else "", 14, "自造《殘頁》")
			var st_l := _clean_text(sa[3] if sa.size() >= 4 else "", 34, "踏出尋常步履，方見造境匠心。")
			bp["secret"] = [sp[0], sp[1], st_t, st_l]

	var raw_ex: Variant = src.get("extra", {})
	var ex_in: Dictionary = raw_ex if typeof(raw_ex) == TYPE_DICTIONARY else {}
	var ex_out: Dictionary = {}
	match mode:
		"yin_yang":
			var wu_arr: Array = []
			if typeof(ex_in.get("wu_rects", [])) == TYPE_ARRAY:
				for r in ex_in["wu_rects"]:
					if wu_arr.size() >= MAX_WALLS:
						break
					var cr := _clean_rect_arr(r, 32.0, 32.0)
					if not cr.is_empty():
						wu_arr.append(cr)
			if wu_arr.is_empty():
				wu_arr = [[64, 288, 832, 64], [352, 48, 256, 112]]
			var th_arr: Array = []
			if typeof(ex_in.get("thresholds", [])) == TYPE_ARRAY:
				for r in ex_in["thresholds"]:
					if th_arr.size() >= MAX_THRESHOLDS:
						break
					var cr := _clean_rect_arr(r, 48.0, 40.0)
					if not cr.is_empty():
						th_arr.append(cr)
			if th_arr.is_empty():
				th_arr = [[160, 336, 96, 60]]
			ex_out["wu_rects"] = wu_arr
			ex_out["thresholds"] = th_arr
		"leaf_blind":
			var mw_arr: Array = []
			if typeof(ex_in.get("mountain_walls", [])) == TYPE_ARRAY:
				for r in ex_in["mountain_walls"]:
					if mw_arr.size() >= MAX_WALLS:
						break
					var cr := _clean_rect_arr(r, 24.0, 20.0)
					if not cr.is_empty():
						mw_arr.append(cr)
			ex_out["mountain_walls"] = mw_arr
			var sb_arr: Array = []
			if ex_in.has("sun_bridges") and typeof(ex_in["sun_bridges"]) == TYPE_ARRAY:
				for r in ex_in["sun_bridges"]:
					if sb_arr.size() >= MAX_FLOORS:
						break
					var cr_s := _clean_rect_arr(r, 28.0, 28.0)
					if not cr_s.is_empty():
						sb_arr.append(cr_s)
			if not sb_arr.is_empty():
				ex_out["sun_bridges"] = sb_arr
		"winding_path":
			var fp_arr: Array = []
			if typeof(ex_in.get("fixed_pylons", [])) == TYPE_ARRAY:
				for p in ex_in["fixed_pylons"]:
					if fp_arr.size() >= MAX_FIXED_PYLONS:
						break
					var cp := _clean_pt_strict(p)
					if not cp.is_empty():
						fp_arr.append(cp)
			var zr_arr: Array = []
			if typeof(ex_in.get("zen_rocks", [])) == TYPE_ARRAY:
				for rk in ex_in["zen_rocks"]:
					if zr_arr.size() >= MAX_ZEN_ROCKS:
						break
					if typeof(rk) == TYPE_ARRAY and (rk as Array).size() >= 2:
						var p := _clean_pt_strict([(rk as Array)[0], (rk as Array)[1]])
						if not p.is_empty():
							var raw_rad: Variant = (rk as Array)[2] if (rk as Array).size() >= 3 else 36
							var rad := clampi(safe_int(raw_rad, 36), 22, 54)
							zr_arr.append([p[0], p[1], rad])
			ex_out["fixed_pylons"] = fp_arr
			ex_out["zen_rocks"] = zr_arr
			if ex_in.has("max_span") and is_valid_number(ex_in["max_span"]):
				ex_out["max_span"] = clampi(safe_int(ex_in["max_span"], 268), 160, 320)
		"tide_stones":
			var lr_arr: Array = []
			if typeof(ex_in.get("low_tide_floors", [])) == TYPE_ARRAY:
				for r in ex_in["low_tide_floors"]:
					if lr_arr.size() >= MAX_FLOORS:
						break
					var cr := _clean_rect_arr(r, 36.0, 36.0)
					if not cr.is_empty():
						lr_arr.append(cr)
			var hr_arr: Array = []
			if typeof(ex_in.get("high_tide_rafts", [])) == TYPE_ARRAY:
				for r in ex_in["high_tide_rafts"]:
					if hr_arr.size() >= MAX_FLOORS:
						break
					var cr := _clean_rect_arr(r, 36.0, 36.0)
					if not cr.is_empty():
						hr_arr.append(cr)
			ex_out["low_tide_floors"] = lr_arr
			ex_out["high_tide_rafts"] = hr_arr
		"split_unite":
			var dw_arr: Array = []
			if typeof(ex_in.get("divider_walls", [])) == TYPE_ARRAY:
				for r in ex_in["divider_walls"]:
					if dw_arr.size() >= MAX_WALLS:
						break
					var cr := _clean_rect_arr(r, 14.0, 14.0)
					if not cr.is_empty():
						dw_arr.append(cr)
			var gr := _clean_rect_arr(ex_in.get("gate_rect", [304, 152, 352, 18]), 32.0, 14.0)
			if gr.is_empty():
				gr = [304, 152, 352, 18]
			var pl_arr: Array = []
			if typeof(ex_in.get("plates", [])) == TYPE_ARRAY:
				for p in ex_in["plates"]:
					if pl_arr.size() >= MAX_PLATES:
						break
					var cp := _clean_pt_strict(p)
					if not cp.is_empty():
						pl_arr.append(cp)
			ex_out["divider_walls"] = dw_arr
			ex_out["gate_rect"] = gr
			ex_out["plates"] = pl_arr
			var ig_arr: Array = []
			if ex_in.has("inner_gates") and typeof(ex_in["inner_gates"]) == TYPE_ARRAY:
				for ig in ex_in["inner_gates"]:
					if ig_arr.size() >= 6:
						break
					if typeof(ig) == TYPE_ARRAY and (ig as Array).size() >= 6:
						var iga: Array = ig
						var cr_g := _clean_rect_arr([iga[0], iga[1], iga[2], iga[3]], 14.0, 14.0)
						var tp_g := _clean_pt_strict([iga[4], iga[5]])
						if not cr_g.is_empty() and not tp_g.is_empty():
							ig_arr.append([cr_g[0], cr_g[1], cr_g[2], cr_g[3], tp_g[0], tp_g[1]])
			if not ig_arr.is_empty():
				ex_out["inner_gates"] = ig_arr
		"wormhole_fold":
			var pb_arr: Array = []
			if ex_in.has("portal_blockers") and typeof(ex_in["portal_blockers"]) == TYPE_ARRAY:
				for r in ex_in["portal_blockers"]:
					if pb_arr.size() >= MAX_WALLS:
						break
					var cr_p := _clean_rect_arr(r, 14.0, 14.0)
					if not cr_p.is_empty():
						pb_arr.append(cr_p)
			if not pb_arr.is_empty():
				ex_out["portal_blockers"] = pb_arr
			var sw_p := _clean_pt_strict(ex_in.get("star_switch", []))
			if not sw_p.is_empty():
				ex_out["star_switch"] = sw_p
			var sgb := _clean_rect_arr(ex_in.get("star_gate_blocker", []), 14.0, 14.0)
			if not sgb.is_empty():
				ex_out["star_gate_blocker"] = sgb
	if dl_pre != "":
		ex_out["dual_law"] = dl_pre
	bp["extra"] = ex_out

	# 雙重密碼學驗證：同時核對 SHA-256 幾何指紋（含樹木）與作者基準封印，杜絕竄改幾何或偽造 0 步成績！
	var expected_hash := compute_blueprint_hash(bp)
	var claimed_hash := str(src.get("verified_hash", "")) if typeof(src.get("verified_hash", "")) == TYPE_STRING else ""
	var acts_clean := clampi(safe_int(src.get("author_actions", 0), 0), 0, 9999)
	var time_clean := clampi(safe_int(src.get("author_time_ms", 0), 0), 0, 3599999)
	var sec_clean := bool(src.get("author_secret_cleared", false)) if typeof(src.get("author_secret_cleared", false)) == TYPE_BOOL else false
	var claimed_seal := str(src.get("bench_seal", "")) if typeof(src.get("bench_seal", "")) == TYPE_STRING else ""
	var expected_seal := compute_benchmark_seal(expected_hash, acts_clean, time_clean, sec_clean)
	var is_ver := (
		typeof(src.get("author_verified", false)) == TYPE_BOOL
		and bool(src.get("author_verified", false))
		and claimed_hash == expected_hash
		and claimed_seal == expected_seal
		and acts_clean >= 0
	)
	bp["author_verified"] = is_ver
	bp["author_actions"] = acts_clean if is_ver else 0
	bp["author_time_ms"] = time_clean if is_ver else 0
	bp["author_secret_cleared"] = sec_clean if is_ver else false
	bp["verified_hash"] = expected_hash if is_ver else ""
	bp["bench_seal"] = expected_seal if is_ver else ""
	return bp


## 將自訂藍圖編譯為與官方 CourtyardLevels 完全同構之引擎關卡字典（100% 複用現有物理與渲染管線！）
static func compile_to_level(raw_bp: Dictionary) -> Dictionary:
	var bp := sanitize_blueprint(raw_bp)
	var mode: String = str(bp["mode"])
	var info := get_mode_info(mode)
	var theme_cid: int = int(info["theme_cid"])
	var base_lv := CourtyardLevels.get_level(theme_cid)
	var pal: Dictionary = (base_lv["palette"] as Dictionary).duplicate(true)

	var floors: Array = []
	for rf in bp["floors"]:
		floors.append(Rect2(float(rf[0]), float(rf[1]), float(rf[2]), float(rf[3])))

	var walls: Array = []
	for rw in bp["walls"]:
		walls.append({
			"rect": Rect2(float(rw[0]), float(rw[1]), float(rw[2]), float(rw[3])),
			"wall_type": "indigo" if str(rw[4]) == "i" else "terracotta",
		})

	var pillars: Array = []
	for rp in bp["pillars"]:
		pillars.append(Rect2(float(rp[0]), float(rp[1]), float(rp[2]), float(rp[3])))

	var lanterns: Array = []
	for rl in bp["lanterns"]:
		lanterns.append(Vector2(float(rl[0]), float(rl[1])))

	var trees: Array = []
	for rt in bp["trees"]:
		trees.append({"pos": Vector2(float(rt[0]), float(rt[1])), "kind": str(rt[2]), "scale": 0.90})

	var artifacts: Array = []
	var type_counters: Dictionary = {}
	for ra in bp["artifacts"]:
		var atype := str(ra[0])
		var cnt := int(type_counters.get(atype, 0))
		type_counters[atype] = cnt + 1
		var p := Vector2(float(ra[1]), float(ra[2]))
		artifacts.append(_build_engine_artifact(atype, cnt, p))

	var author_acts := int(bp["author_actions"])
	var lv: Dictionary = {
		"id": CUSTOM_CHAPTER_ID,
		"is_custom": true,
		"theme_cid": theme_cid,
		"base_y": 0.0,
		"mode": mode,
		"chapter_zh": "文境造景",
		"title": str(bp["title"]),
		"quote": str(bp["quote"]),
		"source": "作者：%s" % str(bp["author"]),
		"seal_char": str(info["seal"]),
		"par_actions": maxi(1, author_acts) if bool(bp["author_verified"]) else 8,
		"compendium_note": str(info["rule_short"]),
		"rule_short": str(info["rule_short"]),
		"hints": [str(info["rule_short"]), "此為玩家自造庭院，試著活用本境空間法則並留意隱藏殘頁。"],
		"bounds": SAFE_BOUNDS if mode == "yin_yang" else Rect2(44, 34, 872, 492),
		"start_pos": Vector2(float(bp["start"][0]), float(bp["start"][1])),
		"goal_pos": Vector2(float(bp["goal"][0]), float(bp["goal"][1])),
		"goal_radius": 32.0,
		"floors": floors,
		"walls": walls,
		"pillars": pillars,
		"lanterns": lanterns,
		"trees": trees,
		"artifacts": artifacts,
		"palette": pal,
		"forge_meta": {
			"bp_id": str(bp["id"]),
			"author": str(bp["author"]),
			"author_verified": bool(bp["author_verified"]),
			"author_actions": author_acts,
			"author_time_ms": int(bp["author_time_ms"]),
			"author_secret_cleared": bool(bp["author_secret_cleared"]),
		},
	}

	var sec: Array = bp["secret"]
	if sec.size() >= 4:
		lv["secret_stele"] = {
			"pos": Vector2(float(sec[0]), float(sec[1])),
			"title": str(sec[2]),
			"line": str(sec[3]),
		}

	var ex: Dictionary = bp["extra"]
	if ex.has("dual_law"):
		lv["dual_law"] = str(ex["dual_law"])
	match mode:
		"mirror_moon":
			lv["water_rect"] = Rect2(58, 46, 844, 468)
			lv["lotus_pads"] = [Vector2(396, 336), Vector2(564, 224), Vector2(448, 128), Vector2(520, 428)]
		"yin_yang":
			var wus: Array = []
			for r in ex.get("wu_rects", []):
				wus.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			var ths: Array = []
			for r in ex.get("thresholds", []):
				ths.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			lv["wu_rects"] = wus
			lv["thresholds"] = ths
		"leaf_blind":
			var mws: Array = []
			for r in ex.get("mountain_walls", []):
				mws.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			lv["mountain_walls"] = mws
			var sbs: Array = []
			for r in ex.get("sun_bridges", []):
				sbs.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			if not sbs.is_empty():
				lv["sun_bridges"] = sbs
		"winding_path":
			lv["max_span"] = float(ex.get("max_span", 268.0))
			var fps: Array = []
			for p in ex.get("fixed_pylons", []):
				fps.append(Vector2(float(p[0]), float(p[1])))
			var zrs: Array = []
			for rk in ex.get("zen_rocks", []):
				zrs.append({"pos": Vector2(float(rk[0]), float(rk[1])), "radius": float(rk[2])})
			lv["fixed_pylons"] = fps
			lv["zen_rocks"] = zrs
		"tide_stones":
			lv["water_rect"] = Rect2(58, 46, 844, 468)
			var lrs: Array = []
			for r in ex.get("low_tide_floors", []):
				lrs.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			var hrs: Array = []
			for r in ex.get("high_tide_rafts", []):
				hrs.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			lv["low_tide_floors"] = lrs
			lv["high_tide_rafts"] = hrs
		"split_unite":
			var dws: Array = []
			for r in ex.get("divider_walls", []):
				dws.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			var gr_a: Array = ex.get("gate_rect", [304, 152, 352, 18])
			var pls: Array = []
			for p in ex.get("plates", []):
				pls.append(Vector2(float(p[0]), float(p[1])))
			lv["divider_walls"] = dws
			lv["gate_rect"] = Rect2(float(gr_a[0]), float(gr_a[1]), float(gr_a[2]), float(gr_a[3]))
			lv["plates"] = pls
			lv["plate_radius"] = 34.0
			var igs: Array = []
			for ig in ex.get("inner_gates", []):
				igs.append({
					"rect": Rect2(float(ig[0]), float(ig[1]), float(ig[2]), float(ig[3])),
					"trigger_pos": Vector2(float(ig[4]), float(ig[5])),
					"trigger_radius": 34.0,
				})
			if not igs.is_empty():
				lv["inner_gates"] = igs
		"wormhole_fold":
			lv["cast_dist"] = 215.0
			lv["portal_radius"] = 32.0
			var pbs: Array = []
			for r in ex.get("portal_blockers", []):
				pbs.append(Rect2(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
			if not pbs.is_empty():
				lv["portal_blockers"] = pbs
			var sw_a: Array = ex.get("star_switch", [])
			if sw_a.size() >= 2:
				lv["star_switch"] = Vector2(float(sw_a[0]), float(sw_a[1]))
			var sgb_a: Array = ex.get("star_gate_blocker", [])
			if sgb_a.size() >= 4:
				lv["star_gate_blocker"] = Rect2(float(sgb_a[0]), float(sgb_a[1]), float(sgb_a[2]), float(sgb_a[3]))
	return lv


static func _build_engine_artifact(atype: String, idx: int, pos: Vector2) -> Dictionary:
	var sufs: Array[String] = ["甲", "乙", "丙", "丁", "戊", "己"]
	var suf: String = sufs[mini(idx, 5)]
	match atype:
		"gui":
			return {"id": "gui" if idx == 0 else ("gui_%d" % idx), "label": "青銅圓規", "shape": "circle", "radius": 124.0, "pos": pos}
		"ju":
			return {"id": "ju" if idx == 0 else ("ju_%d" % idx), "label": "鎏金曲尺", "shape": "square", "half_size": 96.0, "pos": pos}
		"well_orb":
			return {"id": "well_orb" if idx == 0 else ("well_orb_%d" % idx), "label": "井心玉樞", "shape": "orb", "radius": 20.0, "pos": pos}
		"flower":
			return {"id": "flower_a" if idx == 0 else ("flower_b" if idx == 1 else "flower_%d" % idx), "label": "花影石・%s" % suf, "shape": "block", "half_size": 62.0, "pos": pos}
		"taiji":
			return {"id": "yy_%d" % idx, "label": "相生印塊・%s" % suf, "shape": "stamp_block", "half_size": 54.0, "stamp": "wu", "pos": pos}
		"leaf":
			return {"id": "leaf_%d" % idx, "label": "銀杏葉屏・%s" % suf, "shape": "ginkgo_leaf", "radius": 28.0, "pos": pos}
		"pylon":
			return {"id": "pylon_%d" % idx, "label": "翠玉樁・%s" % suf, "shape": "jade_pylon", "radius": 22.0, "pos": pos}
		"pier":
			return {"id": "pier_%d" % idx, "label": "高墩石柱・%s" % suf, "shape": "tide_pier", "half_size": 46.0, "pos": pos}
		"censer":
			return {"id": "censer_%d" % idx, "label": "青銅香鼎・%s" % suf, "shape": "censer", "radius": 24.0, "pos": pos}
		_:
			return {"id": "gui_%d" % idx, "label": "青銅圓規", "shape": "circle", "radius": 124.0, "pos": pos}


## 統一可玩性前置驗證（供編輯器試玩、自證與外部短碼匯入共用，杜絕出生點卡牆／缺核心器物／起終點重疊）
static func validate_playable(raw_bp: Dictionary) -> String:
	var msg := _validate_playable_zh(raw_bp)
	return "" if msg == "" else LocForge.tr_f(msg)


static func _validate_playable_zh(raw_bp: Dictionary) -> String:
	var bp := sanitize_blueprint(raw_bp)
	var mode: String = str(bp["mode"])
	var sp := Vector2(float(bp["start"][0]), float(bp["start"][1]))
	var gp := Vector2(float(bp["goal"][0]), float(bp["goal"][1]))
	if sp.distance_to(gp) < 52.0:
		return "起點與終點距離過近（須相隔至少 52px）。"
	if mode in ["fang_yuan", "grand_synthesis"]:
		var has_g := false
		var has_j := false
		for a in bp["artifacts"]:
			if str(a[0]) == "gui":
				has_g = true
			elif str(a[0]) == "ju":
				has_j = true
		if not (has_g and has_j):
			return "此法則必須同時包含「青銅圓規」與「鎏金曲尺」方能解鎖終點。"
	elif mode == "well_sky":
		var has_w := false
		for a in bp["artifacts"]:
			if str(a[0]) == "well_orb":
				has_w = true
		if not has_w:
			return "坐井觀天法則必須放置一枚「井心玉樞」。"
	var lv := compile_to_level(bp)
	var st := SpatialRules.create_initial_state(lv)
	if not SpatialRules.is_body_valid(lv, st, st["player_pos"] as Vector2):
		return "旅人起點未落於可通行石面或與障礙重疊，請移至安全石台。"
	for pil in lv.get("pillars", []):
		if (pil as Rect2).has_point(gp):
			return "終點祭壇不可置於青石高柱之內，請略移位置。"
	for tr in lv.get("trees", []):
		if gp.distance_to(tr["pos"] as Vector2) <= 10.0:
			return "終點祭壇與庭院花木樹幹重疊，請略移位置。"
	if mode == "winding_path":
		for rk in lv.get("zen_rocks", []):
			if gp.distance_to(rk["pos"] as Vector2) <= float(rk["radius"]):
				return "終點祭壇不可埋於太湖奇岩之內。"
	return ""


static func format_time_ms(ms: int) -> String:
	var clamped := maxi(0, ms)
	var secs := float(clamped) / 1000.0
	var mins := int(secs) / 60
	var rem := secs - float(mins * 60)
	if mins > 0:
		return "%d:%04.1f" % [mins, rem]
	if LocKit.get_locale() == "en":
		return "%.1fs" % rem
	return "%.1f 秒" % rem
