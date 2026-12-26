class_name CourtyardLevelsAct2
extends RefCounted
## 第二幕主線十境（第拾壹境至第貳拾境）：十道進階空間法則與複合庭院，無縫銜接第拾境與雲頂藏經閣

const ACT2_META: Dictionary = {
	11: {
		"zh": "第拾壹境", "seal": "矩", "title": "重矩連環",
		"quote": "斜矩承風，雙器折渡，方圓自成階。",
		"source": "《文境續篇・方圓》", "par": 12,
		"rule_short": "立於實石收器；以圓規與 45° 斜矩折線接力渡過雙重霧壑。",
		"hints": [
			"【方向微提示】南庭與北壇間相隔兩道霧壑，先以圓規與曲尺接力登上西側中繼石台。",
			"【關鍵機制點撥】登上西側中繼台後收回雙器，按 Q 旋轉曲尺調整跨距方向，再斜渡東北進入北壇。",
			"【完整思路】1. 於南庭西緣放圓規、踏上放曲尺登西石台並收回雙器。2. 於西石台東北緣放圓規與曲尺登北壇。3. 將雙器並置北壇並轉 45° 合璧開橋。"
		],
		"stele": {"pos": Vector2(742, 310), "title": "續境《折矩》", "line": "直線最短，卻未必能越過人生的深壑。"},
	},
	12: {
		"zh": "第拾貳境", "seal": "井", "title": "雙井迷廊",
		"quote": "窄井見門，闊井破壁，收放之間見真章。",
		"source": "《文境續篇・觀天》", "par": 6,
		"rule_short": "井口內融陶壁、井口外融青壁；善用 Q 鍵縮放井圈穿越雙重牆。",
		"hints": [
			"【方向微提示】先於南庭拾起玉樞，觀察中庭兩道不同顏色的石壁。",
			"【關鍵機制點撥】陶土牆須被井圈籠罩才會消融，青釉牆須留在井圈之外才會開啟。",
			"【完整思路】1. 保持窄井將玉樞置於南側陶壁旁，穿過陶壁。2. 按 Q 展闊或移動玉樞避開北側青壁，即可直入北壇。"
		],
		"stele": {"pos": Vector2(180, 118), "title": "續境《井瀾》", "line": "眼界收放自如，高牆便只是畫中線條。"},
	},
	13: {
		"zh": "第拾參境", "seal": "鏡", "title": "十字水鏡",
		"quote": "橫鏡映南北，縱鏡映東西，虛實一念轉。",
		"source": "《文境續篇・鏡月》", "par": 8,
		"rule_short": "按 Q 切換水平／垂直鏡軸，將單枚月石投映成踏水之橋。",
		"hints": [
			"【方向微提示】中庭鏡湖寬闊，先以水平鏡軸把月石倒映到湖心。",
			"【關鍵機制點撥】站上實石或湖岸後，按 Q 切換鏡軸即可在另一個方位生成新的倒影石台。",
			"【完整思路】1. 執月石置於南岸適當位置，借水平倒影渡至中繼石。2. 調整月石或切換鏡軸，直抵北岸祭壇。"
		],
		"stele": {"pos": Vector2(708, 276), "title": "續境《雙影》", "line": "水面從不說謊，它只忠實映出你站的位置。"},
	},
	14: {
		"zh": "第拾肆境", "seal": "轉", "title": "陰陽鑿門",
		"quote": "借無鑿有，借有開無，虛實相倚而行。",
		"source": "《文境續篇・有無》", "par": 8,
		"rule_short": "踏於陰陽轉樞按 Q 翻轉虛實；攜陰陽石於無域鑿出通道。",
		"hints": [
			"【方向微提示】中庭的「無域」於有相時為高牆，踏上轉樞按 Q 即可化為可通行之路。",
			"【關鍵機制點撥】陰陽石落於無域邊緣可固定一處通口，讓你在翻轉後仍能安全立足。",
			"【完整思路】1. 執陰陽石置於中庭樞紐旁。2. 踏轉樞按 Q 切換有無相，沿無域橋道北行至北壇。"
		],
		"stele": {"pos": Vector2(188, 344), "title": "續境《鑿空》", "line": "器物之所以有用，正在於其中空無一物。"},
	},
	15: {
		"zh": "第拾伍境", "seal": "陽", "title": "雙陽連峰",
		"quote": "日照成橋，葉影隱峰，明暗雙刃共濟。",
		"source": "《文境續篇・障目》", "par": 6,
		"rule_short": "陽光顯化金陽橋，葉影消隱泰山岩；按 Q 轉日位、以青葉控影。",
		"hints": [
			"【方向微提示】南側為需陽光照射才會浮現的金陽橋，北側為需葉影遮蔽才會隱去的山岩。",
			"【關鍵機制點撥】切勿讓青葉同時擋住金陽橋，先借陽光渡橋，再移葉或轉日消去北側山壁。",
			"【完整思路】1. 讓陽光直射南金陽橋渡至中台。2. 將青葉置於中台並按 Q 調整日位，使葉影覆蓋北山岩即可通關。"
		],
		"stele": {"pos": Vector2(772, 280), "title": "續境《晴嵐》", "line": "同一片葉子，既能遮山，也能斷橋。"},
	},
	16: {
		"zh": "第拾陸境", "seal": "幽", "title": "雙岩曲廊",
		"quote": "雙石當道，曲徑三折，反弧始見桃源。",
		"source": "《文境續篇・曲徑》", "par": 7,
		"rule_short": "放置轉樞生成彎弧曲徑；按 Q 反轉彎弧繞開太湖奇岩。",
		"hints": [
			"【方向微提示】中庭左右各矗立太湖奇岩，直線與單向弧線皆會受阻。",
			"【關鍵機制點撥】移動轉樞改變曲徑起迄，再按 Q 反轉曲率方向即可繞過奇岩。",
			"【完整思路】1. 執轉樞置於中庭石台，按 Q 切換弧向繞開南岩登上中台。2. 收回轉樞重放並反弧繞開北岩直抵北壇。"
		],
		"stele": {"pos": Vector2(180, 280), "title": "續境《迴廊》", "line": "遇到擋路之石，彎個身便走出新風景。"},
	},
	17: {
		"zh": "第拾柒境", "seal": "潮", "title": "三渡潮汐",
		"quote": "漲乘浮筏，落踏礁石，三渡終見彼岸。",
		"source": "《文境續篇・水落》", "par": 8,
		"rule_short": "按 Q 切換漲潮（浮筏可行）與退潮（礁石顯露），攜石墩接力渡水。",
		"hints": [
			"【方向微提示】水面交替分布漲潮浮筏與退潮暗礁，單靠固定設施尚缺一截跨距。",
			"【關鍵機制點撥】隨身攜帶潮汐石墩，在浮筏與暗礁交界處落墩作中繼，再按 Q 切換潮汐。",
			"【完整思路】1. 退潮踏南礁並於中界落潮墩。2. 漲潮登浮筏北行，收回潮墩接力渡上北岸。"
		],
		"stele": {"pos": Vector2(684, 276), "title": "續境《潮信》", "line": "潮水有期，懂得等待與借勢的人最先靠岸。"},
	},
	18: {
		"zh": "第拾捌境", "seal": "影", "title": "雙影連閘",
		"quote": "一身分兩翼，雙閘互為匙，合鳴開天門。",
		"source": "《文境續篇・分合》", "par": 9,
		"rule_short": "按 Q 分身與合一；分身與本體分壓雙機括，協力開啟內閘與北門。",
		"hints": [
			"【方向微提示】左右各有機括石盤，單身無法同時踩踏兩側。",
			"【關鍵機制點撥】利用中牆隔開本體與鏡像分身，讓雙方分別定位於左右機括，觸發內閘與北門。",
			"【完整思路】1. 靠南側按 Q 分身並同步移向雙機括。2. 雙盤亮起開啟北門後，沿開門通道直上北壇。"
		],
		"stele": {"pos": Vector2(196, 98), "title": "續境《同心》", "line": "真正的自己與鏡中倒影，步調一致方能破門。"},
	},
	19: {
		"zh": "第拾玖境", "seal": "星", "title": "星海連躍",
		"quote": "星障橫空，定陽投月，連環折躍破天涯。",
		"source": "《文境續篇・咫尺》", "par": 6,
		"rule_short": "按 Space 定陽環、按 Q 投月環並折躍；繞過星障觸發星樞開北門。",
		"hints": [
			"【方向微提示】星障阻擋月環直線投射，先從側翼角度將月環投上中繼星島。",
			"【關鍵機制點撥】登上中繼星島後觸發星樞解開星閘，再面向北壇按 Q 單步重投月環折躍登頂。",
			"【完整思路】1. 於南島定陽環，面向無遮擋方向投月環至中島並折躍。2. 觸發中島星樞解除星障後，朝北壇重投月環折躍通關。"
		],
		"stele": {"pos": Vector2(776, 280), "title": "續境《星津》", "line": "再遙遠的星海，只要找對角度便是一步之遙。"},
	},
	20: {
		"zh": "第貳拾境", "seal": "極", "title": "萬象歸一・極境",
		"quote": "規矩定乾坤，天鏡映萬象，至此登雲頂。",
		"source": "《文境終篇・歸一》", "par": 10,
		"rule_short": "圓規、曲尺與天鏡並用；以鏡像映出對岸通道並雙器合璧登臨雲頂。",
		"hints": [
			"【方向微提示】最終境融合規矩與天鏡，先借天鏡石倒影渡過中央深壑。",
			"【關鍵機制點撥】將圓規與曲尺陸續帶往北壇，切記按 Q 轉 45° 斜菱方能讓雙器與終極印槽合璧。",
			"【完整思路】1. 以月石倒影與圓規接力登上中庭與北壇。2. 將圓規與曲尺同置北壇中央並轉 45°，開啟通往雲頂藏經閣的最終雲橋。"
		],
		"stele": {"pos": Vector2(196, 118), "title": "終境《歸一》", "line": "二十境山河走盡，方知萬法原本同源。"},
	},
}


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		11: return {"sky_top": Color("#5D7D8C"), "sky_mid": Color("#9FBCC2"), "sky_bottom": Color("#EAE6DA"), "sun_tint": Color("#FFE0AD")}
		12: return {"sky_top": Color("#4C647A"), "sky_mid": Color("#8FA8B8"), "sky_bottom": Color("#E4E2D8"), "sun_tint": Color("#FFD6A5")}
		13: return {"sky_top": Color("#5B4C70"), "sky_mid": Color("#9A85A8"), "sky_bottom": Color("#ECE0EA"), "sun_tint": Color("#FFDAC4")}
		14: return {"sky_top": Color("#2E3E54"), "sky_mid": Color("#6B8298"), "sky_bottom": Color("#DCE2E8"), "sun_tint": Color("#FFE0AE")}
		15: return {"sky_top": Color("#8A6852"), "sky_mid": Color("#C9A587"), "sky_bottom": Color("#F4E7D4"), "sun_tint": Color("#FFE6B0")}
		16: return {"sky_top": Color("#3D645E"), "sky_mid": Color("#7EA59C"), "sky_bottom": Color("#E4ECE6"), "sun_tint": Color("#FFE4BD")}
		17: return {"sky_top": Color("#3B6074"), "sky_mid": Color("#7CA6B5"), "sky_bottom": Color("#E2EEF0"), "sun_tint": Color("#FFE8C8")}
		18: return {"sky_top": Color("#645674"), "sky_mid": Color("#A396B2"), "sky_bottom": Color("#EAE6EE"), "sun_tint": Color("#FFE0C4")}
		19: return {"sky_top": Color("#1D2640"), "sky_mid": Color("#3F4E73"), "sky_bottom": Color("#909CB8"), "sun_tint": Color("#FFE8B8")}
		_:  return {"sky_top": Color("#4A5D7A"), "sky_mid": Color("#9BB0C8"), "sky_bottom": Color("#F5EFE2"), "sun_tint": Color("#FFF0C8")}


static var _level_cache: Dictionary = {}


static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 11, 20)
	if _level_cache.has(cid):
		return (_level_cache[cid] as Dictionary).duplicate(true)
	var bp := _build_blueprint(cid)
	var lv := ForgeSchema.compile_to_level(bp)
	var meta: Dictionary = ACT2_META[cid]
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
	if cid in [11, 13, 16]:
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
	elif cid == 15:
		lv["dual_law"] = "mirror_leaf"
	_level_cache[cid] = lv.duplicate(true)
	return lv


static func _build_blueprint(cid: int) -> Dictionary:
	match cid:
		11: # 重矩連環（雙法耦合：方圓 × 坐井陶壁）
			return {
				"v": 1, "mode": "fang_yuan", "title": "重矩連環", "quote": "", "author": "Official",
				"theme_cid": 1, "start": [480, 464], "goal": [480, 96], "secret": [742, 310],
				"floors": [[320, 424, 320, 84], [190, 250, 148, 86], [352, 48, 256, 102], [696, 268, 92, 84]],
				"walls": [[352, 134, 256, 18, "t"]], "pillars": [[336, 478, 22, 22], [602, 478, 22, 22]],
				"lanterns": [[344, 434], [616, 434], [380, 134], [580, 134]],
				"trees": [[144, 456, "pine"], [806, 456, "plum"]],
				"artifacts": [["gui", 408, 460], ["ju", 552, 460], ["well", 480, 438]],
				"extra": {},
			}
		12: # 雙井迷廊 (well_sky)
			return {
				"v": 1, "mode": "well_sky", "title": "雙井迷廊", "quote": "", "author": "Official",
				"theme_cid": 2, "start": [480, 468], "goal": [480, 96], "secret": [180, 118],
				"floors": [[128, 48, 704, 460]],
				"walls": [
					[128, 300, 704, 20, "t"],
					[128, 176, 704, 20, "i"],
				],
				"pillars": [[260, 444, 22, 22], [678, 444, 22, 22]],
				"lanterns": [[380, 448], [580, 448], [380, 128], [580, 128]],
				"trees": [[94, 460, "willow"], [860, 110, "pine"]],
				"artifacts": [["well_orb", 480, 486]],
				"extra": {},
			}
		13: # 十字水鏡（雙法耦合：鏡月 × 坐井陶壁）
			return {
				"v": 1, "mode": "mirror_moon", "title": "十字水鏡", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 466], "goal": [480, 96], "secret": [708, 276],
				"floors": [[300, 412, 360, 96], [360, 236, 240, 84], [320, 48, 320, 102], [650, 236, 108, 84]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[318, 476, 22, 22], [620, 476, 22, 22]],
				"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [["flower", 424, 434]],
				"extra": {},
			}
		14: # 陰陽鑿門 (yin_yang)
			return {
				"v": 1, "mode": "yin_yang", "title": "陰陽鑿門", "quote": "", "author": "Official",
				"theme_cid": 4, "start": [480, 466], "goal": [480, 96], "secret": [188, 344],
				"floors": [[260, 414, 440, 94], [260, 48, 440, 102]],
				"walls": [], "pillars": [[278, 476, 22, 22], [660, 476, 22, 22]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[128, 456, "pine"], [824, 118, "pine"]],
				"artifacts": [["taiji", 392, 456]],
				"extra": {
					"wu_rects": [[40, 294, 880, 104], [40, 180, 880, 76]],
					"thresholds": [[432, 384, 96, 62], [432, 250, 96, 50]],
				},
			}
		15: # 雙陽連峰（雙法耦合：一葉障目 × 鏡影遮山）
			return {
				"v": 1, "mode": "leaf_blind", "title": "雙陽連峰", "quote": "", "author": "Official",
				"theme_cid": 5, "start": [480, 468], "goal": [480, 96], "secret": [772, 280],
				"floors": [[280, 422, 400, 86], [280, 48, 400, 282], [676, 244, 144, 86]],
				"walls": [], "pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
				"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
				"trees": [[122, 444, "plum"], [834, 444, "pine"]],
				"artifacts": [["leaf", 420, 452]],
				"extra": {
					"sun_bridges": [[416, 322, 128, 108]],
					"mountain_walls": [[280, 178, 400, 26], [692, 242, 24, 90]],
				},
			}
		16: # 雙岩曲廊（雙法耦合：曲徑 × 坐井陶壁）
			return {
				"v": 1, "mode": "winding_path", "title": "雙岩曲廊", "quote": "", "author": "Official",
				"theme_cid": 6, "start": [480, 466], "goal": [480, 96], "secret": [180, 280],
				"floors": [[320, 420, 320, 88], [360, 246, 240, 76], [320, 48, 320, 102], [156, 246, 92, 76]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
				"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
				"trees": [[124, 454, "willow"], [828, 118, "plum"]],
				"artifacts": [["pylon", 436, 440], ["well", 524, 440]],
				"extra": {
					"fixed_pylons": [[480, 284], [480, 120], [204, 284]],
					"zen_rocks": [[536, 362, 34], [424, 198, 34]],
				},
			}
		17: # 三渡潮汐 (tide_stones)
			return {
				"v": 1, "mode": "tide_stones", "title": "三渡潮汐", "quote": "", "author": "Official",
				"theme_cid": 7, "start": [480, 468], "goal": [480, 96], "secret": [684, 276],
				"floors": [[300, 424, 360, 84], [300, 48, 360, 102], [630, 236, 108, 82]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
				"trees": [[122, 448, "willow"], [830, 448, "willow"]],
				"artifacts": [["pier", 424, 456]],
				"extra": {
					"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 52], [520, 250, 118, 56]],
					"high_tide_rafts": [[412, 214, 136, 130]],
				},
			}
		18: # 雙影連閘 (split_unite)
			return {
				"v": 1, "mode": "split_unite", "title": "雙影連閘", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [320, 466], "goal": [480, 96], "secret": [196, 98],
				"floors": [[144, 48, 672, 460]],
				"walls": [], "pillars": [[162, 476, 22, 22], [776, 476, 22, 22]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [["censer", 240, 420], ["censer", 648, 420]],
				"extra": {
					"divider_walls": [[471, 152, 18, 322], [471, 456, 345, 18]],
					"gate_rect": [144, 152, 672, 20],
					"plates": [[312, 296], [648, 296]],
				},
			}
		19: # 星海連躍 (wormhole_fold)
			return {
				"v": 1, "mode": "wormhole_fold", "title": "星海連躍", "quote": "", "author": "Official",
				"theme_cid": 9, "start": [480, 466], "goal": [480, 96], "secret": [776, 280],
				"floors": [[300, 418, 360, 90], [320, 232, 320, 92], [320, 48, 320, 102], [728, 240, 96, 82]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
				"trees": [[124, 456, "pine"], [830, 112, "pine"]],
				"artifacts": [],
				"extra": {
					"portal_blockers": [[312, 360, 120, 18]],
					"star_switch": [376, 278],
					"star_gate_blocker": [360, 180, 240, 18],
				},
			}
		_: # 20: 萬象歸一・極境（三合天鏡 × 陶青雙壁）
			return {
				"v": 1, "mode": "grand_synthesis", "title": "萬象歸一・極境", "quote": "", "author": "Official",
				"theme_cid": 10, "start": [480, 466], "goal": [480, 96], "secret": [196, 118],
				"floors": [[280, 416, 400, 92], [340, 238, 280, 82], [320, 48, 320, 102], [152, 82, 92, 72]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[298, 476, 22, 22], [640, 476, 22, 22]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[122, 454, "plum"], [832, 454, "pine"]],
				"artifacts": [["gui", 374, 454], ["ju", 586, 454]],
				"extra": {},
			}
