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
	11: {"title": "Page XI · Bent Square", "line": "The shortest line is rarely the one that crosses life's deepest chasm."},
	12: {"title": "Page XII · Well Curb", "line": "When your horizon expands and contracts at will, high walls become mere ink lines."},
	13: {"title": "Page XIII · Twin Reflections", "line": "Water never lies; it faithfully mirrors exactly where you choose to stand."},
	14: {"title": "Page XIV · Carved Void", "line": "A vessel is useful precisely because of the emptiness held within."},
	15: {"title": "Page XV · Sunlit Mist", "line": "The same autumn leaf can erase a mountain—or sever the bridge behind you."},
	16: {"title": "Page XVI · Winding Cloister", "line": "Meet an obstinate boulder by bending your path, and a new vista opens."},
	17: {"title": "Page XVII · Ebb & Flow", "line": "Tides keep their promise; those who wait and borrow momentum reach shore first."},
	18: {"title": "Page XVIII · Unison", "line": "Only when your true self and mirrored echo move in cadence does the gate yield."},
	19: {"title": "Page XIX · Astral Ford", "line": "No sea of stars is too wide once you find the right angle of departure."},
	20: {"title": "Page XX · Apex of Forms", "line": "Having walked all twenty realms, you see every law springs from one quiet source."},
	21: {"title": "Page XXI · Layered Square", "line": "Stack rule upon rule and a staircase appears where no road stood."},
	22: {"title": "Page XXII · Three Gates", "line": "Narrow your gaze to pass the near wall; widen it to break the far one."},
	23: {"title": "Page XXIII · Twin Reflection", "line": "A reflection looks fleeting until your foot proves it solid."},
	24: {"title": "Page XXIV · Offset Pivots", "line": "Being and void hold no fixed border; one turn opens the hall."},
	25: {"title": "Page XXV · Twin Leaf Shadows", "line": "A single leaf mirrored in mind can veil two distant peaks."},
	26: {"title": "Page XXVI · Winding Waters", "line": "Water bends around stone; a wise traveler bends before force."},
	27: {"title": "Page XXVII · Double Crossing", "line": "Follow the tide for ease; cross against it to know your craft."},
	28: {"title": "Page XXVIII · Hidden Sluice", "line": "Divided by stone yet moving as one, two echoes unlock the sky."},
	29: {"title": "Page XXIX · Astral Gleam", "line": "Star wards only halt those who refuse to turn their gaze."},
	30: {"title": "Page XXX · Grand Void", "line": "Thirty realms behind you, the summit pavilion shines forever."},
	31: {"title": "Page XXXI · Folded Wall", "line": "Rule and circle know no fixed form; walls shift with perception."},
	32: {"title": "Page XXXII · Four Tides", "line": "Gather your sight first, then release it across four seas."},
	33: {"title": "Page XXXIII · Eastern Mirror", "line": "One blossom on the eastern isle mirrors a path across the west."},
	34: {"title": "Page XXXIV · Reversed Axis", "line": "Forward and reverse both open a gate where the stone rests."},
	35: {"title": "Page XXXV · Clear Shadow", "line": "A still mind mirrors one leaf wide enough to veil twin peaks."},
	36: {"title": "Page XXXVI · Winding Surge", "line": "To bend is not to stray; it is to honor the shape of stone."},
	37: {"title": "Page XXXVII · Eastern Tide", "line": "Each tide keeps its hour; two tools turn sea into road."},
	38: {"title": "Page XXXVIII · Western Gate", "line": "Divide to cross the border; unite to open the hall."},
	39: {"title": "Page XXXIX · Twin Screens", "line": "High star screens only reveal the wider galaxy beyond them."},
	40: {"title": "Page XL · Great Way", "line": "After forty realms, you find compass and square dwell within."},
	41: {"title": "Page XLI · Heaven's Square", "line": "Once the measure is set, heaven and earth unfold in an inch."},
	42: {"title": "Page XLII · Three Ramparts", "line": "Measured restraint and openness break every triple wall."},
	43: {"title": "Page XLIII · Serene Lake", "line": "A clear mirror turns every compass point into a bridge."},
	44: {"title": "Page XLIV · Twin Balance", "line": "Being and void stay in balance wherever the stone settles."},
	45: {"title": "Page XLV · Autumn Leaf", "line": "A single leaf casts twin shadows across peaks beyond peaks."},
	46: {"title": "Page XLVI · Bending Stream", "line": "Winding waters never cease until they meet the cloud sea."},
	47: {"title": "Page XLVII · Vast Deep", "line": "Even the widest ocean yields to tide and well in harmony."},
	48: {"title": "Page XLVIII · Twin Covenant", "line": "True self and shadow in accord leave no wall uncrossed."},
	49: {"title": "Page XLIX · Astral Vault", "line": "Look up at the vault; ten thousand miles are one ring apart."},
	50: {"title": "Page L · Grandmaster", "line": "Fifty realms walked; you have become a living realm of forms."},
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
	11: {"title": "続境《折矩》", "line": "最短の直線が、人生の深い谷を越えられるとは限らない。"},
	12: {"title": "続境《井瀾》", "line": "視界を自在に広げ絞れるなら、高壁もただの墨線に過ぎない。"},
	13: {"title": "続境《双影》", "line": "水面は嘘をつかない。ただ、あなたが立つ場所を忠実に映すだけ。"},
	14: {"title": "続境《鑿空》", "line": "器の用は、その内にある「無」にこそ宿っている。"},
	15: {"title": "続境《晴嵐》", "line": "同じひとひらの葉が、山を隠すことも、橋を断つこともある。"},
	16: {"title": "続境《回廊》", "line": "道を塞ぐ岩に出会ったら、身を屈めて曲がれば新しい景色が拓ける。"},
	17: {"title": "続境《潮信》", "line": "潮には時がある。待ち、勢いを借りる者が最も早く岸へ着く。"},
	18: {"title": "続境《同心》", "line": "真の自分と鏡の影、歩調が揃って初めて門は開かれる。"},
	19: {"title": "続境《星津》", "line": "どれほど遠い星海も、正しい角度を見つければ一歩の距離。"},
	20: {"title": "終境《帰一》", "line": "二十境の山河を歩み尽くし、万法がひとつの源に帰すると知る。"},
	21: {"title": "天機《畳矩》", "line": "規矩を重ねれば、道なき場所にも天階が現れる。"},
	22: {"title": "天機《三関》", "line": "視界を絞れば近き檻を越え、広げれば遠き壁を破る。"},
	23: {"title": "天機《重映》", "line": "鏡の影は儚く見えても、踏みしめれば確かな道となる。"},
	24: {"title": "天機《錯枢》", "line": "有無に定まった境はない。一念の反転が道を開く。"},
	25: {"title": "天機《双影》", "line": "一片の葉も心鏡に映せば、重なる峰を覆い尽くす。"},
	26: {"title": "天機《曲水》", "line": "水は石に逢えば曲がり、人は障りに逢えば想いを巡らす。"},
	27: {"title": "天機《双渡》", "line": "潮に従えば軽やかに、潮に逆らえば己の技を知る。"},
	28: {"title": "天機《玄閘》", "line": "壁を隔てても歩調が揃えば、それこそが破局の鍵。"},
	29: {"title": "天機《星曜》", "line": "星障は直進しか知らぬ者を阻み、転じる目を持つ者を阻まない。"},
	30: {"title": "大終《太虚》", "line": "三十境の風雨を越え、雲頂の書閣は永遠に灯り続ける。"},
	31: {"title": "太虚《折壁》", "line": "方円に定形はなく、壁もまた心界に従って消長する。"},
	32: {"title": "太虚《四瀾》", "line": "瀾を観る者はまず目を収め、しかる後に四海へ放つ。"},
	33: {"title": "太虚《東映》", "line": "東嶼の一輪が縦鏡に転じ、遥かな西津へ橋を架ける。"},
	34: {"title": "太虚《反枢》", "line": "正も反も道となる。要は石を置く場所にある。"},
	35: {"title": "太虚《晴影》", "line": "心が明鏡ならば、一葉にして双峰を消し去る。"},
	36: {"title": "太虚《曲瀾》", "line": "曲がることは遠回りではなく、山石の勢いに従うこと。"},
	37: {"title": "太虚《東潮》", "line": "潮の満ち引きには時があり、双器を継げば道となる。"},
	38: {"title": "太虚《西閘》", "line": "一を二に分けて界を越え、二を一に合わせて門を破る。"},
	39: {"title": "太虚《双屏》", "line": "星屏がいかに高くとも、巡る者の目には星河が映る。"},
	40: {"title": "円満《大道》", "line": "四十境を歩み尽くし、方円が己の心にあると知る。"},
	41: {"title": "乾坤《折矩》", "line": "規矩が定まれば、乾坤は方寸のうちに広がる。"},
	42: {"title": "乾坤《三壁》", "line": "収放に節度あれば、三重の壁も道心を阻めない。"},
	43: {"title": "乾坤《水鏡》", "line": "鏡心が澄めば、東西南北ことごとく橋となる。"},
	44: {"title": "乾坤《双枢》", "line": "有無が釣り合うとき、石の落ちる所が天門となる。"},
	45: {"title": "乾坤《鏡葉》", "line": "一葉に秋を知り、双影に山外の山を見る。"},
	46: {"title": "乾坤《曲水》", "line": "曲水は巡り続けて止まず、ついに雲海へ帰す。"},
	47: {"title": "乾坤《滄溟》", "line": "滄溟いかに広くとも、潮信と玉枢があれば渡れる。"},
	48: {"title": "乾坤《双契》", "line": "真と影が契りを結べば、越えられぬ壁はない。"},
	49: {"title": "乾坤《星穹》", "line": "星穹を仰げば、万里の隔たりも一環のうちにある。"},
	50: {"title": "終巻《大宗師》", "line": "五十境を歩み終え、あなた自身がひとつの文境となる。"},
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
	11: {"title": "续境《折矩》", "line": "直线最短，却未必能越过人生的深壑。"},
	12: {"title": "续境《井澜》", "line": "眼界收放自如，高墙便只是画中线条。"},
	13: {"title": "续境《双影》", "line": "水面从不说谎，它只忠实映出你站的位置。"},
	14: {"title": "续境《凿空》", "line": "器物之所以有用，正在于其中空无一物。"},
	15: {"title": "续境《晴岚》", "line": "同一片叶子，既能遮山，也能断桥。"},
	16: {"title": "续境《回廊》", "line": "遇到挡路之石，弯个身便走出新风景。"},
	17: {"title": "续境《潮信》", "line": "潮水有期，懂得等待与借势的人最先靠岸。"},
	18: {"title": "续境《同心》", "line": "真正的自己与镜中倒影，步调一致方能破门。"},
	19: {"title": "续境《星津》", "line": "再遥远的星海，只要找对角度便是一步之遥。"},
	20: {"title": "终境《归一》", "line": "二十境山河走尽，方知万法原本同源。"},
	21: {"title": "天机《叠矩》", "line": "规矩层层相叠，方能在无路之处筑出天阶。"},
	22: {"title": "天机《三关》", "line": "收眼界能过近槛，放眼界能破远墙。"},
	23: {"title": "天机《重映》", "line": "镜中影像看似虚幻，踏实之后便是通途。"},
	24: {"title": "天机《错枢》", "line": "有无本无定界，一念翻转便是豁然开朗。"},
	25: {"title": "天机《双影》", "line": "一叶之微，映于心镜便足以覆盖重峦。"},
	26: {"title": "天机《曲水》", "line": "水逢石而转，人遇碍而思变。"},
	27: {"title": "天机《双渡》", "line": "顺潮者省力，逆潮者见心。"},
	28: {"title": "天机《玄闸》", "line": "隔墙相望却步调如一，便是破局之钥。"},
	29: {"title": "天机《星曜》", "line": "星障只挡盲目直行之人，不挡懂得转身之眼。"},
	30: {"title": "大终《太虚》", "line": "三十境风雨走尽，云顶书阁自此为你常明。"},
	31: {"title": "太虚《折壁》", "line": "方圆不拘常形，墙壁亦随心界消长。"},
	32: {"title": "太虚《四澜》", "line": "观澜者先收其目，而后放诸四海。"},
	33: {"title": "太虚《东映》", "line": "东屿一花，转为竖镜便可遥渡西津。"},
	34: {"title": "太虚《反枢》", "line": "正反皆是通道，端看落石之处。"},
	35: {"title": "太虚《晴影》", "line": "心若明镜，一叶即可化去双峰。"},
	36: {"title": "太虚《曲澜》", "line": "曲折非绕远，而是顺应山石之势。"},
	37: {"title": "太虚《东潮》", "line": "潮起潮落各有其时，双器递接自成坦途。"},
	38: {"title": "太虚《西闸》", "line": "一分为二以越界，合二为一以破门。"},
	39: {"title": "太虚《双屏》", "line": "星屏虽高，唯绕行者见其外之星河。"},
	40: {"title": "圆满《大道》", "line": "四十境山河历尽，方知方圆即本心。"},
	41: {"title": "乾坤《折矩》", "line": "规矩既立，乾坤便于方寸间展开。"},
	42: {"title": "乾坤《三壁》", "line": "收放有度，三重高墙亦难阻道心。"},
	43: {"title": "乾坤《水镜》", "line": "镜心澄明，东西南北皆可成桥。"},
	44: {"title": "乾坤《双枢》", "line": "有无相衡，落石处即是开天门。"},
	45: {"title": "乾坤《镜叶》", "line": "一叶知秋，双影照见山外山。"},
	46: {"title": "乾坤《曲水》", "line": "曲水回转不息，终归北海云天。"},
	47: {"title": "乾坤《沧溟》", "line": "沧溟虽广，潮信与玉枢足以渡之。"},
	48: {"title": "乾坤《双契》", "line": "真影同契，无墙不可逾越。"},
	49: {"title": "乾坤《星穹》", "line": "仰望星穹，万里之遥不过一环之间。"},
	50: {"title": "终卷《大宗师》", "line": "五十境行尽，你已自成一座山河文境。"},
}
