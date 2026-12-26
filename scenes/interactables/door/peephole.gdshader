shader_type canvas_item;
// Lente do olho mágico: imagem redonda e grande-angular, com o resto da tela preto.

uniform sampler2D view : source_color, filter_nearest, repeat_disable;
/** 0 = tudo preto, 1 = imagem inteira. */
uniform float opening : hint_range(0.0, 1.0) = 1.0;
/** Metade do campo de visão da câmera, em graus. Deve acompanhar o fov dela. */
uniform float half_fov_degrees = 60.0;
/** Raio da imagem, em relação à altura da tela. */
uniform float radius = 0.46;
/** Quantidade de quadradinhos na altura da tela. */
uniform float pixel_rows = 240.0;

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 from_center = (UV - 0.5) * vec2(aspect, 1.0);
	from_center = (floor(from_center * pixel_rows) + 0.5) / pixel_rows;
	float distance_ratio = length(from_center) / radius;

	// Projeção "olho de peixe": a distância ao centro é proporcional ao ângulo, e não à tangente.
	float half_fov = radians(half_fov_degrees);
	float source_ratio = tan(min(distance_ratio, 1.0) * half_fov) / tan(half_fov);
	vec2 direction = from_center / max(length(from_center), 0.0001);
	vec3 color = texture(view, direction * source_ratio * 0.5 + 0.5).rgb;

	// Borda escura do tubo e brilho fraco do vidro.
	color *= 1.0 - smoothstep(0.55, 1.0, distance_ratio);
	color += vec3(0.02, 0.022, 0.018) * smoothstep(0.6, 0.9, distance_ratio);
	color *= step(distance_ratio, opening);
	COLOR = vec4(color, 1.0);
}
