extends Control

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.09, 0.06, 0.04)
	bg.set_anchors_preset(PRESET_FULL_RECT)
	add_child(bg)
	var title := UiKit.label("FODA-SE CARD GAME", 60, true, Color(0.98, 0.84, 0.42))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.anchor_left = 0.08
	title.anchor_right = 0.92
	title.anchor_top = 0.38
	title.anchor_bottom = 0.52
	add_child(title)
	var sub := UiKit.label("A casa já está acesa.", 28, false, Color(0.86, 0.74, 0.52))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.anchor_left = 0.08
	sub.anchor_right = 0.92
	sub.anchor_top = 0.54
	sub.anchor_bottom = 0.64
	add_child(sub)
	await get_tree().create_timer(0.45).timeout
	Router.go("menu")
