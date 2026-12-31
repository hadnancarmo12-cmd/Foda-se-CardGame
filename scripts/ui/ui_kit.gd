class_name UiKit
extends RefCounted

const FONT_REG := "res://assets/ui/fonts/DejaVuSans.ttf"
const FONT_BOLD := "res://assets/ui/fonts/DejaVuSans-Bold.ttf"
## Altura mínima de toque no viewport 1920×1080. Em celular paisagem isso fica acima de 48 dp.
const TOUCH_HEIGHT := 96.0
const TOUCH_HEIGHT_PRIMARY := 112.0

static func font(bold: bool = false) -> FontFile:
	return load(FONT_BOLD if bold else FONT_REG)

static func label(text: String, size: int, bold: bool = false, color: Color = Color(0.96, 0.9, 0.78)) -> Label:
	var node := Label.new()
	node.text = text
	node.add_theme_font_override("font", font(bold))
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

static func panel() -> PanelContainer:
	var panel_node := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.05, 0.03, 0.82)
	style.border_color = Color(0.72, 0.52, 0.22, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel_node.add_theme_stylebox_override("panel", style)
	return panel_node

## Margens extras para recorte de câmera em paisagem. No desktop a área segura coincide com a janela.
static func safe_pad() -> Vector4:
	var pad := Vector4(36, 24, 36, 24)
	if DisplayServer.get_name() == "headless":
		return pad
	var safe := DisplayServer.get_display_safe_area()
	var origin := DisplayServer.window_get_position()
	var win := DisplayServer.window_get_size()
	if win.x <= 0 or win.y <= 0:
		return pad
	var left := maxf(pad.x, float(safe.position.x - origin.x))
	var top := maxf(pad.y, float(safe.position.y - origin.y))
	var right := maxf(pad.z, float((origin.x + win.x) - (safe.position.x + safe.size.x)))
	var bottom := maxf(pad.w, float((origin.y + win.y) - (safe.position.y + safe.size.y)))
	return Vector4(left, top, right, bottom)

static func style_button(button: Button, primary: bool = false) -> void:
	var height := TOUCH_HEIGHT_PRIMARY if primary else TOUCH_HEIGHT
	button.custom_minimum_size = Vector2(280, height)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.62, 0.28, 0.08, 0.95) if primary else Color(0.16, 0.1, 0.06, 0.92)
	normal.border_color = Color(0.95, 0.78, 0.38, 1) if primary else Color(0.7, 0.52, 0.24, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(14)
	normal.content_margin_left = 18
	normal.content_margin_right = 18
	normal.content_margin_top = 10
	normal.content_margin_bottom = 10
	var hover := normal.duplicate()
	hover.bg_color = Color(0.7, 0.34, 0.1, 1) if primary else Color(0.22, 0.14, 0.07, 0.96)
	var pressed := normal.duplicate()
	pressed.bg_color = Color(0.42, 0.18, 0.05, 1) if primary else Color(0.1, 0.06, 0.04, 1)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_font_override("font", font(true))
	button.add_theme_font_size_override("font_size", 30 if primary else 26)
	button.add_theme_color_override("font_color", Color(1, 0.95, 0.82))
	button.add_theme_color_override("font_hover_color", Color(1, 0.98, 0.9))
	button.add_theme_color_override("font_pressed_color", Color(1, 0.9, 0.7))
	button.pivot_offset = Vector2(button.custom_minimum_size.x * 0.5, height * 0.5)
	# Feedback de toque: afunda no pressionar. Sem aumento por hover de mouse.
	button.button_down.connect(func() -> void:
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2(0.97, 0.97)
		button.modulate = Color(1.08, 1.02, 0.9)
	)
	button.button_up.connect(func() -> void:
		button.scale = Vector2.ONE
		button.modulate = Color.WHITE
	)

static func style_slider(slider: HSlider) -> void:
	slider.custom_minimum_size = Vector2(420, TOUCH_HEIGHT)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.scrollable = false

static func style_check(check: CheckButton) -> void:
	check.custom_minimum_size = Vector2(360, TOUCH_HEIGHT)
	check.add_theme_font_override("font", font(true))
	check.add_theme_font_size_override("font_size", 28)
	check.add_theme_color_override("font_color", Color(0.96, 0.9, 0.78))
	check.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.82))
	check.add_theme_color_override("font_hover_color", Color(1, 0.98, 0.9))
