extends ScreenBase

func _ready() -> void:
	super._ready()
	add_back_button()
	add_title("REGRAS")
	var panel := add_body_panel()
	panel.name = "RulesPanel"
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 16)
	scroll.add_child(col)
	var preset := UiKit.label(CasaDoPolaco.TITLE, 34, true, Color(0.99, 0.86, 0.45))
	preset.name = "PresetTitle"
	col.add_child(preset)
	var notice := UiKit.label(CasaDoPolaco.NOTICE, 26, true)
	notice.name = "RulesNotice"
	col.add_child(notice)
	var body := UiKit.label(CasaDoPolaco.BODY, 26)
	body.name = "RulesBody"
	col.add_child(body)
