shader_type canvas_item;
// Imagem de segurança em tela cheia: acinzentada, com grão e linhas. Sem sinal, só chiado.

uniform bool has_signal = true;
// Chiado passageiro ao trocar de câmera (0 a 1).
uniform float burst : hint_range(0.0, 1.0) = 0.0;
uniform float brightness = 1.6;
uniform vec3 tint : source_color = vec3(0.8, 0.95, 0.85);

const vec2 GRAIN = vec2(320.0, 180.0);

float noise(vec2 cell, float seed) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233)) + seed * 43.17) * 43758.5453);
}

void fragment() {
	float grain = noise(floor(UV * GRAIN), mod(floor(TIME * 12.0), 64.0));
	float static_level = grain * 0.45;
	float level = static_level;
	if (has_signal) {
		vec3 color = texture(TEXTURE, UV).rgb;
		level = dot(color, vec3(0.3, 0.59, 0.11)) * brightness + (grain - 0.5) * 0.08;
		level = mix(level, static_level, burst);
	}
	level *= 0.88 + 0.12 * sin(UV.y * GRAIN.y * 6.2832);
	COLOR = vec4(clamp(level, 0.0, 1.0) * tint, 1.0);
}
