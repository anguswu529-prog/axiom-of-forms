class_name CourtyardLevelsAct3
extends RefCounted
## 第三幕主線十境（第貳拾壹境至第參拾境）：十道雙法耦合與深層幾何終極試煉，無縫銜接第貳拾境與雲頂藏經閣

const ACT3_META: Dictionary = {
	21: {
		"zh": "第貳拾壹境", "seal": "疊", "title": "規矩疊翠",
		"quote": "東階斜渡，井破陶關，方圓自成天。",
		"source": "《文境天機・方圓》", "par": 12,
		"rule_short": "雙法耦合：以圓規、曲尺經東階接力渡壑，並攜井心玉樞消融北壇陶壁。",
		"hints": [
			"【方向微提示】東側中繼台為唯一落腳點，且北壇前橫亙陶土壁，須帶上玉樞同行。",
			"【關鍵機制點撥】先以圓規與曲尺接力登上東階並收回雙器，再將玉樞帶近北壇使井圈覆蓋陶壁。",
			"【完整思路】1. 由南庭東緣放圓規、曲尺登東階並收回。2. 攜玉樞近北壇融解陶壁，將圓規與曲尺並置北壇轉 45° 開橋。"
		],
		"stele": {"pos": Vector2(216, 308), "title": "天機《疊矩》", "line": "規矩層層相疊，方能在無路之處築出天階。"},
	},
	22: {
		"zh": "第貳拾貳境", "seal": "瀾", "title": "三壁觀瀾",
		"quote": "一窄破雙壁，一闊越重關，進退見乾坤。",
		"source": "《文境天機・觀天》", "par": 6,
		"rule_short": "三重陶青石壁交錯：先窄井定錨同時開南陶與中青，再按 Q 展闊消融北陶壁。",
		"hints": [
			"【方向微提示】中庭共有南陶、中青、北陶三道石壁；玉樞停在起點時井圈尚不足以融解南陶壁。",
			"【關鍵機制點撥】將玉樞往前移一小步並維持窄觀，可令南陶壁落入井內、中青壁留在井外而同時開啟。",
			"【完整思路】1. 保持窄井將玉樞安放於南庭北側（y≈396），連續穿越第一陶壁與第二青壁。2. 進入北廊後按 Q 展闊融解第三陶壁，直入北壇。"
		],
		"stele": {"pos": Vector2(776, 112), "title": "天機《三關》", "line": "收眼界能過近檻，放眼界能破遠牆。"},
	},
	23: {
		"zh": "第貳拾參境", "seal": "映", "title": "雙鏡映壁",
		"quote": "西島映月，玉樞破垣，水鏡雙法通幽。",
		"source": "《文境天機・鏡月》", "par": 9,
		"rule_short": "雙法耦合：以鏡月花投映渡西島，並攜井心玉樞消融北岸陶土壁。",
		"hints": [
			"【方向微提示】中繼台位於西側，先借水平鏡軸將鏡月花倒映成踏水之石。",
			"【關鍵機制點撥】北岸祭壇前設有陶土壁，須將玉樞帶至北側使井圈覆蓋方能入壇。",
			"【完整思路】1. 調整鏡月花與鏡軸渡至西側中繼台。2. 攜玉樞渡上北岸融解陶壁，即可步入北壇。"
		],
		"stele": {"pos": Vector2(710, 278), "title": "天機《重映》", "line": "鏡中影像看似虛幻，踏實之後便是通途。"},
	},
	24: {
		"zh": "第貳拾肆境", "seal": "樞", "title": "玄門雙樞",
		"quote": "錯樞立陰陽，一石鑿重門，虛實兩相通。",
		"source": "《文境天機・有無》", "par": 8,
		"rule_short": "東西錯位雙轉樞：執太極石於無域鑿出通路，配合 Q 翻轉有無相北上。",
		"hints": [
			"【方向微提示】南北兩座金檻轉樞呈東西錯位，單靠翻轉無法直接穿越高牆。",
			"【關鍵機制點撥】先攜太極石踏上西側南轉樞或於無域邊緣落石鑿洞，再開闢前往東側中轉樞之路。",
			"【完整思路】1. 執太極石置於南無域鑿口。2. 踏南轉樞按 Q 翻轉，循通道至中轉樞再次翻轉直入北壇。"
		],
		"stele": {"pos": Vector2(772, 344), "title": "天機《錯樞》", "line": "有無本無定界，一念翻轉便是豁然開朗。"},
	},
	25: {
		"zh": "第貳拾伍境", "seal": "嵐", "title": "鏡葉雙峰",
		"quote": "一葉生雙影，東西兩峰藏，日轉見天光。",
		"source": "《文境天機・障目》", "par": 6,
		"rule_short": "雙法耦合：青葉同時投射真影與鏡影；善用陽光顯金橋、葉影消山岩。",
		"hints": [
			"【方向微提示】南側為金陽橋，北側與西側殘頁台前皆有泰山岩壁。",
			"【關鍵機制點撥】先勿讓青葉遮住金陽橋，渡過中庭後再擺放青葉並按 Q 轉日，借真影與鏡影消融岩壁。",
			"【完整思路】1. 保持金陽橋受日照渡入中庭。2. 將青葉置於中庭合適方位並切日位，消融北岩即可登壇。"
		],
		"stele": {"pos": Vector2(188, 282), "title": "天機《雙影》", "line": "一葉之微，映於心鏡便足以覆蓋重巒。"},
	},
	26: {
		"zh": "第貳拾陸境", "seal": "迴", "title": "曲水連壁",
		"quote": "反弧繞奇石，玉樞融北垣，曲水終見門。",
		"source": "《文境天機・曲徑》", "par": 8,
		"rule_short": "雙法耦合：以曲徑柱反弧繞開雙奇岩，並攜井心玉樞消融北壇陶壁。",
		"hints": [
			"【方向微提示】南岩偏西、北岩偏東，須交替使用左右彎弧方可繞過。",
			"【關鍵機制點撥】抵達北壇前切記攜帶井心玉樞，否則北側陶土壁仍會阻擋入壇。",
			"【完整思路】1. 置曲徑柱並切弧向繞開南岩登中台。2. 攜玉樞與曲徑柱反弧繞開北岩，以井圈融解北陶壁入壇。"
		],
		"stele": {"pos": Vector2(758, 280), "title": "天機《曲水》", "line": "水逢石而轉，人遇礙而思變。"},
	},
	27: {
		"zh": "第貳拾柒境", "seal": "汐", "title": "潮壁雙渡",
		"quote": "潮落踏石墩，潮漲御玉樞，雙器共破關。",
		"source": "《文境天機・水落》", "par": 10,
		"rule_short": "雙法耦合：潮汐石墩接力渡水，並將井心玉樞攜至北岸融解陶土壁。",
		"hints": [
			"【方向微提示】潮汐水域須靠潮墩在浮筏與暗礁間中繼，同時北岸祭壇被陶土壁封鎖。",
			"【關鍵機制點撥】先以潮墩搭起中段過渡，再把井心玉樞也接力運至北岸融壁。",
			"【完整思路】1. 退潮踏南礁並於中界落潮墩。2. 漲潮渡浮筏並依序接力運送玉樞上北岸，融解陶壁即可通關。"
		],
		"stele": {"pos": Vector2(276, 276), "title": "天機《雙渡》", "line": "順潮者省力，逆潮者見心。"},
	},
	28: {
		"zh": "第貳拾捌境", "seal": "玄", "title": "雙影玄閘",
		"quote": "東啟玄門，鏡身入西，雙樞同鎮天關開。",
		"source": "《文境天機・分合》", "par": 9,
		"rule_short": "東側啟步，按 Q 分身令鏡影越牆鎮守西樞，雙樞齊壓即開北門。",
		"hints": [
			"【方向微提示】西庭被南牆封閉，本體無法直接步入西側，須由東側啟步並分身。",
			"【關鍵機制點撥】於東庭按 Q 分身，鏡像分身將落於西庭；引導雙方同時壓住左右兩座機括石盤。",
			"【完整思路】1. 於東側中庭按 Q 分身並調整步位令雙身同壓東西機括。2. 北門敞開後沿開門通道直上北壇。"
		],
		"stele": {"pos": Vector2(764, 98), "title": "天機《玄閘》", "line": "隔牆相望卻步調如一，便是破局之鑰。"},
	},
	29: {
		"zh": "第貳拾玖境", "seal": "曜", "title": "星海雙障",
		"quote": "西側避星障，東樞啟天關，三躍登雲霄。",
		"source": "《文境天機・咫尺》", "par": 6,
		"rule_short": "定陽投月避開東側星障，觸發中島東星樞解除北星閘，折躍北壇。",
		"hints": [
			"【方向微提示】東側橫亙星障阻擋月環投射，請改從西側開放角度向中島投環。",
			"【關鍵機制點撥】折躍至中島後先步向東側觸發星樞，待北岸星閘消散再朝北壇投環。",
			"【完整思路】1. 於南島西側定陽環，向中島投月環並折躍。2. 觸發東星樞解除星閘，面北重投月環折躍入壇。"
		],
		"stele": {"pos": Vector2(184, 280), "title": "天機《星曜》", "line": "星障只擋盲目直行之人，不擋懂得轉身之眼。"},
	},
	30: {
		"zh": "第參拾境", "seal": "虛", "title": "太虛方圓・終極",
		"quote": "三十境盡處，天鏡照太虛，方圓歸雲頂。",
		"source": "《文境大終・太虛》", "par": 10,
		"rule_short": "最終試煉：融合圓規、曲尺與天鏡雙軸，破除北垣並雙器合璧登臨雲頂。",
		"hints": [
			"【方向微提示】終極境集方圓與天鏡之大成，先借雙器與天鏡倒影步步登北。",
			"【關鍵機制點撥】登上北壇後，將圓規與曲尺同置北壇中央並按 Q 轉 45° 斜菱方能合璧。",
			"【完整思路】1. 借圓規、曲尺與天鏡倒影渡過中庭直抵北壇。2. 雙器於北壇合璧並轉 45° 開啟通往雲頂藏經閣的最終長橋。"
		],
		"stele": {"pos": Vector2(764, 118), "title": "大終《太虛》", "line": "三十境風雨走盡，雲頂書閣自此為你常明。"},
	},
}


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		21: return {"sky_top": Color("#466D7C"), "sky_mid": Color("#8BB0B8"), "sky_bottom": Color("#E6E4D8"), "sun_tint": Color("#FFE2B0")}
		22: return {"sky_top": Color("#3B556D"), "sky_mid": Color("#7D9BB0"), "sky_bottom": Color("#DFE0D8"), "sun_tint": Color("#FFD9A8")}
		23: return {"sky_top": Color("#4F3F68"), "sky_mid": Color("#8D78A2"), "sky_bottom": Color("#EAE0EC"), "sun_tint": Color("#FFDEC6")}
		24: return {"sky_top": Color("#24344B"), "sky_mid": Color("#5C748C"), "sky_bottom": Color("#D6DFE8"), "sun_tint": Color("#FFE0B0")}
		25: return {"sky_top": Color("#7B5A46"), "sky_mid": Color("#BE987A"), "sky_bottom": Color("#F2E4D0"), "sun_tint": Color("#FFE8B4")}
		26: return {"sky_top": Color("#325852"), "sky_mid": Color("#709A90"), "sky_bottom": Color("#DFEBE4"), "sun_tint": Color("#FFE6C0")}
		27: return {"sky_top": Color("#2F546A"), "sky_mid": Color("#6E9AAD"), "sky_bottom": Color("#DCEBEF"), "sun_tint": Color("#FFEACA")}
		28: return {"sky_top": Color("#554768"), "sky_mid": Color("#9486A6"), "sky_bottom": Color("#E6E2EC"), "sun_tint": Color("#FFE2C6")}
		29: return {"sky_top": Color("#161E36"), "sky_mid": Color("#344468"), "sky_bottom": Color("#8492B2"), "sun_tint": Color("#FFECB8")}
		_:  return {"sky_top": Color("#3E5172"), "sky_mid": Color("#8FA8C4"), "sky_bottom": Color("#F7F1E4"), "sun_tint": Color("#FFF4CE")}


static var _level_cache: Dictionary = {}


static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 21, 30)
	if _level_cache.has(cid):
		return (_level_cache[cid] as Dictionary).duplicate(true)
	var bp := _build_blueprint(cid)
	var lv := ForgeSchema.compile_to_level(bp)
	var meta: Dictionary = ACT3_META[cid]
	lv["id"] = cid
	lv["is_custom"] = false
	lv["base_y"] = CourtyardLevels.get_chapter_base_y(cid)
	lv["chapter_zh"] = str(meta["zh"])
	lv["title"] = str(meta["title"])
	lv["quote"] = str(meta["quote"])
	lv["source"] = str(meta["source"])
	lv["seal_char"] = str(meta["seal"])
	lv["par_actions"] = int(meta["par"])
	lv["compendium_note"] = str(meta["rule_short"])
	lv["rule_short"] = str(meta["rule_short"])
	lv["hints"] = (meta["hints"] as Array).duplicate(true)
	lv["secret_stele"] = (meta["stele"] as Dictionary).duplicate(true)
	if cid in [21, 23, 26, 27]:
		lv["dual_law"] = "well_walls"
		var w_list: Array = lv.get("walls", [])
		if w_list.is_empty():
			w_list.append({"rect": Rect2(320.0, 132.0, 320.0, 18.0), "wall_type": "terracotta"})
			lv["walls"] = w_list
		var arts_a: Array = lv.get("artifacts", [])
		var has_well := false
		for aa in arts_a:
			if str(aa.get("id", "")) == "well_orb":
				has_well = true
				break
		if not has_well:
			arts_a.append({"id": "well_orb", "label": "井心玉樞", "shape": "orb", "pos": Vector2(480.0, 438.0), "radius": 20.0})
			lv["artifacts"] = arts_a
	elif cid == 25:
		lv["dual_law"] = "mirror_leaf"
	_level_cache[cid] = lv.duplicate(true)
	return lv


static func _build_blueprint(cid: int) -> Dictionary:
	match cid:
		21: # 規矩疊翠（雙法耦合：方圓 × 坐井陶壁，東階折渡）
			return {
				"v": 1, "mode": "fang_yuan", "title": "規矩疊翠", "quote": "", "author": "Official",
				"theme_cid": 1, "start": [480, 464], "goal": [480, 96], "secret": [216, 308],
				"floors": [[320, 424, 320, 84], [620, 248, 148, 86], [352, 48, 256, 102], [168, 266, 96, 84]],
				"walls": [[352, 134, 256, 18, "t"]], "pillars": [[336, 478, 22, 22], [602, 478, 22, 22]],
				"lanterns": [[344, 434], [616, 434], [380, 134], [580, 134]],
				"trees": [[144, 456, "pine"], [806, 456, "plum"]],
				"artifacts": [["gui", 552, 460], ["ju", 408, 460], ["well_orb", 480, 438]],
				"extra": {},
			}
		22: # 三壁觀瀾（well_sky：南陶＋中青＋北陶三重窄闊悖論）
			return {
				"v": 1, "mode": "well_sky", "title": "三壁觀瀾", "quote": "", "author": "Official",
				"theme_cid": 2, "start": [480, 468], "goal": [480, 96], "secret": [776, 112],
				"floors": [[128, 48, 704, 460]],
				"walls": [
					[128, 340, 704, 18, "t"],
					[128, 204, 704, 18, "i"],
					[128, 158, 704, 18, "t"],
				],
				"pillars": [[260, 444, 22, 22], [678, 444, 22, 22]],
				"lanterns": [[380, 448], [580, 448], [380, 118], [580, 118]],
				"trees": [[94, 460, "willow"], [860, 110, "pine"]],
				"artifacts": [["well_orb", 480, 486]],
				"extra": {},
			}
		23: # 雙鏡映壁（雙法耦合：鏡月 × 坐井陶壁，西島渡水）
			return {
				"v": 1, "mode": "mirror_moon", "title": "雙鏡映壁", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 466], "goal": [480, 96], "secret": [710, 278],
				"floors": [[300, 412, 360, 96], [220, 236, 200, 84], [320, 48, 320, 102], [658, 236, 102, 84]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[318, 476, 22, 22], [620, 476, 22, 22]],
				"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [["flower", 536, 434], ["well_orb", 432, 438]],
				"extra": {},
			}
		24: # 玄門雙樞（yin_yang：東西錯位雙轉樞＋太極鑿門）
			return {
				"v": 1, "mode": "yin_yang", "title": "玄門雙樞", "quote": "", "author": "Official",
				"theme_cid": 4, "start": [480, 466], "goal": [480, 96], "secret": [772, 344],
				"floors": [[260, 414, 440, 94], [260, 48, 440, 102]],
				"walls": [], "pillars": [[278, 476, 22, 22], [660, 476, 22, 22]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[128, 456, "pine"], [824, 118, "pine"]],
				"artifacts": [["taiji", 568, 456]],
				"extra": {
					"wu_rects": [[40, 294, 880, 104], [40, 180, 880, 76]],
					"thresholds": [[336, 384, 96, 62], [528, 250, 96, 50]],
				},
			}
		25: # 鏡葉雙峰（雙法耦合：一葉障目 × 鏡影遮山，西殘頁）
			return {
				"v": 1, "mode": "leaf_blind", "title": "鏡葉雙峰", "quote": "", "author": "Official",
				"theme_cid": 5, "start": [480, 468], "goal": [480, 96], "secret": [188, 282],
				"floors": [[280, 422, 400, 86], [280, 48, 400, 282], [140, 244, 144, 86]],
				"walls": [], "pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
				"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
				"trees": [[122, 444, "plum"], [834, 444, "pine"]],
				"artifacts": [["leaf", 540, 452]],
				"extra": {
					"sun_bridges": [[416, 322, 128, 108]],
					"mountain_walls": [[280, 178, 400, 26], [244, 242, 24, 90]],
				},
			}
		26: # 曲水連壁（雙法耦合：曲徑 × 坐井陶壁，反向 S 雙岩）
			return {
				"v": 1, "mode": "winding_path", "title": "曲水連壁", "quote": "", "author": "Official",
				"theme_cid": 6, "start": [480, 466], "goal": [480, 96], "secret": [758, 280],
				"floors": [[320, 420, 320, 88], [360, 246, 240, 76], [320, 48, 320, 102], [712, 246, 92, 76]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
				"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
				"trees": [[124, 454, "willow"], [828, 118, "plum"]],
				"artifacts": [["pylon", 524, 440], ["well_orb", 436, 440]],
				"extra": {
					"fixed_pylons": [[480, 284], [480, 120], [758, 284]],
					"zen_rocks": [[424, 362, 34], [536, 198, 34]],
				},
			}
		27: # 潮壁雙渡（雙法耦合：水落石出 × 坐井陶壁）
			return {
				"v": 1, "mode": "tide_stones", "title": "潮壁雙渡", "quote": "", "author": "Official",
				"theme_cid": 7, "start": [480, 468], "goal": [480, 96], "secret": [276, 276],
				"floors": [[300, 424, 360, 84], [300, 48, 360, 102], [222, 236, 108, 82]],
				"walls": [[300, 132, 360, 18, "t"]], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
				"trees": [[122, 448, "willow"], [830, 448, "willow"]],
				"artifacts": [["pier", 536, 456], ["well_orb", 424, 456]],
				"extra": {
					"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 52], [322, 250, 118, 56]],
					"high_tide_rafts": [[412, 214, 136, 130]],
				},
			}
		28: # 雙影玄閘（split_unite：東啟步＋西封牆＋南玄關防卡橋口）
			return {
				"v": 1, "mode": "split_unite", "title": "雙影玄閘", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [640, 474], "goal": [480, 96], "secret": [764, 98],
				"floors": [[144, 48, 672, 460]],
				"walls": [], "pillars": [[162, 476, 22, 22], [776, 476, 22, 22]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [["censer", 312, 404], ["censer", 720, 404]],
				"extra": {
					"divider_walls": [[471, 152, 18, 304], [144, 438, 345, 18]],
					"gate_rect": [144, 152, 672, 20],
					"plates": [[312, 286], [648, 286]],
				},
			}
		29: # 星海雙障（wormhole_fold：東側星障＋東星樞＋西殘頁星島）
			return {
				"v": 1, "mode": "wormhole_fold", "title": "星海雙障", "quote": "", "author": "Official",
				"theme_cid": 9, "start": [480, 466], "goal": [480, 96], "secret": [184, 280],
				"floors": [[300, 418, 360, 90], [320, 232, 320, 92], [320, 48, 320, 102], [136, 240, 96, 82]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
				"trees": [[124, 456, "pine"], [830, 112, "pine"]],
				"artifacts": [],
				"extra": {
					"portal_blockers": [[528, 360, 120, 18]],
					"star_switch": [584, 278],
					"star_gate_blocker": [280, 180, 400, 18],
				},
			}
		_: # 30: 太虛方圓・終極（grand_synthesis：天鏡＋規矩＋北垣陶壁終極合璧）
			return {
				"v": 1, "mode": "grand_synthesis", "title": "太虛方圓・終極", "quote": "", "author": "Official",
				"theme_cid": 10, "start": [480, 466], "goal": [480, 96], "secret": [764, 118],
				"floors": [[280, 416, 400, 92], [340, 238, 280, 82], [320, 48, 320, 102], [716, 82, 92, 72]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[298, 476, 22, 22], [640, 476, 22, 22]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[122, 454, "plum"], [832, 454, "pine"]],
				"artifacts": [["gui", 374, 454], ["ju", 586, 454]],
				"extra": {},
			}
