shader_type canvas_item;
// Bordas vermelhas pulsando, com granulado: sensação de estar sendo observado.

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform vec4 tint : source_color = vec4(0.5, 0.0, 0.02, 1.0);
// Fase da batida (0..1), sincronizada com o som pelo script.
uniform float beat_phase = 0.0;

void fragment() {
	vec2 centered = UV - 0.5;
	// Corrige a proporção da tela para o contorno acompanhar as bordas.
	centered.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float dist = length(centered * vec2(0.75, 1.0));

	// Batida dupla (tum-tum), como a do som.
	float second = max(beat_phase - 0.18, 0.0);
	float beat = exp(-beat_phase * 14.0) + 0.6 * exp(-second * 14.0) * step(0.18, beat_phase);

	// A borda avança para o centro com a intensidade e a cada batida.
	float inner = mix(0.68, 0.48, intensity) - 0.05 * beat * intensity;
	float edge = smoothstep(inner, inner + 0.3, dist);

	// Granulado animado, só nas bordas.
	vec2 cell = floor(UV * vec2(240.0, 135.0));
	float grain = fract(sin(dot(cell + floor(TIME * 18.0), vec2(12.9898, 78.233))) * 43758.5453);

	float alpha = edge * intensity * (0.7 + 0.3 * beat) * (0.8 + 0.2 * grain);
	COLOR = vec4(tint.rgb, clamp(alpha, 0.0, 0.75));
}
