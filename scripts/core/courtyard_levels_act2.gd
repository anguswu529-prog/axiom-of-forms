class_name CourtyardLevelsAct2
extends RefCounted
## 第二幕主線十境（第拾壹境至第貳拾境・《雙法合鳴》）：十道全新引擎級跨法則化學反應與原創空間結構（零換皮、一關一頓悟）

const ACT2_META: Dictionary = {
	11: {
		"zh": "第拾壹境", "seal": "映", "title": "鏡中觀天",
		"quote": "玉樞鎖南岸，鏡井照北門，無須渡器自開關。",
		"source": "《雙法合鳴・鏡中井》", "par": 6,
		"rule_short": "鏡中井：水鏡同步折射井圈光場至對岸；玉樞受南岸青壁所困，須借倒影井圈遠距融解北岸陶壁。",
		"hints": [
			"【方向微提示】南岸北緣為青壁（井內封閉），你無法抱著井心玉樞過湖。",
			"【關鍵機制點撥】把玉樞置於南岸中南端（遠離青壁），其水平倒影「鏡中井」將精準融解北岸陶土壁！",
			"【完整思路】1. 將玉樞放於南岸正中底緣 (y≈504) 讓鏡中井開北牆。2. 放鏡月花於西岸渡西島直入北壇。"
		],
		"stele": {"pos": Vector2(695, 278), "title": "雙法《鏡井》", "line": "身雖不渡，心界隨水月映至彼岸。"},
	},
	12: {
		"zh": "第拾貳境", "seal": "影", "title": "陰陽雙影",
		"quote": "真身步月白，鏡影穿玄牆，反相共踏雙星壇。",
		"source": "《雙法合鳴・反極分身》", "par": 5,
		"rule_short": "反極性分身：按 Q 分身後，真身行於「有相」實地、鏡影行於「無域」牆海；雙身同步踏壇開北門。",
		"hints": [
			"【方向微提示】東廊滿布無域玄牆，真身無法進入，但分身天生處於相反極性。",
			"【關鍵機制點撥】於西廊按 Q 分身，讓處於無域的鏡影穿行東廊牆海，雙身齊踏左右機括。",
			"【完整思路】1. 步入西廊按 Q 分身。2. 雙身繞柱北行同踏左右機括鎖開北門，合一登壇。"
		],
		"stele": {"pos": Vector2(196, 98), "title": "雙法《反影》", "line": "一實一虛，原是同一道身影的兩面。"},
	},
	13: {
		"zh": "第拾參境", "seal": "鎮", "title": "鼎鎮浮筏",
		"quote": "重鼎鎮浮木，退潮亦不沉，暗礁浮筏自相連。",
		"source": "《雙法合鳴・香鼎鎮筏》", "par": 7,
		"rule_short": "香鼎鎮浮筏：將青銅香鼎安放於浮筏上可鎮住浮筏，使其退潮不沉而與南北暗礁連成通途。",
		"hints": [
			"【方向微提示】本境沒有潮汐石墩，單靠漲退潮無法同時接通暗礁與浮筏。",
			"【關鍵機制點撥】先退潮帶香鼎上南礁，漲潮登中央浮筏並放下香鼎，再退潮即可發現浮筏不沉！",
			"【完整思路】1. 拾香鼎、按 Q 退潮踏南礁。2. 按 Q 漲潮登中筏放下香鼎。3. 按 Q 退潮經浮筏與北礁直登北壇。"
		],
		"stele": {"pos": Vector2(235, 278), "title": "雙法《鎮筏》", "line": "重器不為壓鎖，反成滄海定舟之錨。"},
	},
	14: {
		"zh": "第拾肆境", "seal": "繫", "title": "井繫曲徑",
		"quote": "井光喚玉樁，弧橋隨步生，窄左闊右繞奇岩。",
		"source": "《雙法合鳴・井圈喚樁》", "par": 4,
		"rule_short": "井圈喚曲徑：唯處於井圈光場內之轉樞柱方能連線成橋；按 Q 同時切換井口廣窄與彎弧方向。",
		"hints": [
			"【方向微提示】本境玉樁皆固定於島上，唯靠井心玉樞靠近方能喚醒連線。",
			"【關鍵機制點撥】拾起玉樞沿左彎曲徑登中島後，按 Q 切換右彎並展闊井圈，瞬間喚醒北壇與西島曲徑。",
			"【完整思路】1. 拾玉樞沿左彎登中島。2. 按 Q 切右彎兼廣視，沿北曲徑直登北壇。"
		],
		"stele": {"pos": Vector2(190, 284), "title": "雙法《繫徑》", "line": "光之所及，孤樁自生曲水長橋。"},
	},
	15: {
		"zh": "第拾伍境", "seal": "曦", "title": "星海穿陽",
		"quote": "陽環承南日，月環照北冥，星門引光燃金橋。",
		"source": "《雙法合鳴・陽光穿門》", "par": 4,
		"rule_short": "陽光穿星門：北庭天幕遮日使金陽橋熄滅；於向陽南庭定陽環、投月環至北庭即可引光燃橋。",
		"hints": [
			"【方向微提示】北石屏永遠阻擋直投北壇，且北側金陽橋處於天幕陰影中無法通行。",
			"【關鍵機制點撥】在南庭向陽處定立陽環並向中島投月環，南日將穿過星門從月環湧出，點亮北金陽橋！",
			"【完整思路】1. 於南庭按 Space 定陽環。2. 面北按 Q 投月環登中島，再按 Q 折躍，沿點亮的金陽橋直登北壇。"
		],
		"stele": {"pos": Vector2(732, 278), "title": "雙法《穿陽》", "line": "星環所渡非唯行者，更渡一縷南天暖陽。"},
	},
	16: {
		"zh": "第拾陸境", "seal": "印", "title": "墨印改日",
		"quote": "無葉可遮山，落印化危峰，山石翻面成玉橋。",
		"source": "《雙法合鳴・太極改山》", "par": 4,
		"rule_short": "太極反轉山岩：本境無青葉；將太極石印於山岩上可直接化岩為橋，切記勿覆蓋金陽橋。",
		"hints": [
			"【方向微提示】此境沒有銀杏青葉，無法靠日影消除橫貫中庭的山岩。",
			"【關鍵機制點撥】攜太極石過南金陽橋，站在山岩南緣面北放下太極石，印域內的山岩會化作可踏通路！",
			"【完整思路】1. 拾太極石跨南金陽橋至中庭。2. 於山岩南側落石開路，避開北金陽橋直登北壇。"
		],
		"stele": {"pos": Vector2(752, 280), "title": "雙法《改山》", "line": "山不可移，便以一印反其虛實。"},
	},
	17: {
		"zh": "第拾柒境", "seal": "旋", "title": "雙樞轉庭",
		"quote": "踏盤旋九十，攜器渡雲津，一轉山河換北門。",
		"source": "《雙法合鳴・九宮轉盤》", "par": 9,
		"rule_short": "可旋轉中庭石盤：立於中央旋樞按 Q，整座石盤連同盤上古器順時針旋轉 90°；離盤按 Q 則轉曲尺 45°。",
		"hints": [
			"【方向微提示】中庭石盤初始連通南與西，無法直通北壇。",
			"【關鍵機制點撥】將圓規與曲尺帶上中央石盤中心旋樞，按 Q 順轉 90° 即可連通北壇！",
			"【完整思路】1. 攜圓規放於轉盤中心，再攜曲尺立於中心按 Q 順轉 90°。2. 運雙器上北壇，離盤按 Q 轉 45° 合璧開門。"
		],
		"stele": {"pos": Vector2(756, 280), "title": "雙法《旋庭》", "line": "不改人步，而轉山川以就我。"},
	},
	18: {
		"zh": "第拾捌境", "seal": "汐", "title": "潮汐雙影",
		"quote": "左筏右暗礁，分影反潮汐，雙步齊鳴破玉關。",
		"source": "《雙法合鳴・異步潮影》", "par": 5,
		"rule_short": "異步潮汐分身：按 Q 分身後真身與分身互處相反潮汐；按 Space 切換潮汐，雙身同步踏壇開北門。",
		"hints": [
			"【方向微提示】左右水道潮汐完全相反，單身無法同時踏足兩側。",
			"【關鍵機制點撥】於西岸按 Q 分身（真身漲潮踏浮筏，分身同步退潮踏暗礁），抵中段交會處按 Space 換潮。",
			"【完整思路】1. 西岸按 Q 分身北渡至中段交會處。2. 按 Space 切潮繼續北行同踏雙機括開門，合一登壇。"
		],
		"stele": {"pos": Vector2(764, 98), "title": "雙法《反汐》", "line": "彼漲我落，反相之潮反成並肩之途。"},
	},
	19: {
		"zh": "第拾玖境", "seal": "碑", "title": "推碑築陣",
		"quote": "南岸推稜碑，北水映玉影，隔岸壓陣啟天門。",
		"source": "《雙法合鳴・推碑折光》", "par": 6,
		"rule_short": "可推動稜鏡石碑：貼近石碑面朝方向按 Space 推動，水中倒影同步滑動；以實影覆蓋全陣眼即開北門。",
		"hints": [
			"【方向微提示】北岸陣眼被玉閘封鎖無法親臨，須靠南岸石碑的水平倒影遠距壓陣。",
			"【關鍵機制點撥】貼近石碑按 Space 推動，繞過中央墨柱將石碑推至北岸陣眼的水平鏡像對應位。",
			"【完整思路】1. 將兩座稜鏡石碑分別推至對應北岸陣眼之鏡像位。2. 倒影壓陣開閘後循中橋登北壇。"
		],
		"stele": {"pos": Vector2(332, 96), "title": "雙法《推碑》", "line": "實碑避柱而行，影碑穿石而至。"},
	},
	20: {
		"zh": "第貳拾境", "seal": "響", "title": "萬象交響",
		"quote": "轉庭對天鏡，鏡井融北垣，規矩合鳴啟天機。",
		"source": "《雙法合鳴・第二幕終境》", "par": 10,
		"rule_short": "第二幕終境：融合中央旋轉石盤、圓規曲尺與天鏡雙軸；先轉盤運器北上，再以天鏡雙器合璧開橋。",
		"hints": [
			"【方向微提示】中央石盤初始連通南與西，北壇前橫亙陶土壁須靠圓規或天鏡融解。",
			"【關鍵機制點撥】將圓規與曲尺帶上石盤中心按 Q 順轉 90° 接通北壇，登北壇後離盤按 Q 轉 45° 合璧。",
			"【完整思路】1. 放圓規於轉盤中心、攜曲尺踏中心按 Q 轉 90° 連通北壇。2. 運雙器至北壇合璧 45° 啟雲橋。"
		],
		"stele": {"pos": Vector2(756, 280), "title": "合鳴《交響》", "line": "旋盤、倒影與方圓同奏，乃見第二重天。"},
	},
}


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		11: return {"sky_top": Color("#567E8E"), "sky_mid": Color("#99BCC6"), "sky_bottom": Color("#EAE8DF"), "sun_tint": Color("#FFE4B2")}
		12: return {"sky_top": Color("#3B4866"), "sky_mid": Color("#7B8CA6"), "sky_bottom": Color("#DCE2EA"), "sun_tint": Color("#FFD6A8")}
		13: return {"sky_top": Color("#366478"), "sky_mid": Color("#79A8B8"), "sky_bottom": Color("#DFECEE"), "sun_tint": Color("#FFEBCC")}
		14: return {"sky_top": Color("#3E6B64"), "sky_mid": Color("#7EACA2"), "sky_bottom": Color("#E2EFE8"), "sun_tint": Color("#FFE4C0")}
		15: return {"sky_top": Color("#1E2844"), "sky_mid": Color("#3F5278"), "sky_bottom": Color("#8FA0BE"), "sun_tint": Color("#FFEAB6")}
		16: return {"sky_top": Color("#84624E"), "sky_mid": Color("#C6A488"), "sky_bottom": Color("#F4E7D5"), "sun_tint": Color("#FFE8B8")}
		17: return {"sky_top": Color("#5E7D8B"), "sky_mid": Color("#A0BEC4"), "sky_bottom": Color("#ECEAE0"), "sun_tint": Color("#FFE5B6")}
		18: return {"sky_top": Color("#465978"), "sky_mid": Color("#859AB6"), "sky_bottom": Color("#E0E6EE"), "sun_tint": Color("#FFE2C4")}
		19: return {"sky_top": Color("#5B4C74"), "sky_mid": Color("#9B89B2"), "sky_bottom": Color("#ECE4F0"), "sun_tint": Color("#FFE0CC")}
		_:  return {"sky_top": Color("#485B7E"), "sky_mid": Color("#98B0CE"), "sky_bottom": Color("#F6EFE2"), "sun_tint": Color("#FFF2C8")}


static func get_level(chapter_id: int) -> Dictionary:
	var cid := clampi(chapter_id, 11, 20)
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
	_attach_reaction_data(cid, lv)
	return lv


static func _attach_reaction_data(cid: int, lv: Dictionary) -> void:
	match cid:
		11: # 鏡中觀天（鏡像折射井圈：南岸青壁困住玉樞，須借水平倒影井圈遠距融北岸陶壁）
			lv["reaction"] = "mirror_well"
			lv["dual_law"] = "mirror_well"
		12: # 陰陽雙影（反極性分身：真身在有相西廊，鏡影在無域東牆海！）
			lv["reaction"] = "echo_yin_yang"
			lv["wu_rects"] = [Rect2(490, 176, 350, 240)]
			lv["thresholds"] = []
			lv["gate_rect"] = Rect2(120, 152, 720, 20)
			lv["plates"] = [Vector2(300, 280), Vector2(660, 280)]
		13: # 鼎鎮浮筏（香鼎壓住浮筏使其退潮不沉）
			lv["reaction"] = "weighted_raft"
			lv["artifacts"] = [{
				"id": "censer_0", "kind": "censer", "label": "鎮潮香鼎", "shape": "square",
				"half_size": 24.0, "pos": Vector2(480, 456),
			}]
		14: # 井繫曲徑（井圈光場內之轉樞柱方能連線）
			lv["reaction"] = "well_pylons"
		15: # 星海穿陽（陽環承南日 -> 月環於幽暗北庭點亮金陽橋！）
			lv["reaction"] = "sun_portal"
			lv["shaded_zone"] = Rect2(40, 40, 880, 320)
			lv["sun_portal_radius"] = 180.0
			lv["sun_bridges"] = [Rect2(420, 142, 120, 106)]
			lv["mountain_walls"] = []
		16: # 墨印改日（太極石落於山岩上化岩為橋）
			lv["reaction"] = "taiji_sun_invert"
			lv["artifacts"] = [{
				"id": "taiji_0", "label": "改日太極石", "shape": "square",
				"half_size": 56.0, "pos": Vector2(480, 456), "stamp": "wu",
			}]
		17: # 雙樞轉庭（中央 90° 可旋轉 L 形石盤，初始連通南與西，轉 90° 連通西與北！）
			lv["reaction"] = "turntable"
			lv["turntable"] = {
				"center": Vector2(480, 280),
				"radius": 138.0,
				"switch_pos": Vector2(480, 280),
				"floors": [Rect2(-46, -46, 92, 182), Rect2(-136, -46, 182, 92)],
				"walls": [],
			}
		18: # 潮汐雙影（異步漲退潮分身＋雙機括同步開北門）
			lv["reaction"] = "echo_anti_tide"
			lv["low_tide_floors"] = [Rect2(240, 148, 140, 168), Rect2(580, 288, 140, 142)]
			lv["high_tide_rafts"] = [Rect2(240, 288, 140, 142), Rect2(580, 148, 140, 168)]
			lv["gate_rect"] = Rect2(144, 152, 672, 20)
			lv["plates"] = [Vector2(310, 200), Vector2(650, 200)]
		19: # 推碑築陣（南岸可推動稜鏡石碑，倒影碑滑入北岸不可達陣眼開閘）
			lv["reaction"] = "push_monoliths"
			lv["push_step"] = 48.0
			lv["gate_rect"] = Rect2(40, 148, 880, 24)
			lv["plates"] = [Vector2(480, 176), Vector2(600, 176)]
			lv["plate_radius"] = 36.0
			lv["artifacts"] = [
				{"id": "mono_0", "label": "左稜鏡碑", "shape": "square", "half_size": 24.0, "pos": Vector2(384, 432), "pushable": true},
				{"id": "mono_1", "label": "右稜鏡碑", "shape": "square", "half_size": 24.0, "pos": Vector2(600, 432), "pushable": true},
			]
		20: # 萬象交響（第二幕終境：中央旋轉石盤＋圓規曲尺＋天鏡）
			lv["turntable"] = {
				"center": Vector2(480, 280),
				"radius": 138.0,
				"switch_pos": Vector2(480, 280),
				"floors": [Rect2(-46, -46, 92, 182), Rect2(-136, -46, 182, 92)],
				"walls": [],
			}


static func _build_blueprint(cid: int) -> Dictionary:
	match cid:
		11: # 鏡中觀天
			return {
				"v": 1, "mode": "mirror_moon", "title": "鏡中觀天", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 466], "goal": [480, 96], "secret": [695, 278],
				"floors": [[260, 408, 440, 104], [220, 236, 140, 84], [300, 48, 360, 102], [640, 236, 110, 84]],
				"walls": [[260, 408, 440, 16, "i"], [300, 104, 360, 18, "t"]],
				"pillars": [[278, 476, 22, 22], [660, 476, 22, 22]],
				"lanterns": [[340, 428], [620, 428], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [["flower", 340, 456], ["well_orb", 620, 498]],
				"extra": {"dual_law": "well_walls"},
			}
		12: # 陰陽雙影
			return {
				"v": 1, "mode": "split_unite", "title": "陰陽雙影", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [300, 466], "goal": [480, 96], "secret": [196, 98],
				"floors": [[120, 48, 720, 460]],
				"walls": [], "pillars": [[220, 340, 32, 32], [708, 220, 32, 32]],
				"lanterns": [[360, 444], [600, 444], [360, 134], [600, 134]],
				"trees": [[94, 452, "pine"], [860, 114, "plum"]],
				"artifacts": [],
				"extra": {
					"divider_walls": [[471, 152, 18, 304]],
					"gate_rect": [120, 152, 720, 20],
					"plates": [[300, 280], [660, 280]],
				},
			}
		13: # 鼎鎮浮筏
			return {
				"v": 1, "mode": "tide_stones", "title": "鼎鎮浮筏", "quote": "", "author": "Official",
				"theme_cid": 7, "start": [480, 468], "goal": [480, 96], "secret": [235, 278],
				"floors": [[300, 424, 360, 84], [300, 48, 360, 102], [180, 240, 110, 76]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 436], [600, 436], [360, 134], [600, 134]],
				"trees": [[122, 448, "willow"], [830, 448, "willow"]],
				"artifacts": [],
				"extra": {
					"low_tide_floors": [[412, 316, 136, 114], [412, 144, 136, 92], [282, 254, 138, 48]],
					"high_tide_rafts": [[412, 224, 136, 116]],
				},
			}
		14: # 井繫曲徑
			return {
				"v": 1, "mode": "winding_path", "title": "井繫曲徑", "quote": "", "author": "Official",
				"theme_cid": 6, "start": [480, 466], "goal": [480, 96], "secret": [190, 284],
				"floors": [[320, 420, 320, 88], [380, 246, 200, 76], [320, 48, 320, 102], [140, 246, 100, 76]],
				"walls": [], "pillars": [[336, 476, 22, 22], [602, 476, 22, 22]],
				"lanterns": [[360, 432], [600, 432], [360, 134], [600, 134]],
				"trees": [[124, 454, "willow"], [828, 118, "plum"]],
				"artifacts": [["well_orb", 420, 456]],
				"extra": {
					"dual_law": "well_walls",
					"fixed_pylons": [[480, 434], [480, 284], [480, 120], [190, 284]],
					"zen_rocks": [[536, 362, 34], [424, 198, 34]],
				},
			}
		15: # 星海穿陽
			return {
				"v": 1, "mode": "wormhole_fold", "title": "星海穿陽", "quote": "", "author": "Official",
				"theme_cid": 9, "start": [480, 466], "goal": [480, 96], "secret": [732, 278],
				"floors": [[300, 418, 360, 90], [340, 238, 280, 82], [300, 48, 360, 102], [692, 238, 96, 82]],
				"walls": [], "pillars": [[316, 476, 22, 22], [622, 476, 22, 22]],
				"lanterns": [[360, 430], [600, 430], [360, 134], [600, 134]],
				"trees": [[124, 456, "pine"], [830, 112, "pine"]],
				"artifacts": [],
				"extra": {
					"portal_blockers": [[240, 176, 480, 18]],
				},
			}
		16: # 墨印改日
			return {
				"v": 1, "mode": "leaf_blind", "title": "墨印改日", "quote": "", "author": "Official",
				"theme_cid": 5, "start": [480, 468], "goal": [480, 96], "secret": [752, 280],
				"floors": [[280, 422, 400, 86], [280, 224, 400, 106], [280, 48, 400, 100], [676, 244, 144, 86]],
				"walls": [], "pillars": [[296, 476, 22, 22], [642, 476, 22, 22]],
				"lanterns": [[360, 434], [600, 434], [360, 134], [600, 134]],
				"trees": [[122, 444, "plum"], [834, 444, "pine"]],
				"artifacts": [],
				"extra": {
					"sun_bridges": [[416, 322, 128, 108], [416, 140, 128, 92]],
					"mountain_walls": [[280, 246, 400, 28], [692, 242, 24, 90]],
				},
			}
		17: # 雙樞轉庭
			return {
				"v": 1, "mode": "fang_yuan", "title": "雙樞轉庭", "quote": "", "author": "Official",
				"theme_cid": 1, "start": [480, 464], "goal": [480, 96], "secret": [756, 280],
				"floors": [[340, 412, 280, 96], [340, 48, 280, 102], [610, 232, 200, 96]],
				"walls": [], "pillars": [[356, 476, 22, 22], [582, 476, 22, 22]],
				"lanterns": [[364, 424], [596, 424], [380, 134], [580, 134]],
				"trees": [[144, 456, "pine"], [806, 456, "plum"]],
				"artifacts": [["gui", 408, 456], ["ju", 552, 456]],
				"extra": {},
			}
		18: # 潮汐雙影
			return {
				"v": 1, "mode": "split_unite", "title": "潮汐雙影", "quote": "", "author": "Official",
				"theme_cid": 8, "start": [310, 466], "goal": [480, 96], "secret": [764, 98],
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
		19: # 推碑築陣
			return {
				"v": 1, "mode": "mirror_moon", "title": "推碑築陣", "quote": "", "author": "Official",
				"theme_cid": 3, "start": [480, 476], "goal": [480, 96], "secret": [332, 96],
				"floors": [[260, 360, 440, 148], [400, 148, 160, 214], [300, 48, 360, 102]],
				"walls": [], "pillars": [[448, 412, 64, 32]],
				"lanterns": [[340, 424], [620, 424], [360, 134], [600, 134]],
				"trees": [[126, 440, "willow"], [830, 112, "plum"]],
				"artifacts": [],
				"extra": {},
			}
		_: # 20: 萬象交響
			return {
				"v": 1, "mode": "grand_synthesis", "title": "萬象交響", "quote": "", "author": "Official",
				"theme_cid": 10, "start": [480, 466], "goal": [480, 96], "secret": [756, 280],
				"floors": [[340, 412, 280, 96], [320, 48, 320, 102], [610, 232, 200, 96]],
				"walls": [[320, 132, 320, 18, "t"]], "pillars": [[356, 476, 22, 22], [582, 476, 22, 22]],
				"lanterns": [[360, 428], [600, 428], [360, 134], [600, 134]],
				"trees": [[122, 454, "plum"], [832, 454, "pine"]],
				"artifacts": [["gui", 408, 454], ["ju", 552, 454]],
				"extra": {},
			}
