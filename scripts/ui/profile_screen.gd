extends ScreenBase

func _ready() -> void:
	super._ready()
	add_back_button()
	add_title("PERFIL")
	var panel := add_body_panel()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	panel.add_child(col)
	col.add_child(UiKit.label("Nome neste aparelho", 28, true))
	var name_edit := LineEdit.new()
	name_edit.name = "NameEdit"
	name_edit.text = Profile.display_name
	name_edit.max_length = 24
	name_edit.custom_minimum_size = Vector2(520, UiKit.TOUCH_HEIGHT)
	name_edit.size_flags_horizontal = SIZE_SHRINK_BEGIN
	name_edit.add_theme_font_override("font", UiKit.font(false))
	name_edit.add_theme_font_size_override("font_size", 30)
	name_edit.virtual_keyboard_enabled = true
	col.add_child(name_edit)
	col.add_child(UiKit.label("Avatar local", 28, true))
	var row := HBoxContainer.new()
	row.name = "AvatarRow"
	row.add_theme_constant_override("separation", 18)
	col.add_child(row)
	for avatar_id in Profile.AVATARS.keys():
		var button := Button.new()
		button.name = "Avatar_%s" % avatar_id
		button.icon = load(Profile.AVATARS[avatar_id])
		button.expand_icon = true
		var face := TextureRect.new()
		face.name = "AvatarFace"
		face.texture = button.icon
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.set_anchors_preset(PRESET_FULL_RECT)
		face.offset_left = 16
		face.offset_top = 16
		face.offset_right = -16
		face.offset_bottom = -16
		face.mouse_filter = MOUSE_FILTER_IGNORE
		Outline2D.apply(face, 3.0)
		button.icon = null
		button.add_child(face)
		button.toggle_mode = true
		button.button_pressed = Profile.avatar_id == avatar_id
		button.size_flags_horizontal = SIZE_SHRINK_BEGIN
		UiKit.style_button(button, Profile.avatar_id == avatar_id)
		button.custom_minimum_size = Vector2(144, 144)
		var chosen: String = avatar_id
		button.pressed.connect(func() -> void:
			Profile.avatar_id = chosen
			Profile.save_to_disk()
			_refresh_avatar_buttons(row)
		)
		row.add_child(button)
	var save := Button.new()
	save.name = "BtnSalvarPerfil"
	save.text = "SALVAR NOME"
	UiKit.style_button(save, true)
	save.size_flags_horizontal = SIZE_SHRINK_BEGIN
	save.custom_minimum_size = Vector2(360, UiKit.TOUCH_HEIGHT_PRIMARY)
	save.pressed.connect(func() -> void:
		var typed := name_edit.text.strip_edges()
		Profile.display_name = typed if not typed.is_empty() else "Visitante"
		Profile.save_to_disk()
	)
	col.add_child(save)
	col.add_child(UiKit.label("Nível, moedas e histórico aparecem quando existir progressão e partidas reais. Este perfil guarda só o nome e o avatar deste aparelho.", 22, false, Color(0.82, 0.72, 0.55)))
	col.add_child(UiKit.label("Créditos: ThemeGen de Inspiaaa (MIT). Fonte Fredoka, SIL Open Font License 1.1. Contorno 2D de Julian Vos (MIT).", 20, false, Color(0.82, 0.72, 0.55)))

func _refresh_avatar_buttons(row: HBoxContainer) -> void:
	for child in row.get_children():
		if child is Button:
			var id := str(child.name).trim_prefix("Avatar_")
			child.button_pressed = Profile.avatar_id == id
