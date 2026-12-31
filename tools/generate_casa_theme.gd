extends SceneTree

## Gera assets/ui/casa_theme.tres com ThemeGen. Não entra no jogo.

func _initialize() -> void:
	var script: Script = load("res://scripts/ui/casa_theme.gd")
	if script == null or not script.can_instantiate():
		print("CASA_THEME_FAIL")
		quit(1)
		return
	var generator: Object = script.new()
	if generator == null:
		print("CASA_THEME_FAIL")
		quit(1)
		return
	generator._run()
	if ResourceLoader.exists("res://assets/ui/casa_theme.tres"):
		print("CASA_THEME_OK")
		quit(0)
	else:
		print("CASA_THEME_FAIL")
		quit(1)
