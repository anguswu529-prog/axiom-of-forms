class_name CourtyardLevelsAct3
extends RefCounted
## 第三幕主線十境（第貳拾壹境至第參拾境・《天機十境》）：第二幕十大引擎化學反應之高階深挖與多段複合試煉，直通雲頂藏經閣

const ACT3_META: Dictionary = {
	21: {
		"zh": "第貳拾壹境", "seal": "曜", "title": "雙鏡破關",
		"quote": "東島藏陶垣，南井映重關，一樞隔岸破雙壁。",
		"source": "《天機十境・鏡井進階》", "par": 7,
		"rule_short": "高階鏡中井：南岸青壁封鎖玉樞去路；於南岸精準落玉樞，以水平鏡中井同時融北岸陶壁並由東嶼渡湖。",
		"hints": [
			"【方向微提示】玉樞受南岸青壁所困不可北攜，中繼石嶼改移至東側。",
			"【關鍵機制點撥】將玉樞置於南岸中底緣 (y≈504)，讓水平鏡中井遠距融開北岸陶土壁。",
			"【完整思路】1. 落玉樞於南底緣 (480, 504) 融北陶壁。2. 鏡月花置南岸偏東渡東嶼直入北壇。"
		],
		"stele": {"pos": Vector2(250, 278), "title": "天機《雙鏡》", "line": "東西易位，唯鏡中光界恆照對岸。"},
	},
	22: {
		"zh": "第貳拾貳境", "seal": "玄", "title": "玄牆迷廊",
		"quote": "左實右玄牆，交錯設重關，反影並行破迷津。",
		"source": "《天機十境・反極迷廊》", "par": 5,
		"rule_short": "高階反極分身：西廊有相、東廊無域且雙側交錯設障，分身並行繞柱同踏錯位機括開北門。",
		"hints": [
			"【方向微提示】東西雙廊皆設有交錯石柱，分身移動時須兼顧兩側動線。",
			"【關鍵機制點撥】於西廊按 Q 分身，讓無域鏡影與有相真身各自繞柱北上同踏雙機括。",
			"【完整思路】1. 西廊分身並繞過雙側石柱。2. 雙身齊踏左右機括鎖開北門，合一登壇。"
		],
		"stele": {"pos": Vector2(764, 98), "title": "天機《迷廊》", "line": "一心二用，方見虛實交錯之真途。"},
	},
	23: {
		"zh": "第貳拾參境", "seal": "錨", "title": "雙筏鎮潮",
		"quote": "一鼎鎮中筏，一墩補北隙，潮起潮落皆坦途。",
		"source": "《天機十境・雙器鎮潮》", "par": 10,
		"rule_short": "香鼎鎮筏 × 潮汐石墩：先以香鼎鎮住浮筏使其退潮不沉，再以潮汐石墩接通北段深水隙。",
		"hints": [
			"【方向微提示】本境北段暗礁與浮筏間有深水斷隙，光靠鎮住浮筏還不夠。",
			"【關鍵機制點撥】先攜香鼎於漲潮登浮筏放下鎮筏，再返南取潮汐石墩架通北隙！",
			"【完整思路】1. 退潮攜香鼎踏南礁、漲潮登筏落鼎。2. 返南取潮墩跨筏架北隙，退潮直登北壇。"
		],
		"stele": {"pos": Vector2(725, 278), "title": "天機《雙錨》", "line": "重鼎定筏、石墩補隙，雙器合而滄海平。"},
	},
	24: {
		"zh": "第貳拾肆境", "seal": "星", "title": "星陣曲橋",
		"quote": "三岩鎖星陣，抱井喚長弧，收放之間渡重島。",
		"source": "《天機十境・井繫三岩》", "par": 5,
		"rule_short": "高階井繫曲徑：三座奇岩交錯封鎖星陣；攜井心玉樞逐島喚醒轉樞柱，按 Q 同步切廣窄與反弧。",
		"hints": [
			"【方向微提示】南段右岩擋道須先按 Q 切右彎兼廣視，或依地形順勢喚醒南—中曲徑。",
			"【關鍵機制點撥】攜玉樞過南段登中島後再按 Q 切反弧，繞開北側奇岩直抵北壇。",
			"【完整思路】1. 拾玉樞按 Q 切右彎登中島。2. 再按 Q 切左彎繞北岩直登北壇。"
		],
		"stele": {"pos": Vector2(768, 284), "title": "天機《星陣》", "line": "星樁無橋，唯光所至處曲徑自成。"},
	},
	25: {
		"zh": "第貳拾伍境", "seal": "穹", "title": "暗穹雙橋",
		"quote": "東渡避星屏，月環燃暗橋，星光接力照北天。",
		"source": "《天機十境・穿陽進階》", "par": 5,
		"rule_short": "高階陽光穿星門：雙重星屏與幽暗天幕遮斷北路；由西翼向陽處定陽環，投月環入北冥點亮錯位金陽橋。",
		"hints": [
			"【方向微提示】東側星屏阻擋投環，須移至南庭西側向陽處定陽環。",
			"【關鍵機制點撥】投月環至中島使南日穿門點亮東北金陽橋，折躍後沿光橋北上。",
			"【完整思路】1. 南庭西側按 Space 定陽環，面北按 Q 投月環並折躍至中島。2. 步上被月環點亮之金陽橋登北壇。"
		],
		"stele": {"pos": Vector2(216, 278), "title": "天機《暗穹》", "line": "天幕雖厚，一環星門足引萬丈陽光。"},
	},
	26: {
		"zh": "第貳拾陸境", "seal": "峰", "title": "太極雙峰",
		"quote": "太極化南嶺，青葉隱北峰，一石一葉破重巒。",
		"source": "《天機十境・太極葉影》", "par": 7,
		"rule_short": "太極改山 × 一葉障目：本境橫亙南北雙山嶺，以太極石化南峰為橋、攜青葉借日影消北峰。",
		"hints": [
			"【方向微提示】中庭橫亙雙道山岩，須善用太極石與青葉雙器分工破關。",
			"【關鍵機制點撥】先以太極石落於南山岩化岩為路，再攜青葉北渡以日影遮蔽北山岩。",
			"【完整思路】1. 攜太極石過南金陽橋落於南岩開路。2. 返取青葉跨過太極橋，於北岩南側落葉遮山入壇。"
		],
		"stele": {"pos": Vector2(188, 280), "title": "天機《雙峰》", "line": "一印化實為虛，一葉以影消山。"},
	},
	27: {
		"zh": "第貳拾柒境", "seal": "宮", "title": "四向旋宮",
		"quote": "盤中藏石壁，三轉破迷宮，規矩隨盤渡天河。",
		"source": "《天機十境・旋壁迷宮》", "par": 10,
		"rule_short": "高階旋轉石盤：盤面內嵌隔牆隨盤同轉！須算準旋轉角度攜圓規、曲尺登盤繞壁並連通北壇。",
		"hints": [
			"【方向微提示】中央石盤初始連通南與東，且西緣設有隨盤旋轉的石壁。",
			"【關鍵機制點撥】攜雙器登盤中心按 Q 順轉三圈（270°）或逆勢對齊北口，避開旋壁直通北壇！",
			"【完整思路】1. 放圓規於轉盤中心，攜曲尺踏中心按 Q 連轉三下（270°）連通北壇。2. 運雙器登北壇 45° 合璧。"
		],
		"stele": {"pos": Vector2(196, 280), "title": "天機《旋宮》", "line": "牆隨盤轉，轉至三周方見天門洞開。"},
	},
	28: {
		"zh": "第貳拾捌境", "seal": "瀾", "title": "反汐迴廊",
		"quote": "三段反潮道，雙影兩度換，同心齊步入北關。",
		"source": "《天機十境・三段反汐》", "par": 6,
		"rule_short": "高階異步潮汐分身：三段交替之反相雙水道，分身後須於兩處交會區連續按 Space 換潮並同步踏壇。",
		"hints": [
			"【方向微提示】東西水道各有三段交錯潮汐，須在每個交會點準確換潮。",
			"【關鍵機制點撥】西岸按 Q 分身北上，於南交會點按 Space 換潮，至北交會點再按 Space 換潮登壇。",
			"【完整思路】1. 按 Q 分身北進至 y≈336 按 Space 換潮。2. 續北至 y≈248 再按 Space 換潮同踏雙壇開門。"
		],
		"stele": {"pos": Vector2(196, 98), "title": "天機《三瀾》", "line": "潮信三變，唯與鏡影同步者能涉深淵。"},
	},
	29: {
		"zh": "第貳拾玖境", "seal": "稜", "title": "雙碑折光",
		"quote": "雙柱鎖南庭，巧推雙稜碑，鏡影遙鎮兩天樞。",
		"source": "《天機十境・雙碑迷陣》", "par": 8,
		"rule_short": "高階推碑築陣：南岸雙墨柱封鎖直推路徑，須繞柱推動雙稜鏡石碑，令水中倒影齊壓北岸雙陣眼。",
		"hints": [
			"【方向微提示】左右雙墨柱擋住直推線，須先橫推避柱再縱推對齊鏡像陣眼。",
			"【關鍵機制點撥】兩座北岸陣眼分別位於 (384, 176) 與 (576, 176)，須將南碑推至水平鏡像位 (384, 384) 與 (576, 384)。",
			"【完整思路】1. 貼身按 Space 繞柱推動左右兩碑至 (384, 384) 與 (576, 384)。2. 北閘洞開後直登北壇。"
		],
		"stele": {"pos": Vector2(628, 96), "title": "天機《折光》", "line": "巧借水鏡折光，雙碑不動北岸而天門自啟。"},
	},
	30: {
		"zh": "第參拾境", "seal": "極", "title": "文境天機・大圓滿",
		"quote": "三十境俱通，旋盤合天鏡，萬象歸一登雲頂。",
		"source": "《文境終卷・大圓滿》", "par": 12,
		"rule_short": "三十境大圓滿終章：匯聚旋轉石盤、圓規曲尺與天鏡破壁；運雙器旋盤北上，於北壇合璧開啟雲頂藏經閣！",
		"hints": [
			"【方向微提示】中央石盤連通南與西，北壇前有陶土壁，東側終極殘頁秘室亦有陶壁守護。",
			"【關鍵機制點撥】將圓規與曲尺帶上石盤中心按 Q 順轉 90° 連通北壇；離盤按 Q 切 45° 橫天鏡融壁合璧。",
			"【完整思路】1. 放圓規於轉盤中心、攜曲尺踏中心按 Q 轉 90°。2. 運雙器上北壇，離盤按 Q 切 45° 合璧直登雲頂。"
		],
		"stele": {"pos": Vector2(756, 280), "title": "終卷《大圓滿》", "line": "三十境山河行盡，規矩、旋盤與天鏡皆歸本心。"},
	},
}


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		21: return {"sky_top": Color("#446C7E"), "sky_mid": Color("#86AEB8"), "sky_bottom": Color("#E6E4DC"), "sun_tint": Color("#FFE2AC")}
		22: return {"sky_top": Color("#3A526C"), "sky_mid": Color("#7996AC"), "sky_bottom": Color("#DCE0DA"), "sun_tint": Color("#FFD8A8")}
		23: return {"sky_top": Color("#32586E"), "sky_mid": Color("#709EB2"), "sky_bottom": Color("#DCEBED"), "sun_tint": Color("#FFEAC8")}
		24: return {"sky_top": Color("#325C56"), "sky_mid": Color("#709C92"), "sky_bottom": Color("#DEEBE4"), "sun_tint": Color("#FFE4BE")}
		25: return {"sky_top": Color("#182038"), "sky_mid": Color("#34466C"), "sky_bottom": Color("#8494B6"), "sun_tint": Color("#FFECB8")}
		26: return {"sky_top": Color("#785846"), "sky_mid": Color("#BC987C"), "sky_bottom": Color("#F2E4D0"), "sun_tint": Color("#FFE6B4")}
		27: return {"sky_top": Color("#506D7E"), "sky_mid": Color("#92B0BA"), "sky_bottom": Color("#E8E6DC"), "sun_tint": Color("#FFE2B0")}
		28: return {"sky_top": Color("#4E4266"), "sky_mid": Color("#8E80A4"), "sky_bottom": Color("#E6E2EE"), "sun_tint": Color("#FFE0C4")}
		29: return {"sky_top": Color("#4E3E68"), "sky_mid": Color("#8D7AA6"), "sky_bottom": Color("#E8DFEE"), "sun_tint": Color("#FFDDC8")}
		_:  return {"sky_top": Color("#3A4E72"), "sky_mid": Color("#8AA6C6"), "sky_bottom": Color("#F8F2E4"), "sun_tint": Color("#FFF5CE")}


static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 21, 30)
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
	_attach_reaction_data(cid, lv)
	return lv


static func _attach_reaction_data(cid: int, lv: Dictionary) -> void:
	match cid:
		21: # 雙鏡破關（東嶼版高階鏡中井）
			lv["reaction"] = "mirror_well"
			lv["dual_law"] = "mirror_well"
		22: # 玄牆迷廊（交錯石柱反極性分身）
			lv["reaction"] = "echo_yin_yang"
			lv["wu_rects"] = [Rect2(490, 176, 350, 240)]
			lv["thresholds"] = []
			lv["gate_rect"] = Rect2(120, 152, 720, 20)
			lv["plates"] = [Vector2(260, 240), Vector2(700, 240)]
		23: # 雙筏鎮潮（香鼎鎮中筏＋潮汐石墩補北隙）
			lv["reaction"] = "weighted_raft"
			lv["artifacts"] = [
				{"id": "censer_0", "kind": "censer", "label": "鎮潮香鼎", "shape": "square", "half_size": 24.0, "pos": Vector2(424, 456)},
				{"id": "pier_0", "label": "潮汐石墩", "shape": "square", "half_size": 46.0, "pos": Vector2(536, 456)},
			]
		24: # 星陣曲橋（三奇岩井繫曲徑）
			lv["reaction"] = "well_pylons"
		25: # 暗穹雙橋（西翼避屏陽光穿星門）
			lv["reaction"] = "sun_portal"
			lv["shaded_zone"] = Rect2(40, 40, 880, 320)
			lv["sun_portal_radius"] = 190.0
			lv["sun_bridges"] = [Rect2(480, 142, 128, 106)]
			lv["mountain_walls"] = []
		26: # 太極雙峰（太極石化南岩＋青葉消北岩）
			lv["reaction"] = "taiji_sun_invert"
			lv["artifacts"] = [
				{"id": "taiji_0", "label": "改日太極石", "shape": "square", "half_size": 52.0, "pos": Vector2(420, 456), "stamp": "wu"},
				{"id": "leaf_0", "label": "銀杏青葉", "shape": "circle", "radius": 28.0, "pos": Vector2(340, 456)},
			]
		27: # 四向旋宮（內嵌旋壁之中央旋轉石盤：初始連通南與東，須連轉 270° 連通北！）
			lv["reaction"] = "turntable"
			lv["turntable"] = {
				"center": Vector2(480, 280),
				"radius": 138.0,
				"switch_pos": Vector2(480, 280),
				"floors": [Rect2(-46, -46, 92, 182), Rect2(-46, -46, 182, 92)],
				"walls": [Rect2(-46, -46, 92, 14)],
			}
		28: # 反汐迴廊（三段交錯異步潮汐分身）
			lv["reaction"] = "echo_anti_tide"
			lv["low_tide_floors"] = [
				Rect2(240, 236, 140, 116),
				Rect2(580, 322, 140, 116),
				Rect2(580, 148, 140, 116),
			]
			lv["high_tide_rafts"] = [
				Rect2(240, 322, 140, 116),
				Rect2(240, 148, 140, 116),
				Rect2(580, 236, 140, 116),
			]
			lv["gate_rect"] = Rect2(144, 152, 672, 20)
			lv["plates"] = [Vector2(310, 200), Vector2(650, 200)]
		29: # 雙碑折光（雙墨柱阻隔之雙稜鏡推碑）
			lv["reaction"] = "push_monoliths"
			lv["push_step"] = 48.0
			lv["gate_rect"] = Rect2(40, 148, 880, 24)
			lv["plates"] = [Vector2(384, 176), Vector2(576, 176)]
			lv["plate_radius"] = 36.0
			lv["artifacts"] = [
				{"id": "mono_0", "label": "左稜鏡碑", "shape": "square", "half_size": 24.0, "pos": Vector2(336, 432), "pushable": true},
				{"id": "mono_1", "label": "右稜鏡碑", "shape": "square", "half_size": 24.0, "pos": Vector2(624, 432), "pushable": true},
			]
		30: # 文境天機・大圓滿（30 境大結局：旋轉石盤＋天鏡＋雙器合璧直通雲頂藏經閣）
			lv["turntable"] = {
				"center": Vector2(480, 280),
				"radius": 138.0,
				"switch_pos": Vector2(480, 280),
				"floors": [Rect2(-46, -46, 92, 182), Rect2(-136, -46, 182, 92)],
				"walls": [],
			}


static func _build_blueprint(cid: int) -> Dictionary:
	match cid:
		21: # 雙鏡破關
			return {
				"v": 1, "mode": "mirror_moon", "title": "雙鏡破關", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 466], "goal": [480, 96], "secret": [250, 278],
				"floors": [[260, 408, 440, 104], [600, 236, 140, 84], [300, 48, 360, 102], [200, 236, 102, 84]],
				"walls": [[260, 408, 440, 16, "i"], [300, 104, 360, 18, "t"]],
				"pillars": [[278, 476, 22, 22], [660, 476, 22, 22]],
				"lanterns": [[340, 428], [620, 428], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [["flower", 620, 456], ["well_orb", 340, 498]],
				"extra": {"dual_law": "well_walls"},
			}
		22: # 玄牆迷廊
			return {
				"v": 1, "mode": "split_unite", "title": "玄牆迷廊", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [300, 466], "goal": [480, 96], "secret": [764, 98],
				"floors": [[120, 48, 720, 460]],
				"walls": [], "pillars": [[260, 340, 36, 32], [664, 290, 36, 32], [350, 230, 32, 32]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [],
				"extra": {
					"divider_walls": [[471, 152, 18, 304]],
					"gate_rect": [120, 152, 720, 20],
					"plates": [[260, 240], [700, 240]],
				},
			}
		23: # 雙筏鎮潮
			return {
				"v": 1, "mode": "tide_stones", "title": "雙筏鎮潮", "quote": "", "author": "Official",
				"theme_cid": 7, "start": [480, 468], "goal": [480, 96], "secret": [725, 278],
				"floors": [[300, 424, 360, 84], [300, 48, 360, 102], [670, 240, 110, 76]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
				"trees": [[122, 448, "willow"], [830, 448, "willow"]],
				"artifacts": [],
				"extra": {
					"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 52], [540, 254, 138, 48]],
					"high_tide_rafts": [[412, 214, 136, 130]],
				},
			}
		24: # 星陣曲橋
			return {
				"v": 1, "mode": "winding_path", "title": "星陣曲橋", "quote": "", "author": "Official",
				"theme_cid": 6, "start": [480, 466], "goal": [480, 96], "secret": [768, 284],
				"floors": [[320, 420, 320, 88], [380, 246, 200, 76], [320, 48, 320, 102], [720, 246, 100, 76]],
				"walls": [], "pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
				"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
				"trees": [[124, 454, "willow"], [828, 118, "plum"]],
				"artifacts": [["well_orb", 540, 456]],
				"extra": {
					"dual_law": "well_walls",
					"fixed_pylons": [[480, 434], [480, 284], [480, 120], [768, 284]],
					"zen_rocks": [[424, 362, 34], [536, 198, 34], [644, 284, 26]],
				},
			}
		25: # 暗穹雙橋
			return {
				"v": 1, "mode": "wormhole_fold", "title": "暗穹雙橋", "quote": "", "author": "Official",
				"theme_cid": 9, "start": [480, 466], "goal": [480, 96], "secret": [216, 278],
				"floors": [[300, 418, 360, 90], [340, 238, 280, 82], [300, 48, 360, 102], [172, 238, 96, 82]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
				"trees": [[124, 456, "pine"], [830, 112, "pine"]],
				"artifacts": [],
				"extra": {
					"portal_blockers": [[500, 360, 180, 18], [240, 176, 480, 18]],
				},
			}
		26: # 太極雙峰
			return {
				"v": 1, "mode": "leaf_blind", "title": "太極雙峰", "quote": "", "author": "Official",
				"theme_cid": 5, "start": [480, 468], "goal": [480, 96], "secret": [188, 280],
				"floors": [[280, 422, 400, 86], [280, 200, 400, 140], [280, 48, 400, 100], [140, 244, 144, 86]],
				"walls": [], "pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
				"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
				"trees": [[122, 444, "plum"], [834, 444, "pine"]],
				"artifacts": [],
				"extra": {
					"sun_bridges": [[416, 334, 128, 96], [416, 140, 128, 68]],
					"mountain_walls": [[280, 288, 400, 24], [280, 224, 400, 24], [244, 242, 24, 90]],
				},
			}
		27: # 四向旋宮
			return {
				"v": 1, "mode": "fang_yuan", "title": "四向旋宮", "quote": "", "author": "Official",
				"theme_cid": 1, "start": [480, 464], "goal": [480, 96], "secret": [196, 280],
				"floors": [[340, 412, 280, 96], [340, 48, 280, 102], [140, 232, 200, 96]],
				"walls": [], "pillars": [[356, 476, 22, 22], [582, 476, 22, 22]],
				"lanterns": [[364, 424], [596, 424], [380, 134], [580, 134]],
				"trees": [[144, 456, "pine"], [806, 456, "plum"]],
				"artifacts": [["gui", 408, 456], ["ju", 552, 456]],
				"extra": {},
			}
		28: # 反汐迴廊
			return {
				"v": 1, "mode": "split_unite", "title": "反汐迴廊", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [310, 466], "goal": [480, 96], "secret": [196, 98],
				"floors": [[144, 424, 672, 84], [144, 48, 672, 102]],
				"walls": [], "pillars": [[162, 476, 22, 22], [776, 476, 22, 22]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [],
				"extra": {
					"divider_walls": [[471, 152, 18, 272]],
					"gate_rect": [144, 152, 672, 20],
					"plates": [[310, 200], [650, 200]],
				},
			}
		29: # 雙碑折光
			return {
				"v": 1, "mode": "mirror_moon", "title": "雙碑折光", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 476], "goal": [480, 96], "secret": [628, 96],
				"floors": [[260, 360, 440, 148], [432, 148, 96, 214], [300, 48, 360, 102]],
				"walls": [], "pillars": [[374, 404, 24, 24], [562, 404, 24, 24]],
				"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [],
				"extra": {},
			}
		_: # 30: 文境天機・大圓滿
			return {
				"v": 1, "mode": "grand_synthesis", "title": "文境天機・大圓滿", "quote": "", "author": "Official",
				"theme_cid": 10, "start": [480, 466], "goal": [480, 96], "secret": [756, 280],
				"floors": [[340, 412, 280, 96], [320, 48, 320, 102], [610, 232, 200, 96]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[356, 476, 22, 22], [582, 476, 22, 22]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[122, 454, "plum"], [832, 454, "pine"]],
				"artifacts": [["gui", 408, 454], ["ju", 552, 454]],
				"extra": {},
			}
