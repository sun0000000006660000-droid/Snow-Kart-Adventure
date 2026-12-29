extends Node
var sfx_players: Dictionary = { }
var music_player: AudioStreamPlayer
var engine_player: AudioStreamPlayer
var drift_player: AudioStreamPlayer
var sfx_volume: float = 0.85
var music_volume: float = 0.65
var muted: bool = false
const SFX_PATHS: = { "coin": ["res://assets/audio/coin.wav", "res://assets/audio/coin.ogg"], "crystal": ["res://assets/audio/crystal.wav", "res://assets/audio/crystal.ogg"], "boost": ["res://assets/audio/boost.ogg", "res://assets/audio/boost.wav"], "collision": ["res://assets/audio/collision.wav", "res://assets/audio/collision.ogg"], "jump": ["res://assets/audio/jump.wav", "res://assets/audio/jump.ogg"], "countdown": ["res://assets/audio/countdown.wav", "res://assets/audio/countdown.ogg"], "go": ["res://assets/audio/go.wav", "res://assets/audio/go.ogg"], "victory": ["res://assets/audio/victory.wav", "res://assets/audio/victory.ogg"], "defeat": ["res://assets/audio/collision.wav", "res://assets/audio/defeat.ogg"], "ui_click": ["res://assets/audio/ui_click.wav", "res://assets/audio/ui_click.ogg"], }
const MUSIC_PATHS: = { "menu": "res://assets/audio/music_menu.ogg", "race": "res://assets/audio/music_race.ogg", }
func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	engine_player = AudioStreamPlayer.new()
	add_child(engine_player)
	var eng_stream: = _load_first_existing(["res://assets/audio/engine_loop.wav", "res://assets/audio/engine_loop.ogg"])
	if eng_stream != null:
		_enable_loop(eng_stream)
		engine_player.stream = eng_stream
	drift_player = AudioStreamPlayer.new()
	add_child(drift_player)
	var drf_stream: = _load_first_existing(["res://assets/audio/drift.wav"])
	if drf_stream != null:
		_enable_loop(drf_stream)
		drift_player.stream = drf_stream
	for key in SFX_PATHS.keys():
		var st: = _load_first_existing(SFX_PATHS[key])
		if st != null:
			var p: = AudioStreamPlayer.new()
			p.stream = st
			add_child(p)
			sfx_players[key] = p
	var settings: Dictionary = SaveManager.data.get("settings", { })
	sfx_volume = float(settings.get("sfx_volume", 0.85))
	music_volume = float(settings.get("music_volume", 0.65))
	muted = bool(settings.get("muted", false))
	_apply_volumes()
func _load_first_existing(candidates: Array) -> AudioStream:
	for path in candidates:
		if ResourceLoader.exists(str(path)):
			var s = load(str(path))
			if s is AudioStream:
				return s
	return null
func _enable_loop(stream: AudioStream) -> void:
	if stream is AudioStreamWAV:
		var w: = stream as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	elif stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
func has_audio_assets() -> bool:
	return (engine_player != null and engine_player.stream != null) or not sfx_players.is_empty()
func set_volumes(new_sfx: float, new_music: float, is_muted: bool) -> void:
	sfx_volume = clampf(new_sfx, 0.0, 1.0)
	music_volume = clampf(new_music, 0.0, 1.0)
	muted = is_muted
	SaveManager.data["settings"]["sfx_volume"] = sfx_volume
	SaveManager.data["settings"]["music_volume"] = music_volume
	SaveManager.data["settings"]["muted"] = muted
	SaveManager.save_game()
	_apply_volumes()
func _apply_volumes() -> void:
	var m_db: = -80.0 if (muted or music_volume <= 0.001) else linear_to_db(music_volume)
	music_player.volume_db = m_db
	var s_db: = -80.0 if (muted or sfx_volume <= 0.001) else linear_to_db(sfx_volume)
	for p in sfx_players.values():
		p.volume_db = s_db
	engine_player.volume_db = s_db - 9.0
	drift_player.volume_db = s_db - 7.0
func play_sfx(key: String) -> void:
	if muted or not sfx_players.has(key):
		return
	var p: AudioStreamPlayer = sfx_players[key]
	if p.stream != null:
		p.play()
func play_music(track_key: String) -> void:
	if not MUSIC_PATHS.has(track_key):
		return
	var path: String = MUSIC_PATHS[track_key]
	if not ResourceLoader.exists(path):
		return
	var stream: = load(path)
	if music_player.stream != stream:
		music_player.stream = stream
	if not muted and not music_player.playing:
		music_player.play()
func update_engine(speed_ratio: float, active: bool) -> void:
	if engine_player.stream == null or muted or not active:
		if engine_player.playing:
			engine_player.stop()
		return
	var pitch: = clampf(0.76 + speed_ratio * 0.96, 0.76, 1.85)
	engine_player.pitch_scale = lerp(engine_player.pitch_scale, pitch, 0.18)
	var base_db: = linear_to_db(max(0.001, sfx_volume))
	engine_player.volume_db = base_db - 11.0 + clampf(speed_ratio, 0.0, 1.0) * 5.0
	if not engine_player.playing:
		engine_player.play()
func update_drift(drifting_active: bool) -> void:
	if drift_player.stream == null or muted or not drifting_active:
		if drift_player.playing:
			drift_player.stop()
		return
	if not drift_player.playing:
		drift_player.play()
