class_name UiKit
extends RefCounted

const FONT_REG := "res://assets/ui/fonts/DejaVuSans.ttf"
const FONT_BOLD := "res://assets/ui/fonts/DejaVuSans-Bold.ttf"

static func font(bold: bool = false) -> FontFile:
	return load(FONT_BOLD if bold else FONT_REG)

static func label(text: String, size: int, bold: bool = false, color: Color = Color(0.96, 0.9, 0.78)) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override("font", font(bold))
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return node

static func panel() -> PanelContainer:
	var panel_node := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.05, 0.03, 0.82)
	style.border_color = Color(0.72, 0.52, 0.22, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel_node.add_theme_stylebox_override("panel", style)
	return panel_node

static func style_button(button: Button, primary: bool = false) -> void:
	button.custom_minimum_size = Vector2(280, 64 if primary else 52)
	button.focus_mode = Control.FOCUS_ALL
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.62, 0.28, 0.08, 0.95) if primary else Color(0.16, 0.1, 0.06, 0.92)
	normal.border_color = Color(0.95, 0.78, 0.38, 1) if primary else Color(0.7, 0.52, 0.24, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(10)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	var hover := normal.duplicate()
	hover.bg_color = Color(0.78, 0.38, 0.1, 1) if primary else Color(0.28, 0.18, 0.08, 0.96)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.42, 0.18, 0.05, 1) if primary else Color(0.1, 0.06, 0.04, 1)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_font_override("font", font(true))
	button.add_theme_font_size_override("font_size", 26 if primary else 22)
	button.add_theme_color_override("font_color", Color(1, 0.95, 0.82))
	button.add_theme_color_override("font_hover_color", Color(1, 0.98, 0.9))
	button.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.7))
	button.pivot_offset = button.custom_minimum_size * 0.5
	button.button_down.connect(func() -> void:
		button.scale = Vector2(0.96, 0.96)
		button.modulate = Color(1.08, 1.02, 0.9)
	)
	button.button_up.connect(func() -> void:
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
	)
	button.mouse_entered.connect(func() -> void:
		if not button.button_pressed:
			button.scale = Vector2(1.03, 1.03)
	)
	button.mouse_exited.connect(func() -> void:
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
	)
