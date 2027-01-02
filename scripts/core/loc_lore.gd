class_name LocLore
extends RefCounted
## 四語系典籍與隱藏殘頁全文（20 座殘頁墨碑＋10 法名稱），供典籍圖鑑、殘頁橫幅與宗師試煉共用


static func get_stele_title(cid: int, fallback: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW":
		return fallback
	var tbl: Dictionary = _STELE_EN if loc == "en" else (_STELE_JA if loc == "ja" else _STELE_CN)
	if tbl.has(cid):
		return str((tbl[cid] as Dictionary).get("title", fallback))
	return fallback


static func get_stele_line(cid: int, fallback: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW":
		return fallback
	var tbl: Dictionary = _STELE_EN if loc == "en" else (_STELE_JA if loc == "ja" else _STELE_CN)
	if tbl.has(cid):
		return str((tbl[cid] as Dictionary).get("line", fallback))
	return fallback


static func get_mode_name(mode: String, fallback: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW":
		return fallback
	var tbl: Dictionary = _MODE_EN if loc == "en" else (_MODE_JA if loc == "ja" else _MODE_CN)
	return str(tbl.get(mode, fallback))


## 場內即時狀態回饋與阻擋提示四語系轉譯（不改動 SpatialRules 核心回傳，維持 100% 測試相容）
static func tr_status_msg(raw_zh: String) -> String:
	var loc := LocKit.get_locale()
	if loc == "zh_TW" or raw_zh == "":
		return raw_zh
	var is_en := (loc == "en")
	var is_ja := (loc == "ja")
	if raw_zh.find("回溯") >= 0:
		return "Stepped back one action." if is_en else ("一手戻しました。" if is_ja else "已回溯上一步操作。")
	if raw_zh.find("重做") >= 0:
		return "Redid action." if is_en else ("操作をやり直しました。" if is_ja else "已重做操作。")
	if raw_zh.find("復位") >= 0:
		return "Courtyard reset." if is_en else ("庭園を初期化しました。" if is_ja else "本境已复位。")
	if raw_zh.find("翠玉樁") >= 0:
		return "Place the pylon on solid stone, not over the void." if is_en else ("曲径柱は実体の石畳の上に置いてください。" if is_ja else "翠玉桩须扎根于实体石台，不可悬空立于云雾之上。")
	if raw_zh.find("曜光浮橋") >= 0:
		return "Shadow would extinguish the sunlit bridge beneath you. Step onto stone first." if is_en else ("足元の陽光橋が影で消えてしまいます。石畳の上から操作してください。" if is_ja else "落叶之影将熄灭脚下曜光浮桥，请先立于实体石台。")
	if raw_zh.find("轉樞台乃正負支點") >= 0:
		return "Step off the gold threshold before placing the stone." if is_en else ("金枠の転枢から少し離れて配置してください。" if is_ja else "转枢台乃正负支点，请稍离转枢再安放印石。")
	if raw_zh.find("覆及身位") >= 0 or raw_zh.find("牆壁或險境重疊") >= 0:
		return "Cannot place here—step toward open space and try again." if is_en else ("ここには配置できません。開けた場所へ移動してください。" if is_ja else "此处无法安放，请稍移步至开阔处再试。")
	if raw_zh.find("無可執取") >= 0:
		return "No artifact in reach. Move closer and press Space." if is_en else ("近くに拾える器物がありません。近づいて Space を押してください。" if is_ja else "身旁无可执取之器物，请走近后再按空格键。")
	if raw_zh.find("實體石台，方可凌空收回") >= 0 or raw_zh.find("正藉") >= 0:
		return "Stand on solid stone before picking up this artifact." if is_en else ("実体の石畳の上に立ってから拾い上げてください。" if is_ja else "须立足于实体石台，方可收回此器物。")
	if raw_zh.find("青黛天壁之內") >= 0:
		return "Move clear of the indigo wall before reclaiming the orb." if is_en else ("青壁の外へ出てから玉枢を回収してください。" if is_ja else "此刻身处青黛壁内，请先移至空地再收回玉枢。")
	if raw_zh.find("矩域邊角") >= 0:
		return "Step slightly inward before rotating the square." if is_en else ("少し内側へ寄ってから曲尺を回転してください。" if is_ja else "脚下正踏于矩域边角，请向内移步再转矩向。")
	if raw_zh.find("井口廣窄") >= 0:
		return "Move clear of walls before resizing the well." if is_en else ("壁から離れて視界を切り替えてください。" if is_ja else "此刻身位与墙壁重叠，请移至开阔处再调整井口。")
	if raw_zh.find("鏡軸後腳下") >= 0:
		return "Step onto safe stone before flipping the mirror axis." if is_en else ("安全な石畳に移動してから鏡面を切り替えてください。" if is_ja else "切换镜轴后脚下将落水或受阻，请先移至安全处。")
	if raw_zh.find("駐足鎏金陰陽轉樞") >= 0:
		return "Stand on a gold threshold to invert space." if is_en else ("金の転枢の上で Q を押すと空間が反転します。" if is_ja else "须驻足鎏金阴阳转枢之上，方能发动翻转。")
	if raw_zh.find("轉樞邊牆") >= 0:
		return "Move closer to the center of the threshold to invert." if is_en else ("転枢の中央へ寄ってから反転してください。" if is_ja else "请往转枢中央移步半尺再翻转。")
	if raw_zh.find("曲徑轉彎後") >= 0:
		return "Step onto solid stone before flipping the curve." if is_en else ("安全な石畳の上で曲径を反転してください。" if is_ja else "曲径转弯后脚下将悬空或触岩，请先踏回安全石台。")
	if raw_zh.find("潮汐起落") >= 0:
		return "Stand on dry stone or a pier before switching the tide." if is_en else ("安全な岸や石柱の上で潮汐を切り替えてください。" if is_ja else "此刻脚下将受潮汐影响，请先立于高岸或石墩。")
	if raw_zh.find("琉璃幕") >= 0 or raw_zh.find("對庭對應位置") >= 0:
		return "Step slightly away from obstacles to split your echo." if is_en else ("障害物から離れて分身してください。" if is_ja else "请稍离障碍物再唤出分影。")
	if raw_zh.find("香鼎沉重") >= 0:
		return "Drop the bronze censer before uniting across the divider." if is_en else ("香炉を置いてから合一してください。" if is_ja else "青铜香鼎沉重不可随影跨幕，请先放下香鼎再合一。")
	if raw_zh.find("阻星石屏") >= 0:
		return "Astral barrier blocks the cast. Aim around it or trigger the star switch." if is_en else ("星障に阻まれています。角度を変えるか星枢を起動してください。" if is_ja else "星路遭阻星石屏截断，请绕寻缝隙或踏启星枢。")
	if raw_zh.find("無落點浮台") >= 0:
		return "No island ahead in range. Face an island edge and press Q." if is_en else ("前方に着地点がありません。対岸を向いて Q を押してください。" if is_ja else "前方星海无落点浮台，请面朝邻近浮岛再按 Q 投环。")
	if raw_zh.find("轉軸後腳下") >= 0:
		return "Step onto solid stone before toggling the celestial mirror." if is_en else ("安全な石畳の上で天鏡を切り替えてください。" if is_ja else "转轴后脚下将化为云海，请先踏上实石再切换。")
	if raw_zh.find("潮汐切換後") >= 0:
		return "Stand on dry ground before flipping the anti-phase tide." if is_en else ("安全な足場の上で反相潮汐を切り替えてください。" if is_ja else "潮汐切换后真身或分身将落水，请先移至交会石台。")
	if raw_zh.find("反相潮汐") >= 0:
		return "Anti-phase tide flipped." if is_en else ("反相潮汐を切り替えました。" if is_ja else "反相潮汐已切换：本体与分身潮位相逆。")
	if raw_zh.find("收影歸一") >= 0:
		return "Echo reunited with your true self." if is_en else ("分身を本体へ収めました。" if is_ja else "收影归一：反相镜影已收回真身。")
	if raw_zh.find("旋動 90°") >= 0:
		return "Courtyard turntable rotated 90° clockwise." if is_en else ("中庭の石盤が時計回りに90°回転しました。" if is_ja else "中庭石盘顺时针旋动 90°。")
	if raw_zh.find("轉盤旋轉後") >= 0:
		return "Cannot rotate turntable—an obstacle blocks the turn." if is_en else ("回転後に障害物と重なるため回せません。" if is_ja else "转盘旋转后将与石墙重叠，请先移步再转。")
	if raw_zh.find("推動稜鏡石碑") >= 0:
		return "Prism monolith pushed. Its mirror reflection shifted." if is_en else ("稜鏡碑を押しました。北岸の鏡影も連動しました。" if is_ja else "已推动棱镜石碑，水中倒影随之滑移。")
	if raw_zh.find("請面向稜鏡石碑") >= 0:
		return "Face a prism monolith closely and press Space to push." if is_en else ("稜鏡碑に近づき、正面を向いて Space で押してください。" if is_ja else "请面向棱镜石碑近身按空格键推动。")
	if raw_zh.find("前方已無石台") >= 0 or raw_zh.find("墨柱阻擋") >= 0 or raw_zh.find("另一座器物阻擋") >= 0:
		return "Monolith path is blocked ahead." if is_en else ("石碑の進行方向が塞がれています。" if is_ja else "石碑前方受阻，无法继续推动。")
	if raw_zh.find("已攜起") >= 0 or raw_zh.find("已執起") >= 0:
		return "Artifact picked up. Move and press Space to place." if is_en else ("器物を拾いました。Space で配置できます。" if is_ja else "已执起器物：移动选址后按空格键即可安放。")
	if raw_zh.find("已安放") >= 0:
		return "Artifact placed." if is_en else ("器物を配置しました。" if is_ja else "已安放器物。")
	return "Action blocked—adjust your position." if is_en else ("操作できません。位置を調整してください。" if is_ja else raw_zh)


const _MODE_EN: Dictionary = {
	"fang_yuan": "Compass & Square",
	"well_sky": "Sky from the Well",
	"mirror_moon": "Mirror Moon",
	"yin_yang": "Being & Void",
	"leaf_blind": "One Leaf Blinds",
	"winding_path": "Winding Path",
	"tide_stones": "Receding Tide",
	"split_unite": "Split & Unite",
	"wormhole_fold": "Starlight Fold",
	"grand_synthesis": "Grand Synthesis",
}

const _MODE_JA: Dictionary = {
	"fang_yuan": "方円定規",
	"well_sky": "坐井観天",
	"mirror_moon": "鏡花水月",
	"yin_yang": "有無相生",
	"leaf_blind": "一葉障目",
	"winding_path": "曲径通幽",
	"tide_stones": "水落石出",
	"split_unite": "一分為二",
	"wormhole_fold": "咫尺天涯",
	"grand_synthesis": "大道至簡",
}

const _MODE_CN: Dictionary = {
	"fang_yuan": "方圆定规",
	"well_sky": "坐井观天",
	"mirror_moon": "镜花水月",
	"yin_yang": "有无相生",
	"leaf_blind": "一叶障目",
	"winding_path": "曲径通幽",
	"tide_stones": "水落石出",
	"split_unite": "一分为二",
	"wormhole_fold": "咫尺天涯",
	"grand_synthesis": "大道至简",
}

const _STELE_EN: Dictionary = {
	1: {"title": "Page I · Beyond Form", "line": "No compass can trace the heart; step beyond the line to see the sea of clouds."},
	2: {"title": "Page II · Beyond the Rim", "line": "No well is narrow enough to cage one who still looks up at the sky."},
	3: {"title": "Page III · Heart of Water", "line": "Pause on the mirrored shore and look back—illusion and reality share one source."},
	4: {"title": "Page IV · Cornerless", "line": "What seemed a dead wall becomes a quiet chamber the moment space inverts."},
	5: {"title": "Page V · Through the Leaf", "line": "When mountains bar your sight, borrow a single slant of afternoon sun."},
	6: {"title": "Page VI · Bamboo Bend", "line": "Straight roads strike stubborn rock; only a curve meets the mountain breeze."},
	7: {"title": "Page VII · Tide's Tidings", "line": "Stones bared at low tide always carry words written beneath the water."},
	8: {"title": "Page VIII · Facing Shadow", "line": "Crossing the chasm reveals that the lantern on the far shore was lit by yourself."},
	9: {"title": "Page IX · Starlight Shoal", "line": "Leave one ring of remembrance behind, and no distant isle is ever a trap."},
	10: {"title": "Page X · One Return", "line": "The ten pages were never lost—they were written into every step you walked."},
	11: {"title": "Page XI · Mirror Well", "line": "Even trapped on the south bank, the well's reflection opens the northern seal."},
	12: {"title": "Page XII · Void Twin", "line": "Where solid walls halt your footsteps, your shadow walks unhindered."},
	13: {"title": "Page XIII · Anchored Raft", "line": "A heavy bronze censer keeps a single raft afloat against the receding sea."},
	14: {"title": "Page XIV · Living Arcs", "line": "Dormant jade pylons awaken only when bathed in the well's radiant rim."},
	15: {"title": "Page XV · Borrowed Sun", "line": "Carry southern daylight through a folded star ring to kindle the dark bridge."},
	16: {"title": "Page XVI · Inverted Peak", "line": "Without a single leaf, one stamp of Taiji turns stubborn stone into a bridge."},
	17: {"title": "Page XVII · Turning Court", "line": "Stand at the pivot and turn the world ninety degrees beneath your feet."},
	18: {"title": "Page XVIII · Counter Tide", "line": "When your water rises, your echo's tide ebbs—step in rhythm across both shores."},
	19: {"title": "Page XIX · Prism Monolith", "line": "Push the heavy stele south; its reflection quietly unlocks the northern gate."},
	20: {"title": "Page XX · Symphony", "line": "Turntable, mirror, compass, and square converge into one quiet harmony."},
	21: {"title": "Page XXI · Twin Mirror", "line": "Refract the well across the eastern isle; distance yields to clear water."},
	22: {"title": "Page XXII · Shadow Maze", "line": "Weave real and void bodies past staggered pillars until both plates sing."},
	23: {"title": "Page XXIII · Tide Relay", "line": "Anchor the middle raft with bronze, then bridge the last chasm with stone."},
	24: {"title": "Page XXIV · Star Pylons", "line": "Three scholar rocks cannot bar a path that bends with the moving well."},
	25: {"title": "Page XXV · Dark Canopy", "line": "Step west to catch the slant of sun and pour it across the hidden northern span."},
	26: {"title": "Page XXVI · Twin Peaks", "line": "Invert the southern ridge with Taiji, then veil the northern peak with a leaf."},
	27: {"title": "Page XXVII · Four-Way Keep", "line": "Three turns of the walled disc open a passage where only stone stood."},
	28: {"title": "Page XXVIII · Threefold Tide", "line": "Flip the counter-tides twice in unison to step onto both distant plates."},
	29: {"title": "Page XXIX · Dual Prisms", "line": "Steer two monoliths around twin ink pillars until both reflections lock."},
	30: {"title": "Page XXX · Grand Synthesis", "line": "Thirty realms complete; the summit pavilion shines forever above the clouds."},
}

const _STELE_JA: Dictionary = {
	1: {"title": "初境《方外》", "line": "コンパスに心は描けない。線の外へ踏み出して初めて雲海が見える。"},
	2: {"title": "弐境《天外》", "line": "どれほど狭い井戸でも、空を仰ぐ者を閉じ込めることはできない。"},
	3: {"title": "参境《水心》", "line": "鏡海の彼岸で振り返れば、虚と実は同じ源から生まれていた。"},
	4: {"title": "肆境《無隅》", "line": "行き止まりの壁と思えた場所が、反転すれば静かな一室になる。"},
	5: {"title": "伍境《葉隙》", "line": "連なる山が視界を塞ぐとき、斜陽のひと筋を借りればよい。"},
	6: {"title": "陸境《幽篁》", "line": "真っ直ぐな道は頑石に阻まれる。曲がる心こそが清風に出会う。"},
	7: {"title": "柒境《潮信》", "line": "干潮に現れる青石は、いつも水底の言葉を秘めている。"},
	8: {"title": "捌境《対影》", "line": "雲の壑を越えて気づく。対岸の灯火は自分が灯していたのだと。"},
	9: {"title": "玖境《星渚》", "line": "帰りの一環を残しておけば、どれほど遠い孤島も恐れずに渡れる。"},
	10: {"title": "拾境《帰一》", "line": "十頁の手記は失われてなどいなかった。歩んだ道そのものに記されていた。"},
	11: {"title": "続境《鏡井》", "line": "南岸に留まる玉枢も、水鏡の反射で北の陶壁を融かす。"},
	12: {"title": "続境《反影》", "line": "実体の壁に阻まれても、無域を歩む分身には道が見える。"},
	13: {"title": "続境《鎮筏》", "line": "青銅の香鼎が浮筏を鎮めれば、干潮にも沈まず橋となる。"},
	14: {"title": "続境《通電》", "line": "眠る玉柱は、井環の光を浴びた瞬間に弧橋を織り成す。"},
	15: {"title": "続境《穿陽》", "line": "南庭の陽光を月環へ導けば、暗穹の金橋が再び灯る。"},
	16: {"title": "続境《改日》", "line": "葉なき庭でも、太極の一印が頑岩を青玉の橋へ反転する。"},
	17: {"title": "続境《旋庭》", "line": "中枢に立ち九十度回せば、孤立した石庭が北門へ繋がる。"},
	18: {"title": "続境《反汐》", "line": "本体が満潮を渡るとき、分身は干潮の暗礁を歩み進める。"},
	19: {"title": "続境《推碑》", "line": "南岸の稜鏡碑を押し動かせば、北岸の鏡影が玉鎖を解く。"},
	20: {"title": "続境《交響》", "line": "転盤・天鏡・方円が響き合い、万象が一つの道へ帰す。"},
	21: {"title": "天機《双鏡》", "line": "東島越しに虚井を映せば、隔たりは澄んだ水面に溶ける。"},
	22: {"title": "天機《玄廊》", "line": "石柱を縫う本体と無影が歩調を合わせ、北の関を開く。"},
	23: {"title": "天機《双筏》", "line": "香鼎で中筏を鎮め、石墩で北の深淵を継いで岸へ至る。"},
	24: {"title": "天機《星橋》", "line": "三つの奇岩も、玉枢の井環と共に曲がる道は阻めない。"},
	25: {"title": "天機《暗穹》", "line": "西の陽だまりから月環を投じ、隠れた北橋へ光を注ぐ。"},
	26: {"title": "天機《双峰》", "line": "南峰は太極石で反転し、北峰は一葉の影で静かに越える。"},
	27: {"title": "天機《旋宮》", "line": "壁を備えた石盤を三度転じ、道なき北壇へ扉を開く。"},
	28: {"title": "天機《反汐》", "line": "逆位相の潮を二度切り替え、本体と分身で双盤を鎮める。"},
	29: {"title": "天機《双碑》", "line": "二本の墨柱をかわして双碑を押し、北岸の鏡陣を完成せよ。"},
	30: {"title": "大終《大円満》", "line": "三十境ここに極まり、雲頂の書閣は永遠に灯り続ける。"},
}

const _STELE_CN: Dictionary = {
	1: {"title": "初境《方外》", "line": "圆规画不出心之所向，走出线外才看见云海。"},
	2: {"title": "贰境《天外》", "line": "井口再窄，也关不住抬头看云的人。"},
	3: {"title": "参境《水心》", "line": "停在镜海彼岸回望，原来虚实本为同源。"},
	4: {"title": "肆境《无隅》", "line": "以为是死墙的地方，翻转之后竟是一方静室。"},
	5: {"title": "伍境《叶隙》", "line": "重山挡住视线时，只需借斜阳漏下一线光。"},
	6: {"title": "陆境《幽篁》", "line": "直路总撞上顽石，愿意转弯才遇见清风。"},
	7: {"title": "柒境《潮信》", "line": "退潮时露出的青石，总藏着水底留下的字。"},
	8: {"title": "捌境《对影》", "line": "跨过云壑才明白，对岸的灯火原是自己点亮的。"},
	9: {"title": "玖境《星渚》", "line": "星海辽阔，留一环念想，便不怕走入绝屿。"},
	10: {"title": "拾境《归一》", "line": "原来十页手札从未遗失，它们一直写在走过的路里。"},
	11: {"title": "续境《镜井》", "line": "玉枢虽留南岸，水中折射的虚井却能融开北墙。"},
	12: {"title": "续境《反影》", "line": "实墙挡住真身之时，无域中的分身正阔步前行。"},
	13: {"title": "续境《镇筏》", "line": "青铜香鼎沉稳镇筏，潮落之时浮筏依然不沉。"},
	14: {"title": "续境《通电》", "line": "沉睡的玉柱唯有落入井环光域，才织出弧形曲径。"},
	15: {"title": "续境《穿阳》", "line": "引南庭日光穿过月环，便能点亮暗穹下的金阳桥。"},
	16: {"title": "续境《改日》", "line": "无叶可借之时，一枚太极石亦能将山障反转为玉桥。"},
	17: {"title": "续境《旋庭》", "line": "立于中枢轻转九十度，孤悬的石庭便接通北门。"},
	18: {"title": "续境《反汐》", "line": "本体涨潮渡筏之时，分身正踏退潮礁石同步前行。"},
	19: {"title": "续境《推碑》", "line": "推动南岸棱镜石碑，北岸水镜倒影随之镇开玉锁。"},
	20: {"title": "续境《交响》", "line": "转盘、天镜与方圆同鸣，万象终归一路。"},
	21: {"title": "天机《双镜》", "line": "借东屿折光映出虚井，隔水之墙亦随之消融。"},
	22: {"title": "天机《玄廊》", "line": "真身与无影绕过错落石柱，齐踏双盘开启北关。"},
	23: {"title": "天机《双筏》", "line": "香鼎镇中筏，石墩补北隙，逆潮亦成通途。"},
	24: {"title": "天机《星桥》", "line": "三座奇岩挡不住随玉枢井环而弯转的星阵曲桥。"},
	25: {"title": "天机《暗穹》", "line": "步入西翼采撷日光，借星门照亮错位的北侧金桥。"},
	26: {"title": "天机《双峰》", "line": "太极石反转南峰成桥，银杏青叶隐去北峰顽岩。"},
	27: {"title": "天机《旋宫》", "line": "连转旋壁石盘二百七十度，无路之处顿开天门。"},
	28: {"title": "天机《反汐》", "line": "三段反相潮汐两度切拍，双影同落北侧双盘。"},
	29: {"title": "天机《双碑》", "line": "绕过双墨柱推齐双棱镜碑，北岸双镜齐开玉闸。"},
	30: {"title": "大终《大圆满》", "line": "三十境风雨走尽，云顶书阁自此为你常明。"},
}
