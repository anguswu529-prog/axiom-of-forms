class_name LocHints
extends RefCounted
## 全二十境四語系法則摘要（rule_short）與三階漸進點撥（hints）在地化模組
## 確保切換 English / 日本語 / 简体中文 時，左上法則與 H 鍵三階提示皆為 100% 目標語言、零繁中殘留。


static func get_rule_short(cid: int, mode: String, dual_law: String, fallback: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW":
		return fallback
	var table: Dictionary = _RULE_EN if loc == "en" else (_RULE_JA if loc == "ja" else _RULE_ZH_CN)
	var base: String = str(table.get(mode, fallback))
	if dual_law == "well_walls":
		var is_dual_pol := cid in [33, 36, 37, 43, 46, 47]
		if loc == "en":
			base += " + Dual-Polarity Well: Drop the Well Orb mid-way to melt terracotta while leaving the northern indigo wall outside." if is_dual_pol else " + Dual Law: Carry the Well Orb to dissolve terracotta walls."
		elif loc == "ja":
			base += " ＋双極井壁：中盤で玉枢を置き、陶壁を融かしつつ北の青壁を円外に保て。" if is_dual_pol else " ＋二法複合：玉枢を携えて陶壁を融かせ。"
		else:
			base += " ＋双极井壁：于中途卸下玉枢融化陶壁，并令北侧青壁留在井圈之外。" if is_dual_pol else " ＋双法耦合：携玉枢同行以融化陶壁。"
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
	var table: Dictionary = _HINTS_EN if loc == "en" else (_HINTS_JA if loc == "ja" else _HINTS_ZH_CN)
	var arr: Array = table.get(mode, [])
	if stage_idx >= 0 and stage_idx < arr.size():
		var txt := str(arr[stage_idx])
		if stage_idx == 2 and dual_law == "well_walls":
			var is_dual_pol_h := cid in [33, 36, 37, 43, 46, 47]
			if loc == "en":
				txt += " Anchor the Well Orb on the middle island/raft to dissolve the terracotta gate, then proceed empty-handed through the northern indigo wall." if is_dual_pol_h else " Remember to carry the Well Orb across the bridge to dissolve the northern terracotta wall."
			elif loc == "ja":
				txt += " 中継島・浮筏に玉枢を置いて陶壁を融かし、手ぶらで北の青壁を抜けよう。" if is_dual_pol_h else " 北の陶壁を抜けるため、玉枢を忘れずに運ぶこと。"
			else:
				txt += " 于中继岛或浮筏放下玉枢融化陶壁后，空手穿过北侧青壁。" if is_dual_pol_h else " 切记将玉枢带过桥梁以融化北侧陶壁。"
		elif stage_idx == 2 and dual_law == "mirror_leaf":
			if loc == "en":
				txt += " Use the horizontal mirror shadow to erase the northern mountain wall."
			elif loc == "ja":
				txt += " 水平鏡の葉影を利用して北の山壁を消すこと。"
			else:
				txt += " 善用水平镜影遮隐北侧山岩。"
		return txt
	return fallback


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
