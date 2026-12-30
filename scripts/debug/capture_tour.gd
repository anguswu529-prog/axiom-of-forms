class_name CaptureTour
extends RefCounted
## 除錯專用 v15「拓撲重塑、跨機制終章與裏謎題」8 幀實機巡航模組（僅於 Debug 建置執行，絕不寫回使用者真實存檔）


static func run(main_ctrl: Node, raw_out_dir: String) -> void:
	if not OS.is_debug_build():
		return
	var out_dir := raw_out_dir.strip_edges()
	if out_dir == "":
		return
	var err := DirAccess.make_dir_recursive_absolute(out_dir)
	if err != OK:
		push_error("CaptureTour: 無法建立輸出目錄 %s (err=%d)" % [out_dir, err])
		main_ctrl.get_tree().quit(1)
		return

	var world: CourtyardWorld = main_ctrl.get("world")
	var hud: GameplayHUD = main_ctrl.get("hud")
	var title_ui: TitleAndChaptersUI = main_ctrl.get("title_ui")
	var tree: SceneTree = main_ctrl.get_tree()
	var vp: Viewport = main_ctrl.get_viewport()

	var orig_font_scale := GameState.font_scale
	var orig_completed := GameState.completed.duplicate(true)
	var orig_secrets := GameState.secrets_found.duplicate(true)
	var orig_hint_mode := GameState.rule_hint_mode
	var orig_gamepad := GameState.use_gamepad_prompts
	var orig_par := GameState.show_par_challenge

	GameState.rule_hint_mode = "quiet"
	GameState.use_gamepad_prompts = false
	GameState.show_par_challenge = false
	GameState.secrets_found = {}
	GameState.settings_changed.emit()
	GameState.input_device_changed.emit(false)

	# 1. 第壹章：立體 3D 玉座圓規曲尺＋東隅霧海懸浮發光「隱藏殘頁墨碑」召喚探索
	main_ctrl.call("start_chapter", 1)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("01_ch1_3d_artifacts_secret_stele_v15.png"))

	# 2. 第貳章：階梯式浮空觀星台（打破四方白板）＋開局 1 秒無字前庭發現（玉樞即時融開南暖陶牆入口）＋東北角殘頁墨碑
	main_ctrl.call("start_chapter", 2)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("02_ch2_stepped_observatory_forecourt_v15.png"))

	# 3. 第參章：徹底拆除泳池白框之「無框羽化月海・斷岸孤嶼」＋東南水心隱藏殘頁墨碑
	main_ctrl.call("start_chapter", 3)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("03_ch3_frameless_mirror_sea_v15.png"))

	# 4. 第肆章：建築級青銅星儀圓樞與玉雕日晷太極石璽（徹底告別平面剪貼圖示）＋西北無隅隱藏殘頁
	main_ctrl.call("start_chapter", 4)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("04_ch4_sculpted_fulcrum_sundial_v15.png"))

	# 5. 第捌章：雙子雲壑浮島（中央 72px 真實雲霧峽谷＋懸空琉璃對稱金軸＋深墨真身 vs 暖金分影＋東崖隱藏殘頁）
	main_ctrl.call("start_chapter", 8)
	var lv8 := world.get_chapter_level(8)
	var st8 := world.get_chapter_state(8)
	st8["split_active"] = true
	st8["player_pos"] = Vector2(236, 332)
	st8["facing"] = Vector2(0, -1)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(236, 332), lv8)
	world.wstate["facing"] = Vector2(0, -1)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("sync_sky_and_atmosphere")
	hud.update_state(lv8, st8, "")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("05_ch8_twin_cloud_chasm_islands_v15.png"))

	# 6. 第拾章：三機制合流神解實景（觀鏡凸台左右並排安放圓規與曲尺不互穿＋按 Q 切橫天鏡 45° 跨空鏡映破雙壁並於北壇合璧！）
	main_ctrl.call("start_chapter", 10)
	var lv10 := world.get_chapter_level(10)
	var st10 := world.get_chapter_state(10)
	SpatialRules.find_artifact(st10, "gui")["pos"] = Vector2(446, 380)
	SpatialRules.find_artifact(st10, "ju")["pos"] = Vector2(514, 380)
	st10["ju_rotated"] = true
	st10["player_pos"] = Vector2(480, 310)
	st10["facing"] = Vector2(0, -1)
	SpatialRulesExt.refresh_goal_ext(lv10, st10)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(480, 310), lv10)
	world.wstate["facing"] = Vector2(0, -1)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	hud.update_state(lv10, st10, "")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("06_ch10_celestial_mirror_synthesis_v15.png"))

	# 7. 隱藏殘頁尋獲慶祝橫幅實景（第壹章北岸東擴踏入霧海摘得「初境《方外》」，HUD 狀態完全同步且場內無多餘浮標！）
	GameState.secrets_found = {"1": true, "3": true, "10": true}
	main_ctrl.call("start_chapter", 1)
	var lv1 := world.get_chapter_level(1)
	var st1 := world.get_chapter_state(1)
	SpatialRules.find_artifact(st1, "ju")["pos"] = Vector2(672, 114)
	st1["ju_rotated"] = true
	st1["q_uses"] = 1
	st1["carry_uses"] = 2
	st1["player_pos"] = Vector2(784, 124)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(784, 124), lv1)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.update_state(lv1, st1, "")
	hud.show_seamless_banner("頁", "尋得隱藏殘頁・初境《方外》（3／10）", "圓規畫不出心之所向，走出線外才看見雲海。", 4.8)
	world.banner_active = true
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 24)
	await _snap(vp, out_dir.path_join("07_secret_stele_discovery_v15.png"))
	world.banner_active = false

	# 8. 章節地圖顯示「已通此境｜◆ 隱藏殘頁已收錄」探索收藏狀態＋左欄焦點與右側即時預覽 100% 同步（第參章無框鏡海）
	GameState.completed = {"1": {"best_actions": 8}, "2": {"best_actions": 4}, "3": {"best_actions": 6}}
	main_ctrl.call("enter_title_screen")
	title_ui.show_chapters()
	title_ui.focus_chapter_row(3)
	title_ui.snap_transitions_now()
	world.focus_chapter(3, false, false, true, 0)
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("08_chapters_map_secrets_v15.png"))

	GameState.font_scale = orig_font_scale
	GameState.completed = orig_completed
	GameState.secrets_found = orig_secrets
	GameState.rule_hint_mode = orig_hint_mode
	GameState.use_gamepad_prompts = orig_gamepad
	GameState.show_par_challenge = orig_par
	GameState.settings_changed.emit()
	GameState.input_device_changed.emit(orig_gamepad)
	tree.quit(0)


static func _wait_frames(tree: SceneTree, n: int) -> void:
	for _i in range(n):
		await tree.process_frame


static func _snap(vp: Viewport, path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.save_png(path)


static func _find_builtin_entry(builtins: Array[Dictionary], target_id: String) -> Dictionary:
	for e in builtins:
		if str(e.get("id", "")) == target_id:
			return e
	return builtins[0] if not builtins.is_empty() else {}


## v16「文境造景・Axiom Forge」專屬 6 幀實機巡航（零污染真實書架與存檔）
static func run_forge_tour(main_ctrl: Node, raw_out_dir: String) -> void:
	if not OS.is_debug_build():
		return
	var out_dir := raw_out_dir.strip_edges()
	if out_dir == "":
		return
	var err := DirAccess.make_dir_recursive_absolute(out_dir)
	if err != OK:
		main_ctrl.get_tree().quit(1)
		return

	var world: CourtyardWorld = main_ctrl.get("world")
	var hud: GameplayHUD = main_ctrl.get("hud")
	var title_ui: TitleAndChaptersUI = main_ctrl.get("title_ui")
	var forge_ui: ForgeEditorUI = main_ctrl.get("forge_ui")
	var tree: SceneTree = main_ctrl.get_tree()
	var vp: Viewport = main_ctrl.get_viewport()
	var builtins := ForgeLibrary.get_builtin_entries()
	var e_mirror := _find_builtin_entry(builtins, "official_twin_mirror_gallery")
	var e_yy := _find_builtin_entry(builtins, "official_yinyang_carve")

	# 1. 首頁開局直接顯示「文境造景」入口
	main_ctrl.call("enter_title_screen")
	title_ui.snap_transitions_now()
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("01_title_direct_forge_entry_v16.png"))

	# 2. 主選單「文境造景」工坊書架分頁＋右側《雙鏡迴廊》即時 2.5D 預覽
	title_ui.show_forge()
	title_ui.snap_transitions_now()
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("02_forge_library_drawer_v16.png"))

	# 3. 所見即所得編輯器：《雙軸鏡廊》（三合天鏡分組工具欄＋格線＋選取物件即時資訊＋縮放握把）
	main_ctrl.call("open_forge_editor", e_mirror["blueprint"])
	forge_ui.get_controller().sel = {"cat": "floors", "idx": 1, "kind": "rect"}
	forge_ui.call("_refresh_selection_readout")
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("03_forge_editor_grand_synthesis_v16.png"))

	# 4. 所見即所得編輯器切換至「水落石出」（驗證全十法動態工具欄＋未自證鎖定態＋即時 GLSL 水鏡著色器！）
	var tide_bp := ForgeSchema.create_starter_blueprint("tide_stones")
	main_ctrl.call("open_forge_editor", tide_bp)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("04_forge_editor_tide_stones_v16.png"))

	# 5. 工坊實機挑戰試玩：《玄關鑿門》（有無相生十字庭院＋輕透嵐霧試玩條＋無 H 提示、Esc 動態顯示「回工坊」！）
	main_ctrl.call("start_forge_playtest", e_yy)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 8)
	await _snap(vp, out_dir.path_join("05_forge_playtest_timer_v16.png"))

	# 6. 挑戰通關結算宣紙浮卡（背景 HUD、試玩條與場內浮標完全淨空，且乾跑絕不寫入真實工坊書架！）
	forge_ui.set("_playtest_elapsed_ms", 14200)
	forge_ui.on_custom_level_cleared(6, true, false)
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("06_forge_clear_verified_modal_v16.png"))

	tree.quit(0)


## v17.0 & v17.1 商業化全量升級 8 幀實機巡航（零寫入磁碟、完整還原記憶體狀態）
static func run_v17_tour(main_ctrl: Node, raw_out_dir: String) -> void:
	if not OS.is_debug_build():
		return
	var out_dir := raw_out_dir.strip_edges()
	if out_dir == "":
		return
	var err := DirAccess.make_dir_recursive_absolute(out_dir)
	if err != OK:
		push_error("CaptureTour v17: 無法建立輸出目錄 %s (err=%d)" % [out_dir, err])
		main_ctrl.get_tree().quit(1)
		return

	var world: CourtyardWorld = main_ctrl.get("world")
	var hud: GameplayHUD = main_ctrl.get("hud")
	var title_ui: TitleAndChaptersUI = main_ctrl.get("title_ui")
	var forge_ui: ForgeEditorUI = main_ctrl.get("forge_ui")
	var tree: SceneTree = main_ctrl.get_tree()
	var vp: Viewport = main_ctrl.get_viewport()
	var builtins := ForgeLibrary.get_builtin_entries()
	var e_mirror := _find_builtin_entry(builtins, "official_twin_mirror_gallery")

	# 備份全部記憶體狀態（絕不寫盤）
	var orig_completed := GameState.completed.duplicate(true)
	var orig_secrets := GameState.secrets_found.duplicate(true)
	var orig_achs := GameState.achievements.duplicate(true)
	var orig_speed_ms := GameState.best_speedrun_ms
	var orig_speed_on := GameState.speedrun_timer_enabled
	var orig_par := GameState.show_par_challenge
	var orig_guides := GameState.show_field_guides
	var orig_cvd := GameState.colorblind_marks
	var orig_rm := GameState.reduce_motion
	var orig_gp := GameState.use_gamepad_prompts
	var orig_br := ForgeLibrary._builtin_records.duplicate(true)

	# 準備 10/10 全收錄＋12/12 印鑑＋10/10 宗師試煉（含青出於藍）記憶體態以檢視完整商業介面
	GameState.use_gamepad_prompts = false
	GameState.show_par_challenge = true
	GameState.speedrun_timer_enabled = true
	GameState.best_speedrun_ms = 248600
	GameState.completed = {}
	GameState.secrets_found = {}
	for i in range(1, GameState.TOTAL_CHAPTERS + 1):
		GameState.completed[str(i)] = {"best_actions": 3}
		GameState.secrets_found[str(i)] = true
	GameState.achievements = {}
	for adef in GameState.ACHIEVEMENT_DEFS:
		GameState.achievements[str(adef["id"])] = true

	ForgeLibrary._builtin_records = {}
	for be in builtins:
		var bid := str(be["id"])
		var bbp: Dictionary = be["blueprint"]
		ForgeLibrary._builtin_records[bid] = {
			"player_best_actions": maxi(1, int(bbp["author_actions"]) - 1),
			"player_best_time_ms": maxi(1000, int(bbp["author_time_ms"]) - 2400),
			"player_secret_found": true,
		}

	# 1. 原地暫停續玩抽屜（局內第肆境按 Esc 彈出暫停條＋保留右方實景）
	main_ctrl.call("start_chapter", 4)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("_pause_to_drawer")
	title_ui.snap_transitions_now()
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("01_pause_resume_drawer_v17.png"))

	# 2. 商業化遊戲設定頁（顯示模式、雙軌音量、減低動態、色覺輔助、法則導引、速通計時）
	title_ui.show_settings()
	title_ui.snap_transitions_now()
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("02_commercial_settings_v17.png"))

	# 3. 典籍圖鑑（原典殘頁＋10/10 師長回信，並額外擷取 3b 十二印鑑牆子分頁！）
	title_ui.show_compendium()
	title_ui.set_compendium_subtab("scrolls")
	title_ui.snap_transitions_now()
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("03_compendium_secrets_achievements_v17.png"))

	title_ui.set_compendium_subtab("seals")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("03b_compendium_twelve_seals_v17.png"))
	title_ui.set_compendium_subtab("scrolls")

	# 4. 雲頂終章 10/10 真結局恩師手書儀式（純視覺演出，絕不寫盤！含速通紀錄、製作名單與金色落霞慶祝光瀑）
	main_ctrl.call("resume_paused_play")
	main_ctrl.call("start_chapter", 10)
	world.interactive = false
	world.set_summit_epilogue_camera(true)
	world.trigger_summit_celebration()
	hud.set_epilogue_speedrun_ms(248600)
	hud.show_epilogue(54, 10)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 12)
	await _snap(vp, out_dir.path_join("04_summit_true_ending_ceremony_v17.png"))
	hud.hide_epilogue()
	world.set_summit_epilogue_camera(false)

	# 5. 工坊書架 v17.1（四類篩選＋十法宗師試煉 10／10＋青出於藍金章＋名片與改編按鈕）
	main_ctrl.call("enter_title_screen")
	title_ui.show_forge()
	title_ui.snap_transitions_now()
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("05_forge_ten_trials_shelf_v17.png"))

	# 6. 工坊編輯器 v17.1（5 項元資料欄位＋配額計數＋復原／重做＋四角縮放握把＋即時法則預覽疊層！）
	main_ctrl.call("open_forge_editor", e_mirror["blueprint"])
	forge_ui.get_controller().sel = {"cat": "floors", "idx": 2, "kind": "rect"}
	forge_ui.set("_preview_q_overlay", true)
	forge_ui.call("_refresh_selection_readout")
	forge_ui.call("_refresh_history_buttons")
	if forge_ui.get("_btn_q_prev") != null:
		UiStyleKit.apply_seal_chip_state(forge_ui.get("_btn_q_prev") as Button, true)
		(forge_ui.get("_btn_q_prev") as Button).text = "法則預覽：開"
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("06_forge_editor_v17_law_preview.png"))

	# 7. 工坊通關結算浮卡 v17.1（青出於藍＋複製分享碼／匯出卷軸名片／改編此境／再戰／回書架，乾跑絕不寫盤）
	main_ctrl.call("start_forge_playtest", e_mirror)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 4)
	forge_ui.set("_playtest_elapsed_ms", 11800)
	forge_ui.on_custom_level_cleared(4, true, false)
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("07_forge_result_modal_remix_card_v17.png"))

	# 8. 實機離屏匯出 960×640 宣紙燙金「卷軸名片 PNG」（無 UI 遮蔽全幅庭院＋楷書題款＋印鑑＋親證基準＋AXF1）
	forge_ui.hide_forge()
	hud.visible = false
	title_ui.visible = false
	world.suppress_inworld_prompts = true
	var lv_card := ForgeSchema.compile_to_level(e_mirror["blueprint"] as Dictionary)
	world.focus_custom_level(lv_card, false, false, true, false)
	world.set_side_pan(0.0, true, 1.0)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 4)
	await RenderingServer.frame_post_draw
	var card_res := await ForgeCardExporter.export_scroll_card(main_ctrl, vp, e_mirror["blueprint"] as Dictionary, out_dir.path_join("08_exported_scroll_card_v17.png"), false)
	if not bool(card_res.get("ok", false)):
		push_error("CaptureTour v17: Scroll card export failed: %s" % str(card_res.get("msg", "")))

	# 完整還原記憶體狀態（絕不寫回使用者真實存檔）
	world.suppress_inworld_prompts = false
	GameState.completed = orig_completed
	GameState.secrets_found = orig_secrets
	GameState.achievements = orig_achs
	GameState.best_speedrun_ms = orig_speed_ms
	GameState.speedrun_timer_enabled = orig_speed_on
	GameState.show_par_challenge = orig_par
	GameState.show_field_guides = orig_guides
	GameState.colorblind_marks = orig_cvd
	GameState.reduce_motion = orig_rm
	GameState.use_gamepad_prompts = orig_gp
	ForgeLibrary._builtin_records = orig_br
	tree.quit(0)


## v18.0「硬核淬鍊・雙面法則與裏十境」9 幀實機 GPU 截圖巡航（零寫入磁碟、完整還原記憶體狀態）
static func run_v18_tour(main_ctrl: Node, raw_out_dir: String) -> void:
	if not OS.is_debug_build():
		return
	var out_dir := raw_out_dir.strip_edges()
	if out_dir == "":
		return
	var err := DirAccess.make_dir_recursive_absolute(out_dir)
	if err != OK:
		push_error("CaptureTour v18: 無法建立輸出目錄 %s (err=%d)" % [out_dir, err])
		main_ctrl.get_tree().quit(1)
		return

	var world: CourtyardWorld = main_ctrl.get("world")
	var hud: GameplayHUD = main_ctrl.get("hud")
	var title_ui: TitleAndChaptersUI = main_ctrl.get("title_ui")
	var tree: SceneTree = main_ctrl.get_tree()
	var vp: Viewport = main_ctrl.get_viewport()

	var orig_font_scale := GameState.font_scale
	var orig_completed := GameState.completed.duplicate(true)
	var orig_secrets := GameState.secrets_found.duplicate(true)
	var orig_hint_mode := GameState.rule_hint_mode
	var orig_gamepad := GameState.use_gamepad_prompts
	var orig_par := GameState.show_par_challenge

	GameState.font_scale = 1.0
	GameState.rule_hint_mode = "explicit"
	GameState.use_gamepad_prompts = false
	GameState.show_par_challenge = true
	GameState.settings_changed.emit()
	GameState.input_device_changed.emit(false)

	# 1. 第壹章硬核版：四島幾何＋實石執器＋45° 斜菱渡海
	main_ctrl.call("start_chapter", 1)
	var lv1 := world.get_chapter_level(1)
	var st1 := world.get_chapter_state(1)
	SpatialRules.find_artifact(st1, "gui")["pos"] = Vector2(680, 426)
	SpatialRules.find_artifact(st1, "ju")["pos"] = Vector2(680, 354)
	st1["ju_rotated"] = true
	st1["carry_uses"] = 3
	st1["q_uses"] = 1
	st1["player_pos"] = Vector2(680, 344)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(680, 344), lv1)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.update_state(lv1, st1, "")
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("01_ch1_hardcore_fangyuan.png"))

	# 2. 第參章硬核版：單枚花影石＋鏡阻墨柱虛影
	main_ctrl.call("start_chapter", 3)
	var lv3 := world.get_chapter_level(3)
	var st3 := world.get_chapter_state(3)
	st3["mirror_axis"] = "vertical"
	SpatialRules.find_artifact(st3, "flower_a")["pos"] = Vector2(422, 144)
	st3["player_pos"] = Vector2(368, 144)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(368, 144), lv3)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.update_state(lv3, st3, "")
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("02_ch3_mirror_ink_pillars.png"))

	# 3. 第伍章硬核版：曜光浮橋＋西斜單葉高角切北山門而不熄橋
	main_ctrl.call("start_chapter", 5)
	var lv5 := world.get_chapter_level(5)
	var st5 := world.get_chapter_state(5)
	st5["sun_side"] = "west"
	SpatialRules.find_artifact(st5, "leaf_a")["pos"] = Vector2(246, 286)
	st5["player_pos"] = Vector2(436, 250)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(436, 250), lv5)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.update_state(lv5, st5, "")
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("03_ch5_sun_bridges_double_edge.png"))

	# 4. 第捌章硬核版：雙身連動內門＋禁攜鼎合一四幕協奏
	main_ctrl.call("start_chapter", 8)
	var lv8 := world.get_chapter_level(8)
	var st8 := world.get_chapter_state(8)
	SpatialRules.find_artifact(st8, "censer_w")["pos"] = Vector2(210, 206)
	st8["carrying_id"] = "censer_e"
	st8["carry_uses"] = 3
	st8["q_uses"] = 4
	st8["split_active"] = true
	st8["player_pos"] = Vector2(750, 268)
	st8["echo_pos"] = SpatialRulesExt.compute_echo_pos(Vector2(750, 268))
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(750, 268), lv8)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.update_state(lv8, st8, "")
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("04_ch8_inner_gates_split.png"))

	# 5. 第玖章硬核版：阻星石屏＋東絕嶼星樞＋星樞光閘＋歸途留環
	main_ctrl.call("start_chapter", 9)
	var lv9 := world.get_chapter_level(9)
	var st9 := world.get_chapter_state(9)
	st9["has_sun"] = true
	st9["portal_sun"] = Vector2(562, 314)
	st9["has_moon"] = true
	st9["portal_moon"] = Vector2(726, 314)
	st9["player_pos"] = Vector2(562, 314)
	world.wstate["player_pos"] = SpatialRules.to_global(Vector2(562, 314), lv9)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.update_state(lv9, st9, "")
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("05_ch9_star_blockers_switch.png"))

	# 6. 第拾章硬核版：無劇透素石觀鏡台＋南翼互鎖解封＋橫天鏡合璧
	main_ctrl.call("start_chapter", 10)
	var lv10 := world.get_chapter_level(10)
	var st10 := world.get_chapter_state(10)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	hud.update_state(lv10, st10, "")
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("06_ch10_spoiler_free_synthesis.png"))

	# 7. 雲頂飛簷重閣終局視覺演出（雙層重簷＋六朱柱＋十星紋流光＋環繞金頁）
	GameState.completed = {}
	GameState.secrets_found = {}
	for i in range(1, 11):
		GameState.completed[str(i)] = {"best_actions": 8}
		GameState.secrets_found[str(i)] = true
	world.interactive = false
	world.set_summit_epilogue_camera(true)
	world.trigger_summit_celebration()
	hud.show_epilogue(99, 10)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 14)
	await _snap(vp, out_dir.path_join("07_summit_flying_eaves_pavilion.png"))
	hud.hide_epilogue()
	world.set_summit_epilogue_camera(false)

	# 8. 章節書卷雙軌直達入口：切換至「裏十境・宗師試煉（0／10）」＋右側 2.5D 即時預覽
	main_ctrl.call("enter_title_screen")
	title_ui.show_chapters()
	title_ui.set_chapters_subtab("trials")
	title_ui.snap_transitions_now()
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("08_chapters_drawer_20_levels_trials.png"))

	# 9. 三階漸進提示卡 @ 1.12x 字級＋Y 重做快捷鈕：驗證與右側十境微星軸零重疊（G2-6）
	GameState.font_scale = 1.12
	GameState.settings_changed.emit()
	main_ctrl.call("start_chapter", 4)
	world.snap_visuals_now()
	hud.snap_hud_now(true)
	hud.set_undo_depth(3)
	hud.set_redo_depth(1)
	hud.toggle_hint()
	hud.toggle_hint()
	hud.toggle_hint()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("09_hint_overlay_112x_no_overlap.png"))

	GameState.font_scale = orig_font_scale
	GameState.completed = orig_completed
	GameState.secrets_found = orig_secrets
	GameState.rule_hint_mode = orig_hint_mode
	GameState.use_gamepad_prompts = orig_gamepad
	GameState.show_par_challenge = orig_par
	GameState.settings_changed.emit()
	GameState.input_device_changed.emit(orig_gamepad)
	tree.quit(0)


## v2.2 商業化實機驗收巡航：英文介面零殘留＋第二幕雙法則庭院實機截圖
static func run_v22_tour(main_ctrl: Node, raw_out_dir: String) -> void:
	if not OS.is_debug_build():
		return
	var out_dir := raw_out_dir.strip_edges()
	if out_dir == "":
		return
	if DirAccess.make_dir_recursive_absolute(out_dir) != OK:
		main_ctrl.get_tree().quit(1)
		return
	var world: CourtyardWorld = main_ctrl.get("world")
	var hud: GameplayHUD = main_ctrl.get("hud")
	var title_ui: TitleAndChaptersUI = main_ctrl.get("title_ui")
	var tree: SceneTree = main_ctrl.get_tree()
	var vp: Viewport = main_ctrl.get_viewport()
	var orig_loc := GameState.locale
	var orig_hint := GameState.rule_hint_mode

	# 1. English Title Screen
	GameState.locale = "en"
	LocKit.set_locale("en")
	GameState.rule_hint_mode = "explicit"
	GameState.settings_changed.emit()
	main_ctrl.call("enter_title_screen")
	title_ui.snap_transitions_now()
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("01_en_title.png"))

	# 2. English Chapters Drawer (20 Realms)
	title_ui.show_chapters()
	title_ui.snap_transitions_now()
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("02_en_chapters_drawer.png"))

	# 3. English Ch11 Dual-Law HUD (Fang-Yuan x Well-Walls)
	main_ctrl.call("start_chapter", 11)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("03_en_ch11_dual_law_hud.png"))

	# 4. Traditional Chinese Ch15 Dual-Law (Leaf-Blind x Mirror-Leaf)
	GameState.locale = "zh_TW"
	LocKit.set_locale("zh_TW")
	GameState.settings_changed.emit()
	main_ctrl.call("start_chapter", 15)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("04_zh_ch15_mirror_leaf.png"))

	# 5. Japanese Locale Title & Settings verification (zero tofu glyphs)
	GameState.locale = "ja"
	LocKit.set_locale("ja")
	GameState.settings_changed.emit()
	main_ctrl.call("enter_title_screen")
	title_ui.show_settings()
	title_ui.snap_transitions_now()
	world.set_side_pan(272.0, true, 0.67)
	world.snap_visuals_now()
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("05_ja_settings_drawer.png"))

	# 6. Japanese Locale Ch20 Finale (Apex of All Forms)
	main_ctrl.call("start_chapter", 20)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("06_ja_ch20_finale.png"))

	# 7. v2.3 Ch02 Start: verify [Q] 展闊 & [Space] overhead prompts visible immediately at south start in quiet mode
	GameState.locale = "zh_TW"
	LocKit.set_locale("zh_TW")
	GameState.rule_hint_mode = "quiet"
	GameState.settings_changed.emit()
	main_ctrl.call("start_chapter", 2)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("07_zh_ch02_q_prompt.png"))

	# 8. v3.0 Act II Ch17 Rotating Turntable Sanctuary (90-deg CW Stone Disc + [Q] prompt)
	main_ctrl.call("start_chapter", 17)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("08_zh_ch17_turntable.png"))

	# 9. v3.0 Act III Ch30 Grandmaster Finale in English (Turntable + Celestial Mirror + Dual Artifacts)
	GameState.locale = "en"
	LocKit.set_locale("en")
	GameState.rule_hint_mode = "explicit"
	GameState.settings_changed.emit()
	main_ctrl.call("start_chapter", 30)
	world.snap_visuals_now()
	hud.snap_hud_now(false)
	main_ctrl.call("sync_sky_and_atmosphere")
	await _wait_frames(tree, 6)
	await _snap(vp, out_dir.path_join("09_en_ch30_grandmaster.png"))

	GameState.locale = orig_loc
	LocKit.set_locale(orig_loc)
	GameState.rule_hint_mode = orig_hint
	GameState.settings_changed.emit()
	tree.quit(0)
