extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var boot: Node = load("res://scenes/boot/boot.tscn").instantiate()
	root.add_child(boot)
	var out_dir := "/tmp/fodase-etapa1"
	DirAccess.make_dir_recursive_absolute(out_dir)
	for _i in 90:
		await process_frame
		if current_scene != null and current_scene.name == "MainMenu":
			break
	await _shot(out_dir.path_join("menu_atual.png"))
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	await process_frame
	await process_frame
	await _shot(out_dir.path_join("menu_1920x1080.png"))
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await process_frame
	await process_frame
	await _shot(out_dir.path_join("menu_1280x720.png"))
	var rules := current_scene.find_child("BtnRegras", true, false) as Button
	rules.pressed.emit()
	for _j in 60:
		await process_frame
		if current_scene != null and current_scene.name == "Rules":
			break
	await _shot(out_dir.path_join("regras_1280x720.png"))
	print("ETAPA1_CAPTURE_OK")
	quit(0)

func _shot(path: String) -> void:
	await process_frame
	await process_frame
	var image := root.get_viewport().get_texture().get_image()
	image.save_png(path)
	print("SHOT ", path, " ", image.get_width(), "x", image.get_height())
