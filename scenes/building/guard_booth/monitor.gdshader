shader_type spatial;
render_mode unshaded;
// Tela do monitor: imagem da câmera acinzentada e com linhas, ou chiado quando não há sinal.

uniform sampler2D image : source_color, filter_nearest;
uniform bool has_signal = true;
uniform float brightness = 1.6;
uniform vec3 tint : source_color = vec3(0.8, 0.95, 0.85);

const vec2 GRAIN = vec2(160.0, 120.0);

float noise(vec2 cell, float seed) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233)) + seed * 43.17) * 43758.5453);
}

void fragment() {
	float grain = noise(floor(UV * GRAIN), floor(TIME * 12.0));
	float level = grain * 0.45;
	if (has_signal) {
		vec3 color = texture(image, UV).rgb;
		level = dot(color, vec3(0.3, 0.59, 0.11)) * brightness + (grain - 0.5) * 0.06;
	}
	level *= 0.85 + 0.15 * sin(UV.y * GRAIN.y * 6.2832);
	ALBEDO = clamp(level, 0.0, 1.0) * tint;
}
