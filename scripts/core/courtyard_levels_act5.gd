class_name CourtyardLevelsAct5
extends RefCounted
## 第五幕主線十境（第肆拾壹境至第伍拾境・乾坤十境）：五十境終極雙法耦合與大圓滿試煉，無縫直登雲頂藏經閣

const ACT5_META: Dictionary = {
	41: {
		"zh": "第肆拾壹境", "seal": "乾", "title": "乾坤折矩",
		"quote": "東階疊矩，井破北關，乾坤由此始。",
		"source": "《文境乾坤・方圓》", "par": 12,
		"rule_short": "雙法耦合：以圓規、曲尺經東階接力渡壑，並攜井心玉樞消融北壇陶壁。",
		"hints": [
			"【方向微提示】東階為唯一中繼點，北壇前陶壁須靠隨身玉樞消融。",
			"【關鍵機制點撥】先以圓規、曲尺接力登東階，再運玉樞上北壇融壁並雙器合璧。",
			"【完整思路】1. 雙器經東階登北並收回。2. 攜玉樞融北陶壁，圓規與 45° 曲尺於北壇合璧。"
		],
		"stele": {"pos": Vector2(216, 308), "title": "乾坤《折矩》", "line": "規矩既立，乾坤便於方寸間展開。"},
	},
	42: {
		"zh": "第肆拾貳境", "seal": "坤", "title": "乾坤三壁",
		"quote": "東啟窄井過雙壁，一念闊天破北牆。",
		"source": "《文境乾坤・觀天》", "par": 6,
		"rule_short": "三重陶青石壁交錯：先窄井定錨同時開南陶與中青，再按 Q 展闊消融北陶壁。",
		"hints": [
			"【方向微提示】由東側起點拾起玉樞，帶過南陶壁後於中庭定錨。",
			"【關鍵機制點撥】窄井開中青壁，步入北廊後按 Q 展闊即可融北陶壁。",
			"【完整思路】1. 持玉樞越過南陶壁於 y≈310 放下。2. 穿中青壁後按 Q 展闊直登北壇。"
		],
		"stele": {"pos": Vector2(776, 112), "title": "乾坤《三壁》", "line": "收放有度，三重高牆亦難阻道心。"},
	},
	43: {
		"zh": "第肆拾參境", "seal": "澄", "title": "乾坤水鏡",
		"quote": "西島映月成雙渡，玉樞破垣見晴空。",
		"source": "《文境乾坤・鏡月》", "par": 9,
		"rule_short": "雙法雙極壁：先置鏡月花架橋，攜井心玉樞登西島融中垣並卸於島北，空手過北岸青壁。",
		"hints": [
			"【方向微提示】中繼西島北緣有陶土壁，須先於南岸落花架橋再攜玉樞登島。",
			"【關鍵機制點撥】北岸為青壁（井外方開）！將玉樞放於西島北緣即可同時開中陶與北青。",
			"【完整思路】1. 南岸偏西落鏡月花架雙橋。2. 攜玉樞登西島並放於北緣，空手北渡穿青壁入壇。"
		],
		"stele": {"pos": Vector2(710, 278), "title": "乾坤《水鏡》", "line": "鏡心澄明，東西南北皆可成橋。"},
	},
	44: {
		"zh": "第肆拾肆境", "seal": "衡", "title": "乾坤雙樞",
		"quote": "西樞入無，東樞歸有，太極一石定乾坤。",
		"source": "《文境乾坤・有無》", "par": 8,
		"rule_short": "東西錯位雙轉樞：執太極石於無域鑿出通路，配合 Q 翻轉有無相北上。",
		"hints": [
			"【方向微提示】南樞在西、中樞在東，須攜太極石入無域鑿出有相通道。",
			"【關鍵機制點撥】於無域西側落石印門，再赴東側中轉樞翻回有相。",
			"【完整思路】1. 拾太極石於西轉樞按 Q 入無相。2. 落石鑿門後至東轉樞按 Q 歸有相入北壇。"
		],
		"stele": {"pos": Vector2(772, 344), "title": "乾坤《雙樞》", "line": "有無相衡，落石處即是開天門。"},
	},
	45: {
		"zh": "第肆拾伍境", "seal": "明", "title": "乾坤鏡葉",
		"quote": "金橋迎日渡中庭，鏡葉雙影隱重巒。",
		"source": "《文境乾坤・障目》", "par": 6,
		"rule_short": "雙法耦合：青葉同時投射真影與鏡影；善用陽光顯金橋、葉影消山岩。",
		"hints": [
			"【方向微提示】先別讓青葉遮蔽南側金陽橋，攜葉步入中庭。",
			"【關鍵機制點撥】中庭擺放青葉覆蓋北岩；取西殘頁時將葉置西岩東側借東陽遮壁。",
			"【完整思路】1. 保持金陽橋受日照渡入中庭。2. 落葉遮蔽北山岩即可通關。"
		],
		"stele": {"pos": Vector2(188, 282), "title": "乾坤《鏡葉》", "line": "一葉知秋，雙影照見山外山。"},
	},
	46: {
		"zh": "第肆拾陸境", "seal": "轉", "title": "乾坤曲水",
		"quote": "反弧繞雙石，抱井越北關。",
		"source": "《文境乾坤・曲徑》", "par": 8,
		"rule_short": "雙法雙極壁：攜井心玉樞破中庭陶壁，於中台卸下玉樞反弧北渡方能穿過北壇青壁。",
		"hints": [
			"【方向微提示】先拾起井心玉樞並切右彎繞南岩，方能融解中庭陶壁登台。",
			"【關鍵機制點撥】北壇為青壁（井外方開）！登中台後須放下玉樞，再按 Q 切左彎北渡。",
			"【完整思路】1. 拾玉樞切右彎登中台融陶壁。2. 於中台放下玉樞，按 Q 切左彎繞北岩穿青壁入壇。"
		],
		"stele": {"pos": Vector2(758, 280), "title": "乾坤《曲水》", "line": "曲水迴轉不息，終歸北海雲天。"},
	},
	47: {
		"zh": "第肆拾柒境", "seal": "溟", "title": "乾坤潮壁",
		"quote": "潮落架石墩，潮漲運玉樞，雙法貫滄溟。",
		"source": "《文境乾坤・水落》", "par": 10,
		"rule_short": "雙法雙極壁：先攜井心玉樞定錨浮筏融中陶壁，再返岸取石墩架北隙，退潮穿北岸青壁。",
		"hints": [
			"【方向微提示】浮筏北半橫亙陶壁，須先運玉樞至浮筏中段放下融壁。",
			"【關鍵機制點撥】北岸為青壁（井外方開），玉樞留於浮筏恰可開中陶且不閉北青。",
			"【完整思路】1. 先攜玉樞上浮筏放下融陶壁。2. 返南取潮墩跨筏架北隙，退潮穿北青壁入壇。"
		],
		"stele": {"pos": Vector2(276, 276), "title": "乾坤《滄溟》", "line": "滄溟雖廣，潮信與玉樞足以渡之。"},
	},
	48: {
		"zh": "第肆拾捌境", "seal": "契", "title": "乾坤雙影",
		"quote": "東啟分影入西庭，雙鼎同契北門開。",
		"source": "《文境乾坤・分合》", "par": 9,
		"rule_short": "東側啟步，按 Q 分身令鏡影越牆鎮守西樞，雙樞齊壓即開北門。",
		"hints": [
			"【方向微提示】西庭南側被琉璃屏封閉，先鎮東樞再以分身合一入西庭。",
			"【關鍵機制點撥】空手對齊東庭南側連按兩次 Q 換身西庭，攜西鼎壓西樞即開門。",
			"【完整思路】1. 東鼎置東樞，空手 Q 分身再 Q 合一入西庭。2. 西鼎置西樞開門登北壇。"
		],
		"stele": {"pos": Vector2(764, 98), "title": "乾坤《雙契》", "line": "真影同契，無牆不可逾越。"},
	},
	49: {
		"zh": "第肆拾玖境", "seal": "穹", "title": "乾坤星海",
		"quote": "西躍避星屏，東樞啟天穹，三環直抵雲霄。",
		"source": "《文境乾坤・咫尺》", "par": 6,
		"rule_short": "定陽投月避開東側星障，觸發中島東星樞解除北星閘，折躍北壇。",
		"hints": [
			"【方向微提示】東側星障阻擋投環，改由南島西側定陽並向北投月登中島。",
			"【關鍵機制點撥】觸發東星樞解除北星閘後，面北投環直躍北壇。",
			"【完整思路】1. 於南島西側定陽投月登中島。2. 觸發東星樞解星閘，重投月環折躍北壇。"
		],
		"stele": {"pos": Vector2(768, 248), "title": "乾坤《星穹》", "line": "仰望星穹，萬里之遙不過一環之間。"},
	},
	50: {
		"zh": "第伍拾境", "seal": "極", "title": "文境乾坤・大宗師",
		"quote": "五十境山河俱盡，方圓乾坤歸雲頂。",
		"source": "《文境終卷・大宗師》", "par": 10,
		"rule_short": "五十境最終試煉：融合圓規、曲尺與天鏡雙軸，破除北垣並雙器合璧登臨雲頂。",
		"hints": [
			"【方向微提示】先置圓規於南庭鏡軸對應位並按 Q 切橫天鏡，融北垣並開圓印。",
			"【關鍵機制點撥】再以曲尺步步架橋登中台與北壇，雙器合璧 45° 即開雲頂最終長橋。",
			"【完整思路】1. 置圓規切橫鏡，借曲尺連渡中台與北壇。2. 雙器於北壇合璧開啟雲頂藏經閣。"
		],
		"stele": {"pos": Vector2(764, 118), "title": "終卷《大宗師》", "line": "五十境行盡，你已自成一座山河文境。"},
	},
}


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		41: return {"sky_top": Color("#2E5366"), "sky_mid": Color("#6B94A4"), "sky_bottom": Color("#DFDDD4"), "sun_tint": Color("#FFE0A8")}
		42: return {"sky_top": Color("#253D58"), "sky_mid": Color("#60829C"), "sky_bottom": Color("#D4D8D4"), "sun_tint": Color("#FFD6A0")}
		43: return {"sky_top": Color("#3A2B56"), "sky_mid": Color("#746090"), "sky_bottom": Color("#E2D8E8"), "sun_tint": Color("#FFD9C2")}
		44: return {"sky_top": Color("#16243B"), "sky_mid": Color("#445D78"), "sky_bottom": Color("#CAD5E2"), "sun_tint": Color("#FFE0AC")}
		45: return {"sky_top": Color("#614333"), "sky_mid": Color("#A68064"), "sky_bottom": Color("#ECDDC8"), "sun_tint": Color("#FFE6B0")}
		46: return {"sky_top": Color("#204440"), "sky_mid": Color("#56827A"), "sky_bottom": Color("#D4E3DC"), "sun_tint": Color("#FFE4BC")}
		47: return {"sky_top": Color("#1E4056"), "sky_mid": Color("#54829A"), "sky_bottom": Color("#D0E4E8"), "sun_tint": Color("#FFEAC6")}
		48: return {"sky_top": Color("#3E3152"), "sky_mid": Color("#7A6C90"), "sky_bottom": Color("#DEDBE8"), "sun_tint": Color("#FFE0C2")}
		49: return {"sky_top": Color("#0E1428"), "sky_mid": Color("#233256"), "sky_bottom": Color("#7080A6"), "sun_tint": Color("#FFECB8")}
		_:  return {"sky_top": Color("#2B3E64"), "sky_mid": Color("#7A98BC"), "sky_bottom": Color("#FBF5E8"), "sun_tint": Color("#FFF8D6")}


static var _level_cache: Dictionary = {}


static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 41, 50)
	if _level_cache.has(cid):
		return (_level_cache[cid] as Dictionary).duplicate(true)
	var bp := _build_blueprint(cid)
	var lv := ForgeSchema.compile_to_level(bp)
	var meta: Dictionary = ACT5_META[cid]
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
	if cid in [41, 43, 46, 47]:
		lv["dual_law"] = "well_walls"
	elif cid == 45:
		lv["dual_law"] = "mirror_leaf"
	_level_cache[cid] = lv.duplicate(true)
	return lv


static func _build_blueprint(cid: int) -> Dictionary:
	match cid:
		41: # 乾坤折矩（方圓 × 坐井陶壁，東階折渡）
			return {
				"v": 1, "mode": "fang_yuan", "title": "乾坤折矩", "quote": "", "author": "Official",
				"theme_cid": 1, "start": [480, 464], "goal": [480, 96], "secret": [216, 308],
				"floors": [[320, 424, 320, 84], [620, 248, 148, 86], [352, 48, 256, 102], [168, 266, 96, 84]],
				"walls": [[620, 290, 148, 18, "t"], [352, 134, 256, 18, "t"]], "pillars": [[336, 478, 22, 22], [602, 478, 22, 22]],
				"lanterns": [[344, 434], [616, 434], [380, 134], [580, 134]],
				"trees": [[144, 456, "pine"], [806, 456, "plum"]],
				"artifacts": [["gui", 552, 460], ["ju", 408, 460], ["well_orb", 480, 438]],
				"extra": {"dual_law": "well_walls"},
			}
		42: # 乾坤三壁（well_sky：東起點＋南陶中青北陶三重氣閘＋東北秘室縱向青壁反轉謎題）
			return {
				"v": 1, "mode": "well_sky", "title": "乾坤三壁", "quote": "", "author": "Official",
				"theme_cid": 2, "start": [600, 468], "goal": [480, 96], "secret": [776, 112],
				"floors": [[128, 48, 704, 460]],
				"walls": [
					[128, 340, 704, 18, "t"],
					[128, 204, 704, 18, "i"],
					[128, 158, 704, 18, "t"],
					[682, 48, 18, 110, "i"],
				],
				"pillars": [[260, 444, 22, 22], [678, 444, 22, 22]],
				"lanterns": [[380, 448], [580, 448], [380, 118], [580, 118]],
				"trees": [[94, 460, "willow"], [860, 110, "pine"]],
				"artifacts": [["well_orb", 480, 486]],
				"extra": {},
			}
		43: # 乾坤水鏡（鏡月 × 坐井陶壁，西島渡水）
			return {
				"v": 1, "mode": "mirror_moon", "title": "乾坤水鏡", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 466], "goal": [480, 96], "secret": [710, 278],
				"floors": [[300, 412, 360, 96], [220, 236, 200, 84], [320, 48, 320, 102], [658, 236, 102, 84]],
				"walls": [[220, 236, 200, 18, "t"], [320, 132, 320, 18, "i"]], "pillars": [[318, 476, 22, 22], [620, 476, 22, 22]],
				"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [["flower", 536, 434], ["well_orb", 432, 438]],
				"extra": {"dual_law": "well_walls"},
			}
		44: # 乾坤雙樞（yin_yang：西進東出錯樞＋太極鑿門）
			return {
				"v": 1, "mode": "yin_yang", "title": "乾坤雙樞", "quote": "", "author": "Official",
				"theme_cid": 4, "start": [480, 466], "goal": [480, 96], "secret": [772, 344],
				"floors": [[260, 414, 440, 94], [260, 48, 440, 102]],
				"walls": [], "pillars": [[278, 476, 22, 22], [660, 476, 22, 22], [458, 196, 44, 44], [616, 326, 44, 44]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[128, 456, "pine"], [824, 118, "pine"]],
				"artifacts": [["taiji", 568, 456]],
				"extra": {
					"wu_rects": [[40, 294, 880, 104], [40, 180, 880, 76]],
					"thresholds": [[336, 384, 96, 62], [528, 250, 96, 50]],
				},
			}
		45: # 乾坤鏡葉（一葉障目 × 鏡影遮山：東進西出反錯位雙金陽橋＋中岩雙重遮障）
			return {
				"v": 1, "mode": "leaf_blind", "title": "乾坤鏡葉", "quote": "", "author": "Official",
				"theme_cid": 5, "start": [480, 468], "goal": [480, 96], "secret": [188, 282],
				"floors": [[280, 422, 400, 86], [280, 224, 400, 106], [280, 48, 400, 100], [140, 244, 144, 86]],
				"walls": [], "pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
				"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
				"trees": [[122, 444, "plum"], [834, 444, "pine"]],
				"artifacts": [["leaf", 540, 452]],
				"extra": {
					"dual_law": "mirror_leaf",
					"sun_bridges": [[476, 322, 128, 108], [356, 140, 128, 92]],
					"mountain_walls": [[280, 246, 400, 24], [244, 242, 24, 90]],
				},
			}
		46: # 乾坤曲水（曲徑 × 坐井雙極壁：攜玉樞破中庭陶壁、於中台卸玉樞方過北壇青壁＋三奇岩）
			return {
				"v": 1, "mode": "winding_path", "title": "乾坤曲水", "quote": "", "author": "Official",
				"theme_cid": 6, "start": [480, 466], "goal": [480, 96], "secret": [758, 280],
				"floors": [[320, 420, 320, 88], [360, 246, 240, 76], [320, 48, 320, 102], [712, 246, 92, 76]],
				"walls": [[360, 304, 240, 18, "t"], [320, 132, 320, 18, "i"]], "pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
				"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
				"trees": [[124, 454, "willow"], [828, 118, "plum"]],
				"artifacts": [["pylon", 524, 440], ["well_orb", 436, 440]],
				"extra": {
					"dual_law": "well_walls",
					"fixed_pylons": [[480, 284], [480, 120], [758, 284]],
					"zen_rocks": [[424, 362, 34], [536, 198, 34], [624, 284, 28]],
				},
			}
		47: # 乾坤潮壁（水落石出 × 坐井陶壁）
			return {
				"v": 1, "mode": "tide_stones", "title": "乾坤潮壁", "quote": "", "author": "Official",
				"theme_cid": 7, "start": [480, 468], "goal": [480, 96], "secret": [276, 276],
				"floors": [[300, 424, 360, 84], [300, 48, 360, 102], [222, 236, 108, 82]],
				"walls": [[412, 240, 136, 18, "t"], [300, 132, 360, 18, "i"]], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
				"trees": [[122, 448, "willow"], [830, 448, "willow"]],
				"artifacts": [["pier", 536, 456], ["well_orb", 424, 456]],
				"extra": {
					"dual_law": "well_walls",
					"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 52], [322, 250, 118, 56]],
					"high_tide_rafts": [[412, 214, 136, 130]],
				},
			}
		48: # 乾坤雙影（split_unite：東啟步＋西封屏＋非對稱內障折屏迷陣）
			return {
				"v": 1, "mode": "split_unite", "title": "乾坤雙影", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [640, 474], "goal": [480, 96], "secret": [764, 98],
				"floors": [[144, 48, 672, 460]],
				"walls": [], "pillars": [[162, 476, 22, 22], [776, 476, 22, 22]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [["censer", 224, 404], ["censer", 736, 404]],
				"extra": {
					"divider_walls": [[471, 152, 18, 304], [144, 438, 345, 18], [668, 336, 148, 18], [144, 224, 148, 18]],
					"gate_rect": [144, 152, 672, 20],
					"plates": [[224, 286], [736, 240]],
				},
			}
		49: # 乾坤星海（wormhole_fold：東進西出反 Z 字雙星島三躍＋西島星樞解北閘）
			return {
				"v": 1, "mode": "wormhole_fold", "title": "乾坤星海", "quote": "", "author": "Official",
				"theme_cid": 9, "start": [480, 466], "goal": [480, 96], "secret": [768, 248],
				"floors": [[300, 418, 360, 90], [570, 232, 230, 92], [160, 232, 230, 92], [320, 48, 320, 102]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
				"trees": [[124, 456, "pine"], [830, 112, "pine"]],
				"artifacts": [],
				"extra": {
					"portal_blockers": [[272, 360, 160, 18]],
					"star_switch": [254, 278],
					"star_gate_blocker": [240, 176, 480, 18],
				},
			}
		_: # 50: 文境乾坤・大宗師（grand_synthesis）
			return {
				"v": 1, "mode": "grand_synthesis", "title": "文境乾坤・大宗師", "quote": "", "author": "Official",
				"theme_cid": 10, "start": [480, 466], "goal": [480, 96], "secret": [764, 118],
				"floors": [[280, 416, 400, 92], [420, 238, 260, 82], [320, 48, 320, 102], [716, 82, 92, 72]],
				"walls": [[320, 132, 320, 18, "t"], [716, 82, 18, 72, "t"]], "pillars": [[298, 476, 22, 22], [640, 476, 22, 22], [598, 266, 26, 26]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[122, 454, "plum"], [832, 454, "pine"]],
				"artifacts": [["gui", 374, 454], ["ju", 586, 454]],
				"extra": {},
			}
