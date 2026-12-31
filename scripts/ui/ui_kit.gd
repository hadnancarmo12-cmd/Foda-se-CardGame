class_name UiKit
extends RefCounted

const FONT_PATH := "res://assets/ui/fonts/Fredoka.ttf"
const THEME_PATH := "res://assets/ui/casa_theme.tres"
## Altura mínima de toque no viewport 1920×1080. Em celular paisagem isso fica acima de 48 dp.
const TOUCH_HEIGHT := 96.0
const TOUCH_HEIGHT_PRIMARY := 112.0
const CREAM := Color("f4e7d0")
const LAMP := Color("e8b84a")
const WOOD := Color("3a2a22")
const LIFE := Color("c23b3b")

static var _theme: Theme
static var _regular: FontVariation
static var _bold: FontVariation

static func theme() -> Theme:
	if _theme == null:
		_theme = load(THEME_PATH)
	return _theme

static func font(bold: bool = false) -> Font:
	if _regular == null:
		_regular = _fredoka(480)
		_bold = _fredoka(700)
	return _bold if bold else _regular

static func _fredoka(weight: int) -> FontVariation:
	var face := FontVariation.new()
	face.base_font = load(FONT_PATH)
	face.variation_opentype = {"wght": weight, "wdth": 100}
	return face

static func label(text: String, size: int, bold: bool = false, color: Color = CREAM) -> Label:
	var node := Label.new()
	node.text = text
	node.theme = theme()
	node.add_theme_font_override("font", font(bold))
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", color)
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node

static func panel() -> PanelContainer:
	var panel_node := PanelContainer.new()
	panel_node.theme = theme()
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
	button.theme = theme()
	button.theme_type_variation = "PrimaryButton" if primary else ""
	button.custom_minimum_size = Vector2(280, height)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", font(true))
	button.add_theme_font_size_override("font_size", 30 if primary else 26)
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
	slider.theme = theme()
	slider.custom_minimum_size = Vector2(420, TOUCH_HEIGHT)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.scrollable = false

static func style_check(check: CheckButton) -> void:
	check.theme = theme()
	check.custom_minimum_size = Vector2(360, TOUCH_HEIGHT)
	check.add_theme_font_override("font", font(true))
	check.add_theme_font_size_override("font_size", 28)
	check.add_theme_color_override("font_color", CREAM)
	check.add_theme_color_override("font_pressed_color", LAMP)
	check.add_theme_color_override("font_hover_color", LAMP)
