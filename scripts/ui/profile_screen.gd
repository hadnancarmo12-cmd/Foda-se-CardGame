extends ScreenBase

func _ready() -> void:
	super._ready()
	add_back_button()
	add_title("PERFIL")
	var panel := UiKit.panel()
	panel.set_anchors_preset(PRESET_FULL_RECT)
	panel.offset_left = 80
	panel.offset_top = 110
	panel.offset_right = -80
	panel.offset_bottom = -36
	add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)
	col.add_child(UiKit.label("Nome neste aparelho", 22, true))
	var name_edit := LineEdit.new()
	name_edit.name = "NameEdit"
	name_edit.text = Profile.display_name
	name_edit.max_length = 24
	name_edit.custom_minimum_size = Vector2(420, 52)
	name_edit.add_theme_font_override("font", UiKit.font(false))
	name_edit.add_theme_font_size_override("font_size", 24)
	col.add_child(name_edit)
	col.add_child(UiKit.label("Avatar local", 22, true))
	var row := HBoxContainer.new()
	row.name = "AvatarRow"
	row.add_theme_constant_override("separation", 16)
	col.add_child(row)
	for avatar_id in Profile.AVATARS.keys():
		var button := Button.new()
		button.name = "Avatar_%s" % avatar_id
		button.icon = load(Profile.AVATARS[avatar_id])
		button.expand_icon = true
		button.custom_minimum_size = Vector2(128, 128)
		button.toggle_mode = true
		button.button_pressed = Profile.avatar_id == avatar_id
		button.size_flags_horizontal = SIZE_SHRINK_BEGIN
		UiKit.style_button(button, Profile.avatar_id == avatar_id)
		button.custom_minimum_size = Vector2(128, 128)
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
	save.custom_minimum_size = Vector2(280, 64)
	save.pressed.connect(func() -> void:
		var typed := name_edit.text.strip_edges()
		Profile.display_name = typed if not typed.is_empty() else "Visitante"
		Profile.save_to_disk()
	)
	col.add_child(save)
	col.add_child(UiKit.label("Nível, moedas e histórico aparecem quando existir progressão e partidas reais. Este perfil guarda só o nome e o avatar deste aparelho.", 18, false, Color(0.82, 0.72, 0.55)))

func _refresh_avatar_buttons(row: HBoxContainer) -> void:
	for child in row.get_children():
		if child is Button:
			var id := str(child.name).trim_prefix("Avatar_")
			child.button_pressed = Profile.avatar_id == id
