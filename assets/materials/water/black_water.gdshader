shader_type spatial;
render_mode ambient_light_disabled;
// Água negra: opaca, quase sem cor. O que dá forma a ela é o reflexo do ambiente, procurado na
// imagem da tela (o ReflectionProbe não teve efeito no renderer Compatibility). O que está fora
// da tela não aparece no reflexo.
// As ondas só inclinam a normal; a malha pode ser um plano sem subdivisões.

const int REFLECTION_STEPS = 32;
// Passo inicial (m) e crescimento de cada passo do raio refletido.
const float FIRST_STEP = 0.05;
const float STEP_GROWTH = 1.13;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D depth_texture : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 water_color : source_color = vec3(0.012, 0.013, 0.015);
uniform float wave_strength : hint_range(0.0, 0.3) = 0.012;
uniform float wave_speed = 0.35;
// Força do reflexo ao olhar a água de cima e de raspão.
uniform float reflection_facing : hint_range(0.0, 1.0) = 0.12;
uniform float reflection_grazing : hint_range(0.0, 1.0) = 0.6;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Inclinação de uma onda senoidal na direção dada.
vec2 wave_slope(vec2 direction, float frequency, float phase_speed) {
	return direction * cos(dot(world_position.xz, direction) * frequency + TIME * wave_speed * phase_speed);
}

float scene_view_z(vec2 uv, mat4 inverse_projection) {
	vec4 view = inverse_projection * vec4(vec3(uv, textureLod(depth_texture, uv, 0.0).r) * 2.0 - 1.0, 1.0);
	return view.z / view.w;
}

void fragment() {
	vec2 slope = wave_slope(normalize(vec2(1.0, 0.35)), 5.0, 2.0);
	slope += wave_slope(normalize(vec2(-0.45, 1.0)), 7.3, 2.7);
	slope += wave_slope(normalize(vec2(0.7, -0.8)), 13.0, 4.1) * 0.6;
	vec3 world_normal = normalize(vec3(-slope.x * wave_strength, 1.0, -slope.y * wave_strength));
	NORMAL = normalize((VIEW_MATRIX * vec4(world_normal, 0.0)).xyz);

	vec3 direction = reflect(-VIEW, NORMAL);
	vec3 ray = VERTEX;
	float step_length = FIRST_STEP;
	vec3 reflection = vec3(0.0);
	for (int i = 0; i < REFLECTION_STEPS; i++) {
		ray += direction * step_length;
		vec4 clip = PROJECTION_MATRIX * vec4(ray, 1.0);
		vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
		if (clip.w <= 0.0 || any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
			break;
		}
		float behind = scene_view_z(uv, INV_PROJECTION_MATRIX) - ray.z;
		if (behind > 0.0 && behind < step_length * 2.0 + 0.1) {
			vec2 edge = smoothstep(vec2(0.0), vec2(0.08), uv) * smoothstep(vec2(0.0), vec2(0.08), 1.0 - uv);
			reflection = textureLod(screen_texture, uv, 0.0).rgb * edge.x * edge.y;
			break;
		}
		step_length *= STEP_GROWTH;
	}
	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = water_color;
	EMISSION = reflection * mix(reflection_facing, reflection_grazing, grazing);
	ROUGHNESS = 0.12;
	SPECULAR = 0.6;
}
