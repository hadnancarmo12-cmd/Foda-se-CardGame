class_name ScreenBase
extends Control

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var bg := TextureRect.new()
	bg.texture = load("res://assets/environments/menu_house.png")
	bg.set_anchors_preset(PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.04, 0.02, 0.01, 0.55)
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)

func add_back_button() -> Button:
	var back := Button.new()
	back.name = "BtnVoltar"
	back.text = "VOLTAR"
	UiKit.style_button(back, false)
	back.custom_minimum_size = Vector2(200, 52)
	back.position = Vector2(36, 28)
	back.pressed.connect(func() -> void: Router.go("menu"))
	add_child(back)
	return back

func add_title(text: String) -> Label:
	var title := UiKit.label(text, 40, true, Color(0.99, 0.86, 0.45))
	title.name = "ScreenTitle"
	title.position = Vector2(260, 28)
	title.size = Vector2(1400, 56)
	add_child(title)
	return title
