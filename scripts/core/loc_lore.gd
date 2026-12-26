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
}
