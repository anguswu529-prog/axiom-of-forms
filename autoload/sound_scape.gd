extends Node
## 東方五聲音階互動聲景與手感擬音引擎（預烘焙 25 軌 16-bit PCM 音訊資產＋4 軌 OGG 雙唱盤自適應濾波背景樂）

const POOL_SIZE := 10
const PENTATONIC_HZ := [293.66, 329.63, 369.99, 440.00, 493.88, 587.33, 659.25, 739.99, 880.00]
const MOOD_SCALES: Dictionary = {
	"dawn": [293.66, 329.63, 369.99, 440.00, 493.88, 587.33, 659.25, 739.99, 880.00],
	"twilight": [261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 587.33, 659.25, 783.99],
	"act2": [246.94, 293.66, 329.63, 369.99, 440.00, 493.88, 587.33, 659.25, 739.99],
	"act3_mist": [220.00, 261.63, 293.66, 329.63, 392.00, 440.00, 523.25, 587.33, 659.25],
	"act4_void": [277.18, 329.63, 369.99, 440.00, 493.88, 554.37, 659.25, 739.99, 880.00],
	"celestial": [329.63, 369.99, 440.00, 493.88, 587.33, 659.25, 739.99, 880.00, 987.77],
}
var _mood_key: String = "dawn"

const ALL_STREAM_KEYS: Array[String] = [
	"ui_tick", "ui_confirm", "wind_loop", "water_loop", "ambient_pluck",
	"step_stone", "step_bridge", "pickup", "drop_ok", "drop_blocked",
	"snap_tick", "law_chime", "law_water", "law_bowl", "law_warp",
	"undo", "clear_arpeggio", "summit_chord", "secret_found", "opening_pages",
	"sfx_turntable_stone", "sfx_monolith_slide",
	"sfx_censer_anchor", "sfx_sun_ignite", "sfx_taiji_invert",
]
const BGM_TRACK_FILES: Dictionary = {
	"act1": "bgm_act1_dawn",
	"act2": "bgm_act2_mirror",
	"act3": "bgm_act3_celestial",
	"summit": "bgm_summit_dawn",
}
const BGM_BASE_DB := -11.5
const BGM_CROSSFADE_SPEED := 0.48

var _sfx: Dictionary = {}
var _bgm_streams: Dictionary = {}
var _bgm_decks: Array[AudioStreamPlayer] = []
var _bgm_deck_gains: Array[float] = [0.0, 0.0]
var _bgm_active_deck: int = 0
var _bgm_cur_track: String = ""
var _bgm_lpf: AudioEffectLowPassFilter = null
var _bgm_lpf_target_hz: float = 20500.0
var _bgm_lpf_cur_hz: float = 20500.0
var _pool: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0
var _wind_player: AudioStreamPlayer
var _water_player: AudioStreamPlayer
var _water_target_db: float = -60.0
var _water_cur_db: float = -60.0
var _ambient_chime_timer: float = 4.5
var _bgm_phrase_timer: float = 2.6
var _bgm_bowl_timer: float = 11.0
var _bgm_phrase_step: int = 0
var _last_chime_idx: int = 2
const BGM_MOTIFS: Array = [
	[0, 2, 4, 3],
	[4, 5, 4, 2],
	[2, 3, 5, 6],
	[5, 4, 2, 0],
]
var _is_gameplay: bool = false
var _has_water: bool = false
var _headless: bool = false
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20261203
	_headless = DisplayServer.get_name() == "headless"
	ensure_all_baked()
	_setup_players()
	if GameState != null:
		GameState.settings_changed.connect(_sync_audio_enabled)
	_sync_audio_enabled()


func _process(delta: float) -> void:
	if _headless or not _is_ambient_on():
		return
	if _water_player != null and _water_player.stream != null:
		_water_cur_db = lerpf(_water_cur_db, _water_target_db, clampf(delta * 2.2, 0.0, 1.0))
		_water_player.volume_db = _water_cur_db
		if _water_cur_db > -52.0 and not _water_player.playing:
			_water_player.play()
		elif _water_cur_db <= -55.0 and _water_player.playing:
			_water_player.stop()

	# 雙軌立體聲 OGG 正式配樂平滑淡入淡出（Crossfade）＋自適應低通濾波（暫停／俯瞰柔化呼吸感）
	if _bgm_lpf != null and absf(_bgm_lpf_cur_hz - _bgm_lpf_target_hz) > 15.0:
		_bgm_lpf_cur_hz = lerpf(_bgm_lpf_cur_hz, _bgm_lpf_target_hz, clampf(delta * 6.5, 0.0, 1.0))
		_bgm_lpf.cutoff_hz = _bgm_lpf_cur_hz
	if not _bgm_streams.is_empty() and _bgm_decks.size() == 2:
		var amb_db := _ambient_offset_db()
		var base_db := (BGM_BASE_DB if _is_gameplay else (BGM_BASE_DB - 2.8)) + amb_db
		for i in range(2):
			var tgt := 1.0 if (i == _bgm_active_deck and _bgm_cur_track != "") else 0.0
			_bgm_deck_gains[i] = move_toward(_bgm_deck_gains[i], tgt, delta * BGM_CROSSFADE_SPEED)
			var g := _bgm_deck_gains[i]
			var deck := _bgm_decks[i]
			if g > 0.002 and deck.stream != null:
				deck.volume_db = base_db + linear_to_db(g)
				if not deck.playing:
					deck.play()
			elif g <= 0.002 and deck.playing:
				deck.stop()
				deck.volume_db = -60.0
		return

	var scale: Array = MOOD_SCALES.get(_mood_key, PENTATONIC_HZ)
	_ambient_chime_timer -= delta
	if _ambient_chime_timer <= 0.0:
		_ambient_chime_timer = _rng.randf_range(6.0, 10.5) if _is_gameplay else _rng.randf_range(9.0, 14.0)
		var step_opts: Array[int] = [-2, -1, 1, 2]
		_last_chime_idx = clampi(_last_chime_idx + step_opts[_rng.randi_range(0, step_opts.size() - 1)], 0, 6)
		var pitch_ratio := float(scale[_last_chime_idx]) / 440.0
		_play_one_shot("ambient_pluck", -21.0 if _is_gameplay else -23.5, pitch_ratio, true)

	# 動態三軌東方五聲環境配樂（依五幕境域情緒動態切換六大調式：晨曦／暮霧／雙法／天機／太虛／星海極境）
	if _is_gameplay:
		_bgm_phrase_timer -= delta
		if _bgm_phrase_timer <= 0.0:
			var motif: Array = BGM_MOTIFS[(_bgm_phrase_step / 4) % BGM_MOTIFS.size()]
			var note_idx: int = int(motif[_bgm_phrase_step % 4])
			_bgm_phrase_step += 1
			var is_rest := (_bgm_phrase_step % 4) == 0
			var tempo_mul := 1.0
			match _mood_key:
				"act2": tempo_mul = 0.86
				"act3_mist": tempo_mul = 0.94
				"act4_void": tempo_mul = 0.82
				"celestial": tempo_mul = 1.12
			_bgm_phrase_timer = (_rng.randf_range(3.8, 5.4) if is_rest else _rng.randf_range(0.85, 1.35)) * tempo_mul
			var p_ratio := float(scale[clampi(note_idx, 0, scale.size() - 1)]) / 440.0
			_play_one_shot("ambient_pluck", -24.5, p_ratio, true)
		_bgm_bowl_timer -= delta
		if _bgm_bowl_timer <= 0.0:
			_bgm_bowl_timer = _rng.randf_range(11.5, 16.5) if _mood_key in ["act2", "act4_void"] else _rng.randf_range(13.5, 19.5)
			var bowl_p := (0.667 if _mood_key in ["act2", "act3_mist"] else (0.625 if _mood_key == "act4_void" else 0.75)) if (_bgm_phrase_step % 8 < 4) else 0.50
			_play_one_shot("law_bowl", -27.5, bowl_p, true)


func _is_ambient_on() -> bool:
	return GameState == null or GameState.ambient_volume > 0.01


func _is_sfx_on() -> bool:
	return GameState == null or GameState.sfx_volume > 0.01


func _ambient_offset_db() -> float:
	if GameState == null:
		return 0.0
	return linear_to_db(clampf(GameState.ambient_volume, 0.001, 1.0))


func _sfx_offset_db() -> float:
	if GameState == null:
		return 0.0
	return linear_to_db(clampf(GameState.sfx_volume, 0.001, 1.0))


func _sync_audio_enabled() -> void:
	if _headless:
		return
	var amb_on := _is_ambient_on()
	var amb_db := _ambient_offset_db()
	var has_ogg := not _bgm_streams.is_empty()
	_water_target_db = ((-24.5 if has_ogg else -22.5) + amb_db) if (amb_on and _is_gameplay and _has_water) else -60.0
	if _wind_player != null:
		var wind_base := (-31.5 if _is_gameplay else -33.5) if has_ogg else (-24.0 if _is_gameplay else -26.5)
		_wind_player.volume_db = wind_base + amb_db
		if amb_on and _wind_player.stream != null and not _wind_player.playing:
			_wind_player.play()
		elif not amb_on and _wind_player.playing:
			_wind_player.stop()
	if not amb_on:
		for i in range(_bgm_decks.size()):
			_bgm_deck_gains[i] = 0.0
			if _bgm_decks[i].playing:
				_bgm_decks[i].stop()
			_bgm_decks[i].volume_db = -60.0
	elif has_ogg and _bgm_cur_track == "":
		_switch_bgm_track(_resolve_bgm_track_for_mood(_mood_key))
	if not amb_on and _water_player != null:
		if _water_player.playing:
			_water_player.stop()
		_water_cur_db = -60.0
		_water_player.volume_db = -60.0


func set_environment_context(in_gameplay: bool, has_water: bool) -> void:
	_is_gameplay = in_gameplay
	_has_water = has_water
	set_bgm_muffle("normal" if in_gameplay else "paused")
	_sync_audio_enabled()


func set_bgm_muffle(mode: String) -> void:
	match mode:
		"paused":
			_bgm_lpf_target_hz = 2400.0
		"overview":
			_bgm_lpf_target_hz = 5400.0
		_:
			_bgm_lpf_target_hz = 20500.0


func _resolve_bgm_track_for_mood(mood: String) -> String:
	match mood:
		"act2":
			return "act2"
		"act3_mist", "act4_void":
			return "act3"
		"celestial":
			return "summit"
		_:
			return "act1"


func _switch_bgm_track(track_key: String) -> void:
	if _headless or _bgm_streams.is_empty() or _bgm_decks.size() < 2:
		return
	if track_key == _bgm_cur_track and _bgm_decks[_bgm_active_deck].playing:
		return
	if not _bgm_streams.has(track_key):
		return
	_bgm_cur_track = track_key
	var next_idx := 1 - _bgm_active_deck
	_bgm_active_deck = next_idx
	var next_deck := _bgm_decks[next_idx]
	if not _is_ambient_on():
		next_deck.stream = _bgm_streams[track_key]
		_bgm_deck_gains[0] = 0.0
		_bgm_deck_gains[1] = 0.0
		return
	if next_deck.stream == _bgm_streams[track_key] and next_deck.playing and _bgm_deck_gains[next_idx] > 0.002:
		return
	next_deck.stream = _bgm_streams[track_key]
	_bgm_deck_gains[next_idx] = 0.01
	next_deck.volume_db = minf(-50.0, BGM_BASE_DB + _ambient_offset_db() + linear_to_db(0.01))
	next_deck.play()


func set_realm_mood(chapter_id: int) -> void:
	if chapter_id >= 29 or chapter_id in [19, 20]:
		_mood_key = "celestial"
	elif chapter_id >= 26:
		_mood_key = "act4_void"
	elif chapter_id >= 21:
		_mood_key = "act3_mist"
	elif chapter_id >= 11:
		_mood_key = "act2"
	elif chapter_id >= 6:
		_mood_key = "twilight"
	else:
		_mood_key = "dawn"
	_switch_bgm_track(_resolve_bgm_track_for_mood(_mood_key))


func play_footstep(on_bridge: bool = false) -> void:
	var key := "step_bridge" if on_bridge else "step_stone"
	_play_one_shot(key, -19.5 if on_bridge else -21.0, _rng.randf_range(0.91, 1.09))


func play_pickup() -> void:
	_play_one_shot("pickup", -11.5, _rng.randf_range(0.97, 1.04))


func play_drop(valid: bool) -> void:
	if valid:
		_play_one_shot("drop_ok", -11.0, _rng.randf_range(0.96, 1.04))
	else:
		_play_one_shot("drop_blocked", -12.5, _rng.randf_range(0.94, 1.06))


func play_snap_tick() -> void:
	_play_one_shot("snap_tick", -18.5, _rng.randf_range(0.98, 1.03))


## 全十法專屬音效精準路由（供主線與工坊統一呼叫，並可由測試驗證映射正確性）
static func resolve_law_sfx_key(mode: String) -> String:
	match mode:
		"mirror_moon", "tide_stones":
			return "law_water"
		"yin_yang", "leaf_blind":
			return "law_bowl"
		"wormhole_fold", "split_unite":
			return "law_warp"
		_:
			return "law_chime"


func play_law_action(mode: String) -> void:
	var key := resolve_law_sfx_key(mode)
	var base_db := -10.0 if key == "law_water" else -10.5
	_play_one_shot(key, base_db, _rng.randf_range(0.97, 1.04))


func play_turntable_stone() -> void:
	_play_one_shot("sfx_turntable_stone", -8.5, _rng.randf_range(0.96, 1.04))


func play_monolith_slide() -> void:
	_play_one_shot("sfx_monolith_slide", -9.5, _rng.randf_range(0.96, 1.05))


func play_censer_anchor() -> void:
	_play_one_shot("sfx_censer_anchor", -8.5, _rng.randf_range(0.96, 1.04))


func play_sun_ignite() -> void:
	_play_one_shot("sfx_sun_ignite", -9.0, _rng.randf_range(0.97, 1.04))


func play_taiji_invert() -> void:
	_play_one_shot("sfx_taiji_invert", -9.0, _rng.randf_range(0.97, 1.04))


func play_undo() -> void:
	_play_one_shot("undo", -14.0, _rng.randf_range(0.96, 1.04))


func play_clear_ceremony() -> void:
	_play_one_shot("clear_arpeggio", -7.5, 1.0)


func play_summit_chord() -> void:
	_play_one_shot("summit_chord", -6.5, 1.0)
	_mood_key = "celestial"
	_switch_bgm_track("summit")


func play_secret_found() -> void:
	_play_one_shot("secret_found", -8.5, 1.0)


func play_opening_pages() -> void:
	_play_one_shot("opening_pages", -10.0, 1.0)


func play_ui_move() -> void:
	_play_one_shot("ui_tick", -20.0, _rng.randf_range(0.96, 1.06))


func play_ui_confirm() -> void:
	_play_one_shot("ui_confirm", -14.0, 1.0)


func get_baked_stream_count() -> int:
	ensure_all_baked()
	return _sfx.size()


func get_bgm_track_count() -> int:
	ensure_all_baked()
	return _bgm_streams.size()


func ensure_all_baked() -> void:
	for k in ALL_STREAM_KEYS:
		if _sfx.has(k):
			continue
		var res_path := "res://assets/audio/%s.wav" % k
		if ResourceLoader.exists(res_path):
			var wav := load(res_path) as AudioStreamWAV
			if wav != null:
				if k == "wind_loop" or k == "water_loop":
					wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
					wav.loop_begin = 0
					wav.loop_end = int(round(wav.get_length() * float(wav.mix_rate)))
				_sfx[k] = wav
	for tk in BGM_TRACK_FILES.keys():
		if _bgm_streams.has(tk):
			continue
		var ogg_path := "res://assets/audio/bgm/%s.ogg" % str(BGM_TRACK_FILES[tk])
		if ResourceLoader.exists(ogg_path):
			var ogg := load(ogg_path)
			if ogg is AudioStreamOggVorbis:
				(ogg as AudioStreamOggVorbis).loop = true
				_bgm_streams[tk] = ogg
	_attach_loop_streams()


func _setup_players() -> void:
	_wind_player = AudioStreamPlayer.new()
	_wind_player.volume_db = -26.5
	add_child(_wind_player)

	_water_player = AudioStreamPlayer.new()
	_water_player.volume_db = -60.0
	add_child(_water_player)

	var bgm_bus_name := "Master"
	if not _headless:
		var bi := AudioServer.get_bus_index("BGM")
		if bi < 0:
			AudioServer.add_bus()
			bi = AudioServer.bus_count - 1
			AudioServer.set_bus_name(bi, "BGM")
			AudioServer.set_bus_send(bi, "Master")
		bgm_bus_name = "BGM"
		if AudioServer.get_bus_effect_count(bi) == 0:
			_bgm_lpf = AudioEffectLowPassFilter.new()
			_bgm_lpf.cutoff_hz = 20500.0
			_bgm_lpf.resonance = 0.5
			AudioServer.add_bus_effect(bi, _bgm_lpf)
		else:
			var eff := AudioServer.get_bus_effect(bi, 0)
			if eff is AudioEffectLowPassFilter:
				_bgm_lpf = eff as AudioEffectLowPassFilter

	_bgm_decks.clear()
	for _d in range(2):
		var deck := AudioStreamPlayer.new()
		deck.bus = bgm_bus_name
		deck.volume_db = -60.0
		add_child(deck)
		_bgm_decks.append(deck)
	_attach_loop_streams()

	for _i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)


func _attach_loop_streams() -> void:
	if _wind_player != null and _wind_player.stream == null and _sfx.has("wind_loop"):
		_wind_player.stream = _sfx["wind_loop"]
	if _water_player != null and _water_player.stream == null and _sfx.has("water_loop"):
		_water_player.stream = _sfx["water_loop"]


func _play_one_shot(key: String, vol_db: float, pitch: float, is_ambient_track: bool = false) -> void:
	if _headless or _pool.is_empty():
		return
	if is_ambient_track and not _is_ambient_on():
		return
	if (not is_ambient_track) and not _is_sfx_on():
		return
	if not _sfx.has(key):
		return
	var p: AudioStreamPlayer = null
	for i in range(_pool.size()):
		var cand: AudioStreamPlayer = _pool[(_pool_cursor + i) % _pool.size()]
		if not cand.playing:
			p = cand
			_pool_cursor = (_pool_cursor + i + 1) % _pool.size()
			break
	if p == null:
		p = _pool[_pool_cursor]
		_pool_cursor = (_pool_cursor + 1) % _pool.size()
	p.stream = _sfx[key]
	p.volume_db = vol_db + (_ambient_offset_db() if is_ambient_track else _sfx_offset_db())
	p.pitch_scale = pitch
	p.play()
