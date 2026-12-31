extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var settings := root.get_node("Settings")
	var profile := root.get_node("Profile")
	settings.load_from_disk()
	profile.load_from_disk()
	var ok := true
	if absf(settings.music_volume - 0.37) > 0.001:
		print("FAIL volume de música não persistiu: ", settings.music_volume)
		ok = false
	else:
		print("OK   volume de música persistiu")
	if settings.falas_enabled:
		print("FAIL falas deveriam continuar desligadas")
		ok = false
	else:
		print("OK   falas persistiram desligadas")
	if profile.display_name != "Mesa do Canto":
		print("FAIL nome não persistiu: ", profile.display_name)
		ok = false
	else:
		print("OK   nome persistiu")
	if profile.avatar_id != "mesa":
		print("FAIL avatar não persistiu: ", profile.avatar_id)
		ok = false
	else:
		print("OK   avatar persistiu")
	if ok:
		print("ETAPA1_PERSIST_OK")
		quit(0)
	else:
		print("ETAPA1_PERSIST_FAIL")
		quit(1)
