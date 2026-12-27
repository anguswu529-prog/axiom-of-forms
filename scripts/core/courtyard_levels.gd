class_name CourtyardLevels
extends RefCounted
## 四篇文言文無縫連境開放庭院藍圖（垂直連貫雲橋、飛簷牌坊、松柳燈籠與精雕建築座標）

const CHAPTER_STRIDE_Y := 760.0
const SUMMIT_RECT := Rect2(204.0, -37780.0, 552.0, 234.0)
const SUMMIT_GOAL_POS := Vector2(480.0, -37662.0)

static var _sky_palettes_cache: Dictionary = {}
static var _bridges_cache: Array[Dictionary] = []
static var _levels_cache: Dictionary = {}
static var _all_levels_cache: Array[Dictionary] = []


static func _freeze_deep(v: Variant) -> void:
	if typeof(v) == TYPE_DICTIONARY:
		var d: Dictionary = v
		for k in d.keys():
			_freeze_deep(d[k])
		d.make_read_only()
	elif typeof(v) == TYPE_ARRAY:
		var a: Array = v
		for item in a:
			_freeze_deep(item)
		a.make_read_only()


static func get_chapter_base_y(chapter_id: int) -> float:
	return -float(chapter_id - 1) * CHAPTER_STRIDE_Y


static func get_all_levels() -> Array[Dictionary]:
	if not _all_levels_cache.is_empty():
		return _all_levels_cache
	var out: Array[Dictionary] = []
	for cid in range(1, GameState.TOTAL_CHAPTERS + 1):
		out.append(get_level(cid))
	out.make_read_only()
	_all_levels_cache = out
	return _all_levels_cache


## 按需單章建構並深度唯讀冷凍快取（O(1) 零配置回傳，消除每呼叫 duplicate(true) 堆記憶體風暴）
static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 1, GameState.TOTAL_CHAPTERS)
	if _levels_cache.has(cid):
		return _levels_cache[cid] as Dictionary
	var lv: Dictionary
	match cid:
		1:
			lv = _build_ch1()
		2:
			lv = _build_ch2()
		3:
			lv = _build_ch3()
		4:
			lv = _build_ch4()
		5, 6, 7, 8, 9, 10:
			lv = CourtyardLevelsExt.get_level(cid)
		11, 12, 13, 14, 15, 16, 17, 18, 19, 20:
			lv = CourtyardLevelsAct2.get_level(cid)
		21, 22, 23, 24, 25, 26, 27, 28, 29, 30:
			lv = CourtyardLevelsAct3.get_level(cid)
		31, 32, 33, 34, 35, 36, 37, 38, 39, 40:
			lv = CourtyardLevelsAct4.get_level(cid)
		41, 42, 43, 44, 45, 46, 47, 48, 49, 50:
			lv = CourtyardLevelsAct5.get_level(cid)
		_:
			lv = _build_ch1()
	lv["mode_id"] = SpatialRules.mode_to_id(str(lv.get("mode", "")))
	var sfl: Array[Rect2] = []
	for fl in lv.get("floors", []):
		sfl.append(fl as Rect2)
	sfl.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.end.y < b.end.y)
	lv["_sorted_floors"] = sfl
	_freeze_deep(lv)
	_levels_cache[cid] = lv
	return lv


## 極輕量天幕四色查表（靜態深層唯讀快取，零每幀配置，供跨十章天光平滑混合而不強迫常駐離境章節）
static func get_sky_palette(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 1, GameState.TOTAL_CHAPTERS)
	if _sky_palettes_cache.is_empty():
		var raw_pals: Dictionary = {
			1: {
				"sky_top": Color("#7EA0AA"),
				"sky_mid": Color("#BFD3D3"),
				"sky_bottom": Color("#EFECE3"),
				"sun_tint": Color("#FFE6BD"),
			},
			2: {
				"sky_top": Color("#63798F"),
				"sky_mid": Color("#A9BDC9"),
				"sky_bottom": Color("#E9E6DD"),
				"sun_tint": Color("#FFD9B3"),
			},
			3: {
				"sky_top": Color("#6E5E80"),
				"sky_mid": Color("#AE98B4"),
				"sky_bottom": Color("#F1E4EC"),
				"sun_tint": Color("#FFE0CC"),
			},
			4: {
				"sky_top": Color("#3C4D63"),
				"sky_mid": Color("#7F95AA"),
				"sky_bottom": Color("#E2E7EC"),
				"sun_tint": Color("#FFE4B8"),
			},
		}
		for ext_cid in range(5, 11):
			raw_pals[ext_cid] = CourtyardLevelsExt.get_sky_palette(ext_cid)
		for act2_cid in range(11, 21):
			raw_pals[act2_cid] = CourtyardLevelsAct2.get_sky_palette(act2_cid)
		for act3_cid in range(21, 31):
			raw_pals[act3_cid] = CourtyardLevelsAct3.get_sky_palette(act3_cid)
		for act4_cid in range(31, 41):
			raw_pals[act4_cid] = CourtyardLevelsAct4.get_sky_palette(act4_cid)
		for act5_cid in range(41, GameState.TOTAL_CHAPTERS + 1):
			raw_pals[act5_cid] = CourtyardLevelsAct5.get_sky_palette(act5_cid)
		for k in raw_pals.keys():
			(raw_pals[k] as Dictionary).make_read_only()
		raw_pals.make_read_only()
		_sky_palettes_cache = raw_pals
	return _sky_palettes_cache[cid] as Dictionary


## 取得十座無縫連境雲橋（靜態深層唯讀快取，消除每幀與移動熱路徑重複配置）
static func get_seamless_bridges() -> Array[Dictionary]:
	if not _bridges_cache.is_empty():
		return _bridges_cache
	var built: Array[Dictionary] = [
		{
			"id": "bridge_1_2",
			"from_chapter": 1,
			"to_chapter": 2,
			"rects": [Rect2(432.0, -266.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, 48.0),
			"lanterns": [Vector2(436, -34), Vector2(524, -34), Vector2(436, -142), Vector2(524, -142)],
		},
		{
			"id": "bridge_2_3",
			"from_chapter": 2,
			"to_chapter": 3,
			"rects": [Rect2(432.0, -1026.0, 96.0, 334.0)],
			"arch_pos": Vector2(480.0, -708.0),
			"lanterns": [Vector2(436, -792), Vector2(524, -792), Vector2(436, -906), Vector2(524, -906)],
		},
		{
			"id": "bridge_3_4",
			"from_chapter": 3,
			"to_chapter": 4,
			"rects": [
				Rect2(732.0, -1596.0, 96.0, 186.0),
				Rect2(432.0, -1596.0, 396.0, 92.0),
				Rect2(432.0, -1786.0, 96.0, 206.0),
			],
			"arch_pos": Vector2(780.0, -1428.0),
			"lanterns": [Vector2(736, -1462), Vector2(824, -1462), Vector2(620, -1594), Vector2(620, -1504), Vector2(436, -1680), Vector2(524, -1680)],
		},
		{
			"id": "bridge_4_5",
			"from_chapter": 4,
			"to_chapter": 5,
			"rects": [Rect2(432.0, -2546.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, -2232.0),
			"lanterns": [Vector2(436, -2314), Vector2(524, -2314), Vector2(436, -2426), Vector2(524, -2426)],
		},
		{
			"id": "bridge_5_6",
			"from_chapter": 5,
			"to_chapter": 6,
			"rects": [Rect2(432.0, -3306.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, -2992.0),
			"lanterns": [Vector2(436, -3074), Vector2(524, -3074), Vector2(436, -3186), Vector2(524, -3186)],
		},
		{
			"id": "bridge_6_7",
			"from_chapter": 6,
			"to_chapter": 7,
			"rects": [Rect2(432.0, -4066.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, -3752.0),
			"lanterns": [Vector2(436, -3834), Vector2(524, -3834), Vector2(436, -3946), Vector2(524, -3946)],
		},
		{
			"id": "bridge_7_8",
			"from_chapter": 7,
			"to_chapter": 8,
			"rects": [Rect2(432.0, -4826.0, 96.0, 332.0)],
			"arch_pos": Vector2(480.0, -4510.0),
			"lanterns": [Vector2(436, -4594), Vector2(524, -4594), Vector2(436, -4706), Vector2(524, -4706)],
		},
		{
			"id": "bridge_8_9",
			"from_chapter": 8,
			"to_chapter": 9,
			"rects": [Rect2(432.0, -5586.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, -5272.0),
			"lanterns": [Vector2(436, -5354), Vector2(524, -5354), Vector2(436, -5466), Vector2(524, -5466)],
		},
		{
			"id": "bridge_9_10",
			"from_chapter": 9,
			"to_chapter": 10,
			"rects": [Rect2(432.0, -6346.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, -6032.0),
			"lanterns": [Vector2(436, -6114), Vector2(524, -6114), Vector2(436, -6226), Vector2(524, -6226)],
		},
	]
	# 第拾境至第參拾境（10->11 .. 29->30）垂直連境雲橋＋第參拾境登頂雲橋
	for cid_b in range(10, GameState.TOTAL_CHAPTERS):
		var by_b := get_chapter_base_y(cid_b)
		built.append({
			"id": "bridge_%d_%d" % [cid_b, cid_b + 1],
			"from_chapter": cid_b,
			"to_chapter": cid_b + 1,
			"rects": [Rect2(432.0, by_b - 266.0, 96.0, 330.0)],
			"arch_pos": Vector2(480.0, by_b + 48.0),
			"lanterns": [
				Vector2(436, by_b - 34.0), Vector2(524, by_b - 34.0),
				Vector2(436, by_b - 146.0), Vector2(524, by_b - 146.0),
			],
		})
	var by_last := get_chapter_base_y(GameState.TOTAL_CHAPTERS)
	built.append({
		"id": "bridge_%d_summit" % GameState.TOTAL_CHAPTERS,
		"from_chapter": GameState.TOTAL_CHAPTERS,
		"to_chapter": GameState.TOTAL_CHAPTERS + 1,
		"rects": [Rect2(432.0, by_last - 322.0, 96.0, 386.0)],
		"arch_pos": Vector2(480.0, by_last + 48.0),
		"lanterns": [
			Vector2(436, by_last - 40.0), Vector2(524, by_last - 40.0),
			Vector2(436, by_last - 168.0), Vector2(524, by_last - 168.0),
			Vector2(436, by_last - 278.0), Vector2(524, by_last - 278.0),
		],
	})
	for br in built:
		(br["rects"] as Array).make_read_only()
		(br["lanterns"] as Array).make_read_only()
		br.make_read_only()
	built.make_read_only()
	_bridges_cache = built
	return _bridges_cache


## 第壹章：《無規矩，不成方圓》—— 實石執器＋正方／斜菱雙向幾何拓界
static func _build_ch1() -> Dictionary:
	return {
		"id": 1,
		"base_y": get_chapter_base_y(1),
		"mode": "fang_yuan",
		"chapter_zh": "第壹章",
		"title": "無規矩，不成方圓",
		"quote": "離婁之明，公輸子之巧，不以規矩，不能成方圓。",
		"source": "《孟子・離婁上》",
		"seal_char": "圓",
		"par_actions": 21,
		"compendium_note": "混沌霧海本無道路，執「規」為圓、執「矩」為方，所落之處即凝虛成地；然唯有立足實體石台方可收回遠器，善用正方斜角與菱方尖端，方能渡海合璧。",
		"rule_short": "立於實石方能收器；按 Q 切正方 0°（斜向最長）與斜菱 45°（正向最長）。",
		"hints": [
			"【方向微提示】「實石執器」法則下不可踩在霧域中凌空回抽遠器。先借圓規西渡取回曲尺，將雙器齊聚南庭後，方有足夠跨距渡往東北浮島。",
			"【關鍵機制點撥】曲尺 0° 正方在 45° 斜角對跨最長，而按 Q 轉為 45° 斜菱時在南北正向伸展最遠！南庭往東北浮島是南北直壑（須 45° 斜菱），東北浮島往北壇卻是西北斜壑（須轉回 0° 正方）。",
			"【完整思路】1. 以圓規西渡取回曲尺並於南庭收回圓規。2. 南庭東北角放圓規，切 Q 為 45° 斜菱踩圓規放曲尺，登東北浮島收回雙器。3. 浮島西北角放圓規，按 Q 轉回 0° 正方斜跨登北壇收回雙器。4. 雙器同置北壇並按 Q 轉 45° 合璧開橋。"
		],
		"bounds": Rect2(40, 32, 880, 496),
		"start_pos": Vector2(480, 460),
		"goal_pos": Vector2(480, 96),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(182, 118), "title": "初境《方外》", "line": "圓規畫不出心之所向，走出線外才看見雲海。"},
		"floors": [
			Rect2(284, 416, 482, 92),   # 南主庭（x: 284..766, y: 416..508）
			Rect2(88, 396, 132, 104),   # 西曲尺亭（距南庭 64px，單圓規可渡）
			Rect2(636, 224, 130, 68),   # 東北中繼石島（距南庭直距 124px，強制圓規+45°斜菱！）
			Rect2(340, 48, 212, 100),   # 北方問道壇（距中繼島斜距 113px，強制圓規+0°正方、45°斜菱受阻！）
			Rect2(138, 82, 88, 72),     # 西北殘頁孤嶼（距北壇 114px，須雙器接力西渡）
		],
		"pillars": [
			Rect2(302, 476, 24, 24),
			Rect2(732, 476, 24, 24),
			Rect2(354, 62, 22, 22),
			Rect2(516, 62, 22, 22),
		],
		"lanterns": [
			Vector2(386, 484), Vector2(574, 484),
			Vector2(114, 476), Vector2(742, 246),
			Vector2(414, 72), Vector2(534, 72),
		],
		"trees": [
			{"pos": Vector2(112, 422), "kind": "plum", "scale": 0.92},
			{"pos": Vector2(746, 444), "kind": "pine", "scale": 0.92},
			{"pos": Vector2(744, 268), "kind": "plum", "scale": 0.72},
			{"pos": Vector2(368, 122), "kind": "willow", "scale": 0.80},
		],
		"artifacts": [
			{
				"id": "gui",
				"label": "規・圓域",
				"shape": "circle",
				"radius": 82.0,
				"pos": Vector2(686, 458),
			},
			{
				"id": "ju",
				"label": "矩・方域",
				"shape": "square",
				"half_size": 54.0,
				"pos": Vector2(154, 448),
			},
		],
		"palette": {
			"sky_top": Color("#7EA0AA"),
			"sky_mid": Color("#BFD3D3"),
			"sky_bottom": Color("#EFECE3"),
			"sun_tint": Color("#FFE6BD"),
			"floor_top": Color("#F6F2E8"),
			"floor_shade": Color("#E6DFD2"),
			"floor_side": Color("#A8BCBF"),
			"floor_deep": Color("#6F8A93"),
			"wall_top": Color("#EFEAE0"),
			"wall_front": Color("#95ACB2"),
			"gui_fill": Color("#B6DCD5"),
			"gui_rim": Color("#3C7D76"),
			"ju_fill": Color("#EED5B0"),
			"ju_rim": Color("#B07339"),
			"foliage_a": Color("#5D877E"),
			"foliage_b": Color("#DF9E96"),
			"accent": Color("#C25138"),
			"ink": Color("#20323A"),
			"gold": Color("#CF9B4E"),
		},
	}


## 第貳章：《坐井觀天》—— 雙界圓域井環＋廣窄悖論三重氣閘
static func _build_ch2() -> Dictionary:
	return {
		"id": 2,
		"base_y": get_chapter_base_y(2),
		"mode": "well_sky",
		"chapter_zh": "第貳章",
		"title": "坐井觀天",
		"quote": "坐井而觀天，曰天小者，非天小也。",
		"source": "韓愈《原道》",
		"seal_char": "天",
		"par_actions": 8,
		"compendium_note": "身在井內，唯見一方天圓而阻於青壁；躍出井口，方知塵世與蒼穹互為虛實。狹處必收窄觀以免封死青門，遠處必展廣視方能隔空融陶。",
		"rule_short": "環內融暖陶、環外穿青黛；狹門須窄觀、深殿須廣視（Q）。",
		"hints": [
			"【方向微提示】中庭青黛窄門兩側緊收，若於此處開廣視將連門帶牆一併封死！務必先以「窄觀（76）」借側身越過青黛窄門，再隔門取回玉樞。",
			"【關鍵機制點撥】北側主殿外青內陶相距逾 90 步，窄觀（76）從青壁外絕觸不及內層暖陶壁；須將玉樞定錨於青壁南外並按 Q 展闊為「廣視（156）」，再從環外繞行西側或東側切入青壁。",
			"【完整思路】1. 持玉樞穿南陶壁進入中前庭，放於西角（保持窄觀）自東側穿過青黛窄門，北側隔門收回玉樞。2. 將玉樞置於北殿外青壁正南緣並按 Q 展開廣視融穿內陶壁。3. 繞行大環外側經西北或東北穿入外青壁，直抵北壇。（東翼殘頁可於東北高台切廣視一舉融開東陶壁）"
		],
		"bounds": Rect2(56, 40, 848, 480),
		"start_pos": Vector2(480, 466),
		"goal_pos": Vector2(480, 118),
		"goal_radius": 30.0,
		"secret_stele": {"pos": Vector2(786, 256), "title": "貳境《天外》", "line": "井口再窄，也關不住抬頭看雲的人。"},
		"floors": [
			Rect2(246, 48, 468, 178),
			Rect2(138, 214, 684, 194),
			Rect2(292, 396, 376, 112),
		],
		"pillars": [
			Rect2(252, 54, 20, 20),
			Rect2(688, 54, 20, 20),
			# 鎖緊中庭青黛氣閘兩翼，迫使此段嚴格採窄觀（76）通過！
			Rect2(138, 316, 234, 72),
			Rect2(588, 316, 94, 72),
			Rect2(372, 316, 48, 20),
			Rect2(540, 316, 48, 20),
			# 東翼殘頁暗庫南側實壁，封死南端直闖
			Rect2(682, 316, 140, 20),
		],
		"lanterns": [
			Vector2(354, 492), Vector2(606, 492),
			Vector2(218, 244), Vector2(656, 244),
			Vector2(436, 134), Vector2(524, 134),
		],
		"trees": [
			{"pos": Vector2(174, 258), "kind": "plum", "scale": 0.90},
			{"pos": Vector2(792, 372), "kind": "pine", "scale": 0.84},
			{"pos": Vector2(326, 468), "kind": "willow", "scale": 0.84},
			{"pos": Vector2(634, 468), "kind": "willow", "scale": 0.84},
		],
		"walls": [
			# 第一關：南陶壁（持玉樞穿過）
			{"rect": Rect2(292, 386, 376, 20), "wall_type": "terracotta"},
			# 第二關：中庭 120px 青黛窄門（狹腔寬僅 216px，廣視 156 必封死，強制窄觀 76！）
			{"rect": Rect2(420, 316, 120, 20), "wall_type": "indigo"},
			# 第三關：北殿外青內陶雙重寶庫（外青距內陶 94px，強制廣視 156 隔牆融陶再繞行！）
			{"rect": Rect2(332, 52, 296, 20), "wall_type": "indigo"},
			{"rect": Rect2(332, 226, 296, 20), "wall_type": "indigo"},
			{"rect": Rect2(332, 72, 20, 154), "wall_type": "indigo"},
			{"rect": Rect2(608, 72, 20, 154), "wall_type": "indigo"},
			{"rect": Rect2(396, 74, 168, 20), "wall_type": "terracotta"},
			{"rect": Rect2(396, 156, 168, 20), "wall_type": "terracotta"},
			{"rect": Rect2(396, 94, 20, 62), "wall_type": "terracotta"},
			{"rect": Rect2(544, 94, 20, 62), "wall_type": "terracotta"},
			# 隱藏殘頁東翼雙重鎖（外青 x=688..708，內陶 x=742..762；須於東南露台三角定錨廣視！）
			{"rect": Rect2(688, 214, 20, 102), "wall_type": "indigo"},
			{"rect": Rect2(742, 214, 20, 102), "wall_type": "terracotta"},
		],
		"artifacts": [
			{
				"id": "well_orb",
				"label": "井心玉樞",
				"shape": "orb",
				"radius": 20.0,
				"pos": Vector2(368, 446),
			},
		],
		"palette": {
			"sky_top": Color("#63798F"),
			"sky_mid": Color("#A9BDC9"),
			"sky_bottom": Color("#E9E6DD"),
			"sun_tint": Color("#FFD9B3"),
			"floor_top": Color("#F3EFE6"),
			"floor_shade": Color("#E5DDD0"),
			"floor_side": Color("#AEB9C2"),
			"floor_deep": Color("#75899B"),
			"terra_top": Color("#E5B496"),
			"terra_front": Color("#B6785B"),
			"indigo_top": Color("#8FAAC2"),
			"indigo_front": Color("#54708C"),
			"well_fill": Color("#B4DCD9"),
			"well_rim": Color("#347274"),
			"foliage_a": Color("#547C7A"),
			"foliage_b": Color("#DC9482"),
			"accent": Color("#C25138"),
			"ink": Color("#1E2E3A"),
			"gold": Color("#D49E52"),
		},
	}


## 第參章：《鏡花水月》—— 單枚花影石＋鏡阻墨柱雙軸幻境
static func _build_ch3() -> Dictionary:
	return {
		"id": 3,
		"base_y": get_chapter_base_y(3),
		"mode": "mirror_moon",
		"chapter_zh": "第參章",
		"title": "鏡花水月",
		"quote": "如空中之音，相中之色，水中之月，鏡中之象。",
		"source": "嚴羽《滄浪詩話》",
		"seal_char": "鏡",
		"par_actions": 9,
		"compendium_note": "鏡中花影非盡為虛，然墨柱倒影亦隨鏡軸成障。唯獨一石孤渡，在橫豎雙鏡間避影築橋，方能凌波抵岸。",
		"rule_short": "單石與島皆映可踏影橋，墨柱亦映阻路幻柱；按 Q 切換橫豎鏡軸。",
		"hints": [
			"【方向微提示】全湖僅有一枚「花影石」，且墨柱倒影亦會封鎖走廊！東南角雖藏殘頁，但東北主島南緣墨柱在橫鏡下將徹底封死南北直渡，須走西南→西北→東北之大迴廊。",
			"【關鍵機制點撥】抵達西北孤島後，須避開墨柱倒影並將唯一花影石沿西北島東緣北側推入湖心，再按 Q 切為「豎銅鏡」令實體與倒影拼成 260 步雙石長橋貫通東西。",
			"【完整思路】1. 帶花影石西渡至西南庭並收回。2. 避開西南島北側墨柱，自西側藉花影石北渡至西北島並收回。3. 行至西北島東緣北側朝東放下花影石，按 Q 切豎銅鏡，踏雙石倒影橋東渡繞過墨柱抵東北月華碑。"
		],
		"bounds": Rect2(44, 34, 872, 492),
		"start_pos": Vector2(480, 474),
		"goal_pos": Vector2(780, 152),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(770, 424), "title": "參境《水心》", "line": "停在鏡海彼岸回望，原來虛實本為同源。"},
		"water_rect": Rect2(58, 46, 844, 468),
		"floors": [
			Rect2(400, 436, 160, 74),   # 南起點碼頭（承接第貳章雲橋）
			Rect2(124, 336, 196, 146),  # 西南實境庭園（距起點 80px）
			Rect2(124, 112, 258, 132),  # 西北凌波島（豎鏡下映往 578..836 銜接東北島！）
			Rect2(684, 92, 174, 168),   # 東北月華碑終點島（承接第肆章雲橋 x: 732..828）
			Rect2(728, 390, 84, 68),    # 東南殘頁孤嶼（須切豎鏡借西南庭倒影前往）
		],
		"pillars": [
			# 西南島東半北緣墨柱：橫鏡下映於西北島東半南緣，迫使自西側北渡！
			Rect2(198, 336, 122, 26),
			# 西北島東南角墨柱：豎鏡下映於東岸中段，迫使自北道東渡再折南繞行！
			Rect2(340, 176, 42, 68),
			# 東北島南緣墨柱：橫鏡下映於 304..328 徹底封死由東南殘頁島偷渡北上！
			Rect2(684, 232, 174, 24),
			# 東北島西北門柱：豎鏡下映於西北島北道中段，增加走位考驗！
			Rect2(684, 112, 34, 64),
		],
		"lanterns": [
			Vector2(416, 492), Vector2(544, 492),
			Vector2(146, 458), Vector2(146, 134),
			Vector2(746, 116), Vector2(838, 116),
		],
		"trees": [
			{"pos": Vector2(146, 404), "kind": "willow", "scale": 0.96},
			{"pos": Vector2(146, 186), "kind": "plum", "scale": 0.84},
			{"pos": Vector2(836, 198), "kind": "willow", "scale": 0.90},
		],
		"lotus_pads": [
			Vector2(364, 312), Vector2(412, 346), Vector2(560, 444),
			Vector2(602, 424), Vector2(520, 244), Vector2(420, 84),
			Vector2(616, 78), Vector2(612, 318),
		],
		"artifacts": [
			{
				"id": "flower_a",
				"label": "花影石",
				"shape": "block",
				"half_size": 66.0,
				"pos": Vector2(436, 474),
			},
		],
		"palette": {
			"sky_top": Color("#6E5E80"),
			"sky_mid": Color("#AE98B4"),
			"sky_bottom": Color("#F1E4EC"),
			"sun_tint": Color("#FFE0CC"),
			"water_top": Color("#8EAAB9"),
			"water_deep": Color("#5D7B91"),
			"floor_top": Color("#FAF5EF"),
			"floor_shade": Color("#EADFE2"),
			"floor_side": Color("#C2ABC1"),
			"floor_deep": Color("#7F6788"),
			"refl_fill": Color("#BBE0DC"),
			"refl_rim": Color("#468B87"),
			"block_top": Color("#F0D3B2"),
			"block_side": Color("#BC8E64"),
			"foliage_a": Color("#5E8680"),
			"foliage_b": Color("#E5A2AE"),
			"accent": Color("#C95843"),
			"ink": Color("#2A2033"),
			"gold": Color("#E0AB56"),
		},
	}


## 第肆章：《有無相生，難易相成》—— 強制鑿門取印＋回收築橋雙重逆轉
static func _build_ch4() -> Dictionary:
	return {
		"id": 4,
		"base_y": get_chapter_base_y(4),
		"mode": "yin_yang",
		"chapter_zh": "第肆章",
		"title": "有無相生，難易相成",
		"quote": "有無相生，難易相成，長短相形，高下相傾。",
		"source": "老子《道德經・第二章》",
		"seal_char": "道",
		"par_actions": 11,
		"compendium_note": "有以為利，無以為用。於無中落印則生有門以破封壁，於有中落印則生無橋以渡虛空；同一枚太極印石，先鑿門後築橋，方悟有無相生真諦。",
		"rule_short": "轉樞按 Q 翻轉虛實；無態落石成「有門」破壁，有態落石成「無橋」渡空。",
		"hints": [
			"【方向微提示】北殿相距 184 步，單枚印石絕不足以架橋！第二枚印石「陰」被完整玄青高牆封鎖在西北密室之內，無法隔牆取得。",
			"【關鍵機制點撥】想進入西北密室，須先在「無態」下站上西北密室的東側玄青牆脊，將「陽」印石朝北放下——無態所落之石將化為月白「有」門，硬生生在玄青牆上鑿出穿牆石洞！",
			"【完整思路】1. 持陽石上西南轉樞按 Q 切無態，行至西北東封牆脊朝北放石鑿出有門。2. 往東轉樞切回有態入中廳，穿鑿門取西北密室陰石並於中廳北側居中放下。3. 回中廳收回牆上陽石，補放於中廳南側與陰石接成雙石無橋，返轉樞切無態登北殿！"
		],
		"bounds": Rect2(64, 48, 832, 464),
		"start_pos": Vector2(480, 456),
		"goal_pos": Vector2(480, 94),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(836, 94), "title": "肆境《無隅》", "line": "以為是死牆的地方，翻轉之後竟是一方靜室。"},
		"wu_rects": [
			Rect2(64, 328, 832, 68),   # 南橫牆（y: 328..396）
			Rect2(276, 48, 44, 280),   # 西北密室東封牆（無缺口，強制在無態落「有」石鑿門！）
			Rect2(344, 48, 272, 96),   # 北方主殿（距南橫牆 184px，強制雙石接橋！）
			Rect2(778, 48, 118, 96),   # 東北殘頁密室（無態下須雙石搭橋前往）
		],
		"thresholds": [
			Rect2(138, 370, 94, 58),   # 西南轉樞（連通南廳與南橫牆）
			Rect2(674, 298, 94, 58),   # 東中轉樞（連通南橫牆與中廳，東側留足空間搭東北殘頁橋！）
		],
		"pillars": [],
		"lanterns": [
			Vector2(102, 474), Vector2(858, 474),
			Vector2(374, 72), Vector2(586, 72),
			Vector2(348, 224), Vector2(680, 224),
		],
		"trees": [
			{"pos": Vector2(96, 422), "kind": "pine", "scale": 0.94},
			{"pos": Vector2(864, 422), "kind": "pine", "scale": 0.94},
			{"pos": Vector2(734, 114), "kind": "plum", "scale": 0.86},
		],
		"artifacts": [
			{
				"id": "yy_a",
				"label": "相生印塊・陽",
				"shape": "stamp_block",
				"half_size": 54.0,
				"stamp": "wu",
				"pos": Vector2(642, 452),
			},
			{
				"id": "yy_b",
				"label": "相生印塊・陰",
				"shape": "stamp_block",
				"half_size": 54.0,
				"stamp": "wu",
				"pos": Vector2(118, 170),
			},
		],
		"palette": {
			"sky_top": Color("#3C4D63"),
			"sky_mid": Color("#7F95AA"),
			"sky_bottom": Color("#E2E7EC"),
			"sun_tint": Color("#FFE4B8"),
			"you_top": Color("#F5F2EA"),
			"you_shade": Color("#E5E1D6"),
			"you_front": Color("#B6C2CD"),
			"wu_top": Color("#86AFC2"),
			"wu_front": Color("#46697F"),
			"thresh_top": Color("#EED7A6"),
			"thresh_rim": Color("#B4803C"),
			"foliage_a": Color("#4C7476"),
			"foliage_b": Color("#DC9488"),
			"accent": Color("#C24A36"),
			"ink": Color("#192531"),
			"gold": Color("#E2AE58"),
		},
	}
