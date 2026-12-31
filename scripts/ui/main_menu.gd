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
	host.anchor_top = 0.18
	host.anchor_right = 0.38
	host.anchor_bottom = 1.0
	host.offset_left = 12
	host.offset_right = -8
	host.offset_bottom = -8
	add_child(host)

func _build_header() -> void:
	var title := UiKit.label("FODA-SE CARD GAME", 42, true, Color(0.99, 0.86, 0.45))
	title.name = "Title"
	title.position = Vector2(36, 24)
	title.size = Vector2(820, 56)
	add_child(title)
	var chip := Button.new()
	chip.name = "ProfileChip"
	chip.text = Profile.display_name
	chip.icon = Profile.avatar_texture()
	chip.expand_icon = true
	chip.custom_minimum_size = Vector2(280, 64)
	chip.set_anchors_preset(PRESET_TOP_RIGHT)
	chip.offset_left = -320
	chip.offset_top = 20
	chip.offset_right = -28
	chip.offset_bottom = 84
	UiKit.style_button(chip, false)
	chip.pressed.connect(func() -> void: Router.go("profile"))
	add_child(chip)

func _build_buttons() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "MenuScroll"
	scroll.anchor_left = 1.0
	scroll.anchor_right = 1.0
	scroll.anchor_top = 0.0
	scroll.anchor_bottom = 1.0
	scroll.offset_left = -360
	scroll.offset_right = -24
	scroll.offset_top = 100
	scroll.offset_bottom = -20
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var col := VBoxContainer.new()
	col.name = "MenuButtons"
	col.add_theme_constant_override("separation", 10)
	col.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(col)
	for spec in BUTTONS:
		var button := Button.new()
		button.name = spec["node"]
		button.text = spec["text"]
		UiKit.style_button(button, spec["primary"])
		var route: String = spec["route"]
		var payload: String = spec["payload"]
		button.pressed.connect(func() -> void: Router.go(route, payload))
		col.add_child(button)
