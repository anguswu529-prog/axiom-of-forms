class_name TitleAndChaptersUI
extends Control
## 無白底畫意首頁與單一滑動式半透嵐霧卷軸抽屜（原地暫停續玩、鍵盤／手把即時提示、商業級雙軌音效與顯示設定、殘頁全文典藏與十二印鑑成就牆）

signal start_chapter_requested(chapter_id: int)
signal resume_play_requested
signal return_to_title_requested
signal preview_chapter_requested(chapter_id: int)
signal preview_custom_requested(blueprint: Dictionary)
signal forge_create_requested(mode: String)
signal forge_edit_requested(blueprint: Dictionary)
signal forge_play_requested(entry: Dictionary)
signal forge_export_card_requested(blueprint: Dictionary)
signal sheet_view_changed(pan_x: float, scale_val: float)
signal quit_requested

const DRAWER_TABS: Array[String] = ["story", "chapters", "compendium", "forge", "settings"]
const DRAWER_LEFT := 28.0
const DRAWER_WIDTH := 566.0

var _view_title: Control
var _drawer_root: Control
var _drawer_scrim: ColorRect
var _drawer_sheet: PanelContainer
var _drawer_seal_slot: CenterContainer
var _drawer_heading: Label
var _drawer_sub: Label
var _btn_drawer_back: Button
var _pause_bar: PanelContainer
var _lbl_pause_ctx: Label
var _btn_pause_resume: Button
var _tab_host: Control

var _tab_buttons: Dictionary = {}
var _page_story: Control
var _page_chapters: Control
var _page_compendium: Control
var _page_forge: ForgeLibraryPage
var _page_settings: Control

var _title_buttons: Array[Button] = []
var _chapter_buttons: Array[Button] = []
var _chapter_cards: Array[PanelContainer] = []
var _compendium_buttons: Array[Button] = []
var _compendium_cards: Array[PanelContainer] = []
var _scalable_labels: Array[Dictionary] = []
var _dynamic_caps: Array[Dictionary] = [] # [{ "pc": PanelContainer, "kb": String, "gp": String }]
var _chapters_scroll: ScrollContainer
var _compendium_scroll: ScrollContainer
var _settings_scroll: ScrollContainer
var _settings_actions: Array[Callable] = []
var _settings_cards: Array[PanelContainer] = []
var _btn_continue: Button
var _btn_story_begin: Button
var _chapters_list: VBoxContainer
var _chapters_subtab: String = "main" # main | trials（主線十境 | 裏十境・宗師試煉）
var _btn_chap_main: Button
var _btn_chap_trials: Button
var _act_jump_row: HBoxContainer
var _act_jump_btns: Array[Button] = []
var _trial_entries_cache: Array[Dictionary] = []
var _compendium_list: VBoxContainer
var _compendium_subtab: String = "scrolls" # scrolls | seals
var _btn_comp_scrolls: Button
var _btn_comp_seals: Button
var _comp_act_row: HBoxContainer
var _comp_act_btns: Array[Button] = []
var _corrupt_save_banner: PanelContainer
var _loc_nodes: Array[Control] = []

# 商業級設定撥片
var _chip_loc_tw: Button
var _chip_loc_en: Button
var _chip_loc_ja: Button
var _chip_loc_cn: Button
var _chip_disp_win: Button
var _chip_disp_border: Button
var _chip_disp_full: Button
var _chip_amb_high: Button
var _chip_amb_soft: Button
var _chip_amb_off: Button
var _chip_sfx_high: Button
var _chip_sfx_soft: Button
var _chip_sfx_off: Button
var _chip_hint_quiet: Button
var _chip_hint_explicit: Button
var _chip_font_std: Button
var _chip_font_lg: Button
var _chip_motion_off: Button
var _chip_motion_on: Button
var _chip_cvd_off: Button
var _chip_cvd_on: Button
var _chip_guide_on: Button
var _chip_guide_off: Button
var _chip_grid_on: Button
var _chip_grid_off: Button
var _chip_par_off: Button
var _chip_par_on: Button
var _chip_sr_off: Button
var _chip_sr_on: Button
var _btn_reset_save: Button
var _lbl_reset_confirm: Label
var _reset_armed: bool = false
var _reset_arm_timer: float = 0.0

var _paused_mode: bool = false
var _paused_chapter_label: String = ""
var _active_view: String = "title" # title | story | chapters | compendium | forge | settings | none
var _focus_idx: int = 0
var _nav_tween: Tween
var _tab_tween: Tween


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_title_view()
	_build_unified_drawer()
	GameState.settings_changed.connect(_on_settings_changed)
	GameState.input_device_changed.connect(_on_input_device_changed)
	_apply_font_scale_live()
	_apply_input_device_caps()
	show_title()
	snap_transitions_now()


func _process(delta: float) -> void:
	if _reset_armed and _reset_arm_timer > 0.0:
		_reset_arm_timer = maxf(0.0, _reset_arm_timer - delta)
		if _reset_arm_timer <= 0.0:
			_reset_armed = false
			_refresh_settings_ui()


func _reg_scale(lbl: Label, base_sz: float) -> Label:
	_scalable_labels.append({"node": lbl, "base": base_sz})
	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	lbl.add_theme_font_size_override("font_size", int(round(base_sz * fs)))
	return lbl


func _reg_loc(ctrl: Control, zh_tw: String) -> Control:
	ctrl.set_meta("loc_zh", zh_tw)
	_loc_nodes.append(ctrl)
	if ctrl is Label:
		(ctrl as Label).text = LocKit.tr_text(zh_tw)
	elif ctrl is Button:
		(ctrl as Button).text = LocKit.tr_text(zh_tw)
	return ctrl


func _make_dyn_cap(kb_txt: String, gp_txt: String, highlighted: bool = false) -> PanelContainer:
	var pc := UiStyleKit.make_mini_keycap(gp_txt if GameState.use_gamepad_prompts else kb_txt, highlighted, true)
	_dynamic_caps.append({"pc": pc, "kb": kb_txt, "gp": gp_txt})
	return pc


func _on_input_device_changed(_gp: bool) -> void:
	_apply_input_device_caps()


func _apply_input_device_caps() -> void:
	var gp := GameState.use_gamepad_prompts
	var alive: Array[Dictionary] = []
	for item in _dynamic_caps:
		var pc: Variant = item.get("pc", null)
		if pc != null and is_instance_valid(pc):
			var pcon := pc as PanelContainer
			if pcon.has_node("KeyLabel"):
				(pcon.get_node("KeyLabel") as Label).text = str(item["gp"] if gp else item["kb"])
			alive.append(item)
	_dynamic_caps = alive
	_sync_back_button_caption()


func set_paused_context(paused: bool, chapter_label: String) -> void:
	_paused_mode = paused
	_paused_chapter_label = chapter_label
	if _pause_bar != null:
		_pause_bar.visible = paused
	if _lbl_pause_ctx != null and paused:
		_lbl_pause_ctx.text = "%s · %s" % [LocKit.tr_text("暫停中（保留現場進度）"), chapter_label]
	_sync_back_button_caption()


func _sync_back_button_caption() -> void:
	if _btn_drawer_back == null or not _btn_drawer_back.has_node("Row"):
		return
	var gp := GameState.use_gamepad_prompts
	var key_txt := "B" if gp else "Esc"
	var lbl_txt := LocKit.tr_text("續玩" if _paused_mode else "返回")
	var row := _btn_drawer_back.get_node("Row")
	if row.has_node("Cap"):
		var cap := row.get_node("Cap") as PanelContainer
		if cap.has_node("KeyLabel"):
			(cap.get_node("KeyLabel") as Label).text = key_txt
	if row.has_node("Lbl"):
		(row.get_node("Lbl") as Label).text = lbl_txt
	_btn_drawer_back.custom_minimum_size = Vector2(float(key_txt.length()) * 7.5 + float(lbl_txt.length()) * 15.0 + 34.0, 32.0)


func _on_drawer_close_triggered() -> void:
	if _paused_mode:
		resume_play_requested.emit()
	else:
		show_title()


func _refresh_all_loc_nodes() -> void:
	for ln in _loc_nodes:
		if is_instance_valid(ln) and ln.has_meta("loc_zh"):
			var raw_zh := str(ln.get_meta("loc_zh"))
			if ln is Label:
				(ln as Label).text = LocKit.tr_text(raw_zh)
			elif ln is Button:
				(ln as Button).text = LocKit.tr_text(raw_zh)


func _on_settings_changed() -> void:
	_apply_font_scale_live()
	_refresh_all_loc_nodes()
	_refresh_title_labels()
	_refresh_story_cta()
	if _active_view in ["story", "chapters", "compendium", "forge", "settings"]:
		_sync_drawer_header_and_tabs(_active_view)
	if _active_view == "chapters":
		_rebuild_chapters()
	elif _active_view == "compendium":
		_rebuild_compendium()
	elif _active_view == "settings":
		_refresh_settings_ui()


func _apply_font_scale_live() -> void:
	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	var alive: Array[Dictionary] = []
	for entry in _scalable_labels:
		var node: Variant = entry.get("node", null)
		if node != null and is_instance_valid(node):
			(node as Label).add_theme_font_size_override("font_size", int(round(float(entry["base"]) * fs)))
			alive.append(entry)
	_scalable_labels = alive


func show_title() -> void:
	var was_drawer := _drawer_root.visible
	visible = true
	_paused_mode = false
	if _pause_bar != null:
		_pause_bar.visible = false
	_active_view = "title"
	_focus_idx = 0
	_reset_armed = false
	_refresh_title_labels()
	sheet_view_changed.emit(36.0, 0.96)

	_kill_nav_tween()
	_view_title.visible = true
	if was_drawer and not GameState.reduce_motion:
		_view_title.modulate.a = 0.0
		_nav_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_nav_tween.tween_property(_drawer_sheet, "offset_left", DRAWER_LEFT - 42.0, 0.20)
		_nav_tween.tween_property(_drawer_sheet, "offset_right", DRAWER_LEFT - 42.0 + DRAWER_WIDTH, 0.20)
		_nav_tween.tween_property(_drawer_sheet, "modulate:a", 0.0, 0.18)
		_nav_tween.tween_property(_drawer_scrim, "modulate:a", 0.0, 0.18)
		_nav_tween.tween_property(_view_title, "modulate:a", 1.0, 0.24)
		_nav_tween.chain().tween_callback(func():
			if _active_view == "title":
				_drawer_root.visible = false
		)
	else:
		_drawer_root.visible = false
		_view_title.modulate.a = 1.0
	_apply_keyboard_focus()


func show_chapters() -> void:
	_open_drawer_tab("chapters")


func focus_chapter_row(chapter_id: int) -> void:
	if _active_view != "chapters":
		return
	if _chapters_subtab != "main":
		set_chapters_subtab("main")
	if _chapter_buttons.is_empty():
		return
	_focus_idx = clampi(chapter_id - 1, 0, _chapter_buttons.size() - 1)
	_apply_keyboard_focus()


func set_chapters_subtab(sub: String) -> void:
	_chapters_subtab = "trials" if sub == "trials" else "main"
	_focus_idx = 0
	if _btn_chap_main != null:
		UiStyleKit.apply_seal_chip_state(_btn_chap_main, _chapters_subtab == "main")
	if _btn_chap_trials != null:
		UiStyleKit.apply_seal_chip_state(_btn_chap_trials, _chapters_subtab == "trials")
	_rebuild_chapters()
	if _chapters_scroll != null:
		_chapters_scroll.scroll_vertical = 0
	_apply_keyboard_focus()


func has_text_focus() -> bool:
	return _active_view == "forge" and _page_forge != null and _page_forge.has_text_focus()


func show_compendium() -> void:
	_open_drawer_tab("compendium")


func show_forge() -> void:
	_open_drawer_tab("forge")


func show_settings() -> void:
	_open_drawer_tab("settings")


func _open_drawer_tab(tab_id: String) -> void:
	var coming_from_closed := (not _drawer_root.visible) or _active_view == "title" or _active_view == "none"
	var tab_changed := (_active_view != tab_id)
	visible = true
	_active_view = tab_id
	_focus_idx = 0
	_reset_armed = false

	match tab_id:
		"story":
			_refresh_story_cta()
		"chapters":
			_rebuild_chapters()
		"compendium":
			_rebuild_compendium()
		"forge":
			if _page_forge != null:
				_page_forge.refresh_library(true)
		"settings":
			_refresh_settings_ui()

	_sync_drawer_header_and_tabs(tab_id)
	_sync_back_button_caption()
	_page_story.visible = (tab_id == "story")
	_page_chapters.visible = (tab_id == "chapters")
	_page_compendium.visible = (tab_id == "compendium")
	if _page_forge != null:
		_page_forge.visible = (tab_id == "forge")
	_page_settings.visible = (tab_id == "settings")
	if tab_id == "settings" and _settings_scroll != null:
		_settings_scroll.scroll_vertical = 0
	elif tab_id == "chapters" and _chapters_scroll != null:
		_chapters_scroll.scroll_vertical = 0
	elif tab_id == "compendium" and _compendium_scroll != null:
		_compendium_scroll.scroll_vertical = 0

	sheet_view_changed.emit(272.0, 0.67)

	if coming_from_closed:
		_kill_nav_tween()
		_drawer_root.visible = true
		_drawer_scrim.modulate.a = 0.0
		_drawer_sheet.modulate.a = 0.0
		_drawer_sheet.offset_left = DRAWER_LEFT - 44.0
		_drawer_sheet.offset_right = DRAWER_LEFT - 44.0 + DRAWER_WIDTH
		_tab_host.modulate.a = 1.0
		_nav_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_nav_tween.tween_property(_drawer_sheet, "offset_left", DRAWER_LEFT, 0.26)
		_nav_tween.tween_property(_drawer_sheet, "offset_right", DRAWER_LEFT + DRAWER_WIDTH, 0.26)
		_nav_tween.tween_property(_drawer_sheet, "modulate:a", 1.0, 0.24)
		_nav_tween.tween_property(_drawer_scrim, "modulate:a", 1.0, 0.22)
		if _view_title.visible:
			_nav_tween.tween_property(_view_title, "modulate:a", 0.0, 0.16)
			_nav_tween.chain().tween_callback(func():
				if _active_view != "title":
					_view_title.visible = false
			)
	elif tab_changed:
		_kill_tab_tween()
		_tab_host.modulate.a = 0.28
		_tab_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tab_tween.tween_property(_tab_host, "modulate:a", 1.0, 0.18)

	_apply_keyboard_focus()


func snap_transitions_now() -> void:
	_kill_nav_tween()
	_kill_tab_tween()
	if _active_view == "title":
		_view_title.visible = true
		_view_title.modulate.a = 1.0
		_drawer_root.visible = false
	elif _active_view in DRAWER_TABS:
		_view_title.visible = false
		_drawer_root.visible = true
		_drawer_scrim.modulate.a = 1.0
		_drawer_sheet.modulate.a = 1.0
		_drawer_sheet.offset_left = DRAWER_LEFT
		_drawer_sheet.offset_right = DRAWER_LEFT + DRAWER_WIDTH
		_tab_host.modulate.a = 1.0


## 徹底重設抽屜與標題可見狀態，防止未播完的 Tween 導致殘影或再次開啟抽屜失敗
func hide_all() -> void:
	_kill_nav_tween()
	_kill_tab_tween()
	_drawer_root.visible = false
	_view_title.visible = false
	_view_title.modulate.a = 1.0
	visible = false
	_active_view = "none"
	sheet_view_changed.emit(0.0, 1.0)


func _kill_nav_tween() -> void:
	if _nav_tween != null and _nav_tween.is_valid():
		_nav_tween.kill()
	_nav_tween = null


func _kill_tab_tween() -> void:
	if _tab_tween != null and _tab_tween.is_valid():
		_tab_tween.kill()
	_tab_tween = null


func cycle_drawer_tab(dir_step: int) -> bool:
	if not visible or not (_active_view in DRAWER_TABS):
		return false
	var cur_i := DRAWER_TABS.find(_active_view)
	_open_drawer_tab(DRAWER_TABS[posmod(cur_i + dir_step, DRAWER_TABS.size())])
	return true


func handle_menu_key(k: Key) -> bool:
	if not visible:
		return false
	if _active_view == "forge" and _page_forge != null and _page_forge.has_text_focus():
		if k == KEY_ESCAPE:
			_page_forge.release_text_focus()
			return true
		return false
	if k == KEY_ESCAPE:
		if _active_view != "title":
			_on_drawer_close_triggered()
			return true
		return false
	if _paused_mode and _active_view in DRAWER_TABS and (k == KEY_H or k == KEY_HOME):
		if SoundScape != null:
			SoundScape.play_ui_confirm()
		return_to_title_requested.emit()
		return true

	if _active_view in DRAWER_TABS:
		if k == KEY_TAB:
			return cycle_drawer_tab(1)
		if _active_view == "chapters" and (k == KEY_Q or k == KEY_E):
			set_chapters_subtab("trials" if _chapters_subtab == "main" else "main")
			if SoundScape != null:
				SoundScape.play_ui_move()
			return true
		if _active_view == "compendium" and (k == KEY_Q or k == KEY_E):
			set_compendium_subtab("seals" if _compendium_subtab == "scrolls" else "scrolls")
			if SoundScape != null:
				SoundScape.play_ui_move()
			return true
		if _active_view != "settings":
			if k == KEY_A or k == KEY_LEFT:
				return cycle_drawer_tab(-1)
			if k == KEY_D or k == KEY_RIGHT:
				return cycle_drawer_tab(1)

	if _active_view == "forge" and _page_forge != null:
		if k == KEY_W or k == KEY_UP:
			_page_forge.step_focus(-1)
			if SoundScape != null:
				SoundScape.play_ui_move()
			return true
		if k == KEY_S or k == KEY_DOWN:
			_page_forge.step_focus(1)
			if SoundScape != null:
				SoundScape.play_ui_move()
			return true
		if k == KEY_ENTER or k == KEY_KP_ENTER:
			if SoundScape != null:
				SoundScape.play_ui_confirm()
			_page_forge.activate_focused()
			return true
		return false

	if _active_view == "story":
		if k == KEY_W or k == KEY_UP:
			var sc_st := _page_story.find_child("*", true, false)
			for ch_s in _page_story.get_children():
				if ch_s is ScrollContainer:
					(ch_s as ScrollContainer).scroll_vertical = maxi(0, (ch_s as ScrollContainer).scroll_vertical - 72)
					return true
			return sc_st != null
		if k == KEY_S or k == KEY_DOWN:
			for ch_s in _page_story.get_children():
				if ch_s is ScrollContainer:
					(ch_s as ScrollContainer).scroll_vertical += 72
					return true
			return false
		if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			if _paused_mode:
				resume_play_requested.emit()
			else:
				start_chapter_requested.emit(GameState.get_continue_chapter())
			return true
		return false

	if _active_view == "settings" and not _settings_actions.is_empty():
		if k == KEY_W or k == KEY_UP:
			_focus_idx = posmod(_focus_idx - 1, _settings_actions.size())
			_highlight_settings_row()
			if SoundScape != null:
				SoundScape.play_ui_move()
			return true
		if k == KEY_S or k == KEY_DOWN:
			_focus_idx = posmod(_focus_idx + 1, _settings_actions.size())
			_highlight_settings_row()
			if SoundScape != null:
				SoundScape.play_ui_move()
			return true
		if k == KEY_A or k == KEY_D or k == KEY_LEFT or k == KEY_RIGHT or k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
			_settings_actions[_focus_idx].call()
			if SoundScape != null:
				SoundScape.play_ui_confirm()
			return true
		return false

	var active_btns: Array[Button] = []
	if _active_view == "title":
		active_btns = _title_buttons
	elif _active_view == "chapters":
		active_btns = _chapter_buttons
	elif _active_view == "compendium":
		active_btns = _compendium_buttons
	if active_btns.is_empty():
		if _active_view == "compendium" and _compendium_scroll != null:
			if k == KEY_W or k == KEY_UP:
				_compendium_scroll.scroll_vertical = maxi(0, _compendium_scroll.scroll_vertical - 72)
				return true
			if k == KEY_S or k == KEY_DOWN:
				_compendium_scroll.scroll_vertical += 72
				return true
		return false

	if k == KEY_W or k == KEY_UP:
		_focus_idx = posmod(_focus_idx - 1, active_btns.size())
		_apply_keyboard_focus()
		if SoundScape != null:
			SoundScape.play_ui_move()
		return true
	if k == KEY_S or k == KEY_DOWN:
		_focus_idx = posmod(_focus_idx + 1, active_btns.size())
		_apply_keyboard_focus()
		if SoundScape != null:
			SoundScape.play_ui_move()
		return true
	if k == KEY_ENTER or k == KEY_KP_ENTER or k == KEY_SPACE:
		var btn: Button = active_btns[_focus_idx]
		if not btn.disabled:
			if SoundScape != null:
				SoundScape.play_ui_confirm()
			btn.pressed.emit()
		return true
	return false


func _apply_keyboard_focus() -> void:
	if _active_view == "title":
		_focus_idx = clampi(_focus_idx, 0, maxi(0, _title_buttons.size() - 1))
		_highlight_title_buttons()
		return
	if _active_view == "story":
		return
	if _active_view == "settings":
		_focus_idx = clampi(_focus_idx, 0, maxi(0, _settings_cards.size() - 1))
		_highlight_settings_row()
		return
	var active_btns: Array[Button] = []
	if _active_view == "chapters":
		active_btns = _chapter_buttons
	elif _active_view == "compendium":
		active_btns = _compendium_buttons
	if active_btns.is_empty():
		return
	_focus_idx = clampi(_focus_idx, 0, active_btns.size() - 1)
	if _active_view == "chapters":
		_highlight_chapter_card()
		if _chapters_scroll != null and _focus_idx < _chapter_cards.size():
			_chapters_scroll.ensure_control_visible(_chapter_cards[_focus_idx])
		if _chapters_subtab == "trials" and _focus_idx < _trial_entries_cache.size():
			preview_custom_requested.emit(_trial_entries_cache[_focus_idx]["blueprint"] as Dictionary)
		else:
			var target_cid := _focus_idx + 1
			if not (GameState.is_demo_build() and target_cid > GameState.DEMO_MAX_CHAPTER):
				preview_chapter_requested.emit(target_cid)
	elif _active_view == "compendium":
		_highlight_compendium_card()
		if _compendium_scroll != null and _focus_idx < _compendium_cards.size():
			_compendium_scroll.ensure_control_visible(_compendium_cards[_focus_idx])
		preview_chapter_requested.emit(_focus_idx + 1)


func _highlight_title_buttons() -> void:
	for i in range(_title_buttons.size()):
		UiStyleKit.set_borderless_selected(_title_buttons[i], i == _focus_idx, i == 0)


func _build_title_view() -> void:
	_view_title = Control.new()
	_view_title.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_view_title)

	var frame := Panel.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 22
	frame.offset_top = 22
	frame.offset_right = -22
	frame.offset_bottom = -22
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0, 0, 0, 0)
	fsb.border_color = Color(0.14, 0.21, 0.24, 0.14)
	fsb.set_border_width_all(1)
	fsb.set_corner_radius_all(16)
	frame.add_theme_stylebox_override("panel", fsb)
	_view_title.add_child(frame)

	# 右上直排原字標楷大標與背景引語
	var title_box := HBoxContainer.new()
	title_box.anchor_left = 1.0
	title_box.anchor_right = 1.0
	title_box.offset_left = -268
	title_box.offset_right = -52
	title_box.offset_top = 46
	title_box.offset_bottom = 442
	title_box.alignment = BoxContainer.ALIGNMENT_END
	title_box.add_theme_constant_override("separation", 16)
	_view_title.add_child(title_box)

	var epigraph_col2 := VBoxContainer.new()
	epigraph_col2.alignment = BoxContainer.ALIGNMENT_BEGIN
	epigraph_col2.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var ep2_sp := Control.new()
	ep2_sp.custom_minimum_size = Vector2(0, 26)
	epigraph_col2.add_child(ep2_sp)
	var ep2 := FontKit.make_label("以\n規\n矩\n丈\n量\n雲\n海", 13, Color(0.11, 0.19, 0.23, 0.90), true)
	ep2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyleKit.apply_text_halo(ep2, false, false)
	epigraph_col2.add_child(ep2)
	title_box.add_child(epigraph_col2)

	var epigraph_col1 := VBoxContainer.new()
	epigraph_col1.alignment = BoxContainer.ALIGNMENT_BEGIN
	epigraph_col1.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var ep1_sp := Control.new()
	ep1_sp.custom_minimum_size = Vector2(0, 12)
	epigraph_col1.add_child(ep1_sp)
	var ep1 := FontKit.make_label("尋\n回\n風\n散\n諸\n境\n札", 13, Color(0.11, 0.19, 0.23, 0.90), true)
	ep1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyleKit.apply_text_halo(ep1, false, false)
	epigraph_col1.add_child(ep1)
	title_box.add_child(epigraph_col1)

	var sub_en := VBoxContainer.new()
	sub_en.alignment = BoxContainer.ALIGNMENT_BEGIN
	sub_en.add_theme_constant_override("separation", 12)
	var vline := ColorRect.new()
	vline.color = Color(0.12, 0.20, 0.24, 0.34)
	vline.custom_minimum_size = Vector2(1, 34)
	vline.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sub_en.add_child(vline)
	var en_lbl := FontKit.make_label("A\nX\nI\nO\nM\n\nO\nF\n\nF\nO\nR\nM\nS", 11, Color(0.14, 0.22, 0.26, 0.86), true)
	en_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyleKit.apply_text_halo(en_lbl, false, false)
	sub_en.add_child(en_lbl)
	title_box.add_child(sub_en)

	var main_col := VBoxContainer.new()
	main_col.alignment = BoxContainer.ALIGNMENT_BEGIN
	main_col.add_theme_constant_override("separation", 14)
	var main_title := Label.new()
	main_title.text = "文\n境\n・\n方\n圓"
	main_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_title.add_theme_font_override("font", FontKit.kai())
	main_title.add_theme_font_size_override("font_size", 42)
	main_title.add_theme_color_override("font_color", UiStyleKit.INK)
	UiStyleKit.apply_text_halo(main_title, false, true)
	main_col.add_child(main_title)
	main_col.add_child(UiStyleKit.make_seal("境", 28, UiStyleKit.ACCENT))
	title_box.add_child(main_col)

	# 左下極簡六項直書選單
	var menu_root := HBoxContainer.new()
	menu_root.anchor_top = 1.0
	menu_root.anchor_bottom = 1.0
	menu_root.offset_left = 48
	menu_root.offset_right = 256
	menu_root.offset_top = -298
	menu_root.offset_bottom = -44
	menu_root.add_theme_constant_override("separation", 14)
	_view_title.add_child(menu_root)

	var spine := ColorRect.new()
	spine.color = Color(0.16, 0.25, 0.30, 0.28)
	spine.custom_minimum_size = Vector2(1, 0)
	spine.size_flags_vertical = Control.SIZE_EXPAND_FILL
	menu_root.add_child(spine)

	var menu_v := VBoxContainer.new()
	menu_v.alignment = BoxContainer.ALIGNMENT_CENTER
	menu_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_v.add_theme_constant_override("separation", 5)
	menu_root.add_child(menu_v)

	_btn_continue = UiStyleKit.make_button("開始旅程", 19, true, true)
	_btn_continue.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_btn_continue.pressed.connect(func(): start_chapter_requested.emit(GameState.get_continue_chapter()))

	var btn_chapters := UiStyleKit.make_button(LocKit.tr_text("境域選單"), 17, false, true)
	btn_chapters.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_chapters.pressed.connect(show_chapters)

	var btn_forge := UiStyleKit.make_button(LocKit.tr_text("文境工坊"), 17, false, true)
	btn_forge.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_forge.pressed.connect(show_forge)

	var btn_comp := UiStyleKit.make_button(LocKit.tr_text("手札典藏"), 17, false, true)
	btn_comp.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_comp.pressed.connect(show_compendium)

	var btn_set := UiStyleKit.make_button(LocKit.tr_text("偏好設定"), 17, false, true)
	btn_set.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_set.pressed.connect(show_settings)

	var btn_quit := UiStyleKit.make_button(LocKit.tr_text("離開遊戲"), 17, false, true)
	btn_quit.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_quit.pressed.connect(func(): quit_requested.emit())

	_title_buttons = [_btn_continue, btn_chapters, btn_forge, btn_comp, btn_set, btn_quit]
	if GameState.is_demo_build():
		var btn_wish := UiStyleKit.make_button(LocKit.tr_text("前往 Steam 商店加入願望清單"), 15, true, true)
		btn_wish.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn_wish.pressed.connect(func():
			var sb := get_node_or_null("/root/SteamBridge")
			if sb != null and sb.has_method("open_store_page"):
				sb.call("open_store_page")
		)
		_title_buttons.insert(5, btn_wish)
	for idx in range(_title_buttons.size()):
		var b: Button = _title_buttons[idx]
		var i_cap := idx
		b.mouse_entered.connect(func():
			_focus_idx = i_cap
			_highlight_title_buttons()
		)
		menu_v.add_child(b)

	# 右下動態鍵帽落款提示（鍵盤與手把自動切換）
	var foot_row := HBoxContainer.new()
	foot_row.anchor_left = 1.0
	foot_row.anchor_right = 1.0
	foot_row.anchor_top = 1.0
	foot_row.anchor_bottom = 1.0
	foot_row.offset_left = -430
	foot_row.offset_right = -44
	foot_row.offset_top = -54
	foot_row.offset_bottom = -24
	foot_row.alignment = BoxContainer.ALIGNMENT_END
	foot_row.add_theme_constant_override("separation", 8)
	_view_title.add_child(foot_row)
	foot_row.add_child(_make_dyn_cap("W／S", "D-Pad／LS", false))
	var fl1 := FontKit.make_label("選取", 12, UiStyleKit.INK_SUB, false)
	_reg_loc(fl1, "選取")
	UiStyleKit.apply_text_halo(fl1, false, false)
	foot_row.add_child(fl1)
	foot_row.add_child(_make_dyn_cap("Enter", "A", true))
	var fl2 := FontKit.make_label("進入　｜　無縫三十境・鍵盤與手把皆宜", 12, UiStyleKit.INK_SUB, false)
	_reg_loc(fl2, "進入　｜　無縫三十境・鍵盤與手把皆宜")
	UiStyleKit.apply_text_halo(fl2, false, false)
	foot_row.add_child(fl2)


func _refresh_title_labels() -> void:
	var cleared := GameState.get_cleared_count()
	if cleared == 0:
		_btn_continue.text = LocKit.tr_text("啟程遊歷")
	elif cleared < GameState.get_playable_max_chapter():
		var cid := clampi(GameState.get_continue_chapter(), 1, GameState.get_playable_max_chapter())
		_btn_continue.text = ("%s %d" % [LocKit.tr_text("續行遊歷"), cid]) if GameState.locale != "zh_TW" else ("繼續第%s境" % UiStyleKit.ZH_NUMS[cid - 1])
	else:
		_btn_continue.text = LocKit.tr_text("重遊雲海")
	if _title_buttons.size() >= 6:
		_title_buttons[1].text = LocKit.tr_text("境域選單")
		_title_buttons[2].text = LocKit.tr_text("文境工坊")
		_title_buttons[3].text = LocKit.tr_text("手札典藏")
		_title_buttons[4].text = LocKit.tr_text("偏好設定")
		if GameState.is_demo_build() and _title_buttons.size() >= 7:
			_title_buttons[5].text = LocKit.tr_text("前往 Steam 商店加入願望清單")
			_title_buttons[6].text = LocKit.tr_text("離開遊戲")
		else:
			_title_buttons[5].text = LocKit.tr_text("離開遊戲")


func _build_unified_drawer() -> void:
	_drawer_root = Control.new()
	_drawer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drawer_root.visible = false
	add_child(_drawer_root)

	_drawer_scrim = ColorRect.new()
	_drawer_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_drawer_scrim.color = Color(0.94, 0.93, 0.90, 0.12)
	_drawer_scrim.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_on_drawer_close_triggered()
	)
	_drawer_root.add_child(_drawer_scrim)

	_drawer_sheet = PanelContainer.new()
	_drawer_sheet.anchor_top = 0.0
	_drawer_sheet.anchor_bottom = 1.0
	_drawer_sheet.offset_left = DRAWER_LEFT
	_drawer_sheet.offset_right = DRAWER_LEFT + DRAWER_WIDTH
	_drawer_sheet.offset_top = 24
	_drawer_sheet.offset_bottom = -24
	_drawer_sheet.add_theme_stylebox_override("panel", UiStyleKit.scroll_sheet_box(26, 20))
	_drawer_root.add_child(_drawer_sheet)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_drawer_sheet.add_child(vbox)

	# 原地暫停提示條（僅由局內按 Esc 開啟抽屜時顯示：一鍵原位續玩或返回主標題）
	_pause_bar = PanelContainer.new()
	_pause_bar.visible = false
	_pause_bar.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(UiStyleKit.JADE.r, UiStyleKit.JADE.g, UiStyleKit.JADE.b, 0.10), Color(UiStyleKit.JADE.r, UiStyleKit.JADE.g, UiStyleKit.JADE.b, 0.36), 12, 7, 10))
	var pb_row := HBoxContainer.new()
	pb_row.add_theme_constant_override("separation", 8)
	_lbl_pause_ctx = _reg_scale(FontKit.make_label("暫停中（保留現場進度）", 12, UiStyleKit.JADE_DEEP, false), 12.0)
	_lbl_pause_ctx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lbl_pause_ctx.clip_text = true
	_lbl_pause_ctx.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	pb_row.add_child(_lbl_pause_ctx)
	_btn_pause_resume = UiStyleKit.make_seal_chip("繼續當前境域", true, 10)
	_reg_loc(_btn_pause_resume, "繼續當前境域")
	_btn_pause_resume.pressed.connect(func(): resume_play_requested.emit())
	pb_row.add_child(_btn_pause_resume)
	var btn_home := UiStyleKit.make_seal_chip("回標題", false, 10)
	_reg_loc(btn_home, "回標題")
	btn_home.pressed.connect(func(): return_to_title_requested.emit())
	pb_row.add_child(btn_home)
	_pause_bar.add_child(pb_row)
	vbox.add_child(_pause_bar)

	# 抽屜卷首
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	_drawer_seal_slot = CenterContainer.new()
	header.add_child(_drawer_seal_slot)

	var h_left := VBoxContainer.new()
	h_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_left.add_theme_constant_override("separation", 1)
	_drawer_sub = _reg_scale(FontKit.make_label("PROLOGUE・風散的手札", 11, UiStyleKit.ACCENT_DEEP, false), 11.0)
	_drawer_heading = Label.new()
	_drawer_heading.text = "旅人手記"
	_drawer_heading.add_theme_font_override("font", FontKit.kai())
	_drawer_heading.add_theme_font_size_override("font_size", 26)
	_drawer_heading.add_theme_color_override("font_color", UiStyleKit.INK)
	_reg_scale(_drawer_heading, 26.0)
	h_left.add_child(_drawer_sub)
	h_left.add_child(_drawer_heading)
	header.add_child(h_left)
	_btn_drawer_back = UiStyleKit.make_floating_shortcut("Esc", "返回", _on_drawer_close_triggered, false)
	header.add_child(_btn_drawer_back)
	vbox.add_child(header)

	# 統一頂部五頁無底直書分頁列
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 6)
	vbox.add_child(tab_row)

	var tab_meta := [
		{"id": "story", "label": "旅人手記"},
		{"id": "chapters", "label": "章節地圖"},
		{"id": "compendium", "label": "典籍圖鑑"},
		{"id": "forge", "label": "文境造景"},
		{"id": "settings", "label": "遊戲設定"},
	]
	for item in tab_meta:
		var tid: String = str(item["id"])
		var btn := UiStyleKit.make_tab_pill(str(item["label"]), tid == "story")
		btn.pressed.connect(func(): _open_drawer_tab(tid))
		_tab_buttons[tid] = btn
		tab_row.add_child(btn)

	vbox.add_child(UiStyleKit.make_divider())

	_tab_host = Control.new()
	_tab_host.clip_contents = true
	_tab_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tab_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(_tab_host)

	_build_story_page()
	_build_chapters_page()
	_build_compendium_page()
	_build_forge_page()
	_build_settings_page()


func _build_forge_page() -> void:
	_page_forge = ForgeLibraryPage.new()
	_page_forge.visible = false
	_page_forge.create_new_requested.connect(func(m: String): forge_create_requested.emit(m))
	_page_forge.edit_blueprint_requested.connect(func(bp: Dictionary): forge_edit_requested.emit(bp))
	_page_forge.play_entry_requested.connect(func(e: Dictionary): forge_play_requested.emit(e))
	_page_forge.preview_blueprint_requested.connect(func(bp: Dictionary): preview_custom_requested.emit(bp))
	_page_forge.export_card_requested.connect(func(bp: Dictionary): forge_export_card_requested.emit(bp))
	_tab_host.add_child(_page_forge)


func notify_forge_card_exported(res: Dictionary) -> void:
	if _page_forge != null:
		_page_forge.show_card_export_feedback(res)


func _sync_drawer_header_and_tabs(tab_id: String) -> void:
	var meta := {
		"story": {"seal": "記", "head": "旅人手記", "sub": "PROLOGUE・風散的手札"},
		"chapters": {"seal": "境", "head": "章節地圖", "sub": "CHAPTERS・主線三十境與宗師試煉二十選（共 50 關）"},
		"compendium": {"seal": "典", "head": "典籍圖鑑", "sub": "COMPENDIUM・原典、殘頁典藏與十二印鑑"},
		"forge": {"seal": "造", "head": "文境造景", "sub": "AXIOM FORGE・全十法自訂工坊與分享短碼"},
		"settings": {"seal": "設", "head": "遊戲設定", "sub": "SETTINGS・顯示、雙軌音效與輔助偏好"},
	}
	var cur: Dictionary = meta.get(tab_id, meta["story"])
	for c in _drawer_seal_slot.get_children():
		c.queue_free()
	_drawer_seal_slot.add_child(UiStyleKit.make_seal(str(cur["seal"]), 34, UiStyleKit.ACCENT))
	_drawer_heading.text = LocKit.tr_text(str(cur["head"]))
	_drawer_sub.text = LocKit.tr_text(str(cur["sub"]))
	for tid in _tab_buttons.keys():
		var tb: Button = _tab_buttons[tid] as Button
		if meta.has(str(tid)):
			tb.text = LocKit.tr_text(str((meta[str(tid)] as Dictionary)["head"]))
		UiStyleKit.apply_tab_pill_state(tb, str(tid) == tab_id)


func _build_story_page() -> void:
	_page_story = VBoxContainer.new()
	_page_story.set_anchors_preset(Control.PRESET_FULL_RECT)
	(_page_story as VBoxContainer).add_theme_constant_override("separation", 10)
	_tab_host.add_child(_page_story)

	var ep_v := VBoxContainer.new()
	ep_v.add_theme_constant_override("separation", 3)
	var ep_quote := Label.new()
	ep_quote.text = "「那年山頂的一陣風，把我們寫下的十頁手札吹進了雲海。」"
	_reg_loc(ep_quote, "「那年山頂的一陣風，把我們寫下的十頁手札吹進了雲海。」")
	ep_quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ep_quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ep_quote.add_theme_font_override("font", FontKit.kai())
	ep_quote.add_theme_font_size_override("font_size", 18)
	ep_quote.add_theme_color_override("font_color", UiStyleKit.INK)
	_reg_scale(ep_quote, 18.0)
	ep_v.add_child(ep_quote)
	var ep_sub := _reg_scale(FontKit.make_label("旅人行囊裡的最後一張書籤", 12, UiStyleKit.ACCENT_DEEP, true), 12.0)
	_reg_loc(ep_sub, "旅人行囊裡的最後一張書籤")
	ep_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ep_v.add_child(ep_sub)
	_page_story.add_child(ep_v)
	_page_story.add_child(UiStyleKit.make_divider())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(scroll)
	_page_story.add_child(scroll)

	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 12)
	scroll.add_child(sv)

	var chapters_lore := [
		{
			"seal": "風",
			"title": "壹・吹散的手札",
			"body": "在雲頂舊閣道別前，師長交給我一冊寫滿十段空間筆記的手札。才走出北門，一陣急風便把十頁宣紙捲向斷崖雲海，落在十座彼此隔絕的浮空石庭裡。",
		},
		{
			"seal": "器",
			"title": "貳・以器修路",
			"body": "每頁手札落地之處，周圍的山石、水影與潮汐都開始聽從紙上的法則。我繫緊硃砂絲帶，帶著遺留在門口的青銅圓規與曲尺，一步步走進霧裡去拾回它們。",
		},
		{
			"seal": "歸",
			"title": "參・重登雲頂",
			"body": "每找回一頁，雲霧深處的石橋便會重新亮起，連向下一座孤亭。等十頁手札重新收齊的那天，雲頂的晨光就會照亮歸途。",
		},
	]
	for i in range(chapters_lore.size()):
		var item: Dictionary = chapters_lore[i]
		var pad := MarginContainer.new()
		pad.add_theme_constant_override("margin_left", 4)
		pad.add_theme_constant_override("margin_right", 6)
		pad.add_theme_constant_override("margin_top", 4)
		pad.add_theme_constant_override("margin_bottom", 4)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		pad.add_child(row)
		row.add_child(UiStyleKit.make_seal(str(item["seal"]), 30, UiStyleKit.ACCENT))

		var iv := VBoxContainer.new()
		iv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		iv.add_theme_constant_override("separation", 4)
		var tl := Label.new()
		tl.text = str(item["title"])
		_reg_loc(tl, str(item["title"]))
		tl.add_theme_font_override("font", FontKit.kai())
		tl.add_theme_font_size_override("font_size", 17)
		tl.add_theme_color_override("font_color", UiStyleKit.INK)
		_reg_scale(tl, 17.0)
		iv.add_child(tl)
		var bl := _reg_scale(FontKit.make_label(str(item["body"]), 13, UiStyleKit.INK_SUB, false), 13.0)
		_reg_loc(bl, str(item["body"]))
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		iv.add_child(bl)
		row.add_child(iv)
		sv.add_child(pad)
		if i < chapters_lore.size() - 1:
			sv.add_child(UiStyleKit.make_divider())

	_page_story.add_child(UiStyleKit.make_divider())

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	foot.alignment = BoxContainer.ALIGNMENT_BEGIN
	var tip_h := HBoxContainer.new()
	tip_h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tip_h.add_theme_constant_override("separation", 7)
	tip_h.add_child(_make_dyn_cap("A／D", "LB／RB", false))
	tip_h.add_child(_reg_loc(FontKit.make_label("切換分頁", 12, UiStyleKit.INK_SUB, false), "切換分頁"))
	tip_h.add_child(_make_dyn_cap("Enter", "A", true))
	tip_h.add_child(_reg_loc(FontKit.make_label("直接入境", 12, UiStyleKit.INK_SUB, false), "直接入境"))
	foot.add_child(tip_h)

	_btn_story_begin = UiStyleKit.make_primary_pill_button("啟程入文境", 16)
	_btn_story_begin.pressed.connect(func():
		if _paused_mode:
			resume_play_requested.emit()
		else:
			start_chapter_requested.emit(GameState.get_continue_chapter())
	)
	foot.add_child(_btn_story_begin)
	_page_story.add_child(foot)


func _refresh_story_cta() -> void:
	if _btn_story_begin == null:
		return
	if _paused_mode:
		_btn_story_begin.text = LocKit.tr_text("返回當前境域")
		return
	var cleared := GameState.get_cleared_count()
	var max_play := GameState.get_playable_max_chapter()
	if cleared == 0:
		_btn_story_begin.text = LocKit.tr_text("啟程入初章")
	elif cleared < max_play:
		var cid := clampi(GameState.get_continue_chapter(), 1, max_play)
		_btn_story_begin.text = ("%s %d" % [LocKit.tr_text("續行遊歷"), cid]) if GameState.locale != "zh_TW" else ("續遊第%s章" % UiStyleKit.ZH_NUMS[cid - 1])
	else:
		_btn_story_begin.text = LocKit.tr_text("重訪諸境")


func _build_chapters_page() -> void:
	_page_chapters = VBoxContainer.new()
	_page_chapters.set_anchors_preset(Control.PRESET_FULL_RECT)
	(_page_chapters as VBoxContainer).add_theme_constant_override("separation", 8)
	_tab_host.add_child(_page_chapters)

	# 雙軌 50 關直達切換列：主線三十境 ｜ 宗師試煉二十選
	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 6)
	_btn_chap_main = UiStyleKit.make_seal_chip("主線三十境", true, 10)
	_btn_chap_main.add_theme_font_size_override("font_size", 13)
	_btn_chap_main.pressed.connect(func(): set_chapters_subtab("main"))
	_btn_chap_trials = UiStyleKit.make_seal_chip("宗師試煉", false, 10)
	_btn_chap_trials.add_theme_font_size_override("font_size", 13)
	_btn_chap_trials.pressed.connect(func(): set_chapters_subtab("trials"))
	sub_row.add_child(_btn_chap_main)
	sub_row.add_child(_btn_chap_trials)
	_page_chapters.add_child(sub_row)

	# 三幕快速跳轉列（30 境一鍵直達任意一幕）
	_act_jump_row = HBoxContainer.new()
	_act_jump_row.add_theme_constant_override("separation", 5)
	_act_jump_btns.clear()
	var act_keys := ["第一幕", "第二幕", "第三幕"]
	for act_i in range(act_keys.size()):
		var ab := UiStyleKit.make_seal_chip(LocKit.tr_text(act_keys[act_i]), act_i == 0, 8)
		ab.add_theme_font_size_override("font_size", 11)
		var cap_act := act_i
		ab.pressed.connect(func(): _jump_to_act(cap_act))
		_act_jump_row.add_child(ab)
		_act_jump_btns.append(ab)
	_page_chapters.add_child(_act_jump_row)

	_chapters_scroll = ScrollContainer.new()
	_chapters_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chapters_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(_chapters_scroll)
	_page_chapters.add_child(_chapters_scroll)

	var list_pad := MarginContainer.new()
	list_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_pad.add_theme_constant_override("margin_right", 8)
	_chapters_scroll.add_child(list_pad)

	_chapters_list = VBoxContainer.new()
	_chapters_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chapters_list.add_theme_constant_override("separation", 6)
	list_pad.add_child(_chapters_list)

	_page_chapters.add_child(UiStyleKit.make_divider())

	var tip_row := HBoxContainer.new()
	tip_row.add_theme_constant_override("separation", 8)
	tip_row.add_child(_make_dyn_cap("W／S", "D-Pad／LS", false))
	tip_row.add_child(_reg_loc(FontKit.make_label("預覽庭院", 12, UiStyleKit.INK_SUB, false), "預覽庭院"))
	tip_row.add_child(_make_dyn_cap("Enter", "A", true))
	tip_row.add_child(_reg_loc(FontKit.make_label("直入本境", 12, UiStyleKit.INK_SUB, false), "直入本境"))
	tip_row.add_child(_make_dyn_cap("A／D", "LB／RB", false))
	tip_row.add_child(_reg_loc(FontKit.make_label("切換分頁", 12, UiStyleKit.INK_SUB, false), "切換分頁"))
	tip_row.add_child(_make_dyn_cap("Q／E", "X／Y", false))
	tip_row.add_child(_reg_loc(FontKit.make_label("宗師試煉", 12, UiStyleKit.INK_SUB, false), "宗師試煉"))
	_page_chapters.add_child(tip_row)


func _rebuild_chapters() -> void:
	for c in _chapters_list.get_children():
		c.queue_free()
	_chapter_buttons.clear()
	_chapter_cards.clear()

	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	var main_cl := GameState.get_cleared_count()
	var trial_cl := ForgeLibrary.get_official_cleared_count()
	if _btn_chap_main != null:
		if GameState.locale == "en":
			_btn_chap_main.text = "Main %d Realms (%d/%d)" % [GameState.TOTAL_CHAPTERS, main_cl, GameState.TOTAL_CHAPTERS]
		elif GameState.locale == "ja":
			_btn_chap_main.text = "本編三十境（%d／%d）" % [main_cl, GameState.TOTAL_CHAPTERS]
		else:
			_btn_chap_main.text = "主線三十境（%d／%d）" % [main_cl, GameState.TOTAL_CHAPTERS]
		UiStyleKit.apply_seal_chip_state(_btn_chap_main, _chapters_subtab == "main")
	if _btn_chap_trials != null:
		var trial_tot := ForgeLibrary.get_builtin_entries().size()
		if GameState.locale == "en":
			_btn_chap_trials.text = "%d Master Trials (%d/%d)" % [trial_tot, trial_cl, trial_tot]
		elif GameState.locale == "ja":
			_btn_chap_trials.text = "宗師試練（%d／%d）" % [trial_cl, trial_tot]
		else:
			_btn_chap_trials.text = "宗師試煉（%d／%d）" % [trial_cl, trial_tot]
		UiStyleKit.apply_seal_chip_state(_btn_chap_trials, _chapters_subtab == "trials")
	if _act_jump_row != null:
		_act_jump_row.visible = (_chapters_subtab == "main")
		var act_keys_r := ["第一幕", "第二幕", "第三幕"]
		var cur_act := clampi(int(_focus_idx / 10), 0, act_keys_r.size() - 1)
		for ai in range(_act_jump_btns.size()):
			_act_jump_btns[ai].text = LocKit.tr_text(act_keys_r[ai])
			UiStyleKit.apply_seal_chip_state(_act_jump_btns[ai], ai == cur_act)

	if _chapters_subtab == "trials":
		_trial_entries_cache = ForgeLibrary.get_builtin_entries()
		var intro_t := FontKit.make_label(LocKit.tr_text("每道空間法則專屬之獨立硬核變體，收齊全十試煉即鑄「十法宗師」印鑑；於工坊亦可一鍵改編。"), int(round(11.5 * fs)), UiStyleKit.INK_SUB, false)
		intro_t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_chapters_list.add_child(intro_t)
		_chapters_list.add_child(UiStyleKit.make_divider())
		for idx in range(_trial_entries_cache.size()):
			var entry: Dictionary = _trial_entries_cache[idx]
			var bp: Dictionary = entry["blueprint"]
			var mode_s: String = str(bp["mode"])
			var minfo := ForgeSchema.get_mode_info(mode_s)
			var best_a := int(entry.get("player_best_actions", 0))
			var best_t := int(entry.get("player_best_time_ms", 0))
			var auth_a := int(bp.get("author_actions", 8))
			var auth_t := int(bp.get("author_time_ms", 0))
			var cleared_t := best_t > 0
			var sec_t := bool(entry.get("player_secret_found", false))
			var beat_auth := cleared_t and auth_t > 0 and (best_a < auth_a or (best_a == auth_a and best_t < auth_t))

			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 9, 10))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			card.add_child(row)

			var seal_col: Color = UiStyleKit.ACCENT if beat_auth else (UiStyleKit.JADE if cleared_t else UiStyleKit.INK_SUB)
			row.add_child(UiStyleKit.make_seal(str(minfo["seal"]), 30, seal_col))

			var info := VBoxContainer.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.add_theme_constant_override("separation", 2)
			var zh_idx := UiStyleKit.ZH_NUMS[mini(idx, UiStyleKit.ZH_NUMS.size() - 1)]
			var loc_mname := LocLore.get_mode_name(mode_s, str(minfo["name"]))
			var trial_meta := ("Trial %d · %s · Par %d" % [idx + 1, loc_mname, auth_a]) if GameState.locale == "en" else ("裏第%s試・%s　｜　宗師基準 %d 步" % [zh_idx, loc_mname, auth_a])
			info.add_child(FontKit.make_label(trial_meta, int(round(11.0 * fs)), UiStyleKit.INK_SUB, false))
			var t_lbl := Label.new()
			var beat_tag := (" ◆ Outdid Par" if GameState.locale == "en" else (" ◆ 師超え" if GameState.locale == "ja" else (" ◆ 青出于蓝" if GameState.locale == "zh_CN" else " ◆ 青出於藍"))) if beat_auth else ""
			t_lbl.text = str(bp["title"]) + beat_tag
			t_lbl.add_theme_font_override("font", FontKit.kai())
			t_lbl.add_theme_font_size_override("font_size", int(round(17.5 * fs)))
			t_lbl.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP if beat_auth else UiStyleKit.INK)
			info.add_child(t_lbl)

			var sub_txt := "「%s」" % str(bp["quote"])
			var sub_col := UiStyleKit.INK_SUB
			if cleared_t:
				sub_txt = "已破試煉・最佳 %d 步（%s）　｜　%s" % [best_a, ForgeSchema.format_time_ms(best_t), "◆ 殘頁已收" if sec_t else "◇ 尚藏殘頁"]
				sub_col = UiStyleKit.ACCENT_DEEP if beat_auth else UiStyleKit.JADE_DEEP
			var sub_lbl := FontKit.make_label(sub_txt, int(round(11.0 * fs)), sub_col, false)
			sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			info.add_child(sub_lbl)
			row.add_child(info)

			var btn := UiStyleKit.make_seal_chip(LocKit.tr_text("再戰" if cleared_t else "挑戰"), true)
			var e_cap := entry
			var bp_cap := bp
			var idx_cap := idx
			btn.pressed.connect(func(): forge_play_requested.emit(e_cap))
			btn.mouse_entered.connect(func():
				_focus_idx = idx_cap
				_highlight_chapter_card()
				preview_custom_requested.emit(bp_cap)
			)
			card.mouse_entered.connect(func():
				_focus_idx = idx_cap
				_highlight_chapter_card()
				preview_custom_requested.emit(bp_cap)
			)
			row.add_child(btn)
			_chapter_buttons.append(btn)
			_chapter_cards.append(card)
			_chapters_list.add_child(card)
			if idx < _trial_entries_cache.size() - 1:
				_chapters_list.add_child(UiStyleKit.make_divider())
		_highlight_chapter_card()
		return

	var all_lv := CourtyardLevels.get_all_levels()
	for idx in range(all_lv.size()):
		var lv: Dictionary = all_lv[idx]
		var cid: int = int(lv["id"])
		var cleared := GameState.is_chapter_cleared(cid)
		var par_n := int(lv.get("par_actions", 8))
		var rating := GameState.get_chapter_rating(cid, par_n)
		var secret_done := GameState.is_secret_found(cid)

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, 9, 10))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var seal_col: Color = lv["palette"]["accent"] if cleared else UiStyleKit.JADE
		row.add_child(UiStyleKit.make_seal(str(lv["seal_char"]), 30, seal_col))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 2)
		var ch_meta := ("Realm %d · %s" % [cid, LocLore.get_mode_name(str(lv["mode"]), str(lv["source"]))]) if GameState.locale == "en" else ("%s・%s" % [lv["chapter_zh"], lv["source"]])
		info.add_child(FontKit.make_label(ch_meta, int(round(11.0 * fs)), UiStyleKit.INK_SUB, false))
		var t_lbl := Label.new()
		var loc_title := LocKit.get_chapter_text(cid, "title", str(lv["title"]))
		t_lbl.text = loc_title + ((" [%s]" % LocKit.tr_text("完整版")) if (GameState.is_demo_build() and cid > GameState.DEMO_MAX_CHAPTER) else "")
		t_lbl.add_theme_font_override("font", FontKit.kai())
		t_lbl.add_theme_font_size_override("font_size", int(round(18.0 * fs)))
		t_lbl.add_theme_color_override("font_color", UiStyleKit.INK)
		info.add_child(t_lbl)

		var sec_badge := LocKit.tr_text("◆ 殘頁已收" if secret_done else "◇ 尚藏殘頁")
		var loc_quote := LocKit.get_chapter_text(cid, "quote", str(lv["quote"]))
		var loc_rule := LocHints.get_rule_short(cid, str(lv.get("mode", "")), str(lv.get("dual_law", "")), str(lv.get("rule_short", "")))
		var sub_txt := ("「%s」" % loc_quote) if GameState.rule_hint_mode == "quiet" else loc_rule
		var sub_col := UiStyleKit.INK_SUB
		if cleared:
			if GameState.show_par_challenge:
				if GameState.locale == "en":
					sub_txt = "%s · Best %d (Par %d) | %s" % [LocKit.tr_text(str(rating["title"])), int(rating["best"]), par_n, sec_badge]
				else:
					sub_txt = "%s・最佳 %d 步（基準 %d）　｜　%s" % [LocKit.tr_text(str(rating["title"])), int(rating["best"]), par_n, sec_badge]
			else:
				sub_txt = "%s | %s" % [LocKit.tr_text("已通此境"), LocKit.tr_text("◆ 隱藏殘頁已收錄" if secret_done else "◇ 尚有隱藏殘頁待尋")]
			sub_col = UiStyleKit.ACCENT_DEEP if (GameState.show_par_challenge and str(rating["tier"]) == "master") else UiStyleKit.JADE_DEEP
		elif secret_done:
			sub_txt = "%s | %s" % [LocKit.tr_text("◆ 隱藏殘頁已收錄"), sub_txt]
			sub_col = UiStyleKit.JADE_DEEP
		var sub_lbl := FontKit.make_label(sub_txt, int(round(11.0 * fs)), sub_col, false)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(sub_lbl)
		row.add_child(info)

		var demo_locked := GameState.is_demo_build() and cid > GameState.DEMO_MAX_CHAPTER
		var btn := UiStyleKit.make_seal_chip(LocKit.tr_text("完整版" if demo_locked else ("重遊" if cleared else "入境")), not demo_locked)
		btn.disabled = demo_locked
		if not demo_locked:
			btn.pressed.connect(func(): start_chapter_requested.emit(cid))
		var idx_cap := cid - 1
		btn.mouse_entered.connect(func():
			_focus_idx = idx_cap
			_highlight_chapter_card()
			if not demo_locked:
				preview_chapter_requested.emit(cid)
		)
		card.mouse_entered.connect(func():
			_focus_idx = idx_cap
			_highlight_chapter_card()
			if not demo_locked:
				preview_chapter_requested.emit(cid)
		)
		row.add_child(btn)
		_chapter_buttons.append(btn)
		_chapter_cards.append(card)
		_chapters_list.add_child(card)
		if idx < all_lv.size() - 1:
			_chapters_list.add_child(UiStyleKit.make_divider())
	_highlight_chapter_card()


func _make_row_focus_style(selected: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.055) if selected else Color(0, 0, 0, 0)
	sb.set_border_width_all(0)
	if selected:
		sb.border_color = UiStyleKit.ACCENT
		sb.border_width_left = 3
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 12 if selected else 10
	sb.content_margin_right = 10
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	return sb


func _highlight_chapter_card() -> void:
	for i in range(_chapter_cards.size()):
		_chapter_cards[i].add_theme_stylebox_override("panel", _make_row_focus_style(i == _focus_idx))
	if _chapters_subtab == "main" and not _act_jump_btns.is_empty():
		var cur_act := clampi(int(_focus_idx / 10), 0, _act_jump_btns.size() - 1)
		for ai in range(_act_jump_btns.size()):
			UiStyleKit.apply_seal_chip_state(_act_jump_btns[ai], ai == cur_act)


func _jump_to_act(act_idx: int) -> void:
	if _chapters_subtab != "main":
		set_chapters_subtab("main")
	var target_idx := clampi(act_idx * 10, 0, maxi(0, _chapter_cards.size() - 1))
	_focus_idx = target_idx
	_highlight_chapter_card()
	if _chapters_scroll != null and target_idx < _chapter_cards.size():
		_chapters_scroll.ensure_control_visible(_chapter_cards[target_idx])
	preview_chapter_requested.emit(target_idx + 1)


func _highlight_compendium_card() -> void:
	for i in range(_compendium_cards.size()):
		_compendium_cards[i].add_theme_stylebox_override("panel", _make_row_focus_style(i == _focus_idx))
	if _compendium_subtab == "scrolls" and not _comp_act_btns.is_empty():
		var cur_act := clampi(int(_focus_idx / 10), 0, _comp_act_btns.size() - 1)
		for ai in range(_comp_act_btns.size()):
			UiStyleKit.apply_seal_chip_state(_comp_act_btns[ai], ai == cur_act)


func _jump_compendium_to_act(act_idx: int) -> void:
	if _compendium_subtab != "scrolls":
		set_compendium_subtab("scrolls")
	var target_idx := clampi(act_idx * 10, 0, maxi(0, _compendium_cards.size() - 1))
	_focus_idx = target_idx
	_highlight_compendium_card()
	if _compendium_scroll != null and target_idx < _compendium_cards.size():
		_compendium_scroll.ensure_control_visible(_compendium_cards[target_idx])


## 分頁三：互動式典籍收錄（幾何紋章＋隱藏殘頁全文典藏＋十頁合卷真結局回信＋十二枚文境印鑑成就牆）
func _build_compendium_page() -> void:
	_page_compendium = VBoxContainer.new()
	_page_compendium.set_anchors_preset(Control.PRESET_FULL_RECT)
	(_page_compendium as VBoxContainer).add_theme_constant_override("separation", 8)
	_tab_host.add_child(_page_compendium)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 6)
	_btn_comp_scrolls = UiStyleKit.make_seal_chip("原典與殘頁", true, 10)
	_btn_comp_scrolls.add_theme_font_size_override("font_size", 13)
	_btn_comp_scrolls.pressed.connect(func(): set_compendium_subtab("scrolls"))
	_btn_comp_seals = UiStyleKit.make_seal_chip("十二印鑑牆", false, 10)
	_btn_comp_seals.add_theme_font_size_override("font_size", 13)
	_btn_comp_seals.pressed.connect(func(): set_compendium_subtab("seals"))
	sub_row.add_child(_btn_comp_scrolls)
	sub_row.add_child(_btn_comp_seals)
	_page_compendium.add_child(sub_row)

	_comp_act_row = HBoxContainer.new()
	_comp_act_row.add_theme_constant_override("separation", 5)
	_comp_act_btns.clear()
	var c_act_keys := ["第一幕", "第二幕", "第三幕"]
	for act_i in range(c_act_keys.size()):
		var cab := UiStyleKit.make_seal_chip(LocKit.tr_text(c_act_keys[act_i]), act_i == 0, 8)
		cab.add_theme_font_size_override("font_size", 11)
		var cap_ci := act_i
		cab.pressed.connect(func(): _jump_compendium_to_act(cap_ci))
		_comp_act_row.add_child(cab)
		_comp_act_btns.append(cab)
	_page_compendium.add_child(_comp_act_row)

	_compendium_scroll = ScrollContainer.new()
	_compendium_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_compendium_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(_compendium_scroll)
	_page_compendium.add_child(_compendium_scroll)

	var list_pad := MarginContainer.new()
	list_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_pad.add_theme_constant_override("margin_right", 8)
	_compendium_scroll.add_child(list_pad)

	_compendium_list = VBoxContainer.new()
	_compendium_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_compendium_list.add_theme_constant_override("separation", 12)
	list_pad.add_child(_compendium_list)

	_page_compendium.add_child(UiStyleKit.make_divider())

	var comp_tip := HBoxContainer.new()
	comp_tip.add_theme_constant_override("separation", 8)
	comp_tip.add_child(_make_dyn_cap("W／S", "D-Pad／LS", false))
	comp_tip.add_child(_reg_loc(FontKit.make_label("選取卷宗", 12, UiStyleKit.INK_SUB, false), "選取卷宗"))
	comp_tip.add_child(_make_dyn_cap("Enter", "A", true))
	comp_tip.add_child(_reg_loc(FontKit.make_label("入境／重遊", 12, UiStyleKit.INK_SUB, false), "入境／重遊"))
	comp_tip.add_child(_make_dyn_cap("A／D", "LB／RB", false))
	comp_tip.add_child(_reg_loc(FontKit.make_label("切換分頁", 12, UiStyleKit.INK_SUB, false), "切換分頁"))
	_page_compendium.add_child(comp_tip)


func set_compendium_subtab(sub: String) -> void:
	_compendium_subtab = "seals" if sub == "seals" else "scrolls"
	if _btn_comp_scrolls != null:
		UiStyleKit.apply_seal_chip_state(_btn_comp_scrolls, _compendium_subtab == "scrolls")
	if _btn_comp_seals != null:
		UiStyleKit.apply_seal_chip_state(_btn_comp_seals, _compendium_subtab == "seals")
	_rebuild_compendium()
	if _compendium_scroll != null:
		_compendium_scroll.scroll_vertical = 0


func _rebuild_compendium() -> void:
	for c in _compendium_list.get_children():
		c.queue_free()
	_compendium_buttons.clear()
	_compendium_cards.clear()

	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	var all_lv := CourtyardLevels.get_all_levels()
	var cleared_total := 0
	var master_total := 0
	for lv_s in all_lv:
		var cid_s: int = int(lv_s["id"])
		if GameState.is_chapter_cleared(cid_s):
			cleared_total += 1
			var rs := GameState.get_chapter_rating(cid_s, int(lv_s.get("par_actions", 8)))
			if str(rs["tier"]) == "master":
				master_total += 1
	var sec_total := GameState.get_secrets_count()
	var ach_total := GameState.get_achievements_count()
	var show_par := GameState.show_par_challenge

	if _btn_comp_scrolls != null:
		_btn_comp_scrolls.text = LocKit.tr_text("原典與殘頁")
		UiStyleKit.apply_seal_chip_state(_btn_comp_scrolls, _compendium_subtab == "scrolls")
	if _comp_act_row != null:
		_comp_act_row.visible = (_compendium_subtab == "scrolls")
		var c_act_r := ["第一幕", "第二幕", "第三幕"]
		var cur_ca := clampi(int(_focus_idx / 10), 0, 4)
		for cai in range(_comp_act_btns.size()):
			_comp_act_btns[cai].text = LocKit.tr_text(c_act_r[cai])
			UiStyleKit.apply_seal_chip_state(_comp_act_btns[cai], cai == cur_ca)
	if _btn_comp_seals != null:
		_btn_comp_seals.text = "%s (%d/%d)" % [LocKit.tr_text("十二印鑑牆"), ach_total, GameState.ACHIEVEMENT_DEFS.size()]
		UiStyleKit.apply_seal_chip_state(_btn_comp_seals, _compendium_subtab == "seals")

	var sum_lbl := Label.new()
	if GameState.locale == "en":
		sum_lbl.text = "Cleared %d/%d · Par %d · Secrets %d/%d · Seals %d/%d" % [cleared_total, all_lv.size(), master_total, sec_total, all_lv.size(), ach_total, GameState.ACHIEVEMENT_DEFS.size()]
	elif show_par:
		sum_lbl.text = "典籍總錄　通曉 %d／%d 境 ｜ 妙手 %d 境 ｜ 殘頁 %d／%d ｜ 印鑑 %d／%d" % [cleared_total, all_lv.size(), master_total, sec_total, all_lv.size(), ach_total, GameState.ACHIEVEMENT_DEFS.size()]
	else:
		sum_lbl.text = "典籍總錄　已通曉 %d／%d 境 ｜ 隱藏殘頁 %d／%d ｜ 印鑑 %d／%d" % [cleared_total, all_lv.size(), sec_total, all_lv.size(), ach_total, GameState.ACHIEVEMENT_DEFS.size()]
	sum_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sum_lbl.add_theme_font_override("font", FontKit.kai())
	sum_lbl.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
	sum_lbl.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP if (cleared_total > 0 or sec_total > 0) else UiStyleKit.INK_SUB)
	_compendium_list.add_child(sum_lbl)

	if _compendium_subtab == "seals":
		_compendium_list.add_child(UiStyleKit.make_divider())
		var ach_head := Label.new()
		if GameState.locale == "en":
			ach_head.text = "Seals Wall (%d / %d Forged)" % [ach_total, GameState.ACHIEVEMENT_DEFS.size()]
		elif GameState.locale == "ja":
			ach_head.text = "文境印鑑壁（%d／%d 獲得）" % [ach_total, GameState.ACHIEVEMENT_DEFS.size()]
		elif GameState.locale == "zh_CN":
			ach_head.text = "文境印鉴墙（已铸 %d／%d 枚）" % [ach_total, GameState.ACHIEVEMENT_DEFS.size()]
		else:
			ach_head.text = "文境印鑑牆（已鑄 %d／%d 枚）" % [ach_total, GameState.ACHIEVEMENT_DEFS.size()]
		ach_head.add_theme_font_override("font", FontKit.kai())
		ach_head.add_theme_font_size_override("font_size", int(round(16.0 * fs)))
		ach_head.add_theme_color_override("font_color", UiStyleKit.INK)
		_compendium_list.add_child(ach_head)

		var ach_grid := GridContainer.new()
		ach_grid.columns = 2
		ach_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ach_grid.add_theme_constant_override("h_separation", 8)
		ach_grid.add_theme_constant_override("v_separation", 8)
		for adef in GameState.ACHIEVEMENT_DEFS:
			var aid: String = str(adef["id"])
			var unlocked := GameState.is_achievement_unlocked(aid)
			var acard := PanelContainer.new()
			acard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var abg := Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.07) if unlocked else Color(0.14, 0.21, 0.25, 0.03)
			var abd := Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.34) if unlocked else Color(0.14, 0.21, 0.25, 0.14)
			acard.add_theme_stylebox_override("panel", UiStyleKit.paper_box(abg, abd, 9, 7, 9))
			var arow := HBoxContainer.new()
			arow.add_theme_constant_override("separation", 8)
			arow.add_child(UiStyleKit.make_seal(str(adef["seal"]), 24, UiStyleKit.ACCENT if unlocked else Color(UiStyleKit.INK_SUB.r, UiStyleKit.INK_SUB.g, UiStyleKit.INK_SUB.b, 0.45)))
			var av := VBoxContainer.new()
			av.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			av.add_theme_constant_override("separation", 1)
			var at := Label.new()
			at.text = LocKit.get_achievement_text(aid, "title", str(adef["title"])) + (" ◆" if unlocked else "")
			at.add_theme_font_override("font", FontKit.kai())
			at.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
			at.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP if unlocked else UiStyleKit.INK_SUB)
			av.add_child(at)
			var ad := FontKit.make_label(LocKit.get_achievement_text(aid, "desc", str(adef["desc"])), int(round(10.5 * fs)), UiStyleKit.INK if unlocked else UiStyleKit.INK_SUB, false)
			ad.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			av.add_child(ad)
			arow.add_child(av)
			acard.add_child(arow)
			ach_grid.add_child(acard)
		_compendium_list.add_child(ach_grid)
		return

	# 若已收齊十頁隱藏殘頁，呈獻「十頁合卷・師長回信」真結局箋文
	if sec_total >= GameState.TOTAL_CHAPTERS:
		var letter_box := PanelContainer.new()
		letter_box.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.98, 0.94, 0.84, 0.72), UiStyleKit.GOLD, 14, 12, 12))
		var lv_box := VBoxContainer.new()
		lv_box.add_theme_constant_override("separation", 5)
		var l_head := Label.new()
		l_head.text = LocKit.tr_text("◆ 合卷真結局・師長留給行者的最後一頁回信")
		l_head.add_theme_font_override("font", FontKit.kai())
		l_head.add_theme_font_size_override("font_size", int(round(15.0 * fs)))
		l_head.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
		lv_box.add_child(l_head)
		var l_body := FontKit.make_label(LocKit.tr_text("「那陣風其實沒有吹散手札——是我故意將十頁法則撒在雲海十庭，留給肯替舊規多留一寸餘白的人。你既已將方圓、天鏡、潮汐與星躍悉數讀破，這座文境今後便歸你提筆造景。願你在別人的庭院裡，也寫出新的天空。」"), int(round(12.0 * fs)), UiStyleKit.INK, false)
		l_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lv_box.add_child(l_body)
		letter_box.add_child(lv_box)
		_compendium_list.add_child(letter_box)

	_compendium_list.add_child(UiStyleKit.make_divider())

	for idx in range(all_lv.size()):
		var lv: Dictionary = all_lv[idx]
		var cid: int = int(lv["id"])
		var cleared := GameState.is_chapter_cleared(cid)
		var par_n := int(lv.get("par_actions", 8))
		var rating := GameState.get_chapter_rating(cid, par_n)
		var tier: String = str(rating["tier"])
		var secret_found := GameState.is_secret_found(cid)
		var stele: Dictionary = lv.get("secret_stele", {})

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_row_focus_style(false))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 7)
		card.add_child(v)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 11)
		top.alignment = BoxContainer.ALIGNMENT_CENTER

		var emb := _EmblemIcon.new(str(lv["mode"]), lv["palette"], cleared)
		top.add_child(emb)

		var title_v := VBoxContainer.new()
		title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_v.add_theme_constant_override("separation", 2)

		var head_row := HBoxContainer.new()
		head_row.add_theme_constant_override("separation", 6)
		var t_lbl := Label.new()
		t_lbl.text = "%s・《%s》" % [lv["chapter_zh"], LocKit.get_chapter_text(cid, "title", str(lv["title"]))]
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_lbl.clip_text = true
		t_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		t_lbl.add_theme_font_override("font", FontKit.kai())
		t_lbl.add_theme_font_size_override("font_size", int(round(16.5 * fs)))
		t_lbl.add_theme_color_override("font_color", UiStyleKit.INK)
		head_row.add_child(t_lbl)

		if cleared and show_par:
			var r_col := UiStyleKit.ACCENT_DEEP if tier == "master" else (UiStyleKit.JADE_DEEP if tier == "adept" else UiStyleKit.INK_SUB)
			var r_lbl := Label.new()
			r_lbl.text = "〔%s〕" % str(rating["title"])
			r_lbl.add_theme_font_override("font", FontKit.kai())
			r_lbl.add_theme_font_size_override("font_size", int(round(12.5 * fs)))
			r_lbl.add_theme_color_override("font_color", r_col)
			r_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			head_row.add_child(r_lbl)
		elif cleared:
			var c_lbl := Label.new()
			c_lbl.text = "〔已通〕"
			c_lbl.add_theme_font_override("font", FontKit.kai())
			c_lbl.add_theme_font_size_override("font_size", int(round(12.5 * fs)))
			c_lbl.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
			head_row.add_child(c_lbl)
		title_v.add_child(head_row)

		var meta_txt := str(lv["source"])
		if show_par:
			meta_txt = "%s　｜　最佳 %d 步／妙手基準 %d 步" % [str(lv["source"]), int(rating["best"]), par_n] if cleared else "%s　｜　妙手基準 %d 步" % [str(lv["source"]), par_n]
		title_v.add_child(FontKit.make_label(meta_txt, int(round(11.0 * fs)), UiStyleKit.INK_SUB, false))
		top.add_child(title_v)

		var btn_txt := LocKit.tr_text("入境")
		var btn_hi := true
		if cleared:
			if show_par and tier != "master":
				btn_txt = LocKit.tr_text("挑戰妙手")
				btn_hi = true
			else:
				btn_txt = LocKit.tr_text("重遊")
				btn_hi = false
		var btn := UiStyleKit.make_seal_chip(btn_txt, btn_hi, 10)
		btn.pressed.connect(func(): start_chapter_requested.emit(cid))
		var idx_cap := idx
		btn.mouse_entered.connect(func():
			_focus_idx = idx_cap
			_highlight_compendium_card()
			preview_chapter_requested.emit(cid)
		)
		card.mouse_entered.connect(func():
			_focus_idx = idx_cap
			_highlight_compendium_card()
			preview_chapter_requested.emit(cid)
		)
		top.add_child(btn)
		v.add_child(top)

		if cleared:
			var poem := Label.new()
			poem.text = "「%s」" % LocKit.get_chapter_text(cid, "quote", str(lv["quote"]))
			poem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			poem.add_theme_font_override("font", FontKit.kai())
			poem.add_theme_font_size_override("font_size", int(round(15.5 * fs)))
			poem.add_theme_color_override("font_color", UiStyleKit.INK)
			v.add_child(poem)
			var loc_note := LocHints.get_rule_short(cid, str(lv.get("mode", "")), str(lv.get("dual_law", "")), str(lv["compendium_note"])) if GameState.locale != "zh_TW" else str(lv["compendium_note"])
			var note := FontKit.make_label(loc_note, int(round(12.0 * fs)), UiStyleKit.INK_SUB, false)
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(note)
		else:
			var locked := FontKit.make_label(LocKit.tr_text("尚未通曉此境。通關後將自動解鎖原典全文、幾何紋章與空間箋註。"), int(round(12.0 * fs)), UiStyleKit.INK_SUB, false)
			locked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			v.add_child(locked)

		# 隱藏殘頁典藏欄（每章皆有獨立收錄，尋得後隨時可於典籍回讀全文）
		if not stele.is_empty():
			var sec_box := PanelContainer.new()
			var s_bg := Color(UiStyleKit.JADE.r, UiStyleKit.JADE.g, UiStyleKit.JADE.b, 0.08) if secret_found else Color(0.14, 0.21, 0.25, 0.03)
			var s_bd := Color(UiStyleKit.JADE.r, UiStyleKit.JADE.g, UiStyleKit.JADE.b, 0.30) if secret_found else Color(0.14, 0.21, 0.25, 0.14)
			sec_box.add_theme_stylebox_override("panel", UiStyleKit.paper_box(s_bg, s_bd, 10, 6, 8))
			var sec_lbl: Label
			if secret_found:
				var st_t := LocLore.get_stele_title(cid, str(stele.get("title", "")))
				var st_l := LocLore.get_stele_line(cid, str(stele.get("line", "")))
				sec_lbl = FontKit.make_label("◆ %s · %s: %s" % [LocKit.tr_text("尋得隱藏殘頁"), st_t, st_l], int(round(11.5 * fs)), UiStyleKit.JADE_DEEP, false)
			else:
				sec_lbl = FontKit.make_label(LocKit.tr_text("◇ 境內尚藏一頁失落殘頁，留待細察庭院角落。"), int(round(11.0 * fs)), UiStyleKit.INK_SUB, false)
			sec_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			sec_box.add_child(sec_lbl)
			v.add_child(sec_box)

		_compendium_buttons.append(btn)
		_compendium_cards.append(card)
		_compendium_list.add_child(card)
		_compendium_list.add_child(UiStyleKit.make_divider())

	_highlight_compendium_card()


## 分頁五：商業級遊戲設定（顯示模式、雙軌音量、無障礙減動與色覺紋樣、幾何導線、速通計時）
func _build_settings_page() -> void:
	_page_settings = VBoxContainer.new()
	_page_settings.set_anchors_preset(Control.PRESET_FULL_RECT)
	(_page_settings as VBoxContainer).add_theme_constant_override("separation", 10)
	_tab_host.add_child(_page_settings)

	_settings_scroll = ScrollContainer.new()
	_settings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_settings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(_settings_scroll)
	_page_settings.add_child(_settings_scroll)

	var sv_pad := MarginContainer.new()
	sv_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv_pad.add_theme_constant_override("margin_right", 10)
	_settings_scroll.add_child(sv_pad)

	var sv := VBoxContainer.new()
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sv.add_theme_constant_override("separation", 1)
	sv_pad.add_child(sv)

	_settings_cards.clear()
	_settings_actions.clear()

	# 存檔毀損警示橫幅（G1-11：若外部編輯導致存檔 JSON 損毀，明確告知唯讀保護與重建方式）
	_corrupt_save_banner = PanelContainer.new()
	_corrupt_save_banner.visible = GameState.is_load_corrupted()
	_corrupt_save_banner.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.84, 0.30, 0.24, 0.12), Color(0.84, 0.30, 0.24, 0.52), 10, 8, 10))
	var cb_lbl := FontKit.make_label("偵測到本機存檔格式損毀，已啟動唯讀保護防止覆寫。如需恢復儲存功能，請點選下方「清除存檔」重建潔淨檔案。", 11, UiStyleKit.ACCENT_DEEP, false)
	cb_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_corrupt_save_banner.add_child(cb_lbl)
	sv.add_child(_corrupt_save_banner)

	# 0. 語系設定（繁體中文 / English / 日本語 / 简体中文）
	_chip_loc_tw = UiStyleKit.make_seal_chip("繁中", true, 7)
	_chip_loc_tw.pressed.connect(func(): GameState.set_locale("zh_TW"); _refresh_settings_ui())
	_chip_loc_en = UiStyleKit.make_seal_chip("EN", false, 7)
	_chip_loc_en.pressed.connect(func(): GameState.set_locale("en"); _refresh_settings_ui())
	_chip_loc_ja = UiStyleKit.make_seal_chip("日本語", false, 7)
	_chip_loc_ja.pressed.connect(func(): GameState.set_locale("ja"); _refresh_settings_ui())
	_chip_loc_cn = UiStyleKit.make_seal_chip("简中", false, 7)
	_chip_loc_cn.pressed.connect(func(): GameState.set_locale("zh_CN"); _refresh_settings_ui())
	_add_setting_row(sv, "語言／Language", "即時切換繁體中文、English、日本語與简体中文", [_chip_loc_tw, _chip_loc_en, _chip_loc_ja, _chip_loc_cn], func():
		GameState.cycle_locale()
		_refresh_settings_ui()
	)

	# 1. 顯示模式（支援 Alt+Enter / F11 即時切換）
	_chip_disp_win = UiStyleKit.make_seal_chip("視窗", true, 8)
	_chip_disp_win.pressed.connect(func(): GameState.set_display_mode("windowed"); _refresh_settings_ui())
	_chip_disp_border = UiStyleKit.make_seal_chip("無邊框", false, 8)
	_chip_disp_border.pressed.connect(func(): GameState.set_display_mode("borderless"); _refresh_settings_ui())
	_chip_disp_full = UiStyleKit.make_seal_chip("全螢幕", false, 8)
	_chip_disp_full.pressed.connect(func(): GameState.set_display_mode("fullscreen"); _refresh_settings_ui())
	_add_setting_row(sv, "顯示模式（Alt+Enter）", "自由切換視窗化、無邊框視窗與獨佔全螢幕", [_chip_disp_win, _chip_disp_border, _chip_disp_full], func():
		GameState.cycle_display_mode_all()
		_refresh_settings_ui()
	)

	# 2. 環境聲景音量
	_chip_amb_high = UiStyleKit.make_seal_chip("適中", true)
	_chip_amb_high.pressed.connect(func(): GameState.set_ambient_volume(0.85); _refresh_settings_ui())
	_chip_amb_soft = UiStyleKit.make_seal_chip("柔和", false)
	_chip_amb_soft.pressed.connect(func(): GameState.set_ambient_volume(0.42); _refresh_settings_ui())
	_chip_amb_off = UiStyleKit.make_seal_chip("靜音", false)
	_chip_amb_off.pressed.connect(func(): GameState.set_ambient_volume(0.0); _refresh_settings_ui())
	_add_setting_row(sv, "環境聲景", "山風吹拂、鏡湖水波與東方五聲風鈴背景氛圍", [_chip_amb_high, _chip_amb_soft, _chip_amb_off], func():
		var nxt := 0.42 if GameState.ambient_volume > 0.65 else (0.0 if GameState.ambient_volume > 0.05 else 0.85)
		GameState.set_ambient_volume(nxt)
		_refresh_settings_ui()
	)

	# 3. 互動擬音音量
	_chip_sfx_high = UiStyleKit.make_seal_chip("適中", true)
	_chip_sfx_high.pressed.connect(func(): GameState.set_sfx_volume(0.85); _refresh_settings_ui())
	_chip_sfx_soft = UiStyleKit.make_seal_chip("柔和", false)
	_chip_sfx_soft.pressed.connect(func(): GameState.set_sfx_volume(0.42); _refresh_settings_ui())
	_chip_sfx_off = UiStyleKit.make_seal_chip("靜音", false)
	_chip_sfx_off.pressed.connect(func(): GameState.set_sfx_volume(0.0); _refresh_settings_ui())
	_add_setting_row(sv, "互動擬音", "執起安放、石門開啟、星門傳送與通關古琴和弦", [_chip_sfx_high, _chip_sfx_soft, _chip_sfx_off], func():
		var nxt := 0.42 if GameState.sfx_volume > 0.65 else (0.0 if GameState.sfx_volume > 0.05 else 0.85)
		GameState.set_sfx_volume(nxt)
		_refresh_settings_ui()
	)

	# 4. 詩詞與法則顯示
	_chip_hint_quiet = UiStyleKit.make_seal_chip("沉浸淡出", true)
	_chip_hint_quiet.pressed.connect(func(): GameState.set_rule_hint_mode("quiet"); _refresh_settings_ui())
	_chip_hint_explicit = UiStyleKit.make_seal_chip("常駐提示", false)
	_chip_hint_explicit.pressed.connect(func(): GameState.set_rule_hint_mode("explicit"); _refresh_settings_ui())
	_add_setting_row(sv, "詩詞與法則顯示", "沉浸模式於進境數秒後自動淡出；常駐模式恆顯規則", [_chip_hint_quiet, _chip_hint_explicit], func():
		GameState.set_rule_hint_mode("explicit" if GameState.rule_hint_mode == "quiet" else "quiet")
		_refresh_settings_ui()
	)

	# 5. 文字大小
	_chip_font_std = UiStyleKit.make_seal_chip("標準", true)
	_chip_font_std.pressed.connect(func(): GameState.set_font_scale(1.0); _refresh_settings_ui())
	_chip_font_lg = UiStyleKit.make_seal_chip("放大", false)
	_chip_font_lg.pressed.connect(func(): GameState.set_font_scale(1.12); _refresh_settings_ui())
	_add_setting_row(sv, "文字大小", "即時調整選單、書法詩詞、工坊與提示文字尺度", [_chip_font_std, _chip_font_lg], func():
		GameState.set_font_scale(1.12 if GameState.font_scale <= 1.05 else 1.0)
		_refresh_settings_ui()
	)

	# 6. 減少動態震動（無障礙）
	_chip_motion_off = UiStyleKit.make_seal_chip("標準", true)
	_chip_motion_off.pressed.connect(func(): GameState.set_reduce_motion(false); _refresh_settings_ui())
	_chip_motion_on = UiStyleKit.make_seal_chip("減少震動", false)
	_chip_motion_on.pressed.connect(func(): GameState.set_reduce_motion(true); _refresh_settings_ui())
	_add_setting_row(sv, "畫面動態與震動", "關閉法則切換時之鏡頭微震與頓挫停格，舒緩視覺疲勞", [_chip_motion_off, _chip_motion_on], func():
		GameState.set_reduce_motion(not GameState.reduce_motion)
		_refresh_settings_ui()
	)

	# 7. 色覺強化紋樣（無障礙）
	_chip_cvd_off = UiStyleKit.make_seal_chip("關閉", true)
	_chip_cvd_off.pressed.connect(func(): GameState.set_colorblind_marks(false); _refresh_settings_ui())
	_chip_cvd_on = UiStyleKit.make_seal_chip("開啟", false)
	_chip_cvd_on.pressed.connect(func(): GameState.set_colorblind_marks(true); _refresh_settings_ui())
	_add_setting_row(sv, "色覺強化紋樣", "於內外色牆加印幾何圖騰，並於不可放置處標註禁入十字", [_chip_cvd_off, _chip_cvd_on], func():
		GameState.set_colorblind_marks(not GameState.colorblind_marks)
		_refresh_settings_ui()
	)

	# 8. 幾何輔助導線
	_chip_guide_on = UiStyleKit.make_seal_chip("開啟", true)
	_chip_guide_on.pressed.connect(func(): GameState.set_field_guides(true); _refresh_settings_ui())
	_chip_guide_off = UiStyleKit.make_seal_chip("關閉", false)
	_chip_guide_off.pressed.connect(func(): GameState.set_field_guides(false); _refresh_settings_ui())
	_add_setting_row(sv, "幾何輔助導線", "顯示光域刻度、折射射程圓環與吸附對齊十字標線", [_chip_guide_on, _chip_guide_off], func():
		GameState.set_field_guides(not GameState.show_field_guides)
		_refresh_settings_ui()
	)

	# 9. 地板格線
	_chip_grid_on = UiStyleKit.make_seal_chip("開啟", false)
	_chip_grid_on.pressed.connect(func(): GameState.set_grid_guide(true); _refresh_settings_ui())
	_chip_grid_off = UiStyleKit.make_seal_chip("關閉", true)
	_chip_grid_off.pressed.connect(func(): GameState.set_grid_guide(false); _refresh_settings_ui())
	_add_setting_row(sv, "地板格線", "在庭院石面顯示淡墨對齊參考線", [_chip_grid_on, _chip_grid_off], func():
		GameState.set_grid_guide(not GameState.show_grid_guide)
		_refresh_settings_ui()
	)

	# 10. 步數計分挑戰
	_chip_par_off = UiStyleKit.make_seal_chip("關閉", true)
	_chip_par_off.pressed.connect(func(): GameState.set_par_challenge(false); _refresh_settings_ui())
	_chip_par_on = UiStyleKit.make_seal_chip("開啟", false)
	_chip_par_on.pressed.connect(func(): GameState.set_par_challenge(true); _refresh_settings_ui())
	_add_setting_row(sv, "步數計分挑戰", "於局內與典籍顯示步數與妙手基準，適合重玩競速", [_chip_par_off, _chip_par_on], func():
		GameState.set_par_challenge(not GameState.show_par_challenge)
		_refresh_settings_ui()
	)

	# 11. 十境連通速通碼錶
	_chip_sr_off = UiStyleKit.make_seal_chip("關閉", true)
	_chip_sr_off.pressed.connect(func(): GameState.set_speedrun_timer(false); _refresh_settings_ui())
	_chip_sr_on = UiStyleKit.make_seal_chip("開啟", false)
	_chip_sr_on.pressed.connect(func(): GameState.set_speedrun_timer(true); _refresh_settings_ui())
	_add_setting_row(sv, "全境速通計時", "自初境出發時啟用連貫登頂碼錶，記錄全三十境最快時間", [_chip_sr_off, _chip_sr_on], func():
		GameState.set_speedrun_timer(not GameState.speedrun_timer_enabled)
		_refresh_settings_ui()
	)

	# 12. 重置存檔
	var btn_export_pt := UiStyleKit.make_seal_chip("匯出盲測紀錄", false)
	btn_export_pt.pressed.connect(func():
		var pt := get_node_or_null("/root/PlaytestTelemetry")
		if pt != null and pt.has_method("build_report_text"):
			pt.call("save_report")
			var txt := str(pt.call("build_report_text"))
			if DisplayServer.get_name() != "headless":
				DisplayServer.clipboard_set(txt)
			if _lbl_reset_confirm != null:
				_lbl_reset_confirm.text = "已儲存並複製盲測報表至剪貼簿（user://playtest_report.txt）。"
				_lbl_reset_confirm.visible = true
	)
	_add_setting_row(sv, "離線盲測數據匯出", "一鍵複製各境通關耗時與提示使用紀錄至剪貼簿，方便回報試玩體驗（100% 離線）", [btn_export_pt], func(): btn_export_pt.emit_signal("pressed"))

	_btn_reset_save = UiStyleKit.make_seal_chip("清除存檔", false)
	_btn_reset_save.pressed.connect(_on_reset_pressed)
	_add_setting_row(sv, "重置遊戲進度", "清除所有章節通關、殘頁與印鑑紀錄（二次確認，5 秒自動取消）", [_btn_reset_save], _on_reset_pressed)

	_lbl_reset_confirm = FontKit.make_label("", 12, UiStyleKit.ACCENT_DEEP, false)
	_lbl_reset_confirm.visible = false
	sv.add_child(_lbl_reset_confirm)

	sv.add_child(UiStyleKit.make_divider())

	var key_pad := MarginContainer.new()
	key_pad.add_theme_constant_override("margin_left", 8)
	key_pad.add_theme_constant_override("margin_right", 8)
	key_pad.add_theme_constant_override("margin_top", 2)
	key_pad.add_theme_constant_override("margin_bottom", 2)
	var kv := VBoxContainer.new()
	kv.add_theme_constant_override("separation", 5)
	key_pad.add_child(kv)

	var khead := Label.new()
	khead.text = "操作說明・鍵盤與手把"
	_reg_loc(khead, "操作說明・鍵盤與手把")
	khead.add_theme_font_override("font", FontKit.kai())
	khead.add_theme_font_size_override("font_size", 16)
	khead.add_theme_color_override("font_color", UiStyleKit.INK)
	_reg_scale(khead, 16.0)
	kv.add_child(khead)

	var krow1 := HBoxContainer.new()
	krow1.add_theme_constant_override("separation", 8)
	krow1.add_child(_make_dyn_cap("WASD", "LS", false))
	krow1.add_child(_reg_loc(_reg_scale(FontKit.make_label("移動", 12, UiStyleKit.INK_SUB, false), 12.0), "移動"))
	var sp_cap := _make_dyn_cap("Space", "A", false)
	UiStyleKit.apply_jade_keycap_style(sp_cap, true)
	krow1.add_child(sp_cap)
	krow1.add_child(_reg_loc(_reg_scale(FontKit.make_label("執起／安放", 12, UiStyleKit.JADE_DEEP, false), 12.0), "執起／安放"))
	krow1.add_child(_make_dyn_cap("Q", "X", true))
	krow1.add_child(_reg_loc(_reg_scale(FontKit.make_label("空間法則", 12, UiStyleKit.ACCENT_DEEP, false), 12.0), "空間法則"))
	kv.add_child(krow1)

	var krow2 := HBoxContainer.new()
	krow2.add_theme_constant_override("separation", 8)
	krow2.add_child(_make_dyn_cap("Z／Y", "B／RB", false))
	krow2.add_child(_reg_loc(_reg_scale(FontKit.make_label("悔步／重做　", 12, UiStyleKit.INK_SUB, false), 12.0), "悔步／重做　"))
	krow2.add_child(_make_dyn_cap("Tab", "LB", false))
	krow2.add_child(_reg_loc(_reg_scale(FontKit.make_label("全景俯瞰　", 12, UiStyleKit.INK_SUB, false), 12.0), "全景俯瞰　"))
	krow2.add_child(_make_dyn_cap("H／R", "Y／View", false))
	krow2.add_child(_reg_loc(_reg_scale(FontKit.make_label("三段提示／重來", 12, UiStyleKit.INK_SUB, false), 12.0), "三段提示／重來"))
	kv.add_child(krow2)

	var note_lbl := _reg_scale(FontKit.make_label("內建東方五聲互動配樂與環境擬音；支援鍵盤與手把隨插即用自動切換按鍵提示。", 11, UiStyleKit.INK_SUB, false), 11.0)
	_reg_loc(note_lbl, "內建東方五聲互動配樂與環境擬音；支援鍵盤與手把隨插即用自動切換按鍵提示。")
	note_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kv.add_child(note_lbl)

	var lic_lbl := _reg_scale(FontKit.make_label("製作與授權聲明｜Built with Godot Engine (MIT License) · Calligraphy Font: Yuji Syuku (SIL OFL 1.1) · 完整第三方授權見 LICENSE_THIRD_PARTY.txt", 10, UiStyleKit.INK_SUB, false), 10.0)
	lic_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kv.add_child(lic_lbl)
	sv.add_child(key_pad)

	_page_settings.add_child(UiStyleKit.make_divider())

	var set_tip := HBoxContainer.new()
	set_tip.add_theme_constant_override("separation", 8)
	set_tip.add_child(_make_dyn_cap("W／S", "D-Pad／LS", false))
	set_tip.add_child(_reg_loc(FontKit.make_label("選取選項", 12, UiStyleKit.INK_SUB, false), "選取選項"))
	set_tip.add_child(_make_dyn_cap("A／D", "A", true))
	set_tip.add_child(_reg_loc(FontKit.make_label("調整設定", 12, UiStyleKit.INK_SUB, false), "調整設定"))
	set_tip.add_child(_make_dyn_cap("Tab", "LB／RB", false))
	set_tip.add_child(_reg_loc(FontKit.make_label("切換分頁", 12, UiStyleKit.INK_SUB, false), "切換分頁"))
	_page_settings.add_child(set_tip)


func _add_setting_row(sv: VBoxContainer, title_txt: String, sub_txt: String, chips: Array[Button], action: Callable) -> void:
	var card := _make_setting_card(title_txt, sub_txt, chips)
	var row_idx := _settings_cards.size()
	card.mouse_entered.connect(func():
		_focus_idx = row_idx
		_highlight_settings_row()
	)
	sv.add_child(card)
	sv.add_child(UiStyleKit.make_divider())
	_settings_cards.append(card)
	_settings_actions.append(action)


func _make_setting_card(title_txt: String, sub_txt: String, chips: Array[Button]) -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 8, 6, 10))
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.custom_minimum_size = Vector2(180, 0)
	info.add_theme_constant_override("separation", 2)
	var tl := Label.new()
	tl.text = LocKit.tr_text(title_txt)
	tl.set_meta("loc_zh", title_txt)
	_loc_nodes.append(tl)
	tl.add_theme_font_override("font", FontKit.kai())
	tl.add_theme_font_size_override("font_size", 16)
	tl.add_theme_color_override("font_color", UiStyleKit.INK)
	_reg_scale(tl, 16.0)
	info.add_child(tl)
	var sl := _reg_scale(FontKit.make_label(LocKit.tr_text(sub_txt), 11, UiStyleKit.INK_SUB, false), 11.0)
	sl.set_meta("loc_zh", sub_txt)
	_loc_nodes.append(sl)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(sl)
	row.add_child(info)

	var chip_box := HBoxContainer.new()
	chip_box.add_theme_constant_override("separation", 5)
	for ch in chips:
		if not (ch.text in ["繁中", "EN", "日本語", "简中"]):
			ch.set_meta("loc_zh", ch.text)
			ch.text = LocKit.tr_text(ch.text)
			_loc_nodes.append(ch)
		chip_box.add_child(ch)
	row.add_child(chip_box)
	return card


func _highlight_settings_row() -> void:
	for i in range(_settings_cards.size()):
		_settings_cards[i].add_theme_stylebox_override("panel", _make_row_focus_style(i == _focus_idx))
	if _settings_scroll != null and _page_settings.visible and _settings_scroll.size.y > 40.0 and _focus_idx >= 0 and _focus_idx < _settings_cards.size():
		if _focus_idx == 0:
			_settings_scroll.scroll_vertical = 0
		else:
			_settings_scroll.ensure_control_visible(_settings_cards[_focus_idx])


func _refresh_settings_ui() -> void:
	if _corrupt_save_banner != null:
		_corrupt_save_banner.visible = GameState.is_load_corrupted()
	if _chip_loc_tw != null:
		UiStyleKit.apply_seal_chip_state(_chip_loc_tw, GameState.locale == "zh_TW")
		UiStyleKit.apply_seal_chip_state(_chip_loc_en, GameState.locale == "en")
		UiStyleKit.apply_seal_chip_state(_chip_loc_ja, GameState.locale == "ja")
		UiStyleKit.apply_seal_chip_state(_chip_loc_cn, GameState.locale == "zh_CN")
	_refresh_title_labels()
	for ln in _loc_nodes:
		if is_instance_valid(ln) and ln.has_meta("loc_zh"):
			var raw_zh := str(ln.get_meta("loc_zh"))
			if ln is Label:
				(ln as Label).text = LocKit.tr_text(raw_zh)
			elif ln is Button:
				(ln as Button).text = LocKit.tr_text(raw_zh)
	if _active_view in ["story", "chapters", "compendium", "forge", "settings"]:
		_sync_drawer_header_and_tabs(_active_view)
	UiStyleKit.apply_seal_chip_state(_chip_disp_win, GameState.display_mode == "windowed")
	UiStyleKit.apply_seal_chip_state(_chip_disp_border, GameState.display_mode == "borderless")
	UiStyleKit.apply_seal_chip_state(_chip_disp_full, GameState.display_mode == "fullscreen")

	UiStyleKit.apply_seal_chip_state(_chip_amb_high, GameState.ambient_volume > 0.65)
	UiStyleKit.apply_seal_chip_state(_chip_amb_soft, GameState.ambient_volume > 0.05 and GameState.ambient_volume <= 0.65)
	UiStyleKit.apply_seal_chip_state(_chip_amb_off, GameState.ambient_volume <= 0.05)

	UiStyleKit.apply_seal_chip_state(_chip_sfx_high, GameState.sfx_volume > 0.65)
	UiStyleKit.apply_seal_chip_state(_chip_sfx_soft, GameState.sfx_volume > 0.05 and GameState.sfx_volume <= 0.65)
	UiStyleKit.apply_seal_chip_state(_chip_sfx_off, GameState.sfx_volume <= 0.05)

	var is_quiet := GameState.rule_hint_mode == "quiet"
	UiStyleKit.apply_seal_chip_state(_chip_hint_quiet, is_quiet)
	UiStyleKit.apply_seal_chip_state(_chip_hint_explicit, not is_quiet)

	var is_lg := GameState.font_scale > 1.05
	UiStyleKit.apply_seal_chip_state(_chip_font_std, not is_lg)
	UiStyleKit.apply_seal_chip_state(_chip_font_lg, is_lg)

	UiStyleKit.apply_seal_chip_state(_chip_motion_off, not GameState.reduce_motion)
	UiStyleKit.apply_seal_chip_state(_chip_motion_on, GameState.reduce_motion)

	UiStyleKit.apply_seal_chip_state(_chip_cvd_off, not GameState.colorblind_marks)
	UiStyleKit.apply_seal_chip_state(_chip_cvd_on, GameState.colorblind_marks)

	UiStyleKit.apply_seal_chip_state(_chip_guide_on, GameState.show_field_guides)
	UiStyleKit.apply_seal_chip_state(_chip_guide_off, not GameState.show_field_guides)
	UiStyleKit.apply_seal_chip_state(_chip_grid_on, GameState.show_grid_guide)
	UiStyleKit.apply_seal_chip_state(_chip_grid_off, not GameState.show_grid_guide)
	UiStyleKit.apply_seal_chip_state(_chip_par_off, not GameState.show_par_challenge)
	UiStyleKit.apply_seal_chip_state(_chip_par_on, GameState.show_par_challenge)
	UiStyleKit.apply_seal_chip_state(_chip_sr_off, not GameState.speedrun_timer_enabled)
	UiStyleKit.apply_seal_chip_state(_chip_sr_on, GameState.speedrun_timer_enabled)

	UiStyleKit.apply_seal_chip_state(_btn_reset_save, _reset_armed)
	if _reset_armed:
		var warn_sb := StyleBoxFlat.new()
		warn_sb.bg_color = Color("#C94A38")
		warn_sb.border_color = Color("#8C2416")
		warn_sb.set_border_width_all(1)
		warn_sb.border_width_bottom = 2
		warn_sb.set_corner_radius_all(9)
		warn_sb.content_margin_left = 14
		warn_sb.content_margin_right = 14
		warn_sb.content_margin_top = 4
		warn_sb.content_margin_bottom = 4
		_btn_reset_save.add_theme_stylebox_override("normal", warn_sb)
		_btn_reset_save.add_theme_stylebox_override("hover", warn_sb)
		_btn_reset_save.add_theme_color_override("font_color", Color("#FFFDF8"))
		_btn_reset_save.add_theme_color_override("font_hover_color", Color("#FFFDF8"))
	_btn_reset_save.text = LocKit.tr_text("確認清除" if _reset_armed else "清除存檔")
	if not _reset_armed:
		_lbl_reset_confirm.text = ""
		_lbl_reset_confirm.visible = false
	_highlight_settings_row()


func _on_reset_pressed() -> void:
	if not _reset_armed:
		_reset_armed = true
		_reset_arm_timer = 5.0
		_refresh_settings_ui()
		_lbl_reset_confirm.text = "請於 5 秒內再按一次「確認清除」，將永久刪除全部通關、殘頁與印鑑紀錄。"
		_lbl_reset_confirm.visible = true
		return
	GameState.reset_all_progress()
	_reset_armed = false
	_reset_arm_timer = 0.0
	_refresh_settings_ui()
	_lbl_reset_confirm.text = "已清除所有存檔與關卡進度，隨時可自初境重新出發。"
	_lbl_reset_confirm.visible = true


## 典籍收錄專用「純幾何章節八角紋章」
class _EmblemIcon extends Control:
	var _mode: String
	var _pal: Dictionary
	var _unlocked: bool

	func _init(mode: String, pal: Dictionary, unlocked: bool) -> void:
		_mode = mode
		_pal = pal
		_unlocked = unlocked
		custom_minimum_size = Vector2(38, 38)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var rad := 16.5
		var oct := PackedVector2Array()
		for i in range(8):
			var a := float(i) * (TAU / 8.0) + PI / 8.0
			oct.append(c + Vector2(cos(a), sin(a)) * rad)
		var fill_c := Color(0.99, 0.97, 0.92, 0.92) if _unlocked else Color(0.92, 0.90, 0.86, 0.48)
		var gold_c: Color = _pal.get("gold", UiStyleKit.GOLD)
		var rim_c := gold_c if _unlocked else Color(UiStyleKit.INK_SUB.r, UiStyleKit.INK_SUB.g, UiStyleKit.INK_SUB.b, 0.42)
		draw_colored_polygon(oct, fill_c)
		var oct_line := oct.duplicate()
		oct_line.append(oct[0])
		draw_polyline(oct_line, rim_c, 1.5 if _unlocked else 1.1, true)
		ArtifactDrawKit.draw_chapter_emblem(self, c, _mode, 10.8, _pal, _unlocked, 0.0, {"gui_ok": true, "ju_ok": true})
