extends Node
## 東方五聲音階互動聲景與手感擬音引擎（純 16-bit PCM 程式合成，環境／擬音雙分軌音量，全十法專屬音效＋雲頂終章和弦）

const SAMPLE_RATE := 22050
const POOL_SIZE := 10
const PENTATONIC_HZ := [293.66, 329.63, 369.99, 440.00, 493.88, 587.33, 659.25, 739.99, 880.00]

const ALL_STREAM_KEYS: Array[String] = [
	"ui_tick", "ui_confirm", "wind_loop", "water_loop", "ambient_pluck",
	"step_stone", "step_bridge", "pickup", "drop_ok", "drop_blocked",
	"snap_tick", "law_chime", "law_water", "law_bowl", "law_warp",
	"undo", "clear_arpeggio", "summit_chord", "secret_found", "opening_pages",
]

var _sfx: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0
var _wind_player: AudioStreamPlayer
var _water_player: AudioStreamPlayer
var _water_target_db: float = -60.0
var _water_cur_db: float = -60.0
var _ambient_chime_timer: float = 4.5
var _last_chime_idx: int = 2
var _is_gameplay: bool = false
var _has_water: bool = false
var _headless: bool = false
var _rng := RandomNumberGenerator.new()
var _bake_task_id: int = -1
var _abort_bg_bake: bool = false
var _bg_mutex := Mutex.new()
var _bg_baked_buffer: Dictionary = {}


func _ready() -> void:
	_rng.seed = 20261203
	_headless = DisplayServer.get_name() == "headless"
	_bake_immediate_streams()
	_setup_players()
	if GameState != null:
		GameState.settings_changed.connect(_sync_audio_enabled)
	_sync_audio_enabled()
	if not _headless:
		_start_background_bake()


func _exit_tree() -> void:
	_abort_bg_bake = true
	if _bake_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_bake_task_id)
		_bake_task_id = -1


func _process(delta: float) -> void:
	if _headless or not _is_ambient_on():
		return
	# 平滑淡入／淡出水境溪湖底噪
	if _water_player != null and _water_player.stream != null:
		_water_cur_db = lerpf(_water_cur_db, _water_target_db, clampf(delta * 2.2, 0.0, 1.0))
		_water_player.volume_db = _water_cur_db
		if _water_cur_db > -52.0 and not _water_player.playing:
			_water_player.play()
		elif _water_cur_db <= -55.0 and _water_player.playing:
			_water_player.stop()

	# 稀疏柔和五聲風鈴／古琴散音（每 7–13 秒偶發一音，維持靜謐留白與呼吸感）
	_ambient_chime_timer -= delta
	if _ambient_chime_timer <= 0.0:
		_ambient_chime_timer = _rng.randf_range(7.0, 12.5) if _is_gameplay else _rng.randf_range(9.5, 15.0)
		var step_opts: Array[int] = [-2, -1, 1, 2]
		_last_chime_idx = clampi(_last_chime_idx + step_opts[_rng.randi_range(0, step_opts.size() - 1)], 0, 6)
		var pitch_ratio := float(PENTATONIC_HZ[_last_chime_idx]) / 440.0
		_play_one_shot("ambient_pluck", -21.0 if _is_gameplay else -23.5, pitch_ratio, true)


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
	_water_target_db = (-22.5 + amb_db) if (amb_on and _is_gameplay and _has_water) else -60.0
	if _wind_player != null:
		_wind_player.volume_db = (-24.0 if _is_gameplay else -26.5) + amb_db
		if amb_on and _wind_player.stream != null and not _wind_player.playing:
			_wind_player.play()
		elif not amb_on and _wind_player.playing:
			_wind_player.stop()
	if not amb_on and _water_player != null:
		if _water_player.playing:
			_water_player.stop()
		_water_cur_db = -60.0
		_water_player.volume_db = -60.0


func set_environment_context(in_gameplay: bool, has_water: bool) -> void:
	_is_gameplay = in_gameplay
	_has_water = has_water
	_sync_audio_enabled()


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


func play_undo() -> void:
	_play_one_shot("undo", -14.0, _rng.randf_range(0.96, 1.04))


func play_clear_ceremony() -> void:
	_play_one_shot("clear_arpeggio", -7.5, 1.0)


func play_summit_chord() -> void:
	_play_one_shot("summit_chord", -6.5, 1.0)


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


func ensure_all_baked() -> void:
	if _bake_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_bake_task_id)
		_bake_task_id = -1
		_merge_bg_buffer()
	for k in ALL_STREAM_KEYS:
		if not _sfx.has(k):
			_sfx[k] = _synth_stream_by_key(k)
	_attach_loop_streams()


func _setup_players() -> void:
	_wind_player = AudioStreamPlayer.new()
	_wind_player.volume_db = -26.5
	add_child(_wind_player)

	_water_player = AudioStreamPlayer.new()
	_water_player.volume_db = -60.0
	add_child(_water_player)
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
		_merge_bg_buffer()
		if not _sfx.has(key):
			var wav := _synth_stream_by_key(key)
			if wav == null:
				return
			_sfx[key] = wav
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


## 啟動當下僅同步烘焙 2 條超輕量介面回饋音（<15ms），其餘 18 條移交背景執行緒池非阻塞合成
func _bake_immediate_streams() -> void:
	_sfx["ui_tick"] = _synth_stream_by_key("ui_tick")
	_sfx["ui_confirm"] = _synth_stream_by_key("ui_confirm")


func _start_background_bake() -> void:
	if _bake_task_id != -1:
		return
	_abort_bg_bake = false
	_bake_task_id = WorkerThreadPool.add_task(_bake_remaining_worker, false, "SoundScapeBake")


func _bake_remaining_worker() -> void:
	for k in ALL_STREAM_KEYS:
		if _abort_bg_bake:
			return
		if k == "ui_tick" or k == "ui_confirm":
			continue
		var wav := _synth_stream_by_key(k)
		if _abort_bg_bake:
			return
		_bg_mutex.lock()
		_bg_baked_buffer[k] = wav
		_bg_mutex.unlock()
	if not _abort_bg_bake:
		call_deferred("_on_background_bake_done")


func _merge_bg_buffer() -> void:
	_bg_mutex.lock()
	if not _bg_baked_buffer.is_empty():
		for k in _bg_baked_buffer.keys():
			if not _sfx.has(k):
				_sfx[k] = _bg_baked_buffer[k]
		_bg_baked_buffer.clear()
	_bg_mutex.unlock()


func _on_background_bake_done() -> void:
	if _bake_task_id != -1:
		WorkerThreadPool.wait_for_task_completion(_bake_task_id)
		_bake_task_id = -1
	_merge_bg_buffer()
	_attach_loop_streams()
	_sync_audio_enabled()


func _bake_all_streams() -> void:
	ensure_all_baked()


static func _synth_stream_by_key(key: String) -> AudioStreamWAV:
	match key:
		"wind_loop":
			return _synth_wind_loop(3.6, false)
		"water_loop":
			return _synth_wind_loop(3.2, true)
		"ambient_pluck":
			return _synth_guqin_note(440.0, 2.2, 0.48)
		"step_stone":
			return _synth_step(false)
		"step_bridge":
			return _synth_step(true)
		"pickup":
			return _synth_dyad(440.0, 587.33, 0.045, 0.52)
		"drop_ok":
			return _synth_drop(true)
		"drop_blocked":
			return _synth_drop(false)
		"snap_tick":
			return _synth_guqin_note(659.25, 0.14, 0.36)
		"law_chime":
			return _synth_dyad(369.99, 587.33, 0.055, 0.85)
		"law_water":
			return _synth_water_sweep()
		"law_bowl":
			return _synth_singing_bowl(220.0, 1.35)
		"law_warp":
			return _synth_warp_whoosh()
		"undo":
			return _synth_undo_brush()
		"clear_arpeggio":
			return _synth_clear_arpeggio()
		"summit_chord":
			return _synth_summit_chord()
		"secret_found":
			return _synth_secret_chime()
		"opening_pages":
			return _synth_opening_pages()
		"ui_tick":
			return _synth_guqin_note(587.33, 0.07, 0.28)
		"ui_confirm":
			return _synth_dyad(329.63, 493.88, 0.04, 0.48)
		_:
			return null


static func _pack_wav(samples: PackedFloat32Array, loop_audio: bool = false) -> AudioStreamWAV:
	var n := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in range(n):
		var s := clampi(int(round(clampf(samples[i], -0.98, 0.98) * 32767.0)), -32768, 32767)
		bytes.encode_s16(i * 2, s)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	if loop_audio:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = n
	return wav


static func _synth_guqin_note(freq: float, dur: float, gain: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(freq * 13.0)
	var lp := 0.0
	for i in range(n):
		var t := float(i) / sr
		var env := minf(1.0, t / 0.005) * exp(-t * (2.6 / maxf(0.18, dur * 0.72)))
		var tone := sin(TAU * freq * t) * 0.68
		tone += sin(TAU * freq * 2.0 * t + 0.3) * 0.24 * exp(-t * 4.5)
		tone += sin(TAU * freq * 3.0 * t) * 0.08 * exp(-t * 8.5)
		var pluck := 0.0
		if t < 0.014:
			lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.35)
			pluck = lp * (1.0 - t / 0.014) * 0.32
		out[i] = (tone + pluck) * env * gain
	return _pack_wav(out)


static func _synth_dyad(f1: float, f2: float, delay_s: float, dur: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	for i in range(n):
		var t := float(i) / sr
		var e1 := minf(1.0, t / 0.004) * exp(-t * 6.0)
		var v := (sin(TAU * f1 * t) * 0.65 + sin(TAU * f1 * 2.0 * t) * 0.22 * exp(-t * 10.0)) * e1
		if t >= delay_s:
			var t2 := t - delay_s
			var e2 := minf(1.0, t2 / 0.004) * exp(-t2 * 5.0)
			v += (sin(TAU * f2 * t2) * 0.72 + sin(TAU * f2 * 2.0 * t2) * 0.24 * exp(-t2 * 9.0)) * e2
		out[i] = v * 0.42
	return _pack_wav(out)


static func _synth_step(on_bridge: bool) -> AudioStreamWAV:
	var dur := 0.075 if on_bridge else 0.055
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 808 if on_bridge else 404
	var lp := 0.0
	for i in range(n):
		var t := float(i) / sr
		var env := minf(1.0, t / 0.003) * exp(-t * (42.0 if on_bridge else 58.0))
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.16 if on_bridge else 0.22)
		var f0 := 220.0 if on_bridge else 135.0
		var body := sin(TAU * f0 * exp(-t * 9.0) * t) * (0.45 if on_bridge else 0.36)
		var ring := sin(TAU * 520.0 * t) * 0.14 * exp(-t * 36.0) if on_bridge else 0.0
		out[i] = (lp * 0.55 + body + ring) * env * 0.42
	return _pack_wav(out)


static func _synth_drop(valid: bool) -> AudioStreamWAV:
	var dur := 0.48 if valid else 0.11
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	for i in range(n):
		var t := float(i) / sr
		var atk := minf(1.0, t / 0.004)
		if valid:
			var thud := sin(TAU * (146.83 * exp(-t * 6.0) + 78.0) * t) * exp(-t * 16.0) * 0.52
			var chime := (sin(TAU * 369.99 * t) * 0.34 + sin(TAU * 739.99 * t) * 0.14) * exp(-t * 5.8)
			out[i] = (thud + chime) * atk * 0.55
		else:
			var knock := (sin(TAU * 112.0 * t) * 0.65 + sin(TAU * 162.0 * t) * 0.35) * exp(-t * 32.0)
			out[i] = knock * atk * 0.48
	return _pack_wav(out)


static func _synth_water_sweep() -> AudioStreamWAV:
	var dur := 0.82
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 771
	var lp := 0.0
	var hp_prev := 0.0
	for i in range(n):
		var t := float(i) / sr
		var env := sin(PI * clampf(t / dur, 0.0, 1.0))
		var raw := rng.randf_range(-1.0, 1.0)
		var cut := lerpf(0.06, 0.24, sin(PI * clampf(t / dur, 0.0, 1.0)))
		lp = lerpf(lp, raw, cut)
		var bp := lp - hp_prev * 0.72
		hp_prev = lerpf(hp_prev, lp, 0.05)
		var drop_tone := sin(TAU * lerpf(330.0, 587.33, t / dur) * t) * exp(-t * 5.2) * 0.28
		out[i] = (bp * 0.45 * env + drop_tone) * 0.52
	return _pack_wav(out)


static func _synth_singing_bowl(base_hz: float, dur: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	for i in range(n):
		var t := float(i) / sr
		var env := minf(1.0, t / 0.025) * exp(-t * 2.4)
		var beat := 1.0 + 0.14 * sin(TAU * 3.4 * t)
		var v := sin(TAU * base_hz * t) * 0.54
		v += sin(TAU * base_hz * 2.005 * t) * 0.26 * exp(-t * 1.4)
		v += sin(TAU * base_hz * 2.99 * t) * 0.14 * exp(-t * 3.2)
		out[i] = v * beat * env * 0.48
	return _pack_wav(out)


static func _synth_warp_whoosh() -> AudioStreamWAV:
	var dur := 0.62
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / sr
		var u := t / dur
		var hz := lerpf(240.0, 660.0, u * u)
		phase += TAU * hz / sr
		var env := sin(PI * clampf(u, 0.0, 1.0)) * exp(-t * 1.8)
		out[i] = (sin(phase) * 0.55 + sin(phase * 1.5) * 0.25) * env * 0.46
	return _pack_wav(out)


static func _synth_undo_brush() -> AudioStreamWAV:
	var dur := 0.18
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 319
	var lp := 0.0
	for i in range(n):
		var t := float(i) / sr
		var u := t / dur
		var env := pow(u, 0.7) * (1.0 - u) * 2.6
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lerpf(0.08, 0.28, u))
		var tone := sin(TAU * lerpf(420.0, 293.66, u) * t) * 0.22
		out[i] = (lp * 0.42 + tone) * env * 0.45
	return _pack_wav(out)


static func _synth_clear_arpeggio() -> AudioStreamWAV:
	var dur := 2.4
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var notes := [293.66, 369.99, 440.00, 587.33, 659.25, 880.00]
	var starts := [0.0, 0.13, 0.27, 0.42, 0.58, 0.76]
	for i in range(n):
		var t := float(i) / sr
		var acc := 0.0
		for k in range(notes.size()):
			var st: float = starts[k]
			if t >= st:
				var dt := t - st
				var hz: float = notes[k]
				var env := minf(1.0, dt / 0.010) * exp(-dt * 1.85)
				var w := 0.34 if k == notes.size() - 1 else 0.24
				acc += (sin(TAU * hz * dt) * 0.70 + sin(TAU * hz * 2.002 * dt) * 0.22 * exp(-dt * 2.6) + sin(TAU * hz * 0.5 * dt) * 0.14) * env * w
		out[i] = clampf(acc * 0.72, -0.92, 0.92)
	return _pack_wav(out)


## 雲頂終章專屬七聲共振和弦（低音古鐘＋五聲雲琴上行展開＋泛音金鈴，營造豁然開朗的歸途情感高潮）
static func _synth_summit_chord() -> AudioStreamWAV:
	var dur := 3.2
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var notes := [146.83, 220.00, 293.66, 369.99, 440.00, 587.33, 880.00]
	var starts := [0.0, 0.08, 0.20, 0.34, 0.50, 0.68, 0.90]
	for i in range(n):
		var t := float(i) / sr
		var acc := 0.0
		for k in range(notes.size()):
			var st: float = starts[k]
			if t >= st:
				var dt := t - st
				var hz: float = notes[k]
				var atk := minf(1.0, dt / 0.022)
				var dec := exp(-dt * (0.92 if k < 2 else 1.28))
				var shimmer := 1.0 + 0.08 * sin(TAU * 2.6 * dt)
				var w := 0.28 if k == 0 or k == 6 else 0.19
				acc += (sin(TAU * hz * dt) * 0.68 + sin(TAU * hz * 2.003 * dt) * 0.22 * exp(-dt * 1.9) + sin(TAU * hz * 3.0 * dt) * 0.08 * exp(-dt * 3.5)) * atk * dec * shimmer * w
		out[i] = clampf(acc * 0.74, -0.92, 0.92)
	return _pack_wav(out)


static func _synth_secret_chime() -> AudioStreamWAV:
	var dur := 1.85
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var notes := [659.25, 739.99, 880.00, 1174.66]
	var starts := [0.0, 0.09, 0.20, 0.34]
	for i in range(n):
		var t := float(i) / sr
		var acc := 0.0
		for k in range(notes.size()):
			var st: float = starts[k]
			if t >= st:
				var dt := t - st
				var hz: float = notes[k]
				var env := minf(1.0, dt / 0.006) * exp(-dt * 2.3)
				acc += (sin(TAU * hz * dt) * 0.65 + sin(TAU * hz * 2.004 * dt) * 0.28 * exp(-dt * 3.0)) * env * 0.28
		out[i] = clampf(acc * 0.78, -0.90, 0.90)
	return _pack_wav(out)


static func _synth_opening_pages() -> AudioStreamWAV:
	var dur := 2.2
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var sr := float(SAMPLE_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1001
	var lp := 0.0
	var notes := [440.00, 493.88, 587.33, 739.99]
	var starts := [0.18, 0.48, 0.85, 1.24]
	for i in range(n):
		var t := float(i) / sr
		var gust := sin(PI * clampf(t / 1.45, 0.0, 1.0)) * 0.24
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.12)
		var acc := lp * gust
		for k in range(notes.size()):
			var st: float = starts[k]
			if t >= st:
				var dt := t - st
				var hz: float = notes[k]
				var env := minf(1.0, dt / 0.012) * exp(-dt * 2.1)
				acc += (sin(TAU * hz * dt) * 0.68 + sin(TAU * hz * 2.0 * dt) * 0.20) * env * 0.22
		out[i] = clampf(acc * 0.72, -0.90, 0.90)
	return _pack_wav(out)


static func _synth_wind_loop(dur: float, watery: bool) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var raw := PackedFloat32Array()
	raw.resize(n)
	var sr := float(SAMPLE_RATE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 909 if watery else 505
	var lp1 := 0.0
	var lp2 := 0.0
	var hp := 0.0
	for i in range(n):
		var t := float(i) / sr
		var r := rng.randf_range(-1.0, 1.0)
		var lfo := 0.72 + 0.28 * sin(TAU * t / dur)
		if watery:
			lp1 = lerpf(lp1, r, 0.20)
			hp = lerpf(hp, lp1, 0.04)
			var shimmer := (lp1 - hp) * (0.76 + 0.24 * sin(TAU * 2.0 * t / dur))
			raw[i] = shimmer * 0.34 * lfo
		else:
			lp1 = lerpf(lp1, r, 0.06)
			lp2 = lerpf(lp2, lp1, 0.04)
			raw[i] = lp2 * 0.62 * lfo
	var xfade := mini(n / 6, int(0.45 * sr))
	var out := raw.duplicate()
	for i in range(xfade):
		var w := float(i) / float(xfade)
		out[i] = lerpf(raw[n - xfade + i], raw[i], w)
	out.resize(n - xfade)
	return _pack_wav(out, true)
