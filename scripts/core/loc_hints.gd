class_name LocHints
extends RefCounted
## 全三十境四語系法則摘要（rule_short）與三階漸進點撥（hints）在地化模組（完整涵蓋 v3.0.0 第二、三幕九大跨法則引擎新機制）


static func get_rule_short(cid: int, mode: String, dual_law: String, fallback: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW":
		return fallback
	if cid >= 11 and cid <= 30:
		var slot := ((cid - 1) % 10) + 1
		var v3_tbl: Dictionary = _V3_RULE_EN if loc == "en" else (_V3_RULE_JA if loc == "ja" else _V3_RULE_CN)
		if v3_tbl.has(slot):
			return str(v3_tbl[slot])
	var table: Dictionary = _RULE_EN if loc == "en" else (_RULE_JA if loc == "ja" else _RULE_ZH_CN)
	var base: String = str(table.get(mode, fallback))
	if dual_law == "well_walls":
		if loc == "en":
			base += " + Dual Law: Carry the Well Orb to dissolve terracotta walls."
		elif loc == "ja":
			base += " ＋二法複合：玉枢を携えて陶壁を融かせ。"
		else:
			base += " ＋双法耦合：携玉枢同行以融化陶壁。"
	elif dual_law == "mirror_leaf":
		if loc == "en":
			base += " + Dual Law: South leaf casts a mirrored shadow onto north peaks."
		elif loc == "ja":
			base += " ＋二法複合：南岸の葉影が北岸の山壁にも映る。"
		else:
			base += " ＋双法耦合：南岸青叶同步将阴影水平映至北岸。"
	return base


static func get_hint_stage(cid: int, mode: String, dual_law: String, stage_idx: int, fallback: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW":
		return fallback
	if cid >= 11 and cid <= 30:
		var slot := ((cid - 1) % 10) + 1
		var v3_htbl: Dictionary = _V3_HINTS_EN if loc == "en" else (_V3_HINTS_JA if loc == "ja" else _V3_HINTS_CN)
		var v3_arr: Array = v3_htbl.get(slot, [])
		if stage_idx >= 0 and stage_idx < v3_arr.size():
			return str(v3_arr[stage_idx])
	var table: Dictionary = _HINTS_EN if loc == "en" else (_HINTS_JA if loc == "ja" else _HINTS_ZH_CN)
	var arr: Array = table.get(mode, [])
	if stage_idx >= 0 and stage_idx < arr.size():
		var txt := str(arr[stage_idx])
		if stage_idx == 2 and dual_law == "well_walls":
			if loc == "en":
				txt += " Remember to carry the Well Orb across the bridge to dissolve the northern terracotta wall."
			elif loc == "ja":
				txt += " 北の陶壁を抜けるため、玉枢を忘れずに運ぶこと。"
			else:
				txt += " 切记将玉枢带过桥梁以融化北侧陶壁。"
		elif stage_idx == 2 and dual_law == "mirror_leaf":
			if loc == "en":
				txt += " Use the horizontal mirror shadow to erase the northern mountain wall."
			elif loc == "ja":
				txt += " 水平鏡の葉影を利用して北の山壁を消すこと。"
			else:
				txt += " 善用水平镜影遮隐北侧山岩。"
		return txt
	return fallback


const _V3_RULE_EN: Dictionary = {
	1: "Mirror-Refracted Well: Place the Well Orb south so its horizontal water reflection projects a virtual well ring onto the north shore.",
	2: "Inverted-Polarity Echo: Press Q to split. You walk solid YOU stone while your Echo strides through WU walls to press both plates.",
	3: "Weighted Tide Raft: Anchor the bronze censer on a raft so it defies Low Tide and stays afloat across both tide phases.",
	4: "Well-Powered Arcs: Carry the Well Orb to power dormant pylons within its rim, then press Q to bend curves around scholar rocks.",
	5: "Sun-Through-Portal: Anchor the Sun Ring in southern daylight, cast the Moon Ring into the dark north canopy to ignite Sun Bridges.",
	6: "Polarity-Stamped Peak: Place the Solar Taiji on a mountain wall to invert it into a walkable jade bridge (no leaf needed).",
	7: "Rotating Courtyard: Stand on the central bronze dial and press Q to rotate the stone disc 90° clockwise, carrying artifacts across.",
	8: "Anti-Phase Tide Echo: Press Q to split; press Space to flip tides. Your tide and your Echo's tide are always opposite.",
	9: "Prism Monolith Array: Face a monolith and press Space to push it 48px. Align its mirror reflections onto the northern plates.",
	10: "Symphony of Forms: Rotate the central turntable (Q on center), bend the Celestial Mirror (Q off center), and unite Compass & Square.",
}

const _V3_RULE_JA: Dictionary = {
	1: "鏡中虚井：南岸に玉枢を置き、水平水鏡の反射で北岸へ虚井の環を投影して北壁を融かせ。",
	2: "反極性分身：Qで分身。本体は有域を歩み、分身は無域の玄壁をすり抜けて双盤を同時に踏め。",
	3: "鼎鎮浮筏：青銅香鼎を浮筏に置いて鎮めれば、干潮になっても沈まず中継できる。",
	4: "井繋曲径：玉枢を抱えて固定玉柱を井環で通電させ、Qで弧を反転し奇岩を迂回せよ。",
	5: "星海穿陽：南庭の日向に陽環を定め、北の暗穹へ月環を投じて陽光を引き込み金陽橋を灯せ。",
	6: "墨印改日：改日太極石を山障の上に置くと、山岩が通行可能な青玉の橋へ反転する。",
	7: "中央転盤：中央の銅印に立ちQで石盤を時計回りに90°回転させ、器物を北壇へ運べ。",
	8: "反相潮汐分身：Qで分身、Spaceで潮汐切替。本体と分身は常に逆の潮位を歩む。",
	9: "推碑築陣：稜鏡碑に向かいSpaceで押し、北岸の水鏡倒影を二つの陣盤へ合わせよ。",
	10: "万象交響：中央でQを押して転盤を回し、天鏡と方円を合流させて雲頂へ至れ。",
}

const _V3_RULE_CN: Dictionary = {
	1: "镜中虚井：南岸安置玉枢，借水平水镜折射虚井之环至北岸融化陶壁。",
	2: "反极性分身：按 Q 分身；本体行于有域，分身独步无域玄墙并齐踏双盘开闸。",
	3: "鼎镇浮筏：以青铜香鼎镇压浮筏，使其退潮亦不沉隐，串接南北渡口。",
	4: "井系曲径：携玉枢同行以井环唤醒沉睡玉柱，按 Q 反转弯弧绕过太湖奇岩。",
	5: "星海穿阳：于向阳南庭定阳环、投月环入北庭暗穹，引光重燃金阳桥。",
	6: "墨印改日：以改日太极石直接覆压山障，令其反转为青玉通途。",
	7: "中央转盘：立于中庭铜印按 Q 顺时针旋盘 90°，携双器渡向北坛。",
	8: "反相潮汐分身：按 Q 分身、按 Space 切换反相潮汐，本体与分身潮位相逆。",
	9: "推碑筑阵：面向棱镜石碑按 Space 推步，令北岸镜影精准镇压双阵眼。",
	10: "万象交响：中庭按 Q 转盘、离枢按 Q 切天镜，方圆合璧直通云顶。",
}

const _V3_HINTS_EN: Dictionary = {
	1: ["Notice the dashed virtual well ring projected across the horizontal water mirror.", "Position the Well Orb on the south shore so its reflected ring covers the northern terracotta seal.", "Drop the Well Orb aligned with the north wall, then carry the Mirror Flower to bridge the water."],
	2: ["Press Q to split—your Echo walks straight through dark WU corridors while you stay in YOU stone.", "Guide your real body around pillars so your mirrored Echo lands squarely on the eastern plate.", "Once both plates light up and the north gate opens, press Q to reunite and walk to the altar."],
	3: ["At High Tide, carry the bronze censer onto the floating raft and drop it there.", "A weighted raft defies Low Tide—flip Q to Low Tide and the anchored raft remains walkable!", "Cross the anchored raft during Low Tide (or relay a Tide Pier north) to reach the altar."],
	4: ["Dormant pylons only weave a curved bridge while inside your Well Orb's glowing rim.", "Carry the Well Orb close to the south pylon and press Q to bend the arc around the scholar rock.", "Cross to the middle island with the Well Orb still carried, flip Q again, and ascend north."],
	5: ["The northern canopy blocks sunlight, extinguishing the Sun Bridge.", "Anchor the Sun Ring (Space) on the sunlit south island, then cast the Moon Ring (Q) onto the middle island.", "Southern daylight shines through the Moon Ring, lighting the Sun Bridge—warp across and walk north."],
	6: ["Place the Solar Taiji overlapping a mountain wall to invert solid rock into a jade bridge.", "Keep the Solar Taiji clear of the Sun Bridge so it doesn't invert your sunlit walkway.", "Step across the inverted mountain bridge (and use the leaf on the second peak if present) to reach the altar."],
	7: ["Walk onto the central bronze dial and press Q to rotate the stone turntable 90° clockwise.", "Drop one artifact on the turntable disc so it rides the rotation with you toward the north.", "Deliver both Compass and Square to the north altar, step off the turntable, and press Q to rotate Square 45°."],
	8: ["Press Q to split, then use Space (not Q!) to toggle the anti-phase tide.", "When your west lane has High Tide rafts, your Echo's east lane has Low Tide reefs.", "Step onto overlapping reef/raft zones, press Space to flip tides, and align both bodies on the twin plates."],
	9: ["Face a prism monolith closely and press Space to push it one 48px step.", "Watch its teal mirror reflection slide across the north shore toward the golden plates.", "Steer both monoliths around the ink pillars so their reflections lock both north plates and open the gate."],
	10: ["Carry Compass onto the turntable, drop it, fetch Square, and press Q on the center dial to rotate 90°.", "Drop Square on the north arm, carry Compass north to melt the terracotta wall and cover the goal.", "Bring Square onto the goal, step off the turntable, and press Q to engage the 45° Horizontal Celestial Mirror."],
}

const _V3_HINTS_JA: Dictionary = {
	1: ["水平水鏡の向こう側（北岸）に投影される破線の「虚井の環」に注目せよ。", "南岸で玉枢の位置を合わせ、北岸の陶壁を鏡中虚井の環で融かそう。", "玉枢を置いた後、鏡月花で水路を渡り北壇へ至れ。"],
	2: ["Qで分身すると、本体は有域、分身は無域の玄壁内を独立して歩ける。", "石柱をかわしながら、本体と鏡映の分身が同時に東西の盤へ乗るよう誘導せよ。", "北門が開いたらQで合一し、北壇へ歩み出せ。"],
	3: ["満潮時に青銅香鼎を浮筏の上へ運び、そのまま置いて鎮めよ。", "香鼎で鎮めた浮筏はQで干潮に切り替えても沈まず残る。", "干潮時の暗礁と鎮めた浮筏を繋ぎ（必要なら石墩も中継し）北壇へ渡れ。"],
	4: ["眠る玉柱は、玉枢の井環に照らされている間だけ曲径を織る。", "玉枢を抱えたまま南の玉柱へ近づき、Qで弧の向きを反転させて奇岩を避けよ。", "中島へ渡ったら再びQで弧を反転させ、玉枢ごと北壇へ登れ。"],
	5: ["北の暗穹が陽光を遮り、金陽橋が消えている。", "日向の南庭でSpaceにより陽環を定め、中島へQで月環を投じて転移せよ。", "南庭の陽光が月環から北へ差し込み金陽橋が灯る。そのまま北壇へ渡れ。"],
	6: ["改日太極石を山障に重なるよう置くと、山岩が通れる青玉の橋へ反転する。", "金陽橋に太極石が重ならない位置へ置くのが鍵だ。", "反転した山橋を渡り（北峰がある場合は青葉の影で隠して）北壇へ至れ。"],
	7: ["中央の八角銅印に立ち、Qで石盤を時計回りに90°回転させよ。", "器物を一つ石盤へ置いてから回せば、方円を一緒に北側へ運べる。", "北壇へ規矩を揃えたら、転盤から降りてQで曲尺を45°回転せよ。"],
	8: ["Qで分身した後、Spaceキーで反相潮汐を切り替えられる。", "本体側が満潮（筏）のとき、分身側は干潮（暗礁）となる。", "筏と暗礁の重なりでSpaceを押し潮位を反転させ、双盤を同時に踏め。"],
	9: ["稜鏡碑に近づき正面を向いてSpaceを押すと48pxずつ押せる。", "北岸に映る青緑の鏡影が二つの金色陣盤へ重なるよう位置を合わせよ。", "墨柱をかわして双碑を押し、北門玉鎖を開いて北壇へ進め。"],
	10: ["円規を転盤に置き、曲尺を携えて中央でQを押し90°回転せよ。", "曲尺を北腕に置いてから円規で北の陶壁を融かし、ゴールを覆え。", "曲尺を北壇へ運び、転盤から離れてQで45°横天鏡を発動せよ。"],
}

const _V3_HINTS_CN: Dictionary = {
	1: ["留意水镜对岸（北岸）折射出的青绿色虚线「镜中虚井」。", "在南岸调整玉枢位置，让北岸折射井环刚好覆盖北侧陶壁。", "放好玉枢后，再以镜月花架桥渡水直抵北坛。"],
	2: ["按 Q 分身后，本体走有域石台，分身可直接穿行无域玄墙。", "绕开交错石柱，让本体与分身同时踏上东西双共鸣盘。", "北门开启后按 Q 合二为一，径直步上北坛。"],
	3: ["涨潮时携青铜香鼎走上浮筏并将其放下镇压。", "被香鼎镇住的浮筏在按 Q 退潮后依然稳稳浮在水面。", "趁退潮踏礁石接力被镇浮筏（高阶关再携石墩补北隙）直抵北坛。"],
	4: ["沉睡的固定玉柱唯有落入玉枢井环光域内，才会织出弧桥。", "抱紧玉枢走近南玉柱，按 Q 调整弯弧绕开太湖奇岩。", "渡至中岛后再次按 Q 反转弯弧，携玉枢直登北坛。"],
	5: ["北庭遮日天幕挡住了阳光，令金阳桥熄灭。", "在向阳南庭按 Space 定阳环，再按 Q 投月环至中岛并折跃。", "南庭日光经星门照亮北庭金阳桥，沿亮起之金桥登顶即可。"],
	6: ["将改日太极石放于山障处，可将实心山岩直接反转为青玉通桥。", "注意勿让太极石重叠金阳桥，以免把金阳桥反转为障碍。", "踏过被反转的山桥（双峰关再以青叶遮隐北峰）直抵北坛。"],
	7: ["踏上中央八角铜印按 Q，可将石盘顺时针旋转 90°。", "先把一件器物放于转盘上，再携另一件立于中枢一并转往北方。", "将圆规与曲尺送抵北坛后，离开中枢按 Q 将曲尺转 45° 即通关。"],
	8: ["按 Q 分身后，改按 Space 切换反相潮汐。", "本体西岸涨潮浮筏浮起时，分身东岸恰为退潮礁石显现。", "立于浮筏与礁石重叠处按 Space 切潮，令双身齐踏北侧双盘。"],
	9: ["近身面向棱镜石碑按 Space，可将其沿四向推步 48 像素。", "观察北岸同步移动的青色镜影，令其落入北岸金色阵盘。", "绕开墨柱推齐双碑开启北门玉闸，即可步入北坛。"],
	10: ["先将圆规置于转盘，再携曲尺立于中央铜印按 Q 顺旋 90°。", "将曲尺暂放北臂，携圆规北行融化陶壁并覆盖终坛。", "再取曲尺安放终坛，离开转盘按 Q 启 45° 横天镜即大圆满。"],
}

const _RULE_EN: Dictionary = {
	"fang_yuan": "Stand on solid stone to reclaim tools. Press Q to toggle Square 0° (diagonal reach) and Diamond 45° (cardinal reach).",
	"well_sky": "Inside the well rim dissolves terracotta walls; outside dissolves indigo walls. Press Q to expand or shrink the rim.",
	"mirror_moon": "Press Q to flip the mirror axis (horizontal / vertical). Reflected stone and moon-flowers form solid walkways.",
	"yin_yang": "Stand on a Yin-Yang threshold and press Q to invert solid walls and walkable paths.",
	"leaf_blind": "Sunlight manifests golden Sun Bridges; leaf shadows erase Mountain Walls. Press Q to shift the sun east/west.",
	"winding_path": "Place pylons to weave curved Bezier bridges. Press Q to flip the arc around scholar rocks.",
	"tide_stones": "Press Q to switch High Tide (rafts float) and Low Tide (reefs emerge). Carry the Tide Pier to relay across.",
	"split_unite": "Press Q to split into a mirrored Echo. Place censers on both pressure plates to permanently open the north gate.",
	"wormhole_fold": "Press Space to anchor the Sun Ring, press Q to cast the Moon Ring and warp across astral chasms.",
	"grand_synthesis": "Combine Compass, Square, and Celestial Mirror. Press Q to toggle 0° Vertical Mirror and 45° Horizontal Mirror.",
}

const _RULE_JA: Dictionary = {
	"fang_yuan": "実石の上でのみ回収可能。Qで正方0°（斜め最長）と斜菱45°（縦横最長）を切替。",
	"well_sky": "井戸の内側で陶壁が消え、外側で青壁が開く。Qで視野の広狭を切替。",
	"mirror_moon": "Qで鏡軸（横／縦）を切替。水面の倒影が実体の橋となる。",
	"yin_yang": "陰陽転枢の上でQを押し、壁と通路の虚実を反転せよ。",
	"leaf_blind": "陽光が金陽橋を築き、葉影が山壁を消す。Qで太陽を東西切替。",
	"winding_path": "転枢を置いて曲径を繋ぐ。Qで弧の向きを反転し太湖石を迂回せよ。",
	"tide_stones": "Qで満潮（浮筏）と干潮（暗礁）を切替。潮汐石墩で中継せよ。",
	"split_unite": "Qで分身・合一。香炉を両側の機括に置いて北門を恒久開放せよ。",
	"wormhole_fold": "Spaceで陽環を設置、Qで月環を投射・転移し星海を越えよ。",
	"grand_synthesis": "規矩と天鏡の合流。Qで0°縦鏡と45°横鏡を同時切替。",
}

const _RULE_ZH_CN: Dictionary = {
	"fang_yuan": "立于实石方能收器；按 Q 切正方 0°（斜向最长）与斜菱 45°（正向最长）。",
	"well_sky": "井口内融陶壁、井口外融青壁；按 Q 缩扩井口视野。",
	"mirror_moon": "按 Q 切换水平／垂直镜轴，水中倒影化虚为桥。",
	"yin_yang": "踏于阴阳转枢按 Q 翻转虚实，墙地互换。",
	"leaf_blind": "阳光显化金阳桥，叶影消隐泰山岩；按 Q 切换东西日位。",
	"winding_path": "放置转枢织出弧形曲径；按 Q 反转弯弧绕开太湖奇岩。",
	"tide_stones": "按 Q 切换涨潮（浮筏）与退潮（礁石），携石墩接力渡水。",
	"split_unite": "按 Q 分身与合一；以香炉压住双机括永久开启北门。",
	"wormhole_fold": "按 Space 定阳环、按 Q 投月环并折跃，绕过星障触星枢。",
	"grand_synthesis": "规矩与天镜合流；按 Q 切换 0° 竖天镜与 45° 横天镜。",
}

const _HINTS_EN: Dictionary = {
	"fang_yuan": [
		"You can only pick up tools while standing on solid stone. Gather both the Compass and Square before bridging the wider gap.",
		"Square 0° reaches farthest diagonally; pressing Q for Diamond 45° reaches farthest straight north/south.",
		"Relay Compass and Square across each island, reclaim both from solid stone, and place both on the north altar with Square rotated 45°."
	],
	"well_sky": [
		"Pick up the Well Orb first and watch which wall color responds to the well's aura.",
		"Terracotta walls vanish INSIDE the well rim; Indigo walls vanish OUTSIDE the well rim.",
		"Carry the Well Orb across the terracotta wall, then drop it far enough south (with narrow rim) so the indigo wall stays outside the circle."
	],
	"mirror_moon": [
		"Drop the Moon Flower near the shoreline to project a walkable reflection across the water.",
		"Press Q to switch between horizontal and vertical reflection axes and dodge mirrored ink pillars.",
		"Position the Moon Flower so its real square and reflected square chain across the islands to the north altar."
	],
	"yin_yang": [
		"Step onto the glowing Yin-Yang threshold and press Q to swap solid walls and walkable voids.",
		"The Yin-Yang tile carves a permanent pocket of opposite polarity where you drop it.",
		"Use the threshold to enter the void corridor, carve a safe stepping doorway if needed, then flip back at the northern threshold."
	],
	"leaf_blind": [
		"Observe the dual edge: sunlight sustains golden Sun Bridges, while leaf shadow erases Mountain Walls.",
		"Press Q to switch the sun between east and west so your leaf shadow avoids extinguishing the bridge you need.",
		"Cross the sunlit bridge first, then place the leaf and angle the sun to cast shadow over the northern mountain wall."
	],
	"winding_path": [
		"Pylons within range automatically connect with a curved Bezier walkway.",
		"Press Q to invert the bend direction whenever a scholar rock blocks the path.",
		"Step onto the curve curving away from the south rock, reach the center island, then press Q to bend around the north rock."
	],
	"tide_stones": [
		"Press Q to alternate between Low Tide (reefs emerge) and High Tide (wooden rafts float).",
		"Stand on the overlapping safe zone—or drop your Tide Pier—before switching tides.",
		"Toggle Low Tide -> cross south reef -> toggle High Tide onto raft -> toggle Low Tide to reach the north shore."
	],
	"split_unite": [
		"Press Q to split into a horizontally mirrored Echo; both bodies move together.",
		"Pressure plates only latch the north gate permanently when weighted by censers.",
		"Carry each censer onto its matching pressure plate (using Split/Unite around dividers and inner gates) to lock the north gate open."
	],
	"wormhole_fold": [
		"Press Space to place the Sun Ring, face an open island, and press Q to cast the Moon Ring and warp.",
		"Astral blockers intercept Moon Ring casts—move to an unobstructed angle first.",
		"Warp to the middle island, step on the Star Switch to drop the northern astral barrier, then recast the Moon Ring onto the north altar."
	],
	"grand_synthesis": [
		"Press Q to rotate the Square 45° AND switch the Celestial Mirror between vertical and horizontal axes simultaneously.",
		"Reflected Compass circles dissolve terracotta walls and can unlock the altar from afar.",
		"Align Compass and Square using mirror reflections to bridge to the north altar, then overlap both on the goal with Q at 45°."
	],
}

const _HINTS_JA: Dictionary = {
	"fang_yuan": [
		"実石の上に立つ時のみ器物を回収できます。まず規と矩の両方を手元に集めましょう。",
		"0°正方は斜め方向、Qで切替える45°斜菱は南北方向へ最も遠く届きます。",
		"中継島ごとに規と矩をリレーして北壇へ運び、両方と45°回転を重ねて開門しましょう。"
	],
	"well_sky": [
		"まず玉枢を拾い、井戸の縁に反応する壁の色を確認しましょう。",
		"陶壁は井戸の内側で消え、青壁は井戸の外側で開きます。",
		"玉枢を携えて陶壁を越えた後、青壁が円の外に出る位置へ玉枢を置いて北壇へ進みましょう。"
	],
	"mirror_moon": [
		"月石を岸辺に置くと、水面の反対側に歩ける倒影が現れます。",
		"Qで横鏡と縦鏡を切替え、墨柱の倒影を避けて道を作りましょう。",
		"実像と倒影が中継島と北岸を繋ぐ位置に月石を配置して渡りましょう。"
	],
	"yin_yang": [
		"陰陽転枢の上でQを押すと、壁と通路が反転します。",
		"陰陽石を置いた周囲は反対の属性に固定され、安全な足場や通路になります。",
		"南の転枢で無域へ反転して北上し、北の転枢で有相に戻して祭壇へ向かいましょう。"
	],
	"leaf_blind": [
		"陽光は金陽橋を実体化させ、葉影は山壁を消し去ります。",
		"Qで太陽の東西を切替え、必要な金陽橋に影が落ちないよう調整しましょう。",
		"まず陽光で金陽橋を渡り、中台で葉と太陽を合わせて北の山壁を影で消しましょう。"
	],
	"winding_path": [
		"一定距離内の転枢同士が自動で弧状の曲径を結びます。",
		"太湖石に遮られたらQで弧の曲がる向きを反転させましょう。",
		"南の岩を避ける弧で中島へ渡り、Qで反転して北の岩を迂回しましょう。"
	],
	"tide_stones": [
		"Qで干潮（暗礁が出現）と満潮（浮筏が出現）を切替えます。",
		"潮を切替える前に重なり領域か潮汐石墩の上に立ちましょう。",
		"干潮で南礁へ→満潮で浮筏へ→干潮で北岸へ順番に渡りましょう。"
	],
	"split_unite": [
		"Qで左右対称の分身を生み出し、同時に移動できます。",
		"北門を恒久的に開くには、香炉を両側の機括に置く必要があります。",
		"左右の香炉をそれぞれの機括に運んで北門を開放し、北壇へ進みましょう。"
	],
	"wormhole_fold": [
		"Spaceで陽環を置き、開けた方向を向いてQで月環を投射・転移します。",
		"星障は月環の射線を遮るため、遮蔽物のない角度から投射しましょう。",
		"中島へ転移して星枢を踏み星障を解除した後、北壇へ月環を再投射して転移しましょう。"
	],
	"grand_synthesis": [
		"Qで曲尺の45°回転と同時に天鏡の縦横軸が切替わります。",
		"鏡像の円規も陶壁を融かし、遠隔から祭壇の条件を満たせます。",
		"天鏡の倒影を活用して北壇へ渡り、規と45°矩を祭壇で合璧させましょう。"
	],
}

const _HINTS_ZH_CN: Dictionary = {
	"fang_yuan": [
		"立于实石方能收回远器，先集齐圆规与曲尺再渡宽壑。",
		"曲尺 0° 正方斜跨最长，按 Q 转 45° 斜菱后南北直跨最远。",
		"借圆规与曲尺接力登中继岛并收回双器，最后同置北坛并转 45° 合璧开桥。"
	],
	"well_sky": [
		"先拾起玉枢，观察陶壁与青壁对井圈范围的不同反应。",
		"陶壁须在井圈内消融，青壁须留在井圈外开启。",
		"携玉枢穿过陶壁后，将其放于青壁外侧足够远处即可直抵北坛。"
	],
	"mirror_moon": [
		"于水岸放置月石，利用镜面在水域另一侧映出可行通道。",
		"按 Q 切换水平与垂直镜轴，避开墨柱倒影阻挡。",
		"调整月石位置让实像与倒影串联中继岛与北岸祭坛。"
	],
	"yin_yang": [
		"踏上阴阳转枢按 Q 即可翻转有相与无域的墙地关系。",
		"阴阳石落处可凿出固定反相通口。",
		"由南转枢切无域北行，至北转枢切回有相即可登坛。"
	],
	"leaf_blind": [
		"阳光维持金阳桥实体，青叶阴影则能消隐泰山岩壁。",
		"按 Q 切换东西日位，避免叶影同时熄灭脚下所需的金阳桥。",
		"先借阳光渡过金阳桥，再于中台置叶并调日位遮隐北侧山岩。"
	],
	"winding_path": [
		"距离内的转枢会自动织出弧形曲径。",
		"遇太湖奇岩阻挡时按 Q 反转弯弧方向即可绕行。",
		"沿避开南岩的弧线登中台，再按 Q 反弧绕开北岩直抵北坛。"
	],
	"tide_stones": [
		"按 Q 切换退潮（暗礁显现）与涨潮（浮筏可行）。",
		"切换潮汐前请先立于交会区或潮汐石墩上。",
		"退潮踏南礁 -> 涨潮登浮筏 -> 退潮渡北礁即可通关。"
	],
	"split_unite": [
		"按 Q 可生成左右对称分身并同步移动。",
		"须以香炉压住左右双机括方可永久开启北门。",
		"将两座香炉分别安放至左右机括锁开北门，再北行登坛。"
	],
	"wormhole_fold": [
		"按 Space 定阳环，面向无遮挡岛屿按 Q 投月环并折跃。",
		"星障会阻挡月环射线，须先移至侧翼空旷角度投射。",
		"折跃至中岛触发星枢解除星闸，再朝北坛重投月环折跃通关。"
	],
	"grand_synthesis": [
		"按 Q 同步切换曲尺 45° 与天镜横竖轴。",
		"天镜倒映之圆规亦可融化陶壁并远程共鸣祭坛。",
		"借天镜倒影接力登北坛，再令圆规与 45° 曲尺同覆祭坛开启云顶长桥。"
	],
}
