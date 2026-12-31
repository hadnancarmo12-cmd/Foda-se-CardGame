extends Control

const BUTTONS := [
	{"node": "BtnJogarOnline", "text": "JOGAR ONLINE", "route": "pending", "payload": "jogar_online", "primary": true},
	{"node": "BtnCriarSala", "text": "CRIAR SALA", "route": "pending", "payload": "criar_sala", "primary": false},
	{"node": "BtnEntrarCodigo", "text": "ENTRAR COM CÓDIGO", "route": "pending", "payload": "entrar_codigo", "primary": false},
	{"node": "BtnBots", "text": "JOGAR CONTRA BOTS", "route": "pending", "payload": "bots", "primary": false},
	{"node": "BtnEmotes", "text": "COLEÇÃO DE EMOTES", "route": "pending", "payload": "emotes", "primary": false},
	{"node": "BtnEstatisticas", "text": "ESTATÍSTICAS", "route": "pending", "payload": "estatisticas", "primary": false},
	{"node": "BtnConfiguracoes", "text": "CONFIGURAÇÕES", "route": "settings", "payload": "", "primary": false},
	{"node": "BtnRegras", "text": "REGRAS", "route": "rules", "payload": "", "primary": false},
	{"node": "BtnPerfil", "text": "PERFIL", "route": "profile", "payload": "", "primary": false},
]

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	_build_background()
	_build_host()
	_build_header()
	_build_buttons()

func _build_background() -> void:
	var art := TextureRect.new()
	art.name = "HouseArt"
	art.texture = load("res://assets/environments/menu_house.png")
	art.set_anchors_preset(PRESET_FULL_RECT)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(art)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.03, 0.02, 0.28)
	shade.set_anchors_preset(PRESET_FULL_RECT)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	if Settings.quality != "baixa":
		var lamp := ColorRect.new()
		lamp.name = "LampFlicker"
		lamp.color = Color(1.0, 0.78, 0.32, 0.05)
		lamp.set_anchors_preset(PRESET_FULL_RECT)
		lamp.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(lamp)
		var tween := create_tween().set_loops()
		tween.tween_property(lamp, "color:a", 0.11, 1.4)
		tween.tween_property(lamp, "color:a", 0.04, 1.1)

func _build_host() -> void:
	var host := TextureRect.new()
	host.name = "AnaoPolaco"
	host.texture = load("res://assets/characters/anao_polaco.png")
	host.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	host.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	host.mouse_filter = MOUSE_FILTER_IGNORE
	host.anchor_left = 0.0
	host.anchor_top = 0.16
	host.anchor_right = 0.46
	host.anchor_bottom = 1.0
	host.offset_left = 16
	host.offset_right = -8
	host.offset_bottom = -8
	Outline2D.apply(host, 4.0)
	add_child(host)

func _build_header() -> void:
	var pad := UiKit.safe_pad()
	var title := UiKit.label("FODA-SE CARD GAME", 44, true, Color(0.99, 0.86, 0.45))
	title.name = "Title"
	title.anchor_left = 0.0
	title.anchor_right = 0.62
	title.anchor_top = 0.0
	title.anchor_bottom = 0.0
	title.offset_left = pad.x
	title.offset_top = pad.y
	title.offset_right = -12
	title.offset_bottom = pad.y + 72
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(title)
	var chip := Button.new()
	chip.name = "ProfileChip"
	chip.text = Profile.display_name
	chip.icon = Profile.avatar_texture()
	chip.expand_icon = true
	chip.set_anchors_preset(PRESET_TOP_RIGHT)
	chip.offset_left = -360
	chip.offset_top = pad.y
	chip.offset_right = -pad.z
	chip.offset_bottom = pad.y + UiKit.TOUCH_HEIGHT
	UiKit.style_button(chip, false)
	chip.pressed.connect(func() -> void: Router.go("profile"))
	add_child(chip)

func _build_buttons() -> void:
	var pad := UiKit.safe_pad()
	var panel := VBoxContainer.new()
	panel.name = "MenuButtons"
	panel.anchor_left = 0.50
	panel.anchor_right = 1.0
	panel.anchor_top = 0.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 12
	panel.offset_right = -pad.z
	panel.offset_top = pad.y + UiKit.TOUCH_HEIGHT + 16
	panel.offset_bottom = -pad.w
	panel.add_theme_constant_override("separation", 12)
	add_child(panel)
	var primary: Dictionary = BUTTONS[0]
	panel.add_child(_make_button(primary))
	var grid := GridContainer.new()
	grid.name = "MenuGrid"
	grid.columns = 2
	grid.size_flags_vertical = SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	panel.add_child(grid)
	for i in range(1, BUTTONS.size()):
		var button := _make_button(BUTTONS[i])
		button.size_flags_horizontal = SIZE_EXPAND_FILL
		button.size_flags_vertical = SIZE_EXPAND_FILL
		grid.add_child(button)

func _make_button(spec: Dictionary) -> Button:
	var button := Button.new()
	button.name = spec["node"]
	button.text = spec["text"]
	button.size_flags_horizontal = SIZE_EXPAND_FILL
	UiKit.style_button(button, spec["primary"])
	var route: String = spec["route"]
	var payload: String = spec["payload"]
	button.pressed.connect(func() -> void: Router.go(route, payload))
	return button
