class_name FontKit
extends RefCounted
## 台灣正體繁體中文與人文無襯線系統字型建構器（大標與古文採標楷／思源宋，小字與按鍵採圓潤正黑；內建開源字型無缺字備援）

static var _serif_font: Font
static var _sans_font: Font
static var _kai_font: Font
static var _calligraphy_font: Font
static var _bundled_yuji: FontFile


static func _get_bundled_yuji() -> FontFile:
	if _bundled_yuji == null:
		var res_path := "res://assets/fonts/YujiSyuku-Regular.ttf"
		if ResourceLoader.exists(res_path):
			_bundled_yuji = load(res_path) as FontFile
	return _bundled_yuji


static func _wrap_with_bundled_fallback(base_f: Font) -> Font:
	var yuji := _get_bundled_yuji()
	if yuji == null:
		return base_f
	var fv := FontVariation.new()
	fv.base_font = base_f
	fv.fallbacks = [yuji]
	return fv


static func _try_load_optional_font(res_path: String, fallback_font: Font) -> Font:
	if not ResourceLoader.exists(res_path):
		return null
	var ff := load(res_path) as FontFile
	if ff == null:
		return null
	var fv := FontVariation.new()
	fv.base_font = ff
	var fbs: Array[Font] = []
	if fallback_font != null:
		fbs.append(fallback_font)
	var yuji := _get_bundled_yuji()
	if yuji != null:
		fbs.append(yuji)
	fv.fallbacks = fbs
	return fv


## 內嵌 SIL OFL 1.1 開源書法家毛筆字型（佑字・肅 Yuji Syuku），並掛載標楷體備援防缺字
static func calligraphy() -> Font:
	if _calligraphy_font == null:
		var base_f := _get_bundled_yuji()
		if base_f != null:
			var fv := FontVariation.new()
			fv.base_font = base_f
			fv.variation_embolden = 0.0
			fv.fallbacks = [kai()]
			_calligraphy_font = fv
		if _calligraphy_font == null:
			_calligraphy_font = kai()
	return _calligraphy_font


static func kai() -> Font:
	if _kai_font == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray([
			"DFKai-SB",
			"BiauKai",
			"Noto Serif TC",
			"Source Han Serif TC",
			"Yu Mincho",
			"SimSun",
			"Microsoft JhengHei",
			"Microsoft YaHei",
		])
		sys.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		sys.multichannel_signed_distance_field = false
		var opt := _try_load_optional_font("res://assets/fonts/NotoSerifTC-Regular.ttf", sys)
		_kai_font = opt if opt != null else _wrap_with_bundled_fallback(sys)
	return _kai_font


static func serif() -> Font:
	if _serif_font == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray([
			"Noto Serif TC",
			"Source Han Serif TC",
			"DFKai-SB",
			"Yu Mincho",
			"SimSun",
			"Microsoft JhengHei",
			"Microsoft YaHei",
		])
		sys.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		var opt := _try_load_optional_font("res://assets/fonts/NotoSerifTC-Regular.ttf", sys)
		_serif_font = opt if opt != null else _wrap_with_bundled_fallback(sys)
	return _serif_font


static func sans() -> Font:
	if _sans_font == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray([
			"Microsoft JhengHei UI",
			"Microsoft JhengHei",
			"Yu Gothic UI",
			"Meiryo",
			"Microsoft YaHei UI",
			"Noto Sans TC",
			"PingFang TC",
		])
		sys.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
		var opt := _try_load_optional_font("res://assets/fonts/NotoSansTC-Regular.ttf", sys)
		_sans_font = opt if opt != null else _wrap_with_bundled_fallback(sys)
	return _sans_font


static func make_label(text: String, size: int, color: Color, use_serif: bool = true) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_override("font", serif() if use_serif else sans())
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	return lbl
