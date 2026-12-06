class_name CourtyardLevelsExt
extends RefCounted
## 第伍至拾章文言文無縫連境開放庭院藍圖擴充模組（遵循單一職責原則，由 CourtyardLevels 按需分派建構）


static func get_level(chapter_id: int) -> Dictionary:
	match chapter_id:
		5:
			return _build_ch5()
		6:
			return _build_ch6()
		7:
			return _build_ch7()
		8:
			return _build_ch8()
		9:
			return _build_ch9()
		10:
			return _build_ch10()
		_:
			return _build_ch5()


static func get_sky_palette(chapter_id: int) -> Dictionary:
	match chapter_id:
		5:
			return {
				"sky_top": Color("#8C7254"),
				"sky_mid": Color("#D0B794"),
				"sky_bottom": Color("#F5ECE0"),
				"sun_tint": Color("#FFE4AC"),
			}
		6:
			return {
				"sky_top": Color("#50736C"),
				"sky_mid": Color("#97B8AF"),
				"sky_bottom": Color("#EAF1EC"),
				"sun_tint": Color("#F7F3D4"),
			}
		7:
			return {
				"sky_top": Color("#466778"),
				"sky_mid": Color("#8DB0BD"),
				"sky_bottom": Color("#E6EFF0"),
				"sun_tint": Color("#EBF5F2"),
			}
		8:
			return {
				"sky_top": Color("#825A68"),
				"sky_mid": Color("#C89CA6"),
				"sky_bottom": Color("#F5EAEB"),
				"sun_tint": Color("#FFE0D4"),
			}
		9:
			return {
				"sky_top": Color("#222B4A"),
				"sky_mid": Color("#515E89"),
				"sky_bottom": Color("#DCE0EE"),
				"sun_tint": Color("#8B9AC9"),
			}
		10:
			return {
				"sky_top": Color("#997A6B"),
				"sky_mid": Color("#DCBBA5"),
				"sky_bottom": Color("#FAF2E6"),
				"sun_tint": Color("#FFEEBE"),
			}
		_:
			return get_sky_palette(5)


## 第伍章：《一葉障目，不見泰山》—— 單葉投影＋雙面曜光浮橋
static func _build_ch5() -> Dictionary:
	return {
		"id": 5,
		"base_y": CourtyardLevels.get_chapter_base_y(5),
		"mode": "leaf_blind",
		"chapter_zh": "第伍章",
		"title": "一葉障目，不見泰山",
		"quote": "一葉蔽目，不見泰山；兩豆塞耳，不聞雷霆。",
		"source": "《鶡冠子・天則》",
		"seal_char": "葉",
		"par_actions": 6,
		"compendium_note": "巍峨重山見葉影而消隱，然懸空「曜光浮橋」亦須沐陽方能凝實；葉影既是破山之刃，亦會熄滅自身腳下陽橋，唯有精準控角方得通幽。",
		"rule_short": "葉影隱去泰山障，卻亦熄滅曜光浮橋；按 Q 切換東昇／西斜日照。",
		"hints": [
			"【方向微提示】全境僅有一片銀杏葉屏！葉影落於深灰泰山壁時可消融山障，但若掃過金黃「曜光浮橋」則會令浮橋即時熄滅斷路。",
			"【關鍵機制點撥】先在南庭以東昇日照融開東南山門並於東中庭隔門收回葉屏，攜葉橫越中央曜光橋抵西中庭；在西中庭按 Q 切換為「西斜日照」，斜調葉屏高角使長影穿過北山門、同時完美避開下方北渡曜光橋！",
			"【完整思路】1. 持葉屏於南庭東階右側放下，東昇影切開東南山門，穿門至東中庭收回葉屏。2. 攜葉西行跨過中央曜光橋至西中庭，按 Q 切西斜日照。3. 將葉屏立於西中庭中上緣，長影精準融開北山門而不傷北渡曜光橋東側，踏橋繞入北壇！"
		],
		"bounds": Rect2(56, 40, 848, 480),
		"start_pos": Vector2(480, 462),
		"goal_pos": Vector2(480, 102),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(158, 102), "title": "伍境《葉隙》", "line": "重山擋住視線時，只需借斜陽漏下一線光。"},
		"floors": [
			Rect2(356, 392, 464, 116),  # 南庭（承接第肆章雲橋）
			Rect2(624, 330, 76, 66),    # 東南登山階（受山障 1 封鎖）
			Rect2(616, 244, 192, 92),   # 東中庭（東昇日影無法觸及西北山門！）
			Rect2(96, 212, 224, 148),   # 西中庭（西斜日照控角精射北山門！）
			Rect2(362, 156, 108, 62),   # 北門石橋頭（影中仍穩立之實體落腳台，與北壇無縫相接）
			Rect2(328, 48, 304, 114),   # 北壇主殿（承接第陸章雲橋）
			Rect2(96, 62, 124, 96),     # 西北殘頁台
			Rect2(132, 154, 56, 62),    # 西北山門階
		],
		"sun_bridges": [
			Rect2(314, 266, 308, 56),   # 中央橫渡曜光浮橋（西中庭 <-> 東中庭）
			Rect2(382, 212, 76, 60),    # 北渡曜光浮橋（中央曜光橋 -> 北門石橋頭，不可遭葉影切斷！）
		],
		"mountain_walls": [
			Rect2(616, 344, 92, 26),    # 山障 1：東南山門
			Rect2(348, 146, 134, 26),   # 山障 2：北壇山門（須於西中庭西斜高角融開而不熄滅北渡曜光橋！）
			Rect2(118, 166, 84, 26),    # 山障 3：西北殘頁山門
		],
		"pillars": [
			Rect2(800, 468, 20, 20),
			Rect2(372, 468, 20, 20),
			Rect2(104, 332, 20, 20),
			Rect2(604, 66, 20, 20),
		],
		"lanterns": [
			Vector2(414, 480), Vector2(546, 480),
			Vector2(142, 326), Vector2(772, 272),
			Vector2(410, 78), Vector2(550, 78),
		],
		"trees": [
			{"pos": Vector2(786, 444), "kind": "pine", "scale": 0.90},
			{"pos": Vector2(126, 256), "kind": "plum", "scale": 0.88},
			{"pos": Vector2(592, 122), "kind": "plum", "scale": 0.84},
		],
		"artifacts": [
			{
				"id": "leaf_a",
				"label": "銀杏葉屏",
				"shape": "ginkgo_leaf",
				"radius": 28.0,
				"pos": Vector2(724, 456),
			},
		],
		"palette": {
			"sky_top": Color("#8C7254"),
			"sky_mid": Color("#D0B794"),
			"sky_bottom": Color("#F5ECE0"),
			"sun_tint": Color("#FFE4AC"),
			"floor_top": Color("#F8F2E6"),
			"floor_shade": Color("#E9DEC9"),
			"floor_side": Color("#C2AE93"),
			"floor_deep": Color("#8A755E"),
			"wall_top": Color("#7A7068"),
			"wall_front": Color("#4D4643"),
			"shadow_fill": Color("#7CA3A8"),
			"leaf_rim": Color("#C68A32"),
			"foliage_a": Color("#6A8468"),
			"foliage_b": Color("#E3AE62"),
			"accent": Color("#C05036"),
			"ink": Color("#2A241E"),
			"gold": Color("#DDA245"),
		},
	}


## 第陸章：《曲徑通幽處》—— 實石立樁＋七石不對稱三折曲徑陣
static func _build_ch6() -> Dictionary:
	return {
		"id": 6,
		"base_y": CourtyardLevels.get_chapter_base_y(6),
		"mode": "winding_path",
		"chapter_zh": "第陸章",
		"title": "曲徑通幽處",
		"quote": "曲徑通幽處，禪房花木深。",
		"source": "常建《題破山寺後禪院》",
		"seal_char": "幽",
		"par_actions": 9,
		"compendium_note": "翠玉樁唯扎根實體石台方能生橋，直道受阻於七座太湖奇石；步步借力回收並三度反轉彎弧，方能迂迴繞石抵北禪院。",
		"rule_short": "玉樁須立於實石（跨距 228）；按 Q 反轉彎弧繞開太湖石。",
		"hints": [
			"【方向微提示】「實石立樁」下不可懸空立樁！南庭直通中島之左右彎弧皆遭太湖石封死，須先往東島借力，且登東島後可自西南岸緣凌空收回南庭之甲樁！",
			"【關鍵機制點撥】全境須三度按 Q 轉向：1. 南庭→東島採東弧（-1）避開奇石並於東島收回甲樁。2. 東島→中島改切西／南弧（+1）繞過北石，於中島換執乙樁。3. 中島→北禪院再切回東／北弧（-1）避開西北奇石。",
			"【完整思路】1. 持甲樁放於南庭東北緣，按 Q 切右彎（-1）跨至東島，於東島西南角收回甲樁。2. 將甲樁置於東島西緣，按 Q 切左彎（+1）跨至中島並拾起乙樁。3. 乙樁置於中島西北角，按 Q 再切右彎（-1）直登北禪院！"
		],
		"bounds": Rect2(44, 34, 872, 492),
		"start_pos": Vector2(480, 468),
		"goal_pos": Vector2(480, 92),
		"goal_radius": 32.0,
		"max_span": 228.0,
		"secret_stele": {"pos": Vector2(146, 332), "title": "陸境《幽篁》", "line": "直路總撞上頑石，願意轉彎才遇見清風。"},
		"floors": [
			Rect2(290, 424, 380, 84),   # 南庭（承接第伍章雲橋）
			Rect2(102, 294, 88, 76),    # 西側殘頁孤嶼（與北壇相距 264px > 228 杜絕偷渡）
			Rect2(676, 264, 168, 114),  # 東浮島（可自西南角收回南庭甲樁！）
			Rect2(448, 256, 124, 72),   # 中央禪石島（藏乙樁）
			Rect2(300, 48, 360, 102),   # 北禪院（承接第柒章雲橋）
		],
		"fixed_pylons": [
			Vector2(162, 318),          # 西殘頁嶼定點玉樞（全開局零自動連橋！）
			Vector2(756, 308),          # 東浮島定點玉樞
			Vector2(512, 290),          # 中央禪石島定點玉樞
			Vector2(326, 114),          # 北禪院西角定點玉樞（與中島距 256px > 228 無自動連橋！）
		],
		"zen_rocks": [
			{"pos": Vector2(672, 352), "radius": 32.0},  # 阻南→東左彎（迫切右彎 -1）
			{"pos": Vector2(420, 362), "radius": 36.0},  # 封南→中左路
			{"pos": Vector2(512, 362), "radius": 36.0},  # 封南→中右路
			{"pos": Vector2(340, 344), "radius": 36.0},  # 封南→中遠西側
			{"pos": Vector2(598, 244), "radius": 34.0},  # 阻東→中北彎（迫切南彎 +1）
			{"pos": Vector2(362, 216), "radius": 34.0},  # 阻中→北西南彎（迫再切東北彎 -1）
			{"pos": Vector2(218, 404), "radius": 30.0},  # 阻南→西殘頁嶼左彎
		],
		"pillars": [
			Rect2(302, 476, 22, 22),
			Rect2(636, 476, 22, 22),
			Rect2(624, 62, 22, 22),
		],
		"lanterns": [
			Vector2(382, 482), Vector2(578, 482),
			Vector2(812, 286), Vector2(548, 276),
			Vector2(412, 74), Vector2(548, 74),
		],
		"trees": [
			{"pos": Vector2(314, 456), "kind": "willow", "scale": 0.84},
			{"pos": Vector2(612, 482), "kind": "pine", "scale": 0.84},
			{"pos": Vector2(818, 348), "kind": "willow", "scale": 0.82},
			{"pos": Vector2(616, 118), "kind": "plum", "scale": 0.80},
		],
		"artifacts": [
			{
				"id": "pylon_a",
				"label": "翠玉樁・甲",
				"shape": "jade_pylon",
				"radius": 22.0,
				"pos": Vector2(360, 488),
			},
			{
				"id": "pylon_b",
				"label": "翠玉樁・乙",
				"shape": "jade_pylon",
				"radius": 22.0,
				"pos": Vector2(476, 290),
			},
		],
		"palette": {
			"sky_top": Color("#50736C"),
			"sky_mid": Color("#97B8AF"),
			"sky_bottom": Color("#EAF1EC"),
			"sun_tint": Color("#F7F3D4"),
			"floor_top": Color("#F4F4EC"),
			"floor_shade": Color("#ECEEE7"),
			"floor_side": Color("#97B3AC"),
			"floor_deep": Color("#5D7D78"),
			"path_fill": Color("#B6DCD2"),
			"path_rim": Color("#38786E"),
			"rock_top": Color("#839591"),
			"rock_front": Color("#536764"),
			"foliage_a": Color("#4A7A6D"),
			"foliage_b": Color("#DF9E99"),
			"accent": Color("#C2543B"),
			"ink": Color("#1D312E"),
			"gold": Color("#CFA052"),
		},
	}


## 第柒章：《水落石出》—— 漲退零重疊四段接力＋雙石柱必帶渡川
static func _build_ch7() -> Dictionary:
	return {
		"id": 7,
		"base_y": CourtyardLevels.get_chapter_base_y(7),
		"mode": "tide_stones",
		"chapter_zh": "第柒章",
		"title": "水落石出",
		"quote": "風霜高潔，水落而石出者，山間之四時也。",
		"source": "歐陽修《醉翁亭記》",
		"seal_char": "潮",
		"par_actions": 12,
		"compendium_note": "漲潮浮筏與退潮青礁互不重疊；單柱跨距不足以越過中段深潭，須善用退潮前先將雙石柱齊運至中礁，再接力飛渡北筏登岸。",
		"rule_short": "按 Q 切換退潮顯礁與漲潮升筏；單柱寬 76，深潭須雙柱接力。",
		"hints": [
			"【方向微提示】南岸直渡中央青礁相距 80 步，單枚石柱（寬 76）無力直跨！開局漲潮時應先借東南浮筏搭第一枚石柱，且別忘了返岸把第二枚石柱也一併帶上中央青礁。",
			"【關鍵機制點撥】中央青礁與北方高筏相距 90 步，務必齊聚雙柱於中央青礁南北接力，立於北柱按 Q 漲潮踏上北筏後，再自北筏收回北柱最後一躍登北岸！",
			"【完整思路】1. 漲潮帶甲柱上東南筏西緣朝西放下接往中礁，返南岸取乙柱踏甲柱按 Q 退潮，登中礁並收回甲柱。2. 於中礁北緣朝北放甲柱，踏上甲柱再朝北放乙柱銜接北筏區。3. 站於乙柱按 Q 漲潮踏上北筏，收回乙柱朝北放下直登北亭！"
		],
		"bounds": Rect2(44, 34, 872, 492),
		"start_pos": Vector2(480, 480),
		"goal_pos": Vector2(480, 86),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(142, 276), "title": "柒境《潮信》", "line": "退潮時露出的青石，總藏著水底留下的字。"},
		"water_rect": Rect2(58, 46, 844, 468),
		"floors": [
			Rect2(256, 452, 448, 58),   # 南岸（距中礁 80px > 76 單柱無法直跨！）
			Rect2(96, 236, 94, 82),     # 西側殘頁孤嶼
			Rect2(300, 48, 360, 74),    # 北岸主亭（承接第捌章雲橋）
		],
		"low_tide_floors": [
			Rect2(358, 318, 140, 54),   # 中央退潮青礁（距東南筏 54px、距北筏 90px 強制雙柱！）
			Rect2(236, 256, 84, 62),    # 西翼退潮礁（通往西殘頁孤嶼）
		],
		"high_tide_rafts": [
			Rect2(552, 344, 114, 114),  # 東南漲潮木筏（銜接南岸，與中礁零重疊！）
			Rect2(382, 174, 164, 54),   # 北方漲潮木筏（距北岸 52px，須自筏收回一柱登岸！）
		],
		"pillars": [
			Rect2(268, 478, 22, 22),
			Rect2(670, 478, 22, 22),
			Rect2(316, 60, 22, 22),
			Rect2(622, 60, 22, 22),
		],
		"lanterns": [
			Vector2(382, 488), Vector2(578, 488),
			Vector2(390, 72), Vector2(570, 72),
		],
		"trees": [
			{"pos": Vector2(298, 470), "kind": "willow", "scale": 0.84},
			{"pos": Vector2(662, 470), "kind": "willow", "scale": 0.84},
			{"pos": Vector2(342, 98), "kind": "pine", "scale": 0.78},
			{"pos": Vector2(618, 98), "kind": "plum", "scale": 0.78},
		],
		"artifacts": [
			{
				"id": "pier_a",
				"label": "高墩石柱・甲",
				"shape": "tide_pier",
				"half_size": 38.0,
				"pos": Vector2(354, 480),
			},
			{
				"id": "pier_b",
				"label": "高墩石柱・乙",
				"shape": "tide_pier",
				"half_size": 38.0,
				"pos": Vector2(606, 480),
			},
		],
		"palette": {
			"sky_top": Color("#466778"),
			"sky_mid": Color("#8DB0BD"),
			"sky_bottom": Color("#E6EFF0"),
			"sun_tint": Color("#EBF5F2"),
			"water_top": Color("#7EA7B8"),
			"water_deep": Color("#497084"),
			"floor_top": Color("#F4F4EE"),
			"floor_shade": Color("#E2E5E2"),
			"floor_side": Color("#9BB0BC"),
			"floor_deep": Color("#607B8B"),
			"reef_top": Color("#B8D2CE"),
			"reef_side": Color("#729998"),
			"raft_top": Color("#E5C294"),
			"raft_side": Color("#A97E4F"),
			"pier_top": Color("#EFE5D2"),
			"pier_side": Color("#AE9A7C"),
			"foliage_a": Color("#4E7D79"),
			"foliage_b": Color("#E0A098"),
			"accent": Color("#C2513A"),
			"ink": Color("#1D2E38"),
			"gold": Color("#D8A452"),
		},
	}


## 第捌章：《一分為二，合二為一》—— 禁攜鼎合一＋雙身連動內門四幕協奏
static func _build_ch8() -> Dictionary:
	return {
		"id": 8,
		"base_y": CourtyardLevels.get_chapter_base_y(8),
		"mode": "split_unite",
		"chapter_zh": "第捌章",
		"title": "一分為二，合二為一",
		"quote": "天下莫大於秋毫之末，而大山為小；萬物畢同畢異。",
		"source": "《莊子・齊物論》",
		"seal_char": "合",
		"par_actions": 14,
		"compendium_note": "青銅香鼎沉重不可隨影越幕，且東西內門機關互鎖彼岸；須先借東鼎壓開西室取鼎，再攜東鼎喚出分影同步踏啟西樞開門，方顯雙身齊行之妙。",
		"rule_short": "禁攜鼎合一！按 Q 分影同步踩動彼岸內門機關，雙鼎齊鎮開北門。",
		"hints": [
			"【方向微提示】西室香鼎被西內門封鎖，其感應樞位於東庭東南；重鼎在手時無法合一越幕，但「攜鼎狀態下仍可按 Q 喚出金色分影」同步同行！",
			"【關鍵機制點撥】先空手分影合一越入東庭，將東鼎暫放於「東感應樞」開西內門；返西庭取出西鼎壓住西共鳴台後，再返東庭抱起東鼎並喚出分影，引導西庭分影踏上「西感應樞」為自己推開東北內門！",
			"【完整思路】1. 西庭空手 Q→Q 越入東庭，取東鼎置於東感應樞開西內門。2. 空手 Q→Q 返西庭，進西室取西鼎壓上西北共鳴台。3. 空手 Q→Q 回東庭抱起東鼎，按 Q 喚出分影避石北行，令分影踏過西感應樞同步開東北內門，將東鼎壓上東北共鳴台即開北門！"
		],
		"bounds": Rect2(56, 40, 848, 480),
		"start_pos": Vector2(480, 476),
		"goal_pos": Vector2(480, 96),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(602, 475), "title": "捌境《對影》", "line": "跨過雲壑才明白，對岸的燈火原是自己點亮的。"},
		"floors": [
			Rect2(276, 48, 408, 108),
			Rect2(118, 152, 326, 272),
			Rect2(516, 152, 326, 272),
			Rect2(118, 412, 326, 96),
			Rect2(432, 446, 100, 62),
			Rect2(564, 448, 76, 54),
		],
		"divider_walls": [
			Rect2(118, 146, 180, 18),  # 北西玉屏
			Rect2(662, 146, 180, 18),  # 北東玉屏
			# 西室圍牆（封閉西南香鼎室，僅北口設西內門）
			Rect2(224, 292, 18, 128),
			Rect2(118, 404, 124, 18),
			# 東北共鳴室西隔牆（封閉東北共鳴台，僅南口設東內門）
			Rect2(674, 152, 18, 116),
		],
		"inner_gates": [
			{"rect": Rect2(118, 292, 106, 18), "trigger_pos": Vector2(756, 360), "trigger_radius": 34.0},
			{"rect": Rect2(692, 250, 150, 18), "trigger_pos": Vector2(210, 260), "trigger_radius": 34.0},
		],
		"gate_rect": Rect2(298, 146, 364, 18),
		"plates": [
			Vector2(210, 206),
			Vector2(750, 206),
		],
		"plate_radius": 34.0,
		"pillars": [
			# 不對稱雙庭石柱：迫使攜鼎分影時必須規避兩側不同阻礙！
			Rect2(304, 286, 30, 30),
			Rect2(598, 224, 30, 30),
			Rect2(294, 66, 22, 22),
			Rect2(644, 66, 22, 22),
		],
		"lanterns": [
			Vector2(382, 480), Vector2(506, 480),
			Vector2(146, 206), Vector2(814, 206),
			Vector2(388, 86), Vector2(572, 86),
		],
		"trees": [
			{"pos": Vector2(154, 464), "kind": "plum", "scale": 0.88},
			{"pos": Vector2(396, 212), "kind": "pine", "scale": 0.82},
			{"pos": Vector2(812, 392), "kind": "plum", "scale": 0.84},
		],
		"artifacts": [
			{
				"id": "censer_w",
				"label": "青銅香鼎・西",
				"shape": "censer",
				"radius": 24.0,
				"pos": Vector2(168, 358),
			},
			{
				"id": "censer_e",
				"label": "青銅香鼎・東",
				"shape": "censer",
				"radius": 24.0,
				"pos": Vector2(624, 358),
			},
		],
		"palette": {
			"sky_top": Color("#825A68"),
			"sky_mid": Color("#C89CA6"),
			"sky_bottom": Color("#F5EAEB"),
			"sun_tint": Color("#FFE0D4"),
			"floor_top": Color("#F9F4F0"),
			"floor_shade": Color("#ECE0DF"),
			"floor_side": Color("#C2A7AF"),
			"floor_deep": Color("#886975"),
			"wall_top": Color("#E0C5C8"),
			"wall_front": Color("#9F7B84"),
			"echo_col": Color("#E6AD54"),
			"foliage_a": Color("#5C8078"),
			"foliage_b": Color("#E49AA4"),
			"accent": Color("#C64B42"),
			"ink": Color("#2E1F27"),
			"gold": Color("#DFA44C"),
		},
	}


## 第玖章：《咫尺天涯》—— 阻星石屏＋歸途留環＋星樞光閘
static func _build_ch9() -> Dictionary:
	return {
		"id": 9,
		"base_y": CourtyardLevels.get_chapter_base_y(9),
		"mode": "wormhole_fold",
		"chapter_zh": "第玖章",
		"title": "咫尺天涯",
		"quote": "天涯若比鄰，縮地成寸，萬里猶咫尺。",
		"source": "王勃／葛洪《神仙傳》",
		"seal_char": "咫",
		"par_actions": 10,
		"compendium_note": "星海之間立有「阻星石屏」截斷月環軌跡，且北岸光閘封鎖主道；須於中樞島留下暖陽玉環作為歸途命脈，單身躍往東絕嶼踏啟星樞後瞬息折返，方能貫通天涯。",
		"rule_short": "阻星石屏截斷投環；須於中樞留陽環作歸途，啟東嶼星樞降北閘！",
		"hints": [
			"【方向微提示】起點正北被阻星石屏攔截，請行至起點西側斜向東北瞄準石屏缺口投環登中樞島；切記東側星樞島北面全被石屏封死，是一座無法直通北壇的絕嶼！",
			"【關鍵機制點撥】抵達中樞島後，務必將暖陽玉環留於中樞島東南緣作為退路，只投清月玉環躍往東嶼踏啟金色星樞（降下北岸光閘）；切勿在東嶼重設暖陽環，否則將自斷歸路！",
			"【完整思路】1. 於起點西翼定陽環，面朝東北斜投月環繞過南屏登中樞島。2. 於中樞島東南緣定陽環，繞過中東石屏朝東投月環躍入東嶼，踏啟星樞降下北閘。3. 踏回月環按 Q 折返中樞島，再朝正北投月環直登星海北壇！"
		],
		"bounds": Rect2(44, 34, 872, 492),
		"start_pos": Vector2(480, 468),
		"goal_pos": Vector2(480, 98),
		"goal_radius": 32.0,
		"cast_dist": 215.0,
		"secret_stele": {"pos": Vector2(158, 286), "title": "玖境《星渚》", "line": "星海遼闊，留一環念想，便不怕走入絕嶼。"},
		"portal_radius": 32.0,
		"floors": [
			Rect2(340, 424, 280, 84),   # 南起點島（正北受南屏阻隔，須自西翼斜射中樞）
			Rect2(380, 240, 200, 92),   # 中樞留環島
			Rect2(704, 232, 134, 108),  # 東星樞絕嶼（北面封死，必須留陽環於中樞折返！）
			Rect2(102, 232, 128, 108),  # 西殘頁絕嶼（同須留陽環折返）
			Rect2(316, 48, 328, 102),   # 北方星海主壇
		],
		"portal_blockers": [
			Rect2(444, 370, 156, 18),   # 南中阻星屏（封正北直射，留西側斜向空隙）
			Rect2(632, 224, 18, 66),    # 中東阻星屏（封東北角，迫使自中樞東南緣低角東射）
			Rect2(604, 156, 224, 18),   # 東絕嶼北封屏（徹底封死東嶼偷射北壇！）
			Rect2(108, 156, 224, 18),   # 西絕嶼北封屏（徹底封死西嶼偷射北壇！）
		],
		"star_switch": Vector2(768, 286),
		"star_gate_blocker": Rect2(340, 180, 280, 20),
		"pillars": [
			Rect2(346, 482, 20, 20),
			Rect2(594, 482, 20, 20),
			Rect2(326, 58, 20, 20),
			Rect2(614, 58, 20, 20),
		],
		"lanterns": [
			Vector2(414, 488), Vector2(546, 488),
			Vector2(404, 260), Vector2(812, 254),
			Vector2(414, 74), Vector2(546, 74),
		],
		"trees": [
			{"pos": Vector2(126, 314), "kind": "pine", "scale": 0.82},
			{"pos": Vector2(816, 318), "kind": "plum", "scale": 0.82},
			{"pos": Vector2(362, 124), "kind": "willow", "scale": 0.76},
			{"pos": Vector2(598, 124), "kind": "willow", "scale": 0.76},
		],
		"artifacts": [],
		"palette": {
			"sky_top": Color("#222B4A"),
			"sky_mid": Color("#515E89"),
			"sky_bottom": Color("#DCE0EE"),
			"sun_tint": Color("#8B9AC9"),
			"floor_top": Color("#F5F4F8"),
			"floor_shade": Color("#E2E3EE"),
			"floor_side": Color("#9DA6C4"),
			"floor_deep": Color("#5D678A"),
			"sun_ring": Color("#E29B44"),
			"moon_ring": Color("#4D9DA0"),
			"foliage_a": Color("#527488"),
			"foliage_b": Color("#CFA2C4"),
			"accent": Color("#C95854"),
			"ink": Color("#1D2238"),
			"gold": Color("#E5B45C"),
		},
	}


## 第拾章：《大道至簡・萬象歸一》—— 無劇透終章：實石執器＋南翼互鎖解封＋橫鏡合璧
static func _build_ch10() -> Dictionary:
	return {
		"id": 10,
		"base_y": CourtyardLevels.get_chapter_base_y(10),
		"mode": "grand_synthesis",
		"chapter_zh": "第拾章",
		"title": "大道至簡・萬象歸一",
		"quote": "道生一，一生二，二生三，三生萬物；大道至簡，方圓歸一。",
		"source": "《道德經・第四十二章》",
		"seal_char": "一",
		"par_actions": 8,
		"compendium_note": "萬象歸一無須繁詞：東西雙翼互為豎鏡消融彼壁，北殿重牆則隔霧映於橫鏡之南；唯有先解南翼互鎖、再悟橫鏡歸一，方能登臨雲頂。",
		"rule_short": "實石執器；圓規融青壁、曲尺破金壁並隨天鏡倒影；按 Q 切 45°＋橫天鏡。",
		"hints": [
			"【方向微提示】初始豎天鏡下，西翼圓規與東翼曲尺正互相映破對岸的阻門色牆；一旦取走其一，另一翼城門便會立即合攏！須善用近門放置來解放雙器。",
			"【關鍵機制點撥】「實石執器」下無法憑空踩霧北渡；請觀察中央觀鏡台與北方問道壇恰關於水平中線對稱——若將雙器置於南側觀鏡台近中處再按 Q 切「45° ＋ 橫天鏡」，會映出什麼？",
			"【完整思路】1. 先走進東翼取走曲尺，行至西翼金壁外近側放下曲尺破開西金壁，入西翼取圓規。2. 將圓規與曲尺先後並置於中央觀鏡台左右兩側。3. 按 Q 切換 45°＋橫天鏡，倒影瞬間貫通雲海、雙破北牆並啟封問道壇！"
		],
		"bounds": Rect2(44, 34, 872, 492),
		"start_pos": Vector2(480, 458),
		"goal_pos": Vector2(480, 108),
		"goal_radius": 32.0,
		"secret_stele": {"pos": Vector2(832, 110), "title": "拾境《歸一》", "line": "原來十頁手札從未遺失，它們一直寫在走過的路裡。"},
		"floors": [
			Rect2(96, 386, 768, 122),   # 南庭（含西圓規翼與東曲尺翼）
			Rect2(404, 358, 152, 40),   # 中央觀鏡台（全素石零劇透！）
			Rect2(240, 48, 480, 156),   # 北殿問道壇（距觀鏡台 154px，實石執器封死魔毯硬爬！）
			Rect2(786, 74, 92, 74),     # 東北殘頁孤嶼（須藉雙器橫鏡倒影往東延伸前往）
		],
		"walls": [
			# 南庭東西互鎖雙色壁（初始豎鏡下由對岸古器倒影暫時消融！）
			{"rect": Rect2(292, 386, 20, 122), "wall_type": "indigo"},
			{"rect": Rect2(648, 386, 20, 122), "wall_type": "terracotta"},
			# 北殿外青內金雙重聖壁（須橫鏡倒影同步消融！）
			{"rect": Rect2(240, 184, 480, 20), "wall_type": "terracotta"},
			{"rect": Rect2(336, 144, 288, 20), "wall_type": "indigo"},
			{"rect": Rect2(336, 48, 20, 116), "wall_type": "indigo"},
			{"rect": Rect2(604, 48, 20, 116), "wall_type": "indigo"},
		],
		"pillars": [
			Rect2(118, 468, 24, 24),
			Rect2(818, 468, 24, 24),
			Rect2(262, 66, 24, 24),
			Rect2(674, 66, 24, 24),
		],
		"lanterns": [
			Vector2(382, 482), Vector2(578, 482),
			Vector2(280, 166), Vector2(680, 166),
			Vector2(390, 72), Vector2(570, 72),
		],
		"trees": [
			{"pos": Vector2(126, 420), "kind": "pine", "scale": 0.94},
			{"pos": Vector2(834, 420), "kind": "plum", "scale": 0.94},
			{"pos": Vector2(276, 134), "kind": "willow", "scale": 0.82},
			{"pos": Vector2(684, 134), "kind": "pine", "scale": 0.82},
		],
		"artifacts": [
			{
				"id": "gui",
				"label": "圓規星儀",
				"shape": "circle",
				"radius": 108.0,
				"pos": Vector2(204, 446),
			},
			{
				"id": "ju",
				"label": "鎏金曲尺",
				"shape": "square",
				"half_size": 84.0,
				"pos": Vector2(712, 446),
			},
		],
		"palette": {
			"sky_top": Color("#997A6B"),
			"sky_mid": Color("#DCBBA5"),
			"sky_bottom": Color("#FAF2E6"),
			"sun_tint": Color("#FFEEBE"),
			"floor_top": Color("#FAF5EA"),
			"floor_shade": Color("#EDE1CE"),
			"floor_side": Color("#C8B4A0"),
			"floor_deep": Color("#8E7566"),
			"terra_top": Color("#7BB8AF"),
			"terra_front": Color("#3C7D76"),
			"indigo_top": Color("#E0BE8B"),
			"indigo_front": Color("#A36E38"),
			"gui_fill": Color("#B6DCD5"),
			"gui_rim": Color("#3C7D76"),
			"ju_fill": Color("#F0D6AE"),
			"ju_rim": Color("#B07339"),
			"foliage_a": Color("#5B857B"),
			"foliage_b": Color("#E5A296"),
			"accent": Color("#C44B34"),
			"ink": Color("#262220"),
			"gold": Color("#DFAA52"),
		},
	}
