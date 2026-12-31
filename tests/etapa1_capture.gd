extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var out_dir := "/tmp/fodase-etapa1"
	DirAccess.make_dir_recursive_absolute(out_dir)
	await _shot_scene("res://scenes/main_menu/main_menu.tscn", Vector2i(1920, 1080), out_dir.path_join("menu_1920x1080.png"))
	await _shot_scene("res://scenes/main_menu/main_menu.tscn", Vector2i(2340, 1080), out_dir.path_join("menu_2340x1080.png"))
	await _shot_scene("res://scenes/rules/rules.tscn", Vector2i(1920, 1080), out_dir.path_join("regras_1920x1080.png"))
	await _shot_scene("res://scenes/rules/rules.tscn", Vector2i(2340, 1080), out_dir.path_join("regras_2340x1080.png"))
	print("ETAPA1_CAPTURE_OK")
	quit(0)

func _shot_scene(path: String, size: Vector2i, out_path: String) -> void:
	var viewport := SubViewport.new()
	viewport.size = size
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.transparent_bg = false
	root.add_child(viewport)
	var scene: Control = load(path).instantiate()
	viewport.add_child(scene)
	scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for _i in 8:
		await process_frame
	var image := viewport.get_texture().get_image()
	image.save_png(out_path)
	print("SHOT ", out_path, " ", image.get_width(), "x", image.get_height())
	viewport.queue_free()
	await process_frame
