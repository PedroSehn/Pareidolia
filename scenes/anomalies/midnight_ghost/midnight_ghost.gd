class_name MidnightGhost
extends CharacterBody3D
## Fantasma da meia-noite: vaga pelo prédio da meia-noite até o dia começar.
##
## - ABSENT: fora da madrugada, não existe para o jogo.
## - WANDERING / PAUSED: vaga pela malha de navegação, com paradas.
## - CHASING: ao ver o jogador, vai até ele; ao ouvir um tiro ou corrida (NoiseEmitter), vai mais
##   devagar até a origem do som. Sem encontrá-lo, para, procura e volta a vagar.
## - ATTACKING / RECOVERING: ergue os braços e golpeia; depois fica parado, e dá para fugir.
##
## O primeiro golpe da noite deixa o jogador com 1 de vida; o segundo mata.
## Tiros o atravessam: não tem hitboxes, e o corpo não está em nenhuma camada de colisão. Ele
## atravessa portas fechadas, que ainda escondem o jogador. Vagando, prefere o andar dele.
## Nunca entra no apartamento do protagonista (HomeArea) nem persegue quem está nele. A malha de
## navegação não pode incluir o apartamento.

enum State { ABSENT, WANDERING, PAUSED, CHASING, ATTACKING, RECOVERING }

## Grupo dos Marker3D onde ele pode aparecer.
const SPAWN_GROUP: StringName = &"ghost_spawn_points"
## Altura aproximada dos olhos do jogador acima da origem do corpo dele.
const TARGET_EYE_HEIGHT: float = 1.5
## Vida que resta depois do primeiro golpe.
const HEALTH_AFTER_FIRST_HIT: float = 1.0
const ARRIVE_DISTANCE: float = 0.5
## Sorteios de destino até achar um no andar do jogador, e diferença de altura (m) tolerada.
const WANDER_ATTEMPTS: int = 20
const SAME_FLOOR_HEIGHT: float = 1.4
const ARMS_RAISED_DEGREES: float = 85.0

@export_group("Percepção")
## Abertura (graus) do campo de visão. O alcance é o da DetectionArea.
@export var view_angle_degrees: float = 140.0
@export var anxiety_per_second: float = 0.15

@export_group("Movimento")
@export var wander_speed: float = 1.0
@export var investigate_speed: float = 2.0
## Mais rápido que o jogador andando (2.8) e mais lento que ele correndo (4.6).
@export var chase_speed: float = 3.2
@export var acceleration: float = 6.0
@export var turn_speed: float = 5.0
@export var pause_time_min: float = 1.0
@export var pause_time_max: float = 3.0
## Tempo (s) parado, procurando, ao chegar aonde o jogador estava.
@export var search_time: float = 4.0

@export_group("Ataque")
## Distância (m) do jogador que inicia o golpe, e a máxima em que ele acerta.
@export var attack_distance: float = 1.2
@export var hit_distance: float = 1.6
## Tempo (s) entre erguer os braços e acertar.
@export var attack_windup: float = 0.4
@export var attack_anxiety: float = 0.5
## Tempo (s) parado depois de golpear, acertando ou não.
@export var recovery_time: float = 3.0

## Tempo (s) para surgir. Enquanto surge, já percebe o jogador, mas não sai do lugar.
@export var fade_in_time: float = 1.5

@onready var visuals: Node3D = $Visuals
@onready var arms: Node3D = $Visuals/Arms
@onready var eye_point: Marker3D = $EyePoint
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var detection_area: Area3D = $DetectionArea

var state: State = State.ABSENT

## O jogador, enquanto está no alcance da DetectionArea.
var _target: PhysicsBody3D
var _target_anxiety: AnxietyComponent
var _target_health: HealthComponent
var _sees_target: bool = false
## Onde o jogador foi visto ou ouvido pela última vez.
var _last_known_position: Vector3
var _has_struck_tonight: bool = false

var _moving: bool = false
var _move_speed: float = 0.0
## Tempo restante do estado atual, quando ele tem duração.
var _state_timer: float = 0.0
var _material: StandardMaterial3D
var _arms_tween: Tween


func _ready() -> void:
	_material = ($Visuals/Coat as MeshInstance3D).mesh.surface_get_material(0) as StandardMaterial3D
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	GameClock.hour_changed.connect(_on_hour_changed)
	GameClock.day_started.connect(_on_day_started)
	_disappear()
	if _is_ghost_hour(GameClock.hour):
		# Os pontos de aparição podem entrar na cena depois dele.
		_appear.call_deferred()


func _physics_process(delta: float) -> void:
	# O mapa de navegação só fica pronto alguns quadros depois do início da cena.
	if NavigationServer3D.map_get_iteration_id(get_world_3d().navigation_map) == 0:
		return
	_sees_target = _can_see_target()
	if _sees_target:
		_last_known_position = _target.global_position
		_target_anxiety.add_anxiety(anxiety_per_second * delta)
	_state_timer = maxf(_state_timer - delta, 0.0)

	match state:
		State.WANDERING:
			if _sees_target:
				_chase(chase_speed)
			elif not _moving:
				_start_pause(randf_range(pause_time_min, pause_time_max))
		State.PAUSED:
			if _state_timer <= 0.0 or (_sees_target and _is_fully_visible()):
				if _sees_target:
					_chase(chase_speed)
				else:
					_start_wandering()
		State.CHASING:
			_update_chase()
		State.ATTACKING:
			if _state_timer <= 0.0:
				_strike()
		State.RECOVERING:
			if _state_timer <= 0.0:
				# Vai aonde o jogador foi visto pela última vez, mesmo que já não o veja.
				_chase(investigate_speed)
	_update_movement(delta)


# --- Madrugada ---------------------------------------------------------------

func _is_ghost_hour(hour: int) -> bool:
	return hour < GameClock.DAY_START_HOUR


func _on_hour_changed(hour: int) -> void:
	if state == State.ABSENT and _is_ghost_hour(hour):
		_appear()


func _on_day_started(_day: int) -> void:
	_disappear()


func _appear() -> void:
	var spawn_point: Node3D = _find_farthest_spawn_point()
	if spawn_point:
		global_position = spawn_point.global_position
	_has_struck_tonight = false
	for panel: Node in get_tree().get_nodes_in_group(OpenablePanel.GROUP):
		add_collision_exception_with(panel)
	add_to_group(NoiseEmitter.LISTENER_GROUP)
	show()
	set_physics_process(true)
	_start_pause(fade_in_time)
	_material.albedo_color.a = 0.0
	create_tween().tween_property(_material, "albedo_color:a", 1.0, fade_in_time)


func _disappear() -> void:
	state = State.ABSENT
	_moving = false
	velocity = Vector3.ZERO
	_sees_target = false
	hide()
	set_physics_process(false)
	if is_in_group(NoiseEmitter.LISTENER_GROUP):
		remove_from_group(NoiseEmitter.LISTENER_GROUP)


## O mais longe do jogador, para não surgir ao lado dele. Sem pontos, aparece onde foi posto na cena.
func _find_farthest_spawn_point() -> Node3D:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var farthest: Node3D = null
	var farthest_distance: float = -1.0
	for node: Node in get_tree().get_nodes_in_group(SPAWN_GROUP):
		var point := node as Node3D
		var distance: float = 0.0
		if camera:
			distance = point.global_position.distance_to(camera.global_position)
		if distance > farthest_distance:
			farthest = point
			farthest_distance = distance
	return farthest


func _is_fully_visible() -> bool:
	return _material.albedo_color.a >= 1.0


# --- Percepção ---------------------------------------------------------------

func _on_body_entered(body: Node3D) -> void:
	# O jogador é identificado por ter um AnxietyComponent, como nas outras criaturas.
	var anxiety: AnxietyComponent = _find_component(body, AnxietyComponent)
	if anxiety:
		_target = body as PhysicsBody3D
		_target_anxiety = anxiety
		_target_health = _find_component(body, HealthComponent)


func _on_body_exited(body: Node3D) -> void:
	if body == _target:
		_target = null
		_target_anxiety = null
		_target_health = null


## Chamado pelo NoiseEmitter quando um ruído chega até ele.
func hear_noise(noise_position: Vector3) -> void:
	if _sees_target or not state in [State.WANDERING, State.PAUSED, State.CHASING]:
		return
	_last_known_position = noise_position
	if _is_fully_visible():
		_chase(investigate_speed)


func _can_see_target() -> bool:
	if _target == null or HomeArea.has_body(_target):
		return false
	var to_target: Vector3 = _target.global_position - global_position
	to_target.y = 0.0
	if (-global_basis.z).angle_to(to_target) > deg_to_rad(view_angle_degrees) * 0.5:
		return false
	var query := PhysicsRayQueryParameters3D.create(
		eye_point.global_position, _target.global_position + Vector3.UP * TARGET_EYE_HEIGHT
	)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == _target


## Procura um componente entre os filhos diretos do corpo.
func _find_component(body: Node, component_type: Script) -> Node:
	for child: Node in body.get_children():
		if is_instance_of(child, component_type):
			return child
	return null


# --- Comportamento -----------------------------------------------------------

func _start_wandering() -> void:
	state = State.WANDERING
	_walk_to(_pick_wander_point(), wander_speed)


func _pick_wander_point() -> Vector3:
	var map: RID = get_world_3d().navigation_map
	var camera: Camera3D = get_viewport().get_camera_3d()
	var point := Vector3.ZERO
	for attempt: int in WANDER_ATTEMPTS:
		point = NavigationServer3D.map_get_random_point(map, 1, true)
		if camera and absf(camera.global_position.y - TARGET_EYE_HEIGHT - point.y) < SAME_FLOOR_HEIGHT:
			break
	return point


func _start_pause(duration: float) -> void:
	state = State.PAUSED
	_moving = false
	_state_timer = duration


func _chase(speed: float) -> void:
	state = State.CHASING
	_walk_to(_last_known_position, speed)


func _update_chase() -> void:
	if _sees_target:
		if global_position.distance_to(_target.global_position) <= attack_distance:
			_start_attack()
		else:
			_walk_to(_last_known_position, chase_speed)
	elif not _moving:
		# Chegou o mais perto que podia e não o encontrou.
		_start_pause(search_time)


func _start_attack() -> void:
	state = State.ATTACKING
	_moving = false
	_state_timer = attack_windup
	_move_arms(ARMS_RAISED_DEGREES, attack_windup)


func _strike() -> void:
	# Exige vê-lo: o golpe não atravessa paredes nem alcança quem entrou em casa.
	if _sees_target and global_position.distance_to(_target.global_position) <= hit_distance:
		_hit_target()
	state = State.RECOVERING
	_state_timer = recovery_time
	_move_arms(0.0, recovery_time)


func _hit_target() -> void:
	_target_anxiety.add_anxiety(attack_anxiety)
	if _has_struck_tonight:
		_target_health.kill()
		return
	_has_struck_tonight = true
	_target_health.apply_damage(
		_target_health.current_health - HEALTH_AFTER_FIRST_HIT,
		_target.global_position - global_position
	)


func _move_arms(angle_degrees: float, duration: float) -> void:
	if _arms_tween:
		_arms_tween.kill()
	_arms_tween = create_tween()
	_arms_tween.tween_property(arms, "rotation_degrees:x", angle_degrees, duration)


# --- Movimento ---------------------------------------------------------------

func _walk_to(destination: Vector3, speed: float) -> void:
	navigation_agent.target_position = destination
	_move_speed = speed
	_moving = true


func _update_movement(delta: float) -> void:
	var desired := Vector3.ZERO
	if _moving:
		if (
			navigation_agent.is_navigation_finished()
			or global_position.distance_to(navigation_agent.target_position) < ARRIVE_DISTANCE
		):
			_moving = false
		else:
			desired = navigation_agent.get_next_path_position() - global_position
			desired.y = 0.0
			desired = desired.normalized() * _move_speed
			_face(global_position + desired, delta)
	elif _sees_target:
		_face(_last_known_position, delta)
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)
	velocity += get_gravity() * delta
	move_and_slide()


func _face(point: Vector3, delta: float) -> void:
	var direction: Vector3 = point - global_position
	if Vector2(direction.x, direction.z).length() < 0.01:
		return
	var target_yaw: float = atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))
