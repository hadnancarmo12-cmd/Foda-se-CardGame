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
	var pad := UiKit.safe_pad()
	var back := Button.new()
	back.name = "BtnVoltar"
	back.text = "VOLTAR"
	UiKit.style_button(back, false)
	back.set_anchors_preset(PRESET_TOP_LEFT)
	back.offset_left = pad.x
	back.offset_top = pad.y
	back.offset_right = pad.x + 240
	back.offset_bottom = pad.y + UiKit.TOUCH_HEIGHT
	back.pressed.connect(func() -> void: Router.go("menu"))
	add_child(back)
	return back

func add_title(text: String) -> Label:
	var pad := UiKit.safe_pad()
	var title := UiKit.label(text, 42, true, Color(0.99, 0.86, 0.45))
	title.name = "ScreenTitle"
	title.anchor_left = 0.0
	title.anchor_right = 1.0
	title.anchor_top = 0.0
	title.anchor_bottom = 0.0
	title.offset_left = pad.x + 260
	title.offset_top = pad.y
	title.offset_right = -pad.z
	title.offset_bottom = pad.y + UiKit.TOUCH_HEIGHT
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(title)
	return title

func add_body_panel() -> PanelContainer:
	var pad := UiKit.safe_pad()
	var panel := UiKit.panel()
	panel.set_anchors_preset(PRESET_FULL_RECT)
	panel.offset_left = pad.x
	panel.offset_top = pad.y + UiKit.TOUCH_HEIGHT + 20
	panel.offset_right = -pad.z
	panel.offset_bottom = -pad.w
	add_child(panel)
	return panel
