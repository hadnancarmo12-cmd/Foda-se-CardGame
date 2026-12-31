extends Node

const ROUTES := {
	"menu": "res://scenes/main_menu/main_menu.tscn",
	"rules": "res://scenes/rules/rules.tscn",
	"settings": "res://scenes/settings/settings.tscn",
	"profile": "res://scenes/profile/profile.tscn",
	"pending": "res://scenes/pending/pending.tscn",
}

var pending_id: String = ""
var current_route: String = ""
var _fade: ColorRect
var _busy: bool = false

func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	layer.name = "FadeLayer"
	_fade = ColorRect.new()
	_fade.color = Color(0.07, 0.04, 0.03, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade)
	get_tree().root.add_child.call_deferred(layer)

func go(route: String, payload: String = "") -> void:
	if _busy:
		return
	if not ROUTES.has(route):
		push_error("Rota desconhecida: %s" % route)
		return
	pending_id = payload
	_busy = true
	await _fade_to(1.0)
	var err := get_tree().change_scene_to_file(ROUTES[route])
	if err != OK:
		push_error("Falha ao abrir %s" % ROUTES[route])
		_busy = false
		return
	current_route = route
	await get_tree().process_frame
	await _fade_to(0.0)
	_busy = false

func _fade_to(alpha: float) -> void:
	if _fade == null or DisplayServer.get_name() == "headless":
		if _fade:
			_fade.color.a = alpha
		return
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP if alpha > 0.0 else Control.MOUSE_FILTER_IGNORE
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", alpha, 0.18)
	await tween.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
