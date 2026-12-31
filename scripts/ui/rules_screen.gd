extends ScreenBase

func _ready() -> void:
	super._ready()
	add_back_button()
	add_title("REGRAS")
	var panel := UiKit.panel()
	panel.name = "RulesPanel"
	panel.set_anchors_preset(PRESET_FULL_RECT)
	panel.offset_left = 48
	panel.offset_top = 110
	panel.offset_right = -48
	panel.offset_bottom = -36
	add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	panel.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 16)
	scroll.add_child(col)
	var preset := UiKit.label(CasaDoPolaco.TITLE, 30, true, Color(0.99, 0.86, 0.45))
	preset.name = "PresetTitle"
	col.add_child(preset)
	var notice := UiKit.label(CasaDoPolaco.NOTICE, 22, true)
	notice.name = "RulesNotice"
	col.add_child(notice)
	var body := UiKit.label(CasaDoPolaco.BODY, 22)
	body.name = "RulesBody"
	col.add_child(body)
