class_name Flashlight
extends Node3D
## Lanterna de mão. Simula como uma lanterna real ilumina o ambiente:
##
## - Feixe em duas camadas: núcleo concentrado (CoreBeam) e halo largo e fraco (SpillBeam).
## - Luz rebatida (BounceLight): o renderer Compatibility não tem iluminação global, então
##   vários raios amostram a área coberta pelo feixe, e uma luz omnidirecional ampla e
##   suave é posicionada na frente dessa área, com a cor média das superfícies atingidas.
##   Usar a área inteira, e não só o centro do feixe, faz a luz se espalhar por todas as
##   faces iluminadas em vez de formar um ponto numa única face, e evita saltos ao cruzar
##   quinas. É atualizada a cada quadro, sem suavização no tempo, como a luz real.
## - Escurecimento perto de superfícies, para o núcleo não estourar a imagem.
## - O feixe segue o olhar com um leve atraso, como uma mão segurando a lanterna.
##
## Pode ser guardada e sacada (ação flashlight): guardada fica apagada, sacada fica acesa.
##
## A instabilidade da mão vem de fora, por set_instability(), como na arma: a lanterna não sabe
## que a origem é a ansiedade. Com ela, a mão e o feixe tremem juntos e a luz oscila e falha.
##
## A mão esquerda que a segura é um FirstPersonArms. Enquanto essa mão está ocupada (recarga),
## set_lowered() a tira da tela e aponta o feixe para o chão. Os feixes não iluminam os braços
## (light_cull_mask), que ficam à frente da origem da luz e estourariam.

## Quão rápido o feixe alcança a direção do olhar.
const FOLLOW_SPEED: float = 14.0
## Inclinação do feixe com a lanterna abaixada.
const LOWERED_PITCH_DEGREES: float = -40.0
## Rápido o bastante para sair da tela antes de a mão chegar à arma.
const LOWER_CLIP_SPEED: float = 1.5
## Tempo (s) entre começar a sacar e a luz acender, com a lanterna já na tela.
const DRAW_LIGHT_DELAY: float = 0.3

# Tremor da mão, com instabilidade 1.0
const MAX_TREMOR_DEGREES: float = 3.0
const MAX_TREMOR_OFFSET: float = 0.012
const CALM_TREMOR_SPEED: float = 1.5
const PANIC_TREMOR_SPEED: float = 9.0
## Distância entre as amostras de ruído, para os eixos tremerem de forma independente.
const TREMOR_NOISE_OFFSET: float = 1000.0

# Oscilação da luz
## Fração da intensidade perdida na oscilação contínua, com instabilidade 1.0.
const MAX_SHIMMER: float = 0.35
const SHIMMER_SPEED: float = 11.0
## Falhas (quedas curtas de luz) só acontecem a partir desta instabilidade.
const DIP_MIN_INSTABILITY: float = 0.35
## Intervalo médio (s) entre falhas, no limiar acima e com instabilidade 1.0.
const DIP_INTERVAL_RARE: float = 5.0
const DIP_INTERVAL_FREQUENT: float = 0.9
const DIP_DURATION_MIN: float = 0.05
const DIP_DURATION_MAX: float = 0.16
## Intensidade durante uma falha. Nunca apaga: o jogador não pode perder a visão por completo.
const DIP_LEVEL_MIN: float = 0.2
const DIP_LEVEL_MAX: float = 0.5

## Afastamento da mão enquanto se mira, para a arma no centro da tela não atravessá-la.
const AIM_ARMS_OFFSET: Vector3 = Vector3(-0.07, -0.03, 0.0)
const AIM_ARMS_SPEED: float = 12.0
## Material da lente no modelo, aceso junto com a luz.
const LENS_MATERIAL_NAME: String = "flashlight_glow"

# Escurecimento perto de superfícies
## Abaixo desta distância (m), a intensidade cai com o quadrado da distância, compensando
## o aumento natural da luz ao se aproximar (como os olhos fariam). O brilho percebido
## fica estável e o ponto quente não estoura.
const NEAR_DIM_DISTANCE: float = 3.0
## Fração mínima da intensidade, com o feixe encostado na superfície.
const NEAR_DIM_MIN: float = 0.08

# Luz rebatida
## Recuo máximo (m) da luz rebatida, a partir da área iluminada, em direção à lanterna.
## Recuada, ela ilumina o ambiente em frente à área, e não um ponto numa única face.
## Nunca passa da metade da distância até a lanterna.
const BOUNCE_PULL_BACK: float = 1.5
## Raios que amostram a área do feixe: um no centro e os demais num anel.
const BOUNCE_RING_SAMPLES: int = 8
## Abertura do anel de amostras, em fração do ângulo do halo (SpillBeam).
const BOUNCE_RING_SPREAD: float = 0.6
## Quanto da cor das superfícies a luz rebatida carrega (0 = luz neutra, 1 = cor pura).
## Valores altos tingem demais o ambiente; um toque leve basta para a cor ser percebida.
const BOUNCE_COLOR_STRENGTH: float = 0.1
## Até esta distância (m) a luz rebatida tem intensidade total; depois, cai proporcionalmente.
## A queda é linear, e não quadrática como na física, porque os olhos se adaptam e
## percebem a luz rebatida distante mais do que ela realmente mede.
const BOUNCE_FULL_DISTANCE: float = 2.0
## Cor usada quando não é possível descobrir o material da superfície atingida.
const DEFAULT_SURFACE_COLOR: Color = Color(0.5, 0.5, 0.5)

## Começa na mão e acesa; senão, guardada.
@export var starts_drawn: bool = true
@export var core_energy: float = 2.4
@export var spill_energy: float = 1.2
## Intensidade máxima da luz rebatida (superfície branca, perto).
@export var bounce_energy: float = 1.2
@export var toggle_sound: AudioStream

@onready var arms: FirstPersonArms = $Arms
@onready var light_pivot: Node3D = $LightPivot
@onready var core_beam: SpotLight3D = $LightPivot/CoreBeam
@onready var spill_beam: SpotLight3D = $LightPivot/SpillBeam
@onready var bounce_light: OmniLight3D = $BounceLight
@onready var toggle_audio: AudioStreamPlayer = $ToggleAudio

var is_on: bool = false
var is_stowed: bool = false
var is_lowered: bool = false
## 0.0 = mão firme, 1.0 = tremor máximo.
var instability: float = 0.0

var _is_aiming: bool = false
## Tempo restante do gesto de guardar ou sacar; até acabar, não aceita outro.
var _gesture_timer: float = 0.0
## Tempo até a luz acender depois de sacar. Negativo = nada pendente.
var _light_on_timer: float = -1.0
## Posição da mão e direção do feixe sem o tremor, que é somado a cada quadro.
var _arms_offset: Vector3 = Vector3.ZERO
var _beam_basis: Basis = Basis.IDENTITY
var _noise: FastNoiseLite = FastNoiseLite.new()
var _tremor_time: float = 0.0
var _shimmer_time: float = 0.0
## Espera até a próxima falha, em intervalos médios. Contar em intervalos, e não em segundos,
## faz um susto repentino afetar a luz na hora.
var _dip_wait: float = 1.0
var _dip_remaining: float = 0.0
var _dip_level: float = 1.0
var _lens_energy: float = 1.0
var _lens_material: BaseMaterial3D

## Cache da cor estimada por colisor (instance_id -> Color), para não buscar materiais a cada quadro.
var _surface_colors: Dictionary = {}


func _ready() -> void:
	# A luz rebatida fica no mundo, não presa à câmera.
	bounce_light.top_level = true
	toggle_audio.stream = toggle_sound
	_noise.frequency = 1.0
	_beam_basis = global_basis.orthonormalized()
	_lens_material = _find_lens_material()
	_lens_energy = _lens_material.emission_energy_multiplier
	is_stowed = not starts_drawn
	arms.visible = starts_drawn
	_apply_on_state(starts_drawn)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed("flashlight"):
		toggle_stowed()
		get_viewport().set_input_as_handled()


## Guarda ou saca a lanterna. Com a mão ocupada (recarga), só a luz muda agora: a lanterna
## volta, ou não, quando a mão for liberada (ver set_lowered).
func toggle_stowed() -> void:
	if _gesture_timer > 0.0:
		return
	is_stowed = not is_stowed
	if is_stowed:
		_light_on_timer = -1.0
		if is_on:
			_switch(false)
		if not is_lowered:
			_play_gesture(&"Holster")
	elif not is_lowered:
		_draw()


## Chamado pelo sinal anxiety_changed (ou outra fonte de instabilidade).
func set_instability(amount: float) -> void:
	instability = clampf(amount, 0.0, 1.0)


func _draw() -> void:
	arms.visible = true
	_play_gesture(&"Draw")
	if not is_on:
		_light_on_timer = DRAW_LIGHT_DELAY


func _play_gesture(clip: StringName, speed: float = 1.0) -> void:
	arms.play(clip, speed)
	_gesture_timer = arms.clip_length(clip) / speed


func _switch(on: bool) -> void:
	_apply_on_state(on)
	toggle_audio.play()


## Abaixa a lanterna (a mão esquerda está ocupada) ou a traz de volta.
func set_lowered(lowered: bool) -> void:
	if lowered == is_lowered:
		return
	is_lowered = lowered
	if is_stowed:
		return
	if lowered:
		_play_gesture(&"Holster", LOWER_CLIP_SPEED)
	else:
		_draw()


## Chamado quando o jogador começa ou para de mirar com a arma.
func set_aiming(is_aiming: bool) -> void:
	_is_aiming = is_aiming


func _process(delta: float) -> void:
	_gesture_timer = maxf(_gesture_timer - delta, 0.0)
	if _light_on_timer >= 0.0:
		_light_on_timer -= delta
		if _light_on_timer < 0.0:
			_switch(true)

	_tremor_time += delta * lerpf(CALM_TREMOR_SPEED, PANIC_TREMOR_SPEED, instability)
	var tremor := Basis.from_euler(_tremor_sample(0) * deg_to_rad(MAX_TREMOR_DEGREES) * instability)
	var arms_offset: Vector3 = AIM_ARMS_OFFSET if _is_aiming else Vector3.ZERO
	_arms_offset = _arms_offset.lerp(arms_offset, 1.0 - exp(-AIM_ARMS_SPEED * delta))
	arms.position = _arms_offset + _tremor_sample(3) * MAX_TREMOR_OFFSET * instability
	arms.basis = tremor
	var target_basis: Basis = global_basis.orthonormalized()
	if is_lowered:
		target_basis *= Basis(Vector3.RIGHT, deg_to_rad(LOWERED_PITCH_DEGREES))
	_beam_basis = _beam_basis.slerp(target_basis, 1.0 - exp(-FOLLOW_SPEED * delta)).orthonormalized()
	# O tremor entra depois do atraso, que o suavizaria: o feixe treme junto com a mão.
	light_pivot.global_basis = _beam_basis * tremor
	if not is_on:
		return

	var center_hit: Dictionary = _cast_ray(-core_beam.global_basis.z)
	var hit_distance: float = INF
	if not center_hit.is_empty():
		hit_distance = core_beam.global_position.distance_to(center_hit.position)
	_update_bounce(center_hit)

	var near_factor: float = clampf(pow(hit_distance / NEAR_DIM_DISTANCE, 2.0), NEAR_DIM_MIN, 1.0)
	var flicker: float = _update_flicker(delta)
	core_beam.light_energy = core_energy * near_factor * flicker
	spill_beam.light_energy = spill_energy * near_factor * flicker
	bounce_light.light_energy *= flicker
	_lens_material.emission_energy_multiplier = _lens_energy * flicker


## Ruído de -1 a 1 em três eixos. first_channel separa amostras usadas para coisas diferentes.
func _tremor_sample(first_channel: int) -> Vector3:
	return Vector3(
		_noise.get_noise_1d(_tremor_time + TREMOR_NOISE_OFFSET * first_channel),
		_noise.get_noise_1d(_tremor_time + TREMOR_NOISE_OFFSET * (first_channel + 1)),
		_noise.get_noise_1d(_tremor_time + TREMOR_NOISE_OFFSET * (first_channel + 2))
	)


## Multiplicador da intensidade: oscilação contínua e, com a mão instável, falhas curtas.
func _update_flicker(delta: float) -> float:
	_shimmer_time += delta * SHIMMER_SPEED
	var level: float = 1.0 - absf(_noise.get_noise_1d(_shimmer_time)) * MAX_SHIMMER * instability
	if _dip_remaining > 0.0:
		_dip_remaining -= delta
		return level * _dip_level
	if instability < DIP_MIN_INSTABILITY:
		return level
	var panic: float = inverse_lerp(DIP_MIN_INSTABILITY, 1.0, instability)
	_dip_wait -= delta / lerpf(DIP_INTERVAL_RARE, DIP_INTERVAL_FREQUENT, panic)
	if _dip_wait <= 0.0:
		_dip_wait = randf_range(0.4, 1.6)
		_dip_remaining = randf_range(DIP_DURATION_MIN, DIP_DURATION_MAX)
		_dip_level = randf_range(DIP_LEVEL_MIN, DIP_LEVEL_MAX)
	return level


func _apply_on_state(on: bool) -> void:
	is_on = on
	core_beam.visible = on
	spill_beam.visible = on
	bounce_light.visible = on
	_lens_material.emission_enabled = on


func _find_lens_material() -> BaseMaterial3D:
	for node: Node in arms.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (node as MeshInstance3D).mesh
		for surface: int in mesh.get_surface_count():
			var material: Material = mesh.surface_get_material(surface)
			if material.resource_name == LENS_MATERIAL_NAME:
				return material as BaseMaterial3D
	return null


## Amostra a área do feixe e posiciona a luz rebatida na frente dela.
func _update_bounce(center_hit: Dictionary) -> void:
	var origin: Vector3 = core_beam.global_position
	var beam_basis: Basis = core_beam.global_basis
	var ring_angle: float = deg_to_rad(spill_beam.spot_angle * BOUNCE_RING_SPREAD)

	var hits: Array[Dictionary] = [center_hit]
	for i: int in BOUNCE_RING_SAMPLES:
		var around: float = TAU * float(i) / float(BOUNCE_RING_SAMPLES)
		var tilt: Vector3 = beam_basis.x * cos(around) + beam_basis.y * sin(around)
		hits.append(_cast_ray((-beam_basis.z).rotated(tilt.normalized(), ring_angle)))

	# Cada amostra contribui com a luz que chega x quanto a superfície reflete.
	var total_weight: float = 0.0
	var weighted_position := Vector3.ZERO
	var weighted_color := Color(0.0, 0.0, 0.0)
	for hit: Dictionary in hits:
		if hit.is_empty():
			continue
		var distance: float = maxf(origin.distance_to(hit.position), 0.01)
		var surface: Color = _surface_color(hit.collider)
		var weight: float = minf(1.0, BOUNCE_FULL_DISTANCE / distance) * surface.get_luminance()
		total_weight += weight
		weighted_position += hit.position * weight
		weighted_color += surface * weight

	if total_weight <= 0.0:
		bounce_light.light_energy = 0.0
		return
	var area_center: Vector3 = weighted_position / total_weight
	var to_flashlight: Vector3 = origin - area_center
	var pull_back: float = minf(BOUNCE_PULL_BACK, to_flashlight.length() * 0.5)
	bounce_light.global_position = area_center + to_flashlight.normalized() * pull_back
	bounce_light.light_energy = bounce_energy * total_weight / float(hits.size())
	# Normaliza a cor para que só o tom venha das superfícies; a intensidade já está na energia.
	var tint: Color = Color.WHITE.lerp(_normalized_color(weighted_color), BOUNCE_COLOR_STRENGTH)
	bounce_light.light_color = tint * core_beam.light_color


func _cast_ray(direction: Vector3) -> Dictionary:
	var origin: Vector3 = core_beam.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * core_beam.spot_range)
	return get_world_3d().direct_space_state.intersect_ray(query)


## Estima a cor da superfície pelo material do objeto atingido.
## Aproximação: usa apenas a cor base (albedo_color), ignorando texturas.
func _surface_color(collider: Object) -> Color:
	var id: int = collider.get_instance_id()
	if _surface_colors.has(id):
		return _surface_colors[id]
	var color: Color = DEFAULT_SURFACE_COLOR
	var material: Material = ColliderMaterial.find(collider)
	if material is BaseMaterial3D:
		color = (material as BaseMaterial3D).albedo_color
	_surface_colors[id] = color
	return color


func _normalized_color(color: Color) -> Color:
	var strongest: float = maxf(color.r, maxf(color.g, color.b))
	if strongest <= 0.0:
		return Color.WHITE
	return Color(color.r / strongest, color.g / strongest, color.b / strongest)
