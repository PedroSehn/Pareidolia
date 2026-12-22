shader_type canvas_item;
// Estática de TV fora do ar: chuvisco, com faixas horizontais que descem pela tela.

uniform float intensity : hint_range(0.0, 1.0) = 0.0;
// Tamanho do grão em pixels da tela; múltiplo de screen_pixel_size do efeito PSX (3).
uniform float grain_size = 3.0;
// Opacidade com intensidade 1. Abaixo de 1 para criatura e mira continuarem visíveis.
uniform float max_opacity : hint_range(0.0, 1.0) = 0.3;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	float frame = mod(floor(TIME * 24.0), 512.0);
	vec2 cell = floor(FRAGCOORD.xy / grain_size);
	// Grãos alongados na horizontal, como linhas de varredura.
	float value = hash(vec2(floor(cell.x * 0.5), cell.y) + frame * 7.0);
	float presence = hash(cell + frame * 13.0 + 91.0);

	// Faixas de interferência: mais densas, descem devagar e tremem.
	float band = hash(vec2(floor(UV.y * 9.0 - TIME * 1.7), 3.0));
	band = smoothstep(0.6, 1.0, band) * intensity;

	// De longe, poucos pontos soltos; de perto, pouco mais da metade da tela.
	float density = clamp(intensity * 0.55 + band * 0.25, 0.0, 1.0);
	float alpha = step(presence, density) * mix(0.35, 1.0, intensity) * max_opacity;
	COLOR = vec4(vec3(value * 0.85), alpha);
}
