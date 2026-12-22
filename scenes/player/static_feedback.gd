class_name StaticFeedback
extends CanvasLayer
## Estática na visão do jogador, como uma TV fora do ar, causada por olhar para certas
## criaturas. Desviar o olhar a faz sumir.
##
## Enquanto interfere, a criatura chama add_interference() a cada quadro de física. Vale a
## fonte mais forte; sem chamadas, a estática some sozinha. Assim não é preciso avisar
## quando a criatura morre, se afasta ou sai da cena.

## Velocidade (1/s) com que a estática surge e some.
const FADE_IN_SPEED: float = 1.5
const FADE_OUT_SPEED: float = 1.5
## Ângulo (graus) entre o centro da visão e a criatura: até o primeiro, a estática é total;
## a partir do segundo (perto da borda da tela), nenhuma.
const GAZE_FULL_ANGLE: float = 12.0
const GAZE_ZERO_ANGLE: float = 38.0
## Alcance (m) da linha do olhar.
const GAZE_RANGE: float = 50.0

@onready var screen_effect: ColorRect = $ScreenEffect

## Estática exibida agora: 0 = nenhuma, 1 = máxima.
var intensity: float = 0.0

## Interferência mais forte recebida desde o último quadro de física.
var _requested: float = 0.0
var _material: ShaderMaterial


func _ready() -> void:
	_material = screen_effect.material as ShaderMaterial
	_apply()


## strength: 0 = nenhuma, 1 = criatura colada no jogador. feet e head: extremos do corpo dela.
## Quem chama garante que não há obstáculo entre os dois.
func add_interference(strength: float, feet: Vector3, head: Vector3) -> void:
	_requested = maxf(_requested, clampf(strength, 0.0, 1.0) * _gaze_amount(feet, head))


## Quanto o jogador olha para o corpo: 1 = de frente, 0 = fora da visão. Vale o ponto do corpo
## mais perto do centro da tela, porque de perto os pés e a cabeça ficam longe um do outro.
func _gaze_amount(feet: Vector3, head: Vector3) -> float:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var eyes: Vector3 = camera.global_position
	var forward: Vector3 = -camera.global_basis.z
	var body_point: Vector3 = Geometry3D.get_closest_points_between_segments(
		eyes, eyes + forward * GAZE_RANGE, feet, head
	)[1]
	var angle: float = rad_to_deg(forward.angle_to(body_point - eyes))
	return 1.0 - smoothstep(GAZE_FULL_ANGLE, GAZE_ZERO_ANGLE, angle)


func _physics_process(delta: float) -> void:
	var speed: float = FADE_IN_SPEED if _requested > intensity else FADE_OUT_SPEED
	intensity = move_toward(intensity, _requested, speed * delta)
	_requested = 0.0
	_apply()


func _apply() -> void:
	screen_effect.visible = intensity > 0.0
	_material.set_shader_parameter("intensity", intensity)
