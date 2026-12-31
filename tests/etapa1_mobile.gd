extends SceneTree

var _failed := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for size in [Vector2i(1920, 1080), Vector2i(2340, 1080)]:
		await _check_menu(size)
		await _check_rules(size)
	if _failed == 0:
		print("ETAPA1_MOBILE_OK")
		quit(0)
	else:
		print("ETAPA1_MOBILE_FAIL %d" % _failed)
		quit(1)

func _check_menu(size: Vector2i) -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var menu: Control = load("res://scenes/main_menu/main_menu.tscn").instantiate()
	viewport.add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await process_frame
	await process_frame
	await process_frame
	var names := [
		"BtnJogarOnline", "BtnCriarSala", "BtnEntrarCodigo", "BtnBots", "BtnEmotes",
		"BtnEstatisticas", "BtnConfiguracoes", "BtnRegras", "BtnPerfil", "ProfileChip",
	]
	for node_name in names:
		var button := menu.find_child(node_name, true, false) as Button
		_check(button != null, "%s existe em %dx%d" % [node_name, size.x, size.y])
		if button == null:
			continue
		_check(button.size.y >= 88.0, "%s tem alvo de toque alto em %dx%d (%.1f)" % [node_name, size.x, size.y, button.size.y])
		_check(button.size.x >= 160.0, "%s tem alvo de toque largo em %dx%d" % [node_name, size.x, size.y])
		var rect := button.get_global_rect()
		_check(rect.position.x >= -1.0 and rect.position.y >= -1.0, "%s começa dentro da tela %dx%d" % [node_name, size.x, size.y])
		_check(rect.end.x <= size.x + 1.0 and rect.end.y <= size.y + 1.0, "%s cabe em %dx%d" % [node_name, size.x, size.y])
	var host := menu.find_child("AnaoPolaco", true, false) as Control
	var jogar := menu.find_child("BtnJogarOnline", true, false) as Control
	if host and jogar:
		_check(host.get_global_rect().end.x <= jogar.get_global_rect().position.x + 8.0, "personagem não cobre JOGAR ONLINE em %dx%d" % [size.x, size.y])
	viewport.queue_free()
	await process_frame

func _check_rules(size: Vector2i) -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	root.add_child(viewport)
	var rules: Control = load("res://scenes/rules/rules.tscn").instantiate()
	viewport.add_child(rules)
	rules.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await process_frame
	await process_frame
	var back := rules.find_child("BtnVoltar", true, false) as Button
	_check(back != null and back.size.y >= 88.0, "Voltar tem alvo de toque em regras %dx%d" % [size.x, size.y])
	if back:
		var rect := back.get_global_rect()
		_check(rect.end.x <= size.x + 1.0 and rect.end.y <= size.y + 1.0, "Voltar cabe em regras %dx%d" % [size.x, size.y])
	viewport.queue_free()
	await process_frame

func _check(ok: bool, label: String) -> void:
	if ok:
		print("OK  ", label)
	else:
		_failed += 1
		print("FAIL", label)
