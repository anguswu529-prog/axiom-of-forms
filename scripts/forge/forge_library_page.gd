class_name ForgeLibraryPage
extends VBoxContainer
## 《文境造景・Axiom Forge》v17.1 工坊書架分頁（四類篩選、十法宗師試煉進度、青出於藍徽章、卷軸名片匯出、一鍵改編與字級／手把聯動）

signal create_new_requested(mode: String)
signal edit_blueprint_requested(bp: Dictionary)
signal play_entry_requested(entry: Dictionary)
signal preview_blueprint_requested(bp: Dictionary)
signal export_card_requested(bp: Dictionary)

var _code_edit: LineEdit
var _corrupt_panel: PanelContainer
var _lbl_feedback: Label
var _lbl_trial_prog: Label
var _filter_btns: Dictionary = {} # all | official | custom | imported -> Button
var _active_filter: String = "all"
var _scroll: ScrollContainer
var _list_box: VBoxContainer
var _entries: Array[Dictionary] = []
var _cards: Array[PanelContainer] = []
var _play_btns: Array[Button] = []
var _del_btns: Dictionary = {}
var _dyn_caps: Array[Dictionary] = []
var _pending_del_id: String = ""
var _pending_del_timer: float = 0.0
var _focus_idx: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_theme_constant_override("separation", 8)
	_build_layout()
	GameState.settings_changed.connect(func(): if is_visible_in_tree(): refresh_library(false))
	GameState.input_device_changed.connect(_sync_footer_caps)
	_sync_footer_caps(GameState.use_gamepad_prompts)


func _process(delta: float) -> void:
	if _pending_del_timer > 0.0:
		_pending_del_timer = maxf(0.0, _pending_del_timer - delta)
		if _pending_del_timer <= 0.0:
			_clear_pending_delete()


func has_text_focus() -> bool:
	return _code_edit != null and _code_edit.has_focus()


func release_text_focus() -> void:
	if _code_edit != null and _code_edit.has_focus():
		_code_edit.release_focus()


func set_filter(filter_id: String) -> void:
	release_text_focus()
	_active_filter = filter_id
	_focus_idx = 0
	for k in _filter_btns.keys():
		UiStyleKit.apply_seal_chip_state(_filter_btns[k] as Button, str(k) == _active_filter)
	refresh_library(true)


func refresh_library(emit_preview: bool = true) -> void:
	_pending_del_id = ""
	_pending_del_timer = 0.0
	_del_btns.clear()
	if _corrupt_panel != null:
		_corrupt_panel.visible = ForgeLibrary.is_load_corrupted()
	var all_entries := ForgeLibrary.get_all_entries()
	_entries.clear()
	for e in all_entries:
		var is_b := bool(e.get("builtin", false))
		var is_i := bool(e.get("imported", false))
		match _active_filter:
			"official":
				if is_b:
					_entries.append(e)
			"custom":
				if not is_b and not is_i:
					_entries.append(e)
			"imported":
				if is_i:
					_entries.append(e)
			_:
				_entries.append(e)

	if _lbl_trial_prog != null:
		var off_clr := ForgeLibrary.get_official_cleared_count()
		var off_tot := ForgeLibrary.get_official_total_count()
		if GameState.locale == "en":
			_lbl_trial_prog.text = "Master Trials %d/%d" % [off_clr, off_tot]
		elif GameState.locale == "ja":
			_lbl_trial_prog.text = "宗師試練 %d／%d" % [off_clr, off_tot]
		elif GameState.locale == "zh_CN":
			_lbl_trial_prog.text = "宗师试炼 %d／%d" % [off_clr, off_tot]
		else:
			_lbl_trial_prog.text = "宗師試煉 %d／%d" % [off_clr, off_tot]
		_lbl_trial_prog.add_theme_color_override("font_color", UiStyleKit.ACCENT_DEEP if off_clr >= off_tot else UiStyleKit.JADE_DEEP)
	if has_meta("_loc_refresh_cb"):
		(get_meta("_loc_refresh_cb") as Callable).call()

	for c in _list_box.get_children():
		c.queue_free()
	_cards.clear()
	_play_btns.clear()

	var fs := clampf(GameState.font_scale, 0.95, 1.20)
	if _entries.is_empty():
		var empty_lbl := FontKit.make_label(LocKit.tr_text("此分類尚無庭院卷軸。可點選上方「新建自訂庭院」或貼上好友 AXF1 分享碼。"), int(round(12.0 * fs)), UiStyleKit.INK_SUB, false)
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_list_box.add_child(empty_lbl)
		return

	for idx in range(_entries.size()):
		var entry: Dictionary = _entries[idx]
		var bp: Dictionary = entry["blueprint"]
		var m_info := ForgeSchema.get_mode_info(str(bp.get("mode", "grand_synthesis")))
		var is_builtin := bool(entry.get("builtin", false))
		var is_ver := bool(bp.get("author_verified", false))
		var is_imp := bool(entry.get("imported", false))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_card_style(idx == _focus_idx))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 9)
		card.add_child(row)

		var p_best_a := int(entry.get("player_best_actions", 0))
		var p_best_t := int(entry.get("player_best_time_ms", 0))
		var a_acts := int(bp.get("author_actions", 0))
		var a_time := int(bp.get("author_time_ms", 0))
		var beat_author := is_ver and p_best_t > 0 and a_time > 0 and (p_best_a < a_acts or (p_best_a == a_acts and p_best_t < a_time))

		var seal_c: Color = UiStyleKit.GOLD if beat_author else (UiStyleKit.ACCENT if is_ver else UiStyleKit.INK_SUB)
		row.add_child(UiStyleKit.make_seal(str(m_info["seal"]), 28, seal_c))

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.clip_contents = true
		info.add_theme_constant_override("separation", 2)

		var badge := LocKit.tr_text("宗師試煉" if is_builtin else ("好友分享" if is_imp else ("自造已證" if is_ver else "草稿待證")))
		var loc_m := LocLore.get_mode_name(str(bp.get("mode", "grand_synthesis")), str(m_info["name"]))
		var head_str := "%s · %s · %s" % [badge, loc_m, str(bp.get("author", LocForge.tr_f("旅人")))]
		if beat_author:
			head_str += (" ◆ Outdid Par" if GameState.locale == "en" else (" ◆ 師超え" if GameState.locale == "ja" else (" ◆ 青出于蓝" if GameState.locale == "zh_CN" else " ◆ 青出於藍")))
		var head_meta := FontKit.make_label(head_str, int(round(10.5 * fs)), UiStyleKit.ACCENT_DEEP if beat_author else UiStyleKit.INK_SUB, false)
		head_meta.clip_text = true
		head_meta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		info.add_child(head_meta)

		var title_lbl := Label.new()
		title_lbl.text = str(bp.get("title", LocForge.tr_f("未命名庭院")))
		title_lbl.clip_text = true
		title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title_lbl.add_theme_font_override("font", FontKit.kai())
		title_lbl.add_theme_font_size_override("font_size", int(round(16.0 * fs)))
		title_lbl.add_theme_color_override("font_color", UiStyleKit.INK)
		info.add_child(title_lbl)

		var sub_txt := ""
		var sub_col := UiStyleKit.INK_SUB
		if is_ver:
			if GameState.locale == "en":
				sub_txt = "Par %d · %s" % [a_acts, ForgeSchema.format_time_ms(a_time)]
				if p_best_t > 0:
					sub_txt += " | Best %d · %s" % [p_best_a, ForgeSchema.format_time_ms(p_best_t)]
			else:
				sub_txt = "基準 %d 步・%s" % [a_acts, ForgeSchema.format_time_ms(a_time)]
				if p_best_t > 0:
					sub_txt += " ｜ 最佳 %d 步・%s" % [p_best_a, ForgeSchema.format_time_ms(p_best_t)]
			if not (bp.get("secret", []) as Array).is_empty():
				if bool(entry.get("player_secret_found", false)):
					sub_txt += "\n" + LocKit.tr_text("◆ 隱藏殘頁已收錄")
				elif bool(bp.get("author_secret_cleared", false)):
					sub_txt += "\n◆ " + LocKit.tr_text("並親證隱藏殘頁")
				else:
					sub_txt += "\n" + LocKit.tr_text("◇ 尚藏殘頁")
			sub_col = UiStyleKit.ACCENT_DEEP if beat_author else UiStyleKit.JADE_DEEP
		else:
			sub_txt = LocKit.tr_text("尚未自證通關（須親手走通一次方可匯出分享碼與名片）")
			sub_col = UiStyleKit.ACCENT_DEEP
		var sub_lbl := FontKit.make_label(sub_txt, int(round(10.5 * fs)), sub_col, false)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(sub_lbl)
		row.add_child(info)

		var acts_row := HBoxContainer.new()
		acts_row.add_theme_constant_override("separation", 3)
		acts_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER

		var entry_cap := entry.duplicate(true)
		var bp_cap := bp.duplicate(true)
		var idx_cap := idx

		var btn_play := UiStyleKit.make_seal_chip(LocKit.tr_text("試玩"), true, 7)
		btn_play.custom_minimum_size = Vector2(38, 25)
		btn_play.add_theme_font_size_override("font_size", 11)
		btn_play.pressed.connect(func():
			release_text_focus()
			play_entry_requested.emit(entry_cap)
		)
		acts_row.add_child(btn_play)

		var is_remix := is_builtin or is_imp
		var btn_edit := UiStyleKit.make_seal_chip(LocKit.tr_text("改編" if is_remix else "編輯"), false, 7)
		btn_edit.custom_minimum_size = Vector2(38, 25)
		btn_edit.add_theme_font_size_override("font_size", 11)
		btn_edit.pressed.connect(func():
			release_text_focus()
			if is_remix:
				edit_blueprint_requested.emit(ForgeBlueprintController.create_remix_blueprint(bp_cap))
			else:
				edit_blueprint_requested.emit(bp_cap)
		)
		acts_row.add_child(btn_edit)

		var btn_code := UiStyleKit.make_seal_chip(LocKit.tr_text("分享"), false, 7)
		btn_code.custom_minimum_size = Vector2(38, 25)
		btn_code.add_theme_font_size_override("font_size", 11)
		btn_code.tooltip_text = "複製完整社群邀請文案與 AXF1 離線分享碼"
		btn_code.pressed.connect(func():
			release_text_focus()
			_copy_entry_code(bp_cap)
		)
		acts_row.add_child(btn_code)

		if is_ver:
			var btn_card := UiStyleKit.make_seal_chip(LocKit.tr_text("名片"), false, 7)
			btn_card.custom_minimum_size = Vector2(38, 25)
			btn_card.add_theme_font_size_override("font_size", 11)
			btn_card.tooltip_text = "匯出 960×640 宣紙燙金卷軸名片 PNG"
			btn_card.pressed.connect(func():
				release_text_focus()
				_export_entry_card(bp_cap)
			)
			acts_row.add_child(btn_card)

		if not is_builtin:
			var eid_del := str(entry["id"])
			var btn_del := UiStyleKit.make_seal_chip(LocKit.tr_text("刪"), false, 5)
			btn_del.custom_minimum_size = Vector2(24, 25)
			btn_del.add_theme_font_size_override("font_size", 11)
			btn_del.pressed.connect(func(): _on_delete_clicked(eid_del))
			acts_row.add_child(btn_del)
			_del_btns[eid_del] = btn_del

		row.add_child(acts_row)

		var on_hover := func():
			_focus_idx = idx_cap
			_highlight_cards()
			preview_blueprint_requested.emit(bp_cap)
		card.mouse_entered.connect(on_hover)
		btn_play.mouse_entered.connect(on_hover)
		btn_edit.mouse_entered.connect(on_hover)

		_cards.append(card)
		_play_btns.append(btn_play)
		_list_box.add_child(card)
		if idx < _entries.size() - 1:
			_list_box.add_child(UiStyleKit.make_divider())

	_focus_idx = clampi(_focus_idx, 0, maxi(0, _entries.size() - 1))
	_highlight_cards()
	if emit_preview and not _entries.is_empty():
		preview_blueprint_requested.emit(_entries[_focus_idx]["blueprint"] as Dictionary)


func step_focus(delta_idx: int) -> void:
	if _entries.is_empty():
		return
	_focus_idx = posmod(_focus_idx + delta_idx, _entries.size())
	_highlight_cards()
	if _scroll != null and _focus_idx < _cards.size():
		_scroll.ensure_control_visible(_cards[_focus_idx])
	preview_blueprint_requested.emit(_entries[_focus_idx]["blueprint"] as Dictionary)


func activate_focused() -> void:
	if _focus_idx >= 0 and _focus_idx < _entries.size():
		play_entry_requested.emit(_entries[_focus_idx])


func _highlight_cards() -> void:
	for i in range(_cards.size()):
		_cards[i].add_theme_stylebox_override("panel", _make_card_style(i == _focus_idx))


func _make_card_style(selected: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(UiStyleKit.ACCENT.r, UiStyleKit.ACCENT.g, UiStyleKit.ACCENT.b, 0.06) if selected else Color(0, 0, 0, 0)
	sb.set_border_width_all(0)
	if selected:
		sb.border_color = UiStyleKit.ACCENT
		sb.border_width_left = 3
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10 if selected else 8
	sb.content_margin_right = 6
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb


func _copy_entry_code(bp: Dictionary) -> void:
	var res := ForgeCodec.encode_blueprint(bp, true)
	if bool(res["ok"]):
		var invite := ForgeCardExporter.build_social_invite_text(bp, str(res["code"]))
		DisplayServer.clipboard_set(invite)
		if SoundScape != null:
			SoundScape.play_ui_confirm()
		_set_feedback("已複製《%s》邀請文案與 AXF1 短碼至剪貼簿。" % str(bp["title"]), UiStyleKit.JADE_DEEP)
	else:
		if SoundScape != null:
			SoundScape.play_drop(false)
		_set_feedback(str(res["msg"]), UiStyleKit.ACCENT_DEEP)


func _export_entry_card(bp: Dictionary) -> void:
	export_card_requested.emit(bp)


func show_card_export_feedback(res: Dictionary) -> void:
	if bool(res.get("ok", false)):
		if SoundScape != null:
			SoundScape.play_secret_found()
		_set_feedback(str(res.get("msg", "")), UiStyleKit.JADE_DEEP)
	else:
		if SoundScape != null:
			SoundScape.play_drop(false)
		_set_feedback(str(res.get("msg", "")), UiStyleKit.ACCENT_DEEP)


func _clear_pending_delete() -> void:
	if _pending_del_id != "" and _del_btns.has(_pending_del_id):
		var old_b: Button = _del_btns[_pending_del_id]
		if is_instance_valid(old_b):
			old_b.text = LocKit.tr_text("刪")
			old_b.custom_minimum_size = Vector2(24, 25)
			UiStyleKit.apply_seal_chip_state(old_b, false, 5)
	_pending_del_id = ""
	_pending_del_timer = 0.0


func _on_delete_clicked(entry_id: String) -> void:
	release_text_focus()
	if _pending_del_id != entry_id:
		_clear_pending_delete()
		_pending_del_id = entry_id
		_pending_del_timer = 5.0
		if _del_btns.has(entry_id):
			var b: Button = _del_btns[entry_id]
			b.text = LocForge.tr_f("確認")
			b.custom_minimum_size = Vector2(36, 25)
			UiStyleKit.apply_seal_chip_state(b, true, 5)
		_set_feedback(LocForge.tr_f("請於 5 秒內再點一次「確認」以永久移除此自訂庭院。"), UiStyleKit.ACCENT_DEEP)
		if SoundScape != null:
			SoundScape.play_ui_move()
		return
	if ForgeLibrary.delete_entry(entry_id):
		if SoundScape != null:
			SoundScape.play_undo()
		_set_feedback(LocForge.tr_f("已自本機書架移除該自訂庭院。"), UiStyleKit.INK_SUB)
		refresh_library(true)


func _on_paste_clipboard() -> void:
	release_text_focus()
	var clip := DisplayServer.clipboard_get().strip_edges()
	if clip == "":
		_set_feedback("剪貼簿目前為空，請先複製他人的 AXF1: 分享短碼或邀請文案。", UiStyleKit.ACCENT_DEEP)
		return
	_import_raw_code(clip)


func _on_import_code() -> void:
	var txt := _code_edit.text.strip_edges()
	release_text_focus()
	_import_raw_code(txt)


func _import_raw_code(raw: String) -> void:
	release_text_focus()
	var res := ForgeCodec.decode_code(raw)
	if not bool(res["ok"]):
		if SoundScape != null:
			SoundScape.play_drop(false)
		_set_feedback(str(res["msg"]), UiStyleKit.ACCENT_DEEP)
		return
	var saved := ForgeLibrary.save_entry(res["blueprint"] as Dictionary, true)
	_code_edit.text = ""
	if SoundScape != null:
		SoundScape.play_secret_found()
	_set_feedback(str(res["msg"]), UiStyleKit.JADE_DEEP)
	_active_filter = "all"
	for k in _filter_btns.keys():
		UiStyleKit.apply_seal_chip_state(_filter_btns[k] as Button, str(k) == "all")
	_focus_idx = 0
	refresh_library(false)
	preview_blueprint_requested.emit(saved["blueprint"] as Dictionary)


func _set_feedback(msg: String, col: Color) -> void:
	_lbl_feedback.text = msg
	_lbl_feedback.add_theme_color_override("font_color", col)
	_lbl_feedback.visible = msg != ""


func _make_dyn_cap(kb: String, gp: String, hi: bool) -> PanelContainer:
	var pc := UiStyleKit.make_mini_keycap(gp if GameState.use_gamepad_prompts else kb, hi, true)
	_dyn_caps.append({"pc": pc, "kb": kb, "gp": gp})
	return pc


func _sync_footer_caps(is_gp: bool) -> void:
	for item in _dyn_caps:
		var pc: Variant = item.get("pc", null)
		if pc != null and is_instance_valid(pc):
			var pcon := pc as PanelContainer
			if pcon.has_node("KeyLabel"):
				(pcon.get_node("KeyLabel") as Label).text = str(item["gp"] if is_gp else item["kb"])


func _build_layout() -> void:
	var top_box := VBoxContainer.new()
	top_box.add_theme_constant_override("separation", 6)
	add_child(top_box)

	var new_row := HBoxContainer.new()
	new_row.add_theme_constant_override("separation", 8)
	var btn_new := UiStyleKit.make_primary_pill_button(LocKit.tr_text("＋ 新建自訂庭院（全十法）"), 14)
	btn_new.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_new.custom_minimum_size = Vector2(0, 32)
	btn_new.pressed.connect(func():
		release_text_focus()
		create_new_requested.emit("grand_synthesis")
	)
	new_row.add_child(btn_new)
	top_box.add_child(new_row)

	# 異常書架檔唯讀保護警告條（偵測損毀時提示一鍵重建，避免靜默覆寫原有磁碟檔案）
	_corrupt_panel = PanelContainer.new()
	_corrupt_panel.add_theme_stylebox_override("panel", UiStyleKit.paper_box(Color(0.99, 0.93, 0.89, 0.96), UiStyleKit.ACCENT, 10, 6, 8))
	var cor_row := HBoxContainer.new()
	cor_row.add_theme_constant_override("separation", 8)
	var cor_lbl := FontKit.make_label(LocForge.tr_f("偵測到本機工坊書架檔異常，已鎖定唯讀以保護原始資料。"), 11, UiStyleKit.ACCENT_DEEP, false)
	cor_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cor_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cor_row.add_child(cor_lbl)
	var btn_reset_lib := UiStyleKit.make_seal_chip(LocForge.tr_f("重建書架"), true, 8)
	btn_reset_lib.custom_minimum_size = Vector2(68, 24)
	btn_reset_lib.add_theme_font_size_override("font_size", 11)
	btn_reset_lib.pressed.connect(func():
		release_text_focus()
		ForgeLibrary.reset_corrupted_library()
		if SoundScape != null:
			SoundScape.play_ui_confirm()
		_set_feedback(LocForge.tr_f("已重建潔淨本機書架，可恢復正常存檔與匯入。"), UiStyleKit.JADE_DEEP)
		refresh_library(true)
	)
	cor_row.add_child(btn_reset_lib)
	_corrupt_panel.add_child(cor_row)
	_corrupt_panel.visible = ForgeLibrary.is_load_corrupted()
	top_box.add_child(_corrupt_panel)

	var imp_row := HBoxContainer.new()
	imp_row.add_theme_constant_override("separation", 6)
	_code_edit = LineEdit.new()
	_code_edit.placeholder_text = LocForge.tr_f("貼上 AXF1: 短碼或整段邀請文案即可匯入……")
	_code_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_code_edit.custom_minimum_size = Vector2(0, 28)
	_code_edit.add_theme_font_override("font", FontKit.sans())
	_code_edit.add_theme_font_size_override("font_size", 12)
	_code_edit.add_theme_color_override("font_color", UiStyleKit.INK)
	_code_edit.add_theme_color_override("font_placeholder_color", Color(0.32, 0.40, 0.45, 0.78))
	_code_edit.add_theme_color_override("caret_color", UiStyleKit.INK)
	_code_edit.add_theme_stylebox_override("normal", UiStyleKit.paper_box(Color(1.0, 0.995, 0.98, 0.94), Color(0.24, 0.34, 0.40, 0.30), 10, 3, 6))
	_code_edit.add_theme_stylebox_override("focus", UiStyleKit.paper_box(Color(1.0, 0.998, 0.99, 0.98), UiStyleKit.ACCENT, 10, 3, 6))
	_code_edit.text_submitted.connect(func(_t: String): _on_import_code())
	imp_row.add_child(_code_edit)

	var btn_paste := UiStyleKit.make_seal_chip(LocKit.tr_text("貼上匯入"), false, 9)
	btn_paste.custom_minimum_size = Vector2(64, 28)
	btn_paste.add_theme_font_size_override("font_size", 12)
	btn_paste.pressed.connect(_on_paste_clipboard)
	imp_row.add_child(btn_paste)

	var btn_imp := UiStyleKit.make_seal_chip(LocKit.tr_text("匯入"), true, 9)
	btn_imp.custom_minimum_size = Vector2(44, 28)
	btn_imp.add_theme_font_size_override("font_size", 12)
	btn_imp.pressed.connect(_on_import_code)
	imp_row.add_child(btn_imp)
	top_box.add_child(imp_row)

	# 分類篩選撥片＋十法宗師試煉進度
	var filt_row := HBoxContainer.new()
	filt_row.add_theme_constant_override("separation", 4)
	var filt_defs := [
		{"id": "all", "lbl": "全部"},
		{"id": "official", "lbl": "官方十法"},
		{"id": "custom", "lbl": "自造"},
		{"id": "imported", "lbl": "好友分享"},
	]
	for fd in filt_defs:
		var fid := str(fd["id"])
		var fb := UiStyleKit.make_seal_chip(LocKit.tr_text(str(fd["lbl"])), fid == "all", 8)
		fb.set_meta("loc_zh", str(fd["lbl"]))
		fb.custom_minimum_size = Vector2(0, 24)
		fb.add_theme_font_size_override("font_size", 12)
		fb.pressed.connect(func(): set_filter(fid))
		_filter_btns[fid] = fb
		filt_row.add_child(fb)

	var sp_f := Control.new()
	sp_f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filt_row.add_child(sp_f)
	_lbl_trial_prog = FontKit.make_label("宗師試煉 0／20", 11, UiStyleKit.JADE_DEEP, true)
	filt_row.add_child(_lbl_trial_prog)
	var filt_pad := Control.new()
	filt_pad.custom_minimum_size = Vector2(4, 1)
	filt_row.add_child(filt_pad)
	top_box.add_child(filt_row)

	_lbl_feedback = FontKit.make_label("", 11, UiStyleKit.JADE_DEEP, false)
	_lbl_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lbl_feedback.visible = false
	top_box.add_child(_lbl_feedback)

	add_child(UiStyleKit.make_divider())

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiStyleKit.apply_paper_scrollbar(_scroll)
	add_child(_scroll)

	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 8)
	_scroll.add_child(pad)

	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 4)
	pad.add_child(_list_box)

	add_child(UiStyleKit.make_divider())

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 8)
	foot.add_child(_make_dyn_cap("W／S", "D-Pad／LS", false))
	var fl_prev := FontKit.make_label(LocKit.tr_text("預覽庭院"), 12, UiStyleKit.INK_SUB, false)
	foot.add_child(fl_prev)
	foot.add_child(_make_dyn_cap("Enter", "A", true))
	var fl_play := FontKit.make_label(LocKit.tr_text("立即試玩"), 12, UiStyleKit.INK_SUB, false)
	foot.add_child(fl_play)
	foot.add_child(_make_dyn_cap("A／D", "LB／RB", false))
	var fl_tab := FontKit.make_label(LocKit.tr_text("切換分頁"), 12, UiStyleKit.INK_SUB, false)
	foot.add_child(fl_tab)
	add_child(foot)

	set_meta("_loc_refresh_cb", func():
		btn_new.text = LocKit.tr_text("＋ 新建自訂庭院（全十法）")
		_code_edit.placeholder_text = LocKit.tr_text("貼上 AXF1: 短碼或整段邀請文案即可匯入……")
		btn_paste.text = LocKit.tr_text("貼上匯入")
		btn_imp.text = LocKit.tr_text("匯入")
		for f_k in _filter_btns.keys():
			var fb_r: Button = _filter_btns[f_k] as Button
			if fb_r != null and fb_r.has_meta("loc_zh"):
				fb_r.text = LocKit.tr_text(str(fb_r.get_meta("loc_zh")))
		fl_prev.text = LocKit.tr_text("預覽庭院")
		fl_play.text = LocKit.tr_text("立即試玩")
		fl_tab.text = LocKit.tr_text("切換分頁")
	)
