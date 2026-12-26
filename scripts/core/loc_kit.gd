class_name LocKit
extends RefCounted
## 四語系在地化核心（zh_TW 繁體中文預設 / en English / ja 日本語 / zh_CN 简体中文）
## 設計原則：繁體中文為權威原文零查表開銷，其餘三語以精簡靜態字典 O(1) 映射，支援即時切換與 Steam 商業化。

const SUPPORTED_LOCALES: Array[String] = ["zh_TW", "en", "ja", "zh_CN"]
const CSV_PATH: String = "res://assets/i18n/translations.csv"

static var _locale: String = "zh_TW"
static var _csv_loaded: bool = false
static var _csv_rows: Dictionary = {} # key -> {zh_TW, en, ja, zh_CN}


static func ensure_csv_loaded() -> void:
	if _csv_loaded:
		return
	_csv_loaded = true
	if not FileAccess.file_exists(CSV_PATH):
		return
	var f := FileAccess.open(CSV_PATH, FileAccess.READ)
	if f == null:
		return
	var header := f.get_csv_line()
	if header.size() < 5:
		f.close()
		return
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 5 or row[0].strip_edges() == "":
			continue
		_csv_rows[row[0].strip_edges()] = {
			"zh_TW": row[1],
			"en": row[2],
			"ja": row[3],
			"zh_CN": row[4],
		}
	f.close()


static func tr_key(key: String, fallback: String = "") -> String:
	ensure_csv_loaded()
	if _csv_rows.has(key):
		var d: Dictionary = _csv_rows[key]
		return str(d.get(_locale, d.get("zh_TW", fallback)))
	return fallback if fallback != "" else key


static func set_locale(loc: String) -> void:
	_locale = loc if loc in SUPPORTED_LOCALES else "zh_TW"
	TranslationServer.set_locale(_locale)


static func get_locale() -> String:
	return _locale


static func get_locale_label(loc: String) -> String:
	match loc:
		"en":
			return "English"
		"ja":
			return "日本語"
		"zh_CN":
			return "简体中文"
		_:
			return "繁體中文"


static func tr_text(zh_tw: String) -> String:
	if _locale == "zh_TW" or zh_tw == "":
		return zh_tw
	var table: Dictionary = _UI_EN if _locale == "en" else (_UI_JA if _locale == "ja" else _UI_ZH_CN)
	if table.has(zh_tw):
		return str(table[zh_tw])
	return zh_tw


static func get_chapter_text(cid: int, field: String, fallback: String) -> String:
	if _locale == "zh_TW":
		return fallback
	var table: Dictionary = _CH_EN if _locale == "en" else (_CH_JA if _locale == "ja" else _CH_ZH_CN)
	if table.has(cid):
		var entry: Dictionary = table[cid]
		if entry.has(field):
			return str(entry[field])
	return fallback


static func get_achievement_text(ach_id: String, field: String, fallback: String) -> String:
	if _locale == "zh_TW":
		return fallback
	var table: Dictionary = _ACH_EN if _locale == "en" else (_ACH_JA if _locale == "ja" else _ACH_ZH_CN)
	if table.has(ach_id):
		var entry: Dictionary = table[ach_id]
		if entry.has(field):
			return str(entry[field])
	return fallback


const _UI_EN: Dictionary = {
	# 標題與主選單
	"文境・方圓": "AXIOM OF FORMS",
	"東方粉彩開放庭院・幾何空間解謎": "Eastern Pastel Courtyard · Spatial Geometry Puzzle",
	"啟程遊歷": "Begin Journey",
	"續行遊歷": "Continue",
	"重遊雲海": "Revisit Realms",
	"繼續遊玩": "Resume",
	"境域選單": "Realms",
	"文境工坊": "Axiom Forge",
	"手札典藏": "Compendium",
	"偏好設定": "Settings",
	"授權與製作": "Credits & Licenses",
	"離開遊戲": "Quit",
	"返回標題": "Title",
	"免費試玩版 DEMO": "FREE DEMO",
	"試玩版終點・感謝遊玩": "End of Demo — Thank You for Playing",
	"免費試玩版包含前四境主線。完整版收錄主線二十境（含十道雙法複合境）、十法宗師試煉、自造工坊與 Steam 工作坊！": "This free Demo covers the first 4 realms. The Full Version features 20 Main Realms (including 10 Dual-Law Synthesis Realms), 10 Master Trials, Axiom Forge, and Steam Workshop!",
	"前往 Steam 商店加入願望清單": "Wishlist on Steam",
	"重遊前四境": "Replay Demo Realms",
	# 場內鍵帽提示
	"執起": "Pick Up",
	"安放": "Place",
	"契合安放": "Snap Place",
	"此處禁放": "Blocked",
	"近身執起": "Approach & Pick",
	"移步可執起": "Step Closer",
	"轉 45°": "Rot 45°",
	"轉 0°": "Rot 0°",
	"展闊": "Expand",
	"轉鏡": "Flip Mirror",
	"翻轉": "Invert",
	"踏此翻轉": "Stand & Flip",
	"轉日": "Shift Sun",
	"轉弧": "Flip Curve",
	"退潮": "Low Tide",
	"漲潮": "High Tide",
	"分身": "Split",
	"合一": "Unite",
	"定陽環": "Set Sun Ring",
	"投月環": "Cast Moon",
	"新月環": "Recast Moon",
	"折躍": "Warp",
	"重溫終卷碑銘": "Read Epilogue",
	"展讀十頁合卷": "Read True Scroll",
	# HUD
	"移動": "Move",
	"移動・北行渡雲橋": "Move · Cross Bridge",
	"執起／安放": "Pick / Place",
	"悔步": "Undo",
	"重做": "Redo",
	"復位": "Reset",
	"重來": "Reset",
	"點撥": "Hint",
	"提示": "Hint",
	"俯瞰": "Overview",
	"選單": "Menu",
	"返回編輯": "Editor",
	"回工坊": "Forge",
	"留駐雲頂漫步": "Stay on Summit",
	"挑戰未達妙手之境": "Retry Non-Par",
	"歸返主標題": "Return to Title",
	"旅人手記": "Prologue",
	"章節地圖": "Realms",
	"典籍圖鑑": "Compendium",
	"文境造景": "Axiom Forge",
	"遊戲設定": "Settings",
	"重置遊戲進度": "Reset Progress",
	"離線盲測數據匯出": "Export Playtest Report",
	"匯出盲測紀錄": "Copy Report",
	"試玩": "Play",
	"改編": "Remix",
	"編輯": "Edit",
	"分享": "Share",
	"名片": "Card",
	"刪": "Del",
	"復原": "Undo",
	"法則預覽": "Preview",
	"實機自證": "Verify",
	"複製碼": "Copy Code",
	"待自證": "Unverified",
	"存書架": "Save",
	"返回": "Back",
	"造景器物庫": "Tool Palette",
	"工作坊": "Workshop",
	"語言／Language": "Language",
	"即時切換繁體中文、English、日本語與简体中文": "Switch between Traditional Chinese, English, Japanese, and Simplified Chinese",
	"顯示模式（Alt+Enter）": "Display Mode (Alt+Enter)",
	"環境聲景": "Ambient Audio",
	"互動擬音": "Sound Effects",
	"詩詞與法則顯示": "Rule & Hint Mode",
	"文字大小": "Font Scale",
	"畫面動態與震動": "Reduce Motion",
	"色覺辨識強化": "Colorblind Marks",
	"幾何輔助導線": "Geometry Guides",
	"庭院格線輔助": "Courtyard Grid",
	"步數評級挑戰": "Par Step Rating",
	"速通計時模式": "Speedrun Timer",
	"清除存檔": "Reset Save",
	"視窗": "Window",
	"無邊框": "Borderless",
	"全螢幕": "Fullscreen",
	"適中": "Normal",
	"柔和": "Soft",
	"靜音": "Mute",
	"沉浸淡出": "Immersive",
	"常駐提示": "Explicit",
	"標準": "Standard",
	"放大": "Large",
	"關閉": "Off",
	"開啟": "On",
	"減少震動": "Reduced",
}

const _UI_JA: Dictionary = {
	"文境・方圓": "文境・方円 — AXIOM OF FORMS",
	"東方粉彩開放庭院・幾何空間解謎": "東洋パステル庭園・幾何空間パズル",
	"啟程遊歷": "旅を始める",
	"續行遊歷": "続きから",
	"重遊雲海": "雲海を再訪",
	"繼續遊玩": "再開する",
	"境域選單": "境域選択",
	"文境工坊": "文境工房",
	"手札典藏": "手記・実績",
	"偏好設定": "設定",
	"授權與製作": "クレジット・ライセンス",
	"離開遊戲": "終了",
	"返回標題": "タイトルへ",
	"免費試玩版 DEMO": "無料体験版 DEMO",
	"試玩版終點・感謝遊玩": "体験版クリア・プレイ感謝",
	"免費試玩版包含前四境主線。完整版收錄主線二十境（含十道雙法複合境）、十法宗師試煉、自造工坊與 Steam 工作坊！": "無料体験版は序章の四境まで収録。製品版は本編二十境（二法複合十境を含む）、宗師試練十選、文境工房、Steam ワークショップに対応します。",
	"前往 Steam 商店加入願望清單": "Steam ウィッシュリストに追加",
	"重遊前四境": "体験版を再プレイ",
	"執起": "拾う",
	"安放": "置く",
	"契合安放": "最適配置",
	"此處禁放": "配置不可",
	"近身執起": "近づいて拾う",
	"移步可執起": "位置を調整",
	"轉 45°": "45°回転",
	"轉 0°": "0°に戻す",
	"展闊": "視野拡大",
	"轉鏡": "鏡面切替",
	"翻轉": "陰陽反転",
	"踏此翻轉": "ここで反転",
	"轉日": "日向切替",
	"轉弧": "曲径反転",
	"退潮": "干潮",
	"漲潮": "満潮",
	"分身": "分身",
	"合一": "合一",
	"定陽環": "陽環設置",
	"投月環": "月環投射",
	"新月環": "月環再投",
	"折躍": "転移",
	"重溫終卷碑銘": "終巻を読む",
	"展讀十頁合卷": "真・合巻を読む",
	"移動": "移動",
	"移動・北行渡雲橋": "移動・雲橋を渡る",
	"執起／安放": "拾う／置く",
	"悔步": "戻す",
	"重做": "やり直す",
	"復位": "初期化",
	"重來": "初期化",
	"點撥": "ヒント",
	"提示": "ヒント",
	"俯瞰": "俯瞰",
	"選單": "メニュー",
	"返回編輯": "編集へ",
	"回工坊": "工房へ",
	"留駐雲頂漫步": "雲頂を散策",
	"挑戰未達妙手之境": "未達境へ再挑戦",
	"歸返主標題": "タイトルへ戻る",
	"旅人手記": "プロローグ",
	"章節地圖": "境域選択",
	"典籍圖鑑": "手記・実績",
	"文境造景": "文境工房",
	"遊戲設定": "設定",
	"重置遊戲進度": "セーブ初期化",
	"離線盲測數據匯出": "テスト記録出力",
	"匯出盲測紀錄": "記録をコピー",
	"試玩": "遊ぶ",
	"改編": "改編",
	"編輯": "編集",
	"分享": "共有",
	"名片": "名刺",
	"刪": "削除",
	"復原": "戻す",
	"法則預覽": "法則表示",
	"實機自證": "実機検証",
	"複製碼": "コード",
	"待自證": "未検証",
	"存書架": "保存",
	"返回": "戻る",
	"造景器物庫": "配置ツール",
	"工作坊": "Workshop",
	"語言／Language": "言語／Language",
	"即時切換繁體中文、English、日本語與简体中文": "繁體中文・English・日本語・简体中文を即時切替",
	"顯示模式（Alt+Enter）": "画面モード (Alt+Enter)",
	"環境聲景": "環境音",
	"互動擬音": "効果音",
	"詩詞與法則顯示": "ヒント表示",
	"文字大小": "文字サイズ",
	"畫面動態與震動": "画面揺れ軽減",
	"色覺辨識強化": "色覚補助マーク",
	"幾何輔助導線": "幾何ガイド線",
	"庭院格線輔助": "庭園グリッド",
	"步數評級挑戰": "手数ランク表示",
	"速通計時模式": "RTA タイマー",
	"清除存檔": "セーブ初期化",
	"視窗": "ウィンドウ",
	"無邊框": "ボーダーレス",
	"全螢幕": "フルスクリーン",
	"適中": "標準",
	"柔和": "弱め",
	"靜音": "消音",
	"沉浸淡出": "没入",
	"常駐提示": "常時表示",
	"標準": "標準",
	"放大": "大きめ",
	"關閉": "オフ",
	"開啟": "オン",
	"減少震動": "軽減",
}

const _UI_ZH_CN: Dictionary = {
	"文境・方圓": "文境・方圆",
	"東方粉彩開放庭院・幾何空間解謎": "东方粉彩开放庭院・几何空间解谜",
	"啟程遊歷": "启程游历",
	"續行遊歷": "续行游历",
	"重遊雲海": "重游云海",
	"繼續遊玩": "继续游玩",
	"境域選單": "境域选单",
	"文境工坊": "文境工坊",
	"手札典藏": "手札典藏",
	"偏好設定": "偏好设置",
	"授權與製作": "制作与授权声明",
	"離開遊戲": "离开游戏",
	"返回標題": "返回标题",
	"免費試玩版 DEMO": "免费试玩版 DEMO",
	"試玩版終點・感謝遊玩": "试玩版终点・感谢游玩",
	"免費試玩版包含前四境主線。完整版收錄主線二十境（含十道雙法複合境）、十法宗師試煉、自造工坊與 Steam 工作坊！": "免费试玩版包含前四境主线。完整版收录主线二十境（含十道双法复合境）、十法宗师试炼、自造工坊与 Steam 创意工坊！",
	"前往 Steam 商店加入願望清單": "前往 Steam 商店加入愿望单",
	"重遊前四境": "重游前四境",
	"執起": "拾起",
	"安放": "安放",
	"契合安放": "契合安放",
	"此處禁放": "此处禁放",
	"近身執起": "近身拾起",
	"移步可執起": "移步可拾起",
	"轉 45°": "转 45°",
	"轉 0°": "转 0°",
	"展闊": "展阔",
	"轉鏡": "转镜",
	"翻轉": "翻转",
	"踏此翻轉": "踏此翻转",
	"轉日": "转日",
	"轉弧": "转弧",
	"退潮": "退潮",
	"漲潮": "涨潮",
	"分身": "分身",
	"合一": "合一",
	"定陽環": "定阳环",
	"投月環": "投月环",
	"新月環": "新月环",
	"折躍": "折跃",
	"重溫終卷碑銘": "重温终卷碑铭",
	"展讀十頁合卷": "展读十页合卷",
	"移動": "移动",
	"移動・北行渡雲橋": "移动・北行渡云桥",
	"執起／安放": "拾起／安放",
	"悔步": "悔步",
	"重做": "重做",
	"復位": "复位",
	"重來": "重来",
	"點撥": "点拨",
	"提示": "提示",
	"俯瞰": "俯瞰",
	"選單": "菜单",
	"返回編輯": "返回编辑",
	"回工坊": "回工坊",
	"留駐雲頂漫步": "留驻云顶漫步",
	"挑戰未達妙手之境": "挑战未达妙手之境",
	"歸返主標題": "归返主标题",
	"旅人手記": "旅人手记",
	"章節地圖": "章节地图",
	"典籍圖鑑": "典籍图鉴",
	"文境造景": "文境造景",
	"遊戲設定": "游戏设置",
	"重置遊戲進度": "重置游戏进度",
	"離線盲測數據匯出": "离线盲测数据导出",
	"匯出盲測紀錄": "导出盲测记录",
	"試玩": "试玩",
	"改編": "改编",
	"編輯": "编辑",
	"分享": "分享",
	"名片": "名片",
	"刪": "删",
	"復原": "复原",
	"法則預覽": "法则预览",
	"實機自證": "实机自证",
	"複製碼": "复制码",
	"待自證": "待自证",
	"存書架": "存书架",
	"返回": "返回",
	"造景器物庫": "造景器物库",
	"工作坊": "创意工坊",
	"語言／Language": "语言／Language",
	"即時切換繁體中文、English、日本語與简体中文": "即时切换繁體中文、English、日本語与简体中文",
	"顯示模式（Alt+Enter）": "显示模式（Alt+Enter）",
	"環境聲景": "环境声景",
	"互動擬音": "互动拟音",
	"詩詞與法則顯示": "诗词与法则显示",
	"文字大小": "文字大小",
	"畫面動態與震動": "画面动态与震动",
	"色覺辨識強化": "色觉辨识强化",
	"幾何輔助導線": "几何辅助导线",
	"庭院格線輔助": "庭院格线辅助",
	"步數評級挑戰": "步数评级挑战",
	"速通計時模式": "速通计时模式",
	"清除存檔": "清除存档",
	"視窗": "窗口",
	"無邊框": "无边框",
	"全螢幕": "全屏",
	"適中": "适中",
	"柔和": "柔和",
	"靜音": "静音",
	"沉浸淡出": "沉浸淡出",
	"常駐提示": "常驻提示",
	"標準": "标准",
	"放大": "放大",
	"關閉": "关闭",
	"開啟": "开启",
	"減少震動": "减少震动",
}

const _CH_EN: Dictionary = {
	1: {"title": "Compass & Square", "quote": "Without compass and square, no form takes shape."},
	2: {"title": "Sky from the Well", "quote": "What lies within the rim becomes the only truth."},
	3: {"title": "Moon in the Mirror", "quote": "Reflections bridge what stone divides."},
	4: {"title": "Being & Void", "quote": "Presence and emptiness give birth to one another."},
	5: {"title": "One Leaf Blinds", "quote": "Where shadow falls, the mountain vanishes."},
	6: {"title": "Winding Path", "quote": "A curved trail winds into quiet depths."},
	7: {"title": "Receding Tide", "quote": "When waters ebb, hidden stones emerge."},
	8: {"title": "Split & Unite", "quote": "One divides into two; two return to one."},
	9: {"title": "Inches & Horizons", "quote": "Fold the starlight to cross the abyss."},
	10: {"title": "Grand Synthesis", "quote": "All forms converge into simplicity."},
	11: {"title": "Twin Squares", "quote": "Dual diagonals weave a tighter vault."},
	12: {"title": "Narrow Horizon", "quote": "Expand and contract to thread twin walls."},
	13: {"title": "Crossed Reflections", "quote": "Two axes of water mirror a single path."},
	14: {"title": "Carved Polarity", "quote": "Carve a doorway through void, then reclaim it."},
	15: {"title": "Twin Sun Ridge", "quote": "Sunlight builds the bridge; shadow erases the peak."},
	16: {"title": "S-Curve Sanctum", "quote": "Bend the arc around twin scholar rocks."},
	17: {"title": "Three Fords", "quote": "Ride high rafts, step low stones, relay across."},
	18: {"title": "Twin Echo Rift", "quote": "Two bodies unlock each other's gates in cadence."},
	19: {"title": "Starlight Leaps", "quote": "Chain sun and moon rings past astral barriers."},
	20: {"title": "Apex of All Forms", "quote": "Master compass, square, and celestial mirror as one."},
}

const _CH_JA: Dictionary = {
	1: {"title": "方円定規", "quote": "規矩なくして方円成らず。"},
	2: {"title": "坐井観天", "quote": "井戸の縁に映るもののみが実体となる。"},
	3: {"title": "鏡花水月", "quote": "水面に映る虚像が真の橋を架ける。"},
	4: {"title": "有無相生", "quote": "有と無は互いを生み、反転する。"},
	5: {"title": "一葉障目", "quote": "一葉の影が泰山をも消し去る。"},
	6: {"title": "曲径通幽", "quote": "曲がりくねる小径が幽玄の奥へ導く。"},
	7: {"title": "水落石出", "quote": "潮が引けば、隠れた石畳が現れる。"},
	8: {"title": "一分為二", "quote": "身は二つに分かれ、再び一つに還る。"},
	9: {"title": "咫尺天涯", "quote": "星環を折り畳み、天涯を一歩で越える。"},
	10: {"title": "大道至簡", "quote": "万象の法則は至簡に帰一する。"},
	11: {"title": "重矩連環", "quote": "斜角の矩を連ね、深淵を渡る。"},
	12: {"title": "双井迷廊", "quote": "視界の広狭を使い分け二重壁を抜ける。"},
	13: {"title": "交差水鏡", "quote": "縦横の鏡面が交わり道を開く。"},
	14: {"title": "陰陽鑿門", "quote": "無域に門を穿ち、再び回収せよ。"},
	15: {"title": "双陽連峰", "quote": "陽光は橋を築き、樹影は岩峰を消す。"},
	16: {"title": "双岩曲廊", "quote": "太湖石を縫う S 字の弧を描く。"},
	17: {"title": "三瀬潮汐", "quote": "満潮の筏と干潮の石を乗り継ぐ。"},
	18: {"title": "双影連閘", "quote": "本体と影が交互に内門を開く。"},
	19: {"title": "星海連躍", "quote": "星障をかわし陽環と月環を継ぐ。"},
	20: {"title": "万象帰一・極", "quote": "方円と天鏡を極め、雲頂へ至る。"},
}

const _CH_ZH_CN: Dictionary = {
	1: {"title": "无规矩，不成方圆", "quote": "无规矩，不成方圆。"},
	2: {"title": "坐井观天", "quote": "井口所见，方为实相。"},
	3: {"title": "镜花水月", "quote": "水中倒影，化虚为桥。"},
	4: {"title": "有无相生，难易相成", "quote": "有无相生，虚实互转。"},
	5: {"title": "一叶障目，不见泰山", "quote": "一叶遮日，泰山消隐。"},
	6: {"title": "曲径通幽处", "quote": "曲径弯弧，绕石通幽。"},
	7: {"title": "水落石出", "quote": "潮落石现，潮涨浮筏。"},
	8: {"title": "一分为二，合二为一", "quote": "一分为二，双影合鸣。"},
	9: {"title": "咫尺天涯", "quote": "星门折跃，咫尺天涯。"},
	10: {"title": "大道至简・万象归一", "quote": "大道至简，万象归一。"},
	11: {"title": "重矩连环", "quote": "斜矩接力，步步生桥。"},
	12: {"title": "双井迷廊", "quote": "收放视野，破壁穿廊。"},
	13: {"title": "十字水镜", "quote": "纵横转镜，虚实相承。"},
	14: {"title": "阴阳凿门", "quote": "借无凿门，回手收器。"},
	15: {"title": "双阳连峰", "quote": "阳桥影障，双刃并用。"},
	16: {"title": "双岩曲廊", "quote": "双岩阻弧，三转通幽。"},
	17: {"title": "三渡潮汐", "quote": "涨落三渡，连环接力。"},
	18: {"title": "双影连闸", "quote": "双身互启，四幕连闸。"},
	19: {"title": "星海连跃", "quote": "星障重重，连环折跃。"},
	20: {"title": "万象归一・极境", "quote": "规矩天镜，终极合鸣。"},
}

const _ACH_EN: Dictionary = {
	"first_step": {"title": "First Form", "desc": "Clear any main realm for the first time."},
	"half_journey": {"title": "Halfway Across", "desc": "Clear half of the main realms."},
	"summit_ascend": {"title": "Cloud Summit", "desc": "Clear all main realms and ascend to the Summit Pavilion."},
	"all_masters": {"title": "Grand Artisan", "desc": "Achieve Par mastery on every main realm."},
	"first_secret": {"title": "Lost Page", "desc": "Discover your first hidden secret stele."},
	"all_secrets": {"title": "Complete Scroll", "desc": "Collect every hidden secret stele."},
	"zero_undo_clear": {"title": "No Regrets", "desc": "Clear a realm without using Undo."},
	"speedrunner": {"title": "Flowing Clouds", "desc": "Reach the Summit in Speedrun Timer mode."},
	"forge_creator": {"title": "Architect", "desc": "Create and self-verify a custom Axiom Forge realm."},
	"forge_challenger": {"title": "Garden Guest", "desc": "Clear any Axiom Forge realm."},
	"beat_author": {"title": "Surpass the Master", "desc": "Beat the author's par in a Forge realm."},
	"ten_trials": {"title": "Master of Ten Laws", "desc": "Clear all 10 Official Master Trials."},
}

const _ACH_JA: Dictionary = {
	"first_step": {"title": "初入方円", "desc": "いずれかの本編境域を初クリア。"},
	"half_journey": {"title": "行程半ば", "desc": "本編の半数の境域をクリア。"},
	"summit_ascend": {"title": "雲頂登臨", "desc": "本編全境域を制覇し雲頂書閣へ至る。"},
	"all_masters": {"title": "天工妙手", "desc": "本編全境域で基準手数を達成。"},
	"first_secret": {"title": "残頁初見", "desc": "隠し残頁の墨碑を初めて発見。"},
	"all_secrets": {"title": "合巻完成", "desc": "すべての隠し残頁を収集。"},
	"zero_undo_clear": {"title": "落子無悔", "desc": "戻す機能を使わずに一境クリア。"},
	"speedrunner": {"title": "行雲流水", "desc": "RTA タイマー有効で雲頂に到達。"},
	"forge_creator": {"title": "初試造景", "desc": "自作庭園をクリア検証して保存。"},
	"forge_challenger": {"title": "品茗遊園", "desc": "文境工房のステージをクリア。"},
	"beat_author": {"title": "青出於藍", "desc": "工房ステージで作者記録を更新。"},
	"ten_trials": {"title": "十法宗師", "desc": "公式・宗師試練十選を全制覇。"},
}

const _ACH_ZH_CN: Dictionary = {
	"first_step": {"title": "初入方圆", "desc": "首次通关任意一境"},
	"half_journey": {"title": "涉水过半", "desc": "通关半数主线境域"},
	"summit_ascend": {"title": "云顶登临", "desc": "全通主线并步上云顶书阁"},
	"all_masters": {"title": "天工妙手", "desc": "主线全境皆达基准步数"},
	"first_secret": {"title": "残页初见", "desc": "寻获首页隐藏残页墨碑"},
	"all_secrets": {"title": "合卷大成", "desc": "收齐全部隐藏残页"},
	"zero_undo_clear": {"title": "落子无悔", "desc": "单境零悔步一次通关"},
	"speedrunner": {"title": "行云流水", "desc": "以速通计时模式登顶"},
	"forge_creator": {"title": "初试造景", "desc": "自订庭院并完成作者自证"},
	"forge_challenger": {"title": "品茗游园", "desc": "通关任一道文境工坊关卡"},
	"beat_author": {"title": "青出于蓝", "desc": "于工坊关卡超越作者基准"},
	"ten_trials": {"title": "十法宗师", "desc": "全数通关官方十法宗师试炼"},
}
