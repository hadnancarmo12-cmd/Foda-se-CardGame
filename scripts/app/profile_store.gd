extends Node

const PATH := "user://profile.cfg"
const AVATARS := {
	"polaco": "res://assets/ui/avatars/polaco.png",
	"visita": "res://assets/ui/avatars/visita.png",
	"mesa": "res://assets/ui/avatars/mesa.png",
}

var display_name: String = "Visitante"
var avatar_id: String = "polaco"

func _ready() -> void:
	load_from_disk()

func load_from_disk() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	display_name = str(cfg.get_value("profile", "name", display_name)).strip_edges()
	if display_name.is_empty():
		display_name = "Visitante"
	avatar_id = str(cfg.get_value("profile", "avatar", avatar_id))
	if not AVATARS.has(avatar_id):
		avatar_id = "polaco"

func save_to_disk() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("profile", "name", display_name)
	cfg.set_value("profile", "avatar", avatar_id)
	cfg.save(PATH)

func avatar_texture() -> Texture2D:
	return load(AVATARS.get(avatar_id, AVATARS["polaco"]))
