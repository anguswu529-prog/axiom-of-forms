class_name CourtyardWorld
extends Node2D
## 十境無縫滑動串流世界：由北向南正確畫家順序、無穿模十座連境雲橋、全場 3D 建築與四向行者 Y 軸深度排序、離境資源與多章水鏡著色器動態釋放

signal active_chapter_changed(level: Dictionary, state: Dictionary)
signal state_updated(level: Dictionary, state: Dictionary, status_msg: String)
signal chapter_cleared_seamless(level: Dictionary, actions: int)
signal custom_level_cleared(level: Dictionary, actions: int, secret_found: bool)
signal secret_stele_discovered(level: Dictionary, stele: Dictionary)
signal summit_zone_changed(in_summit: bool)
signal summit_reached(total_actions: int)
signal summit_stele_inspected

const MOVE_SPEED := 222.0
const MAX_UNDO_STEPS := 500
const DIAG_RELEASE_BUFFER_SEC := 0.065

var streamer: ChapterStreamer = ChapterStreamer.new()
var wstate: Dictionary = {}
var interactive: bool = true
var banner_active: bool = false
var custom_mode: bool = false
var forge_edit_mode: bool = false
var suppress_inworld_prompts: bool = false

var _time_sec: float = 0.0
var _walk_phase: float = 0.0
var _trail: Array[Vector2] = []
var _motes: Array[Dictionary] = []
var _petals: Array[Dictionary] = []
var _footprints: Array[Dictionary] = []
var _step_accum: float = 0.0
var _step_side: float = 1.0

# 每章獨立「退墨悔步（Z）」與「重做（Y／Ctrl+Y）」輕量狀態堆疊（至多 500 步）及 65ms 斜向釋放緩衝
var _undo_stacks: Dictionary = {}
var _redo_stacks: Dictionary = {}
var _chapter_undo_used: Dictionary = {}
var _frame_probe: Dictionary = {}
var _probe_dirty: bool = true
var _diag_face_cache: Vector2 = Vector2.ZERO
var _diag_grace_t: float = 0.0

# 平滑連續鏡頭、平滑行者轉向與全十境 Q 法則動態插值
var _cam_center: Vector2 = Vector2(480.0, 280.0)
var _vis_facing: Vector2 = Vector2(0.0, 1.0)
var _vis_side_pan_x: float = 0.0
var _target_side_pan_x: float = 0.0
var _vis_scale: float = 1.0
var _target_scale: float = 1.0
var _vis_well_r: float = 156.0
var _vis_wu_blend: float = 0.0
var _vis_ju_rot: float = 0.0
var _vis_tide_blend: float = 0.0
var _vis_sun_t: float = 0.0
var _vis_curve_sign: float = 1.0
var _vis_split_alpha: float = 0.0
var _vis_blend_dirty: bool = true
var _tgt_well_r: float = 156.0
var _tgt_wu_blend: float = 0.0
var _tgt_ju_rot: float = 0.0
var _tgt_tide_blend: float = 0.0
var _tgt_sun_t: float = 0.0
var _tgt_curve_sign: float = 1.0
var _tgt_split_alpha: float = 0.0
var _y_items_buf: Array[Dictionary] = []
var _unite_t: float = 1.0
var _unite_from: Vector2 = Vector2.ZERO
var _unite_to: Vector2 = Vector2.ZERO
var _warp_t: float = 1.0
var _warp_from: Vector2 = Vector2.ZERO
var _warp_to: Vector2 = Vector2.ZERO

# 純視覺微物理回饋：霧緣漣漪、操作光環、受阻紅金導引、悔步青墨波、拾起飛軌、安放回彈與境成開橋進度
var _edge_ripple_t: float = 1.0
var _edge_ripple_pos: Vector2 = Vector2.ZERO
var _action_pulse_t: float = 1.0
var _action_pulse_pos: Vector2 = Vector2.ZERO
var _q_wave_t: float = 1.0
var _q_wave_pos: Vector2 = Vector2.ZERO
var _fail_pulse_t: float = 1.0
var _fail_pulse_pos: Vector2 = Vector2.ZERO
var _fail_hint_pos: Vector2 = Vector2.ZERO
var _has_fail_hint: bool = false
var _cam_shake_t: float = 1.0
var _undo_wave_t: float = 1.0
var _undo_wave_pos: Vector2 = Vector2.ZERO
var _pickup_fly_t: float = 1.0
var _pickup_from: Vector2 = Vector2.ZERO
var _pickup_id: String = ""
var _drop_bounce_t: float = 1.0
var _drop_bounce_pos: Vector2 = Vector2.ZERO
var _tt_anim_t: float = 1.0
var _tt_anim_cid: int = -1
var _mono_slide_t: float = 1.0
var _mono_slide_cid: int = -1
var _mono_slide_id: String = ""
var _mono_slide_from: Vector2 = Vector2.ZERO
var _mono_slide_to: Vector2 = Vector2.ZERO
var _bridge_reveal: Dictionary = {} # cid (int) -> float [0..1]
var _in_summit_zone: bool = false

# v13 純視覺打擊感（頓幀／阻尼彈衝／環境粒子噴散）、長按連退、全景俯瞰、雲頂結局與 v14 生命力演出
var _hitstop_timer: float = 0.0
var _cam_kick: Vector2 = Vector2.ZERO
var _fx_burst: Array[Dictionary] = []
var _birds: Array[Dictionary] = []
var _scatter_pages: Array[Dictionary] = []
var _opening_t: float = 1.0
var _celebration_t: float = 1.0
var _last_snapped_pos: Vector2 = Vector2(-9999.0, -9999.0)
var _undo_hold_t: float = 0.0
var _undo_rep_t: float = 0.0
var _overview_active: bool = false
var _overview_preview: bool = false
var _summit_epilogue_cam: bool = false

# 含水域章節（第參章水鏡、第柒章潮汐碧川）實時 GLSL 水域子節點池（隨滑動視窗按需掛載與即時釋放）
var _water_nodes: Dictionary = {}
var _bridge_by_from: Dictionary = {}
var _static_prop_cache: Dictionary = {} # cid -> {"trees_on_g": Array[bool], "stele_on_g": bool}
var _idle_redraw_accum: float = 0.0


func _ready() -> void:
	InputSetup.ensure_actions()
	for br in CourtyardLevels.get_seamless_bridges():
		_bridge_by_from[int(br["from_chapter"])] = br
	streamer.chapter_loaded.connect(_on_chapter_loaded)
	streamer.chapter_unloaded.connect(_on_chapter_unloaded)
	GameState.progress_reset.connect(_on_game_progress_reset)
	streamer.reset_streamer(1, 0)

	var lv1 := streamer.get_active_level()
	wstate = {
		"player_pos": SpatialRules.to_global(lv1["start_pos"] as Vector2, lv1),
		"facing": Vector2(0.0, -1.0),
		"active_chapter": 1,
		"chapters": streamer.resident_states,
		"cleared_map": streamer.cleared_flags,
		"bridge_unlocked_map": streamer.preserved_bridges,
		"summit_reached": false,
		"total_actions": 0,
	}
	_vis_facing = Vector2(0.0, -1.0)
	_setup_ambient_particles()
	_sync_camera_target(true)


func _on_chapter_loaded(cid: int, lv: Dictionary) -> void:
	_vis_blend_dirty = true
	if lv.has("water_rect"):
		_mount_water_shader(cid, lv)


func _on_chapter_unloaded(cid: int) -> void:
	if _water_nodes.has(cid):
		_free_water_shader(cid)
	_undo_stacks.erase(cid)
	_redo_stacks.erase(cid)


func has_water_nodes_for(cid: int) -> bool:
	if not _water_nodes.has(cid):
		return false
	var entry: Dictionary = _water_nodes[cid]
	var wr: ColorRect = entry.get("rect", null)
	return wr != null and is_instance_valid(wr)


func _on_game_progress_reset() -> void:
	_undo_stacks.clear()
	_redo_stacks.clear()
	_chapter_undo_used.clear()
	_bridge_reveal.clear()
	_in_summit_zone = false
	_summit_epilogue_cam = false
	_frame_probe = {}
	_probe_dirty = true
	_diag_grace_t = 0.0
	custom_mode = false
	forge_edit_mode = false
	streamer.reset_streamer(1, 0)
	var lv1 := streamer.get_active_level()
	wstate["active_chapter"] = 1
	wstate["chapters"] = streamer.resident_states
	wstate["cleared_map"] = streamer.cleared_flags
	wstate["bridge_unlocked_map"] = streamer.preserved_bridges
	wstate["summit_reached"] = false
	wstate["total_actions"] = 0
	_reset_avatar_at(lv1, streamer.get_active_state(), Vector2(0.0, 1.0))
	_sync_visual_params_now()
	_sync_camera_target(true)
	_update_water_children_transform()
	summit_zone_changed.emit(false)
	queue_redraw()


func _refresh_frame_probe_now() -> void:
	var gp: Vector2 = wstate.get("player_pos", Vector2.ZERO)
	_frame_probe = WorldPromptResolver.compute_frame_probe(
		get_active_level(),
		get_active_state(),
		gp,
		wstate.get("facing", Vector2(0.0, -1.0)),
		interactive and not _in_summit_zone
	)
	_probe_dirty = false


func _emit_state_updated(lv: Dictionary, st: Dictionary, msg: String) -> void:
	_vis_blend_dirty = true
	_refresh_frame_probe_now()
	state_updated.emit(lv, st, msg)


func was_undo_used_in_chapter(cid: int = -1) -> bool:
	var target := cid if cid > 0 else int(wstate.get("active_chapter", 1))
	return bool(_chapter_undo_used.get(target, false))


func get_frame_probe() -> Dictionary:
	if _probe_dirty or _frame_probe.is_empty():
		_refresh_frame_probe_now()
	return _frame_probe


func mark_probe_dirty() -> void:
	_probe_dirty = true


func _mount_water_shader(cid: int, lv: Dictionary) -> void:
	if has_water_nodes_for(cid):
		return
	var sh := load("res://shaders/mirror_water.gdshader") as Shader
	var mat := ShaderMaterial.new()
	mat.shader = sh
	var pal: Dictionary = lv["palette"]
	mat.set_shader_parameter("water_top", pal["water_top"])
	mat.set_shader_parameter("water_deep", pal["water_deep"])
	mat.set_shader_parameter("show_axis_glow", 1.0 if str(lv["mode"]) == "mirror_moon" else 0.0)

	var wrect := ColorRect.new()
	wrect.z_index = -1
	wrect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrect.material = mat
	var wr: Rect2 = lv["water_rect"]
	wrect.position = Vector2(wr.position.x, wr.position.y + float(lv["base_y"]))
	wrect.size = wr.size
	add_child(wrect)

	_water_nodes[cid] = {
		"rect": wrect,
		"mat": mat,
	}


func _free_water_shader(cid: int) -> void:
	if not _water_nodes.has(cid):
		return
	var entry: Dictionary = _water_nodes[cid]
	var wrect: ColorRect = entry.get("rect", null)
	if wrect != null and is_instance_valid(wrect):
		wrect.queue_free()
	_water_nodes.erase(cid)


func _setup_ambient_particles() -> void:
	for i in range(18):
		_motes.append({
			"x": fmod(0.06 + float(i) * 0.163, 0.88) + 0.06,
			"y": fmod(0.09 + float(i) * 0.223, 0.82) + 0.08,
			"r": 1.4 + fmod(float(i) * 0.43, 1.5),
			"spd": 0.007 + fmod(float(i) * 0.0026, 0.010),
			"ph": float(i) * 1.19,
		})
	for i in range(12):
		_petals.append({
			"x": fmod(0.09 + float(i) * 0.197, 0.88) + 0.05,
			"y": fmod(0.05 + float(i) * 0.271, 0.90) + 0.03,
			"vx": 0.011 + fmod(float(i) * 0.004, 0.010),
			"vy": 0.012 + fmod(float(i) * 0.005, 0.012),
			"ph": float(i) * 1.73,
			"sz": 2.4 + fmod(float(i) * 0.65, 1.8),
		})
	# 三隻遠天掠過之水墨飛鳥（低調卻瞬間賦予雲海生命力）
	for i in range(3):
		_birds.append({
			"x": 0.14 + float(i) * 0.31,
			"y": 0.12 + float(i) * 0.09,
			"vx": 0.016 + float(i) * 0.005,
			"ph": float(i) * 2.1,
			"sz": 7.5 - float(i) * 1.2,
		})


## 首度啟程 3.4 秒無字吹散書頁演出：暖金書頁自手邊隨風飛向北方雲海，賦予明確情緒鉤子（按任意鍵即順暢接手）
func start_opening_cutscene() -> void:
	_opening_t = 0.0
	_scatter_pages.clear()
	var gp: Vector2 = wstate.get("player_pos", Vector2(480.0, 444.0))
	for i in range(9):
		var ang := -PI * 0.5 + (float(i) - 4.0) * 0.20
		var spd := 92.0 + fmod(float(i) * 31.7, 75.0)
		_scatter_pages.append({
			"pos": gp + Vector2((float(i) - 4.0) * 5.0, -14.0),
			"vel": Vector2(cos(ang) * spd * 0.72, sin(ang) * spd - 45.0),
			"rot": float(i) * 0.52,
			"vrot": 1.6 if (i % 2 == 0) else -1.8,
			"delay": float(i) * 0.08,
			"life": 3.0,
			"max_life": 3.0,
		})
	if SoundScape != null:
		SoundScape.play_opening_pages()


func get_celebration_glow() -> float:
	if _celebration_t >= 1.0:
		return 0.0
	return sin(_celebration_t * PI) * 0.90


func trigger_summit_celebration() -> void:
	_celebration_t = 0.0
	var c := CourtyardLevels.SUMMIT_GOAL_POS
	_spawn_fx_burst(c, Color("#FFF4C2"), Color("#E6B85C"), 28)
	_spawn_fx_burst(c + Vector2(-90.0, -32.0), Color("#F0B8A8"), Color("#FFF4CE"), 14)
	_spawn_fx_burst(c + Vector2(90.0, -32.0), Color("#D4E9E2"), Color("#E6B85C"), 14)


func _reset_avatar_at(lv: Dictionary, cst: Dictionary, init_face: Vector2) -> void:
	var start_g := SpatialRules.to_global(lv["start_pos"] as Vector2, lv)
	wstate["player_pos"] = start_g
	wstate["facing"] = init_face
	_vis_facing = init_face.normalized() if init_face.length_squared() > 0.001 else Vector2(0.0, -1.0)
	_diag_grace_t = 0.0
	_diag_face_cache = Vector2.ZERO
	cst["player_pos"] = lv["start_pos"]
	cst["facing"] = init_face
	_walk_phase = 0.0
	_footprints.clear()
	_step_accum = 0.0
	_trail.clear()
	for _i in range(7):
		_trail.append(start_g)


func _trigger_chapter_clear_ceremony(cid: int, lv: Dictionary) -> void:
	_bridge_reveal[cid] = 0.0
	_celebration_t = 0.0
	var pal_c: Dictionary = lv["palette"]
	var goal_g := (lv["goal_pos"] as Vector2) + Vector2(0.0, float(lv["base_y"]))
	_spawn_fx_burst(goal_g, pal_c["gold"], pal_c.get("foliage_b", Color("#F0B8A8")), 26)
	_spawn_fx_burst(wstate["player_pos"] as Vector2, Color("#FFF4CE"), pal_c["gold"], 14)
	if SoundScape != null:
		SoundScape.play_clear_ceremony()


func get_active_level() -> Dictionary:
	return streamer.get_active_level()


func get_active_state() -> Dictionary:
	return streamer.get_active_state()


func get_chapter_level(cid: int) -> Dictionary:
	return streamer.get_level_if_loaded(cid)


func get_chapter_state(cid: int) -> Dictionary:
	return streamer.get_state_if_loaded(cid)


func set_side_pan(px: float, instant: bool = false, scale_override: float = -1.0) -> void:
	_target_side_pan_x = px
	if scale_override > 0.0:
		_target_scale = scale_override
	else:
		_target_scale = 0.68 if absf(px) > 10.0 else 1.0
	if instant:
		_vis_side_pan_x = px
		_vis_scale = _target_scale


## 啟動／聚焦指定章節：stream_radius=0 僅供標題／選關預覽；遊玩模式一律以 stream_radius=1 預載 [前, 現, 後]
func focus_chapter(chapter_id: int, is_interactive: bool = true, reset_this_chapter: bool = false, instant_cam: bool = true, stream_radius: int = -1) -> void:
	custom_mode = false
	forge_edit_mode = false
	var cid := clampi(chapter_id, 1, GameState.TOTAL_CHAPTERS)
	var radius := stream_radius if stream_radius >= 0 else (1 if is_interactive else 0)
	var was_in_summit := _in_summit_zone

	# 清除 >= cid 之殘留通關／開橋快取與雲頂紀錄，杜絕速通跳關與二周目終章失效（G1-1）
	streamer.clear_progress_from(cid)
	for i in range(1, GameState.TOTAL_CHAPTERS + 1):
		if GameState.is_chapter_cleared(i) and i < cid:
			streamer.mark_cleared(i)
		elif i >= cid:
			_undo_stacks.erase(i)
			_redo_stacks.erase(i)
			_chapter_undo_used.erase(i)

	streamer.update_window(cid, radius)
	if reset_this_chapter:
		streamer.reload_chapter_clean(cid, false)
		_undo_stacks.erase(cid)
		_redo_stacks.erase(cid)
		_chapter_undo_used.erase(cid)

	wstate["active_chapter"] = cid
	wstate["chapters"] = streamer.resident_states
	wstate["cleared_map"] = streamer.cleared_flags
	wstate["bridge_unlocked_map"] = streamer.preserved_bridges
	wstate["summit_reached"] = false
	wstate["total_actions"] = 0

	var lv := streamer.get_active_level()
	_static_prop_cache.erase(cid)
	var cst := streamer.get_active_state()
	var init_face := Vector2(0.0, 1.0) if (not is_interactive and radius == 0) else Vector2(0.0, -1.0)
	_reset_avatar_at(lv, cst, init_face)

	interactive = is_interactive
	_in_summit_zone = false
	_summit_epilogue_cam = false
	_overview_preview = false
	_overview_active = false
	_diag_grace_t = 0.0
	_probe_dirty = true
	if was_in_summit:
		summit_zone_changed.emit(false)
	_sync_visual_params_now()
	_sync_camera_target(instant_cam)
	_update_water_children_transform()
	if SoundScape != null:
		SoundScape.set_environment_context(is_interactive, lv.has("water_rect"))
	active_chapter_changed.emit(lv, cst)
	_emit_state_updated(lv, cst, "")
	queue_redraw()


## 載入自訂工坊關卡（支援同法則就地更新，免除編輯拖曳期間重複重建水域著色器！）
func focus_custom_level(lv: Dictionary, is_interactive: bool = false, is_editing: bool = false, instant_cam: bool = true, preserve_water_if_same_mode: bool = false) -> void:
	custom_mode = true
	forge_edit_mode = is_editing
	streamer.load_custom_level(lv, preserve_water_if_same_mode)
	var cid := int(lv.get("id", ForgeSchema.CUSTOM_CHAPTER_ID))
	_undo_stacks.erase(cid)
	_redo_stacks.erase(cid)
	_chapter_undo_used.erase(cid)
	_diag_grace_t = 0.0
	_probe_dirty = true

	wstate["active_chapter"] = cid
	wstate["chapters"] = streamer.resident_states
	wstate["cleared_map"] = streamer.cleared_flags
	wstate["bridge_unlocked_map"] = streamer.preserved_bridges
	wstate["total_actions"] = 0

	_static_prop_cache.erase(cid)
	var cst := streamer.get_active_state()
	cst["custom_secret_found"] = false
	var init_face := Vector2(0.0, 1.0) if not is_interactive else Vector2(0.0, -1.0)
	_reset_avatar_at(lv, cst, init_face)

	interactive = is_interactive
	_in_summit_zone = false
	_summit_epilogue_cam = false
	_overview_preview = false
	_overview_active = false
	_tt_anim_t = 1.0
	_mono_slide_t = 1.0
	_sync_visual_params_now()
	_sync_camera_target(instant_cam)
	_update_water_children_transform()
	if SoundScape != null:
		SoundScape.set_environment_context(is_interactive, lv.has("water_rect"))
	active_chapter_changed.emit(lv, cst)
	_emit_state_updated(lv, cst, "")
	queue_redraw()


## 編輯器座標轉換：螢幕像素 <-> 庭院局部世界座標 (0..960, 0..560)
func screen_to_world_local(screen_pos: Vector2) -> Vector2:
	var off := _get_world_origin()
	var sc := maxf(0.1, _vis_scale)
	return (screen_pos - off) / sc


func world_local_to_screen(local_pos: Vector2) -> Vector2:
	return _get_world_origin() + local_pos * _vis_scale


## 安全復位本境：清空器物與步數並回到起點，若本章曾通關則維持北門連境雲橋開啟不誤鎖！
func reset_active_chapter() -> void:
	if custom_mode:
		var cid_c := ForgeSchema.CUSTOM_CHAPTER_ID
		streamer.reload_chapter_clean(cid_c, false)
		_undo_stacks.erase(cid_c)
		_redo_stacks.erase(cid_c)
		_chapter_undo_used.erase(cid_c)
		_diag_grace_t = 0.0
		_probe_dirty = true
		wstate["chapters"] = streamer.resident_states
		var lv_c := streamer.get_active_level()
		var cst_c := streamer.get_active_state()
		cst_c["custom_secret_found"] = false
		_reset_avatar_at(lv_c, cst_c, Vector2(0.0, -1.0))
		if not forge_edit_mode:
			interactive = true
		_sync_visual_params_now()
		_update_water_children_transform()
		_emit_state_updated(lv_c, cst_c, "已重設本自訂庭院至起點。")
		queue_redraw()
		return
	var cid := clampi(int(wstate.get("active_chapter", 1)), 1, GameState.TOTAL_CHAPTERS)
	if PlaytestTelemetry != null:
		PlaytestTelemetry.record_reset(cid)
	var keep_bridge := streamer.is_bridge_unlocked(cid)
	streamer.reload_chapter_clean(cid, keep_bridge)
	_undo_stacks.erase(cid)
	_redo_stacks.erase(cid)
	_chapter_undo_used.erase(cid)
	_diag_grace_t = 0.0
	_probe_dirty = true
	if _in_summit_zone:
		_in_summit_zone = false
		_summit_epilogue_cam = false
		summit_zone_changed.emit(false)
	wstate["chapters"] = streamer.resident_states
	wstate["cleared_map"] = streamer.cleared_flags
	wstate["bridge_unlocked_map"] = streamer.preserved_bridges

	var lv := streamer.get_active_level()
	_static_prop_cache.erase(cid)
	var cst := streamer.get_active_state()
	_tt_anim_t = 1.0
	_mono_slide_t = 1.0
	_reset_avatar_at(lv, cst, Vector2(0.0, -1.0))
	_sync_visual_params_now()
	_sync_camera_target(false)
	_update_water_children_transform()
	var msg := "已復位本境器物與站位（北門雲橋仍維持開啟）。" if keep_bridge else "已復位本境至初始格局。"
	_emit_state_updated(lv, cst, msg)
	queue_redraw()


func _find_visual_state_for_modes(modes: Array[String]) -> Dictionary:
	var act_lv := get_active_level()
	if not act_lv.is_empty() and str(act_lv.get("mode", "")) in modes:
		return get_active_state()
	for lv_r in streamer.get_resident_levels_array():
		if str(lv_r.get("mode", "")) in modes:
			var st_r := streamer.get_state_if_loaded(int(lv_r["id"]))
			if not st_r.is_empty():
				return st_r
	return {}


func _refresh_visual_targets() -> void:
	_vis_blend_dirty = false
	if custom_mode:
		var lv_c := get_active_level()
		var st_c := get_active_state()
		var m_c := str(lv_c.get("mode", ""))
		_tgt_ju_rot = PI * 0.25 if bool(st_c.get("ju_rotated", false)) else 0.0
		_tgt_well_r = SpatialRules.get_well_radius(st_c) if m_c == "well_sky" else 156.0
		_tgt_wu_blend = 1.0 if str(st_c.get("polarity", "you")) == "wu" else 0.0
		_tgt_sun_t = 1.0 if str(st_c.get("sun_side", "east")) == "west" else 0.0
		_tgt_curve_sign = float(st_c.get("curve_sign", 1.0))
		_tgt_tide_blend = 1.0 if bool(st_c.get("tide_low", false)) else 0.0
		_tgt_split_alpha = 1.0 if bool(st_c.get("split_active", false)) else 0.0
		return
	var act_cid := int(wstate.get("active_chapter", 1))
	var ids := streamer.get_resident_ids()
	# 單次遍歷常駐章節（優先採用當前啟動境域），徹底消滅每幀 7 次陣列配置與線性掃描
	var seen_fy := false
	var seen_ws := false
	var seen_yy := false
	var seen_lb := false
	var seen_wp := false
	var seen_ts := false
	var seen_su := false
	for pass_idx in range(2):
		for cid in ids:
			if (pass_idx == 0 and cid != act_cid) or (pass_idx == 1 and cid == act_cid):
				continue
			var lv := streamer.get_level_if_loaded(cid)
			if lv.is_empty():
				continue
			var st := streamer.get_state_if_loaded(cid)
			if st.is_empty():
				continue
			match str(lv.get("mode", "")):
				"fang_yuan", "grand_synthesis":
					if not seen_fy:
						_tgt_ju_rot = PI * 0.25 if bool(st.get("ju_rotated", false)) else 0.0
						seen_fy = true
				"well_sky":
					if not seen_ws:
						_tgt_well_r = SpatialRules.get_well_radius(st)
						seen_ws = true
				"yin_yang":
					if not seen_yy:
						_tgt_wu_blend = 1.0 if str(st.get("polarity", "you")) == "wu" else 0.0
						seen_yy = true
				"leaf_blind":
					if not seen_lb:
						_tgt_sun_t = 1.0 if str(st.get("sun_side", "east")) == "west" else 0.0
						seen_lb = true
				"winding_path":
					if not seen_wp:
						_tgt_curve_sign = float(st.get("curve_sign", 1.0))
						seen_wp = true
				"tide_stones":
					if not seen_ts:
						_tgt_tide_blend = 1.0 if bool(st.get("tide_low", false)) else 0.0
						seen_ts = true
				"split_unite":
					if not seen_su:
						_tgt_split_alpha = 1.0 if bool(st.get("split_active", false)) else 0.0
						seen_su = true


func _sync_visual_params_now() -> void:
	_refresh_visual_targets()
	_vis_ju_rot = _tgt_ju_rot
	_vis_well_r = _tgt_well_r
	_vis_wu_blend = _tgt_wu_blend
	_vis_sun_t = _tgt_sun_t
	_vis_curve_sign = _tgt_curve_sign
	_vis_tide_blend = _tgt_tide_blend
	_vis_split_alpha = _tgt_split_alpha


## 立即貼齊所有鏡頭與動態空間插值（供轉場或自動化截圖零拖影定位）
func snap_visuals_now() -> void:
	_vis_side_pan_x = _target_side_pan_x
	_vis_scale = _get_desired_scale()
	_cam_center = _compute_desired_cam_center()
	_sync_visual_params_now()
	_unite_t = 1.0
	_warp_t = 1.0
	_fail_pulse_t = 1.0
	_cam_shake_t = 1.0
	_cam_kick = Vector2.ZERO
	_hitstop_timer = 0.0
	_undo_wave_t = 1.0
	_pickup_fly_t = 1.0
	_drop_bounce_t = 1.0
	_tt_anim_t = 1.0
	_mono_slide_t = 1.0
	_opening_t = 1.0
	_celebration_t = 1.0
	_scatter_pages.clear()
	var snap_face: Vector2 = wstate.get("facing", Vector2(0.0, -1.0))
	_vis_facing = snap_face.normalized() if snap_face.length_squared() > 0.001 else Vector2(0.0, -1.0)
	_diag_grace_t = 0.0
	_diag_face_cache = Vector2.ZERO
	_probe_dirty = true
	_refresh_frame_probe_now()
	_update_water_children_transform()
	queue_redraw()


func set_overview_preview(enabled: bool) -> void:
	_overview_preview = enabled
	_overview_active = enabled
	queue_redraw()


func toggle_overview_preview() -> void:
	set_overview_preview(not _overview_preview)


func set_summit_epilogue_camera(enabled: bool) -> void:
	_summit_epilogue_cam = enabled
	queue_redraw()


func _get_desired_scale() -> float:
	if _overview_active:
		return 0.62
	if _summit_epilogue_cam:
		return 0.86
	var base_sc := _target_scale
	if _opening_t < 1.0:
		var e_op := 1.0 - pow(1.0 - _opening_t, 3.0)
		base_sc = lerpf(0.76, base_sc, e_op)
	elif _celebration_t < 1.0:
		base_sc *= 1.0 - 0.055 * sin(_celebration_t * PI)
	return base_sc


func _spawn_fx_burst(pos: Vector2, col_a: Color, col_b: Color, count: int = 16) -> void:
	for i in range(count):
		var ang := (float(i) / float(maxi(1, count))) * TAU + fmod(float(i) * 0.618, 0.35)
		var spd := 54.0 + fmod(float(i) * 37.3, 76.0)
		var life := 0.44 + fmod(float(i) * 0.13, 0.28)
		_fx_burst.append({
			"pos": pos + Vector2(cos(ang), sin(ang)) * 6.0,
			"vel": Vector2(cos(ang) * spd, sin(ang) * spd - 14.0),
			"col": col_a if (i % 2 == 0) else col_b,
			"r": 2.0 + fmod(float(i) * 0.71, 2.2),
			"life": life,
			"max_life": life,
		})
	while _fx_burst.size() > 72:
		_fx_burst.remove_at(0)


func _push_undo_snapshot(cid: int, st: Dictionary, clear_redo: bool = true) -> void:
	if not _undo_stacks.has(cid):
		_undo_stacks[cid] = []
	var stack: Array = _undo_stacks[cid]
	stack.append({
		"state": SpatialRules.clone_chapter_state(st),
		"global_pos": wstate["player_pos"] as Vector2,
		"facing": wstate["facing"] as Vector2,
		"total_actions": int(wstate.get("total_actions", 0)),
	})
	while stack.size() > MAX_UNDO_STEPS:
		stack.remove_at(0)
	if clear_redo:
		_redo_stacks.erase(cid)


func get_undo_depth(cid: int = -1) -> int:
	var target := cid if cid > 0 else int(wstate.get("active_chapter", 1))
	if not _undo_stacks.has(target):
		return 0
	return (_undo_stacks[target] as Array).size()


func get_redo_depth(cid: int = -1) -> int:
	var target := cid if cid > 0 else int(wstate.get("active_chapter", 1))
	if not _redo_stacks.has(target):
		return 0
	return (_redo_stacks[target] as Array).size()


## 退墨悔步（Z／Backspace／手把 B；長按連續倒帶）：優雅倒帶上一步器物或法則操作，且支援 Y／Ctrl+Y 重做
func trigger_undo() -> bool:
	if not interactive or _in_summit_zone:
		return false
	var cid := int(wstate.get("active_chapter", 1))
	if not _undo_stacks.has(cid) or (_undo_stacks[cid] as Array).is_empty():
		_emit_state_updated(get_active_level(), get_active_state(), "目前無可回溯之操作步驟。")
		return false
	var keep_bridge := streamer.is_bridge_unlocked(cid)
	# 先將當前狀態壓入 Redo 堆疊供重做
	if not _redo_stacks.has(cid):
		_redo_stacks[cid] = []
	var rstack: Array = _redo_stacks[cid]
	rstack.append({
		"state": SpatialRules.clone_chapter_state(get_active_state()),
		"global_pos": wstate["player_pos"] as Vector2,
		"facing": wstate["facing"] as Vector2,
		"total_actions": int(wstate.get("total_actions", 0)),
	})
	while rstack.size() > MAX_UNDO_STEPS:
		rstack.remove_at(0)
	var stack: Array = _undo_stacks[cid]
	var snap: Dictionary = stack.pop_back()
	var restored: Dictionary = snap["state"]
	if keep_bridge:
		restored["bridge_preserved"] = true
	streamer.resident_states[cid] = restored
	if keep_bridge:
		streamer.preserved_bridges[cid] = true
		wstate["bridge_unlocked_map"] = streamer.preserved_bridges
	wstate["chapters"] = streamer.resident_states
	var gp_old: Vector2 = snap["global_pos"]
	wstate["player_pos"] = gp_old
	var f_old: Vector2 = snap["facing"] as Vector2
	wstate["facing"] = f_old
	restored["facing"] = f_old
	_vis_facing = f_old.normalized() if f_old.length_squared() > 0.001 else Vector2(0.0, -1.0)
	_diag_grace_t = 0.0
	_diag_face_cache = Vector2.ZERO
	wstate["total_actions"] = int(snap["total_actions"])
	_trail.clear()
	for _i in range(7):
		_trail.append(gp_old)
	_chapter_undo_used[cid] = true
	if not custom_mode and PlaytestTelemetry != null:
		PlaytestTelemetry.record_undo(cid)
	_undo_wave_pos = gp_old
	_undo_wave_t = 0.0
	_tt_anim_t = 1.0
	_mono_slide_t = 1.0
	_probe_dirty = true
	if SoundScape != null:
		SoundScape.play_undo()
	var rem := stack.size()
	var msg := "退墨回溯一步（尚餘 %d 步可悔；Y 可重做）。" % rem if rem > 0 else "已退墨回溯至本境初始操作前（Y 可重做）。"
	if keep_bridge:
		msg += "（北門雲橋仍維持開啟）"
	_emit_state_updated(get_active_level(), restored, msg)
	queue_redraw()
	return true


## 續墨重做（Y／Ctrl+Y／Ctrl+Shift+Z）：重做剛退墨悔步之操作
func trigger_redo() -> bool:
	if not interactive or _in_summit_zone:
		return false
	var cid := int(wstate.get("active_chapter", 1))
	if not _redo_stacks.has(cid) or (_redo_stacks[cid] as Array).is_empty():
		_emit_state_updated(get_active_level(), get_active_state(), "目前無可重做之操作步驟。")
		return false
	var keep_bridge := streamer.is_bridge_unlocked(cid)
	_push_undo_snapshot(cid, get_active_state(), false)
	var rstack: Array = _redo_stacks[cid]
	var snap: Dictionary = rstack.pop_back()
	var restored: Dictionary = snap["state"]
	if keep_bridge:
		restored["bridge_preserved"] = true
	streamer.resident_states[cid] = restored
	wstate["chapters"] = streamer.resident_states
	var gp_new: Vector2 = snap["global_pos"]
	wstate["player_pos"] = gp_new
	var f_new: Vector2 = snap["facing"] as Vector2
	wstate["facing"] = f_new
	restored["facing"] = f_new
	_vis_facing = f_new.normalized() if f_new.length_squared() > 0.001 else Vector2(0.0, -1.0)
	_diag_grace_t = 0.0
	_diag_face_cache = Vector2.ZERO
	wstate["total_actions"] = int(snap["total_actions"])
	_trail.clear()
	for _i in range(7):
		_trail.append(gp_new)
	_action_pulse_pos = gp_new
	_action_pulse_t = 0.0
	_tt_anim_t = 1.0
	_mono_slide_t = 1.0
	_probe_dirty = true
	if SoundScape != null:
		SoundScape.play_snap_tick()
	var rem_r := rstack.size()
	var msg := "續墨重做一步（尚餘 %d 步可重做）。" % rem_r if rem_r > 0 else "已重做至最新操作進度。"
	_emit_state_updated(get_active_level(), restored, msg)
	queue_redraw()
	return true


func _trigger_fail_feedback(lv: Dictionary, st: Dictionary, res: Dictionary, is_secondary: bool) -> void:
	_fail_pulse_pos = wstate["player_pos"] as Vector2
	_fail_pulse_t = 0.0
	_cam_shake_t = 1.0 if GameState.reduce_motion else 0.0
	_has_fail_hint = false
	var off_y := Vector2(0.0, float(lv["base_y"]))
	var mode: String = str(lv["mode"])
	if res.has("blocked_pos"):
		_fail_hint_pos = (res["blocked_pos"] as Vector2) + off_y
		_has_fail_hint = true
	elif is_secondary and mode == "yin_yang":
		var p_local: Vector2 = SpatialRules.to_local(wstate["player_pos"], lv)
		var best_score := 999999.0
		for th in lv.get("thresholds", []):
			var tc := (th as Rect2).get_center()
			var d := p_local.distance_to(tc)
			# 優先指向當前可直接步行抵達（中點未被高牆阻隔）的鎏金轉樞，避免跨牆誤導！
			var mid_clear := SpatialRules.is_point_walkable(lv, st, p_local.lerp(tc, 0.5))
			var score := d if mid_clear else (d + 1000.0)
			if score < best_score:
				best_score = score
				_fail_hint_pos = tc + off_y
				_has_fail_hint = true
	elif is_secondary and mode == "wormhole_fold":
		var st_p := st.duplicate(false)
		st_p["player_pos"] = SpatialRules.to_local(wstate["player_pos"], lv)
		st_p["facing"] = wstate.get("facing", Vector2(0.0, -1.0))
		var cast := SpatialRulesExt.get_portal_cast_target(lv, st_p)
		_fail_hint_pos = (cast["pos"] as Vector2) + off_y
		_has_fail_hint = true


func trigger_primary_action() -> void:
	if not interactive:
		return
	if _in_summit_zone and not custom_mode:
		if bool(wstate.get("summit_reached", false)):
			var gp_s: Vector2 = wstate.get("player_pos", Vector2.ZERO)
			if gp_s.distance_to(CourtyardLevels.SUMMIT_GOAL_POS) <= 74.0:
				summit_stele_inspected.emit()
		return
	var lv := get_active_level()
	var st := get_active_state()
	var cid: int = int(lv["id"])
	var lp := SpatialRules.to_local(wstate["player_pos"], lv)
	if not (lv["bounds"] as Rect2).has_point(lp):
		_emit_state_updated(lv, st, "正行於連境雲橋之上，繼續向北步入下一境即可。")
		return
	st["player_pos"] = lp
	st["facing"] = wstate["facing"]
	var pre_snap := SpatialRules.clone_chapter_state(st)
	var was_cleared := bool(st.get("cleared", false))
	var res := SpatialRules.perform_primary_action(lv, st)
	if bool(res["ok"]):
		_push_undo_snapshot(cid, pre_snap)
		# 若觸發內凹石台轉角安全微滑，即時同步全域位置
		var new_lp: Vector2 = st["player_pos"]
		if new_lp.distance_to(lp) > 0.25:
			wstate["player_pos"] = SpatialRules.to_global(new_lp, lv)
		wstate["total_actions"] = int(wstate["total_actions"]) + 1
		if not custom_mode and PlaytestTelemetry != null:
			PlaytestTelemetry.record_action(cid)
		_action_pulse_pos = wstate["player_pos"]
		_action_pulse_t = 0.0
		var pal_p: Dictionary = lv["palette"]
		if res.has("picked_pos"):
			_pickup_from = SpatialRules.to_global(res["picked_pos"] as Vector2, lv)
			_pickup_id = str(res.get("picked_id", ""))
			_pickup_fly_t = 0.0
			_spawn_fx_burst(_pickup_from, pal_p["gold"], Color("#4A9B91"), 7)
			if SoundScape != null:
				SoundScape.play_pickup()
		elif res.has("dropped_pos"):
			_drop_bounce_pos = SpatialRules.to_global(res["dropped_pos"] as Vector2, lv)
			_drop_bounce_t = 0.0
			if bool(res.get("pushed", false)):
				var axis_p: String = str(st.get("mirror_axis", "horizontal"))
				var ref_p := SpatialRules.to_global(SpatialRules.reflect_point(res["dropped_pos"] as Vector2, axis_p), lv)
				_mono_slide_cid = cid
				_mono_slide_id = str(res.get("pushed_id", ""))
				_mono_slide_from = res.get("pushed_from", res["dropped_pos"]) as Vector2
				_mono_slide_to = res["dropped_pos"] as Vector2
				_mono_slide_t = 0.0 if not GameState.reduce_motion else 1.0
				_spawn_fx_burst(_drop_bounce_pos, pal_p["gold"], Color("#C9B28A"), 12)
				_spawn_fx_burst(ref_p, Color("#4AA8A0"), pal_p["gold"], 10)
				if not GameState.reduce_motion:
					_hitstop_timer = 0.032
					_cam_kick = (wstate["facing"] as Vector2).normalized() * 2.4
				if SoundScape != null:
					SoundScape.play_monolith_slide()
			else:
				_spawn_fx_burst(_drop_bounce_pos, pal_p["gold"], Color("#4A9B91"), 8)
				if SoundScape != null:
					var rx_d: String = str(lv.get("reaction", ""))
					if rx_d == "weighted_raft":
						SoundScape.play_censer_anchor()
					elif rx_d == "taiji_sun_invert":
						SoundScape.play_taiji_invert()
					elif rx_d == "sun_portal" and SpatialRulesReactions.is_sun_portal_radiating(lv, st):
						SoundScape.play_sun_ignite()
					else:
						SoundScape.play_drop(true)
	else:
		_trigger_fail_feedback(lv, st, res, false)
		if SoundScape != null:
			SoundScape.play_drop(false)
	_emit_state_updated(lv, st, str(res["msg"]))
	if not was_cleared and bool(st.get("cleared", false)):
		_trigger_chapter_clear_ceremony(cid, lv)
		if custom_mode:
			custom_level_cleared.emit(lv, int(st["actions"]), bool(st.get("custom_secret_found", false)))
		else:
			streamer.mark_cleared(cid, int(st["actions"]))
			wstate["bridge_unlocked_map"] = streamer.preserved_bridges
			chapter_cleared_seamless.emit(lv, int(st["actions"]))


func trigger_secondary_action() -> void:
	if not interactive:
		return
	var lv := get_active_level()
	var st := get_active_state()
	var cid: int = int(lv["id"])
	var mode: String = str(lv["mode"])
	var lp := SpatialRules.to_local(wstate["player_pos"], lv)
	if not (lv["bounds"] as Rect2).has_point(lp):
		return
	st["player_pos"] = lp
	st["facing"] = wstate["facing"]
	var pre_snap := SpatialRules.clone_chapter_state(st)
	var prev_tt_rot: int = int(st.get("turntable_rot", 0))
	var old_gp: Vector2 = wstate["player_pos"]
	var was_cleared := bool(st.get("cleared", false))
	var res := SpatialRules.perform_secondary_action(lv, st)
	if bool(res["ok"]):
		_push_undo_snapshot(cid, pre_snap)
		var new_lp: Vector2 = st["player_pos"]
		var shift_d := new_lp.distance_to(lp)
		if shift_d > 0.05:
			var new_gp := SpatialRules.to_global(new_lp, lv)
			if shift_d > 20.0:
				if mode == "split_unite":
					_unite_from = old_gp
					_unite_to = new_gp
					_unite_t = 0.0
				elif mode == "wormhole_fold":
					_warp_from = old_gp
					_warp_to = new_gp
					_warp_t = 0.0
				_trail.clear()
				for _i in range(7):
					_trail.append(new_gp)
			wstate["player_pos"] = new_gp
		wstate["total_actions"] = int(wstate["total_actions"]) + 1
		if not custom_mode and PlaytestTelemetry != null:
			PlaytestTelemetry.record_action(cid)
		_action_pulse_pos = wstate["player_pos"]
		_action_pulse_t = 0.0
		_q_wave_pos = wstate["player_pos"]
		_q_wave_t = 0.0
		# v13 純視覺打擊感（若啟用無障礙「減少動態震動」則跳過頓幀與鏡頭彈衝）
		var pal_q: Dictionary = lv["palette"]
		var kick_v := Vector2(0.0, -2.2)
		var col_a: Color = pal_q["gold"]
		var col_b: Color = pal_q["accent"]
		if mode == "tide_stones":
			kick_v = Vector2(0.0, 2.4 if bool(st.get("tide_low", false)) else -2.4)
			col_a = Color("#D8F1F3")
			col_b = pal_q["gold"]
		elif mode == "leaf_blind":
			kick_v = Vector2(-2.2 if str(st.get("sun_side", "east")) == "west" else 2.2, -1.0)
			col_a = Color("#F8D57A")
			col_b = pal_q["accent"]
		elif mode == "winding_path":
			kick_v = Vector2(float(st.get("curve_sign", 1.0)) * 2.2, -1.0)
			col_a = pal_q.get("path_rim", pal_q["gold"])
			col_b = pal_q["gold"]
		elif mode == "wormhole_fold":
			col_a = pal_q.get("sun_ring", pal_q["gold"])
			col_b = pal_q.get("moon_ring", pal_q["accent"])
		if not GameState.reduce_motion:
			_hitstop_timer = 0.042
			_cam_kick = kick_v
		var tt_rotated := lv.has("turntable") and int(st.get("turntable_rot", 0)) != prev_tt_rot
		if tt_rotated:
			_tt_anim_t = 0.0 if not GameState.reduce_motion else 1.0
			_tt_anim_cid = cid
			var tt_d: Dictionary = lv["turntable"]
			var tt_c := SpatialRules.to_global(tt_d["center"] as Vector2, lv)
			var tt_r := float(tt_d.get("radius", 138.0))
			for k_tt in range(4):
				var ang_tt := float(k_tt) * PI * 0.5 + PI * 0.25
				_spawn_fx_burst(tt_c + Vector2(cos(ang_tt), sin(ang_tt)) * tt_r, pal_q["gold"], Color("#C9B28A"), 5)
			if SoundScape != null:
				SoundScape.play_turntable_stone()
		else:
			_spawn_fx_burst(wstate["player_pos"] as Vector2, col_a, col_b, 16)
			if SoundScape != null:
				SoundScape.play_law_action(mode)
	else:
		_trigger_fail_feedback(lv, st, res, true)
		if SoundScape != null:
			SoundScape.play_drop(false)
	_emit_state_updated(lv, st, str(res["msg"]))
	if not was_cleared and bool(st.get("cleared", false)):
		_trigger_chapter_clear_ceremony(cid, lv)
		if custom_mode:
			custom_level_cleared.emit(lv, int(st["actions"]), bool(st.get("custom_secret_found", false)))
		else:
			streamer.mark_cleared(cid, int(st["actions"]))
			wstate["bridge_unlocked_map"] = streamer.preserved_bridges
			chapter_cleared_seamless.emit(lv, int(st["actions"]))


func get_blended_sky_palette() -> Dictionary:
	if custom_mode:
		var lv_c := get_active_level()
		var tcid := clampi(int(lv_c.get("theme_cid", 10)), 1, GameState.TOTAL_CHAPTERS)
		var pc := CourtyardLevels.get_sky_palette(tcid)
		return {
			"sky_top": pc["sky_top"],
			"sky_mid": pc["sky_mid"],
			"sky_bottom": pc["sky_bottom"],
			"sun_tint": pc["sun_tint"],
			"cam_y": _cam_center.y,
		}
	var max_prog := float(GameState.TOTAL_CHAPTERS) - 0.4
	var progress := clampf((280.0 - _cam_center.y) / CourtyardLevels.CHAPTER_STRIDE_Y, 0.0, max_prog)
	var cid0 := clampi(int(floorf(progress)) + 1, 1, GameState.TOTAL_CHAPTERS)
	var cid1 := clampi(cid0 + 1, 1, GameState.TOTAL_CHAPTERS)
	var frac := clampf(progress - float(cid0 - 1), 0.0, 1.0)
	var p0 := CourtyardLevels.get_sky_palette(cid0)
	var p1 := CourtyardLevels.get_sky_palette(cid1)
	var st_top: Color = (p0["sky_top"] as Color).lerp(p1["sky_top"] as Color, frac)
	var st_mid: Color = (p0["sky_mid"] as Color).lerp(p1["sky_mid"] as Color, frac)
	var st_bot: Color = (p0["sky_bottom"] as Color).lerp(p1["sky_bottom"] as Color, frac)
	var st_sun: Color = (p0["sun_tint"] as Color).lerp(p1["sun_tint"] as Color, frac)
	var summit_start := float(GameState.TOTAL_CHAPTERS) - 0.95
	if progress > summit_start:
		var sf := clampf((progress - summit_start) / 0.55, 0.0, 1.0)
		st_top = st_top.lerp(Color("#C99E8E"), sf * 0.72)
		st_mid = st_mid.lerp(Color("#EED0B7"), sf * 0.72)
		st_bot = st_bot.lerp(Color("#FAF3E6"), sf * 0.80)
		st_sun = st_sun.lerp(Color("#FFF0C9"), sf * 0.85)
	return {
		"sky_top": st_top,
		"sky_mid": st_mid,
		"sky_bottom": st_bot,
		"sun_tint": st_sun,
		"cam_y": _cam_center.y,
	}


func _compute_desired_cam_center() -> Vector2:
	if custom_mode:
		return Vector2(480.0, 280.0)
	var gp: Vector2 = wstate["player_pos"]
	if _summit_epilogue_cam:
		return Vector2(480.0, CourtyardLevels.SUMMIT_GOAL_POS.y - 36.0)
	if _overview_active:
		var lv_ov := get_active_level()
		return Vector2(480.0, float(lv_ov["base_y"]) + 128.0)
	if not interactive:
		var lv := get_active_level()
		return Vector2(480.0, float(lv["base_y"]) + 280.0)
	if gp.y < CourtyardLevels.SUMMIT_RECT.end.y + 120.0:
		return Vector2(480.0, CourtyardLevels.SUMMIT_GOAL_POS.y + 26.0)
	for lv in streamer.get_resident_levels_array():
		var by := float(lv["base_y"])
		if gp.y >= by + 34.0 and gp.y <= by + SpatialRules.WORLD_H - 34.0:
			var mode: String = str(lv.get("mode", ""))
			var cid_l: int = int(lv["id"])
			var lookahead_y := -42.0 if ((gp.y - by) < 185.0 or streamer.is_bridge_unlocked(cid_l)) else 0.0
			# 第參／柒章滿幅寬高湖境將視窗基準微下沉 24px（中心上移），令左上題款與白石池框徹底分離不壓字！
			if mode == "mirror_moon" or mode == "tide_stones":
				var lake_c := Vector2(480.0, by + 256.0 + lookahead_y)
				var clamped_y := clampf(gp.y, by + 220.0, by + 304.0) + lookahead_y
				return lake_c.lerp(Vector2(clampf(gp.x, 380.0, 580.0), clamped_y), 0.20)
			var center := Vector2(480.0, by + 280.0 + lookahead_y)
			return center.lerp(Vector2(clampf(gp.x, 380.0, 580.0), gp.y + lookahead_y), 0.22)
	return Vector2(480.0, gp.y)


func _sync_camera_target(instant: bool) -> void:
	var tgt := _compute_desired_cam_center()
	if instant:
		_cam_center = tgt


func _get_world_origin() -> Vector2:
	var vp := get_viewport_rect().size
	var shake_x := 0.0
	if not GameState.reduce_motion and _cam_shake_t < 1.0:
		shake_x = sin(_cam_shake_t * PI * 4.0) * (1.0 - _cam_shake_t) * 2.5
	var kick := Vector2.ZERO if GameState.reduce_motion else _cam_kick
	var screen_anchor := Vector2(vp.x * 0.5 + _vis_side_pan_x + shake_x + kick.x, vp.y * 0.5 + 8.0 + kick.y)
	return screen_anchor - _cam_center * _vis_scale


func _get_cull_half_h() -> float:
	var vp_h := maxf(720.0, get_viewport_rect().size.y)
	return (vp_h * 0.5) / maxf(0.25, _vis_scale) + 310.0


func _update_water_children_transform() -> void:
	var off := _get_world_origin()
	var cull_h := _get_cull_half_h()
	for cid_key in _water_nodes.keys():
		var cid: int = int(cid_key)
		var entry: Dictionary = _water_nodes[cid]
		var wrect: ColorRect = entry.get("rect", null)
		var mat: ShaderMaterial = entry.get("mat", null)
		if wrect == null or not is_instance_valid(wrect) or mat == null:
			continue
		var lv := streamer.get_level_if_loaded(cid)
		var st := streamer.get_state_if_loaded(cid)
		if lv.is_empty():
			wrect.visible = false
			continue
		var wr: Rect2 = lv["water_rect"]
		var by := float(lv["base_y"])
		var dist_y := absf(_cam_center.y - (by + 280.0))
		var vis := dist_y < cull_h
		wrect.visible = vis
		if vis:
			wrect.position = off + Vector2(wr.position.x, wr.position.y + by) * _vis_scale
			wrect.size = wr.size * _vis_scale
			mat.set_shader_parameter("time_sec", _time_sec)
			var mode: String = str(lv["mode"])
			if mode == "mirror_moon":
				mat.set_shader_parameter("axis_vertical", 1.0 if str(st.get("mirror_axis", "horizontal")) == "vertical" else 0.0)
			else:
				var pal: Dictionary = lv["palette"]
				var wt: Color = (pal["water_top"] as Color).lerp((pal["water_top"] as Color).lightened(0.16), _vis_tide_blend)
				var wd: Color = (pal["water_deep"] as Color).lerp((pal["water_deep"] as Color).lightened(0.18), _vis_tide_blend)
				mat.set_shader_parameter("water_top", wt)
				mat.set_shader_parameter("water_deep", wd)


func _process(delta: float) -> void:
	_time_sec += delta
	var prev_ov := _overview_active
	_overview_active = interactive and not _in_summit_zone and (_overview_preview or Input.is_action_pressed("act_overview") or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT))
	if _overview_active != prev_ov and SoundScape != null and interactive:
		SoundScape.set_bgm_muffle("overview" if _overview_active else "normal")
	if _hitstop_timer > 0.0:
		_hitstop_timer = maxf(0.0, _hitstop_timer - delta)
		_cam_kick = _cam_kick.lerp(Vector2.ZERO, 1.0 - exp(-18.0 * delta))
		_update_water_children_transform()
		queue_redraw()
		return
	var cam_ease := 1.0 - exp(-7.2 * delta)
	_vis_side_pan_x = lerpf(_vis_side_pan_x, _target_side_pan_x, cam_ease)
	_vis_scale = lerpf(_vis_scale, _get_desired_scale(), cam_ease)
	_cam_center = _cam_center.lerp(_compute_desired_cam_center(), 1.0 - exp(-5.6 * delta))
	_cam_kick = _cam_kick.lerp(Vector2.ZERO, 1.0 - exp(-16.0 * delta))

	if _vis_blend_dirty:
		_refresh_visual_targets()
	if absf(_vis_ju_rot - _tgt_ju_rot) > 0.0005:
		_vis_ju_rot = lerpf(_vis_ju_rot, _tgt_ju_rot, 1.0 - exp(-10.0 * delta))
	else:
		_vis_ju_rot = _tgt_ju_rot
	if absf(_vis_well_r - _tgt_well_r) > 0.05:
		_vis_well_r = lerpf(_vis_well_r, _tgt_well_r, 1.0 - exp(-9.0 * delta))
	else:
		_vis_well_r = _tgt_well_r
	if absf(_vis_wu_blend - _tgt_wu_blend) > 0.0005:
		_vis_wu_blend = lerpf(_vis_wu_blend, _tgt_wu_blend, 1.0 - exp(-8.0 * delta))
	else:
		_vis_wu_blend = _tgt_wu_blend
	if absf(_vis_sun_t - _tgt_sun_t) > 0.0005:
		_vis_sun_t = lerpf(_vis_sun_t, _tgt_sun_t, 1.0 - exp(-6.8 * delta))
	else:
		_vis_sun_t = _tgt_sun_t
	if absf(_vis_curve_sign - _tgt_curve_sign) > 0.0005:
		_vis_curve_sign = lerpf(_vis_curve_sign, _tgt_curve_sign, 1.0 - exp(-8.2 * delta))
	else:
		_vis_curve_sign = _tgt_curve_sign
	if absf(_vis_tide_blend - _tgt_tide_blend) > 0.0005:
		_vis_tide_blend = lerpf(_vis_tide_blend, _tgt_tide_blend, 1.0 - exp(-7.5 * delta))
	else:
		_vis_tide_blend = _tgt_tide_blend
	if absf(_vis_split_alpha - _tgt_split_alpha) > 0.0005:
		_vis_split_alpha = lerpf(_vis_split_alpha, _tgt_split_alpha, 1.0 - exp(-9.5 * delta))
	else:
		_vis_split_alpha = _tgt_split_alpha

	if _edge_ripple_t < 1.0:
		_edge_ripple_t = minf(1.0, _edge_ripple_t + delta * 2.6)
	if _action_pulse_t < 1.0:
		_action_pulse_t = minf(1.0, _action_pulse_t + delta * 2.2)
	if _q_wave_t < 1.0:
		_q_wave_t = minf(1.0, _q_wave_t + delta * 1.8)
	if _unite_t < 1.0:
		_unite_t = minf(1.0, _unite_t + delta / 0.42)
	if _warp_t < 1.0:
		_warp_t = minf(1.0, _warp_t + delta / 0.48)
	if _fail_pulse_t < 1.0:
		_fail_pulse_t = minf(1.0, _fail_pulse_t + delta / 1.15)
	if _cam_shake_t < 1.0:
		_cam_shake_t = minf(1.0, _cam_shake_t + delta / 0.22)
	if _undo_wave_t < 1.0:
		_undo_wave_t = minf(1.0, _undo_wave_t + delta / 0.42)
	if _pickup_fly_t < 1.0:
		_pickup_fly_t = minf(1.0, _pickup_fly_t + delta / 0.24)
	if _drop_bounce_t < 1.0:
		_drop_bounce_t = minf(1.0, _drop_bounce_t + delta / 0.28)
	if _tt_anim_t < 1.0:
		_tt_anim_t = minf(1.0, _tt_anim_t + delta / 0.26)
	if _mono_slide_t < 1.0:
		_mono_slide_t = minf(1.0, _mono_slide_t + delta / 0.16)
	if _opening_t < 1.0:
		_opening_t = minf(1.0, _opening_t + delta / 3.4)
	if _celebration_t < 1.0:
		_celebration_t = minf(1.0, _celebration_t + delta / 2.2)
	if not _scatter_pages.is_empty():
		var kept_pg: Array[Dictionary] = []
		for pg in _scatter_pages:
			var dl := float(pg["delay"])
			if dl > 0.0:
				pg["delay"] = dl - delta
				kept_pg.append(pg)
				continue
			var nl_pg := float(pg["life"]) - delta
			if nl_pg > 0.0:
				pg["life"] = nl_pg
				var vv: Vector2 = pg["vel"]
				pg["pos"] = (pg["pos"] as Vector2) + (vv + Vector2(sin(_time_sec * 3.2 + float(pg["rot"])) * 26.0, -24.0)) * delta
				pg["rot"] = float(pg["rot"]) + float(pg["vrot"]) * delta
				kept_pg.append(pg)
		_scatter_pages = kept_pg

	if not _bridge_reveal.is_empty():
		var done_cids: Array[int] = []
		for k in _bridge_reveal.keys():
			var cid_r: int = int(k)
			var nv := minf(1.0, float(_bridge_reveal[k]) + delta / 1.25)
			_bridge_reveal[k] = nv
			if nv >= 1.0:
				done_cids.append(cid_r)
		for dc in done_cids:
			_bridge_reveal.erase(dc)

	if not _footprints.is_empty():
		var kept_fp: Array[Dictionary] = []
		for fp in _footprints:
			var nl := float(fp["life"]) - delta
			if nl > 0.0:
				fp["life"] = nl
				kept_fp.append(fp)
		_footprints = kept_fp

	if not _fx_burst.is_empty():
		var kept_fx: Array[Dictionary] = []
		for fx in _fx_burst:
			var nl_fx := float(fx["life"]) - delta
			if nl_fx > 0.0:
				fx["life"] = nl_fx
				fx["pos"] = (fx["pos"] as Vector2) + (fx["vel"] as Vector2) * delta
				fx["vel"] = (fx["vel"] as Vector2) * exp(-3.4 * delta) + Vector2(0.0, -18.0 * delta)
				kept_fx.append(fx)
		_fx_burst = kept_fx

	# 長按退墨悔步（Z／Backspace／手把 B > 0.38s 每 0.18s 連續倒帶一步）
	if interactive and not _in_summit_zone and Input.is_action_pressed("act_undo"):
		_undo_hold_t += delta
		if _undo_hold_t >= 0.38:
			_undo_rep_t += delta
			if _undo_rep_t >= 0.18:
				_undo_rep_t -= 0.18
				if not trigger_undo():
					_undo_hold_t = 0.0
					_undo_rep_t = 0.0
	else:
		_undo_hold_t = 0.0
		_undo_rep_t = 0.0

	# 統一由 InputMap 驅動鍵盤（WASD／方向鍵）與手把（左搖桿／十字鍵）360° 連續移動（附 65ms 斜向釋放緩衝）
	var moved_this_frame := false
	if interactive:
		var inp := Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if inp.length() > 1.0:
			inp = inp.normalized()
		if inp.length_squared() > 0.01:
			moved_this_frame = true
			# 65ms 斜向釋放緩衝：僅在剛放開斜向雙鍵之一、且殘留單鍵仍為原斜向分量（dot > 0.55）時保留斜向朝向，改按他向立即切換
			var inp_dir := inp.normalized()
			var is_diag := absf(inp.x) > 0.25 and absf(inp.y) > 0.25
			if is_diag:
				_diag_face_cache = inp_dir
				_diag_grace_t = DIAG_RELEASE_BUFFER_SEC
			elif _diag_grace_t > 0.0:
				if _diag_face_cache.length_squared() > 0.1 and inp_dir.dot(_diag_face_cache) > 0.55:
					_diag_grace_t = maxf(0.0, _diag_grace_t - delta)
				else:
					_diag_grace_t = 0.0
					_diag_face_cache = Vector2.ZERO
			# 玩家一推動方向即溫柔收尾開場鏡頭，不鎖手
			if _opening_t < 0.85:
				_opening_t = maxf(_opening_t, 0.85)
			var prev_p: Vector2 = wstate["player_pos"]
			var prev_star_sw := bool(get_active_state().get("star_switch_activated", false))
			var mres: Dictionary
			if custom_mode:
				var clv_m := get_active_level()
				var cst_m := get_active_state()
				var was_cl := bool(cst_m.get("cleared", false))
				var sres := SpatialRules.try_move_player(clv_m, cst_m, inp * MOVE_SPEED * delta)
				var new_g := SpatialRules.to_global(sres["pos"] as Vector2, clv_m)
				wstate["player_pos"] = new_g
				wstate["facing"] = _diag_face_cache if (not is_diag and _diag_grace_t > 0.0 and _diag_face_cache.length_squared() > 0.1) else cst_m["facing"]
				cst_m["facing"] = wstate["facing"]
				mres = {
					"pos": new_g,
					"blocked": bool(sres["blocked"]),
					"chapter_changed": 0,
					"newly_cleared": int(clv_m["id"]) if (not was_cl and bool(cst_m.get("cleared", false))) else 0,
					"summit": false,
				}
			else:
				var res_levels := streamer.get_resident_levels_array()
				mres = SpatialRules.try_move_seamless(res_levels, wstate, inp * MOVE_SPEED * delta)
				if not is_diag and _diag_grace_t > 0.0 and _diag_face_cache.length_squared() > 0.1:
					wstate["facing"] = _diag_face_cache
					get_active_state()["facing"] = _diag_face_cache
			var cur_p: Vector2 = mres["pos"]
			_probe_dirty = true
			var act_st_sw := get_active_state()
			if not prev_star_sw and bool(act_st_sw.get("star_switch_activated", false)):
				var act_lv_sw := get_active_level()
				var pal_sw: Dictionary = act_lv_sw["palette"]
				_spawn_fx_burst(cur_p, pal_sw["gold"], pal_sw.get("moon_ring", pal_sw["accent"]), 20)
				if SoundScape != null:
					SoundScape.play_law_action("wormhole_fold")
				_emit_state_updated(act_lv_sw, act_st_sw, "星樞已啟：北岸阻星光閘隨之沉降消散！")
			var step_d := cur_p.distance_to(prev_p)
			if step_d > 0.2:
				_walk_phase += delta * 2.5 * maxf(0.45, inp.length())
				_step_accum += step_d
				if _step_accum >= 22.0:
					_step_accum = 0.0
					var mdir := (cur_p - prev_p).normalized()
					var perp := Vector2(-mdir.y, mdir.x)
					_footprints.append({
						"pos": prev_p + perp * (_step_side * 3.2),
						"ang": mdir.angle(),
						"life": 1.35,
						"max_life": 1.35,
					})
					_step_side = -_step_side
					while _footprints.size() > 24:
						_footprints.remove_at(0)
					if SoundScape != null:
						var cur_lv_s := get_active_level()
						var on_br := not (cur_lv_s["bounds"] as Rect2).has_point(SpatialRules.to_local(cur_p, cur_lv_s))
						SoundScape.play_footstep(on_br)
				# 持物靠近磁性吸附錨點時輕響一聲清脆玉石吸合音
				var act_lv_sn := get_active_level()
				var act_st_sn := get_active_state()
				if str(act_st_sn.get("carrying_id", "")) != "":
					var st_sn := act_st_sn.duplicate(false)
					st_sn["player_pos"] = SpatialRules.to_local(cur_p, act_lv_sn)
					st_sn["facing"] = wstate.get("facing", Vector2(0.0, -1.0))
					var sinfo := SpatialRules.get_drop_snap_info(act_lv_sn, st_sn)
					if bool(sinfo["snapped"]):
						var sp_hit: Vector2 = sinfo["pos"]
						if _last_snapped_pos.distance_to(sp_hit) > 4.0:
							_last_snapped_pos = sp_hit
							if SoundScape != null:
								SoundScape.play_snap_tick()
					else:
						_last_snapped_pos = Vector2(-9999.0, -9999.0)
				else:
					_last_snapped_pos = Vector2(-9999.0, -9999.0)
			elif bool(mres["blocked"]) and _edge_ripple_t >= 0.85:
				_edge_ripple_pos = cur_p + inp.normalized() * 14.0
				_edge_ripple_t = 0.0

			if int(mres["chapter_changed"]) > 0:
				var new_cid: int = int(mres["chapter_changed"])
				streamer.update_window(new_cid, 1)
				wstate["chapters"] = streamer.resident_states
				wstate["cleared_map"] = streamer.cleared_flags
				wstate["bridge_unlocked_map"] = streamer.preserved_bridges
				var nlv := get_active_level()
				var nst := get_active_state()
				if SoundScape != null:
					SoundScape.set_environment_context(true, nlv.has("water_rect"))
				active_chapter_changed.emit(nlv, nst)
				_emit_state_updated(nlv, nst, "")
			if int(mres["newly_cleared"]) > 0:
				var cl_cid: int = int(mres["newly_cleared"])
				var clv := streamer.get_level_if_loaded(cl_cid)
				var cst := streamer.get_state_if_loaded(cl_cid)
				if custom_mode:
					if not clv.is_empty():
						_trigger_chapter_clear_ceremony(cl_cid, clv)
						custom_level_cleared.emit(clv, int(cst.get("actions", 0)), bool(cst.get("custom_secret_found", false)))
				else:
					streamer.mark_cleared(cl_cid, int(cst.get("actions", 0)))
					wstate["bridge_unlocked_map"] = streamer.preserved_bridges
					if not clv.is_empty():
						_trigger_chapter_clear_ceremony(cl_cid, clv)
						chapter_cleared_seamless.emit(clv, int(cst.get("actions", 0)))
			if bool(mres["summit"]):
				summit_reached.emit(int(wstate["total_actions"]))
			# 偵測是否觸及本境隱藏裏謎題「失落殘頁墨碑」（自訂模式紀錄於局內狀態，絕不污染主線存檔！）
			var act_lv_sc := get_active_level()
			var act_st_sc := get_active_state()
			var stele_d: Dictionary = act_lv_sc.get("secret_stele", {})
			if not stele_d.is_empty():
				var sc_cid := int(act_lv_sc["id"])
				var already_found := bool(act_st_sc.get("custom_secret_found", false)) if custom_mode else GameState.is_secret_found(sc_cid)
				if not already_found:
					var lp_sc := SpatialRules.to_local(cur_p, act_lv_sc)
					if lp_sc.distance_to(stele_d["pos"] as Vector2) <= 28.0:
						var newly_marked := false
						if custom_mode:
							act_st_sc["custom_secret_found"] = true
							newly_marked = true
						else:
							newly_marked = GameState.mark_secret_found(sc_cid)
						if newly_marked:
							var pal_sc: Dictionary = act_lv_sc["palette"]
							var st_g := (stele_d["pos"] as Vector2) + Vector2(0.0, float(act_lv_sc["base_y"]))
							_spawn_fx_burst(st_g, Color("#FFF4C2"), pal_sc["gold"], 22)
							if SoundScape != null:
								SoundScape.play_secret_found()
							secret_stele_discovered.emit(act_lv_sc, stele_d)
			var now_summit: bool = (cur_p.y < CourtyardLevels.SUMMIT_RECT.end.y + 120.0)
			if now_summit != _in_summit_zone:
				_in_summit_zone = now_summit
				_probe_dirty = true
				summit_zone_changed.emit(_in_summit_zone)
			_emit_state_updated(get_active_level(), get_active_state(), "")
		else:
			_diag_grace_t = maxf(0.0, _diag_grace_t - delta)

	# 行者朝向角度最短弧平滑插值（主動打破 180° 對極死鎖，確保任意轉身皆順暢不倒退滑步）
	var prev_vis_face := _vis_facing
	var tgt_face: Vector2 = wstate.get("facing", Vector2(0.0, -1.0))
	if tgt_face.length_squared() > 0.01:
		_vis_facing = step_visual_facing(_vis_facing, tgt_face, delta)

	var gp: Vector2 = wstate["player_pos"]
	if _trail.size() < 7:
		_trail.clear()
		for _i in range(7):
			_trail.append(gp)
	_trail[_trail.size() - 1] = gp
	for i in range(_trail.size() - 2, -1, -1):
		_trail[i] = _trail[i].lerp(_trail[i + 1], 1.0 - exp(-15.0 * delta))

	_update_water_children_transform()
	# 解謎靜止思考期降頻節流：有移動／轉向／動畫／粒子／鏡頭緩動時全速 60+ FPS，完全靜止時降為 ~15 Hz 省電 75%
	var needs_full_hz := (
		moved_this_frame or not interactive
		or prev_vis_face.distance_squared_to(_vis_facing) > 0.0001
		or _edge_ripple_t < 1.0 or _action_pulse_t < 1.0 or _q_wave_t < 1.0
		or _unite_t < 1.0 or _warp_t < 1.0 or _fail_pulse_t < 1.0
		or _cam_shake_t < 1.0 or _undo_wave_t < 1.0 or _pickup_fly_t < 1.0
		or _drop_bounce_t < 1.0 or _tt_anim_t < 1.0 or _mono_slide_t < 1.0
		or _opening_t < 1.0 or _celebration_t < 1.0
		or not _fx_burst.is_empty() or not _footprints.is_empty()
		or not _bridge_reveal.is_empty() or not _scatter_pages.is_empty()
		or _cam_kick.length_squared() > 0.01
		or absf(_vis_scale - _get_desired_scale()) > 0.0008
		or _cam_center.distance_squared_to(_compute_desired_cam_center()) > 0.25
		or _vis_blend_dirty
		or absf(_vis_ju_rot - _tgt_ju_rot) > 0.001 or absf(_vis_well_r - _tgt_well_r) > 0.1
		or absf(_vis_wu_blend - _tgt_wu_blend) > 0.001 or absf(_vis_sun_t - _tgt_sun_t) > 0.001
		or absf(_vis_curve_sign - _tgt_curve_sign) > 0.001 or absf(_vis_tide_blend - _tgt_tide_blend) > 0.001
		or absf(_vis_split_alpha - _tgt_split_alpha) > 0.001
	)
	if needs_full_hz:
		_idle_redraw_accum = 0.0
		queue_redraw()
	else:
		_idle_redraw_accum += delta
		if _idle_redraw_accum >= 0.066:
			_idle_redraw_accum = 0.0
			queue_redraw()


func _draw() -> void:
	var vp := get_viewport_rect().size
	var sky_pal := get_blended_sky_palette()
	var off := _get_world_origin()

	# 0. 三幕差異化活體氛圍微粒（第一幕暖金光塵、第二幕寒月螢火微雪、第三幕天機鎏金星屑）與遠天水墨飛鳥
	var act_cid_bg: int = int(wstate.get("active_chapter", 1))
	var act_tier := 3 if act_cid_bg >= 21 else (2 if act_cid_bg >= 11 else 1)
	for mt in _motes:
		var ph_m := float(mt["ph"])
		var mx := float(mt["x"]) * vp.x + sin(_time_sec * (0.65 if act_tier == 2 else 0.42) + ph_m) * (22.0 if act_tier == 2 else 16.0)
		var my_dir := 1.0 if act_tier == 2 else -1.0
		var my := fposmod(float(mt["y"]) + my_dir * _time_sec * float(mt["spd"]), 0.90) * vp.y + vp.y * 0.05
		var ma := 0.20 + 0.28 * (0.5 + 0.5 * sin(_time_sec * (2.1 if act_tier == 2 else 1.4) + ph_m))
		var m_col := Color(1.0, 0.98, 0.90, ma)
		if act_tier == 2:
			m_col = Color(0.74, 0.96, 0.94, ma * 1.15) if fmod(ph_m, 2.0) < 1.0 else Color(0.92, 0.96, 1.0, ma * 0.85)
		elif act_tier == 3:
			m_col = Color(1.0, 0.88, 0.56, ma * 1.18)
		draw_circle(Vector2(mx, my), float(mt["r"]) * (1.15 if act_tier == 3 else 1.0), m_col)
	var bird_c := Color(0.18, 0.24, 0.29, 0.34)
	for bd in _birds:
		var bx := fposmod(float(bd["x"]) + _time_sec * float(bd["vx"]), 1.18) * vp.x - vp.x * 0.09
		var by_scr := (float(bd["y"]) + sin(_time_sec * 0.55 + float(bd["ph"])) * 0.018) * vp.y
		var flap := sin(_time_sec * 3.8 + float(bd["ph"])) * 3.2
		var bsz := float(bd["sz"])
		var bp := Vector2(bx, by_scr)
		draw_polyline(PackedVector2Array([
			bp + Vector2(-bsz, -flap),
			bp + Vector2(-bsz * 0.32, -2.0),
			bp,
			bp + Vector2(bsz * 0.32, -2.0),
			bp + Vector2(bsz, -flap),
		]), bird_c, 1.4, true)
	# 標題畫面專屬：數頁泛著暖金微光的手札紙頁在雲海上方緩緩飄昇（工坊編輯模式關閉以免干擾作圖）
	if not interactive and not _summit_epilogue_cam and not forge_edit_mode:
		for i in range(6):
			var u := fposmod(_time_sec * (0.045 + float(i) * 0.008) + float(i) * 0.17, 1.0)
			var px_t := (0.28 + float(i) * 0.095 + sin(_time_sec * 0.9 + float(i) * 1.7) * 0.025) * vp.x
			var py_t := lerpf(vp.y * 0.78, vp.y * 0.12, u)
			var pa_t := sin(u * PI) * 0.66
			var rot_t := _time_sec * 0.8 + float(i) * 1.1
			var ux := Vector2(cos(rot_t), sin(rot_t)) * 8.5
			var uy := Vector2(-sin(rot_t), cos(rot_t)) * 5.2
			var c_pt := Vector2(px_t, py_t)
			draw_circle(c_pt, 12.0, Color(1.0, 0.90, 0.62, pa_t * 0.18))
			draw_colored_polygon(PackedVector2Array([c_pt - ux - uy, c_pt + ux - uy, c_pt + ux + uy, c_pt - ux + uy]), Color(0.99, 0.96, 0.88, pa_t))
			draw_line(c_pt - ux * 0.55, c_pt + ux * 0.55, Color(0.76, 0.36, 0.25, pa_t * 0.65), 1.1, true)

	draw_set_transform(off, 0.0, Vector2(_vis_scale, _vis_scale))

	var active_cid: int = int(wstate["active_chapter"])
	var gp: Vector2 = wstate["player_pos"]
	_y_items_buf.clear()
	var y_items := _y_items_buf
	var cull_h := _get_cull_half_h()
	if _probe_dirty or _frame_probe.is_empty():
		_refresh_frame_probe_now()

	# =========================================================================
	# PASS 1：嚴格由北向南（Y 由小至大）繪製所有地面層與連境雲橋，徹底根絕石崖橫切橋面穿模！
	# 順序：雲頂登高台 -> 10→頂橋 -> 第拾章 -> ... -> 1→2橋 -> 第壹章
	# =========================================================================
	var show_summit_and_bridges := (interactive or _summit_epilogue_cam) and not custom_mode
	if show_summit_and_bridges and streamer.resident_levels.has(GameState.TOTAL_CHAPTERS) and absf(CourtyardLevels.SUMMIT_GOAL_POS.y - _cam_center.y) < cull_h:
		CourtyardRenderBase.draw_summit_pavilion(self, streamer.get_level_if_loaded(GameState.TOTAL_CHAPTERS), sky_pal, wstate, _time_sec, y_items)

	var draw_ids := streamer.get_resident_ids()
	draw_ids.reverse()
	for cid in draw_ids:
		var lv := streamer.get_level_if_loaded(cid)
		if lv.is_empty():
			continue

		# 1a. 先繪製由本境向北延伸至下一境之連境雲橋（支援 1.25 秒逐節凝雲顯化、復位保橋，並齊平收口於北境南門唇緣杜絕橋面刺入北庭院！）
		if show_summit_and_bridges and _bridge_by_from.has(cid):
			var br: Dictionary = _bridge_by_from[cid]
			var arch_p: Vector2 = br["arch_pos"]
			if absf(arch_p.y - _cam_center.y) <= cull_h + 140.0:
				var pal_b: Dictionary = lv["palette"]
				var unlocked_b := streamer.is_bridge_unlocked(cid)
				var rev_t := float(_bridge_reveal.get(cid, 1.0))
				var north_lip_y := _get_bridge_north_lip_y(int(br["to_chapter"]))
				ObliqueDrawKit.draw_seamless_bridge_chain(
					self, br["rects"],
					pal_b.get("floor_top", pal_b.get("you_top", Color("#F5F2EA"))),
					pal_b.get("floor_side", pal_b.get("you_front", Color("#A8BCBF"))),
					pal_b.get("floor_deep", pal_b.get("wu_front", Color("#6F8A93"))),
					sky_pal["sky_bottom"], pal_b["gold"], pal_b["ink"], unlocked_b, _time_sec, y_items, rev_t, north_lip_y
				)
				if unlocked_b:
					var b_min_y := 999999.0
					var b_max_y := -999999.0
					for rr in br["rects"]:
						var r_b: Rect2 = rr
						b_min_y = minf(b_min_y, r_b.position.y)
						b_max_y = maxf(b_max_y, r_b.end.y)
					var clip_top := maxf(b_min_y, north_lip_y - 2.0) if north_lip_y > -900000.0 else b_min_y
					var rt_l := clampf(rev_t, 0.0, 1.0)
					var ease_r := rt_l * rt_l * (3.0 - 2.0 * rt_l)
					var y_front := lerpf(b_max_y, clip_top, ease_r) if rev_t < 0.995 else (clip_top - 10.0)
					if rev_t < 0.995:
						var glow_a := sin(rt_l * PI) * 0.65
						draw_circle(Vector2(480.0, y_front), 42.0, Color(pal_b["gold"].r, pal_b["gold"].g, pal_b["gold"].b, glow_a * 0.34))
						draw_line(Vector2(432.0, y_front), Vector2(528.0, y_front), Color(1.0, 0.96, 0.80, glow_a * 0.90), 3.0, true)
					for lp in br["lanterns"]:
						var lp_v: Vector2 = lp
						if lp_v.y >= y_front - 6.0:
							y_items.append({"y": lp_v.y, "kind": "lantern", "pos": lp_v, "ink": pal_b["ink"], "gold": pal_b["gold"]})

		# 1b. 繪製本境地面層（並將所有立體牆壁、石柱、石燈、樹木推入 Y 軸深度佇列）
		var by := float(lv["base_y"])
		if absf((by + 280.0) - _cam_center.y) <= cull_h:
			_draw_sanctuary_ground(lv, streamer.get_state_if_loaded(cid), by, sky_pal["sky_bottom"], y_items)

		# 1c. 將本境北門飛簷石牌坊拆分為「石柱基座」與「高挑飛簷屋頂」推入 Y 佇列，讓行者自然穿簷而過！
		if (show_summit_and_bridges or cid == active_cid) and _bridge_by_from.has(cid):
			var br_a: Dictionary = _bridge_by_from[cid]
			var arch_p: Vector2 = br_a["arch_pos"]
			if absf(arch_p.y - _cam_center.y) <= cull_h + 140.0:
				var unlocked_a := streamer.is_bridge_unlocked(cid) and show_summit_and_bridges
				y_items.append({"y": arch_p.y + 4.0, "kind": "arch_pillars", "pos": arch_p, "unlocked": unlocked_a, "pal": lv["palette"]})
				y_items.append({"y": arch_p.y + 44.0, "kind": "arch_roof", "pos": arch_p, "mode": str(lv["mode"]), "unlocked": unlocked_a, "pal": lv["palette"]})
				# 北門通關後於牌坊簷下緩緩升騰之暖金靈塵（視覺通行引導）
				if unlocked_a and not GameState.reduce_motion:
					var g_col: Color = lv["palette"]["gold"]
					for m_i in range(4):
						var mu := fposmod(_time_sec * (0.28 + float(m_i) * 0.04) + float(m_i) * 0.25, 1.0)
						var mx_a := arch_p.x + sin(_time_sec * 1.4 + float(m_i) * 2.1) * 24.0 + (float(m_i) - 1.5) * 14.0
						var my_a := arch_p.y - 6.0 - mu * 54.0
						var ma_a := sin(mu * PI) * 0.62
						draw_circle(Vector2(mx_a, my_a), 2.2 + (1.0 - mu) * 1.4, Color(1.0, 0.96, 0.78, ma_a))
						draw_circle(Vector2(mx_a, my_a), 5.2, Color(g_col.r, g_col.g, g_col.b, ma_a * 0.24))

	# 浮雲緩掠石庭投影（極低算力 3 朵雙層透墨雲影斜掠庭院，賦予高空雲海立體呼吸感）
	if not forge_edit_mode and not GameState.reduce_motion:
		var cs_col_outer := Color(0.10, 0.16, 0.24, 0.036)
		var cs_col_inner := Color(0.08, 0.14, 0.22, 0.028)
		for ci in range(3):
			var phase_c := float(ci) * 0.333
			var u_c := fposmod(_time_sec * (0.014 + float(ci) * 0.002) + phase_c, 1.0)
			var cx_c := lerpf(-220.0, 1180.0, u_c)
			var cy_c := _cam_center.y - 180.0 + float(ci) * 165.0 + sin(_time_sec * 0.22 + float(ci) * 1.9) * 24.0
			var rx_c := 155.0 + float(ci % 2) * 45.0
			var ry_c := 46.0 + float(ci % 2) * 12.0
			ObliqueDrawKit.draw_rotated_ellipse(self, Vector2(cx_c, cy_c), rx_c, ry_c, -0.18, cs_col_outer)
			ObliqueDrawKit.draw_rotated_ellipse(self, Vector2(cx_c + 18.0, cy_c + 4.0), rx_c * 0.62, ry_c * 0.58, -0.18, cs_col_inner)

	# 漫步漸消淡青墨足印（貼地繪製於立體物之下，複用預烘焙單位圓零每幀三角重算）
	for fp in _footprints:
		var lf := clampf(float(fp["life"]) / float(fp["max_life"]), 0.0, 1.0)
		var fa := 0.24 * lf * lf
		ObliqueDrawKit.draw_rotated_ellipse(self, fp["pos"] as Vector2, 3.8, 2.1, float(fp["ang"]), Color(0.24, 0.42, 0.44, fa))

	# 安全霧緣漣漪、操作光環、退墨悔步波、安放落定雙環與受阻空間導引（貼地繪製於立體物之下）
	var act_lv := get_active_level()
	var act_st := get_active_state()
	var act_pal: Dictionary = act_lv["palette"]
	if _edge_ripple_t < 1.0:
		var rr := lerpf(5.0, 22.0, _edge_ripple_t)
		draw_arc(_edge_ripple_pos, rr, 0.0, TAU, 24, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, (1.0 - _edge_ripple_t) * 0.55), 1.5, true)
	if _action_pulse_t < 1.0:
		var ar := lerpf(10.0, 68.0, _action_pulse_t)
		draw_arc(_action_pulse_pos, ar, 0.0, TAU, 36, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, (1.0 - _action_pulse_t) * 0.60), 2.0, true)
	if _q_wave_t < 1.0:
		var qr := lerpf(16.0, 128.0, _q_wave_t)
		var qa := (1.0 - _q_wave_t) * 0.65
		draw_arc(_q_wave_pos, qr, 0.0, TAU, 48, Color(act_pal["accent"].r, act_pal["accent"].g, act_pal["accent"].b, qa), 2.6, true)
		draw_arc(_q_wave_pos, qr * 0.72, 0.0, TAU, 40, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, qa * 0.85), 1.6, true)
	if _undo_wave_t < 1.0:
		var ut := _undo_wave_t
		var ua := (1.0 - ut) * 0.70
		var ur := lerpf(58.0, 10.0, 1.0 - pow(1.0 - ut, 2.0))
		draw_arc(_undo_wave_pos, ur, 0.0, TAU, 36, Color(0.24, 0.56, 0.54, ua), 2.4, true)
		draw_arc(_undo_wave_pos, lerpf(12.0, 44.0, ut), 0.0, TAU, 32, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, ua * 0.72), 1.4, true)
	if _drop_bounce_t < 1.0:
		var dt := _drop_bounce_t
		var da := (1.0 - dt) * 0.74
		var dr := lerpf(12.0, 52.0, 1.0 - pow(1.0 - dt, 2.0))
		draw_arc(_drop_bounce_pos, dr, 0.0, TAU, 36, Color(0.22, 0.58, 0.54, da), 2.2, true)
		draw_arc(_drop_bounce_pos, dr * 0.64, 0.0, TAU, 28, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, da * 0.88), 1.6, true)
	if _fail_pulse_t < 1.0:
		var ft := _fail_pulse_t
		var fa := (1.0 - ft) * 0.80
		var fr := lerpf(10.0, 46.0, 1.0 - pow(1.0 - ft, 2.0))
		var warn_c := Color("#C94A38")
		draw_arc(_fail_pulse_pos, fr, 0.0, TAU, 36, Color(warn_c.r, warn_c.g, warn_c.b, fa), 2.4, true)
		draw_arc(_fail_pulse_pos, fr * 0.62, 0.0, TAU, 28, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, fa * 0.88), 1.6, true)

	# =========================================================================
	# PASS 2：全場 3D 立體物（重牆、立體古器、石柱、石燈、樹木、牌坊柱／簷、南側橋欄、金色分影）與四向行者統一 Y 軸深度排序！
	# =========================================================================
	var cid_carry: String = str(act_st.get("carrying_id", ""))
	var is_flying_pickup := _pickup_fly_t < 1.0 and cid_carry != "" and cid_carry == _pickup_id
	var trav_draw_gp := gp
	if _tt_anim_t < 1.0 and act_lv.has("turntable") and int(act_lv["id"]) == _tt_anim_cid:
		var tt_act: Dictionary = act_lv["turntable"]
		var tt_c_g := (tt_act["center"] as Vector2) + Vector2(0.0, float(act_lv["base_y"]))
		var tt_r_act := float(tt_act.get("radius", 138.0))
		if gp.distance_to(tt_c_g) <= tt_r_act + 14.0:
			var e_tt_p := 1.0 - pow(1.0 - _tt_anim_t, 3.0)
			var ang_p := -PI * 0.5 * (1.0 - e_tt_p)
			trav_draw_gp = tt_c_g + (gp - tt_c_g).rotated(ang_p)
	var trav_y := trav_draw_gp.y
	if str(act_lv["mode"]) == "yin_yang":
		var wu_h_t := lerpf(30.0, 0.0, _vis_wu_blend)
		if wu_h_t > 1.2:
			var p_loc_t := SpatialRules.to_local(gp, act_lv)
			for th_t in act_lv.get("thresholds", []):
				var tr_t: Rect2 = th_t
				if tr_t.has_point(p_loc_t):
					var min_ty := float(act_lv["base_y"]) + CourtyardRenderBase.compute_threshold_max_wu_y(act_lv, tr_t, wu_h_t) + 1.0
					trav_y = maxf(trav_draw_gp.y, min_ty)
					break
	y_items.append({
		"y": trav_y,
		"kind": "traveler",
		"pos": trav_draw_gp,
		"facing": _vis_facing,
		"carry": "" if is_flying_pickup else cid_carry,
		"pal": act_pal,
	})
	if is_flying_pickup:
		var t_fly := clampf(_pickup_fly_t, 0.0, 1.0)
		var ease_fly := 1.0 - pow(1.0 - t_fly, 3.0)
		var f_dir := _vis_facing.normalized() if _vis_facing.length_squared() > 0.01 else Vector2(0.0, 1.0)
		var is_side := f_dir.y >= -0.42 and f_dir.y <= 0.42
		var side_s := (-1.0 if f_dir.x >= 0.0 else 1.0) if is_side else (1.0 if f_dir.x >= -0.1 else -1.0)
		var tgt_orb := gp + Vector2(18.5 * side_s, -20.0)
		var fly_pos := _pickup_from.lerp(tgt_orb, ease_fly) + Vector2(0.0, -sin(t_fly * PI) * 28.0)
		y_items.append({
			"y": trav_y + 1.0,
			"kind": "pickup_fly",
			"pos": fly_pos,
			"icon_id": _pickup_id,
			"pal": act_pal,
		})
	y_items.sort_custom(_cmp_y_item)
	for item in y_items:
		_render_y_item(item)

	# PASS 2.5：凌空法術弧光與受阻目標導引（凌駕於立體轉樞、林木與石燈之上，絕不遭遮蔽！）
	if _fail_pulse_t < 1.0 and _has_fail_hint and _fail_hint_pos.distance_to(_fail_pulse_pos) > 10.0:
		var ft_h := _fail_pulse_t
		var warn_ch := Color("#C94A38")
		var beacon_a := clampf(sin(ft_h * PI) * 1.18, 0.0, 0.96)
		var guide_c := warn_ch.lerp(act_pal["gold"], 0.28)
		ObliqueDrawKit.draw_dashed_line(self, _fail_pulse_pos, _fail_hint_pos, Color(guide_c.r, guide_c.g, guide_c.b, beacon_a * 0.92), 2.5, 7.0)
		var br_r := lerpf(14.0, 34.0, fmod(ft_h * 2.0, 1.0))
		draw_circle(_fail_hint_pos, 20.0, Color(guide_c.r, guide_c.g, guide_c.b, beacon_a * 0.24))
		draw_arc(_fail_hint_pos, br_r, 0.0, TAU, 32, Color(warn_ch.r, warn_ch.g, warn_ch.b, beacon_a * 0.94), 2.4, true)
		draw_arc(_fail_hint_pos, 16.0, 0.0, TAU, 28, Color(guide_c.r, guide_c.g, guide_c.b, beacon_a), 2.2, true)
	if _unite_t < 1.0:
		var ua := 1.0 - _unite_t
		var mid_u := (_unite_from + _unite_to) * 0.5 + Vector2(0.0, -36.0)
		var u_pts := PackedVector2Array()
		for k in range(17):
			u_pts.append(SpatialRulesExt.eval_quad_bezier(_unite_from, mid_u, _unite_to, float(k) / 16.0))
		draw_polyline(u_pts, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, 0.68 * ua), 3.2 * ua + 1.0, true)
		var head_p := SpatialRulesExt.eval_quad_bezier(_unite_from, mid_u, _unite_to, clampf(_unite_t * 1.4, 0.0, 1.0))
		draw_circle(head_p, 12.0 * ua + 3.0, Color(1.0, 0.95, 0.78, 0.70 * ua))
		draw_arc(_unite_to, lerpf(10.0, 48.0, _unite_t), 0.0, TAU, 32, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, 0.70 * ua), 2.0, true)
	if _warp_t < 1.0:
		var wa := 1.0 - _warp_t
		var wmid := (_warp_from + _warp_to) * 0.5 + Vector2(0.0, -48.0)
		var wpts := PackedVector2Array()
		for k in range(19):
			wpts.append(SpatialRulesExt.eval_quad_bezier(_warp_from, wmid, _warp_to, float(k) / 18.0))
		draw_polyline(wpts, Color(act_pal["gold"].r, act_pal["gold"].g, act_pal["gold"].b, 0.48 * wa), 6.2 * wa + 1.0, true)
		draw_polyline(wpts, Color(1.0, 0.98, 0.90, 0.92 * wa), 2.4 * wa + 0.8, true)
		for k in range(9):
			var st_frac := clampf(_warp_t * 1.15 - float(k) * 0.08, 0.0, 1.0)
			var sp := SpatialRulesExt.eval_quad_bezier(_warp_from, wmid, _warp_to, st_frac)
			var perp := Vector2(sin(float(k) * 2.1 + _time_sec * 6.0), cos(float(k) * 1.7)) * (6.0 * wa)
			draw_circle(sp + perp, (3.2 - float(k) * 0.22) * wa + 0.8, Color(1.0, 0.97, 0.86, 0.88 * wa))
		var sun_r_col: Color = act_pal.get("sun_ring", act_pal["gold"])
		var moon_r_col: Color = act_pal.get("moon_ring", act_pal["accent"])
		draw_arc(_warp_from, lerpf(16.0, 56.0, _warp_t), 0.0, TAU, 36, Color(sun_r_col.r, sun_r_col.g, sun_r_col.b, 0.75 * wa), 2.2, true)
		draw_arc(_warp_to, lerpf(12.0, 62.0, _warp_t), 0.0, TAU, 36, Color(moon_r_col.r, moon_r_col.g, moon_r_col.b, 0.82 * wa), 2.4, true)
	for fx in _fx_burst:
		var lf_fx := clampf(float(fx["life"]) / float(fx["max_life"]), 0.0, 1.0)
		var fcol: Color = fx["col"]
		var fp_g: Vector2 = fx["pos"]
		var fr_fx := float(fx["r"]) * (0.45 + 0.55 * lf_fx)
		draw_circle(fp_g, fr_fx + 1.5, Color(fcol.r, fcol.g, fcol.b, lf_fx * 0.28))
		draw_circle(fp_g, fr_fx, Color(fcol.r, fcol.g, fcol.b, lf_fx * 0.90))
	# 開場吹散手札金頁演出（世界座標中由行者手邊振風飛向北方雲海）
	for pg in _scatter_pages:
		if float(pg["delay"]) > 0.0:
			continue
		var lf_pg := clampf(float(pg["life"]) / float(pg["max_life"]), 0.0, 1.0)
		var pa_pg := sin(lf_pg * PI) * 0.92
		var p_pg: Vector2 = pg["pos"]
		var rt_pg: float = float(pg["rot"])
		var ux_p := Vector2(cos(rt_pg), sin(rt_pg)) * 9.0
		var uy_p := Vector2(-sin(rt_pg), cos(rt_pg)) * 5.6
		draw_circle(p_pg, 14.0, Color(1.0, 0.88, 0.56, pa_pg * 0.22))
		draw_colored_polygon(PackedVector2Array([p_pg - ux_p - uy_p, p_pg + ux_p - uy_p, p_pg + ux_p + uy_p, p_pg - ux_p + uy_p]), Color(1.0, 0.97, 0.89, pa_pg))
		draw_line(p_pg - ux_p * 0.5, p_pg + ux_p * 0.5, Color(0.80, 0.34, 0.24, pa_pg * 0.72), 1.2, true)

	# PASS 3：場景內極簡立體鍵帽浮標（複用單幀 _frame_probe；過關後在境內尋隱藏殘頁或剛入新境顯示橫幅時仍維持即時互動提示，僅在雲橋與彈窗時自動收起）
	if interactive and not suppress_inworld_prompts:
		if _in_summit_zone and not custom_mode:
			if bool(wstate.get("summit_reached", false)):
				WorldPromptResolver.draw_summit_stele_prompt(self, gp, act_pal, _time_sec)
		else:
			WorldPromptResolver.draw_contextual_prompts(self, act_lv, act_st, gp, _frame_probe, _time_sec, _vis_well_r, _vis_wu_blend)

	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# 前景輕緩飄落花瓣
	var petal_c: Color = act_pal.get("foliage_b", Color("#E6ABA8"))
	for pt in _petals:
		var px := fposmod(float(pt["x"]) + _time_sec * float(pt["vx"]) + sin(_time_sec * 1.1 + float(pt["ph"])) * 0.015, 1.04) * vp.x - 16.0
		var py := fposmod(float(pt["y"]) + _time_sec * float(pt["vy"]), 1.04) * vp.y - 16.0
		var rot := _time_sec * 1.4 + float(pt["ph"])
		var sz := float(pt["sz"])
		var v0 := Vector2(cos(rot), sin(rot)) * sz
		var v1 := Vector2(-sin(rot), cos(rot)) * sz * 0.45
		draw_colored_polygon(PackedVector2Array([
			Vector2(px, py) + v0, Vector2(px, py) + v1, Vector2(px, py) - v0, Vector2(px, py) - v1
		]), Color(petal_c.r, petal_c.g, petal_c.b, 0.48))


static func _cmp_y_item(a: Dictionary, b: Dictionary) -> bool:
	return float(a["y"]) < float(b["y"])


func _render_y_item(item: Dictionary) -> void:
	match str(item["kind"]):
		"wall_box":
			var wb_r: Rect2 = item["rect"]
			var wb_h: float = float(item["h"])
			var wb_a: float = float(item.get("alpha", 1.0))
			ObliqueDrawKit.draw_extruded_box(
				self, wb_r, wb_h,
				item["top"] as Color, item["front"] as Color, item["ink"] as Color,
				false, wb_a, false
			)
			if bool(item.get("hatch", false)):
				var top_wb := Rect2(wb_r.position - Vector2(0.0, wb_h), wb_r.size)
				var h_col := Color(0.95, 0.97, 1.0, 0.34 * wb_a)
				var hx := top_wb.position.x + 12.0
				while hx < top_wb.end.x - 4.0:
					draw_line(Vector2(hx, top_wb.position.y + 3.0), Vector2(hx - 6.0, top_wb.end.y - 3.0), h_col, 1.3, true)
					hx += 16.0
		"poly_wall":
			var p_bot: PackedVector2Array = item["poly"]
			var wh: float = float(item["h"])
			var p_top := PackedVector2Array()
			for pt_w in p_bot:
				p_top.append(pt_w - Vector2(0.0, wh))
			var col_f: Color = item["front"]
			var col_t: Color = item["top"]
			var col_i: Color = item["ink"]
			for ei in range(p_bot.size()):
				var ni := (ei + 1) % p_bot.size()
				var side_q := PackedVector2Array([p_bot[ei], p_bot[ni], p_top[ni], p_top[ei]])
				draw_colored_polygon(side_q, col_f)
			draw_colored_polygon(p_top, col_t)
			var rim_w := p_top.duplicate(); rim_w.append(p_top[0])
			draw_polyline(rim_w, Color(col_i.r, col_i.g, col_i.b, 0.72), 1.6, true)
		"box":
			var br_box: Rect2 = item["rect"]
			var bh: float = float(item["h"])
			ObliqueDrawKit.draw_extruded_box(
				self, br_box, bh,
				item["top"] as Color, item["front"] as Color, item["ink"] as Color,
				bool(item["win"]), 1.0, bool(item["tiles"])
			)
			# 第拾章外壁／內壁頂面陰刻「圓 ○／方菱 ◇」金紋，令圓規與曲尺對應一秒領悟！
			if item.has("emblem_motif"):
				var motif: String = str(item["emblem_motif"])
				var gcol: Color = item.get("gold", Color("#DFAA52"))
				var top_r := Rect2(br_box.position - Vector2(0.0, bh), br_box.size)
				var mcol := Color(1.0, 0.97, 0.86, 0.86)
				if top_r.size.x >= top_r.size.y:
					var mx := top_r.position.x + 28.0
					var cy := top_r.position.y + top_r.size.y * 0.5
					while mx < top_r.end.x - 20.0:
						if motif == "circle":
							draw_arc(Vector2(mx, cy), 5.6, 0.0, TAU, 16, mcol, 1.5, true)
							draw_circle(Vector2(mx, cy), 1.6, gcol)
						else:
							var dpts := PackedVector2Array([
								Vector2(mx, cy - 5.8), Vector2(mx + 5.8, cy),
								Vector2(mx, cy + 5.8), Vector2(mx - 5.8, cy), Vector2(mx, cy - 5.8),
							])
							draw_polyline(dpts, mcol, 1.5, true)
						mx += 48.0
				else:
					var my := top_r.position.y + 26.0
					var cx := top_r.position.x + top_r.size.x * 0.5
					while my < top_r.end.y - 18.0:
						if motif == "circle":
							draw_arc(Vector2(cx, my), 5.4, 0.0, TAU, 16, mcol, 1.5, true)
							draw_circle(Vector2(cx, my), 1.5, gcol)
						else:
							var dpts2 := PackedVector2Array([
								Vector2(cx, my - 5.5), Vector2(cx + 5.5, my),
								Vector2(cx, my + 5.5), Vector2(cx - 5.5, my), Vector2(cx, my - 5.5),
							])
							draw_polyline(dpts2, mcol, 1.5, true)
						my += 40.0
		"taiji_box":
			ObliqueDrawKit.draw_extruded_box(
				self, item["rect"] as Rect2, float(item["h"]),
				item["top"] as Color, item["front"] as Color, item["ink"] as Color,
				false, 1.0, bool(item["tiles"])
			)
			var apos_g: Vector2 = item["apos_g"]
			ArtifactDrawKit.draw_artifact(
				self, apos_g - Vector2(0.0, float(item["h"])), item["art"] as Dictionary,
				item["rcol"] as Color, item["gold"] as Color, item["accent"] as Color, item["ink"] as Color,
				bool(item["in_reach"]), _time_sec, bool(item["is_wu"]), 0.0, 1.0
			)
		"lantern":
			ObliqueDrawKit.draw_stone_lantern(self, item["pos"] as Vector2, item["ink"] as Color, item["gold"] as Color, _time_sec, true)
		"tree":
			ObliqueDrawKit.draw_botanical(self, item["pos"] as Vector2, str(item["tree_kind"]), float(item["scale"]), item["pal"] as Dictionary, _time_sec, bool(item.get("on_ground", true)))
		"zen_rock":
			CourtyardRenderExt.draw_taihu_zen_rock(self, item["pos"] as Vector2, float(item["radius"]), item["pal"] as Dictionary)
		"arch_pillars":
			ObliqueDrawKit.draw_archway_pillars(self, item["pos"] as Vector2, bool(item["unlocked"]), item["pal"] as Dictionary, _time_sec)
		"arch_roof":
			ObliqueDrawKit.draw_archway_roof(self, item["pos"] as Vector2, str(item["mode"]), bool(item["unlocked"]), item["pal"] as Dictionary, _time_sec)
		"traveler":
			var pal: Dictionary = item["pal"]
			var c_pulse := (1.0 - _action_pulse_t) if _action_pulse_t < 1.0 else 0.0
			TravelerRenderer.draw_traveler(
				self, item["pos"] as Vector2, item["facing"] as Vector2, _trail, _walk_phase, str(item["carry"]),
				pal["accent"], pal["gold"], pal["ink"], _time_sec, false, false, c_pulse
			)
		"echo_traveler":
			var pal_e: Dictionary = item["pal"]
			TravelerRenderer.draw_traveler(
				self, item["pos"] as Vector2, item["facing"] as Vector2, [], float(item["walk_phase"]), "",
				pal_e["accent"], pal_e["gold"], pal_e["ink"], _time_sec, true, true
			)
		"threshold":
			ArtifactDrawKit.draw_threshold_fulcrum(self, item["rect"] as Rect2, bool(item["is_wu"]), bool(item["on_th"]), item["pal"] as Dictionary, _time_sec)
		"sym_crest":
			var gc: Color = item["gold"]
			draw_line(item["p0"] as Vector2, item["p1"] as Vector2, Color(gc.r, gc.g, gc.b, 0.42), 5.0, true)
			draw_line(item["p0"] as Vector2, item["p1"] as Vector2, Color(1.0, 0.96, 0.80, 0.88), 1.8, true)
		"pickup_fly":
			var pal_f: Dictionary = item["pal"]
			ArtifactDrawKit.draw_carried_mini_icon(
				self, item["pos"] as Vector2, str(item["icon_id"]),
				pal_f["gold"], pal_f["accent"], pal_f["ink"], _time_sec
			)
		"secret_stele":
			ArtifactDrawKit.draw_secret_stele(
				self, item["pos"] as Vector2, bool(item["found"]), item["pal"] as Dictionary, _time_sec, bool(item.get("on_ground", true))
			)
		"goal_elevated":
			ObliqueDrawKit.draw_goal_sanctuary(
				self, item["pos"] as Vector2, str(item["mode"]),
				bool(item["unlocked"]), bool(item["cleared"]),
				item["pal"] as Dictionary, _time_sec, item["extra"] as Dictionary
			)


func _get_bridge_north_lip_y(to_cid: int) -> float:
	if to_cid > GameState.TOTAL_CHAPTERS:
		return CourtyardLevels.SUMMIT_RECT.end.y
	var lv_n := streamer.get_level_if_loaded(to_cid)
	if not lv_n.is_empty():
		var by_n := float(lv_n["base_y"])
		var floors_n: Array = lv_n.get("floors", [])
		if not floors_n.is_empty():
			var max_e := -999999.0
			for fl in floors_n:
				max_e = maxf(max_e, (fl as Rect2).end.y)
			return by_n + max_e
		return by_n + (lv_n["bounds"] as Rect2).end.y
	var fallback_end := 512.0 if to_cid in [3, 4, 7] else 508.0
	return CourtyardLevels.get_chapter_base_y(to_cid) + fallback_end


func _get_artifact_elevation(mode: String, art: Dictionary) -> float:
	if mode != "yin_yang":
		return 0.0
	if str(art.get("stamp", "wu")) == "wu":
		return lerpf(30.0, 0.0, _vis_wu_blend)
	return lerpf(0.0, 24.0, _vis_wu_blend)


func _draw_sanctuary_ground(lv: Dictionary, st: Dictionary, by: float, mist_col: Color, y_items: Array[Dictionary]) -> void:
	var pal: Dictionary = lv["palette"]
	var mode: String = str(lv["mode"])
	var is_active := int(lv["id"]) == int(wstate["active_chapter"])
	var off_y := Vector2(0.0, by)

	var cid: String = str(st.get("carrying_id", ""))
	var pickable_id := str(_frame_probe.get("pickable_id", "")) if (interactive and is_active and cid == "") else ""

	var vis_extra := {
		"sun_t": _vis_sun_t,
		"curve_sign": _vis_curve_sign,
		"split_alpha": _vis_split_alpha,
		"unite_t": _unite_t,
		"unite_from": _unite_from,
		"unite_to": _unite_to,
		"warp_t": _warp_t,
		"warp_from": _warp_from,
		"warp_to": _warp_to,
		"portal_cast": _frame_probe.get("portal_cast", {}) if is_active else {},
		"recast_intent": _frame_probe.get("recast_intent", {}) if is_active else {},
	}
	match mode:
		"fang_yuan":
			CourtyardRenderBase.draw_ch1(self, lv, st, pal, off_y, mist_col, is_active, _time_sec, _vis_ju_rot)
		"well_sky":
			CourtyardRenderBase.draw_ch2(self, lv, st, pal, off_y, mist_col, _time_sec, _vis_well_r, y_items)
		"mirror_moon":
			CourtyardRenderBase.draw_ch3(self, lv, st, pal, off_y, is_active, _time_sec, wstate, _vis_facing, _walk_phase)
		"yin_yang":
			CourtyardRenderBase.draw_ch4(self, lv, st, pal, off_y, mist_col, is_active, _time_sec, _vis_wu_blend, wstate, pickable_id, y_items)
		_:
			CourtyardRenderExt.draw_chapter_ext(
				self, lv, st, pal, off_y, mist_col, is_active,
				_time_sec, _vis_ju_rot, _vis_tide_blend, _vis_facing, _walk_phase, y_items, vis_extra
			)

	var tt_ang := 0.0
	if _tt_anim_t < 1.0 and int(lv["id"]) == _tt_anim_cid:
		var e_tt := 1.0 - pow(1.0 - _tt_anim_t, 3.0)
		tt_ang = -PI * 0.5 * (1.0 - e_tt)
	var mono_sl := {}
	if _mono_slide_t < 1.0 and int(lv["id"]) == _mono_slide_cid:
		mono_sl = {"id": _mono_slide_id, "t": _mono_slide_t, "from": _mono_slide_from, "to": _mono_slide_to}
	CourtyardRenderReactions.draw_reactions(self, lv, st, pal, off_y, mist_col, _time_sec, y_items, tt_ang, mono_sl)

	# 雙法則耦合視覺層（well_walls / mirror_well 顯示玉樞光環與陶青雙色壁；mirror_leaf 顯示水平鏡軸與北岸鏡影虛葉）
	var dual_law: String = str(lv.get("dual_law", ""))
	if dual_law == "well_walls" or dual_law == "mirror_well":
		var wc_d := SpatialRules.get_well_center(st)
		var wr_d := SpatialRules.get_well_radius(st)
		if wc_d.x > -1000.0:
			var wc_g := wc_d + off_y
			draw_circle(wc_g, wr_d, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.08))
			draw_arc(wc_g, wr_d, 0.0, TAU, 56, Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.56), 2.0, true)
		for w_d in lv.get("walls", []):
			var wr_r: Rect2 = w_d["rect"]
			var wt_s: String = str(w_d["wall_type"])
			var in_w := SpatialRulesReactions.is_point_in_mirror_well(lv, st, wr_r.get_center()) if dual_law == "mirror_well" else (wr_r.get_center().distance_to(wc_d) <= wr_d)
			var solid_w := (wt_s == "solid") or (wt_s == "terracotta" and not in_w) or (wt_s == "indigo" and in_w)
			var w_top: Color = Color("#D68F72") if wt_s == "terracotta" else Color("#5F8EA6")
			var w_front: Color = Color("#A86048") if wt_s == "terracotta" else Color("#3D647A")
			var gr_d := Rect2(wr_r.position + off_y, wr_r.size)
			if solid_w:
				y_items.append({"y": gr_d.end.y, "kind": "wall_box", "rect": gr_d, "h": 28.0, "top": w_top, "front": w_front, "ink": pal["ink"], "alpha": 0.96, "hatch": wt_s == "indigo"})
			else:
				draw_rect(gr_d, Color(w_top.r, w_top.g, w_top.b, 0.14))
				draw_rect(gr_d, Color(w_top.r, w_top.g, w_top.b, 0.42), false, 1.3)
	elif dual_law == "mirror_leaf" and mode == "leaf_blind":
		var my_g := 280.0 + off_y.y
		ObliqueDrawKit.draw_dashed_line(self, Vector2(96.0, my_g), Vector2(864.0, my_g), Color(pal["gold"].r, pal["gold"].g, pal["gold"].b, 0.46), 1.8, 10.0)
		for a_ml in st.get("artifacts", []):
			if str(a_ml.get("id", "")) == cid:
				continue
			var m_pos := SpatialRules.reflect_point(a_ml["pos"] as Vector2, "horizontal") + off_y
			draw_circle(m_pos, 22.0, Color(0.92, 0.78, 0.36, 0.18))
			draw_arc(m_pos, 22.0, 0.0, TAU, 28, Color(0.92, 0.78, 0.36, 0.54), 1.6, true)

	# 環境活體細節：石台邊角青苔與細紋（確定性雜湊零抖動）＋水域漣漪與緩游墨錦鯉
	var cid_env: int = int(lv.get("id", 1))
	var moss_c := Color(0.36, 0.52, 0.42, 0.22)
	var crack_c := Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.10)
	for fl_i in range(lv.get("floors", []).size()):
		var fr: Rect2 = lv["floors"][fl_i]
		if fr.size.x < 80.0 or fr.size.y < 60.0:
			continue
		var h_seed := (cid_env * 31 + fl_i * 17) % 100
		var mp1 := fr.position + off_y + Vector2(10.0 + float(h_seed % 14), 8.0 + float((h_seed * 3) % 10))
		draw_circle(mp1, 6.5, moss_c)
		draw_circle(mp1 + Vector2(5.0, 2.5), 4.0, moss_c)
		var cp := fr.position + off_y + Vector2(fr.size.x * 0.25 + float(h_seed % 28), fr.size.y * 0.72)
		draw_line(cp, cp + Vector2(14.0, -5.0), crack_c, 1.0, true)
		draw_line(cp + Vector2(14.0, -5.0), cp + Vector2(22.0, -1.0), crack_c, 1.0, true)
	if lv.has("water_rect"):
		var wr: Rect2 = lv["water_rect"]
		var wc_e := wr.get_center() + off_y
		var rip_t := fmod(_time_sec * 0.42 + float(cid_env) * 0.23, 1.0)
		draw_arc(wc_e + Vector2(-84.0, 12.0), lerpf(6.0, 34.0, rip_t), 0.0, TAU, 28, Color(1.0, 0.98, 0.94, (1.0 - rip_t) * 0.24), 1.2, true)
		for fk in range(2):
			var fa := _time_sec * (0.28 + float(fk) * 0.11) + float(fk) * 2.7 + float(cid_env)
			var kp := wc_e + Vector2(cos(fa) * minf(wr.size.x * 0.28, 120.0), sin(fa * 1.4) * minf(wr.size.y * 0.24, 52.0))
			var kdir := Vector2(-sin(fa), cos(fa * 1.4) * 0.6).normalized()
			var kcol := Color(0.84, 0.36, 0.26, 0.28) if fk == 0 else Color(0.18, 0.26, 0.32, 0.24)
			draw_circle(kp, 3.6, kcol)
			draw_line(kp, kp - kdir * 11.0, kcol, 2.4, true)

	if interactive and is_active and GameState.show_grid_guide:
		var b: Rect2 = lv["bounds"]
		var gc := Color(pal["ink"].r, pal["ink"].g, pal["ink"].b, 0.06)
		var gx := b.position.x
		while gx <= b.end.x:
			draw_line(Vector2(gx, b.position.y) + off_y, Vector2(gx, b.end.y) + off_y, gc, 1.0, true)
			gx += 64.0
		var gy := b.position.y
		while gy <= b.end.y:
			draw_line(Vector2(b.position.x, gy) + off_y, Vector2(b.end.x, gy) + off_y, gc, 1.0, true)
			gy += 64.0

	# 終點機關祭壇
	var goal_g := (lv["goal_pos"] as Vector2) + off_y
	var extra_sanct: Dictionary = {}
	if mode == "fang_yuan" or mode == "grand_synthesis":
		var gpos_l: Vector2 = lv["goal_pos"]
		var gui_a := SpatialRules.find_artifact(st, "gui")
		var ju_a := SpatialRules.find_artifact(st, "ju")
		var ju_rot_on := bool(st.get("ju_rotated", false))
		var m_axis10 := "horizontal" if ju_rot_on else "vertical"
		var gui_ok := false
		var gui_src := Vector2.ZERO
		if cid != "gui" and not gui_a.is_empty():
			var gc: Vector2 = gui_a["pos"]
			var gr := float(gui_a["radius"])
			if gpos_l.distance_to(gc) <= gr:
				gui_ok = true
				gui_src = gc + off_y
			elif mode == "grand_synthesis":
				var gmc := SpatialRules.reflect_point(gc, m_axis10)
				if gpos_l.distance_to(gmc) <= gr:
					gui_ok = true
					gui_src = gmc + off_y
		var ju_ok := false
		var ju_src := Vector2.ZERO
		if ju_rot_on and cid != "ju" and not ju_a.is_empty():
			var jc: Vector2 = ju_a["pos"]
			var jhs := float(ju_a["half_size"])
			if SpatialRules.point_in_rotated_square(gpos_l, jc, jhs, _vis_ju_rot):
				ju_ok = true
				ju_src = jc + off_y
			elif mode == "grand_synthesis":
				var jmc := SpatialRules.reflect_point(jc, m_axis10)
				if SpatialRules.point_in_rotated_square(gpos_l, jmc, jhs, _vis_ju_rot):
					ju_ok = true
					ju_src = jmc + off_y
		extra_sanct = {"gui_ok": gui_ok, "ju_ok": ju_ok}
		if gui_ok:
			ObliqueDrawKit.draw_dashed_line(self, gui_src, goal_g, Color(pal["gui_rim"].r, pal["gui_rim"].g, pal["gui_rim"].b, 0.58), 1.6, 6.0)
		if ju_ok:
			ObliqueDrawKit.draw_dashed_line(self, ju_src, goal_g, Color(pal["ju_rim"].r, pal["ju_rim"].g, pal["ju_rim"].b, 0.58), 1.6, 6.0)

	var wu_elev := lerpf(30.0, 0.0, _vis_wu_blend) if mode == "yin_yang" else 0.0
	var goal_in_wu := false
	var goal_in_wu_end_y := 0.0
	if mode == "yin_yang" and wu_elev > 1.2:
		var gpos_chk: Vector2 = lv["goal_pos"]
		for wr in lv.get("wu_rects", []):
			var r_w: Rect2 = wr
			if r_w.has_point(gpos_chk):
				goal_in_wu = true
				goal_in_wu_end_y = r_w.end.y + off_y.y
				break
	if goal_in_wu:
		y_items.append({
			"y": goal_in_wu_end_y + 0.4,
			"kind": "goal_elevated",
			"pos": goal_g - Vector2(0.0, wu_elev),
			"mode": mode,
			"unlocked": bool(st.get("goal_unlocked", true)),
			"cleared": bool(st.get("cleared", false)),
			"pal": pal,
			"extra": extra_sanct,
		})
	else:
		ObliqueDrawKit.draw_goal_sanctuary(
			self, goal_g, mode,
			bool(st.get("goal_unlocked", true)), bool(st.get("cleared", false)),
			pal, _time_sec, extra_sanct
		)

	# 平置於地面的精雕古器（第肆章被抬升成立牆的太極印石已隨牆體排入 y_items，此處僅畫平置古器）
	var is_wu_pol := (mode == "yin_yang" and str(st.get("polarity", "you")) == "wu")
	var well_ratio := clampf((_vis_well_r - 76.0) / 80.0, 0.0, 1.0)
	for a in st["artifacts"]:
		if str(a["id"]) == cid:
			continue
		if mode == "yin_yang" and _get_artifact_elevation(mode, a) > 1.2:
			continue
		var apos: Vector2 = a["pos"]
		var in_reach := (pickable_id != "" and str(a["id"]) == pickable_id)
		var ashape: String = str(a["shape"])
		var rcol: Color = pal["gold"]
		if ashape in ["circle", "orb"]:
			rcol = pal.get("gui_rim", pal.get("well_rim", pal["gold"]))
		elif ashape == "jade_pylon":
			rcol = pal.get("path_rim", pal["gold"])
		elif ashape == "ginkgo_leaf":
			rcol = pal.get("leaf_rim", pal["gold"])
		else:
			rcol = pal.get("ju_rim", pal["gold"])
		var art_draw_p := apos + off_y
		if absf(tt_ang) > 0.002 and lv.has("turntable"):
			var tt_a_d: Dictionary = lv["turntable"]
			var tt_a_c := (tt_a_d["center"] as Vector2) + off_y
			var tt_a_r := float(tt_a_d.get("radius", 138.0))
			if art_draw_p.distance_to(tt_a_c) <= tt_a_r + 14.0:
				art_draw_p = tt_a_c + (art_draw_p - tt_a_c).rotated(tt_ang)
		if _drop_bounce_t < 1.0 and art_draw_p.distance_to(_drop_bounce_pos) < 8.0:
			var bounce_y := -absf(sin(_drop_bounce_t * PI * 2.0)) * (1.0 - _drop_bounce_t) * 7.5
			art_draw_p.y += bounce_y
		# 所有可踏越之地面圓盤與古器繪於 PASS 1 貼地層，確保行者經過時永不被扁平器物遮蔽身形
		ArtifactDrawKit.draw_artifact(
			self, art_draw_p, a,
			rcol, pal["gold"], pal["accent"], pal["ink"], in_reach, _time_sec, is_wu_pol, _vis_ju_rot, well_ratio
		)

	# 將庭院石燈籠、高柱與東方松梅垂柳全數推入 Y 軸深度排序佇列（第肆章落於無態牆面之燈籠同步抬升）
	for lp in lv.get("lanterns", []):
		var lp_l: Vector2 = lp
		var lp_g := lp_l + off_y
		var lp_sort_y := lp_g.y
		if mode == "yin_yang" and wu_elev > 1.2:
			for wr_l in lv.get("wu_rects", []):
				var rw_l: Rect2 = wr_l
				if rw_l.has_point(lp_l):
					lp_g -= Vector2(0.0, wu_elev)
					lp_sort_y = rw_l.end.y + off_y.y + 0.5
					break
		y_items.append({"y": lp_sort_y, "kind": "lantern", "pos": lp_g, "ink": pal["ink"], "gold": pal["gold"]})

	var p_top: Color = pal.get("wall_top", pal.get("floor_top", Color.WHITE))
	var p_front: Color = pal.get("wall_front", pal.get("floor_side", Color.GRAY))
	for pr in lv.get("pillars", []):
		var r: Rect2 = pr
		var rg := Rect2(r.position + off_y, r.size)
		y_items.append({"y": rg.end.y, "kind": "box", "rect": rg, "h": 38.0, "top": p_top, "front": p_front, "ink": pal["ink"], "win": true, "tiles": false})

	var cid_pc: int = int(lv.get("id", -1))
	var pc_entry: Dictionary = _static_prop_cache.get(cid_pc, {})
	if pc_entry.is_empty():
		var fls_pc: Array = lv.get("floors", [])
		var tr_flags: Array[bool] = []
		for tr_c in lv.get("trees", []):
			tr_flags.append(SpatialRules.point_in_any_rect(tr_c["pos"] as Vector2, fls_pc))
		var st_flag := false
		var sc_c: Dictionary = lv.get("secret_stele", {})
		if not sc_c.is_empty():
			var sl_c: Vector2 = sc_c["pos"]
			st_flag = SpatialRules.point_in_any_rect(sl_c, fls_pc)
			if not st_flag and mode == "yin_yang":
				st_flag = (lv["bounds"] as Rect2).has_point(sl_c)
		pc_entry = {"trees_on_g": tr_flags, "stele_on_g": st_flag}
		if not custom_mode:
			_static_prop_cache[cid_pc] = pc_entry
	var tr_list: Array = lv.get("trees", [])
	var tr_flags_use: Array = pc_entry["trees_on_g"]
	for ti in range(tr_list.size()):
		var tr: Dictionary = tr_list[ti]
		var tp := (tr["pos"] as Vector2) + off_y
		var tr_on_g: bool = bool(tr_flags_use[ti]) if ti < tr_flags_use.size() else false
		y_items.append({"y": tp.y, "kind": "tree", "pos": tp, "tree_kind": str(tr["kind"]), "scale": float(tr["scale"]), "pal": pal, "on_ground": tr_on_g})

	# 隱藏裏謎題「失落殘頁墨碑」推入 Y 軸排序佇列（精準區分陸上石座 vs 雲海／鏡面柔暈懸浮）
	var stele_cfg: Dictionary = lv.get("secret_stele", {})
	if not stele_cfg.is_empty():
		var st_local: Vector2 = stele_cfg["pos"]
		var st_pos := st_local + off_y
		var st_on_ground: bool = bool(pc_entry["stele_on_g"])
		var st_found := bool(st.get("custom_secret_found", false)) if custom_mode else GameState.is_secret_found(int(lv["id"]))
		var st_draw_pos := st_pos
		var st_sort_y := st_pos.y
		if mode == "yin_yang" and wu_elev > 1.2:
			for wr_s in lv.get("wu_rects", []):
				var rw_s: Rect2 = wr_s
				if rw_s.has_point(st_local):
					st_draw_pos = st_pos - Vector2(0.0, wu_elev)
					st_sort_y = rw_s.end.y + off_y.y + 0.5
					break
		y_items.append({"y": st_sort_y, "kind": "secret_stele", "pos": st_draw_pos, "found": st_found, "pal": pal, "on_ground": st_on_ground})


## 行者視覺朝向角度最短弧插值（主動打破 180° 對極死鎖，確保上下左右與斜向反轉皆順暢轉身、絕不倒退滑步）
static func step_visual_facing(cur: Vector2, target: Vector2, delta: float) -> Vector2:
	if target.length_squared() <= 0.0001:
		return cur.normalized() if cur.length_squared() > 0.0001 else Vector2(0.0, -1.0)
	var tgt_n := target.normalized()
	if cur.length_squared() <= 0.0001:
		return tgt_n
	var cur_n := cur.normalized()
	var cur_ang := cur_n.angle()
	var tgt_ang := tgt_n.angle()
	var diff := angle_difference(cur_ang, tgt_ang)
	if absf(diff) > PI - 0.02:
		# 180° 反向轉身：左右反轉優先經由正面（+PI/2）過渡，南北反轉經由側身平滑轉向，永不卡死
		if absf(cur_n.x) >= absf(cur_n.y):
			if cur_n.x >= 0.0:
				diff = PI
			else:
				cur_ang = PI
				diff = -PI
		else:
			diff = PI if cur_ang <= 0.0 else -PI
	var next_ang := cur_ang + diff * (1.0 - exp(-26.0 * delta))
	if absf(angle_difference(next_ang, tgt_ang)) < 0.025:
		return tgt_n
	return Vector2.from_angle(next_ang)
