class_name ForgeEditorUI
extends Control
## 《文境造景・Axiom Forge》v17.1 所見即所得編輯器：委派 ForgeBlueprintController、全屬性編輯、四角縮放、R/M/Ctrl+D/Ctrl+Y、即時法則射程預覽與卷軸名片匯出

signal exit_to_library_requested
signal playtest_started(bp: Dictionary, is_author_verify: bool)
signal editor_resumed
signal blueprint_live_updated(bp: Dictionary)
signal blueprint_saved(entry: Dictionary)
signal result_modal_toggled(is_open: bool)

const EDITOR_PAN_X := 114.0
const EDITOR_SCALE := 0.84
const HANDLE_RADIUS := 10.0

var _world: CourtyardWorld
var _ctrl: ForgeBlueprintController = ForgeBlueprintController.new()
var _active_tool: String = "select"
var _grid_snap: bool = true
var _show_grid: bool = true
var _preview_q_overlay: bool = false
var _editing_active: bool = false
var _playtest_active: bool = false
var _playtest_is_verify: bool = false
var _playtest_elapsed_ms: int = 0
var _playtest_timer_running: bool = false
var _playtest_entry_id: String = ""
var _exporting_card: bool = false
var _opened_verified: bool = false
var _pending_exit_confirm: bool = false
var _pending_exit_timer: float = 0.0
var _overlay_settle_frames: int = 0
var _last_drag_snap: Vector2 = Vector2(-99999.0, -99999.0)

# 拖曳狀態："" | "move" | "resize:tl" | "resize:tr" | "resize:bl" | "resize:br"
var _drag_mode: String = ""
var _drag_offset: Vector2 = Vector2.ZERO
var _drag_snapshot_taken: bool = false
var _hover_local: Vector2 = Vector2(-9999.0, -9999.0)

# UI 元件
var _canvas_overlay: _ForgeCanvasOverlay
var _editor_chrome: Control
var _top_bar: PanelContainer
var _mode_opt: OptionButton
var _dual_law_opt: OptionButton
var _title_edit: LineEdit
var _author_edit: LineEdit
var _quote_edit: LineEdit
var _sec_box: VBoxContainer
var _sec_title_edit: LineEdit
var _sec_line_edit: LineEdit
var _lbl_verify_pill: Label
var _verify_pill_panel: PanelContainer
var _btn_undo: Button
var _btn_redo: Button
var _btn_q_prev: Button
var _btn_playtest: Button
var _btn_export: Button
var _btn_save: Button
var _btn_back: Button
var _btn_grid: Button
var _tool_list_box: VBoxContainer
var _tool_buttons: Dictionary = {}
var _tool_meta: Dictionary = {} # tool_id -> Dictionary
var _sel_actions_box: HBoxContainer
var _btn_act_rot: Button
var _btn_act_dup: Button
var _btn_act_mir: Button
var _btn_act_prop: Button
var _lbl_sel_info: Label
var _lbl_tool_hint: Label
var _toast_panel: PanelContainer
var _lbl_toast: Label
var _toast_timer: float = 0.0

# 試玩／自證通關輕透計時條與結算浮卡
var _play_bar: PanelContainer
var _lbl_play_mode: Label
var _lbl_play_timer: Label
var _lbl_play_bench: Label
var _result_modal: Control
var _lbl_res_title: Label
var _lbl_res_stats: Label
var _lbl_res_sub: Label
var _btn_res_copy: Button
var _btn_res_card: Button
var _btn_res_remix: Button
var _btn_res_primary: Button
var _btn_res_secondary: Button


func setup(world_ref: CourtyardWorld) -> void:
	_world = world_ref


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_ui()
	resized.connect(func(): _overlay_settle_frames = 3)
	GameState.settings_changed.connect(_apply_font_scale_live)
	_apply_font_scale_live()
	visible = false


func _apply_font_scale_live() -> void:
	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	if _lbl_sel_info != null:
		_lbl_sel_info.add_theme_font_size_override("font_size", int(round(11.0 * fs)))
	if _lbl_tool_hint != null:
		_lbl_tool_hint.add_theme_font_size_override("font_size", int(round(11.0 * fs)))
	if _lbl_toast != null:
		_lbl_toast.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
	if _lbl_play_mode != null:
		_lbl_play_mode.add_theme_font_size_override("font_size", int(round(15.0 * fs)))
	if _lbl_play_timer != null:
		_lbl_play_timer.add_theme_font_size_override("font_size", int(round(13.0 * fs)))
	# 切換語系時原地即時刷新工坊編輯器按鈕、佔位字與工具庫
	if _btn_undo != null:
		_btn_undo.text = LocKit.tr_text("復原")
		_btn_undo.tooltip_text = LocForge.tr_f("復原上一步（Ctrl+Z）")
	if _btn_redo != null:
		_btn_redo.text = LocKit.tr_text("重做")
		_btn_redo.tooltip_text = LocForge.tr_f("重做步驟（Ctrl+Y）")
	if _btn_q_prev != null:
		_btn_q_prev.text = LocForge.tr_f("法則預覽：開" if _preview_q_overlay else "法則預覽")
	if _btn_playtest != null:
		_btn_playtest.text = LocKit.tr_text("實機自證")
	if _btn_save != null:
		_btn_save.text = LocKit.tr_text("存書架")
	if _btn_back != null and not _pending_exit_confirm:
		_btn_back.text = LocKit.tr_text("返回")
	if _btn_grid != null:
		_btn_grid.text = LocForge.tr_f("格線吸附：開" if _show_grid else "格線吸附：關")
	if _btn_act_rot != null:
		_btn_act_rot.text = LocForge.tr_f("轉 90°")
	if _btn_act_dup != null:
		_btn_act_dup.text = LocForge.tr_f("複製")
	if _btn_act_mir != null:
		_btn_act_mir.text = LocForge.tr_f("鏡射")
	if _title_edit != null:
		_title_edit.placeholder_text = LocForge.tr_f("庭院題名……")
	if _author_edit != null:
		_author_edit.placeholder_text = LocForge.tr_f("作者署名")
	if _quote_edit != null:
		_quote_edit.placeholder_text = LocForge.tr_f("輸入庭院詩句題詞……")
	if _btn_res_copy != null:
		_btn_res_copy.text = LocForge.tr_f("複製碼 (C)")
	if _btn_res_card != null:
		_btn_res_card.text = LocForge.tr_f("匯出名片 (E)")
	if _btn_res_remix != null:
		_btn_res_remix.text = LocForge.tr_f("改編此境")
	if _editing_active and _tool_list_box != null and not _ctrl.bp.is_empty():
		_refresh_verify_pill()
		_rebuild_tool_palette()
		_refresh_selection_readout()


func _process(delta: float) -> void:
	if _toast_timer > 0.0 and _toast_panel != null:
		_toast_timer = maxf(0.0, _toast_timer - delta)
		_toast_panel.modulate.a = clampf(_toast_timer / 0.45, 0.0, 1.0)
		_toast_panel.visible = _toast_timer > 0.01
	if _pending_exit_timer > 0.0:
		_pending_exit_timer = maxf(0.0, _pending_exit_timer - delta)
		if _pending_exit_timer <= 0.0:
			_clear_pending_exit_confirm()
	if _playtest_active and _playtest_timer_running:
		_playtest_elapsed_ms += int(round(delta * 1000.0))
		if _lbl_play_timer != null:
			var acts := int(_world.get_active_state().get("actions", 0)) if _world != null else 0
			_lbl_play_timer.text = _fmt_play_timer(acts, _playtest_elapsed_ms)
	if _editing_active and _canvas_overlay != null and _overlay_settle_frames > 0:
		_overlay_settle_frames -= 1
		_canvas_overlay.queue_redraw()


func open_editor(raw_bp: Dictionary, preserve_undo: bool = false) -> void:
	_ctrl.load_blueprint(raw_bp, preserve_undo)
	if not preserve_undo:
		var bid := str(_ctrl.bp.get("id", ""))
		_opened_verified = bool(_ctrl.bp.get("author_verified", false)) and not bid.begins_with("official_") and not bid.begins_with("remix_")
	_clear_pending_exit_confirm()
	_overlay_settle_frames = 4
	_editing_active = true
	_playtest_active = false
	_playtest_timer_running = false
	_drag_mode = ""
	_drag_snapshot_taken = false
	_last_drag_snap = Vector2(-99999.0, -99999.0)
	_active_tool = "select"
	visible = true
	_editor_chrome.visible = true
	_canvas_overlay.visible = true
	_play_bar.visible = false
	_set_result_modal_visible(false)

	_sync_header_from_bp()
	_rebuild_tool_palette()
	_refresh_history_buttons()
	_refresh_selection_readout()
	_push_bp_to_world(true, false)
	editor_resumed.emit()


func open_playtest_direct(entry: Dictionary) -> void:
	var bp_clean := ForgeSchema.sanitize_blueprint(entry.get("blueprint", {}))
	var play_err := ForgeSchema.validate_playable(bp_clean)
	if play_err != "":
		show_toast("此庭院配置異常：%s" % play_err, 4.0)
		return
	_editing_active = false
	_clear_pending_exit_confirm()
	_ctrl.load_blueprint(bp_clean, false)
	_sync_header_from_bp()
	_playtest_entry_id = str(entry.get("id", _ctrl.bp.get("id", "")))
	_playtest_active = true
	_playtest_is_verify = false
	_playtest_elapsed_ms = 0
	_playtest_timer_running = true
	visible = true
	_editor_chrome.visible = false
	_canvas_overlay.visible = false
	_set_result_modal_visible(false)
	_play_bar.visible = true
	_refresh_play_bar_header()
	playtest_started.emit(_ctrl.bp, false)


func start_author_verify_playtest() -> void:
	if not _editing_active:
		return
	_commit_text_fields()
	var err := ForgeSchema.validate_playable(_ctrl.bp)
	if err != "":
		show_toast(err, 4.0)
		return
	_editing_active = false
	_playtest_active = true
	_playtest_is_verify = true
	_playtest_entry_id = str(_ctrl.bp.get("id", ""))
	_playtest_elapsed_ms = 0
	_playtest_timer_running = true
	_editor_chrome.visible = false
	_canvas_overlay.visible = false
	_set_result_modal_visible(false)
	_play_bar.visible = true
	_refresh_play_bar_header()
	playtest_started.emit(_ctrl.bp, true)


func on_playtest_reset() -> void:
	if _playtest_active:
		_playtest_elapsed_ms = 0
		_playtest_timer_running = true
		_play_bar.visible = true
		_set_result_modal_visible(false)
		_refresh_play_bar_header()


func on_custom_level_cleared(actions: int, secret_found: bool, persist_record: bool = true) -> void:
	if not _playtest_active:
		return
	_playtest_timer_running = false
	var t_ms := maxi(100, _playtest_elapsed_ms)
	if _lbl_play_timer != null:
		_lbl_play_timer.text = _fmt_play_timer(maxi(0, actions), t_ms)
	_play_bar.visible = false

	if _playtest_is_verify:
		var acts_ok := maxi(0, actions)
		var v_hash := ForgeSchema.compute_blueprint_hash(_ctrl.bp)
		_ctrl.bp["author_verified"] = true
		_ctrl.bp["author_actions"] = acts_ok
		_ctrl.bp["author_time_ms"] = t_ms
		_ctrl.bp["author_secret_cleared"] = secret_found
		_ctrl.bp["verified_hash"] = v_hash
		_ctrl.bp["bench_seal"] = ForgeSchema.compute_benchmark_seal(v_hash, acts_ok, t_ms, secret_found)
		_ctrl.dirty = false
		if persist_record:
			var saved := ForgeLibrary.save_entry(_ctrl.bp, false)
			_ctrl.bp = saved["blueprint"]
			blueprint_saved.emit(saved)
			GameState.unlock_achievement("forge_creator")
		_lbl_res_title.text = LocKit.tr_text("自證通關・作者基準已封印")
		var sec_txt := (" | " + LocKit.tr_text("並親證隱藏殘頁")) if secret_found else ""
		if GameState.locale == "en":
			_lbl_res_stats.text = "%s | Author Par: %d steps · %s%s" % [str(_ctrl.bp["title"]), acts_ok, ForgeSchema.format_time_ms(t_ms), sec_txt]
		else:
			_lbl_res_stats.text = "《%s》　｜　作者基準：%d 步・%s%s" % [str(_ctrl.bp["title"]), acts_ok, ForgeSchema.format_time_ms(t_ms), sec_txt]
		_lbl_res_sub.text = "警告：本機書架存檔受損處於唯讀護盾，本次自證尚未寫入磁碟；請回書架點選「重建書架」後再儲存。" if ForgeLibrary.is_load_corrupted() else LocKit.tr_text("本庭院已驗證可解並自動存入工坊書架，現可複製 AXF1 分享短碼或匯出宣紙卷軸名片邀請好友挑戰。")
		_btn_res_copy.visible = true
		_btn_res_card.visible = true
		_btn_res_remix.visible = false
		_btn_res_primary.text = LocKit.tr_text("返回編輯精修 (Enter)")
		_btn_res_secondary.text = LocKit.tr_text("回書架 (Esc)")
	else:
		if persist_record:
			ForgeLibrary.record_play_clear(_playtest_entry_id, actions, t_ms, secret_found)
			GameState.unlock_achievement("forge_challenger")
		var auth_a := int(_ctrl.bp.get("author_actions", 0))
		var auth_t := int(_ctrl.bp.get("author_time_ms", 0))
		var beat_txt := LocKit.tr_text("通關達成！")
		var did_beat := false
		if bool(_ctrl.bp.get("author_verified", false)) and auth_t > 0:
			if actions < auth_a or (actions == auth_a and t_ms < auth_t):
				beat_txt = LocKit.tr_text("青出於藍・超越作者基準！")
				did_beat = true
			elif actions == auth_a:
				beat_txt = LocKit.tr_text("妙手齊肩・追平作者步數！")
		if persist_record:
			if did_beat:
				GameState.unlock_achievement("beat_author")
			if ForgeLibrary.get_official_cleared_count() >= 10:
				GameState.unlock_achievement("ten_trials")
		_lbl_res_title.text = beat_txt
		var sec_p := (" | " + LocKit.tr_text("尋得隱藏殘頁")) if secret_found else ""
		if GameState.locale == "en":
			_lbl_res_stats.text = "Your Result: %d steps · %s | Author Par: %d steps · %s%s" % [
				actions, ForgeSchema.format_time_ms(t_ms),
				auth_a, ForgeSchema.format_time_ms(auth_t), sec_p
			]
		else:
			_lbl_res_stats.text = "你的成績：%d 步・%s　｜　作者基準：%d 步・%s%s" % [
				actions, ForgeSchema.format_time_ms(t_ms),
				auth_a, ForgeSchema.format_time_ms(auth_t), sec_p
			]
		_lbl_res_sub.text = LocKit.tr_text("可再戰刷新紀錄、匯出卷軸名片，或一鍵改編此境為你的專屬版本。")
		var is_ver := bool(_ctrl.bp.get("author_verified", false))
		_btn_res_copy.visible = is_ver
		_btn_res_card.visible = is_ver
		_btn_res_remix.visible = true
		_btn_res_primary.text = LocKit.tr_text("再戰更佳紀錄 (Enter)")
		_btn_res_secondary.text = LocKit.tr_text("回書架 (Esc)")
	_set_result_modal_visible(true)


func is_exporting_card() -> bool:
	return _exporting_card


func _set_result_modal_visible(open_flag: bool) -> void:
	if _result_modal != null:
		_result_modal.visible = open_flag
	result_modal_toggled.emit(open_flag)


func hide_forge() -> void:
	_editing_active = false
	_playtest_active = false
	_playtest_timer_running = false
	visible = false
	_set_result_modal_visible(false)


func is_editing() -> bool:
	return visible and _editing_active


func is_playtesting() -> bool:
	return visible and _playtest_active


func is_result_open() -> bool:
	return visible and _result_modal != null and _result_modal.visible


func has_text_focus() -> bool:
	return _any_text_edit_focused() != null


func _clear_pending_exit_confirm() -> void:
	_pending_exit_confirm = false
	_pending_exit_timer = 0.0
	if _btn_back != null and is_instance_valid(_btn_back):
		_btn_back.text = LocKit.tr_text("返回")
		UiStyleKit.apply_seal_chip_state(_btn_back, false)


func _any_text_edit_focused() -> LineEdit:
	for ed in [_title_edit, _author_edit, _quote_edit, _sec_title_edit, _sec_line_edit]:
		if ed != null and ed.has_focus():
			return ed
	return null


func _release_all_text_focus() -> void:
	var focused := _any_text_edit_focused()
	if focused != null:
		_commit_text_fields()
		focused.release_focus()


func handle_key(keycode: Key, ctrl_pressed: bool = false) -> bool:
	if not visible:
		return false
	if _exporting_card:
		return true
	var focused_ed := _any_text_edit_focused()
	if focused_ed != null:
		if keycode == KEY_ESCAPE or keycode == KEY_ENTER or keycode == KEY_KP_ENTER:
			_commit_text_fields()
			focused_ed.release_focus()
			return true
		return false
	if _result_modal.visible:
		match keycode:
			KEY_ESCAPE:
				_on_result_secondary()
				return true
			KEY_ENTER, KEY_KP_ENTER:
				_on_result_primary()
				return true
			KEY_C:
				if _btn_res_copy.visible:
					_on_export_pressed()
				return true
			KEY_E:
				if _btn_res_card.visible:
					_on_export_card_pressed()
				return true
		return false
	if _playtest_active:
		if keycode == KEY_ESCAPE:
			if _playtest_is_verify:
				open_editor(_ctrl.bp, true)
			else:
				hide_forge()
				exit_to_library_requested.emit()
			return true
		return false
	if _editing_active:
		if ctrl_pressed:
			if keycode == KEY_Z:
				trigger_undo()
				return true
			if keycode == KEY_Y:
				trigger_redo()
				return true
			if keycode == KEY_D:
				_on_duplicate_selected()
				return true
			if keycode == KEY_S:
				_on_save_pressed()
				return true
		var nudge_step := 4.0 if Input.is_key_pressed(KEY_SHIFT) else ForgeSchema.GRID_STEP
		match keycode:
			KEY_ESCAPE:
				_handle_progressive_escape()
				return true
			KEY_F5:
				start_author_verify_playtest()
				return true
			KEY_G:
				_toggle_grid()
				return true
			KEY_P:
				_toggle_q_preview()
				return true
			KEY_R:
				_on_rotate_selected()
				return true
			KEY_M:
				_on_mirror_selected()
				return true
			KEY_T:
				_on_cycle_prop(1)
				return true
			KEY_EQUAL, KEY_KP_ADD:
				_on_cycle_prop(1)
				return true
			KEY_MINUS, KEY_KP_SUBTRACT:
				_on_cycle_prop(-1)
				return true
			KEY_UP:
				return _nudge_selected(Vector2(0.0, -nudge_step))
			KEY_DOWN:
				return _nudge_selected(Vector2(0.0, nudge_step))
			KEY_LEFT:
				return _nudge_selected(Vector2(-nudge_step, 0.0))
			KEY_RIGHT:
				return _nudge_selected(Vector2(nudge_step, 0.0))
			KEY_DELETE, KEY_BACKSPACE:
				_delete_selected()
				return true
	return false


func _handle_progressive_escape() -> void:
	if _active_tool != "select":
		_select_tool("select", "點選拖曳或拉四角縮放\nR 旋轉・M 鏡射・Ctrl+D 複製")
		show_toast("已切回「選取移動」工具。", 1.8)
		return
	if not _ctrl.sel.is_empty():
		_ctrl.sel.clear()
		_refresh_selection_readout()
		if _canvas_overlay != null:
			_canvas_overlay.queue_redraw()
		return
	_on_exit_editor()


func trigger_undo() -> void:
	if not _editing_active:
		return
	_release_all_text_focus()
	var res := _ctrl.undo()
	if not bool(res["ok"]):
		show_toast("目前沒有可復原的編輯步驟。", 2.0)
		return
	_drag_mode = ""
	_after_blueprint_mutated(bool(res["mode_changed"]))
	if SoundScape != null:
		SoundScape.play_undo()
	show_toast("已復原上一步編輯（剩餘 %d 步）。" % int(res["remaining"]), 2.0)


func trigger_redo() -> void:
	if not _editing_active:
		return
	_release_all_text_focus()
	var res := _ctrl.redo()
	if not bool(res["ok"]):
		show_toast("目前沒有可重做的編輯步驟。", 2.0)
		return
	_drag_mode = ""
	_after_blueprint_mutated(bool(res["mode_changed"]))
	if SoundScape != null:
		SoundScape.play_snap_tick()
	show_toast("已重做編輯步驟（尚餘 %d 步可重做）。" % int(res["remaining"]), 2.0)


func _after_blueprint_mutated(mode_changed: bool = false) -> void:
	_sync_header_from_bp()
	if mode_changed:
		_rebuild_tool_palette()
	else:
		_refresh_tool_quotas()
	_refresh_history_buttons()
	_refresh_selection_readout()
	_push_bp_to_world(false, not mode_changed)


func _refresh_history_buttons() -> void:
	if _btn_undo != null:
		var has_u := _ctrl.can_undo()
		_btn_undo.disabled = not has_u
		_btn_undo.modulate.a = 1.0 if has_u else 0.45
	if _btn_redo != null:
		var has_r := _ctrl.can_redo()
		_btn_redo.disabled = not has_r
		_btn_redo.modulate.a = 1.0 if has_r else 0.45


func show_toast(msg: String, sec: float = 3.2) -> void:
	if _lbl_toast == null or _toast_panel == null or msg == "":
		return
	_lbl_toast.text = msg
	_toast_panel.visible = true
	_toast_panel.modulate.a = 1.0
	_toast_timer = sec


func get_current_blueprint() -> Dictionary:
	_commit_text_fields()
	return _ctrl.bp.duplicate(true)


func get_controller() -> ForgeBlueprintController:
	return _ctrl


func _commit_text_fields() -> void:
	if not _editing_active or _title_edit == null:
		return
	var t := _title_edit.text
	var a := _author_edit.text if _author_edit != null else str(_ctrl.bp.get("author", "旅人"))
	var q := _quote_edit.text if _quote_edit != null else str(_ctrl.bp.get("quote", ""))
	var st := _sec_title_edit.text if _sec_title_edit != null else ""
	var sl := _sec_line_edit.text if _sec_line_edit != null else ""
	_ctrl.set_metadata(t, a, q, st, sl)


func _push_bp_to_world(instant_cam: bool = false, preserve_water: bool = true) -> void:
	if _world == null:
		return
	_ctrl.bp = ForgeSchema.sanitize_blueprint(_ctrl.bp)
	var lv := ForgeSchema.compile_to_level(_ctrl.bp)
	_world.focus_custom_level(lv, false, true, instant_cam, preserve_water)
	_world.set_side_pan(EDITOR_PAN_X, instant_cam, EDITOR_SCALE)
	blueprint_live_updated.emit(_ctrl.bp)
	if _canvas_overlay != null:
		_canvas_overlay.queue_redraw()


static func _fmt_play_timer(acts: int, ms: int) -> String:
	if GameState.locale == "en":
		return "Steps %d | Time %s" % [acts, ForgeSchema.format_time_ms(ms)]
	elif GameState.locale == "ja":
		return "手数 %d　｜　時間 %s" % [acts, ForgeSchema.format_time_ms(ms)]
	return "步數 %d　｜　計時 %s" % [acts, ForgeSchema.format_time_ms(ms)]


func _refresh_play_bar_header() -> void:
	var mode_k := str(_ctrl.bp.get("mode", "grand_synthesis"))
	var m_info := ForgeSchema.get_mode_info(mode_k)
	var loc_m := LocLore.get_mode_name(mode_k, str(m_info["name"]))
	if _playtest_is_verify:
		_lbl_play_mode.text = "%s | %s (%s)" % [LocKit.tr_text("自證檢核"), str(_ctrl.bp["title"]), loc_m]
		_lbl_play_bench.text = LocKit.tr_text("親手由起點抵達終點即可封印基準並解鎖 AXF1 分享碼")
	else:
		_lbl_play_mode.text = "%s | %s (%s)" % [LocKit.tr_text("工坊挑戰"), str(_ctrl.bp["title"]), loc_m]
		var aa := int(_ctrl.bp.get("author_actions", 0))
		var at := int(_ctrl.bp.get("author_time_ms", 0))
		if bool(_ctrl.bp.get("author_verified", false)):
			if GameState.locale == "en":
				_lbl_play_bench.text = "Author Par: %d steps · %s" % [aa, ForgeSchema.format_time_ms(at)]
			else:
				_lbl_play_bench.text = "作者基準：%d 步・%s" % [aa, ForgeSchema.format_time_ms(at)]
		else:
			_lbl_play_bench.text = LocKit.tr_text("本關尚未封印作者基準")
	_lbl_play_timer.text = _fmt_play_timer(0, 0)


func _sync_header_from_bp() -> void:
	var cur_mode := str(_ctrl.bp.get("mode", "grand_synthesis"))
	for i in range(ForgeSchema.MODE_CATALOG.size()):
		if str(ForgeSchema.MODE_CATALOG[i]["mode"]) == cur_mode:
			_mode_opt.selected = i
			break
	if _dual_law_opt != null:
		var ex_h: Dictionary = _ctrl.bp.get("extra", {}) if typeof(_ctrl.bp.get("extra", {})) == TYPE_DICTIONARY else {}
		var dl_h := str(ex_h.get("dual_law", ""))
		_dual_law_opt.selected = 1 if dl_h == "well_walls" else (2 if dl_h == "mirror_leaf" else 0)
	_title_edit.text = str(_ctrl.bp.get("title", ""))
	if _author_edit != null:
		_author_edit.text = str(_ctrl.bp.get("author", "旅人"))
	if _quote_edit != null:
		_quote_edit.text = str(_ctrl.bp.get("quote", ""))
	var sec: Array = _ctrl.bp.get("secret", [])
	if _sec_box != null:
		_sec_box.visible = sec.size() >= 4
		if sec.size() >= 4:
			_sec_title_edit.text = str(sec[2])
			_sec_line_edit.text = str(sec[3])
	_refresh_verify_pill()


func _refresh_verify_pill() -> void:
	var ok := bool(_ctrl.bp.get("author_verified", false))
	if ok:
		_lbl_verify_pill.text = LocForge.fmt("已自證・%d 步・%s", [int(_ctrl.bp["author_actions"]), ForgeSchema.format_time_ms(int(_ctrl.bp["author_time_ms"]))])
		_lbl_verify_pill.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
		_verify_pill_panel.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.86, 0.95, 0.93, 0.96), UiStyleKit.JADE, 9, 4, 8))
		_btn_export.text = LocKit.tr_text("複製碼")
		UiStyleKit.apply_seal_chip_state(_btn_export, true)
		_btn_export.modulate.a = 1.0
		_btn_export.tooltip_text = LocForge.tr_f("複製 AXF1 離線分享短碼至剪貼簿")
	else:
		_lbl_verify_pill.text = LocKit.tr_text("待自證")
		_lbl_verify_pill.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP)
		_verify_pill_panel.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.99, 0.93, 0.89, 0.96), UiStyleKit.ACCENT, 9, 4, 8))
		_btn_export.text = LocKit.tr_text("待自證")
		UiStyleKit.apply_seal_chip_state(_btn_export, false)
		_btn_export.modulate.a = 0.72
		_btn_export.tooltip_text = LocForge.tr_f("請先點選「實機自證」親手通關一次以解鎖分享碼")


func _rebuild_tool_palette() -> void:
	for c in _tool_list_box.get_children():
		c.queue_free()
	_tool_buttons.clear()
	_tool_meta.clear()
	var ex_p: Dictionary = _ctrl.bp.get("extra", {}) if typeof(_ctrl.bp.get("extra", {})) == TYPE_DICTIONARY else {}
	var tools := ForgeSchema.get_tools_for_mode(str(_ctrl.bp.get("mode", "grand_synthesis")), str(ex_p.get("dual_law", "")))
	var group_titles := {"core": LocForge.tr_f("核心點位"), "mechanic": LocForge.tr_f("空間機關"), "decor": LocForge.tr_f("庭院景致")}
	var last_group := ""
	for td in tools:
		var grp := str(td.get("group", "core"))
		if grp != last_group:
			last_group = grp
			var g_lbl := FontKit.make_label(str(group_titles.get(grp, "")), 10, Color(0.32, 0.42, 0.48, 0.86), false)
			if _tool_list_box.get_child_count() > 0:
				var sp_g := Control.new()
				sp_g.custom_minimum_size = Vector2(0, 2)
				_tool_list_box.add_child(sp_g)
			_tool_list_box.add_child(g_lbl)
		var tid := str(td["id"])
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 23)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", FontKit.sans())
		btn.add_theme_font_size_override("font_size", 12)
		btn.pressed.connect(func(): _select_tool(tid, LocForge.tr_f(str(td.get("hint", "在右側庭院畫布點按放置物件")))))
		_tool_list_box.add_child(btn)
		_tool_buttons[tid] = btn
		_tool_meta[tid] = td
	_refresh_tool_quotas()
	_select_tool("select", LocForge.tr_f("點選拖曳或拉四角縮放\nR 旋轉・M 鏡射・Ctrl+D 複製"))


func _refresh_tool_quotas() -> void:
	for tid_k in _tool_buttons.keys():
		var tid := str(tid_k)
		var btn: Button = _tool_buttons[tid]
		var td: Dictionary = _tool_meta.get(tid, {})
		var base_lbl := LocForge.tr_f(str(td.get("label", tid)))
		if tid in ["select", "start", "goal", "erase", "gate"]:
			btn.text = base_lbl
		elif tid == "secret":
			btn.text = "%s (%d/1)" % [base_lbl, _ctrl.get_tool_count("secret")]
		else:
			var lim := ForgeSchema.get_tool_limit(tid)
			var cnt := _ctrl.get_tool_count(tid)
			btn.text = "%s  %d/%d" % [base_lbl, cnt, lim]


func _select_tool(tid: String, hint_txt: String) -> void:
	_release_all_text_focus()
	_active_tool = tid
	_lbl_tool_hint.text = hint_txt
	for k in _tool_buttons.keys():
		var b: Button = _tool_buttons[k]
		var act := (str(k) == tid)
		var bg := Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.14) if act else Color(0.98, 0.97, 0.94, 0.72)
		var rim := UiStyleKit.ACCENT if act else Color(0.24, 0.34, 0.40, 0.22)
		var sb := UiStyleKit.paper_box(bg, rim, 9, 2, 6)
		if act:
			sb.border_width_left = 3
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", UiStyleKit.paper_box(Color(UiStyleKit.JADE.r, UiStyleKit.JADE.g, UiStyleKit.JADE.b, 0.14), UiStyleKit.JADE, 9, 2, 6))
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP if act else UiStyleKit.INK)
		b.add_theme_color_override("font_hover_color", UiStyleKit.JADE_DEEP)
	if _canvas_overlay != null:
		_canvas_overlay.queue_redraw()
	if SoundScape != null:
		SoundScape.play_ui_move()


func _refresh_selection_readout() -> void:
	if _lbl_sel_info == null:
		return
	var has_sel := not _ctrl.sel.is_empty()
	if _sel_actions_box != null:
		_sel_actions_box.visible = has_sel
	if not has_sel:
		_lbl_sel_info.text = "Ctrl+Z/Y 復原重做・P 法則預覽・F5 自證"
		_lbl_sel_info.add_theme_color_override("font_color", UiStyleKit.INK_SUB)
		return
	var cat := str(_ctrl.sel.get("cat", ""))
	var idx := int(_ctrl.sel.get("idx", 0))
	var is_rect := str(_ctrl.sel.get("kind", "")) == "rect"
	var dname := ForgeSchema.get_entity_display_name(cat, str(_ctrl.bp.get("mode", "")), _ctrl.bp, idx)
	if is_rect:
		var r := _ctrl.get_selected_rect()
		_lbl_sel_info.text = LocForge.fmt("已選：%s（%d×%d）", [dname, int(round(r.size.x)), int(round(r.size.y))])
	else:
		var pt := _ctrl.get_selected_origin()
		_lbl_sel_info.text = LocForge.fmt("已選：%s（%d, %d）", [dname, int(round(pt.x)), int(round(pt.y))])
	_lbl_sel_info.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)

	if _btn_act_rot != null:
		_btn_act_rot.visible = is_rect
	if _btn_act_dup != null:
		_btn_act_dup.visible = not (cat in ["start", "goal", "secret", "extra:gate_rect", "extra:star_switch", "extra:star_gate_blocker"])
	var prop_lbl := _ctrl.get_selected_property_label()
	if _btn_act_prop != null:
		_btn_act_prop.visible = prop_lbl != ""
		if prop_lbl != "":
			_btn_act_prop.text = prop_lbl


func _on_mode_changed(idx: int) -> void:
	if idx < 0 or idx >= ForgeSchema.MODE_CATALOG.size():
		return
	_release_all_text_focus()
	var new_mode := str(ForgeSchema.MODE_CATALOG[idx]["mode"])
	if _ctrl.switch_mode(new_mode):
		_after_blueprint_mutated(true)
		show_toast(LocForge.fmt("已切換至「%s」起始畫布（按 Ctrl+Z 可還原原設計）。", [LocLore.get_mode_name(new_mode, str(ForgeSchema.get_mode_info(new_mode)["name"]))]), 3.4)


func _on_dual_law_changed(idx: int) -> void:
	_release_all_text_focus()
	var dl := "well_walls" if idx == 1 else ("mirror_leaf" if idx == 2 else "")
	var ex: Dictionary = _ctrl.bp.get("extra", {}) if typeof(_ctrl.bp.get("extra", {})) == TYPE_DICTIONARY else {}
	var prev_dl := str(ex.get("dual_law", ""))
	if dl == prev_dl:
		return
	_ctrl.push_undo()
	if dl == "":
		ex.erase("dual_law")
	else:
		ex["dual_law"] = dl
	_ctrl.bp["extra"] = ex
	_ctrl.sel = {}
	_ctrl.invalidate_verification()
	_after_blueprint_mutated(true)
	show_toast(LocKit.tr_text("雙法・井壁") if dl == "well_walls" else (LocKit.tr_text("雙法・鏡葉") if dl == "mirror_leaf" else LocKit.tr_text("單法則")), 2.2)


func _on_rotate_selected() -> void:
	_release_all_text_focus()
	var res := _ctrl.rotate_selected()
	if bool(res["ok"]):
		_after_blueprint_mutated(false)
		if SoundScape != null:
			SoundScape.play_snap_tick()
	if str(res["msg"]) != "":
		show_toast(str(res["msg"]), 2.2)


func _on_duplicate_selected() -> void:
	_release_all_text_focus()
	var res := _ctrl.duplicate_selected()
	if bool(res["ok"]):
		_after_blueprint_mutated(false)
		if SoundScape != null:
			SoundScape.play_snap_tick()
	if str(res["msg"]) != "":
		show_toast(str(res["msg"]), 2.2)


func _on_mirror_selected() -> void:
	_release_all_text_focus()
	var res := _ctrl.mirror_selected_x()
	if bool(res["ok"]):
		_after_blueprint_mutated(false)
		if SoundScape != null:
			SoundScape.play_snap_tick()
	if str(res["msg"]) != "":
		show_toast(str(res["msg"]), 2.2)


func _on_cycle_prop(delta: int) -> void:
	_release_all_text_focus()
	var res := _ctrl.cycle_selected_property(delta)
	if bool(res["ok"]):
		_after_blueprint_mutated(false)
		if SoundScape != null:
			SoundScape.play_snap_tick()
	if str(res["msg"]) != "":
		show_toast(str(res["msg"]), 2.2)


func _nudge_selected(delta: Vector2) -> bool:
	if _ctrl.nudge_selected(delta):
		_after_blueprint_mutated(false)
		return true
	return false


func _delete_selected() -> void:
	var res := _ctrl.delete_selected()
	if bool(res["ok"]):
		_after_blueprint_mutated(false)
		if SoundScape != null:
			SoundScape.play_undo()
	elif str(res["msg"]) != "":
		show_toast(str(res["msg"]), 2.6)


func _on_save_pressed() -> void:
	_release_all_text_focus()
	_commit_text_fields()
	var saved := ForgeLibrary.save_entry(_ctrl.bp, false)
	_ctrl.bp = saved["blueprint"]
	_ctrl.dirty = false
	_opened_verified = bool(_ctrl.bp.get("author_verified", false))
	_clear_pending_exit_confirm()
	blueprint_saved.emit(saved)
	if ForgeLibrary.is_load_corrupted():
		if SoundScape != null:
			SoundScape.play_drop(false)
		show_toast(LocForge.tr_f("警告：本機書架存檔受損處於唯讀護盾，尚未寫入磁碟；請至工坊書架點選「重建書架」後再存檔。"), 5.0)
	else:
		if SoundScape != null:
			SoundScape.play_ui_confirm()
		show_toast(LocForge.fmt("已將《%s》存入本機工坊書架。", [str(_ctrl.bp["title"])]))


func _on_export_pressed() -> void:
	_release_all_text_focus()
	_commit_text_fields()
	var res := ForgeCodec.encode_blueprint(_ctrl.bp, true)
	if not bool(res["ok"]):
		if SoundScape != null:
			SoundScape.play_drop(false)
		show_toast(str(res["msg"]), 4.2)
		return
	DisplayServer.clipboard_set(str(res["code"]))
	if SoundScape != null:
		SoundScape.play_ui_confirm()
	show_toast(LocForge.fmt("已複製 AXF1 分享短碼至剪貼簿（%d 字元），轉傳給好友即可匯入挑戰。", [str(res["code"]).length()]), 4.2)


func _on_export_card_pressed() -> void:
	if _exporting_card:
		return
	_exporting_card = true
	_commit_text_fields()
	var was_modal := _result_modal.visible
	var was_bar := _play_bar.visible
	var was_chrome := _editor_chrome.visible
	var was_toast := _toast_panel.visible
	var was_play := _playtest_active
	var was_edit := _editing_active
	_result_modal.visible = false
	_play_bar.visible = false
	_editor_chrome.visible = false
	_toast_panel.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var res := await ForgeCardExporter.export_scroll_card(self, get_viewport(), _ctrl.bp)
	if _playtest_active == was_play and _editing_active == was_edit:
		_result_modal.visible = was_modal
		_play_bar.visible = was_bar
		_editor_chrome.visible = was_chrome
		_toast_panel.visible = was_toast
	_exporting_card = false
	if bool(res["ok"]):
		if SoundScape != null:
			SoundScape.play_secret_found()
		show_toast(str(res["msg"]), 4.5)
	else:
		if SoundScape != null:
			SoundScape.play_drop(false)
		show_toast(str(res["msg"]), 3.8)


func _on_remix_pressed() -> void:
	var remixed := ForgeBlueprintController.create_remix_blueprint(_ctrl.bp)
	_set_result_modal_visible(false)
	open_editor(remixed, false)
	show_toast(LocForge.fmt("已建立改編副本《%s》，可自由修改並自證成為你的專屬版本。", [str(remixed["title"])]), 3.8)


func _on_exit_editor() -> void:
	_release_all_text_focus()
	_commit_text_fields()
	if _ctrl.dirty and _opened_verified and not bool(_ctrl.bp.get("author_verified", false)):
		if not _pending_exit_confirm:
			_pending_exit_confirm = true
			_pending_exit_timer = 5.0
			if _btn_back != null:
				_btn_back.text = LocForge.tr_f("捨棄離")
				UiStyleKit.apply_seal_chip_state(_btn_back, true)
			if SoundScape != null:
				SoundScape.play_ui_move()
			show_toast(LocForge.tr_f("此庭院原已通過自證！請按「存書架」覆蓋，或於 5 秒內再按「捨棄離／Esc」捨棄本次修改並保留已證原版。"), 5.0)
			return
		_clear_pending_exit_confirm()
		_ctrl.dirty = false
		hide_forge()
		exit_to_library_requested.emit()
		return
	if _ctrl.dirty:
		if ForgeLibrary.is_load_corrupted() and not _pending_exit_confirm:
			_pending_exit_confirm = true
			_pending_exit_timer = 5.0
			_btn_back.text = LocForge.tr_f("捨棄離")
			UiStyleKit.apply_seal_chip_state(_btn_back, true)
			show_toast(LocForge.tr_f("本機書架檔目前為損毀唯讀保護模式，離場不會寫入磁碟；5 秒內再按一次即捨棄離開。"), 5.0)
			return
		var saved := ForgeLibrary.save_entry(_ctrl.bp, false)
		_ctrl.bp = saved["blueprint"]
		_ctrl.dirty = false
		blueprint_saved.emit(saved)
	_clear_pending_exit_confirm()
	hide_forge()
	exit_to_library_requested.emit()


func _on_result_primary() -> void:
	_set_result_modal_visible(false)
	if _playtest_is_verify:
		open_editor(_ctrl.bp, true)
	else:
		_playtest_elapsed_ms = 0
		_playtest_timer_running = true
		_play_bar.visible = true
		_refresh_play_bar_header()
		if _world != null:
			_world.interactive = true
			_world.reset_active_chapter()


func _on_result_secondary() -> void:
	hide_forge()
	exit_to_library_requested.emit()


func _toggle_grid() -> void:
	_release_all_text_focus()
	_show_grid = not _show_grid
	_grid_snap = _show_grid
	_btn_grid.text = LocForge.tr_f("格線吸附：開" if _show_grid else "格線吸附：關")
	if _canvas_overlay != null:
		_canvas_overlay.queue_redraw()


func _toggle_q_preview() -> void:
	_release_all_text_focus()
	_preview_q_overlay = not _preview_q_overlay
	if _btn_q_prev != null:
		UiStyleKit.apply_seal_chip_state(_btn_q_prev, _preview_q_overlay)
		_btn_q_prev.text = LocForge.tr_f("法則預覽：開" if _preview_q_overlay else "法則預覽")
	if _canvas_overlay != null:
		_canvas_overlay.queue_redraw()
	show_toast(LocForge.tr_f("已開啟編輯期空間法則／射程幾何預覽（按 P 切換）。" if _preview_q_overlay else "已關閉空間法則幾何預覽。"), 2.2)


func _snap_v(p: Vector2) -> Vector2:
	var step := 4.0 if Input.is_key_pressed(KEY_SHIFT) else (ForgeSchema.GRID_STEP if _grid_snap else 1.0)
	var b := ForgeSchema.SAFE_BOUNDS
	var x := clampf(roundf(p.x / step) * step, b.position.x, b.end.x)
	var y := clampf(roundf(p.y / step) * step, b.position.y, b.end.y)
	return Vector2(x, y)


## 偵測是否命中選中矩形的四個角落縮放握把（tl / tr / bl / br）
func _hit_resize_corner(loc: Vector2) -> String:
	if _ctrl.sel.is_empty() or str(_ctrl.sel.get("kind", "")) != "rect":
		return ""
	var sr := _ctrl.get_selected_rect()
	if sr.size.x <= 0.0:
		return ""
	var tol := HANDLE_RADIUS + 5.0
	var corners := {
		"br": sr.end,
		"tl": sr.position,
		"tr": Vector2(sr.end.x, sr.position.y),
		"bl": Vector2(sr.position.x, sr.end.y),
	}
	for ck in corners.keys():
		if loc.distance_to(corners[ck] as Vector2) <= tol:
			return str(ck)
	return ""


## =========================================================================
## 畫布滑鼠互動邏輯（四角縮放／零抖動拖曳／右鍵移除）
## =========================================================================
func _handle_canvas_input(event: InputEvent) -> void:
	if not _editing_active or _world == null:
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		var loc := _world.screen_to_world_local(mm.position)
		_hover_local = loc
		if _drag_mode == "move" and not _ctrl.sel.is_empty():
			var snapped := _snap_v(loc - _drag_offset)
			if snapped != _last_drag_snap:
				_last_drag_snap = snapped
				var pre_snap: Dictionary = _ctrl.bp.duplicate(true) if not _drag_snapshot_taken else {}
				if _ctrl.move_selected_to(snapped):
					if not _drag_snapshot_taken:
						_ctrl.push_snapshot(pre_snap)
						_drag_snapshot_taken = true
					_refresh_verify_pill()
					_refresh_history_buttons()
					_refresh_selection_readout()
					_push_bp_to_world(false, true)
		elif _drag_mode.begins_with("resize:") and not _ctrl.sel.is_empty():
			var corner := _drag_mode.trim_prefix("resize:")
			var snapped_c := _snap_v(loc)
			if snapped_c != _last_drag_snap:
				_last_drag_snap = snapped_c
				var pre_snap_r: Dictionary = _ctrl.bp.duplicate(true) if not _drag_snapshot_taken else {}
				if _ctrl.resize_selected_corner(corner, snapped_c):
					if not _drag_snapshot_taken:
						_ctrl.push_snapshot(pre_snap_r)
						_drag_snapshot_taken = true
					_refresh_verify_pill()
					_refresh_history_buttons()
					_refresh_selection_readout()
					_push_bp_to_world(false, true)
		_canvas_overlay.queue_redraw()
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var loc := _world.screen_to_world_local(mb.position)
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			var hit_r := _ctrl.pick_entity_at(loc)
			if not hit_r.is_empty():
				_ctrl.sel = hit_r
				_delete_selected()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if not mb.pressed:
				_drag_mode = ""
				_drag_snapshot_taken = false
				_last_drag_snap = Vector2(-99999.0, -99999.0)
				return
			if not ForgeSchema.SAFE_BOUNDS.has_point(loc):
				return
			_release_all_text_focus()
			if _active_tool == "erase":
				var hit_e := _ctrl.pick_entity_at(loc)
				if not hit_e.is_empty():
					_ctrl.sel = hit_e
					_delete_selected()
				return
			if _active_tool == "select":
				var corner_hit := _hit_resize_corner(loc)
				if corner_hit != "":
					_drag_mode = "resize:" + corner_hit
					_drag_snapshot_taken = false
					_last_drag_snap = Vector2(-99999.0, -99999.0)
					return
				var hit := _ctrl.pick_entity_at(loc)
				_ctrl.sel = hit
				_refresh_selection_readout()
				if not hit.is_empty():
					_drag_mode = "move"
					_drag_snapshot_taken = false
					_last_drag_snap = Vector2(-99999.0, -99999.0)
					_drag_offset = loc - _ctrl.get_selected_origin()
				_canvas_overlay.queue_redraw()
				return
			var td: Dictionary = _tool_meta.get(_active_tool, {})
			var res := _ctrl.place_entity(_active_tool, td, _snap_v(loc))
			if bool(res["changed"]):
				_after_blueprint_mutated(false)
				if SoundScape != null:
					SoundScape.play_snap_tick()
			if str(res["msg"]) != "":
				show_toast(str(res["msg"]), 2.8)


## =========================================================================
## UI 建構（溫潤宣紙建築製圖案頭美學＋全解析度錨點適配）
## =========================================================================
func _make_paper_line_edit(placeholder: String, max_len: int, min_w: float, use_kai: bool = false) -> LineEdit:
	var le := LineEdit.new()
	le.placeholder_text = placeholder
	le.max_length = max_len
	le.custom_minimum_size = Vector2(min_w, 28)
	le.add_theme_font_override("font", FontKit.kai() if use_kai else FontKit.sans())
	le.add_theme_font_size_override("font_size", 13 if use_kai else 12)
	le.add_theme_color_override("font_color", UiStyleKit.INK)
	le.add_theme_color_override("font_placeholder_color", Color(0.32, 0.40, 0.45, 0.78))
	le.add_theme_color_override("caret_color", UiStyleKit.INK)
	le.add_theme_stylebox_override("normal", UiStyleKit.paper_box(Color(1.0, 0.995, 0.98, 0.95), Color(0.24, 0.34, 0.40, 0.28), 8, 3, 6))
	le.add_theme_stylebox_override("focus", UiStyleKit.paper_box(Color(1.0, 0.998, 0.99, 0.99), UiStyleKit.ACCENT, 8, 3, 6))
	le.text_submitted.connect(func(_t: String):
		_commit_text_fields()
		le.release_focus()
	)
	le.focus_exited.connect(_commit_text_fields)
	return le


func _build_ui() -> void:
	_canvas_overlay = _ForgeCanvasOverlay.new()
	_canvas_overlay.setup(self)
	_canvas_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas_overlay.mouse_filter = Control.MOUSE_FILTER_PASS
	_canvas_overlay.gui_input.connect(_handle_canvas_input)
	add_child(_canvas_overlay)

	_editor_chrome = Control.new()
	_editor_chrome.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_editor_chrome.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_editor_chrome)

	# 1. 頂部製圖標頭列
	_top_bar = PanelContainer.new()
	_top_bar.anchor_left = 0.0
	_top_bar.anchor_right = 1.0
	_top_bar.offset_left = 16
	_top_bar.offset_right = -16
	_top_bar.offset_top = 12
	_top_bar.offset_bottom = 60
	_top_bar.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.985, 0.978, 0.956, 0.95), Color(0.24, 0.34, 0.40, 0.22), 12, 6, 10))
	_editor_chrome.add_child(_top_bar)

	var tr := HBoxContainer.new()
	tr.add_theme_constant_override("separation", 7)
	tr.alignment = BoxContainer.ALIGNMENT_BEGIN
	_top_bar.add_child(tr)

	tr.add_child(UiStyleKit.make_seal("造", 26, UiStyleKit.ACCENT))

	_mode_opt = OptionButton.new()
	_mode_opt.custom_minimum_size = Vector2(126, 28)
	_mode_opt.focus_mode = Control.FOCUS_NONE
	_mode_opt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_mode_opt.add_theme_font_override("font", FontKit.sans())
	_mode_opt.add_theme_font_size_override("font_size", 12)
	_mode_opt.add_theme_color_override("font_color", UiStyleKit.INK)
	_mode_opt.add_theme_color_override("font_hover_color", UiStyleKit.ACCENT_DEEP)
	_mode_opt.add_theme_color_override("font_pressed_color", UiStyleKit.ACCENT_DEEP)
	_mode_opt.add_theme_color_override("font_focus_color", UiStyleKit.INK)
	var opt_norm := UiStyleKit.paper_box(Color(0.995, 0.990, 0.972, 0.96), Color(0.24, 0.34, 0.40, 0.30), 8, 3, 7)
	var opt_hov := UiStyleKit.paper_box(Color(0.99, 0.95, 0.92, 0.98), UiStyleKit.ACCENT, 8, 3, 7)
	_mode_opt.add_theme_stylebox_override("normal", opt_norm)
	_mode_opt.add_theme_stylebox_override("hover", opt_hov)
	_mode_opt.add_theme_stylebox_override("pressed", opt_hov)
	_mode_opt.add_theme_stylebox_override("focus", opt_norm)
	var pop := _mode_opt.get_popup()
	if pop != null:
		pop.add_theme_font_override("font", FontKit.sans())
		pop.add_theme_font_size_override("font_size", 13)
		pop.add_theme_color_override("font_color", UiStyleKit.INK)
		pop.add_theme_color_override("font_hover_color", UiStyleKit.ACCENT_DEEP)
		pop.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.985, 0.978, 0.956, 0.98), Color(0.24, 0.34, 0.40, 0.28), 6, 6, 8))
		pop.add_theme_stylebox_override("hover", UiStyleKit.paper_box(Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.14), UiStyleKit.ACCENT, 8, 3, 5))
	for m_entry in ForgeSchema.MODE_CATALOG:
		_mode_opt.add_item("%s・%s" % [str(m_entry["seal"]), str(m_entry["name"])])
	_mode_opt.item_selected.connect(_on_mode_changed)
	tr.add_child(_mode_opt)

	_dual_law_opt = OptionButton.new()
	_dual_law_opt.custom_minimum_size = Vector2(104, 28)
	_dual_law_opt.focus_mode = Control.FOCUS_NONE
	_dual_law_opt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_dual_law_opt.add_theme_font_override("font", FontKit.sans())
	_dual_law_opt.add_theme_font_size_override("font_size", 12)
	_dual_law_opt.add_theme_color_override("font_color", UiStyleKit.JADE_DEEP)
	_dual_law_opt.add_theme_stylebox_override("normal", opt_norm)
	_dual_law_opt.add_theme_stylebox_override("hover", opt_hov)
	_dual_law_opt.add_theme_stylebox_override("pressed", opt_hov)
	_dual_law_opt.add_theme_stylebox_override("focus", opt_norm)
	_dual_law_opt.add_item(LocKit.tr_text("單法則"))
	_dual_law_opt.add_item(LocKit.tr_text("雙法・井壁"))
	_dual_law_opt.add_item(LocKit.tr_text("雙法・鏡葉"))
	_dual_law_opt.item_selected.connect(_on_dual_law_changed)
	tr.add_child(_dual_law_opt)

	_title_edit = _make_paper_line_edit(LocForge.tr_f("庭院題名……"), 18, 128, true)
	tr.add_child(_title_edit)

	_author_edit = _make_paper_line_edit(LocForge.tr_f("作者署名"), 12, 106, false)
	tr.add_child(_author_edit)

	_verify_pill_panel = PanelContainer.new()
	_verify_pill_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_lbl_verify_pill = FontKit.make_label(LocForge.tr_f("未自證"), 11, UiStyleKit.ACCENT_DEEP, false)
	_verify_pill_panel.add_child(_lbl_verify_pill)
	tr.add_child(_verify_pill_panel)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.add_child(sp)

	_btn_undo = UiStyleKit.make_seal_chip(LocKit.tr_text("復原"), false)
	_btn_undo.custom_minimum_size = Vector2(52, 30)
	_btn_undo.tooltip_text = LocForge.tr_f("復原上一步（Ctrl+Z）")
	_btn_undo.pressed.connect(trigger_undo)
	tr.add_child(_btn_undo)

	_btn_redo = UiStyleKit.make_seal_chip(LocKit.tr_text("重做"), false)
	_btn_redo.custom_minimum_size = Vector2(52, 30)
	_btn_redo.tooltip_text = LocForge.tr_f("重做步驟（Ctrl+Y）")
	_btn_redo.pressed.connect(trigger_redo)
	tr.add_child(_btn_redo)

	_btn_q_prev = UiStyleKit.make_seal_chip(LocForge.tr_f("法則預覽"), false)
	_btn_q_prev.custom_minimum_size = Vector2(82, 30)
	_btn_q_prev.tooltip_text = LocForge.tr_f("於編輯畫布即時預覽空間射程、鏡映與日影（P）")
	_btn_q_prev.pressed.connect(_toggle_q_preview)
	tr.add_child(_btn_q_prev)

	_btn_playtest = UiStyleKit.make_primary_pill_button(LocKit.tr_text("實機自證"), 13)
	_btn_playtest.custom_minimum_size = Vector2(88, 30)
	_btn_playtest.tooltip_text = LocForge.tr_f("親手試玩通關以驗證可解性（F5）")
	_btn_playtest.pressed.connect(start_author_verify_playtest)
	tr.add_child(_btn_playtest)

	_btn_export = UiStyleKit.make_seal_chip(LocKit.tr_text("待自證"), false)
	_btn_export.custom_minimum_size = Vector2(68, 30)
	_btn_export.pressed.connect(_on_export_pressed)
	tr.add_child(_btn_export)

	var sb_u := get_node_or_null("/root/SteamBridge")
	if sb_u != null and bool(sb_u.get("is_active")):
		var btn_ugc := UiStyleKit.make_seal_chip(LocKit.tr_text("工作坊"), false)
		btn_ugc.custom_minimum_size = Vector2(72, 30)
		btn_ugc.pressed.connect(func():
			_commit_text_fields()
			var res_u: Dictionary = sb_u.call("publish_blueprint_to_workshop", _ctrl.bp)
			show_toast(str(res_u.get("msg", "")), 4.0)
		)
		tr.add_child(btn_ugc)

	_btn_save = UiStyleKit.make_seal_chip(LocKit.tr_text("存書架"), false)
	_btn_save.custom_minimum_size = Vector2(68, 30)
	_btn_save.pressed.connect(_on_save_pressed)
	tr.add_child(_btn_save)

	_btn_back = UiStyleKit.make_seal_chip(LocKit.tr_text("返回"), false)
	_btn_back.custom_minimum_size = Vector2(54, 30)
	_btn_back.pressed.connect(_on_exit_editor)
	tr.add_child(_btn_back)

	# 2. 左側分組動態工具與屬性抽屜（anchor_bottom=1.0 完整適配 16:9 / 16:10 / 4:3！）
	var left_panel := PanelContainer.new()
	left_panel.anchor_top = 0.0
	left_panel.anchor_bottom = 1.0
	left_panel.offset_left = 16
	left_panel.offset_right = 246
	left_panel.offset_top = 70
	left_panel.offset_bottom = -16
	left_panel.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.985, 0.978, 0.956, 0.94), Color(0.24, 0.34, 0.40, 0.20), 11, 9, 10))
	_editor_chrome.add_child(left_panel)

	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 5)
	left_panel.add_child(lv)

	var lbl_pal := Label.new()
	lbl_pal.text = LocKit.tr_text("造景器物庫")
	lbl_pal.add_theme_font_override("font", FontKit.kai())
	lbl_pal.add_theme_font_size_override("font_size", 15)
	lbl_pal.add_theme_color_override("font_color", UiStyleKit.INK)
	lv.add_child(lbl_pal)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(sc)
	lv.add_child(sc)

	var sc_pad := MarginContainer.new()
	sc_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_pad.add_theme_constant_override("margin_right", 4)
	sc.add_child(sc_pad)

	_tool_list_box = VBoxContainer.new()
	_tool_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tool_list_box.add_theme_constant_override("separation", 3)
	sc_pad.add_child(_tool_list_box)

	lv.add_child(UiStyleKit.make_divider())

	# 物件選取快速編修列（旋轉 R / 複製 Ctrl+D / 鏡射 M / 專屬屬性 T；精簡邊距不撐寬左側抽屜）
	_sel_actions_box = HBoxContainer.new()
	_sel_actions_box.add_theme_constant_override("separation", 3)
	_sel_actions_box.visible = false
	_btn_act_rot = UiStyleKit.make_seal_chip(LocForge.tr_f("轉 90°"), false, 5)
	_btn_act_rot.custom_minimum_size = Vector2(42, 23)
	_btn_act_rot.add_theme_font_size_override("font_size", 11)
	_btn_act_rot.pressed.connect(_on_rotate_selected)
	_btn_act_dup = UiStyleKit.make_seal_chip(LocForge.tr_f("複製"), false, 5)
	_btn_act_dup.custom_minimum_size = Vector2(36, 23)
	_btn_act_dup.add_theme_font_size_override("font_size", 11)
	_btn_act_dup.pressed.connect(_on_duplicate_selected)
	_btn_act_mir = UiStyleKit.make_seal_chip(LocForge.tr_f("鏡射"), false, 5)
	_btn_act_mir.custom_minimum_size = Vector2(36, 23)
	_btn_act_mir.add_theme_font_size_override("font_size", 11)
	_btn_act_mir.pressed.connect(_on_mirror_selected)
	_btn_act_prop = UiStyleKit.make_seal_chip(LocForge.tr_f("屬性"), true, 5)
	_btn_act_prop.custom_minimum_size = Vector2(52, 23)
	_btn_act_prop.add_theme_font_size_override("font_size", 11)
	_btn_act_prop.pressed.connect(func(): _on_cycle_prop(1))
	_sel_actions_box.add_child(_btn_act_rot)
	_sel_actions_box.add_child(_btn_act_dup)
	_sel_actions_box.add_child(_btn_act_mir)
	_sel_actions_box.add_child(_btn_act_prop)
	lv.add_child(_sel_actions_box)

	# 庭院題詞與隱藏殘頁文案欄位
	var q_lbl := FontKit.make_label(LocForge.tr_f("庭院題詞（顯示於名片與開局）"), 10, UiStyleKit.INK_SUB, false)
	lv.add_child(q_lbl)
	_quote_edit = _make_paper_line_edit(LocForge.tr_f("輸入庭院詩句題詞……"), 28, 0, false)
	lv.add_child(_quote_edit)

	_sec_box = VBoxContainer.new()
	_sec_box.add_theme_constant_override("separation", 3)
	_sec_box.visible = false
	_sec_box.add_child(FontKit.make_label(LocForge.tr_f("隱藏殘頁・題名與詩句"), 10, UiStyleKit.JADE_DEEP, false))
	_sec_title_edit = _make_paper_line_edit(LocForge.tr_f("殘頁題名（至多 14 字）"), 14, 0, false)
	_sec_line_edit = _make_paper_line_edit(LocForge.tr_f("殘頁詩句（至多 34 字）"), 34, 0, false)
	_sec_box.add_child(_sec_title_edit)
	_sec_box.add_child(_sec_line_edit)
	lv.add_child(_sec_box)

	_btn_grid = UiStyleKit.make_seal_chip(LocForge.tr_f("格線吸附：開"), false)
	_btn_grid.custom_minimum_size = Vector2(0, 24)
	_btn_grid.add_theme_font_size_override("font_size", 12)
	_btn_grid.pressed.connect(_toggle_grid)
	lv.add_child(_btn_grid)

	_lbl_sel_info = FontKit.make_label(LocForge.tr_f("Ctrl+Z/Y 復原重做・P 法則預覽・F5 自證"), 11, UiStyleKit.INK_SUB, false)
	_lbl_sel_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lv.add_child(_lbl_sel_info)

	_lbl_tool_hint = FontKit.make_label(LocForge.tr_f("點選拖曳，拖曳四角縮放；R 旋轉、M 鏡射、Ctrl+D 複製"), 11, UiStyleKit.INK_SUB, false)
	_lbl_tool_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lv.add_child(_lbl_tool_hint)

	# 3. 底部極簡宣紙提示浮膠囊
	_toast_panel = PanelContainer.new()
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 1.0
	_toast_panel.anchor_bottom = 1.0
	_toast_panel.offset_left = -300
	_toast_panel.offset_right = 300
	_toast_panel.offset_top = -50
	_toast_panel.offset_bottom = -16
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.985, 0.978, 0.958, 0.95), Color(0.75, 0.57, 0.30, 0.45), 14, 5, 10))
	_toast_panel.visible = false
	add_child(_toast_panel)

	_lbl_toast = FontKit.make_label("", 13, UiStyleKit.INK, false)
	_lbl_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_toast.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_toast_panel.add_child(_lbl_toast)

	# 4. 試玩／自證通關輕透嵐霧微條
	_play_bar = PanelContainer.new()
	_play_bar.anchor_left = 0.0
	_play_bar.anchor_right = 0.0
	_play_bar.offset_left = 20
	_play_bar.offset_right = 520
	_play_bar.offset_top = 14
	_play_bar.offset_bottom = 62
	_play_bar.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.962, 0.954, 0.935, 0.68), Color(0.75, 0.57, 0.30, 0.32), 14, 6, 10))
	_play_bar.visible = false
	add_child(_play_bar)

	var pb_v := VBoxContainer.new()
	pb_v.add_theme_constant_override("separation", 1)
	_play_bar.add_child(pb_v)

	var pb_r1 := HBoxContainer.new()
	pb_r1.add_theme_constant_override("separation", 12)
	_lbl_play_mode = Label.new()
	_lbl_play_mode.add_theme_font_override("font", FontKit.kai())
	_lbl_play_mode.add_theme_font_size_override("font_size", 15)
	_lbl_play_mode.add_theme_color_override("font_color", UiStyleKit.INK)
	_lbl_play_mode.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pb_r1.add_child(_lbl_play_mode)
	_lbl_play_timer = FontKit.make_label("步數 0　｜　計時 0.0 秒", 13, UiStyleKit.ACCENT_DEEP, false)
	pb_r1.add_child(_lbl_play_timer)
	pb_v.add_child(pb_r1)

	_lbl_play_bench = FontKit.make_label("", 11, UiStyleKit.INK_SUB, false)
	pb_v.add_child(_lbl_play_bench)

	# 5. 自證成功／挑戰通關宣紙結算浮卡（新增「匯出名片 PNG」與「一鍵改編此境」）
	_result_modal = Control.new()
	_result_modal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_modal.visible = false
	add_child(_result_modal)

	var scrim := ColorRect.new()
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.10, 0.15, 0.19, 0.44)
	_result_modal.add_child(scrim)

	var card := PanelContainer.new()
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.anchor_top = 0.5
	card.anchor_bottom = 0.5
	card.offset_left = -346
	card.offset_right = 346
	card.offset_top = -118
	card.offset_bottom = 118
	card.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.985, 0.978, 0.958, 0.98), UiStyleKit.GOLD, 26, 20, 14))
	_result_modal.add_child(card)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 10)
	rv.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(rv)

	var title_row := HBoxContainer.new()
	title_row.alignment = BoxContainer.ALIGNMENT_CENTER
	title_row.add_theme_constant_override("separation", 10)
	title_row.add_child(UiStyleKit.make_seal("證", 30, UiStyleKit.ACCENT))
	_lbl_res_title = Label.new()
	_lbl_res_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_res_title.add_theme_font_override("font", FontKit.kai())
	_lbl_res_title.add_theme_font_size_override("font_size", 24)
	_lbl_res_title.add_theme_color_override("font_color", UiStyleKit.INK)
	title_row.add_child(_lbl_res_title)
	rv.add_child(title_row)

	rv.add_child(UiStyleKit.make_divider())

	_lbl_res_stats = FontKit.make_label("", 14, UiStyleKit.JADE_DEEP, false)
	_lbl_res_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rv.add_child(_lbl_res_stats)

	_lbl_res_sub = FontKit.make_label("", 12, UiStyleKit.INK_SUB, false)
	_lbl_res_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_res_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_lbl_res_sub)

	var r_btns := HBoxContainer.new()
	r_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	r_btns.add_theme_constant_override("separation", 7)
	# 主視覺實心按鈕嚴格對齊 Enter 主操作，其餘分享／名片／改編／書架皆採清晰次要層級並標明快速鍵
	_btn_res_primary = UiStyleKit.make_primary_pill_button("返回編輯精修 (Enter)", 13)
	_btn_res_primary.pressed.connect(_on_result_primary)
	r_btns.add_child(_btn_res_primary)

	_btn_res_copy = UiStyleKit.make_seal_chip(LocForge.tr_f("複製碼 (C)"), true, 10)
	_btn_res_copy.custom_minimum_size = Vector2(96, 33)
	_btn_res_copy.add_theme_font_size_override("font_size", 13)
	_btn_res_copy.pressed.connect(_on_export_pressed)
	r_btns.add_child(_btn_res_copy)

	_btn_res_card = UiStyleKit.make_seal_chip(LocForge.tr_f("匯出名片 (E)"), false, 10)
	_btn_res_card.custom_minimum_size = Vector2(106, 33)
	_btn_res_card.add_theme_font_size_override("font_size", 13)
	_btn_res_card.pressed.connect(_on_export_card_pressed)
	r_btns.add_child(_btn_res_card)

	_btn_res_remix = UiStyleKit.make_seal_chip(LocForge.tr_f("改編此境"), false, 10)
	_btn_res_remix.custom_minimum_size = Vector2(78, 33)
	_btn_res_remix.add_theme_font_size_override("font_size", 13)
	_btn_res_remix.pressed.connect(_on_remix_pressed)
	r_btns.add_child(_btn_res_remix)

	_btn_res_secondary = UiStyleKit.make_seal_chip("回書架 (Esc)", false, 10)
	_btn_res_secondary.custom_minimum_size = Vector2(98, 33)
	_btn_res_secondary.add_theme_font_size_override("font_size", 13)
	_btn_res_secondary.pressed.connect(_on_result_secondary)
	r_btns.add_child(_btn_res_secondary)
	rv.add_child(r_btns)


## 內嵌製圖格線、四角縮放握把與即時法則幾何預覽覆蓋層
class _ForgeCanvasOverlay extends Control:
	var _ed: ForgeEditorUI

	func setup(ed: ForgeEditorUI) -> void:
		_ed = ed

	func _draw() -> void:
		if _ed == null or not _ed._editing_active or _ed._world == null:
			return
		var w := _ed._world
		var bp := _ed._ctrl.bp
		var b := ForgeSchema.SAFE_BOUNDS
		var p0 := w.world_local_to_screen(b.position)
		var p1 := w.world_local_to_screen(b.end)
		var frame_r := Rect2(p0, p1 - p0)

		draw_rect(frame_r, Color(0.20, 0.30, 0.36, 0.24), false, 1.4)
		if _ed._show_grid:
			var gc := Color(0.18, 0.28, 0.34, 0.085)
			var gx := b.position.x + 32.0
			while gx < b.end.x:
				draw_line(w.world_local_to_screen(Vector2(gx, b.position.y)), w.world_local_to_screen(Vector2(gx, b.end.y)), gc, 1.0, true)
				gx += 32.0
			var gy := b.position.y + 32.0
			while gy < b.end.y:
				draw_line(w.world_local_to_screen(Vector2(b.position.x, gy)), w.world_local_to_screen(Vector2(b.end.x, gy)), gc, 1.0, true)
				gy += 32.0

		# 即時空間法則與射程輔助預覽（按 P 或點選「法則預覽」開關）
		if _ed._preview_q_overlay:
			_draw_law_preview(w, bp)

		var sp_s := w.world_local_to_screen(Vector2(float(bp["start"][0]), float(bp["start"][1])))
		var gp_s := w.world_local_to_screen(Vector2(float(bp["goal"][0]), float(bp["goal"][1])))
		draw_arc(sp_s, 14.0, 0.0, TAU, 24, Color("#2B776F"), 1.8, true)
		draw_arc(gp_s, 22.0, 0.0, TAU, 28, Color("#C25138"), 1.8, true)

		if not _ed._ctrl.sel.is_empty():
			if str(_ed._ctrl.sel["kind"]) == "rect":
				var sr := _ed._ctrl.get_selected_rect()
				if sr.size.x > 0.0:
					var sp0 := w.world_local_to_screen(sr.position)
					var sp1 := w.world_local_to_screen(sr.end)
					var scr_r := Rect2(sp0, sp1 - sp0)
					draw_rect(scr_r, Color(0.76, 0.32, 0.22, 0.10), true)
					draw_rect(scr_r, Color("#C25138"), false, 2.0)
					# 四角皆提供縮放握把！
					for corner_p in [sp0, Vector2(sp1.x, sp0.y), Vector2(sp0.x, sp1.y), sp1]:
						draw_circle(corner_p, 5.5, Color("#FFFDF8"))
						draw_arc(corner_p, 5.5, 0.0, TAU, 16, Color("#C25138"), 1.9, true)
			else:
				var org := w.world_local_to_screen(_ed._ctrl.get_selected_origin())
				draw_arc(org, 19.0, 0.0, TAU, 28, Color("#C25138"), 2.2, true)
				draw_arc(org, 23.0, 0.0, TAU, 28, Color(0.86, 0.65, 0.32, 0.65), 1.3, true)

		if _ed._active_tool != "select" and _ed._active_tool != "erase" and b.has_point(_ed._hover_local):
			var hp := w.world_local_to_screen(_ed._snap_v(_ed._hover_local))
			draw_arc(hp, 12.0, 0.0, TAU, 20, Color(0.17, 0.47, 0.44, 0.72), 1.6, true)
			draw_line(hp + Vector2(-7, 0), hp + Vector2(7, 0), Color(0.17, 0.47, 0.44, 0.72), 1.2, true)
			draw_line(hp + Vector2(0, -7), hp + Vector2(0, 7), Color(0.17, 0.47, 0.44, 0.72), 1.2, true)

	func _draw_law_preview(w: CourtyardWorld, bp: Dictionary) -> void:
		var mode := str(bp.get("mode", ""))
		var sc := maxf(0.1, w.world_local_to_screen(Vector2(100, 0)).x - w.world_local_to_screen(Vector2(0, 0)).x) / 100.0
		var jade_c := Color(0.17, 0.56, 0.52, 0.58)
		var gold_c := Color(0.82, 0.58, 0.22, 0.64)
		var acc_c := Color(0.76, 0.30, 0.20, 0.56)
		match mode:
			"wormhole_fold":
				# 顯示星海 215px 投環射程圓環（起點＋選中浮島中心）
				var sp_l := Vector2(float(bp["start"][0]), float(bp["start"][1]))
				ObliqueDrawKit.draw_dashed_circle(self, w.world_local_to_screen(sp_l), 215.0 * sc, jade_c, 1.8, 44)
				if not _ed._ctrl.sel.is_empty():
					var orig := _ed._ctrl.get_selected_rect().get_center() if str(_ed._ctrl.sel["kind"]) == "rect" else _ed._ctrl.get_selected_origin()
					ObliqueDrawKit.draw_dashed_circle(self, w.world_local_to_screen(orig), 215.0 * sc, gold_c, 1.8, 44)
			"winding_path":
				# 顯示所有玉樁與定點玉樞之最大聯橋半徑（僅針對 pylon，排除雙法 well_orb）
				var max_span := float(bp.get("extra", {}).get("max_span", 268.0))
				var pts: Array[Vector2] = []
				for a in bp.get("artifacts", []):
					if str(a[0]) == "pylon":
						pts.append(Vector2(float(a[1]), float(a[2])))
				for fp in bp.get("extra", {}).get("fixed_pylons", []):
					pts.append(Vector2(float(fp[0]), float(fp[1])))
				for pt in pts:
					ObliqueDrawKit.draw_dashed_circle(self, w.world_local_to_screen(pt), max_span * sc, jade_c, 1.4, 40)
			"well_sky":
				for a in bp.get("artifacts", []):
					if str(a[0]) == "well_orb":
						var c := w.world_local_to_screen(Vector2(float(a[1]), float(a[2])))
						ObliqueDrawKit.draw_dashed_circle(self, c, 76.0 * sc, acc_c, 1.6, 32)
						ObliqueDrawKit.draw_dashed_circle(self, c, 156.0 * sc, jade_c, 1.8, 44)
			"fang_yuan":
				for a in bp.get("artifacts", []):
					if str(a[0]) == "ju":
						var c := Vector2(float(a[1]), float(a[2]))
						var hs := 96.0
						var pts := PackedVector2Array()
						for corner in [Vector2(-hs, -hs), Vector2(hs, -hs), Vector2(hs, hs), Vector2(-hs, hs), Vector2(-hs, -hs)]:
							pts.append(w.world_local_to_screen(c + (corner as Vector2).rotated(PI * 0.25)))
						draw_polyline(pts, gold_c, 2.0, true)
			"mirror_moon", "grand_synthesis":
				# 繪製雙軸中線＋按 Q 切換後之實際鏡映預覽（鏡花水月預覽豎鏡，萬象歸一預覽橫天鏡）
				var preview_axis := "vertical" if mode == "mirror_moon" else "horizontal"
				var h0 := w.world_local_to_screen(Vector2(48, 280))
				var h1 := w.world_local_to_screen(Vector2(912, 280))
				var v0 := w.world_local_to_screen(Vector2(480, 40))
				var v1 := w.world_local_to_screen(Vector2(480, 520))
				ObliqueDrawKit.draw_dashed_line(self, h0, h1, gold_c if preview_axis == "horizontal" else jade_c, 2.0, 8.0)
				ObliqueDrawKit.draw_dashed_line(self, v0, v1, gold_c if preview_axis == "vertical" else jade_c, 1.8, 8.0)
				for a in bp.get("artifacts", []):
					var ap := Vector2(float(a[1]), float(a[2]))
					var hm := SpatialRules.reflect_point(ap, preview_axis)
					var atype_m := str(a[0])
					if atype_m == "ju":
						# 鎏金曲尺於橫鏡 (Q 態) 為 45° 旋轉斜菱方形，精準還原真實幾何輪廓
						var hs_m := 96.0
						var pts_m := PackedVector2Array()
						for corner in [Vector2(-hs_m, -hs_m), Vector2(hs_m, -hs_m), Vector2(hs_m, hs_m), Vector2(-hs_m, hs_m), Vector2(-hs_m, -hs_m)]:
							pts_m.append(w.world_local_to_screen(hm + (corner as Vector2).rotated(PI * 0.25)))
						for ei in range(4):
							ObliqueDrawKit.draw_dashed_line(self, pts_m[ei], pts_m[ei + 1], gold_c, 1.8, 7.0)
					elif atype_m == "flower":
						var hs_f := 62.0
						var rf_s := Rect2(w.world_local_to_screen(hm - Vector2(hs_f, hs_f)), Vector2(hs_f * 2.0, hs_f * 2.0) * sc)
						ObliqueDrawKit.draw_dashed_rect(self, rf_s, gold_c, 1.6, 6.0)
					elif atype_m != "well_orb":
						ObliqueDrawKit.draw_dashed_circle(self, w.world_local_to_screen(hm), 124.0 * sc, gold_c, 1.6, 32)
			"leaf_blind":
				# 同時顯示西斜日輪（Q 態）長影方向線（僅針對銀杏葉屏）
				var sun_w := Vector2(30.0, 480.0)
				var sun_ws := w.world_local_to_screen(sun_w)
				draw_circle(sun_ws, 9.0, gold_c)
				for a in bp.get("artifacts", []):
					if str(a[0]) != "leaf":
						continue
					var lp := Vector2(float(a[1]), float(a[2]))
					var dir := (lp - sun_w).normalized()
					var far_p := lp + dir * 240.0
					ObliqueDrawKit.draw_dashed_line(self, sun_ws, w.world_local_to_screen(far_p), gold_c, 1.8, 7.0)
			"split_unite":
				var ax0 := w.world_local_to_screen(Vector2(480, 40))
				var ax1 := w.world_local_to_screen(Vector2(480, 520))
				ObliqueDrawKit.draw_dashed_line(self, ax0, ax1, gold_c, 2.0, 8.0)
				var sp_l := Vector2(float(bp["start"][0]), float(bp["start"][1]))
				var ep_l := SpatialRulesExt.compute_echo_pos(sp_l)
				draw_arc(w.world_local_to_screen(ep_l), 14.0, 0.0, TAU, 24, gold_c, 2.0, true)
			"tide_stones":
				for rf in bp.get("extra", {}).get("low_tide_floors", []):
					var r := Rect2(float(rf[0]), float(rf[1]), float(rf[2]), float(rf[3]))
					var sr := Rect2(w.world_local_to_screen(r.position), w.world_local_to_screen(r.end) - w.world_local_to_screen(r.position))
					ObliqueDrawKit.draw_dashed_rect(self, sr, jade_c, 2.0, 6.0)
				for hr in bp.get("extra", {}).get("high_tide_rafts", []):
					var r2 := Rect2(float(hr[0]), float(hr[1]), float(hr[2]), float(hr[3]))
					var sr2 := Rect2(w.world_local_to_screen(r2.position), w.world_local_to_screen(r2.end) - w.world_local_to_screen(r2.position))
					ObliqueDrawKit.draw_dashed_rect(self, sr2, gold_c, 2.0, 6.0)
			"yin_yang":
				for wr in bp.get("extra", {}).get("wu_rects", []):
					var r3 := Rect2(float(wr[0]), float(wr[1]), float(wr[2]), float(wr[3]))
					var sr3 := Rect2(w.world_local_to_screen(r3.position), w.world_local_to_screen(r3.end) - w.world_local_to_screen(r3.position))
					draw_rect(sr3, Color(0.17, 0.56, 0.52, 0.16), true)
					ObliqueDrawKit.draw_dashed_rect(self, sr3, jade_c, 1.8, 6.0)
