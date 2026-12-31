class_name Outline2D
extends RefCounted

## Contorno cartoon do shader MIT de Julian Vos. Só personagem e avatar, não o fundo da casa.

const SHADER := "res://assets/ui/shaders/outline_2d.gdshader"
const INK := Color(0.12, 0.07, 0.04, 1)

static func material(width: float = 3.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADER)
	mat.set_shader_parameter("color", INK)
	mat.set_shader_parameter("width", width)
	mat.set_shader_parameter("pattern", 1)
	mat.set_shader_parameter("inside", false)
	mat.set_shader_parameter("add_margins", true)
	return mat

static func apply(item: CanvasItem, width: float = 3.0) -> void:
	item.material = material(width)
