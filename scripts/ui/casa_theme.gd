@tool
extends "res://addons/theme_gen/programmatic_theme.gd"

## Tema da casa, gerado com ThemeGen. Paleta: amarelo sujo, madeira, vermelho de vida.

const UPDATE_ON_SAVE := true

const LAMP := Color("e8b84a")
const LAMP_DIM := Color("c4922e")
const WOOD := Color("3a2a22")
const WOOD_DEEP := Color("241810")
const LIFE := Color("c23b3b")
const CREAM := Color("f4e7d0")

func setup() -> void:
	set_save_path("res://assets/ui/casa_theme.tres")

func define_theme() -> void:
	var regular := _fredoka(480)
	var bold := _fredoka(700)
	define_default_font(regular)
	define_default_font_size(26)

	var wood_button: Dictionary = stylebox_flat(merge(
		{
			"bg_color": WOOD,
			"border_color": LAMP_DIM,
		},
		border_width(3),
		corner_radius(16),
		content_margins(18, 12)
	))
	var wood_hover: Dictionary = stylebox_flat(merge(
		{
			"bg_color": Color("4a3428"),
			"border_color": LAMP,
		},
		border_width(3),
		corner_radius(16),
		content_margins(18, 12)
	))
	var wood_pressed: Dictionary = stylebox_flat(merge(
		{
			"bg_color": WOOD_DEEP,
			"border_color": LIFE,
		},
		border_width(3),
		corner_radius(16),
		content_margins(18, 12)
	))
	var lamp_button: Dictionary = stylebox_flat(merge(
		{
			"bg_color": LAMP_DIM,
			"border_color": LAMP,
		},
		border_width(3),
		corner_radius(16),
		content_margins(18, 12)
	))
	var lamp_pressed: Dictionary = stylebox_flat(merge(
		{
			"bg_color": Color("8a6418"),
			"border_color": LIFE,
		},
		border_width(3),
		corner_radius(16),
		content_margins(18, 12)
	))

	define_style("Button", {
		"font": bold,
		"font_size": 26,
		"font_color": CREAM,
		"font_hover_color": LAMP,
		"font_pressed_color": CREAM,
		"font_focus_color": LAMP,
		"normal": wood_button,
		"hover": wood_hover,
		"pressed": wood_pressed,
		"focus": wood_hover,
		"disabled": wood_pressed,
	})
	define_variant_style("PrimaryButton", "Button", {
		"font_size": 30,
		"font_color": WOOD_DEEP,
		"font_hover_color": WOOD_DEEP,
		"font_pressed_color": CREAM,
		"normal": lamp_button,
		"hover": lamp_button,
		"pressed": lamp_pressed,
		"focus": lamp_button,
	})
	define_style("Label", {
		"font": regular,
		"font_size": 26,
		"font_color": CREAM,
	})
	define_style("PanelContainer", {
		"panel": stylebox_flat(merge(
			{
				"bg_color": Color(0.14, 0.09, 0.07, 0.88),
				"border_color": LAMP_DIM,
			},
			border_width(3),
			corner_radius(14),
			content_margins(22, 18)
		)),
	})
	define_style("LineEdit", {
		"font": regular,
		"font_size": 30,
		"font_color": CREAM,
		"caret_color": LAMP,
		"normal": stylebox_flat(merge(
			{"bg_color": WOOD_DEEP, "border_color": LAMP_DIM},
			border_width(2),
			corner_radius(12),
			content_margins(16, 10)
		)),
		"focus": stylebox_flat(merge(
			{"bg_color": WOOD, "border_color": LAMP},
			border_width(2),
			corner_radius(12),
			content_margins(16, 10)
		)),
	})
	define_style("CheckButton", {
		"font": bold,
		"font_size": 28,
		"font_color": CREAM,
		"font_pressed_color": LAMP,
		"font_hover_color": LAMP,
	})

func _fredoka(weight: int) -> FontVariation:
	var face := FontVariation.new()
	face.base_font = load("res://assets/ui/fonts/Fredoka.ttf")
	face.variation_opentype = {"wght": weight, "wdth": 100}
	return face
