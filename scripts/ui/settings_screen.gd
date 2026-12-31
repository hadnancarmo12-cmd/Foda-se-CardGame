extends ScreenBase

func _ready() -> void:
	super._ready()
	add_back_button()
	add_title("CONFIGURAÇÕES")
	var panel := add_body_panel()
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 16)
	scroll.add_child(col)
	col.add_child(_slider_row("Música", "MusicSlider", Settings.music_volume, func(v: float) -> void:
		Settings.music_volume = v
		Settings.save_to_disk()
	))
	col.add_child(_slider_row("Efeitos", "SfxSlider", Settings.sfx_volume, func(v: float) -> void:
		Settings.sfx_volume = v
		Settings.save_to_disk()
	))
	col.add_child(_slider_row("Vozes", "VoiceSlider", Settings.voice_volume, func(v: float) -> void:
		Settings.voice_volume = v
		Settings.save_to_disk()
	))
	col.add_child(_check_row("Falas ligadas", "FalasCheck", Settings.falas_enabled, func(on: bool) -> void:
		Settings.falas_enabled = on
		Settings.save_to_disk()
	))
	col.add_child(_check_row("Emotes ligados", "EmotesCheck", Settings.emotes_enabled, func(on: bool) -> void:
		Settings.emotes_enabled = on
		Settings.save_to_disk()
	))
	var quality_row := HBoxContainer.new()
	quality_row.add_theme_constant_override("separation", 16)
	var quality_label := UiKit.label("Qualidade gráfica", 28, true)
	quality_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	quality_label.custom_minimum_size = Vector2(320, UiKit.TOUCH_HEIGHT)
	quality_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	quality_row.add_child(quality_label)
	var quality := OptionButton.new()
	quality.name = "QualityOption"
	quality.add_item("Baixa", 0)
	quality.add_item("Média", 1)
	quality.add_item("Alta", 2)
	quality.select(["baixa", "media", "alta"].find(Settings.quality))
	quality.custom_minimum_size = Vector2(280, UiKit.TOUCH_HEIGHT)
	quality.add_theme_font_override("font", UiKit.font(true))
	quality.add_theme_font_size_override("font_size", 28)
	quality.item_selected.connect(func(index: int) -> void:
		Settings.quality = ["baixa", "media", "alta"][index]
		Settings.save_to_disk()
	)
	quality_row.add_child(quality)
	col.add_child(quality_row)
	var note := UiKit.label("Os volumes ficam gravados neste aparelho. Este ambiente de desenvolvimento pode não ter saída de áudio; o valor salvo continua valendo.", 22, false, Color(0.82, 0.72, 0.55))
	col.add_child(note)

func _slider_row(caption: String, node_name: String, value: float, on_change: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var label := UiKit.label(caption, 28, true)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.custom_minimum_size = Vector2(220, UiKit.TOUCH_HEIGHT)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(label)
	var slider := HSlider.new()
	slider.name = node_name
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = value
	UiKit.style_slider(slider)
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	return row

func _check_row(caption: String, node_name: String, value: bool, on_change: Callable) -> CheckButton:
	var check := CheckButton.new()
	check.name = node_name
	check.text = caption
	check.button_pressed = value
	UiKit.style_check(check)
	check.toggled.connect(on_change)
	return check
