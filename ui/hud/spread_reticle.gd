class_name SpreadReticle
extends Control
## Círculo no centro da tela que mostra a área de disparo da arma.
## Desenhado em torno da posição do próprio Control (âncora no centro da tela).

const MIN_RADIUS_PIXELS: float = 3.0
const LINE_WIDTH: float = 1.5
const ARC_POINTS: int = 48

@export var color: Color = Color(1.0, 1.0, 1.0, 0.6)

var radius_pixels: float = MIN_RADIUS_PIXELS:
	set(value):
		value = maxf(value, MIN_RADIUS_PIXELS)
		if not is_equal_approx(value, radius_pixels):
			radius_pixels = value
			queue_redraw()


## Converte o raio angular do cone em pixels na tela, para o FOV vertical da câmera.
func set_spread(spread_degrees: float, camera_fov_degrees: float) -> void:
	var half_height: float = get_viewport_rect().size.y * 0.5
	radius_pixels = tan(deg_to_rad(spread_degrees)) / tan(deg_to_rad(camera_fov_degrees) * 0.5) * half_height


func _draw() -> void:
	draw_arc(Vector2.ZERO, radius_pixels, 0.0, TAU, ARC_POINTS, color, LINE_WIDTH, true)
