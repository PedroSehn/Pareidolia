class_name DashedArea
extends Control
## Área tracejada ao lado da grade, para onde o jogador leva itens no modo de organização.

const IDLE_COLOR: Color = Color(0.4, 0.42, 0.4)
const ACTIVE_COLOR: Color = Color(0.85, 0.78, 0.45)
const LINE_WIDTH: float = 2.0
const DASH_LENGTH: float = 10.0

var is_active: bool = false:
	set(value):
		if value != is_active:
			is_active = value
			queue_redraw()


func _draw() -> void:
	var color: Color = ACTIVE_COLOR if is_active else IDLE_COLOR
	var corners: Array[Vector2] = [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]
	for i: int in corners.size():
		draw_dashed_line(corners[i], corners[(i + 1) % corners.size()], color, LINE_WIDTH, DASH_LENGTH)
