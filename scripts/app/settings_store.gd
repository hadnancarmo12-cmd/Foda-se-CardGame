extends Node

const PATH := "user://settings.cfg"

var music_volume: float = 0.8
var sfx_volume: float = 0.8
var voice_volume: float = 0.8
var falas_enabled: bool = true
var emotes_enabled: bool = true
var quality: String = "media"

func _ready() -> void:
	load_from_disk()
	apply_audio()

func load_from_disk() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	music_volume = float(cfg.get_value("audio", "music", music_volume))
	sfx_volume = float(cfg.get_value("audio", "sfx", sfx_volume))
	voice_volume = float(cfg.get_value("audio", "voice", voice_volume))
	falas_enabled = bool(cfg.get_value("play", "falas", falas_enabled))
	emotes_enabled = bool(cfg.get_value("play", "emotes", emotes_enabled))
	quality = str(cfg.get_value("video", "quality", quality))
	if quality not in ["baixa", "media", "alta"]:
		quality = "media"

func save_to_disk() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("audio", "voice", voice_volume)
	cfg.set_value("play", "falas", falas_enabled)
	cfg.set_value("play", "emotes", emotes_enabled)
	cfg.set_value("video", "quality", quality)
	cfg.save(PATH)
	apply_audio()

func apply_audio() -> void:
	_apply_bus("Music", music_volume)
	_apply_bus("SFX", sfx_volume)
	_apply_bus("Voice", voice_volume)

func _apply_bus(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var clamped := clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, clamped <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(clamped, 0.001)))
