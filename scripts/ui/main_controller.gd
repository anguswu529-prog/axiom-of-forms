extends Node2D
## 《文境・方圓》v17 總控節點：原地暫停續玩、鍵盤／手把（含左類比搖桿）全流程閉環、動態除錯巡航解耦、速通計時與成就聯動

@onready var sky_rect: ColorRect = $SkyLayer/SkyRect
@onready var atmosphere_rect: ColorRect = $AtmosphereLayer/AtmosphereRect
@onready var world: CourtyardWorld = $WorldRoot/CourtyardWorld
@onready var title_ui: TitleAndChaptersUI = $UiLayer/TitleAndChaptersUI
@onready var hud: GameplayHUD = $UiLayer/GameplayHUD

const CHAPTER_WHISPERS := {
	1: "規矩之外，原來也能走出自己的路。",
	2: "退開一步抬頭看，天原來這麼寬。",
	3: "水裡映出的路，踏上去竟也是真的。",
	4: "留白與阻隔，換個角度便互為橋梁。",
	5: "一片秋葉，就能為心遮住整座高山。",
	6: "繞過頑石之後，才看見轉彎處的花。",
	7: "潮起潮落之間，路一直都在水底等著。",
	8: "原來最難渡過的橋，需要另一個自己幫忙。",
	9: "心之所向，千里之外也不過一步之遙。",
	10: "走過十座孤城，散落的書頁終於都找回來了。",
}

var _sky_mat: ShaderMaterial
var _atmo_mat: ShaderMaterial
var _sky_vp: SubViewport
var _sky_display: TextureRect
var _last_sky_update_t: float = -10.0
var _last_sky_sig: String = ""
var _paper_lut_tex: ImageTexture
var _mode: String = "title" # title | playing | forge_edit | forge_play
var _paused_in_play: bool = false
var _time_sec: float = 0.0
var _opening_played: bool = false
var _stick_cd: float = 0.0
var _speedrun_active: bool = false
var _speedrun_elapsed_ms: int = 0
var _exporting_card_lock: bool = false
var forge_ui: ForgeEditorUI


func _ready() -> void:
	InputSetup.ensure_actions()
	_setup_shaders()

	forge_ui = ForgeEditorUI.new()
	forge_ui.setup(world)
	$UiLayer.add_child(forge_ui)
	forge_ui.exit_to_library_requested.connect(_open_forge_library)
	forge_ui.playtest_started.connect(_on_forge_playtest_started)
	forge_ui.result_modal_toggled.connect(_on_forge_result_modal_toggled)
	forge_ui.editor_resumed.connect(func():
		_mode = "forge_edit"
		_paused_in_play = false
		hud.visible = false
		world.suppress_inworld_prompts = false
	)

	title_ui.start_chapter_requested.connect(start_chapter)
	title_ui.resume_play_requested.connect(resume_paused_play)
	title_ui.return_to_title_requested.connect(enter_title_screen)
	title_ui.preview_chapter_requested.connect(_preview_chapter)
	title_ui.preview_custom_requested.connect(_preview_custom_blueprint)
	title_ui.forge_create_requested.connect(func(m: String): open_forge_editor(ForgeSchema.create_starter_blueprint(m)))
	title_ui.forge_edit_requested.connect(open_forge_editor)
	title_ui.forge_play_requested.connect(start_forge_playtest)
	title_ui.forge_export_card_requested.connect(_export_forge_card_clean)
	title_ui.sheet_view_changed.connect(func(px: float, sc: float): world.set_side_pan(px, false, sc))
	title_ui.quit_requested.connect(func(): get_tree().quit(0))

	hud.undo_requested.connect(func(): world.trigger_undo())
	hud.redo_requested.connect(func(): world.trigger_redo())
	hud.reset_requested.connect(func():
		world.reset_active_chapter()
		if _mode == "forge_play":
			forge_ui.on_playtest_reset()
	)
	hud.overview_toggle_requested.connect(func(): world.toggle_overview_preview())
	hud.back_to_chapters_requested.connect(_on_hud_menu_requested)
	hud.back_to_title_requested.connect(enter_title_screen)
	hud.stay_on_summit_requested.connect(_on_stay_on_summit)
	hud.challenge_non_master_requested.connect(_on_challenge_non_master)

	world.active_chapter_changed.connect(_on_seamless_chapter_entered)
	world.state_updated.connect(func(lv: Dictionary, st: Dictionary, msg: String):
		hud.update_state(lv, st, msg, world.get_frame_probe())
		hud.set_undo_depth(world.get_undo_depth())
		hud.set_redo_depth(world.get_redo_depth())
		hud.sync_cleared_map(world.streamer.cleared_flags)
	)
	world.chapter_cleared_seamless.connect(_on_chapter_cleared_seamless)
	world.custom_level_cleared.connect(_on_custom_level_cleared)
	world.secret_stele_discovered.connect(_on_secret_stele_discovered)
	world.summit_zone_changed.connect(func(in_s: bool): hud.set_summit_mode(in_s))
	world.summit_reached.connect(show_summit_epilogue)
	if world.has_signal("summit_stele_inspected"):
		world.connect("summit_stele_inspected", func():
			show_summit_epilogue(int(world.wstate.get("total_actions", 0)))
		)
	GameState.achievement_unlocked.connect(_on_achievement_unlocked)
	GameState.progress_reset.connect(_on_game_progress_reset)

	enter_title_screen()

	if OS.is_debug_build():
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--capture-dir="):
				var out_dir := arg.trim_prefix("--capture-dir=").strip_edges()
				if out_dir != "":
					call_deferred("_launch_capture_tour", out_dir, "run")
				break
			elif arg.begins_with("--forge-capture-dir="):
				var f_dir := arg.trim_prefix("--forge-capture-dir=").strip_edges()
				if f_dir != "":
					call_deferred("_launch_capture_tour", f_dir, "run_forge_tour")
				break
			elif arg.begins_with("--v17-capture-dir="):
				var v17_dir := arg.trim_prefix("--v17-capture-dir=").strip_edges()
				if v17_dir != "":
					call_deferred("_launch_capture_tour", v17_dir, "run_v17_tour")
				break
			elif arg.begins_with("--v18-capture-dir="):
				var v18_dir := arg.trim_prefix("--v18-capture-dir=").strip_edges()
				if v18_dir != "":
					call_deferred("_launch_capture_tour", v18_dir, "run_v18_tour")
				break
			elif arg.begins_with("--v22-capture-dir="):
				var v22_dir := arg.trim_prefix("--v22-capture-dir=").strip_edges()
				if v22_dir != "":
					call_deferred("_launch_capture_tour", v22_dir, "run_v22_tour")
				break


func _build_xuan_paper_lut() -> ImageTexture:
	var sz := 256
	var img := Image.create(sz, sz, false, Image.FORMAT_L8)
	var data := PackedByteArray()
	data.resize(sz * sz)
	var rng := RandomNumberGenerator.new()
	rng.seed = 104729
	# 預烘焙可無縫平鋪之宣紙橫縱長纖維＋礦彩細粒（啟動僅算 1 次，每幀零雜訊）
	var row_f: Array[float] = []
	var col_f: Array[float] = []
	row_f.resize(sz)
	col_f.resize(sz)
	for i in range(sz):
		var a := float(i) / float(sz) * TAU
		row_f[i] = 0.5 + 0.26 * sin(a * 9.0 + 0.4) + 0.16 * sin(a * 23.0 + 1.9) + 0.08 * sin(a * 41.0)
		col_f[i] = 0.5 + 0.24 * sin(a * 11.0 + 1.1) + 0.16 * sin(a * 27.0 + 0.3) + 0.10 * sin(a * 47.0)
	var idx := 0
	for y in range(sz):
		var rf := row_f[y]
		for x in range(sz):
			var fiber := (rf * 0.5 + col_f[x] * 0.5 - 0.5) * 0.58
			var grain := (rng.randf() - 0.5) * 0.34
			var v := clampf(0.5 + fiber + grain, 0.0, 1.0)
			data[idx] = int(round(v * 255.0))
			idx += 1
	img.set_data(sz, sz, false, Image.FORMAT_L8, data)
	return ImageTexture.create_from_image(img)


func _setup_shaders() -> void:
	var sh_sky := load("res://shaders/pastel_sky.gdshader") as Shader
	_sky_mat = ShaderMaterial.new()
	_sky_mat.shader = sh_sky
	# 方案 B：將 60 次雜訊／像素之天幕著色器移入 640x360 半解析離屏 SubViewport 降頻快取（像素量 1/4、更新頻率 10Hz）
	if DisplayServer.get_name() != "headless":
		_sky_vp = SubViewport.new()
		_sky_vp.size = Vector2i(640, 360)
		_sky_vp.disable_3d = true
		_sky_vp.transparent_bg = false
		_sky_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var vp_rect := ColorRect.new()
		vp_rect.size = Vector2(640, 360)
		vp_rect.material = _sky_mat
		_sky_vp.add_child(vp_rect)
		add_child(_sky_vp)

		_sky_display = TextureRect.new()
		_sky_display.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_sky_display.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_sky_display.stretch_mode = TextureRect.STRETCH_SCALE
		_sky_display.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_sky_display.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sky_display.texture = _sky_vp.get_texture()
		sky_rect.get_parent().add_child(_sky_display)
		sky_rect.visible = false
	else:
		sky_rect.material = _sky_mat

	var sh_atmo := load("res://shaders/atmosphere_overlay.gdshader") as Shader
	_atmo_mat = ShaderMaterial.new()
	_atmo_mat.shader = sh_atmo
	_paper_lut_tex = _build_xuan_paper_lut()
	_atmo_mat.set_shader_parameter("paper_lut", _paper_lut_tex)
	_atmo_mat.set_shader_parameter("use_paper_lut", 1.0)
	atmosphere_rect.material = _atmo_mat


func sync_sky_and_atmosphere(force_sky: bool = true) -> void:
	var pal := world.get_blended_sky_palette()
	if _sky_mat != null:
		var sig := "%d|%d|%d|%d|%d" % [
			(pal["sky_top"] as Color).to_rgba32(),
			(pal["sky_mid"] as Color).to_rgba32(),
			(pal["sky_bottom"] as Color).to_rgba32(),
			(pal["sun_tint"] as Color).to_rgba32(),
			int(round(float(pal["cam_y"]) * 2.0))
		]
		var need_sky := force_sky or sig != _last_sky_sig or (_time_sec - _last_sky_update_t) >= 0.10
		if need_sky:
			_last_sky_sig = sig
			_last_sky_update_t = _time_sec
			_sky_mat.set_shader_parameter("sky_top", pal["sky_top"])
			_sky_mat.set_shader_parameter("sky_mid", pal["sky_mid"])
			_sky_mat.set_shader_parameter("sky_bottom", pal["sky_bottom"])
			_sky_mat.set_shader_parameter("sun_tint", pal["sun_tint"])
			_sky_mat.set_shader_parameter("time_sec", _time_sec)
			_sky_mat.set_shader_parameter("cam_y", pal["cam_y"])
			if _sky_vp != null:
				_sky_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	if _atmo_mat != null:
		_atmo_mat.set_shader_parameter("sun_tint", pal["sun_tint"])
		_atmo_mat.set_shader_parameter("time_sec", _time_sec)
		_atmo_mat.set_shader_parameter("celebration_glow", world.get_celebration_glow())


func enter_title_screen() -> void:
	_mode = "title"
	_paused_in_play = false
	_speedrun_active = false
	hud.visible = false
	title_ui.set_paused_context(false, "")
	if forge_ui != null:
		forge_ui.hide_forge()
	world.focus_chapter(1, false, false, true, 0)
	if SoundScape != null:
		SoundScape.set_realm_mood(1)
		SoundScape.set_environment_context(false, false)
	title_ui.show_title()


func _preview_chapter(chapter_id: int) -> void:
	if _mode != "title" or _paused_in_play:
		return
	world.focus_chapter(chapter_id, false, false, false, 0)


func _preview_custom_blueprint(bp: Dictionary) -> void:
	if _mode != "title" or _paused_in_play:
		return
	var lv := ForgeSchema.compile_to_level(bp)
	world.focus_custom_level(lv, false, false, false)


## 離屏無遮蔽截圖匯出卷軸名片（暫時隱藏抽屜與 HUD 並將庭院置中，確保名片畫幅純淨無疊字！）
func _export_forge_card_clean(bp: Dictionary) -> void:
	if _exporting_card_lock:
		return
	if _paused_in_play:
		title_ui.notify_forge_card_exported({"ok": false, "msg": "目前正保留主線暫停現場，請先「回標題」後再從書架匯出工坊名片。"})
		return
	_exporting_card_lock = true
	var clean_bp := ForgeSchema.sanitize_blueprint(bp)
	var lv := ForgeSchema.compile_to_level(clean_bp)
	var was_title_vis := title_ui.visible
	var was_hud_vis := hud.visible
	var was_suppress := world.suppress_inworld_prompts
	title_ui.visible = false
	hud.visible = false
	world.suppress_inworld_prompts = true
	world.focus_custom_level(lv, false, false, true, false)
	world.set_side_pan(0.0, true, 1.0)
	world.snap_visuals_now()
	sync_sky_and_atmosphere()
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var res := await ForgeCardExporter.export_scroll_card(self, get_viewport(), clean_bp)
	world.suppress_inworld_prompts = was_suppress
	title_ui.visible = was_title_vis
	hud.visible = was_hud_vis
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	_exporting_card_lock = false
	title_ui.notify_forge_card_exported(res)


func _on_game_progress_reset() -> void:
	_paused_in_play = false
	_speedrun_active = false
	_speedrun_elapsed_ms = 0
	title_ui.set_paused_context(false, "")
	hud.set_summit_mode(false)
	hud.hide_epilogue()
	if hud.has_method("set_speedrun_display"):
		hud.call("set_speedrun_display", false, 0)
	if hud.has_method("set_epilogue_speedrun_ms"):
		hud.call("set_epilogue_speedrun_ms", 0)
	world.focus_chapter(1, false, false, true, 0)
	world.set_side_pan(272.0, true, 0.67)
	if SoundScape != null:
		SoundScape.set_realm_mood(1)
		SoundScape.set_environment_context(false, false)


func _open_forge_library() -> void:
	_mode = "title"
	_paused_in_play = false
	_speedrun_active = false
	hud.visible = false
	title_ui.set_paused_context(false, "")
	world.suppress_inworld_prompts = false
	if forge_ui != null:
		forge_ui.hide_forge()
	if SoundScape != null:
		SoundScape.set_realm_mood(1)
		SoundScape.set_environment_context(false, false)
	title_ui.show_forge()


func _on_forge_result_modal_toggled(is_open: bool) -> void:
	world.suppress_inworld_prompts = is_open
	if _mode == "forge_play":
		hud.visible = not is_open
	world.queue_redraw()


func open_forge_editor(bp: Dictionary) -> void:
	_mode = "forge_edit"
	_paused_in_play = false
	_speedrun_active = false
	title_ui.set_paused_context(false, "")
	title_ui.hide_all()
	hud.visible = false
	world.suppress_inworld_prompts = false
	forge_ui.open_editor(bp)


func start_forge_playtest(entry: Dictionary) -> void:
	var play_err := ForgeSchema.validate_playable(entry.get("blueprint", {}))
	if play_err != "":
		title_ui.notify_forge_card_exported({"ok": false, "msg": play_err})
		return
	_mode = "forge_play"
	_paused_in_play = false
	_speedrun_active = false
	title_ui.set_paused_context(false, "")
	title_ui.hide_all()
	world.suppress_inworld_prompts = false
	forge_ui.open_playtest_direct(entry)


func _on_forge_playtest_started(bp: Dictionary, is_verify: bool) -> void:
	_mode = "forge_play"
	world.suppress_inworld_prompts = false
	var lv := ForgeSchema.compile_to_level(bp)
	world.set_side_pan(0.0, true, 1.0)
	world.focus_custom_level(lv, true, false, true)
	hud.bind_level(world.get_active_level())
	hud.set_custom_play_context(is_verify)
	hud.update_state(world.get_active_level(), world.get_active_state(), "")
	hud.set_undo_depth(0)
	hud.set_redo_depth(0)
	hud.clear_banner()


func _on_custom_level_cleared(_lv: Dictionary, actions: int, secret_found: bool) -> void:
	if _mode != "forge_play":
		return
	world.interactive = false
	forge_ui.on_custom_level_cleared(actions, secret_found)


func _on_hud_menu_requested() -> void:
	if _mode == "forge_play":
		if forge_ui.handle_key(KEY_ESCAPE):
			if forge_ui.is_editing():
				_mode = "forge_edit"
				hud.visible = false
		return
	_pause_to_drawer()


## 原地暫停並喚出抽屜：完整保留當前庭院解謎狀態、懷中器物與相鄰章節駐留！
func _pause_to_drawer() -> void:
	_mode = "title"
	_paused_in_play = true
	world.interactive = false
	world.set_overview_preview(false)
	hud.visible = false
	if SoundScape != null:
		SoundScape.set_environment_context(false, false)
	if forge_ui != null:
		forge_ui.hide_forge()
	var lv := world.get_active_level()
	var active_cid := int(lv.get("id", 1))
	var loc_t := LocKit.get_chapter_text(active_cid, "title", str(lv.get("title", "")))
	var lbl := ("Realm %d · %s" % [active_cid, loc_t]) if GameState.locale == "en" else ("%s・《%s》" % [str(lv.get("chapter_zh", "第一境")), loc_t])
	if bool(world.wstate.get("summit_reached", false)):
		lbl = LocKit.tr_text("雲頂藏經閣")
	title_ui.set_paused_context(true, lbl)
	title_ui.show_chapters()
	if title_ui.has_method("focus_chapter_row"):
		title_ui.call("focus_chapter_row", active_cid)


func resume_paused_play() -> void:
	if not _paused_in_play:
		return
	_paused_in_play = false
	_mode = "playing"
	title_ui.set_paused_context(false, "")
	title_ui.hide_all()
	world.suppress_inworld_prompts = false
	var ep_open := hud.is_modal_open()
	if ep_open:
		world.set_summit_epilogue_camera(true)
		world.set_side_pan(0.0, false, 1.0)
		world.interactive = false
	else:
		world.set_side_pan(0.0, false, 1.0)
		world.interactive = true
		world.mark_probe_dirty()
	hud.visible = true
	hud.update_state(world.get_active_level(), world.get_active_state(), "", world.get_frame_probe())
	hud.set_undo_depth(world.get_undo_depth())


func is_paused_in_play() -> bool:
	return _paused_in_play


## 零進關白幕：進入任意章節立即啟用互動並以 stream_radius=1 預載相鄰境域；首入初章觸發 3.4 秒吹散手札開場演出
func start_chapter(chapter_id: int) -> void:
	var clamped_cid := clampi(chapter_id, 1, GameState.get_playable_max_chapter())
	var from_title := (_mode == "title" and not _paused_in_play)
	_mode = "playing"
	_paused_in_play = false
	title_ui.set_paused_context(false, "")
	title_ui.hide_all()
	world.suppress_inworld_prompts = false
	if forge_ui != null:
		forge_ui.hide_forge()
	world.set_side_pan(0.0, true, 1.0)
	world.focus_chapter(clamped_cid, true, true, true, 1)
	if clamped_cid == 1 and GameState.speedrun_timer_enabled:
		_speedrun_active = true
		_speedrun_elapsed_ms = 0
	else:
		_speedrun_active = false
		_speedrun_elapsed_ms = 0
	if from_title and clamped_cid == 1 and not _opening_played:
		_opening_played = true
		world.start_opening_cutscene()
	hud.bind_level(world.get_active_level())
	hud.update_state(world.get_active_level(), world.get_active_state(), "")
	hud.set_undo_depth(world.get_undo_depth())
	hud.sync_cleared_map(world.streamer.cleared_flags)
	hud.clear_banner()
	if hud.has_method("set_speedrun_display"):
		hud.call("set_speedrun_display", _speedrun_active, _speedrun_elapsed_ms)
	if hud.has_method("set_epilogue_speedrun_ms"):
		hud.call("set_epilogue_speedrun_ms", 0)
	if PlaytestTelemetry != null:
		PlaytestTelemetry.enter_chapter(clamped_cid)
	if SoundScape != null and SoundScape.has_method("set_realm_mood"):
		SoundScape.set_realm_mood(clamped_cid)


func _on_seamless_chapter_entered(lv: Dictionary, st: Dictionary) -> void:
	if _mode != "playing":
		return
	var cid_e := int(lv.get("id", 1))
	if PlaytestTelemetry != null:
		PlaytestTelemetry.enter_chapter(cid_e)
	if SoundScape != null and SoundScape.has_method("set_realm_mood"):
		SoundScape.set_realm_mood(cid_e)
	hud.update_state(lv, st, "")
	var loc_title := LocKit.get_chapter_text(cid_e, "title", str(lv["title"]))
	var loc_quote := LocKit.get_chapter_text(cid_e, "quote", str(lv["quote"]))
	var loc_rule := LocHints.get_rule_short(cid_e, str(lv.get("mode", "")), str(lv.get("dual_law", "")), str(lv.get("rule_short", lv["quote"])))
	var head_line := ("Realm %d · %s" % [cid_e, loc_title]) if GameState.locale == "en" else ("%s・《%s》" % [lv["chapter_zh"], loc_title])
	var sub_line := ("「%s」" % loc_quote) if GameState.rule_hint_mode == "quiet" else loc_rule
	hud.show_seamless_banner(
		str(lv["seal_char"]),
		head_line,
		sub_line,
		4.0
	)


func _on_chapter_cleared_seamless(lv: Dictionary, actions: int) -> void:
	var cid: int = int(lv["id"])
	var par_n := int(lv.get("par_actions", 8))
	var undo_used := true
	if world.has_method("was_undo_used_in_chapter"):
		undo_used = bool(world.call("was_undo_used_in_chapter"))
	GameState.mark_chapter_cleared(cid, actions, undo_used)
	if PlaytestTelemetry != null:
		PlaytestTelemetry.record_clear(cid, actions)
		PlaytestTelemetry.save_report()
	GameState.evaluate_campaign_achievements(CourtyardLevels.get_all_levels())
	var whisper: String = LocKit.tr_text(str(CHAPTER_WHISPERS.get(cid, "北門雲橋已開，循雲光前行即可。")))
	if GameState.is_demo_build() and cid >= GameState.DEMO_MAX_CHAPTER:
		hud.show_seamless_banner(
			"試",
			LocKit.tr_text("試玩版終點・感謝遊玩"),
			LocKit.tr_text("免費試玩版包含前四境主線。完整版收錄主線三十境（含九大跨法則引擎新機制與轉盤推碑）、宗師試煉二十選、自造工坊與 Steam 工作坊！"),
			8.0
		)
		hud.update_state(lv, world.get_active_state(), "")
		return
	var next_desc := LocKit.tr_text("循雲橋直登雲頂" if cid >= GameState.TOTAL_CHAPTERS else "北門雲橋已開")
	var sub_txt := whisper
	if GameState.show_par_challenge:
		var rated := GameState.rate_actions(actions, par_n)
		var r_title := LocKit.tr_text(str(rated["title"]))
		if GameState.locale == "en":
			sub_txt = "%s (%s · %d/%d)" % [whisper, r_title, actions, par_n]
		else:
			sub_txt = "%s（%s｜%d 步／基準 %d）" % [whisper, r_title, actions, par_n]
	var loc_clr_t := LocKit.get_chapter_text(cid, "title", str(lv["title"]))
	hud.show_seamless_banner(
		str(lv["seal_char"]),
		("%s · %s" % [loc_clr_t, next_desc]) if GameState.locale == "en" else ("《%s》・%s" % [loc_clr_t, next_desc]),
		sub_txt,
		4.6
	)
	hud.update_state(lv, world.get_active_state(), "")


func _on_secret_stele_discovered(lv: Dictionary, stele: Dictionary) -> void:
	if bool(lv.get("is_custom", false)):
		hud.show_seamless_banner(
			"頁",
			"%s · %s" % [LocKit.tr_text("尋得自造隱藏殘頁"), str(stele.get("title", ""))],
			str(stele.get("line", "")),
			4.6
		)
		return
	var cid_sc := int(lv.get("id", 1))
	var st_title := LocLore.get_stele_title(cid_sc, str(stele.get("title", "")))
	var st_line := LocLore.get_stele_line(cid_sc, str(stele.get("line", "")))
	GameState.evaluate_campaign_achievements(CourtyardLevels.get_all_levels())
	hud.show_seamless_banner(
		"頁",
		"%s · %s (%d/%d)" % [LocKit.tr_text("尋得隱藏殘頁"), st_title, GameState.get_secrets_count(), GameState.TOTAL_CHAPTERS],
		st_line,
		4.8
	)


func _on_achievement_unlocked(ach: Dictionary) -> void:
	if _mode == "playing" and hud != null and hud.visible and not hud.is_banner_active():
		var aid := str(ach.get("id", ""))
		var at := LocKit.get_achievement_text(aid, "title", str(ach.get("title", "")))
		var ad := LocKit.get_achievement_text(aid, "desc", str(ach.get("desc", "")))
		hud.show_seamless_banner(
			str(ach.get("seal", "印")),
			"%s · %s" % [LocKit.tr_text("獲得文境印鑑"), at],
			ad,
			3.8
		)


func show_summit_epilogue(total_actions: int) -> void:
	world.interactive = false
	world.set_overview_preview(false)
	world.set_summit_epilogue_camera(true)
	if SoundScape != null and SoundScape.has_method("play_summit_chord"):
		SoundScape.play_summit_chord()
	if world.has_method("trigger_summit_celebration"):
		world.call("trigger_summit_celebration")
	var final_sr_ms := 0
	if _speedrun_active and _speedrun_elapsed_ms > 0:
		final_sr_ms = _speedrun_elapsed_ms
		_speedrun_active = false
		GameState.record_speedrun_clear(final_sr_ms)
		if hud.has_method("set_speedrun_display"):
			hud.call("set_speedrun_display", false, 0)
	GameState.unlock_achievement("summit_ascend")
	GameState.evaluate_campaign_achievements(CourtyardLevels.get_all_levels())
	var masters := GameState.get_master_count(CourtyardLevels.get_all_levels())
	if final_sr_ms > 0 and hud.has_method("set_epilogue_speedrun_ms"):
		hud.call("set_epilogue_speedrun_ms", final_sr_ms)
	hud.show_epilogue(total_actions, masters)


func _on_stay_on_summit() -> void:
	hud.hide_epilogue()
	world.set_summit_epilogue_camera(false)
	world.set_side_pan(0.0, false, 1.0)
	world.interactive = true


func _on_challenge_non_master() -> void:
	var target_cid := GameState.get_first_non_master_chapter(CourtyardLevels.get_all_levels())
	start_chapter(target_cid)


## 動態載入除錯截圖巡航模組（與正式發布匯出完全解耦，匯出時可安全排除 scripts/debug/*）
func _launch_capture_tour(out_dir: String, method_name: String) -> void:
	var script_path := "res://scripts/debug/capture_tour.gd"
	if not ResourceLoader.exists(script_path):
		push_warning("CaptureTour script excluded from build: " + script_path)
		return
	var ct: Variant = load(script_path)
	if ct != null and ct.has_method(method_name):
		await ct.call(method_name, self, out_dir)


static func _resolve_key(kev: InputEventKey) -> Key:
	if kev.physical_keycode != KEY_NONE:
		return kev.physical_keycode
	return kev.keycode


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed:
			GameState.set_input_device_gamepad(false)
			if not kev.echo:
				var kc := _resolve_key(kev)
				if kc == KEY_F11 or (kc == KEY_ENTER and kev.alt_pressed):
					if _exporting_card_lock or (forge_ui != null and forge_ui.is_exporting_card()):
						get_viewport().set_input_as_handled()
						return
					GameState.cycle_display_mode_hotkey()
					get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		GameState.set_input_device_gamepad(true)
	elif event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > 0.38:
		GameState.set_input_device_gamepad(true)


func _process(delta: float) -> void:
	_time_sec += delta
	if world != null and hud != null:
		world.banner_active = hud.is_banner_active()
	if _mode == "playing" and _speedrun_active and world != null and world.interactive and not hud.is_modal_open():
		if not GameState.speedrun_timer_enabled:
			_speedrun_active = false
			if hud != null and hud.has_method("set_speedrun_display"):
				hud.call("set_speedrun_display", false, 0)
		else:
			_speedrun_elapsed_ms += int(round(delta * 1000.0))
			if hud != null and hud.has_method("set_speedrun_display"):
				hud.call("set_speedrun_display", true, _speedrun_elapsed_ms)
	if _mode == "title":
		_poll_gamepad_menu_stick(delta)
	sync_sky_and_atmosphere(false)


## 手把左類比搖桿選單導覽（支援多手把裝置 ID，附防連觸冷卻，釋放立即歸零）
func _poll_gamepad_menu_stick(delta: float) -> void:
	if _exporting_card_lock or (forge_ui != null and forge_ui.is_exporting_card()):
		return
	if _stick_cd > 0.0:
		_stick_cd = maxf(0.0, _stick_cd - delta)
	var ay := 0.0
	var ax := 0.0
	var pads := Input.get_connected_joypads()
	if pads.is_empty():
		ay = Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
		ax = Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	else:
		for jid in pads:
			var j_ay := Input.get_joy_axis(jid, JOY_AXIS_LEFT_Y)
			var j_ax := Input.get_joy_axis(jid, JOY_AXIS_LEFT_X)
			if absf(j_ay) + absf(j_ax) > absf(ay) + absf(ax):
				ay = j_ay
				ax = j_ax
	if absf(ay) < 0.25 and absf(ax) < 0.25:
		_stick_cd = 0.0
		return
	if _stick_cd > 0.0:
		return
	if absf(ay) >= 0.58 and absf(ay) >= absf(ax):
		if title_ui.handle_menu_key(KEY_DOWN if ay > 0.0 else KEY_UP):
			_stick_cd = 0.22
	elif absf(ax) >= 0.58:
		if title_ui.handle_menu_key(KEY_RIGHT if ax > 0.0 else KEY_LEFT):
			_stick_cd = 0.22


func _unhandled_input(event: InputEvent) -> void:
	if _exporting_card_lock or (forge_ui != null and forge_ui.is_exporting_card()):
		get_viewport().set_input_as_handled()
		return
	if _mode == "title":
		if event is InputEventKey:
			var kev := event as InputEventKey
			if kev.pressed and not kev.echo and title_ui.handle_menu_key(_resolve_key(kev)):
				get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton:
			var jev := event as InputEventJoypadButton
			if jev.pressed:
				var handled := false
				match jev.button_index:
					JOY_BUTTON_DPAD_UP:
						handled = title_ui.handle_menu_key(KEY_UP)
					JOY_BUTTON_DPAD_DOWN:
						handled = title_ui.handle_menu_key(KEY_DOWN)
					JOY_BUTTON_DPAD_LEFT:
						handled = title_ui.handle_menu_key(KEY_LEFT)
					JOY_BUTTON_DPAD_RIGHT:
						handled = title_ui.handle_menu_key(KEY_RIGHT)
					JOY_BUTTON_A:
						handled = title_ui.handle_menu_key(KEY_ENTER)
					JOY_BUTTON_B, JOY_BUTTON_START:
						handled = title_ui.handle_menu_key(KEY_ESCAPE)
					JOY_BUTTON_LEFT_SHOULDER:
						if not (title_ui.has_method("has_text_focus") and bool(title_ui.call("has_text_focus"))):
							handled = title_ui.cycle_drawer_tab(-1)
					JOY_BUTTON_RIGHT_SHOULDER:
						if not (title_ui.has_method("has_text_focus") and bool(title_ui.call("has_text_focus"))):
							handled = title_ui.cycle_drawer_tab(1)
				if handled:
					get_viewport().set_input_as_handled()
		return

	if _mode == "forge_edit":
		if event is InputEventKey:
			var kev_f := event as InputEventKey
			if kev_f.pressed and not kev_f.echo and forge_ui.handle_key(_resolve_key(kev_f), kev_f.ctrl_pressed):
				get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton:
			var jev_f := event as InputEventJoypadButton
			if jev_f.pressed:
				var f_key: Key = KEY_NONE
				match jev_f.button_index:
					JOY_BUTTON_B, JOY_BUTTON_START:
						f_key = KEY_ESCAPE
					JOY_BUTTON_Y:
						f_key = KEY_P
					JOY_BUTTON_X:
						f_key = KEY_F5
				if f_key != KEY_NONE and forge_ui.handle_key(f_key, false):
					get_viewport().set_input_as_handled()
		return

	if _mode == "forge_play" and forge_ui.is_result_open():
		if event is InputEventKey:
			var kev_r := event as InputEventKey
			if kev_r.pressed and not kev_r.echo and forge_ui.handle_key(_resolve_key(kev_r), kev_r.ctrl_pressed):
				get_viewport().set_input_as_handled()
		elif event is InputEventJoypadButton:
			var jev_r := event as InputEventJoypadButton
			if jev_r.pressed:
				var mapped_k: Key = KEY_NONE
				match jev_r.button_index:
					JOY_BUTTON_A:
						mapped_k = KEY_ENTER
					JOY_BUTTON_B, JOY_BUTTON_START:
						mapped_k = KEY_ESCAPE
					JOY_BUTTON_X:
						mapped_k = KEY_C
					JOY_BUTTON_Y:
						mapped_k = KEY_E
				if mapped_k != KEY_NONE and forge_ui.handle_key(mapped_k, false):
					get_viewport().set_input_as_handled()
		return

	if hud.is_modal_open():
		if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
			var kc := _resolve_key(event as InputEventKey)
			if kc == KEY_W or kc == KEY_UP:
				_on_stay_on_summit()
				get_viewport().set_input_as_handled()
				return
			if kc == KEY_C and hud.is_challenge_button_visible():
				_on_challenge_non_master()
				get_viewport().set_input_as_handled()
				return
			if kc == KEY_ENTER or kc == KEY_KP_ENTER:
				hud.handle_overlay_confirm()
				get_viewport().set_input_as_handled()
				return
		elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
			var jb := (event as InputEventJoypadButton).button_index
			if jb == JOY_BUTTON_X:
				_on_stay_on_summit()
				get_viewport().set_input_as_handled()
				return
			if jb == JOY_BUTTON_Y and hud.is_challenge_button_visible():
				_on_challenge_non_master()
				get_viewport().set_input_as_handled()
				return
			if jb == JOY_BUTTON_A:
				hud.handle_overlay_confirm()
				get_viewport().set_input_as_handled()
				return
			if jb == JOY_BUTTON_B or jb == JOY_BUTTON_START:
				_pause_to_drawer()
				get_viewport().set_input_as_handled()
				return
		if event.is_action_pressed("act_primary"):
			hud.handle_overlay_confirm()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("act_menu"):
			if _mode == "forge_play":
				hud.handle_overlay_confirm()
			else:
				_pause_to_drawer()
			get_viewport().set_input_as_handled()
		return

	if event is InputEventKey:
		var kev_p := event as InputEventKey
		if kev_p.pressed and not kev_p.echo:
			var kc_p := _resolve_key(kev_p)
			if (kc_p == KEY_Z and kev_p.ctrl_pressed and kev_p.shift_pressed) or (kc_p == KEY_Y and kev_p.ctrl_pressed):
				world.trigger_redo()
				get_viewport().set_input_as_handled()
				return

	if event.is_action_pressed("act_primary"):
		world.trigger_primary_action()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("act_secondary"):
		world.trigger_secondary_action()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("act_undo"):
		world.trigger_undo()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("act_redo"):
		world.trigger_redo()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("act_reset"):
		world.reset_active_chapter()
		if _mode == "forge_play":
			forge_ui.on_playtest_reset()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("act_hint"):
		if _mode != "forge_play":
			hud.toggle_hint()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("act_menu"):
		if hud.has_method("is_hint_open") and bool(hud.call("is_hint_open")):
			hud.call("hide_hint")
		else:
			_on_hud_menu_requested()
		get_viewport().set_input_as_handled()
