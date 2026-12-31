extends SceneTree

var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var boot: Node = load("res://scenes/boot/boot.tscn").instantiate()
	root.add_child(boot)
	await _wait_for_menu()
	_check(current_scene != null and current_scene.name == "MainMenu", "menu principal carregou")
	await _assert_menu_buttons()
	await _open_rules_and_check()
	await _open_and_back("BtnConfiguracoes", "SettingsScreen")
	await _change_settings()
	await _open_and_back("BtnPerfil", "ProfileScreen")
	await _change_profile()
	for pair in [
		["BtnJogarOnline", "jogar_online"],
		["BtnCriarSala", "criar_sala"],
		["BtnEntrarCodigo", "entrar_codigo"],
		["BtnBots", "bots"],
		["BtnEmotes", "emotes"],
		["BtnEstatisticas", "estatisticas"],
	]:
		await _open_pending(pair[0], pair[1])
	_check(not _menu_has_fake_economy(), "menu não mostra moedas nem nível inventado")
	if _failed == 0:
		print("ETAPA1_BOOT_OK")
		quit(0)
	else:
		print("ETAPA1_BOOT_FAIL %d" % _failed)
		quit(1)

func _wait_for_menu() -> void:
	for _i in 90:
		await process_frame
		if current_scene != null and current_scene.name == "MainMenu":
			return
	_check(false, "boot chegou ao menu")

func _assert_menu_buttons() -> void:
	var names := [
		"BtnJogarOnline", "BtnCriarSala", "BtnEntrarCodigo", "BtnBots", "BtnEmotes",
		"BtnEstatisticas", "BtnConfiguracoes", "BtnRegras", "BtnPerfil",
	]
	for node_name in names:
		var button := current_scene.find_child(node_name, true, false)
		_check(button is Button, "botão %s existe" % node_name)
		if button is Button:
			_check(button.pressed.get_connections().size() > 0, "botão %s tem destino" % node_name)

func _open_and_back(button_name: String, scene_name: String) -> void:
	var button := current_scene.find_child(button_name, true, false) as Button
	button.pressed.emit()
	await _wait_scene(scene_name)
	var back := current_scene.find_child("BtnVoltar", true, false) as Button
	_check(back != null, "%s tem Voltar" % scene_name)
	if back:
		back.pressed.emit()
	await _wait_scene("MainMenu")

func _open_pending(button_name: String, pending_id: String) -> void:
	var button := current_scene.find_child(button_name, true, false) as Button
	button.pressed.emit()
	await _wait_scene("Pending")
	var body := current_scene.find_child("PendingBody", true, false) as Label
	_check(body != null and body.text.length() > 20, "tela honesta de %s" % pending_id)
	var router := root.get_node("Router")
	_check(router.pending_id == pending_id, "destino %s" % pending_id)
	var lowered := body.text.to_lower() if body else ""
	_check(not ("sala cheia" in lowered or "jogador 1" in lowered), "sem partida inventada em %s" % pending_id)
	var back := current_scene.find_child("BtnVoltar", true, false) as Button
	back.pressed.emit()
	await _wait_scene("MainMenu")

func _change_settings() -> void:
	var button := current_scene.find_child("BtnConfiguracoes", true, false) as Button
	button.pressed.emit()
	await _wait_scene("SettingsScreen")
	var slider := current_scene.find_child("MusicSlider", true, false) as HSlider
	slider.value = 0.37
	var settings := root.get_node("Settings")
	settings.music_volume = 0.37
	settings.falas_enabled = false
	settings.save_to_disk()
	var back := current_scene.find_child("BtnVoltar", true, false) as Button
	back.pressed.emit()
	await _wait_scene("MainMenu")

func _change_profile() -> void:
	var button := current_scene.find_child("BtnPerfil", true, false) as Button
	button.pressed.emit()
	await _wait_scene("ProfileScreen")
	var profile := root.get_node("Profile")
	profile.display_name = "Mesa do Canto"
	profile.avatar_id = "mesa"
	profile.save_to_disk()
	var back := current_scene.find_child("BtnVoltar", true, false) as Button
	back.pressed.emit()
	await _wait_scene("MainMenu")

func _open_rules_and_check() -> void:
	var button := current_scene.find_child("BtnRegras", true, false) as Button
	button.pressed.emit()
	await _wait_scene("Rules")
	var notice := current_scene.find_child("RulesNotice", true, false) as Label
	var body := current_scene.find_child("RulesBody", true, false) as Label
	_check(notice != null and notice.text.contains("Casa do Polaco"), "regras mostram o preset Casa do Polaco")
	_check(body != null and body.text.contains("5 vidas") and body.text.contains("modalidade B"), "regras mostram vidas e penalidade padrão")
	_check(notice != null and notice.text.contains("Foda-se"), "regras chamam o jogo de Foda-se")
	_check(body != null and body.text.contains("15 segundos") and body.text.contains("manilha") and body.text.contains("direita"), "regras mostram força, manilha, tempo e quem abre")
	_check(body != null and not body.text.contains("Fodinha") and notice != null and not notice.text.contains("Fodinha"), "regras não chamam o jogo de Fodinha")
	var back := current_scene.find_child("BtnVoltar", true, false) as Button
	_check(back != null, "Rules tem Voltar")
	if back:
		back.pressed.emit()
	await _wait_scene("MainMenu")

func _menu_has_fake_economy() -> bool:
	var texts: Array[String] = []
	_collect_text(current_scene, texts)
	for text in texts:
		var lowered := text.to_lower()
		if "moeda" in lowered or "nível" in lowered or "nivel" in lowered:
			return true
	return false

func _collect_text(node: Node, out: Array[String]) -> void:
	if node is Label:
		out.append(node.text)
	elif node is Button:
		out.append(node.text)
	for child in node.get_children():
		_collect_text(child, out)

func _wait_scene(scene_name: String) -> void:
	for _i in 90:
		await process_frame
		var router := root.get_node_or_null("Router")
		if current_scene != null and current_scene.name == scene_name and router != null and not router._busy:
			await process_frame
			return
	_check(false, "chegou em %s" % scene_name)

func _check(ok: bool, label: String) -> void:
	if ok:
		print("OK  ", label)
	else:
		_failed += 1
		print("FAIL", label)
