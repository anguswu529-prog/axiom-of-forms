class_name GameplayHUD
extends Control
## 關卡遊玩期無白底畫意 HUD：僅關卡詩詞採毛筆書法直書於天幕，其餘原字無白底浮現，青玉 [Space] 與硃砂 [Q] 雙色分流

signal undo_requested
signal redo_requested
signal reset_requested
signal back_to_chapters_requested
signal back_to_title_requested
signal overview_toggle_requested
signal stay_on_summit_requested
signal challenge_non_master_requested

var _level: Dictionary = {}
var _active_chapter_id: int = 1
var _last_colophon_sig: String = ""
var _last_hud_sig: String = ""
var _hint_stage: int = 0
var _in_summit: bool = false
var _dark_sky: bool = false
var _dark_right: bool = false
var _dark_tr: bool = false
var _custom_is_verify: bool = false
var _epilogue_speedrun_ms: int = 0

var _hud_chrome: Control
var _colophon_panel: PanelContainer
var _colophon_tween: Tween
var _colophon_divider: ColorRect
var _rule_row: HBoxContainer
var _lbl_chapter: Label
var _lbl_poem: Label
var _lbl_rule_tag: Label
var _lbl_rule: Label

var _btn_overview: Button
var _btn_undo: Button
var _btn_redo: Button
var _btn_hint: Button
var _btn_reset: Button
var _btn_scroll: Button
var _lbl_speedrun: Label
var _ascension_axis: _AscensionAxis

# 底部無白底直接浮現操作底座
var _lbl_status: Label
var _lbl_state_badge: Label
var _lbl_actions: Label
var _cap_move: PanelContainer
var _lbl_move_desc: Label
var _sep_space: ColorRect
var _cap_space: PanelContainer
var _lbl_space_desc: Label
var _sep_q: ColorRect
var _q_law_box: HBoxContainer
var _cap_q: PanelContainer
var _cap_q_lbl: Label
var _q_cap_style: StyleBoxFlat
var _lbl_q_desc: Label
var _q_unpressed: bool = true
var _q_ready: bool = true
var _hud_t: float = 0.0
var _colophon_hold_timer: float = 0.0
var _status_timer: float = 0.0

var _banner_panel: PanelContainer
var _banner_seal_slot: CenterContainer
var _banner_head: Label
var _banner_sub: Label
var _banner_timer: float = 0.0
var _banner_duration: float = 4.6

var _hint_overlay: PanelContainer
var _hint_title: Label
var _btn_hint_next: Button
var _hint_body: Label
var _btn_more_hint: Button
var _btn_close_hint: Button

var _epilogue_overlay: Control
var _epilogue_title: Label
var _epilogue_stats: Label
var _epilogue_true_panel: PanelContainer
var _epilogue_true_lbl: Label
var _epilogue_cred: Label
var _btn_epilogue_stay: Button
var _btn_epilogue_challenge: Button
var _btn_epilogue_home: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_floating_hud()
	_build_seamless_banner()
	_build_hint_overlay()
	_build_epilogue_overlay()
	GameState.settings_changed.connect(_on_settings_changed)
	GameState.input_device_changed.connect(_on_input_device_changed)
	_apply_font_scale_live()
	_apply_input_device_prompts()
	visible = false


func _on_settings_changed() -> void:
	_last_hud_sig = ""
	_last_colophon_sig = ""
	_apply_font_scale_live()
	_apply_input_device_prompts()
	_apply_rule_hint_visibility()
	if _in_summit:
		set_summit_mode(true)
	elif not _level.is_empty():
		_apply_colophon_content(_level)
	if not _level.is_empty():
		_sync_par_and_badge_visibility()
	if _hint_overlay != null and _hint_overlay.visible:
		_refresh_hint_text()


func _sync_par_and_badge_visibility() -> void:
	if _lbl_state_badge != null:
		_lbl_state_badge.visible = _in_summit or GameState.rule_hint_mode == "explicit"
	if _lbl_actions != null:
		_lbl_actions.visible = (not _in_summit) and GameState.show_par_challenge


func _on_input_device_changed(_use_gamepad: bool) -> void:
	_last_hud_sig = ""
	_apply_input_device_prompts()


func _apply_rule_hint_visibility() -> void:
	var show_rule := _in_summit or GameState.rule_hint_mode == "explicit"
	if _colophon_divider != null:
		_colophon_divider.visible = show_rule
	if _rule_row != null:
		_rule_row.visible = show_rule
	if show_rule and _colophon_panel != null and _banner_timer <= 0.0:
		_colophon_panel.modulate.a = 1.0
	_sync_par_and_badge_visibility()


func _set_cap_text(pc: PanelContainer, txt: String) -> void:
	if pc != null and pc.has_node("KeyLabel"):
		(pc.get_node("KeyLabel") as Label).text = txt


func _set_shortcut_key(btn: Button, key_txt: String, label_txt: String, accent_style: bool) -> void:
	if btn == null or not btn.has_node("Row"):
		return
	var row := btn.get_node("Row")
	if row.has_node("Cap"):
		var cap := row.get_node("Cap") as PanelContainer
		_set_cap_text(cap, key_txt)
	if row.has_node("Lbl"):
		(row.get_node("Lbl") as Label).text = label_txt
	var char_w := 8.2 if GameState.locale == "en" else 15.0
	btn.custom_minimum_size = Vector2(float(key_txt.length()) * 7.2 + float(label_txt.length()) * char_w + 26.0, 32.0)
	UiStyleKit.apply_floating_shortcut_tone(btn, _dark_tr, accent_style)


func set_custom_play_context(is_verify: bool) -> void:
	_custom_is_verify = is_verify
	_apply_input_device_prompts()


func _apply_input_device_prompts() -> void:
	var gp := GameState.use_gamepad_prompts
	var is_custom := bool(_level.get("is_custom", false))
	_set_cap_text(_cap_move, "LS" if gp else "WASD")
	_set_cap_text(_cap_space, "A" if gp else "Space")
	if _cap_q_lbl != null:
		_cap_q_lbl.text = "X" if gp else "Q"
	_set_shortcut_key(_btn_overview, "LB" if gp else "Tab", LocKit.tr_text("俯瞰"), false)
	_set_shortcut_key(_btn_undo, "B" if gp else "Z", LocKit.tr_text("悔步"), false)
	_set_shortcut_key(_btn_redo, "RB" if gp else "Y", LocKit.tr_text("重做"), false)
	_set_shortcut_key(_btn_hint, "Y" if gp else "H", LocKit.tr_text("提示"), false)
	if _btn_hint != null:
		_btn_hint.visible = not is_custom
	_set_shortcut_key(_btn_reset, "View" if gp else "R", LocKit.tr_text("重來"), false)
	var esc_lbl := LocKit.tr_text(("返回編輯" if _custom_is_verify else "回工坊") if is_custom else "選單")
	_set_shortcut_key(_btn_scroll, "Menu" if gp else "Esc", esc_lbl, true)
	if _btn_epilogue_stay != null:
		_set_shortcut_key(_btn_epilogue_stay, "X" if gp else "W", LocKit.tr_text("留駐雲頂漫步"), false)
	if _btn_epilogue_challenge != null:
		_set_shortcut_key(_btn_epilogue_challenge, "Y" if gp else "C", LocKit.tr_text("挑戰未達妙手之境"), false)
	if _btn_epilogue_home != null:
		_set_shortcut_key(_btn_epilogue_home, "A" if gp else "Enter", LocKit.tr_text("歸返主標題"), true)
	if _hint_title != null:
		_hint_title.text = LocKit.tr_text("題意三階點撥")
	if _btn_hint_next != null:
		_set_shortcut_key(_btn_hint_next, "Y" if gp else "H", LocKit.tr_text("下一階／收起"), false)
	if _btn_close_hint != null:
		_btn_close_hint.text = LocKit.tr_text("收起")
	if _lbl_rule_tag != null:
		_lbl_rule_tag.text = LocKit.tr_text("本境法則｜")


func set_speedrun_display(active: bool, elapsed_ms: int) -> void:
	if _lbl_speedrun == null:
		return
	var show_sr := active and GameState.speedrun_timer_enabled and not bool(_level.get("is_custom", false))
	_lbl_speedrun.visible = show_sr
	if show_sr:
		var sr_lbl := "Speedrun " if GameState.locale == "en" else ("RTA " if GameState.locale == "ja" else "速通計時　")
		_lbl_speedrun.text = "%s%s" % [sr_lbl, ForgeSchema.format_time_ms(elapsed_ms)]


func set_epilogue_speedrun_ms(ms: int) -> void:
	_epilogue_speedrun_ms = maxi(0, ms)


func _apply_font_scale_live() -> void:
	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	if _lbl_chapter != null:
		_lbl_chapter.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
	if _lbl_poem != null:
		_lbl_poem.add_theme_font_size_override("font_size", int(round(23.0 * fs)))
	if _lbl_rule_tag != null:
		_lbl_rule_tag.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
	if _lbl_rule != null:
		_lbl_rule.add_theme_font_size_override("font_size", int(round(12.5 * fs)))
	if _lbl_status != null:
		_lbl_status.add_theme_font_size_override("font_size", int(round(12.0 * fs)))
	if _lbl_move_desc != null:
		_lbl_move_desc.add_theme_font_size_override("font_size", int(round(12.0 * fs)))
	if _lbl_space_desc != null:
		_lbl_space_desc.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
	if _lbl_q_desc != null:
		_lbl_q_desc.add_theme_font_size_override("font_size", int(round(15.0 * fs)))
	if _lbl_state_badge != null:
		_lbl_state_badge.add_theme_font_size_override("font_size", int(round(12.0 * fs)))
	if _lbl_actions != null:
		_lbl_actions.add_theme_font_size_override("font_size", int(round(12.0 * fs)))
	if _hint_body != null:
		_hint_body.add_theme_font_size_override("font_size", int(round(13.0 * fs)))


func _process(delta: float) -> void:
	_hud_t += delta
	if visible and _hud_chrome.visible:
		if _cap_q != null and _q_law_box != null and _q_law_box.is_visible_in_tree() and _q_ready and _q_unpressed:
			_refresh_q_keycap_pulse()
		if _ascension_axis != null:
			_ascension_axis.tick(_hud_t)
	if _status_timer > 0.0 and _lbl_status != null:
		_status_timer = maxf(0.0, _status_timer - delta)
		_lbl_status.modulate.a = clampf(_status_timer / 0.55, 0.0, 1.0)
		_lbl_status.visible = _status_timer > 0.01
	if _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		var elapsed := _banner_duration - _banner_timer
		var alpha := 1.0
		if _banner_timer < 0.75:
			alpha = clampf(_banner_timer / 0.75, 0.0, 1.0)
		elif elapsed < 0.22:
			alpha = clampf(elapsed / 0.22, 0.0, 1.0)
		_banner_panel.modulate.a = alpha
		_banner_panel.visible = _banner_timer > 0.01
		# 嚴格互斥：橫幅顯示期間完全隱藏左上題款，杜絕任何文字重疊疊影
		if _colophon_panel != null:
			_colophon_panel.modulate.a = 0.0
	elif _banner_panel.visible:
		_banner_panel.visible = false
	# 沉浸模式（預設 quiet）：書法詩詞進境浮現 3.8 秒後溫柔淡出還畫布於風景；常駐模式（explicit）或雲頂則維持常顯；自訂工坊試玩由頂部計時條承載故隱藏題款
	if _banner_timer <= 0.0 and _colophon_panel != null and (_colophon_tween == null or not _colophon_tween.is_running()):
		if bool(_level.get("is_custom", false)):
			_colophon_panel.modulate.a = 0.0
		else:
			var keep_colophon := _in_summit or GameState.rule_hint_mode == "explicit"
			if keep_colophon:
				_colophon_panel.modulate.a = 1.0
			elif _colophon_hold_timer > 0.0:
				_colophon_hold_timer = maxf(0.0, _colophon_hold_timer - delta)
				_colophon_panel.modulate.a = clampf(_colophon_hold_timer / 0.9, 0.0, 1.0)
			else:
				_colophon_panel.modulate.a = 0.0


## 零進關白幕：立即呈現實景庭院，書法詩詞浮現後於沉浸模式溫柔淡出留白
func bind_level(lv: Dictionary) -> void:
	_level = lv
	_last_colophon_sig = ""
	_last_hud_sig = ""
	_hint_stage = 0
	_in_summit = false
	visible = true
	_hud_chrome.visible = true
	_set_extra_keycaps_visible(true)
	_lbl_move_desc.text = LocKit.tr_text("移動")
	UiStyleKit.apply_transparent_keycap_style(_cap_move, false, false)
	_hint_overlay.visible = false
	_epilogue_overlay.visible = false

	_apply_colophon_content(lv)
	_apply_input_device_prompts()
	var is_custom := bool(lv.get("is_custom", false))
	if _ascension_axis != null:
		_ascension_axis.visible = not is_custom
	if _banner_panel != null:
		_banner_panel.offset_top = 74 if is_custom else 18
	var par_n := int(lv.get("par_actions", 8))
	_lbl_status.text = ""
	_lbl_status.visible = false
	_status_timer = 0.0
	if GameState.locale == "en":
		_lbl_actions.text = "Steps 0 / Par %d" % par_n
	elif GameState.locale == "ja":
		_lbl_actions.text = "手数 0 ／ 基準 %d" % par_n
	else:
		_lbl_actions.text = "步數 0 ／ 基準 %d" % par_n
	_lbl_actions.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
	_colophon_hold_timer = 0.0 if is_custom else 4.2
	_sync_par_and_badge_visibility()

	if _colophon_panel != null:
		if _colophon_tween != null and _colophon_tween.is_valid():
			_colophon_tween.kill()
		_colophon_panel.modulate.a = 0.0
		if not is_custom:
			_colophon_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_colophon_tween.tween_property(_colophon_panel, "modulate:a", 1.0, 0.36)


func snap_hud_now(faded_immersion: bool = false) -> void:
	if _colophon_tween != null and _colophon_tween.is_valid():
		_colophon_tween.kill()
	if _colophon_panel != null:
		if faded_immersion and GameState.rule_hint_mode == "quiet" and not _in_summit:
			_colophon_hold_timer = 0.0
			_colophon_panel.modulate.a = 0.0
		else:
			_colophon_hold_timer = 4.2
			_colophon_panel.modulate.a = 1.0
	if _lbl_status != null:
		_lbl_status.visible = false
		_status_timer = 0.0


func _format_calligraphy_poem(raw_quote: String) -> String:
	if GameState.locale == "en":
		if raw_quote.length() <= 26:
			return "\"%s\"" % raw_quote
		var semi_en := raw_quote.find("; ")
		if semi_en > 0 and semi_en < raw_quote.length() - 3:
			return "\"%s;\n %s\"" % [raw_quote.substr(0, semi_en), raw_quote.substr(semi_en + 2)]
		var comma_en := raw_quote.find(", ")
		if comma_en > 8 and comma_en < raw_quote.length() - 4:
			return "\"%s,\n %s\"" % [raw_quote.substr(0, comma_en), raw_quote.substr(comma_en + 2)]
		var sp_en := raw_quote.find(" ", int(raw_quote.length() * 0.46))
		if sp_en > 0:
			return "\"%s\n %s\"" % [raw_quote.substr(0, sp_en), raw_quote.substr(sp_en + 1)]
		return "\"%s\"" % raw_quote
	if raw_quote.length() <= 15:
		return "「%s」" % raw_quote
	var semi := raw_quote.find("；")
	if semi > 0 and semi < raw_quote.length() - 2:
		return "「%s\n　%s」" % [raw_quote.substr(0, semi + 1), raw_quote.substr(semi + 1)]
	var c1 := raw_quote.find("，")
	if c1 > 0:
		var c2 := raw_quote.find("，", c1 + 1)
		if c2 > 0 and c2 < raw_quote.length() - 2:
			return "「%s\n　%s」" % [raw_quote.substr(0, c2 + 1), raw_quote.substr(c2 + 1)]
		return "「%s\n　%s」" % [raw_quote.substr(0, c1 + 1), raw_quote.substr(c1 + 1)]
	return "「%s」" % raw_quote


func _apply_colophon_content(lv: Dictionary) -> void:
	var new_cid := int(lv.get("id", 1))
	if new_cid != _active_chapter_id:
		_colophon_hold_timer = 4.2
		_hint_stage = 0
		if _hint_overlay != null:
			_hint_overlay.visible = false
	_active_chapter_id = new_cid
	var cid_c: int = int(lv.get("id", 1))
	var loc_t := LocKit.get_chapter_text(cid_c, "title", str(lv["title"]))
	var loc_q := LocKit.get_chapter_text(cid_c, "quote", str(lv["quote"]))
	if GameState.locale == "en":
		_lbl_chapter.text = "Realm %d · %s" % [cid_c, loc_t]
	else:
		_lbl_chapter.text = "%s・《%s》" % [lv["chapter_zh"], loc_t]
	_lbl_poem.text = _format_calligraphy_poem(loc_q)
	_lbl_rule.text = LocHints.get_rule_short(cid_c, str(lv.get("mode", "")), str(lv.get("dual_law", "")), str(lv.get("rule_short", "")))
	_apply_rule_hint_visibility()
	_apply_font_scale_live()
	_apply_sky_adaptive_tone(lv)


## 依真正的 sRGB 線性相對亮度（WCAG L_lin < 0.18）精準判定左上（含暖陽暈）、右上與右側中天明暗極性
static func _srgb_channel_linear(c: float) -> float:
	return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)


static func _relative_luminance(col: Color) -> float:
	return 0.2126 * _srgb_channel_linear(col.r) + 0.7152 * _srgb_channel_linear(col.g) + 0.0722 * _srgb_channel_linear(col.b)


func _apply_sky_adaptive_tone(lv: Dictionary) -> void:
	var pal: Dictionary = lv.get("palette", {})
	var st_c: Color = pal.get("sky_top", Color("#7EA0AA"))
	var sm_c: Color = pal.get("sky_mid", Color("#BFD3D3"))
	var sun_c: Color = pal.get("sun_tint", Color("#FFE6BD"))

	# 左上緊鄰 pastel_sky 日暈核心（uv≈0.18,0.09）：真實計入暖陽暈疊加後再算 WCAG 線性亮度
	var approx_tl: Color = st_c.lerp(sm_c, 0.22).lerp(sun_c, 0.44)
	_dark_sky = _relative_luminance(approx_tl) < 0.18

	# 右上遠離日暈（uv≈0.88,0.05）：貼合 pastel_sky 著色器純天幕漸層亮度，閾值 0.28 確保中暗天幕（Ch20/Ch30）高對比可讀
	var approx_tr: Color = st_c.lerp(sm_c, 0.18)
	_dark_tr = _relative_luminance(approx_tr) < 0.28

	# 右側中天（供右側十境登高微星軸自動適應天色極性；中暗暮色如第捌章亦切為月白淨字）
	var approx_rm: Color = st_c.lerp(sm_c, 0.45)
	_dark_right = _relative_luminance(approx_rm) < 0.30

	if _dark_sky:
		_lbl_chapter.add_theme_color_override("font_color", Color("#FFE6A6"))
		_lbl_poem.add_theme_color_override("font_color", Color("#FFFFFF"))
		_lbl_rule_tag.add_theme_color_override("font_color", Color("#FFE6A6"))
		_lbl_rule.add_theme_color_override("font_color", Color("#F8F6F0"))
		_colophon_divider.color = Color(0.98, 0.92, 0.76, 0.38)
	else:
		_lbl_chapter.add_theme_color_override("font_color", Color("#7A2416"))
		_lbl_poem.add_theme_color_override("font_color", Color("#122028"))
		_lbl_rule_tag.add_theme_color_override("font_color", Color("#154640"))
		_lbl_rule.add_theme_color_override("font_color", Color("#162832"))
		_colophon_divider.color = Color(0.18, 0.28, 0.34, 0.28)

	UiStyleKit.apply_text_halo(_lbl_chapter, _dark_sky, false)
	UiStyleKit.apply_text_halo(_lbl_poem, _dark_sky, true)
	UiStyleKit.apply_text_halo(_lbl_rule_tag, _dark_sky, false)
	UiStyleKit.apply_text_halo(_lbl_rule, _dark_sky, false)

	UiStyleKit.apply_floating_shortcut_tone(_btn_overview, _dark_tr, false)
	UiStyleKit.apply_floating_shortcut_tone(_btn_undo, _dark_tr, false)
	if _btn_redo != null:
		UiStyleKit.apply_floating_shortcut_tone(_btn_redo, _dark_tr, false)
	UiStyleKit.apply_floating_shortcut_tone(_btn_hint, _dark_tr, false)
	UiStyleKit.apply_floating_shortcut_tone(_btn_reset, _dark_tr, false)
	UiStyleKit.apply_floating_shortcut_tone(_btn_scroll, _dark_tr, true)
	if _lbl_speedrun != null:
		_lbl_speedrun.add_theme_color_override("font_color", Color("#FFE6A6") if _dark_tr else UiStyleKit.ACCENT_DEEP)
		UiStyleKit.apply_text_halo(_lbl_speedrun, _dark_tr, false)
	if _ascension_axis != null:
		_ascension_axis.sync_progress(_active_chapter_id, _in_summit, _dark_right)


func set_undo_depth(depth: int) -> void:
	if _btn_undo != null:
		_btn_undo.modulate.a = 1.0 if depth > 0 else 0.56


func set_redo_depth(depth: int) -> void:
	if _btn_redo != null:
		_btn_redo.visible = depth > 0


func sync_cleared_map(cleared_map: Dictionary) -> void:
	if _ascension_axis != null:
		_ascension_axis.set_extra_cleared(cleared_map)


func clear_banner() -> void:
	_banner_timer = 0.0
	if _banner_panel != null:
		_banner_panel.visible = false
	if _colophon_panel != null:
		_colophon_panel.modulate.a = 1.0


func is_banner_active() -> bool:
	return _banner_timer > 0.01


func set_summit_mode(enabled: bool) -> void:
	_in_summit = enabled
	_apply_rule_hint_visibility()
	if _ascension_axis != null:
		_ascension_axis.sync_progress(_active_chapter_id, _in_summit, _dark_right)
	if enabled:
		clear_banner()
		snap_hud_now()
		_lbl_chapter.text = LocKit.tr_text("終章・雲頂藏經閣　《文境・方圓》")
		_lbl_poem.text = LocKit.tr_text("「三十境俱通，方圓自成。」")
		_lbl_rule.text = LocKit.tr_text("三十卷散墨重歸雲頂，步入中央登高壇封存全卷。")
		_lbl_status.text = LocKit.tr_text("三十境俱通，晨曦雲海豁然開朗。")
		_lbl_state_badge.text = LocKit.tr_text("雲頂登高台・萬象合璧")
		_lbl_actions.text = ""
		UiStyleKit.apply_transparent_keycap_style(_cap_move, false, true)
		_lbl_move_desc.text = LocKit.tr_text("步入登高壇")
		_set_extra_keycaps_visible(false)
	else:
		_last_colophon_sig = ""
		_last_hud_sig = ""
		_lbl_move_desc.text = LocKit.tr_text("移動")
		UiStyleKit.apply_transparent_keycap_style(_cap_move, false, false)
		_set_extra_keycaps_visible(true)
		if not _level.is_empty():
			_apply_colophon_content(_level)


func _set_extra_keycaps_visible(vis: bool) -> void:
	if _sep_space != null:
		_sep_space.visible = vis
	if _cap_space != null:
		_cap_space.visible = vis
	if _lbl_space_desc != null:
		_lbl_space_desc.visible = vis
	if _sep_q != null:
		_sep_q.visible = vis
	if _q_law_box != null:
		_q_law_box.visible = vis


func show_seamless_banner(seal_char: String, head_text: String, sub_text: String, duration: float = 4.6) -> void:
	if _in_summit:
		return
	if _colophon_tween != null and _colophon_tween.is_valid():
		_colophon_tween.kill()
	for c in _banner_seal_slot.get_children():
		c.queue_free()
	_banner_seal_slot.add_child(UiStyleKit.make_seal(seal_char, 28, UiStyleKit.ACCENT))
	_banner_head.text = head_text
	_banner_sub.text = sub_text
	_banner_head.add_theme_color_override("font_color", UiStyleKit.IVORY if _dark_sky else UiStyleKit.INK)
	_banner_sub.add_theme_color_override("font_color", UiStyleKit.GOLD_LIGHT if _dark_sky else UiStyleKit.ACCENT_DEEP)
	UiStyleKit.apply_text_halo(_banner_head, _dark_sky, true)
	UiStyleKit.apply_text_halo(_banner_sub, _dark_sky, false)
	_banner_duration = maxf(1.4, duration)
	_banner_timer = _banner_duration
	_banner_panel.visible = true
	_banner_panel.modulate.a = 0.0
	if _colophon_panel != null:
		_colophon_panel.modulate.a = 0.0


func update_state(lv: Dictionary, state: Dictionary, status_msg: String, frame_probe: Dictionary = {}) -> void:
	if _in_summit:
		return
	if not lv.is_empty():
		_level = lv
		var sig := "%d|%s|%s|%s|%s" % [int(lv.get("id", 1)), str(lv.get("title", "")), str(lv.get("quote", "")), GameState.rule_hint_mode, GameState.locale]
		if sig != _last_colophon_sig:
			_last_colophon_sig = sig
			_apply_colophon_content(lv)
	if _level.is_empty():
		return
	var acts := int(state.get("actions", 0))
	var par_n := int(_level.get("par_actions", 8))
	if GameState.locale == "en":
		_lbl_actions.text = "Steps %d / Par %d" % [acts, par_n]
	elif GameState.locale == "ja":
		_lbl_actions.text = "手数 %d ／ 基準 %d" % [acts, par_n]
	else:
		_lbl_actions.text = "步數 %d ／ 基準 %d" % [acts, par_n]
	_lbl_actions.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP if acts <= par_n else UiStyleKit.INK_SUB)
	_sync_par_and_badge_visibility()
	# 僅於明確錯誤阻擋或點撥提醒時短暫浮現提示（2.6 秒自動淡出），常態零囉嗦旁白！
	if status_msg != "" and (GameState.rule_hint_mode == "explicit" or status_msg.find("請") >= 0 or status_msg.find("回溯") >= 0 or status_msg.find("復位") >= 0 or status_msg.find("不可") >= 0 or status_msg.find("無法") >= 0):
		_lbl_status.text = LocLore.tr_status_msg(status_msg)
		_lbl_status.visible = true
		_lbl_status.modulate.a = 1.0
		_status_timer = 2.6
	_update_state_and_keycaps(state, frame_probe)


func _art_display_name(art: Dictionary) -> String:
	var aid: String = str(art.get("id", ""))
	match aid:
		"gui":
			return LocKit.tr_text("青銅圓規")
		"ju":
			return LocKit.tr_text("鎏金曲尺")
		"well_orb":
			return LocKit.tr_text("井心玉樞")
		"flower":
			return LocKit.tr_text("鏡月花")
		"taiji":
			return LocKit.tr_text("太極石")
		"leaf":
			return LocKit.tr_text("青葉")
		"pylon":
			return LocKit.tr_text("曲徑柱")
		"pier":
			return LocKit.tr_text("潮汐石")
		"censer":
			return LocKit.tr_text("鎮門爐")
		_:
			var raw: String = str(art.get("label", "器物"))
			for suf in ["・甲", "・乙", "・西", "・東", "・陽", "・陰"]:
				raw = raw.replace(suf, "")
			return LocKit.tr_text(raw)


func _update_state_and_keycaps(state: Dictionary, frame_probe: Dictionary = {}) -> void:
	var mode: String = str(_level.get("mode", ""))
	var cid: String = str(state.get("carrying_id", ""))
	var ppos: Vector2 = state["player_pos"]
	var cleared := bool(state.get("cleared", false))
	var has_artifacts := not (state.get("artifacts", []) as Array).is_empty()
	var probe_ok := bool(frame_probe.get("valid", false)) and str(frame_probe.get("mode", "")) == mode
	var pickable: Dictionary = {}
	var near_blk: Dictionary = {}
	if cid == "" and has_artifacts:
		pickable = frame_probe.get("pickable_art", {}) if probe_ok else SpatialRules.find_pickable_artifact(_level, state)
		if pickable.is_empty():
			near_blk = frame_probe.get("nearest_blocked", {}) if probe_ok else SpatialRules.find_nearest_artifact_in_reach(state)

	var mode_sig := ""
	var on_th_cached := false
	var g_open_cached := false
	var on_ring_cached := false
	var recast_cached: Dictionary = {"recast": false}
	var cast_cached: Dictionary = {}
	match mode:
		"fang_yuan", "grand_synthesis":
			mode_sig = "%s|%s" % [str(bool(state.get("ju_rotated", false))), str(bool(state.get("goal_unlocked", false)))]
		"well_sky":
			mode_sig = str(bool(state.get("well_wide", false)))
		"mirror_moon":
			mode_sig = str(state.get("mirror_axis", "horizontal"))
		"yin_yang":
			on_th_cached = SpatialRules.point_in_any_rect(ppos, _level.get("thresholds", []))
			mode_sig = "%s|%s" % [str(state.get("polarity", "you")), str(on_th_cached)]
		"leaf_blind":
			mode_sig = str(state.get("sun_side", "east"))
		"winding_path":
			mode_sig = "R" if float(state.get("curve_sign", 1.0)) < 0.0 else "L"
		"tide_stones":
			mode_sig = str(bool(state.get("tide_low", false)))
		"split_unite":
			g_open_cached = bool(state.get("gate_open", false)) or SpatialRulesExt.are_plates_satisfied(_level, state)
			mode_sig = "%s|%s" % [str(bool(state.get("split_active", false))), str(g_open_cached)]
		"wormhole_fold":
			var hs_s := bool(state.get("has_sun", false))
			var hm_s := bool(state.get("has_moon", false))
			var pr_s := float(_level.get("portal_radius", 32.0))
			on_ring_cached = hs_s and hm_s and (ppos.distance_to(state["portal_sun"] as Vector2) <= pr_s or ppos.distance_to(state["portal_moon"] as Vector2) <= pr_s)
			var fp_recast: Dictionary = frame_probe.get("recast_intent", {}) if probe_ok else {}
			var fp_cast: Dictionary = frame_probe.get("portal_cast", {}) if probe_ok else {}
			recast_cached = fp_recast if not fp_recast.is_empty() else (SpatialRulesExt.check_wormhole_recast_intent(_level, state) if on_ring_cached else {"recast": false})
			cast_cached = fp_cast if not fp_cast.is_empty() else SpatialRulesExt.get_portal_cast_target(_level, state)
			mode_sig = "%s|%s|%s|%s|%s" % [str(hs_s), str(hm_s), str(on_ring_cached), str(bool(recast_cached.get("recast", false))), str(bool(cast_cached.get("valid", false)))]

	var rx: String = str(_level.get("reaction", ""))
	var has_tt: bool = _level.has("turntable")
	var on_tt_sw := false
	var tt_rot := int(state.get("turntable_rot", 0))
	if has_tt:
		var tt_d: Dictionary = _level["turntable"]
		var sw_p: Vector2 = tt_d.get("switch_pos", tt_d.get("center", Vector2(480, 280)))
		on_tt_sw = ppos.distance_to(sw_p) <= 56.0
	var sun_rad := (rx == "sun_portal") and SpatialRulesReactions.is_sun_portal_radiating(_level, state)
	var raft_w := false
	if rx == "weighted_raft":
		for rr_h in _level.get("high_tide_rafts", []):
			if SpatialRulesReactions.is_raft_weighted(state, rr_h as Rect2):
				raft_w = true
				break
	var near_mono_sig := false
	if rx == "push_monoliths":
		for a_ms in state.get("artifacts", []):
			if bool(a_ms.get("pushable", false)) and ppos.distance_to(a_ms["pos"] as Vector2) <= 64.0:
				near_mono_sig = true
				break
	var on_bridge := not (_level["bounds"] as Rect2).has_point(ppos)
	var hud_sig := "%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%d|%s|%s|%s|%s|%s" % [
		mode, cid, str(cleared), str(on_bridge), str(_in_summit), str(GameState.use_gamepad_prompts),
		str(int(state.get("q_uses", 0)) == 0), str(int(state.get("carry_uses", 0)) == 0),
		str(pickable.get("id", "")), str(near_blk.get("id", "")), mode_sig,
		rx, str(on_tt_sw), tt_rot, str(bool(state.get("tide_low", false))), str(sun_rad), str(raft_w),
		str(bool(state.get("gate_open", false))), str(near_mono_sig)
	]
	if hud_sig == _last_hud_sig:
		return
	_last_hud_sig = hud_sig

	if on_bridge and not _in_summit:
		_set_extra_keycaps_visible(false)
		_lbl_move_desc.text = LocKit.tr_text("移動・北行渡雲橋")
		UiStyleKit.apply_transparent_keycap_style(_cap_move, false, true)
	elif not _in_summit:
		_set_extra_keycaps_visible(true)
		_lbl_move_desc.text = LocKit.tr_text("移動・北行渡雲橋" if cleared else "移動")
		UiStyleKit.apply_transparent_keycap_style(_cap_move, false, cleared)

	var hold_txt := LocKit.tr_text("空手")
	if cid != "":
		var cart := SpatialRules.find_artifact(state, cid)
		var cname := _art_display_name(cart)
		hold_txt = "%s%s" % [LocKit.tr_text("已執"), cname]
		_lbl_space_desc.text = "%s%s" % [LocKit.tr_text("安放・"), cname]
		_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
		UiStyleKit.apply_jade_keycap_style(_cap_space, true)
	elif has_artifacts:
		if not pickable.is_empty():
			var pname := _art_display_name(pickable)
			_lbl_space_desc.text = "%s%s" % [LocKit.tr_text("執起・"), pname]
			_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
			UiStyleKit.apply_jade_keycap_style(_cap_space, true)
		else:
			if not near_blk.is_empty():
				_lbl_space_desc.text = LocKit.tr_text("移步可執起")
				_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.INK_SUB)
				UiStyleKit.apply_jade_keycap_style(_cap_space, false)
			elif int(state.get("carry_uses", 0)) == 0 and not cleared:
				_lbl_space_desc.text = LocKit.tr_text("近身執起器物")
				_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
				UiStyleKit.apply_jade_keycap_style(_cap_space, true)
			else:
				_lbl_space_desc.text = LocKit.tr_text("執起／安放")
				_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.INK)
				UiStyleKit.apply_jade_keycap_style(_cap_space, false)
	else:
		_lbl_space_desc.text = LocKit.tr_text("執起／安放")
		_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.INK)
		UiStyleKit.apply_jade_keycap_style(_cap_space, false)

	var sep_dot := " · " if GameState.locale == "en" else "　｜　"
	var gate_suffix := ("%s%s" % [sep_dot, LocKit.tr_text("北門雲橋已通")]) if cleared else ""
	var q_key_name := "X" if GameState.use_gamepad_prompts else "Q"
	_q_unpressed = int(state.get("q_uses", 0)) == 0 and not cleared
	_q_ready = true

	match mode:
		"fang_yuan":
			var jrot := LocKit.tr_text("斜菱 45°") if bool(state.get("ju_rotated", false)) else LocKit.tr_text("正方 0°")
			var gate := LocKit.tr_text("北門雲橋已通") if cleared else LocKit.tr_text("方圓已合" if bool(state.get("goal_unlocked", false)) else "方圓待合")
			_lbl_state_badge.text = "%s%s%s%s%s" % [hold_txt, sep_dot, jrot, sep_dot, gate]
			_lbl_q_desc.text = LocKit.tr_text("轉正方 0°" if bool(state.get("ju_rotated", false)) else "轉曲尺 45°")
			_q_ready = true
		"well_sky":
			var is_w := bool(state.get("well_wide", false))
			var wr := LocKit.tr_text("廣視（闊天）" if is_w else "窄觀（窺井）")
			var orb_st := LocKit.tr_text("玉樞隨身" if cid == "well_orb" else "玉樞定錨")
			_lbl_state_badge.text = "%s%s%s%s" % [orb_st, sep_dot, wr, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("收窄視域" if is_w else "展闊視域")
			_q_ready = true
		"mirror_moon":
			var is_v := str(state.get("mirror_axis", "horizontal")) == "vertical"
			var ax := LocKit.tr_text("豎鏡（左右映）" if is_v else "橫鏡（上下映）")
			_lbl_state_badge.text = "%s%s%s%s" % [hold_txt, sep_dot, ax, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("轉橫水鏡" if is_v else "轉豎銅鏡")
			_q_ready = true
		"yin_yang":
			var is_wu := str(state.get("polarity", "you")) == "wu"
			var pol := LocKit.tr_text("反轉態（青石為路）" if is_wu else "常態（素石為路）")
			var th_hint := ("%s (%s)" % [LocKit.tr_text("已立轉樞"), q_key_name]) if on_th_cached else ("%s (%s)" % [LocKit.tr_text("踏金檻"), q_key_name])
			_lbl_state_badge.text = "%s%s%s%s%s%s" % [hold_txt, sep_dot, pol, sep_dot, th_hint, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("翻轉空間")
			_q_ready = on_th_cached
		"leaf_blind":
			var is_west := str(state.get("sun_side", "east")) == "west"
			var s_txt := LocKit.tr_text("西斜日照" if is_west else "東昇日照")
			_lbl_state_badge.text = "%s%s%s%s" % [hold_txt, sep_dot, s_txt, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("切東昇日" if is_west else "切西斜日")
			_q_ready = true
		"winding_path":
			var is_right := float(state.get("curve_sign", 1.0)) < 0.0
			var c_txt := LocKit.tr_text("右彎東弧" if is_right else "左彎西弧")
			_lbl_state_badge.text = "%s%s%s%s" % [hold_txt, sep_dot, c_txt, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("轉左彎西弧" if is_right else "轉右彎東弧")
			_q_ready = true
		"tide_stones":
			var is_low := bool(state.get("tide_low", false))
			var t_txt := LocKit.tr_text("退潮（水落石出）" if is_low else "漲潮（浮筏升起）")
			_lbl_state_badge.text = "%s%s%s%s" % [hold_txt, sep_dot, t_txt, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("漲潮" if is_low else "退潮")
			_q_ready = true
		"split_unite":
			var is_split := bool(state.get("split_active", false))
			var sp_txt := LocKit.tr_text("分影同行中" if is_split else "真身合一")
			var g_txt := LocKit.tr_text("北門已開" if g_open_cached else "雙樞待鎮")
			_lbl_state_badge.text = "%s%s%s%s%s%s" % [hold_txt, sep_dot, sp_txt, sep_dot, g_txt, gate_suffix]
			_lbl_q_desc.text = LocKit.tr_text("合二為一" if is_split else "一分為二")
			_q_ready = true
		"wormhole_fold":
			var has_sun := bool(state.get("has_sun", false))
			var has_moon := bool(state.get("has_moon", false))
			var ring_txt := LocKit.tr_text("雙環已聯" if (has_sun and has_moon) else ("陽環已定" if has_sun else "未設玉環"))
			_lbl_state_badge.text = "%s%s" % [ring_txt, gate_suffix]
			_lbl_space_desc.text = LocKit.tr_text("重設陽環" if has_sun else "定暖陽環")
			_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP if not has_sun else UiStyleKit.INK)
			UiStyleKit.apply_jade_keycap_style(_cap_space, not has_sun)
			if bool(recast_cached.get("recast", false)):
				_lbl_q_desc.text = LocKit.tr_text("投新月環")
				_q_ready = true
			else:
				_lbl_q_desc.text = LocKit.tr_text("縮地摺疊" if on_ring_cached else "投清月環")
				_q_ready = on_ring_cached or bool(cast_cached.get("valid", false))
		"grand_synthesis":
			var jrot2 := LocKit.tr_text("45°・橫天鏡" if bool(state.get("ju_rotated", false)) else "0°・豎天鏡")
			var gate2 := LocKit.tr_text("雲頂雲橋已通") if cleared else LocKit.tr_text("萬象歸一" if bool(state.get("goal_unlocked", false)) else "方圓待合")
			_lbl_state_badge.text = "%s%s%s%s%s" % [hold_txt, sep_dot, jrot2, sep_dot, gate2]
			_lbl_q_desc.text = LocKit.tr_text("轉尺切豎鏡" if bool(state.get("ju_rotated", false)) else "轉尺切橫鏡")
			_q_ready = true

	# v3.0.0 九大跨法則反應專屬鍵帽與狀態覆寫
	if rx == "push_monoliths":
		var near_mono := false
		for a_m in state.get("artifacts", []):
			if bool(a_m.get("pushable", false)) and ppos.distance_to(a_m["pos"] as Vector2) <= 64.0:
				near_mono = true
				break
		_lbl_space_desc.text = LocKit.tr_text("推碑")
		_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP if near_mono else UiStyleKit.INK)
		UiStyleKit.apply_jade_keycap_style(_cap_space, near_mono)
		var g_m := LocKit.tr_text("北門已開" if bool(state.get("gate_open", false)) else "雙樞待鎮")
		_lbl_state_badge.text = "%s%s%s" % [_lbl_state_badge.text, sep_dot, g_m]
	elif rx == "echo_anti_tide":
		var is_lt := bool(state.get("tide_low", false))
		_lbl_space_desc.text = LocKit.tr_text("漲潮" if is_lt else "退潮")
		_lbl_space_desc.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
		UiStyleKit.apply_jade_keycap_style(_cap_space, true)
		var sp_e := LocKit.tr_text("分影同行中" if bool(state.get("split_active", false)) else "真身合一")
		var td_e := LocKit.tr_text("退潮" if is_lt else "漲潮")
		var gt_e := LocKit.tr_text("北門已開" if g_open_cached else "雙樞待鎮")
		_lbl_state_badge.text = "%s%s%s%s%s%s" % [sp_e, sep_dot, td_e, sep_dot, gt_e, gate_suffix]
	elif rx == "echo_yin_yang":
		var sp_y := LocKit.tr_text("分影同行中" if bool(state.get("split_active", false)) else "真身合一")
		var gt_y := LocKit.tr_text("北門已開" if g_open_cached else "雙樞待鎮")
		_lbl_state_badge.text = "%s%s%s%s" % [sp_y, sep_dot, gt_y, gate_suffix]
	elif rx == "sun_portal" and sun_rad:
		_lbl_state_badge.text = "%s%s%s" % [_lbl_state_badge.text, sep_dot, LocKit.tr_text("引陽燃橋")]
	elif rx == "weighted_raft" and raft_w:
		_lbl_state_badge.text = "%s%s%s" % [_lbl_state_badge.text, sep_dot, LocKit.tr_text("香鼎鎮筏")]
	if has_tt:
		var deg_tt := (tt_rot % 4) * 90
		_lbl_state_badge.text = "%s%s%d°" % [_lbl_state_badge.text, sep_dot, deg_tt]
		if on_tt_sw:
			_lbl_q_desc.text = LocKit.tr_text("轉動石盤")
			_q_ready = true

	_refresh_q_keycap_pulse()


func show_epilogue(total_actions: int, master_count: int = 0) -> void:
	_hint_overlay.visible = false
	clear_banner()
	_hud_chrome.visible = false
	var sec_cnt := GameState.get_secrets_count()
	var sec_suffix := ("　｜　尋得隱藏殘頁 %d／%d" % [sec_cnt, GameState.TOTAL_CHAPTERS]) if sec_cnt > 0 else ""
	var sr_suffix := ("　｜　全境速通 %s" % ForgeSchema.format_time_ms(_epilogue_speedrun_ms)) if _epilogue_speedrun_ms > 0 else ""
	if GameState.locale == "en":
		var par_en := (" · Par %d/%d" % [master_count, GameState.TOTAL_CHAPTERS]) if GameState.show_par_challenge else ""
		var sr_en := (" · Speedrun %s" % ForgeSchema.format_time_ms(_epilogue_speedrun_ms)) if _epilogue_speedrun_ms > 0 else ""
		_epilogue_stats.text = "All %d Realms Cleared · %d Actions%s · Secrets %d/%d%s" % [GameState.TOTAL_CHAPTERS, maxi(1, total_actions), par_en, sec_cnt, GameState.TOTAL_CHAPTERS, sr_en]
	elif GameState.locale == "ja":
		var par_ja := ("　｜　妙手 %d／%d" % [master_count, GameState.TOTAL_CHAPTERS]) if GameState.show_par_challenge else ""
		var sr_ja := ("　｜　速通 %s" % ForgeSchema.format_time_ms(_epilogue_speedrun_ms)) if _epilogue_speedrun_ms > 0 else ""
		_epilogue_stats.text = "全%d境踏破　｜　操作 %d 回%s　｜　隠し残頁 %d／%d%s" % [GameState.TOTAL_CHAPTERS, maxi(1, total_actions), par_ja, sec_cnt, GameState.TOTAL_CHAPTERS, sr_ja]
	elif GameState.show_par_challenge:
		_epilogue_stats.text = "三十頁手札已歸雲海之巔　｜　全旅操作 %d 次　｜　妙手 %d／%d 境%s%s" % [maxi(1, total_actions), master_count, GameState.TOTAL_CHAPTERS, sec_suffix, sr_suffix]
	else:
		_epilogue_stats.text = "風吹散的手札悉數找回・雲海長橋已連成一卷%s%s" % [sec_suffix, sr_suffix]
	if _epilogue_true_panel != null:
		_epilogue_true_panel.visible = sec_cnt >= GameState.TOTAL_CHAPTERS
	if _btn_epilogue_challenge != null:
		_btn_epilogue_challenge.visible = GameState.show_par_challenge and master_count < GameState.TOTAL_CHAPTERS
	if _epilogue_title != null:
		_epilogue_title.text = LocKit.tr_text("三十境俱通・方圓自成")
	if _epilogue_true_lbl != null:
		_epilogue_true_lbl.text = LocKit.tr_text("◆ 合卷真結局・師長回信：「風並未吹散手札——是我將三十頁留給肯替舊規留白的人。\n此後山雲方圓，便交由你提筆造景。」")
	if _epilogue_cred != null:
		_epilogue_cred.text = LocKit.tr_text("《文境・方圓》AXIOM OF FORMS　｜　原創東方幾何空間解謎・感謝一路同行")
	_apply_input_device_prompts()
	_epilogue_overlay.visible = true


func hide_epilogue() -> void:
	_epilogue_overlay.visible = false
	_hud_chrome.visible = true


func is_challenge_button_visible() -> bool:
	return _epilogue_overlay.visible and _btn_epilogue_challenge != null and _btn_epilogue_challenge.visible


## H／Y 三段漸進式點撥循環：關閉 -> 一階微提示 -> 二階機制點撥 -> 三階完整思路 -> 收起
func toggle_hint() -> void:
	if _epilogue_overlay.visible or _in_summit:
		return
	var hints: Array = _level.get("hints", [])
	if hints.is_empty():
		return
	if _hint_overlay.visible:
		if _hint_stage < hints.size():
			_hint_stage += 1
			if PlaytestTelemetry != null:
				PlaytestTelemetry.record_hint(int(_level.get("id", 1)), _hint_stage)
			_refresh_hint_text()
			return
		_hint_overlay.visible = false
		return
	_colophon_hold_timer = 5.5
	if _colophon_panel != null and _banner_timer <= 0.0:
		_colophon_panel.modulate.a = 1.0
	_hint_stage = 1
	if PlaytestTelemetry != null:
		PlaytestTelemetry.record_hint(int(_level.get("id", 1)), _hint_stage)
	_refresh_hint_text()
	_hint_overlay.visible = true


func handle_overlay_confirm() -> bool:
	if _epilogue_overlay.visible:
		back_to_title_requested.emit()
		return true
	return false


func is_modal_open() -> bool:
	return _epilogue_overlay.visible


func is_hint_open() -> bool:
	return _hint_overlay != null and _hint_overlay.visible


func hide_hint() -> void:
	if _hint_overlay != null:
		_hint_overlay.visible = false


func _build_floating_hud() -> void:
	_hud_chrome = Control.new()
	_hud_chrome.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_chrome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_chrome)

	# 左上：完全無白底，古畫題款般直接書寫於天幕之上（緊湊行距，確保湖境池框零壓字！）
	var colophon := PanelContainer.new()
	_colophon_panel = colophon
	colophon.offset_left = 26
	colophon.offset_top = 12
	colophon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	colophon.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_hud_chrome.add_child(colophon)

	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 2)
	left_v.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 第一列：章回、篇名與出處（標楷原字）
	_lbl_chapter = Label.new()
	_lbl_chapter.add_theme_font_override("font", FontKit.kai())
	_lbl_chapter.add_theme_font_size_override("font_size", 13)
	_lbl_chapter.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
	left_v.add_child(_lbl_chapter)

	# 第二列：全作唯一使用真實開源毛筆書法字體之處——本境經典詩詞（限定寬度防壓北門牌坊）
	_lbl_poem = Label.new()
	_lbl_poem.custom_minimum_size = Vector2(448, 0)
	_lbl_poem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_poem.add_theme_font_override("font", FontKit.calligraphy())
	_lbl_poem.add_theme_font_size_override("font_size", 21)
	_lbl_poem.add_theme_color_override("font_color", Color("#14222A"))
	_lbl_poem.add_theme_constant_override("line_spacing", 1)
	left_v.add_child(_lbl_poem)

	# 細緻橫隔線
	_colophon_divider = ColorRect.new()
	_colophon_divider.color = Color(0.24, 0.34, 0.40, 0.26)
	_colophon_divider.custom_minimum_size = Vector2(360, 1)
	left_v.add_child(_colophon_divider)

	# 第三列：無白底直書「本境法則」＋單行空間規則（僅於詳註模式或雲頂顯示，靜悟模式純詩自悟！）
	_rule_row = HBoxContainer.new()
	_rule_row.add_theme_constant_override("separation", 6)
	_rule_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	_rule_row.mouse_filter = Control.MOUSE_FILTER_IGNORE

	_lbl_rule_tag = Label.new()
	_lbl_rule_tag.text = "本境法則｜"
	_lbl_rule_tag.add_theme_font_override("font", FontKit.kai())
	_lbl_rule_tag.add_theme_font_size_override("font_size", 13)
	_lbl_rule_tag.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
	_rule_row.add_child(_lbl_rule_tag)

	_lbl_rule = FontKit.make_label("", 12, Color("#1A2D36"), false)
	_lbl_rule.custom_minimum_size = Vector2(340, 0)
	_lbl_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_rule.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_rule_row.add_child(_lbl_rule)
	left_v.add_child(_rule_row)

	colophon.add_child(left_v)

	# 右上無白底透明直書快速鍵（含 Tab 俯瞰、Z 悔步、Y 重做［有可重做步時動態顯現］、H 三段提示、R 重來與 Esc 選單）
	var actions := HBoxContainer.new()
	actions.anchor_left = 1.0
	actions.anchor_right = 1.0
	actions.offset_left = -660
	actions.offset_right = -24
	actions.offset_top = 18
	actions.offset_bottom = 52
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", 8)
	_hud_chrome.add_child(actions)

	_btn_overview = UiStyleKit.make_floating_shortcut("Tab", "俯瞰", func(): overview_toggle_requested.emit(), false)
	_btn_undo = UiStyleKit.make_floating_shortcut("Z", "悔步", func(): undo_requested.emit(), false)
	_btn_undo.modulate.a = 0.56
	_btn_redo = UiStyleKit.make_floating_shortcut("Y", "重做", func(): redo_requested.emit(), false)
	_btn_redo.visible = false
	_btn_hint = UiStyleKit.make_floating_shortcut("H", "提示", toggle_hint, false)
	_btn_reset = UiStyleKit.make_floating_shortcut("R", "重來", func(): reset_requested.emit(), false)
	_btn_scroll = UiStyleKit.make_floating_shortcut("Esc", "選單", func(): back_to_chapters_requested.emit(), true)
	actions.add_child(_btn_overview)
	actions.add_child(_btn_undo)
	actions.add_child(_btn_redo)
	actions.add_child(_btn_hint)
	actions.add_child(_btn_reset)
	actions.add_child(_btn_scroll)

	# 選配十境速通碼錶（僅於設定開啟且自初境出發時淡雅顯示於右上快速列正下方）
	_lbl_speedrun = FontKit.make_label("", 12, UiStyleKit.ACCENT_DEEP, false)
	_lbl_speedrun.anchor_left = 1.0
	_lbl_speedrun.anchor_right = 1.0
	_lbl_speedrun.offset_left = -220
	_lbl_speedrun.offset_right = -26
	_lbl_speedrun.offset_top = 54
	_lbl_speedrun.offset_bottom = 74
	_lbl_speedrun.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lbl_speedrun.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiStyleKit.apply_text_halo(_lbl_speedrun, false, false)
	_lbl_speedrun.visible = false
	_hud_chrome.add_child(_lbl_speedrun)

	# 右側極簡無白底「十境登高微星軸」（零白框、隨天色明暗自動適應、呈現十境進度與雲頂方位）
	_ascension_axis = _AscensionAxis.new()
	_ascension_axis.anchor_left = 1.0
	_ascension_axis.anchor_right = 1.0
	_ascension_axis.anchor_top = 0.5
	_ascension_axis.anchor_bottom = 0.5
	_ascension_axis.offset_left = -76
	_ascension_axis.offset_right = -12
	_ascension_axis.offset_top = -148
	_ascension_axis.offset_bottom = 148
	_ascension_axis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_chrome.add_child(_ascension_axis)

	# 底部左右分置式無白底直書文字與操作鍵帽（完全直接浮現於柔淡雲霧底幕上！）
	var bot_wrap := MarginContainer.new()
	bot_wrap.anchor_top = 1.0
	bot_wrap.anchor_bottom = 1.0
	bot_wrap.anchor_right = 1.0
	bot_wrap.offset_top = -84
	bot_wrap.offset_bottom = -14
	bot_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_wrap.add_theme_constant_override("margin_left", 26)
	bot_wrap.add_theme_constant_override("margin_right", 26)
	_hud_chrome.add_child(bot_wrap)

	var bot_split := HBoxContainer.new()
	bot_split.alignment = BoxContainer.ALIGNMENT_BEGIN
	bot_split.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_wrap.add_child(bot_split)

	# 左下：無白底狀態簡語＋無白底操作鍵帽列
	var left_bot := VBoxContainer.new()
	left_bot.alignment = BoxContainer.ALIGNMENT_END
	left_bot.add_theme_constant_override("separation", 6)
	left_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_split.add_child(left_bot)

	_lbl_status = FontKit.make_label("", 12, Color("#1D2E36"), false)
	UiStyleKit.apply_text_halo(_lbl_status, false, false)
	left_bot.add_child(_lbl_status)

	var dock_row := HBoxContainer.new()
	dock_row.alignment = BoxContainer.ALIGNMENT_BEGIN
	dock_row.add_theme_constant_override("separation", 9)
	dock_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_bot.add_child(dock_row)

	_cap_move = UiStyleKit.make_mini_keycap("WASD", false, true)
	dock_row.add_child(_cap_move)
	_lbl_move_desc = FontKit.make_label("移動", 12, UiStyleKit.INK, false)
	UiStyleKit.apply_text_halo(_lbl_move_desc, false, false)
	dock_row.add_child(_lbl_move_desc)

	_sep_space = _make_vsep()
	dock_row.add_child(_sep_space)

	_cap_space = UiStyleKit.make_mini_keycap("Space", false, true)
	UiStyleKit.apply_jade_keycap_style(_cap_space, true)
	dock_row.add_child(_cap_space)
	_lbl_space_desc = FontKit.make_label("執起器物", 13, UiStyleKit.JADE_DEEP, false)
	UiStyleKit.apply_text_halo(_lbl_space_desc, false, false)
	dock_row.add_child(_lbl_space_desc)

	_sep_q = _make_vsep()
	dock_row.add_child(_sep_q)

	# 無白底直書「硃砂 [Q] 本境法則」組合（僅保留實心硃砂立體 Q 鍵帽＋直書楷字）
	_q_law_box = HBoxContainer.new()
	_q_law_box.add_theme_constant_override("separation", 7)
	_q_law_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_q_law_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dock_row.add_child(_q_law_box)

	_cap_q = PanelContainer.new()
	_cap_q.custom_minimum_size = Vector2(28, 24)
	_cap_q.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_cap_q.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cap_q_lbl = FontKit.make_label("Q", 13, Color("#FFFDF8"), false)
	_cap_q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cap_q_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cap_q.add_child(_cap_q_lbl)
	_q_law_box.add_child(_cap_q)

	_lbl_q_desc = Label.new()
	_lbl_q_desc.text = "空間法則"
	_lbl_q_desc.add_theme_font_override("font", FontKit.kai())
	_lbl_q_desc.add_theme_font_size_override("font_size", 15)
	_lbl_q_desc.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
	UiStyleKit.apply_text_halo(_lbl_q_desc, false, false)
	_q_law_box.add_child(_lbl_q_desc)
	_refresh_q_keycap_pulse()

	# 中央完全留白，令連境雲橋由下而上自然銜接
	var mid_spacer := Control.new()
	mid_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_split.add_child(mid_spacer)

	# 右下：無白底直書空間狀態與操作計數
	var right_bot := VBoxContainer.new()
	right_bot.alignment = BoxContainer.ALIGNMENT_END
	right_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_split.add_child(right_bot)

	var state_row := HBoxContainer.new()
	state_row.add_theme_constant_override("separation", 12)
	state_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lbl_state_badge = FontKit.make_label("", 12, UiStyleKit.ACCENT_DEEP, false)
	UiStyleKit.apply_text_halo(_lbl_state_badge, false, false)
	_lbl_actions = FontKit.make_label("操作 0", 12, UiStyleKit.INK, false)
	UiStyleKit.apply_text_halo(_lbl_actions, false, false)
	state_row.add_child(_lbl_state_badge)
	state_row.add_child(_lbl_actions)
	right_bot.add_child(state_row)


func _make_vsep() -> ColorRect:
	var v := ColorRect.new()
	v.color = Color(0.24, 0.34, 0.40, 0.28)
	v.custom_minimum_size = Vector2(1, 15)
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return v


## 零每幀配置：複用單一快取 _q_cap_style 並就地更新邊框／陰影色值
func _refresh_q_keycap_pulse() -> void:
	if _cap_q == null or _cap_q_lbl == null:
		return
	if _q_cap_style == null:
		_q_cap_style = StyleBoxFlat.new()
		_q_cap_style.set_corner_radius_all(5)
		_q_cap_style.content_margin_left = 7
		_q_cap_style.content_margin_right = 7
		_q_cap_style.content_margin_top = 1
		_q_cap_style.content_margin_bottom = 2
		_cap_q.add_theme_stylebox_override("panel", _q_cap_style)
	if _q_ready:
		var pulse := 0.5 + 0.5 * sin(_hud_t * 3.8)
		_q_cap_style.bg_color = UiStyleKit.ACCENT
		_q_cap_style.border_color = UiStyleKit.GOLD_LIGHT if (_q_unpressed and pulse > 0.45) else UiStyleKit.ACCENT_DEEP
		_q_cap_style.border_width_left = 1
		_q_cap_style.border_width_top = 1
		_q_cap_style.border_width_right = 1
		_q_cap_style.border_width_bottom = 3
		if _q_unpressed:
			_q_cap_style.shadow_color = Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.22 + pulse * 0.16)
			_q_cap_style.shadow_size = 7
		else:
			_q_cap_style.shadow_color = Color(0, 0, 0, 0)
			_q_cap_style.shadow_size = 0
		_cap_q_lbl.add_theme_color_override("font_color", Color("#FFFDF8"))
	else:
		_q_cap_style.bg_color = Color(0, 0, 0, 0)
		_q_cap_style.border_color = Color(0.20, 0.30, 0.36, 0.42)
		_q_cap_style.set_border_width_all(1)
		_q_cap_style.border_width_bottom = 2
		_q_cap_style.shadow_color = Color(0, 0, 0, 0)
		_q_cap_style.shadow_size = 0
		_cap_q_lbl.add_theme_color_override("font_color", UiStyleKit.INK_SUB)


func _build_seamless_banner() -> void:
	_banner_panel = PanelContainer.new()
	# 左上對齊原題款區（與題款互斥淡入淡出，徹底杜絕與右上快速鍵列及正北雲橋碰撞！）
	_banner_panel.anchor_left = 0.0
	_banner_panel.anchor_right = 0.0
	_banner_panel.offset_left = 26
	_banner_panel.offset_right = 560
	_banner_panel.offset_top = 14
	_banner_panel.offset_bottom = 78
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_banner_panel.visible = false
	add_child(_banner_panel)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_child(row)

	_banner_seal_slot = CenterContainer.new()
	_banner_seal_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_banner_seal_slot)

	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_head = Label.new()
	_banner_head.add_theme_font_override("font", FontKit.kai())
	_banner_head.add_theme_font_size_override("font_size", 21)
	_banner_head.add_theme_color_override("font_color", UiStyleKit.INK)
	_banner_sub = FontKit.make_label("", 12, UiStyleKit.ACCENT_DEEP, false)
	v.add_child(_banner_head)
	v.add_child(_banner_sub)
	row.add_child(v)


func _build_hint_overlay() -> void:
	_hint_overlay = PanelContainer.new()
	_hint_overlay.anchor_left = 1.0
	_hint_overlay.anchor_right = 1.0
	# 右界左移至 -72px，徹底避開右側十境登高微星軸（-58..-12px），並內建捲動區於 1.12x～1.20x 字級絕不溢框！
	_hint_overlay.offset_left = -468
	_hint_overlay.offset_right = -72
	_hint_overlay.offset_top = 62
	_hint_overlay.offset_bottom = 326
	_hint_overlay.add_theme_stylebox_override("panel", UiStyleKit.scroll_sheet_box(20, 14))
	_hint_overlay.visible = false
	add_child(_hint_overlay)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_hint_overlay.add_child(v)

	var head := HBoxContainer.new()
	_hint_title = Label.new()
	_hint_title.text = LocKit.tr_text("題意三階點撥")
	_hint_title.add_theme_font_override("font", FontKit.kai())
	_hint_title.add_theme_font_size_override("font_size", 18)
	_hint_title.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
	_hint_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_hint_title)
	_btn_hint_next = UiStyleKit.make_floating_shortcut("H", LocKit.tr_text("下一階／收起"), toggle_hint, false)
	head.add_child(_btn_hint_next)
	v.add_child(head)

	var h_scroll := ScrollContainer.new()
	h_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(h_scroll)
	v.add_child(h_scroll)

	var h_pad := MarginContainer.new()
	h_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_pad.add_theme_constant_override("margin_right", 6)
	h_scroll.add_child(h_pad)

	_hint_body = FontKit.make_label("", 13, UiStyleKit.INK, false)
	_hint_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_pad.add_child(_hint_body)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 8)
	_btn_more_hint = UiStyleKit.make_seal_chip("展開二階點撥", true)
	_btn_more_hint.pressed.connect(func():
		var h_arr: Array = _level.get("hints", [])
		_hint_stage = mini(_hint_stage + 1, maxi(1, h_arr.size()))
		_refresh_hint_text()
	)
	foot.add_child(_btn_more_hint)
	_btn_close_hint = UiStyleKit.make_seal_chip(LocKit.tr_text("收起"), false)
	_btn_close_hint.pressed.connect(func(): _hint_overlay.visible = false)
	foot.add_child(_btn_close_hint)
	v.add_child(foot)


func _refresh_hint_text() -> void:
	var hints: Array = _level.get("hints", [])
	if hints.is_empty():
		return
	var stage_nums := ["一階", "二階", "三階"]
	var stage_fallback := ["【一階・方向微提示】", "【二階・關鍵機制點撥】", "【三階・完整通關思路】"]
	var show_n := clampi(_hint_stage, 1, hints.size())
	var parts: Array[String] = []
	for i in range(show_n):
		var raw_h := str(hints[i]).strip_edges()
		if raw_h.begins_with("【") and raw_h.find("】") > 1:
			var close_idx := raw_h.find("】")
			var inner_tag := raw_h.substr(1, close_idx - 1)
			var body_h := raw_h.substr(close_idx + 1).strip_edges()
			if GameState.locale != "zh_TW":
				var loc_stage := LocKit.tr_key("HINT_STAGE_%d" % (i + 1), inner_tag)
				var loc_body := LocHints.get_hint_stage(int(_level.get("id", 1)), str(_level.get("mode", "")), str(_level.get("dual_law", "")), i, body_h)
				parts.append("[%s]\n%s" % [loc_stage, loc_body])
			else:
				var s_lbl: String = stage_nums[i] if i < stage_nums.size() else ("%d 階" % (i + 1))
				parts.append("【%s・%s】\n%s" % [s_lbl, inner_tag, body_h])
		else:
			var title_s: String = stage_fallback[i] if i < stage_fallback.size() else ("【%d 階提點】" % (i + 1))
			parts.append("%s\n%s" % [title_s, raw_h])
	_hint_body.text = "\n\n".join(parts)
	_btn_more_hint.visible = show_n < hints.size()
	if show_n < hints.size():
		if GameState.locale == "en":
			_btn_more_hint.text = "Show Stage 2 Hint" if show_n == 1 else "Show Full Solution"
		elif GameState.locale == "ja":
			_btn_more_hint.text = "第2ヒントを見る" if show_n == 1 else "完全解法を見る"
		else:
			_btn_more_hint.text = "展開二階點撥" if show_n == 1 else "展開完整思路"


## v13 無白幕全景雲頂結局儀式：徹底取消 84% 遮幕，讓 0.86x 全景雲頂藏經閣與十境金徽於中央無遮呈現！
func _build_epilogue_overlay() -> void:
	_epilogue_overlay = Control.new()
	_epilogue_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_epilogue_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epilogue_overlay.visible = false
	add_child(_epilogue_overlay)

	# 頂部晨曦天幕落款區（無白底：主標＋十枚朱印單排＋全旅妙手統計，向上收緊為下方飛簷重閣留出充裕天際呼吸空間）
	var top_band := VBoxContainer.new()
	top_band.anchor_left = 0.0
	top_band.anchor_right = 1.0
	top_band.offset_top = 14
	top_band.offset_bottom = 166
	top_band.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_band.add_theme_constant_override("separation", 6)
	top_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epilogue_overlay.add_child(top_band)

	_epilogue_title = Label.new()
	_epilogue_title.text = LocKit.tr_text("三十境俱通・方圓自成")
	_epilogue_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_epilogue_title.add_theme_font_override("font", FontKit.kai())
	_epilogue_title.add_theme_font_size_override("font_size", 34)
	_epilogue_title.add_theme_color_override("font_color", UiStyleKit.INK)
	UiStyleKit.apply_text_halo(_epilogue_title, false, true)
	top_band.add_child(_epilogue_title)

	var seal_row := HBoxContainer.new()
	seal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	seal_row.add_theme_constant_override("separation", 9)
	seal_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for ch in ["圓", "天", "鏡", "道", "葉", "幽", "潮", "合", "咫", "一"]:
		seal_row.add_child(UiStyleKit.make_seal(ch, 26, UiStyleKit.ACCENT))
	top_band.add_child(seal_row)

	_epilogue_stats = FontKit.make_label("", 13, UiStyleKit.ACCENT_DEEP, false)
	_epilogue_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyleKit.apply_text_halo(_epilogue_stats, false, false)
	top_band.add_child(_epilogue_stats)

	# 收集齊十頁隱藏殘頁之真結局「師長回信」輕透卷軸（置於頂帶下方，不擋中央雲頂藏經閣！）
	var true_wrap := CenterContainer.new()
	true_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epilogue_true_panel = PanelContainer.new()
	_epilogue_true_panel.custom_minimum_size = Vector2(612, 0)
	_epilogue_true_panel.visible = false
	_epilogue_true_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epilogue_true_panel.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.985, 0.960, 0.895, 0.88), UiStyleKit.GOLD, 18, 9, 12))
	_epilogue_true_lbl = FontKit.make_label(LocKit.tr_text("◆ 合卷真結局・師長回信：「風並未吹散手札——是我將三十頁留給肯替舊規留白的人。\n此後山雲方圓，便交由你提筆造景。」"), 12, UiStyleKit.INK, true)
	_epilogue_true_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_epilogue_true_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_epilogue_true_panel.add_child(_epilogue_true_lbl)
	true_wrap.add_child(_epilogue_true_panel)
	top_band.add_child(true_wrap)

	# 底部雲海三路無白底選項（中央預留 180px 連境雲橋淨空走廊，左右雙翼禮讓橋欄與石燈，絕不壓橋！）
	var bot_row := HBoxContainer.new()
	bot_row.anchor_left = 0.0
	bot_row.anchor_right = 1.0
	bot_row.anchor_top = 1.0
	bot_row.anchor_bottom = 1.0
	bot_row.offset_top = -78
	bot_row.offset_bottom = -30
	bot_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bot_row.add_theme_constant_override("separation", 0)
	bot_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_epilogue_overlay.add_child(bot_row)

	var left_wing := HBoxContainer.new()
	left_wing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_wing.alignment = BoxContainer.ALIGNMENT_END
	left_wing.add_theme_constant_override("separation", 18)
	left_wing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_btn_epilogue_stay = UiStyleKit.make_floating_shortcut("W", "留駐雲頂漫步", func(): stay_on_summit_requested.emit(), false)
	left_wing.add_child(_btn_epilogue_stay)
	bot_row.add_child(left_wing)

	var bridge_corridor := Control.new()
	bridge_corridor.custom_minimum_size = Vector2(180, 1)
	bridge_corridor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bot_row.add_child(bridge_corridor)

	var right_wing := HBoxContainer.new()
	right_wing.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_wing.alignment = BoxContainer.ALIGNMENT_BEGIN
	right_wing.add_theme_constant_override("separation", 18)
	right_wing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_btn_epilogue_challenge = UiStyleKit.make_floating_shortcut("C", "挑戰未達妙手之境", func(): challenge_non_master_requested.emit(), false)
	_btn_epilogue_home = UiStyleKit.make_floating_shortcut("Enter", "歸返主標題", func(): back_to_title_requested.emit(), true)
	right_wing.add_child(_btn_epilogue_challenge)
	right_wing.add_child(_btn_epilogue_home)
	bot_row.add_child(right_wing)

	# 底部落款製作銘牌（低調典雅，置於最底緣不干擾任何雲橋元素）
	_epilogue_cred = FontKit.make_label(LocKit.tr_text("《文境・方圓》AXIOM OF FORMS　｜　原創東方幾何空間解謎・感謝一路同行"), 11, UiStyleKit.INK_SUB, false)
	_epilogue_cred.anchor_left = 0.0
	_epilogue_cred.anchor_right = 1.0
	_epilogue_cred.anchor_top = 1.0
	_epilogue_cred.anchor_bottom = 1.0
	_epilogue_cred.offset_top = -24
	_epilogue_cred.offset_bottom = -6
	_epilogue_cred.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_epilogue_cred.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiStyleKit.apply_text_halo(_epilogue_cred, false, false)
	_epilogue_overlay.add_child(_epilogue_cred)


## 右側極簡無白底「十境登高微星軸」：十枚星點自下而上（壹至拾）＋妙手雙環耀星＋頂端雲頂菱星，零底框不遮庭院
class _AscensionAxis extends Control:
	var _active_cid: int = 1
	var _in_summit: bool = false
	var _dark_sky: bool = false
	var _t: float = 0.0
	var _extra_cleared: Dictionary = {}
	var _par_map: Dictionary = {}
	var _cached_cleared: Array[bool] = []
	var _cached_master: Array[bool] = []
	var _cached_all_cleared: bool = false

	func _init() -> void:
		for lv in CourtyardLevels.get_all_levels():
			_par_map[int(lv["id"])] = int(lv.get("par_actions", 8))
		_cached_cleared.resize(GameState.TOTAL_CHAPTERS)
		_cached_master.resize(GameState.TOTAL_CHAPTERS)
		_refresh_node_cache()

	func _refresh_node_cache() -> void:
		_cached_all_cleared = GameState.get_cleared_count() >= GameState.TOTAL_CHAPTERS
		for cid in range(1, GameState.TOTAL_CHAPTERS + 1):
			var clr := GameState.is_chapter_cleared(cid) or bool(_extra_cleared.get(cid, false))
			_cached_cleared[cid - 1] = clr
			var mst := false
			if GameState.is_chapter_cleared(cid):
				var par_n: int = int(_par_map.get(cid, 8))
				mst = str(GameState.get_chapter_rating(cid, par_n).get("tier", "")) == "master"
			_cached_master[cid - 1] = mst

	func sync_progress(active_cid: int, in_summit: bool, dark_sky: bool) -> void:
		_active_cid = clampi(active_cid, 1, GameState.TOTAL_CHAPTERS)
		_in_summit = in_summit
		_dark_sky = dark_sky
		_refresh_node_cache()
		queue_redraw()

	func set_extra_cleared(cmap: Dictionary) -> void:
		_extra_cleared = cmap
		_refresh_node_cache()
		queue_redraw()

	func tick(t_sec: float) -> void:
		_t = t_sec
		queue_redraw()

	func _draw() -> void:
		var ax := size.x - 12.0
		var y_top_star := 14.0
		var y_ch10 := 42.0
		var y_ch1 := size.y - 16.0

		var thread_col := Color(0.95, 0.94, 0.88, 0.24) if _dark_sky else Color(0.16, 0.25, 0.30, 0.22)
		var ring_col := Color(0.95, 0.94, 0.88, 0.62) if _dark_sky else Color(0.18, 0.28, 0.34, 0.56)
		var cleared_col := Color("#F4C46D") if _dark_sky else Color("#C8903D")
		var active_col := Color("#FFE299") if _dark_sky else Color("#B84231")

		# 纖細星軸縱線
		draw_line(Vector2(ax, y_top_star + 8.0), Vector2(ax, y_ch1), thread_col, 1.0, true)

		# 頂端雲頂藏經閣四芒菱星
		var star_c := Vector2(ax, y_top_star)
		var all_cleared := _cached_all_cleared
		var sr := 6.0 if (_in_summit or all_cleared) else 4.6
		var star_col := active_col if (_in_summit or all_cleared) else ring_col
		if _in_summit or all_cleared:
			draw_circle(star_c, sr + 4.5 + sin(_t * 2.8) * 1.2, Color(star_col.r, star_col.g, star_col.b, 0.22))
		var star_pts := PackedVector2Array([
			star_c + Vector2(0.0, -sr),
			star_c + Vector2(sr * 0.42, -sr * 0.42),
			star_c + Vector2(sr, 0.0),
			star_c + Vector2(sr * 0.42, sr * 0.42),
			star_c + Vector2(0.0, sr),
			star_c + Vector2(-sr * 0.42, sr * 0.42),
			star_c + Vector2(-sr, 0.0),
			star_c + Vector2(-sr * 0.42, -sr * 0.42),
		])
		draw_colored_polygon(star_pts, star_col)

		# 分幕十境微星節點（依當前所在幕顯示 10 境星點：1-10 / 11-20 / ... / 41-50，永遠清爽不擁擠！）
		var font: Font = FontKit.kai()
		var act_idx := int((_active_cid - 1) / 10)
		var win_start := act_idx * 10 + 1
		var win_end := mini(GameState.TOTAL_CHAPTERS, win_start + 9)
		var win_span := maxi(1, win_end - win_start)
		for cid in range(win_start, win_end + 1):
			var frac := float(cid - win_start) / float(win_span)
			var ny := lerpf(y_ch1, y_ch10, frac)
			var p := Vector2(ax, ny)
			var is_act := (not _in_summit and cid == _active_cid)
			var is_clr := _cached_cleared[cid - 1]
			var is_mst := _cached_master[cid - 1]

			if is_act:
				var on_mtn_or_dark := _dark_sky or cid <= 7
				var pulse := 0.5 + 0.5 * sin(_t * 3.0)
				draw_circle(p, 7.6 + pulse * 1.8, Color(active_col.r, active_col.g, active_col.b, 0.24 + pulse * 0.10))
				draw_arc(p, 6.0, 0.0, TAU, 24, Color(1.0, 0.99, 0.95, 0.88) if on_mtn_or_dark else Color(active_col.r, active_col.g, active_col.b, 0.85), 1.35, true)
				draw_circle(p, 3.8, active_col)
				var zh: String = str(cid) if GameState.locale == "en" else str(UiStyleKit.ZH_NUMS[cid - 1])
				var tpos := Vector2(ax - 54.0, ny + 4.8)
				var num_col := Color("#FFFDF8") if on_mtn_or_dark else Color("#7A2416")
				var num_sh := Color(0.04, 0.08, 0.14, 0.86) if on_mtn_or_dark else Color(0.99, 0.985, 0.97, 0.72)
				if on_mtn_or_dark:
					var glow_c := Vector2(ax - 22.0, ny + 0.5)
					draw_circle(glow_c, 11.5, Color(0.06, 0.10, 0.16, 0.12))
					draw_circle(glow_c, 8.0, Color(0.06, 0.10, 0.16, 0.14))
				draw_string(font, tpos + Vector2(0.0, 1.0), zh, HORIZONTAL_ALIGNMENT_RIGHT, 42.0, 13, num_sh)
				draw_string(font, tpos, zh, HORIZONTAL_ALIGNMENT_RIGHT, 42.0, 13, num_col)
			elif is_clr:
				if is_mst:
					var mpulse := 0.5 + 0.5 * sin(_t * 2.4 + float(cid) * 0.7)
					draw_circle(p, 6.4, Color(cleared_col.r, cleared_col.g, cleared_col.b, 0.18 + mpulse * 0.10))
					draw_arc(p, 5.4, 0.0, TAU, 20, Color(1.0, 0.96, 0.78, 0.84) if _dark_sky else Color(cleared_col.r, cleared_col.g, cleared_col.b, 0.90), 1.15, true)
				draw_circle(p, 3.2, cleared_col)
				draw_arc(p, 3.2, 0.0, TAU, 16, Color(1.0, 0.98, 0.90, 0.65) if _dark_sky else Color(0.55, 0.34, 0.14, 0.50), 1.0, true)
			else:
				draw_circle(p, 2.5, Color(0.06, 0.10, 0.18, 0.45) if _dark_sky else Color(0.98, 0.97, 0.94, 0.72))
				draw_arc(p, 2.5, 0.0, TAU, 16, ring_col, 1.15, true)
