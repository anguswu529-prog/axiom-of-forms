class_name UiStyleKit
extends RefCounted
## 東方青綠山水無白底極簡 UI 樣式工具箱（畫意直書文字柔光、快取微鍵帽、半透嵐霧卷軸與零焦點劫持按鈕）

const PAPER := Color(0.955, 0.948, 0.930, 0.80)
const INK := Color("#1B2B33")
const INK_SUB := Color("#3B505A")
const IVORY := Color("#FAF6EC")
const LINE := Color(0.14, 0.21, 0.25, 0.16)
const GOLD_LINE := Color(0.75, 0.57, 0.30, 0.42)
const ACCENT := Color("#B84630")
const ACCENT_DEEP := Color("#842C1B")
const JADE := Color("#2B776F")
const JADE_DEEP := Color("#1B524C")
const GOLD := Color("#C9964A")
const GOLD_LIGHT := Color("#F4D48E")

const ZH_NUMS: Array[String] = [
	"壹", "貳", "參", "肆", "伍", "陸", "柒", "捌", "玖", "拾",
	"拾壹", "拾貳", "拾參", "拾肆", "拾伍", "拾陸", "拾柒", "拾捌", "拾玖", "貳拾",
	"貳拾壹", "貳拾貳", "貳拾參", "貳拾肆", "貳拾伍", "貳拾陸", "貳拾柒", "貳拾捌", "貳拾玖", "參拾",
	"參拾壹", "參拾貳", "參拾參", "參拾肆", "參拾伍", "參拾陸", "參拾柒", "參拾捌", "參拾玖", "肆拾",
	"肆拾壹", "肆拾貳", "肆拾參", "肆拾肆", "肆拾伍", "肆拾陸", "肆拾柒", "肆拾捌", "肆拾玖", "伍拾",
]

static var _cached_keycap_styles: Dictionary = {}
static var _cached_jade_active_sb: StyleBoxFlat
static var _cached_borderless_normal: StyleBoxFlat
static var _cached_borderless_selected: StyleBoxFlat


## 為直接浮現於畫布之無白底文字加上細微 1px 銳利落影（零空心描邊、零白框，深淺天幕皆清晰俐落）
static func apply_text_halo(lbl: Label, dark_bg: bool = false, strong: bool = false) -> void:
	if lbl == null:
		return
	lbl.add_theme_constant_override("outline_size", 0)
	lbl.add_theme_constant_override("shadow_outline_size", 0)
	lbl.add_theme_constant_override("shadow_offset_x", 0)
	lbl.add_theme_constant_override("shadow_offset_y", 1)
	if dark_bg:
		lbl.add_theme_color_override("font_shadow_color", Color(0.04, 0.07, 0.14, 0.78 if strong else 0.68))
	else:
		lbl.add_theme_color_override("font_shadow_color", Color(0.99, 0.985, 0.965, 0.45 if strong else 0.34))


static func paper_box(bg: Color = PAPER, border_col: Color = LINE, pad_x: int = 20, pad_y: int = 14, radius: int = 11) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border_col
	sb.set_border_width_all(1 if border_col.a > 0.01 else 0)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


## 半透嵐霧圓角抽屜外層（柔和霧紗質感，讓遠山與光影自然透出，告別生硬厚重白底）
static func scroll_sheet_box(pad_x: int = 26, pad_y: int = 20) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.952, 0.944, 0.924, 0.80)
	sb.border_color = Color(0.76, 0.59, 0.33, 0.36)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	sb.shadow_color = Color(0.10, 0.16, 0.20, 0.10)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(0, 6)
	return sb


static func apply_paper_scrollbar(sc: ScrollContainer) -> void:
	if sc == null:
		return
	var vsb := sc.get_v_scroll_bar()
	if vsb == null:
		return
	vsb.custom_minimum_size = Vector2(5, 0)
	var track := StyleBoxEmpty.new()
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color(0.68, 0.52, 0.34, 0.36)
	grab.set_corner_radius_all(3)
	var grab_hi := StyleBoxFlat.new()
	grab_hi.bg_color = Color(0.75, 0.34, 0.24, 0.60)
	grab_hi.set_corner_radius_all(3)
	vsb.add_theme_stylebox_override("scroll", track)
	vsb.add_theme_stylebox_override("scroll_focus", track)
	vsb.add_theme_stylebox_override("grabber", grab)
	vsb.add_theme_stylebox_override("grabber_highlight", grab_hi)
	vsb.add_theme_stylebox_override("grabber_pressed", grab_hi)


static func make_button(text: String, font_size: int = 15, accent_style: bool = false, borderless: bool = false) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", FontKit.kai() if font_size >= 17 else FontKit.sans())
	btn.add_theme_font_size_override("font_size", font_size)

	var txt_col := ACCENT_DEEP if accent_style else INK
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", ACCENT_DEEP)
	btn.add_theme_color_override("font_focus_color", ACCENT_DEEP)
	btn.add_theme_color_override("font_pressed_color", ACCENT_DEEP)
	btn.add_theme_color_override("font_hover_pressed_color", ACCENT_DEEP)
	btn.add_theme_color_override("font_disabled_color", Color(INK.r, INK.g, INK.b, 0.35))
	btn.add_theme_constant_override("outline_size", 0)

	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color(0, 0, 0, 0) if borderless else Color(0.955, 0.945, 0.922, 0.52)
	normal_sb.border_color = Color(0, 0, 0, 0) if borderless else (Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.48) if accent_style else GOLD_LINE)
	normal_sb.set_border_width_all(0 if borderless else 1)
	normal_sb.set_corner_radius_all(0 if borderless else 9)
	normal_sb.content_margin_left = 10 if borderless else 12
	normal_sb.content_margin_right = 12
	normal_sb.content_margin_top = 6
	normal_sb.content_margin_bottom = 6

	var hover_sb := normal_sb.duplicate()
	if borderless:
		hover_sb.bg_color = Color(0, 0, 0, 0)
		hover_sb.border_color = ACCENT
		hover_sb.border_width_left = 2
		hover_sb.content_margin_left = 15
	else:
		hover_sb.bg_color = Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.12)
		hover_sb.border_color = ACCENT

	var pressed_sb := hover_sb.duplicate()
	if not borderless:
		pressed_sb.bg_color = Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.18)

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)
	btn.add_theme_stylebox_override("disabled", normal_sb)
	return btn


## 針對無底選單選項的程式化焦點高亮（不依賴 Godot GUI Focus，徹底杜絕 Space/A 誤觸）
static func set_borderless_selected(btn: Button, selected: bool, accent_default: bool = false) -> void:
	if btn == null:
		return
	if _cached_borderless_normal == null:
		_cached_borderless_normal = StyleBoxFlat.new()
		_cached_borderless_normal.bg_color = Color(0, 0, 0, 0)
		_cached_borderless_normal.set_border_width_all(0)
		_cached_borderless_normal.content_margin_left = 10
		_cached_borderless_normal.content_margin_right = 12
		_cached_borderless_normal.content_margin_top = 6
		_cached_borderless_normal.content_margin_bottom = 6
	if _cached_borderless_selected == null:
		_cached_borderless_selected = _cached_borderless_normal.duplicate()
		_cached_borderless_selected.border_color = ACCENT
		_cached_borderless_selected.border_width_left = 2
		_cached_borderless_selected.content_margin_left = 15
	btn.add_theme_stylebox_override("normal", _cached_borderless_selected if selected else _cached_borderless_normal)
	btn.add_theme_color_override("font_color", ACCENT_DEEP if (selected or accent_default) else INK)


## 圓潤實心強調按鈕（前塵序卷底部「啟程入初章」等主要行動鈕）
static func make_primary_pill_button(text: String, font_size: int = 16) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", FontKit.kai())
	btn.add_theme_font_size_override("font_size", font_size)
	btn.add_theme_color_override("font_color", Color("#FFFDF8"))
	btn.add_theme_color_override("font_hover_color", Color("#FFFDF8"))
	btn.add_theme_color_override("font_focus_color", Color("#FFFDF8"))
	btn.add_theme_color_override("font_pressed_color", Color("#FCEEE6"))

	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = ACCENT
	normal_sb.border_color = ACCENT_DEEP
	normal_sb.set_border_width_all(1)
	normal_sb.border_width_bottom = 3
	normal_sb.set_corner_radius_all(11)
	normal_sb.content_margin_left = 22
	normal_sb.content_margin_right = 22
	normal_sb.content_margin_top = 8
	normal_sb.content_margin_bottom = 8
	normal_sb.shadow_color = Color(ACCENT_DEEP.r, ACCENT_DEEP.g, ACCENT_DEEP.b, 0.22)
	normal_sb.shadow_size = 8
	normal_sb.shadow_offset = Vector2(0, 2)

	var hover_sb := normal_sb.duplicate()
	hover_sb.bg_color = ACCENT.lightened(0.08)

	var pressed_sb := normal_sb.duplicate()
	pressed_sb.bg_color = ACCENT_DEEP

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", pressed_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)
	return btn


## 統一抽屜頂部「圓潤分頁膠囊」
static func make_tab_pill(text: String, active: bool) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", FontKit.kai())
	btn.add_theme_font_size_override("font_size", 15)
	apply_tab_pill_state(btn, active)
	return btn


## 無底直書分頁標籤（以當前頁下方 2px 硃砂細線取代網頁分段膠囊）
static func apply_tab_pill_state(btn: Button, active: bool) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.set_border_width_all(0)
	sb.set_corner_radius_all(0)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 7
	if active:
		sb.border_color = ACCENT
		sb.border_width_bottom = 2
		btn.add_theme_color_override("font_color", ACCENT_DEEP)
		btn.add_theme_color_override("font_hover_color", ACCENT_DEEP)
		btn.add_theme_color_override("font_focus_color", ACCENT_DEEP)
	else:
		btn.add_theme_color_override("font_color", INK_SUB)
		btn.add_theme_color_override("font_hover_color", INK)
		btn.add_theme_color_override("font_focus_color", ACCENT_DEEP)

	var hov := sb.duplicate()
	if not active:
		hov.border_color = Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.35)
		hov.border_width_bottom = 1
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", hov)
	btn.add_theme_stylebox_override("focus", hov)


## 無白底透明直書快速按鈕（右上操作列與返回鍵；強制 FOCUS_NONE 徹底防止 Space/A 劫持！）
static func make_floating_shortcut(key_tag: String, label_text: String, on_pressed: Callable, accent_style: bool = false) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.text = ""
	btn.pressed.connect(on_pressed)

	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color(0, 0, 0, 0)
	normal_sb.set_border_width_all(0)
	normal_sb.set_corner_radius_all(9)
	normal_sb.content_margin_left = 7
	normal_sb.content_margin_right = 9
	normal_sb.content_margin_top = 4
	normal_sb.content_margin_bottom = 4

	var hover_sb := normal_sb.duplicate()
	hover_sb.bg_color = Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.14) if accent_style else Color(0.14, 0.21, 0.25, 0.10)

	btn.add_theme_stylebox_override("normal", normal_sb)
	btn.add_theme_stylebox_override("hover", hover_sb)
	btn.add_theme_stylebox_override("pressed", hover_sb)
	btn.add_theme_stylebox_override("focus", hover_sb)

	var row := HBoxContainer.new()
	row.name = "Row"
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(row)

	if key_tag != "":
		var cap := make_mini_keycap(key_tag, accent_style, true)
		cap.name = "Cap"
		row.add_child(cap)

	var lbl := Label.new()
	lbl.name = "Lbl"
	lbl.text = label_text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", FontKit.kai())
	lbl.add_theme_font_size_override("font_size", 14)
	row.add_child(lbl)

	apply_floating_shortcut_tone(btn, false, accent_style)
	btn.custom_minimum_size = Vector2(float(key_tag.length()) * 7.5 + float(label_text.length()) * 15.0 + 34.0, 32.0)
	return btn


static func apply_floating_shortcut_tone(btn: Button, dark_bg: bool, accent_style: bool = false) -> void:
	if btn == null or not btn.has_node("Row"):
		return
	var row := btn.get_node("Row")
	if row.has_node("Cap"):
		apply_transparent_keycap_style(row.get_node("Cap") as PanelContainer, dark_bg, accent_style)
	if row.has_node("Lbl"):
		var lbl := row.get_node("Lbl") as Label
		var col: Color = (GOLD_LIGHT if accent_style else IVORY) if dark_bg else (ACCENT_DEEP if accent_style else INK)
		lbl.add_theme_color_override("font_color", col)
		apply_text_halo(lbl, dark_bg, false)


## 玉簡篆印撥片開關按鈕（無厚白底，採淡墨透色雙態撥片，FOCUS_NONE 防焦點劫持）
static func make_seal_chip(text: String, active: bool, pad_x: int = 14) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", FontKit.kai())
	btn.add_theme_font_size_override("font_size", 15)
	apply_seal_chip_state(btn, active, pad_x)
	return btn


static func apply_seal_chip_state(btn: Button, active: bool, pad_x: int = -1) -> void:
	if pad_x >= 0:
		btn.set_meta("_chip_pad_x", pad_x)
	var px := int(btn.get_meta("_chip_pad_x", 14))
	var sb := StyleBoxFlat.new()
	if active:
		sb.bg_color = Color(ACCENT.r, ACCENT.g, ACCENT.b, 0.14)
		sb.border_color = ACCENT
		sb.set_border_width_all(1)
		sb.border_width_bottom = 2
		btn.add_theme_color_override("font_color", ACCENT_DEEP)
		btn.add_theme_color_override("font_hover_color", ACCENT_DEEP)
		btn.add_theme_color_override("font_focus_color", ACCENT_DEEP)
	else:
		sb.bg_color = Color(0.14, 0.21, 0.25, 0.04)
		sb.border_color = Color(0.14, 0.21, 0.25, 0.20)
		sb.set_border_width_all(1)
		btn.add_theme_color_override("font_color", INK_SUB)
		btn.add_theme_color_override("font_hover_color", INK)
		btn.add_theme_color_override("font_focus_color", ACCENT_DEEP)
	sb.set_corner_radius_all(9)
	sb.content_margin_left = px
	sb.content_margin_right = px
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4

	var hov := sb.duplicate()
	hov.border_color = ACCENT
	var dis := sb.duplicate()
	dis.bg_color = Color(0.14, 0.21, 0.25, 0.025)
	dis.border_color = Color(0.14, 0.21, 0.25, 0.14)
	btn.add_theme_color_override("font_disabled_color", Color(INK_SUB.r, INK_SUB.g, INK_SUB.b, 0.48))
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", hov)
	btn.add_theme_stylebox_override("focus", hov)
	btn.add_theme_stylebox_override("disabled", dis)


## 輕盈微鍵帽（統一採無白底透明細框，直接浮於天色霧氣之上）
static func make_mini_keycap(key_text: String, highlighted: bool = false, _transparent_fill: bool = true) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var lbl := Label.new()
	lbl.name = "KeyLabel"
	lbl.text = key_text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FontKit.sans())
	lbl.add_theme_font_size_override("font_size", 11)
	pc.add_child(lbl)

	apply_transparent_keycap_style(pc, false, highlighted)
	return pc


## 零重複配置快取鍵帽樣式（僅 4 組常駐 StyleBoxFlat）
static func apply_transparent_keycap_style(pc: PanelContainer, dark_bg: bool, highlighted: bool) -> void:
	if pc == null:
		return
	var k := (2 if dark_bg else 0) + (1 if highlighted else 0)
	if not _cached_keycap_styles.has(k):
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		if dark_bg:
			sb.border_color = GOLD_LIGHT if highlighted else Color(0.95, 0.93, 0.87, 0.65)
		else:
			sb.border_color = ACCENT if highlighted else Color(0.20, 0.30, 0.36, 0.44)
		sb.set_border_width_all(1)
		sb.border_width_bottom = 2
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 7
		sb.content_margin_right = 7
		sb.content_margin_top = 1
		sb.content_margin_bottom = 2
		_cached_keycap_styles[k] = sb
	pc.add_theme_stylebox_override("panel", _cached_keycap_styles[k] as StyleBoxFlat)
	if pc.has_node("KeyLabel"):
		var kl := pc.get_node("KeyLabel") as Label
		kl.add_theme_color_override("font_color", (GOLD_LIGHT if highlighted else IVORY) if dark_bg else (ACCENT_DEEP if highlighted else INK))
		apply_text_halo(kl, dark_bg, false)


## 青玉實心立體鍵帽（零重複配置快取，專屬 [Space] 執起／安放器物）
static func apply_jade_keycap_style(pc: PanelContainer, active: bool) -> void:
	if pc == null:
		return
	if not active:
		apply_transparent_keycap_style(pc, false, false)
		return
	if _cached_jade_active_sb == null:
		var sb := StyleBoxFlat.new()
		sb.set_border_width_all(1)
		sb.border_width_bottom = 3
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		sb.bg_color = JADE
		sb.border_color = JADE_DEEP
		sb.shadow_color = Color(JADE.r, JADE.g, JADE.b, 0.24)
		sb.shadow_size = 5
		sb.shadow_offset = Vector2(0, 1)
		_cached_jade_active_sb = sb
	if pc.has_node("KeyLabel"):
		var kl := pc.get_node("KeyLabel") as Label
		kl.add_theme_color_override("font_color", Color("#FFFDF8"))
		kl.add_theme_constant_override("outline_size", 0)
		kl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	pc.add_theme_stylebox_override("panel", _cached_jade_active_sb)


static func make_seal(ch: String, size_px: int = 28, col: Color = ACCENT) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(size_px, size_px)
	pc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pc.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r, col.g, col.b, 0.08)
	sb.border_color = col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 2
	sb.content_margin_right = 2
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	pc.add_theme_stylebox_override("panel", sb)

	var lbl := Label.new()
	lbl.text = ch
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FontKit.kai())
	lbl.add_theme_font_size_override("font_size", int(size_px * 0.56))
	lbl.add_theme_color_override("font_color", col)
	pc.add_child(lbl)
	return pc


static func make_divider() -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(0.68, 0.52, 0.30, 0.28)
	line.custom_minimum_size = Vector2(0, 1)
	return line
