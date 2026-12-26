class_name PlayerController
extends CharacterBody3D
## Movimentação em primeira pessoa e controle da câmera.
##
## A interação fica no InteractionRay (filho da câmera). Armas, vida e
## ansiedade serão componentes próprios, não lógica deste script.

const PITCH_LIMIT_DEGREES: float = 85.0

@export var walk_speed: float = 2.8
@export var run_speed: float = 4.6
## Velocidade enquanto mira. Não é possível correr mirando.
@export var aim_walk_speed: float = 1.6
@export var acceleration: float = 10.0
@export var deceleration: float = 14.0
@export var mouse_sensitivity: float = 0.002
## Multiplicador da sensibilidade enquanto mira, para compensar o zoom.
@export var aim_sensitivity_multiplier: float = 0.75

@onready var camera_pivot: Node3D = $CameraPivot
@onready var interaction_ray: InteractionRay = $CameraPivot/Camera3D/InteractionRay
@onready var inventory_screen: InventoryScreen = $InventoryScreen

var _pitch_limit: float = deg_to_rad(PITCH_LIMIT_DEGREES)
var _is_aiming: bool = false
var _controls_enabled: bool = true


# O cursor só é capturado após um clique na janela do jogo, nunca automaticamente,
# para não prender o cursor de quem só abriu o jogo ou trocou de janela.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		# Liberar explicitamente impede que o Godot recapture o cursor ao recuperar o foco.
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if not _controls_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view((event as InputEventMouseMotion).relative)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		get_viewport().set_input_as_handled()


## Chamado pelo sinal died do HealthComponent do jogador.
## Provisório: reinicia a cena, até existir um sistema de morte e salvamento.
func die() -> void:
	GameClock.reset()
	get_tree().reload_current_scene.call_deferred()


## Desligado, ele fica parado, sem olhar em volta, interagir nem abrir o inventário, mas continua
## sujeito ao mundo. Armas e lanterna já ignoram os comandos com o cursor livre.
func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	interaction_ray.set_process_unhandled_input(enabled)
	inventory_screen.set_process_input(enabled)


## Chamado pelo sinal aim_changed da arma equipada.
func set_aiming(is_aiming: bool) -> void:
	_is_aiming = is_aiming


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	_handle_movement(delta)
	move_and_slide()


func _rotate_view(mouse_delta: Vector2) -> void:
	var sensitivity: float = mouse_sensitivity * (aim_sensitivity_multiplier if _is_aiming else 1.0)
	rotate_y(-mouse_delta.x * sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - mouse_delta.y * sensitivity,
		-_pitch_limit,
		_pitch_limit
	)


func _handle_movement(delta: float) -> void:
	var input_dir := Vector2.ZERO
	if _controls_enabled:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)
	var target_speed: float = walk_speed
	if _is_aiming:
		target_speed = aim_walk_speed
	elif Input.is_action_pressed("run"):
		target_speed = run_speed
	var target_velocity: Vector3 = direction * target_speed
	var rate: float = acceleration if direction != Vector3.ZERO else deceleration

	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(target_velocity, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
