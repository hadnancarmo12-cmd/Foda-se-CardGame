extends Control

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.06, 0.04)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)
	var title := UiKit.label("FODA-SE CARD GAME", 54, true, Color(0.98, 0.84, 0.42))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(PRESET_CENTER)
	title.offset_left = -420
	title.offset_right = 420
	title.offset_top = -40
	title.offset_bottom = 40
	add_child(title)
	var sub := UiKit.label("A casa já está acesa.", 24, false, Color(0.86, 0.74, 0.52))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.set_anchors_preset(PRESET_CENTER)
	sub.offset_left = -300
	sub.offset_right = 300
	sub.offset_top = 36
	sub.offset_bottom = 80
	add_child(sub)
	await get_tree().create_timer(0.45).timeout
	Router.go("menu")
