class_name CourtyardLevelsAct4
extends RefCounted
## 第四幕主線十境（第參拾壹境至第肆拾境・太虛十境）：十道高階雙法耦合與終極空間試煉，無縫銜接第參拾境與雲頂藏經閣

const ACT4_META: Dictionary = {
	31: {
		"zh": "第參拾壹境", "seal": "矩", "title": "雙壁方圓",
		"quote": "西階折渡，玉樞融垣，方圓歸一境。",
		"source": "《文境太虛・方圓》", "par": 12,
		"rule_short": "雙法耦合：以圓規、曲尺經西階接力渡壑，並攜井心玉樞消融北壇陶壁。",
		"hints": [
			"【方向微提示】先以圓規與曲尺接力登上西階，切記攜帶玉樞北上。",
			"【關鍵機制點撥】北壇前橫亙陶土壁，須帶玉樞入北使井圈覆蓋方能通過。",
			"【完整思路】1. 由南庭西緣放圓規、曲尺登西階並收回。2. 攜玉樞融解北壇陶壁，雙器合璧並轉 45° 開橋。"
		],
		"stele": {"pos": Vector2(742, 310), "title": "太虛《折壁》", "line": "方圓不拘常形，牆壁亦隨心界消長。"},
	},
	32: {
		"zh": "第參拾貳境", "seal": "瀾", "title": "四境觀瀾",
		"quote": "西啟窄井越雙壁，闊視一開破重關。",
		"source": "《文境太虛・觀天》", "par": 6,
		"rule_short": "三重陶青石壁交錯：先窄井定錨同時開南陶與中青，再按 Q 展闊消融北陶壁。",
		"hints": [
			"【方向微提示】由西側起點拾起玉樞，帶過南陶壁後再於中庭精準定錨。",
			"【關鍵機制點撥】窄井能令中青壁留在井外而開啟，過中青壁後再按 Q 展闊破北陶壁。",
			"【完整思路】1. 持玉樞越過南陶壁並於 y≈310 放下。2. 穿越中青壁後按 Q 展闊融北陶壁直入北壇。"
		],
		"stele": {"pos": Vector2(184, 112), "title": "太虛《四瀾》", "line": "觀瀾者先收其目，而後放諸四海。"},
	},
	33: {
		"zh": "第參拾參境", "seal": "鏡", "title": "東嶼水鏡",
		"quote": "東嶼映月成雙橋，玉樞過湖融北垣。",
		"source": "《文境太虛・鏡月》", "par": 9,
		"rule_short": "雙法雙極壁：先置鏡月花架橋，攜井心玉樞登東嶼融中垣並卸於島北，空手過北岸青壁。",
		"hints": [
			"【方向微提示】中繼東嶼北緣有陶土壁，須先於南岸落花架橋再攜玉樞登島。",
			"【關鍵機制點撥】北岸為青壁（井外方開）！將玉樞放於東嶼北緣即可同時開中陶與北青。",
			"【完整思路】1. 南岸偏東落鏡月花架雙橋。2. 攜玉樞登東嶼並放於北緣，空手北渡穿青壁入壇。"
		],
		"stele": {"pos": Vector2(250, 278), "title": "太虛《東映》", "line": "東嶼一花，轉為豎鏡便可遙渡西津。"},
	},
	34: {
		"zh": "第參拾肆境", "seal": "樞", "title": "反樞鑿空",
		"quote": "東樞入無，西樞歸有，一石鑿通兩界。",
		"source": "《文境太虛・有無》", "par": 8,
		"rule_short": "反向錯位雙轉樞：執太極石於無域鑿出通路，配合 Q 翻轉有無相北上。",
		"hints": [
			"【方向微提示】南轉樞在東、中轉樞在西，須攜太極石一併入無域鑿門。",
			"【關鍵機制點撥】於無域東側落太極石印出有相通道，再踏西側中轉樞翻回有相。",
			"【完整思路】1. 拾太極石踏東側南轉樞按 Q 入無相。2. 於中域偏東落石鑿門，踏西側中轉樞按 Q 歸有相入北壇。"
		],
		"stele": {"pos": Vector2(188, 344), "title": "太虛《反樞》", "line": "正反皆是通道，端看落石之處。"},
	},
	35: {
		"zh": "第參拾伍境", "seal": "嵐", "title": "雙影晴峰",
		"quote": "晴橋承日，葉影隱峰，鏡影亦能遮山。",
		"source": "《文境太虛・障目》", "par": 6,
		"rule_short": "雙法耦合：青葉同時投射真影與鏡影；善用陽光顯金橋、葉影消山岩。",
		"hints": [
			"【方向微提示】先別讓青葉遮住南側金陽橋，攜葉步入中庭。",
			"【關鍵機制點撥】於中庭擺放青葉覆蓋北山岩；若取東殘頁則按 Q 轉西斜日消東岩。",
			"【完整思路】1. 保持日照渡過南金陽橋。2. 於中庭落葉遮蔽北岩直入北壇。"
		],
		"stele": {"pos": Vector2(772, 280), "title": "太虛《晴影》", "line": "心若明鏡，一葉即可化去雙峰。"},
	},
	36: {
		"zh": "第參拾陸境", "seal": "迴", "title": "曲瀾破垣",
		"quote": "雙岩曲折，抱井同行，反弧終抵天門。",
		"source": "《文境太虛・曲徑》", "par": 8,
		"rule_short": "雙法雙極壁：攜井心玉樞破中庭陶壁，於中台卸下玉樞反弧北渡方能穿過北壇青壁。",
		"hints": [
			"【方向微提示】先拾起井心玉樞再踏上南側曲徑，否則無法穿過中庭陶土壁。",
			"【關鍵機制點撥】北壇為青壁（井外方開）！登上中台後須先放下玉樞，再按 Q 反弧北渡。",
			"【完整思路】1. 拾玉樞沿左彎登中台融南陶壁。2. 於中台放下玉樞，按 Q 切右彎繞北岩直穿青壁入壇。"
		],
		"stele": {"pos": Vector2(180, 280), "title": "太虛《曲瀾》", "line": "曲折非繞遠，而是順應山石之勢。"},
	},
	37: {
		"zh": "第參拾柒境", "seal": "汐", "title": "潮起雙垣",
		"quote": "潮落東礁，潮漲御井，雙渡終開北門。",
		"source": "《文境太虛・水落》", "par": 10,
		"rule_short": "雙法雙極壁：先攜井心玉樞定錨浮筏融中陶壁，再返岸取石墩架北隙，退潮穿北岸青壁。",
		"hints": [
			"【方向微提示】浮筏北半橫亙陶壁，須先運玉樞至浮筏中段放下融壁。",
			"【關鍵機制點撥】北岸為青壁（井外方開），玉樞留於浮筏恰可開中陶且不閉北青。",
			"【完整思路】1. 先攜玉樞上浮筏放下融陶壁。2. 返南取潮墩跨筏架北隙，退潮穿北青壁入壇。"
		],
		"stele": {"pos": Vector2(684, 276), "title": "太虛《東潮》", "line": "潮起潮落各有其時，雙器遞接自成坦途。"},
	},
	38: {
		"zh": "第參拾捌境", "seal": "玄", "title": "西啟玄閘",
		"quote": "西庭分影越琉璃，雙鼎同鳴北關開。",
		"source": "《文境太虛・分合》", "par": 9,
		"rule_short": "西側啟步，按 Q 分身令鏡影越牆鎮守東樞，雙樞齊壓即開北門。",
		"hints": [
			"【方向微提示】東庭南側被琉璃隔屏封鎖，須先鎮西樞再藉分身合一越牆入東。",
			"【關鍵機制點撥】空手對齊西庭南側後連按兩次 Q（分身再合一）即可換身至東庭。",
			"【完整思路】1. 西鼎置西樞，空手 Q 分身再 Q 合一入東庭。2. 東鼎置東樞開北門直登北壇。"
		],
		"stele": {"pos": Vector2(196, 98), "title": "太虛《西閘》", "line": "一分為二以越界，合二為一以破門。"},
	},
	39: {
		"zh": "第參拾玖境", "seal": "曜", "title": "雙屏星海",
		"quote": "東渡避屏，西樞啟關，星環三躍見雲頂。",
		"source": "《文境太虛・咫尺》", "par": 6,
		"rule_short": "定陽投月避開西側星障，觸發中島西星樞解除北星閘，折躍北壇。",
		"hints": [
			"【方向微提示】西側星障擋道，改由南島東側定陽環並向北投月環登中島。",
			"【關鍵機制點撥】觸發中島西星樞消散北星閘後，再面北投環直躍北壇。",
			"【完整思路】1. 於南島東側定陽投月登中島。2. 觸發西星樞解星閘，重投月環折躍北壇。"
		],
		"stele": {"pos": Vector2(184, 248), "title": "太虛《雙屏》", "line": "星屏雖高，唯繞行者見其外之星河。"},
	},
	40: {
		"zh": "第肆拾境", "seal": "道", "title": "大道太虛・大圓滿",
		"quote": "四十境俱通，太虛生萬象，雲頂自長明。",
		"source": "《文境圓滿・大道》", "par": 10,
		"rule_short": "大圓滿終境：融合圓規、曲尺與天鏡雙軸，破除北垣並雙器合璧登臨雲頂。",
		"hints": [
			"【方向微提示】先置圓規於南庭鏡軸對應位並按 Q 切橫天鏡，融北垣並開圓印。",
			"【關鍵機制點撥】再以曲尺步步架橋登中台與北壇，雙器合璧 45° 即開雲頂長橋。",
			"【完整思路】1. 置圓規切橫鏡，借曲尺連渡中台與北壇。2. 雙器於北壇合璧開啟雲頂藏經閣。"
		],
		"stele": {"pos": Vector2(196, 118), "title": "圓滿《大道》", "line": "四十境山河歷盡，方知方圓即本心。"},
	},
}


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		31: return {"sky_top": Color("#385F70"), "sky_mid": Color("#7AA2AE"), "sky_bottom": Color("#E2E0D6"), "sun_tint": Color("#FFE0AA")}
		32: return {"sky_top": Color("#2E4862"), "sky_mid": Color("#6E8EA6"), "sky_bottom": Color("#D8DCD6"), "sun_tint": Color("#FFD6A4")}
		33: return {"sky_top": Color("#433560"), "sky_mid": Color("#806D9A"), "sky_bottom": Color("#E6DCEB"), "sun_tint": Color("#FFDBC4")}
		34: return {"sky_top": Color("#1C2C44"), "sky_mid": Color("#4F6882"), "sky_bottom": Color("#D0DAE6"), "sun_tint": Color("#FFE0AE")}
		35: return {"sky_top": Color("#6D4E3D"), "sky_mid": Color("#B28C70"), "sky_bottom": Color("#EFE0CC"), "sun_tint": Color("#FFE6B2")}
		36: return {"sky_top": Color("#284E49"), "sky_mid": Color("#628E85"), "sky_bottom": Color("#D9E7E0"), "sun_tint": Color("#FFE4BE")}
		37: return {"sky_top": Color("#254A60"), "sky_mid": Color("#608EA4"), "sky_bottom": Color("#D6E8EC"), "sun_tint": Color("#FFEAC8")}
		38: return {"sky_top": Color("#483B5C"), "sky_mid": Color("#86789A"), "sky_bottom": Color("#E2DFEA"), "sun_tint": Color("#FFE0C4")}
		39: return {"sky_top": Color("#121930"), "sky_mid": Color("#2B3B60"), "sky_bottom": Color("#7A8AAE"), "sun_tint": Color("#FFECB8")}
		_:  return {"sky_top": Color("#34476B"), "sky_mid": Color("#84A0C0"), "sky_bottom": Color("#F9F3E6"), "sun_tint": Color("#FFF6D2")}


static var _level_cache: Dictionary = {}


static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 31, 40)
	if _level_cache.has(cid):
		return (_level_cache[cid] as Dictionary).duplicate(true)
	var bp := _build_blueprint(cid)
	var lv := ForgeSchema.compile_to_level(bp)
	var meta: Dictionary = ACT4_META[cid]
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
	if cid in [31, 33, 36, 37]:
		lv["dual_law"] = "well_walls"
	elif cid == 35:
		lv["dual_law"] = "mirror_leaf"
	_level_cache[cid] = lv.duplicate(true)
	return lv


static func _build_blueprint(cid: int) -> Dictionary:
	match cid:
		31: # 雙壁方圓（方圓 × 坐井陶壁，西階折渡）
			return {
				"v": 1, "mode": "fang_yuan", "title": "雙壁方圓", "quote": "", "author": "Official",
				"theme_cid": 1, "start": [480, 464], "goal": [480, 96], "secret": [742, 310],
				"floors": [[320, 424, 320, 84], [190, 250, 148, 86], [352, 48, 256, 102], [696, 268, 92, 84]],
				"walls": [[190, 290, 148, 18, "t"], [352, 134, 256, 18, "t"]], "pillars": [[336, 478, 22, 22], [602, 478, 22, 22]],
				"lanterns": [[344, 434], [616, 434], [380, 134], [580, 134]],
				"trees": [[144, 456, "pine"], [806, 456, "plum"]],
				"artifacts": [["gui", 408, 460], ["ju", 552, 460], ["well_orb", 480, 438]],
				"extra": {"dual_law": "well_walls"},
			}
		32: # 四境觀瀾（well_sky：南陶＋中青＋北陶三重氣閘＋西北秘室縱向青壁反轉謎題）
			return {
				"v": 1, "mode": "well_sky", "title": "四境觀瀾", "quote": "", "author": "Official",
				"theme_cid": 2, "start": [360, 468], "goal": [480, 96], "secret": [184, 112],
				"floors": [[128, 48, 704, 460]],
				"walls": [
					[128, 340, 704, 18, "t"],
					[128, 204, 704, 18, "i"],
					[128, 158, 704, 18, "t"],
					[260, 48, 18, 110, "i"],
				],
				"pillars": [[260, 444, 22, 22], [678, 444, 22, 22]],
				"lanterns": [[380, 448], [580, 448], [380, 118], [580, 118]],
				"trees": [[94, 460, "willow"], [860, 110, "pine"]],
				"artifacts": [["well_orb", 480, 486]],
				"extra": {},
			}
		33: # 東嶼水鏡（鏡月 × 坐井陶壁，東嶼中繼＋西孤嶼殘頁）
			return {
				"v": 1, "mode": "mirror_moon", "title": "東嶼水鏡", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 466], "goal": [480, 96], "secret": [250, 278],
				"floors": [[300, 412, 360, 96], [540, 236, 200, 84], [320, 48, 320, 102], [200, 236, 102, 84]],
				"walls": [[540, 236, 200, 18, "t"], [320, 132, 320, 18, "i"]], "pillars": [[318, 476, 22, 22], [620, 476, 22, 22]],
				"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [["flower", 424, 434], ["well_orb", 528, 438]],
				"extra": {"dual_law": "well_walls"},
			}
		34: # 反樞鑿空（yin_yang：東樞入無、西樞歸有＋太極鑿門）
			return {
				"v": 1, "mode": "yin_yang", "title": "反樞鑿空", "quote": "", "author": "Official",
				"theme_cid": 4, "start": [480, 466], "goal": [480, 96], "secret": [188, 344],
				"floors": [[260, 414, 440, 94], [260, 48, 440, 102]],
				"walls": [], "pillars": [[278, 476, 22, 22], [660, 476, 22, 22], [458, 196, 44, 44], [300, 326, 44, 44]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[128, 456, "pine"], [824, 118, "pine"]],
				"artifacts": [["taiji", 392, 456]],
				"extra": {
					"wu_rects": [[40, 294, 880, 104], [40, 180, 880, 76]],
					"thresholds": [[528, 384, 96, 62], [336, 250, 96, 50]],
				},
			}
		35: # 雙影晴峰（一葉障目 × 鏡影遮山：錯位南北雙金陽橋＋中岩雙重遮障）
			return {
				"v": 1, "mode": "leaf_blind", "title": "雙影晴峰", "quote": "", "author": "Official",
				"theme_cid": 5, "start": [480, 468], "goal": [480, 96], "secret": [772, 280],
				"floors": [[280, 422, 400, 86], [280, 224, 400, 106], [280, 48, 400, 100], [676, 244, 144, 86]],
				"walls": [], "pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
				"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
				"trees": [[122, 444, "plum"], [834, 444, "pine"]],
				"artifacts": [["leaf", 420, 452]],
				"extra": {
					"dual_law": "mirror_leaf",
					"sun_bridges": [[356, 322, 128, 108], [476, 140, 128, 92]],
					"mountain_walls": [[280, 246, 400, 24], [692, 242, 24, 90]],
				},
			}
		36: # 曲瀾破垣（曲徑 × 坐井雙極壁：攜玉樞破中庭陶壁、於中台卸玉樞方過北壇青壁＋三奇岩）
			return {
				"v": 1, "mode": "winding_path", "title": "曲瀾破垣", "quote": "", "author": "Official",
				"theme_cid": 6, "start": [480, 466], "goal": [480, 96], "secret": [180, 280],
				"floors": [[320, 420, 320, 88], [360, 246, 240, 76], [320, 48, 320, 102], [156, 246, 92, 76]],
				"walls": [[360, 304, 240, 18, "t"], [320, 132, 320, 18, "i"]], "pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
				"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
				"trees": [[124, 454, "willow"], [828, 118, "plum"]],
				"artifacts": [["pylon", 436, 440], ["well_orb", 480, 438]],
				"extra": {
					"dual_law": "well_walls",
					"fixed_pylons": [[480, 284], [480, 120], [204, 284]],
					"zen_rocks": [[536, 362, 34], [424, 198, 34], [336, 284, 28]],
				},
			}
		37: # 潮起雙垣（水落石出 × 坐井陶壁，東暗礁殘頁）
			return {
				"v": 1, "mode": "tide_stones", "title": "潮起雙垣", "quote": "", "author": "Official",
				"theme_cid": 7, "start": [480, 468], "goal": [480, 96], "secret": [684, 276],
				"floors": [[300, 424, 360, 84], [300, 48, 360, 102], [630, 236, 108, 82]],
				"walls": [[412, 240, 136, 18, "t"], [300, 132, 360, 18, "i"]], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
				"trees": [[122, 448, "willow"], [830, 448, "willow"]],
				"artifacts": [["pier", 424, 456], ["well_orb", 536, 456]],
				"extra": {
					"dual_law": "well_walls",
					"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 52], [520, 250, 118, 56]],
					"high_tide_rafts": [[412, 214, 136, 130]],
				},
			}
		38: # 西啟玄閘（split_unite：西啟步＋東封屏＋非對稱內障折屏迷陣）
			return {
				"v": 1, "mode": "split_unite", "title": "西啟玄閘", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [320, 474], "goal": [480, 96], "secret": [196, 98],
				"floors": [[144, 48, 672, 460]],
				"walls": [], "pillars": [[162, 476, 22, 22], [776, 476, 22, 22]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [["censer", 224, 404], ["censer", 736, 404]],
				"extra": {
					"divider_walls": [[471, 152, 18, 304], [471, 438, 345, 18], [144, 336, 148, 18], [668, 224, 148, 18]],
					"gate_rect": [144, 152, 672, 20],
					"plates": [[224, 240], [736, 286]],
				},
			}
		39: # 雙屏星海（wormhole_fold：東西雙孤島 Z 字三段折躍＋東島星樞解北閘）
			return {
				"v": 1, "mode": "wormhole_fold", "title": "雙屏星海", "quote": "", "author": "Official",
				"theme_cid": 9, "start": [480, 466], "goal": [480, 96], "secret": [184, 248],
				"floors": [[300, 418, 360, 90], [160, 232, 230, 92], [570, 232, 230, 92], [320, 48, 320, 102]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
				"trees": [[124, 456, "pine"], [830, 112, "pine"]],
				"artifacts": [],
				"extra": {
					"portal_blockers": [[528, 360, 160, 18]],
					"star_switch": [706, 278],
					"star_gate_blocker": [240, 176, 480, 18],
				},
			}
		_: # 40: 大道太虛・大圓滿（grand_synthesis）
			return {
				"v": 1, "mode": "grand_synthesis", "title": "大道太虛・大圓滿", "quote": "", "author": "Official",
				"theme_cid": 10, "start": [480, 466], "goal": [480, 96], "secret": [196, 118],
				"floors": [[280, 416, 400, 92], [280, 238, 260, 82], [320, 48, 320, 102], [152, 82, 92, 72]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[298, 476, 22, 22], [640, 476, 22, 22], [336, 266, 26, 26]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[122, 454, "plum"], [832, 454, "pine"]],
				"artifacts": [["gui", 374, 454], ["ju", 586, 454]],
				"extra": {},
			}
