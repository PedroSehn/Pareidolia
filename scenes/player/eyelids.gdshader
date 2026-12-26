shader_type canvas_item;
// Pálpebras: escurece a tela de cima e de baixo, com a abertura em forma de olho.

/** 0 = olhos abertos (nada visível), 1 = fechados (tela preta). */
uniform float closed : hint_range(0.0, 1.0) = 0.0;
const float SOFTNESS = 0.1;

void fragment() {
	vec2 from_center = abs(UV - 0.5) * 2.0;
	float open_edge = 1.7 - 0.55 * from_center.x * from_center.x;
	float edge = open_edge * (1.0 - closed);
	COLOR = vec4(0.0, 0.0, 0.0, smoothstep(edge - SOFTNESS, edge, from_center.y));
}
