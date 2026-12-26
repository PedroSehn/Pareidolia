class_name Wrapper
extends CharacterBody3D
## The Wrapper: humanoide sem rosto, com os braços presos ao corpo. Não corre: caminha.
##
## - WANDERING / PAUSED: vaga nervoso perto de onde começou, com paradas curtas.
## - Ao ver o jogador, ou ouvir um tiro ou corrida (NoiseEmitter), caminha até ele
##   (APPROACHING). Sem vê-lo, vai até o último ponto conhecido, para e volta a vagar.
## - Enquanto o jogador olha para ele, a visão se enche de estática, mais intensa quanto mais
##   perto (StaticFeedback). Não depende de ele ter notado o jogador.
## - De perto, dá um bote com o corpo (ATTACKING).
## - Todo tiro o empurra, o faz parar por um instante e dobra a região atingida
##   (WrapperHitReaction).
## - Com uma porta como alvo (target_door), vai até ela e a quebra a cabeçadas (BATTERING). Só
##   larga a porta se vir o jogador ou levar um tiro, e depois volta a ela.
## - Cabeça: dano dobrado. Pernas: meio dano, e um tiro enquanto ele se aproxima o derruba (DOWNED).
##
## O modelo não tem animação de morte: o corpo tomba por código, e o WrapperDeathPose
## amolece os ossos, derruba a cabeça e faz os espasmos.

enum State { WANDERING, PAUSED, APPROACHING, ATTACKING, DOWNED, DEAD, BATTERING }

const GRAVITY: float = 9.8
## Altura aproximada dos olhos do jogador acima da origem do corpo dele.
const TARGET_EYE_HEIGHT: float = 1.5
const ANIM_IDLE: StringName = &"Idle_Watchful"
const ANIM_WALK: StringName = &"Walk_Nervous"
const ANIM_ATTACK: StringName = &"Attack_Lunge"
const ANIM_DOWN: StringName = &"WallSlam_Recover"
const ANIM_BLEND: float = 0.25
## Velocidade (m/s) em que os pés do clipe de caminhada não deslizam.
const WALK_CLIP_SPEED: float = 0.4
## O clipe de queda começa com um choque contra a parede; pula direto para a queda (s).
const DOWN_CLIP_START: float = 0.45
## Velocidade (m/s) com que o modelo é recentralizado no bote (ver _update_visuals_offset).
const VISUALS_OFFSET_SPEED: float = 1.2
const ARRIVE_DISTANCE: float = 0.6
## Folga (m) para considerar que chegou à frente da porta.
const DOOR_REACH: float = 1.0
## Limite de quadros esperando a malha de navegação ficar pronta.
const NAVIGATION_WAIT_FRAMES: int = 120
## Tempo (s) parado ao levar um tiro e velocidade (m/s) do empurrão.
const FLINCH_TIME: float = 0.45
const HIT_PUSH_SPEED: float = 2.2
const DEATH_FALL_TIME: float = 0.6
## Altura (m) do eixo do corpo deitado de costas e de bruços, para encostar no chão sem afundar.
const DEAD_HEIGHT_ON_BACK: float = 0.16
const DEAD_HEIGHT_ON_FRONT: float = 0.11
## Ao morrer, a respiração some neste tempo (s), em vez de ser cortada.
const BREATH_FADE_TIME: float = 0.4
const BREATH_SILENT_DB: float = -60.0

@export_group("Percepção")
## Abertura (graus) do campo de visão. O alcance é o da DetectionArea.
@export var view_angle_degrees: float = 140.0
@export var anxiety_per_second: float = 0.1

@export_group("Estática")
## Distância (m) em que a estática começa e em que chega ao máximo.
@export var static_start_distance: float = 11.0
@export var static_full_distance: float = 1.5

@export_group("Movimento")
@export var wander_speed: float = 0.7
@export var approach_speed: float = 1.3
@export var acceleration: float = 6.0
@export var turn_speed: float = 5.0
## Raio (m) em volta da posição inicial onde ele vaga.
@export var wander_radius: float = 9.0
@export var pause_time_min: float = 1.0
@export var pause_time_max: float = 3.5
## Tempo (s) parado, procurando, ao chegar aonde o jogador estava.
@export var search_time: float = 5.0
## Intervalo (s) entre atualizações do caminho até o jogador.
@export var repath_interval: float = 0.25

@export_group("Ataque")
## Distância (m) do jogador que dispara o bote.
@export var attack_distance: float = 1.7
## Distância (m) máxima em que o bote acerta: recuar a tempo evita o golpe.
@export var hit_distance: float = 1.6
@export var attack_damage: float = 25.0
@export var attack_anxiety: float = 0.25
## Momento (s) do clipe em que o corpo começa a avançar e em que o golpe acerta.
@export var lunge_start_time: float = 0.45
@export var attack_hit_time: float = 0.67
@export var lunge_speed: float = 2.5
## Distância (m) do jogador em que o avanço para, para o corpo não atravessar a câmera.
@export var lunge_stop_distance: float = 1.35

@export_group("Porta")
## Porta que ele tenta quebrar. Sem ela, apenas vaga.
@export var target_door: ApartmentDoor
@export var door_walk_speed: float = 0.9
## Intervalo (s) entre as cabeçadas e distância (m) da porta de onde ele as dá.
@export var batter_interval: float = 3.0
@export var batter_distance: float = 0.8

@onready var visuals: Node3D = $Visuals
@onready var hit_reaction: WrapperHitReaction = $Visuals/Armature/Skeleton3D/HitReaction
@onready var death_pose: WrapperDeathPose = $Visuals/Armature/Skeleton3D/DeathPose
@onready var eye_point: Node3D = $EyePoint
@onready var breath_audio: AudioStreamPlayer3D = $EyePoint/BreathAudio
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var health: HealthComponent = $HealthComponent
@onready var detection_area: Area3D = $DetectionArea

var state: State = State.WANDERING

var _target: Node3D
var _target_anxiety: AnxietyComponent
var _target_health: HealthComponent
var _target_static: StaticFeedback
var _sees_target: bool = false
## Onde o jogador foi visto ou ouvido pela última vez.
var _last_known_position: Vector3

var _home: Vector3
var _navigation_ready: bool = false
var _moving: bool = false
var _move_speed: float = 0.0
## Tempo restante da parada atual.
var _pause_timer: float = 0.0
var _repath_timer: float = 0.0
## Tempo desde o início do bote.
var _attack_time: float = 0.0
var _attack_landed: bool = false
## Tempo desde o início da cabeçada atual.
var _batter_time: float = 0.0
var _batter_landed: bool = false

var _visuals_rest: Transform3D
## Tempo restante parado por causa de um tiro.
var _flinch_timer: float = 0.0
## Progresso da queda ao morrer (0 a 1) e sentido: 1 = para trás, -1 = para a frente.
var _death_progress: float = 0.0
var _death_direction: float = 1.0

var _animation_player: AnimationPlayer


func _ready() -> void:
	_home = global_position
	_visuals_rest = visuals.transform
	add_to_group(NoiseEmitter.LISTENER_GROUP)
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	health.died.connect(_die)
	for node: Node in find_children("*", "Area3D", true, false):
		if node is Hitbox:
			(node as Hitbox).hit_received.connect(_on_hit_received)
	_animation_player = visuals.find_children("*", "AnimationPlayer").front() as AnimationPlayer
	for animation_name: StringName in [ANIM_IDLE, ANIM_WALK]:
		_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_animation_player.animation_finished.connect(_on_animation_finished)
	_play(ANIM_IDLE)
	# Ponto aleatório do loop: dois deles não respiram juntos.
	breath_audio.play(randf() * breath_audio.stream.get_length())
	_wait_for_navigation()


## O mapa de navegação só fica pronto alguns quadros depois do início.
func _wait_for_navigation() -> void:
	var map: RID = get_world_3d().navigation_map
	for attempt: int in NAVIGATION_WAIT_FRAMES:
		await get_tree().physics_frame
		# Consultar o mapa antes da primeira sincronização gera erro.
		if NavigationServer3D.map_get_iteration_id(map) == 0:
			continue
		var closest: Vector3 = NavigationServer3D.map_get_closest_point(map, global_position)
		if closest.distance_to(global_position) < 1.5:
			break
	_navigation_ready = true
	if state == State.WANDERING:
		_start_wandering()


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		_update_death(delta)
	if state == State.DEAD or not _navigation_ready:
		_apply_gravity(delta)
		move_and_slide()
		return

	_flinch_timer = maxf(_flinch_timer - delta, 0.0)
	_sees_target = _can_see_target()
	if _target:
		_apply_static()
	if _sees_target:
		_last_known_position = _target.global_position
		_target_anxiety.add_anxiety(anxiety_per_second * delta)

	match state:
		State.WANDERING:
			if _sees_target:
				_start_approach()
			elif not _moving:
				if _has_door_to_break() and _distance_to_door_front() < DOOR_REACH:
					_start_battering()
				else:
					_start_pause(randf_range(pause_time_min, pause_time_max))
		State.PAUSED:
			_pause_timer -= delta
			if _sees_target:
				_start_approach()
			elif _pause_timer <= 0.0:
				_start_wandering()
		State.APPROACHING:
			_update_approach(delta)
		State.ATTACKING:
			_update_attack(delta)
		State.BATTERING:
			_update_battering(delta)

	_update_movement(delta)
	_update_visuals_offset(delta)
	_update_animation()


# --- Percepção ---------------------------------------------------------------

func _on_body_entered(body: Node3D) -> void:
	# O jogador é identificado por ter um AnxietyComponent, como na AnxietyZone.
	var anxiety: AnxietyComponent = _find_component(body, AnxietyComponent)
	if anxiety:
		_target = body
		_target_anxiety = anxiety
		_target_health = _find_component(body, HealthComponent)
		_target_static = _find_component(body, StaticFeedback)


func _on_body_exited(body: Node3D) -> void:
	if body == _target:
		_sees_target = false
		_target = null
		_target_anxiety = null
		_target_health = null
		_target_static = null


## Chamado pelo NoiseEmitter quando um ruído chega até a criatura.
func hear_noise(noise_position: Vector3) -> void:
	if state == State.DEAD or _sees_target:
		return
	_last_known_position = noise_position
	if _navigation_ready and state in [State.WANDERING, State.PAUSED]:
		_start_approach()


func _can_see_target() -> bool:
	# Caído, ele não enxerga.
	if _target == null or state == State.DOWNED:
		return false
	var to_target: Vector3 = _target.global_position - global_position
	to_target.y = 0.0
	if (-global_basis.z).angle_to(to_target) > deg_to_rad(view_angle_degrees) * 0.5:
		return false
	return _has_line_of_sight_to_target()


func _has_line_of_sight_to_target() -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		eye_point.global_position, _target.global_position + Vector3.UP * TARGET_EYE_HEIGHT
	)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == _target


func _apply_static() -> void:
	if _target_static == null or not _has_line_of_sight_to_target():
		return
	var distance: float = global_position.distance_to(_target.global_position)
	var proximity: float = clampf(inverse_lerp(static_start_distance, static_full_distance, distance), 0.0, 1.0)
	# Ao quadrado: discreta de longe, só pesa mesmo de perto.
	_target_static.add_interference(proximity * proximity, global_position, eye_point.global_position)


## Procura um componente entre os filhos diretos do corpo.
func _find_component(body: Node, component_type: Script) -> Node:
	for child: Node in body.get_children():
		if is_instance_of(child, component_type):
			return child
	return null


# --- Comportamento -----------------------------------------------------------

func _start_wandering() -> void:
	state = State.WANDERING
	if _has_door_to_break():
		_walk_to(target_door.get_front_point(batter_distance), door_walk_speed)
		return
	var offset := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * wander_radius * sqrt(randf())
	_walk_to(
		NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, _home + offset),
		wander_speed
	)


func _start_pause(duration: float) -> void:
	state = State.PAUSED
	_moving = false
	_pause_timer = duration


func _start_approach() -> void:
	state = State.APPROACHING
	_repath_timer = repath_interval
	_walk_to(_last_known_position, approach_speed)


func _update_approach(delta: float) -> void:
	if _sees_target and global_position.distance_to(_target.global_position) <= attack_distance:
		_start_attack()
		return
	_repath_timer -= delta
	if _repath_timer <= 0.0:
		_repath_timer = repath_interval
		_walk_to(_last_known_position, approach_speed)
	elif not _moving and not _sees_target:
		# Chegou aonde o jogador estava e não o encontrou.
		_start_pause(search_time)


func _start_attack() -> void:
	state = State.ATTACKING
	_moving = false
	_attack_time = 0.0
	_attack_landed = false
	_play(ANIM_ATTACK)


## O fim do bote vem de _on_animation_finished.
func _update_attack(delta: float) -> void:
	_attack_time += delta
	if _attack_time < lunge_start_time:
		# Só mira durante a preparação: depois disso dá para desviar para o lado.
		if _target:
			_face(_target.global_position, delta)
	elif not _attack_landed and _attack_time >= attack_hit_time:
		_attack_landed = true
		# Exige ver o jogador: o golpe não atravessa paredes nem acerta quem está atrás.
		if _sees_target and global_position.distance_to(_target.global_position) <= hit_distance:
			if _target_health:
				_target_health.apply_damage(attack_damage, _target.global_position - global_position)
			_target_anxiety.add_anxiety(attack_anxiety)


func _has_door_to_break() -> bool:
	return target_door != null and not target_door.is_broken


func _distance_to_door_front() -> float:
	return global_position.distance_to(target_door.get_front_point(batter_distance))


func _start_battering() -> void:
	state = State.BATTERING
	_moving = false
	# A primeira cabeçada sai quase na hora.
	_batter_time = batter_interval - 0.5
	_batter_landed = true


func _update_battering(delta: float) -> void:
	if _sees_target:
		_start_approach()
		return
	if not _has_door_to_break():
		# Passa a vagar em volta da porta que quebrou.
		_home = global_position
		_start_pause(search_time)
		return
	_face(target_door.global_position, delta)
	_batter_time += delta
	if _batter_time >= batter_interval:
		_batter_time = 0.0
		_batter_landed = false
		_play(ANIM_ATTACK)
	elif not _batter_landed and _batter_time >= attack_hit_time:
		_batter_landed = true
		target_door.batter()


func _on_animation_finished(animation_name: StringName) -> void:
	if (
		(state == State.ATTACKING and animation_name == ANIM_ATTACK)
		or (state == State.DOWNED and animation_name == ANIM_DOWN)
	):
		# Volta a caminhar até o jogador, ou até onde ele foi visto ou ouvido.
		_start_approach()
	elif state == State.BATTERING and animation_name == ANIM_ATTACK:
		_play(ANIM_IDLE)


# --- Dano e morte ------------------------------------------------------------

func _on_hit_received(hitbox: Hitbox, _damage: float, hit_position: Vector3, hit_normal: Vector3) -> void:
	# O sentido do tiro: para longe do jogador, ou contra a superfície se ele estiver fora de alcance.
	var push: Vector3 = global_position - _target.global_position if _target else -hit_normal
	push.y = 0.0
	push = push.normalized()
	hit_reaction.react(hitbox.name, hit_position, push)
	if state == State.DEAD:
		return
	_flinch_timer = FLINCH_TIME
	velocity.x = push.x * HIT_PUSH_SPEED
	velocity.z = push.z * HIT_PUSH_SPEED
	if state == State.APPROACHING and hitbox.name.begins_with("Leg"):
		state = State.DOWNED
		_moving = false
		velocity.x = 0.0
		velocity.z = 0.0
		_play(ANIM_DOWN)
		_animation_player.seek(DOWN_CLIP_START)
	elif state == State.BATTERING and _target:
		_last_known_position = _target.global_position
		_start_approach()


func _die() -> void:
	_sees_target = false
	# Caído, já está no meio do caminho até o chão.
	_death_progress = 0.6 if state == State.DOWNED else 0.0
	if _target and state != State.DOWNED:
		# Cai para longe do jogador.
		var to_target: Vector3 = _target.global_position - global_position
		_death_direction = 1.0 if to_target.dot(-global_basis.z) >= 0.0 else -1.0
	state = State.DEAD
	_moving = false
	velocity.x = 0.0
	velocity.z = 0.0
	remove_from_group(NoiseEmitter.LISTENER_GROUP)
	CorpseCollision.disable(self)
	_play(ANIM_IDLE)
	death_pose.collapse(global_basis.z * _death_direction)
	var fade: Tween = create_tween()
	fade.tween_property(breath_audio, "volume_db", BREATH_SILENT_DB, BREATH_FADE_TIME)
	fade.tween_callback(breath_audio.stop)


## Tomba em torno dos pés, acelerando como um corpo em queda.
func _update_death(delta: float) -> void:
	if _death_progress >= 1.0:
		return
	_death_progress = minf(_death_progress + delta / DEATH_FALL_TIME, 1.0)
	var eased: float = _death_progress * _death_progress
	var fall := Basis(Vector3.RIGHT, PI * 0.5 * eased * _death_direction)
	var height: float = DEAD_HEIGHT_ON_BACK if _death_direction > 0.0 else DEAD_HEIGHT_ON_FRONT
	visuals.transform = Transform3D(fall, Vector3.UP * height * eased) * _visuals_rest
	if _death_progress >= 1.0:
		_animation_player.pause()
		death_pose.land()


# --- Movimento e animação ----------------------------------------------------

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
			if _flinch_timer > 0.0:
				desired = Vector3.ZERO
	elif state == State.ATTACKING and _attack_time >= lunge_start_time and _attack_time < attack_hit_time:
		if _target == null or global_position.distance_to(_target.global_position) > lunge_stop_distance:
			desired = -global_basis.z * lunge_speed
	elif state == State.BATTERING and _flinch_timer <= 0.0:
		# A navegação para um pouco antes: encosta na distância certa.
		var to_front: Vector3 = target_door.get_front_point(batter_distance) - global_position
		to_front.y = 0.0
		if to_front.length() > 0.1:
			desired = to_front.normalized() * wander_speed
	var rate: float = acceleration * (4.0 if state == State.ATTACKING else 1.0)
	velocity.x = move_toward(velocity.x, desired.x, rate * delta)
	velocity.z = move_toward(velocity.z, desired.z, rate * delta)
	_apply_gravity(delta)
	move_and_slide()


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta


## Gira o corpo (só no eixo vertical) para encarar um ponto.
func _face(point: Vector3, delta: float) -> void:
	var direction: Vector3 = point - global_position
	direction.y = 0.0
	if direction.length() < 0.05:
		return
	var desired := Basis.looking_at(direction, Vector3.UP)
	global_basis = global_basis.orthonormalized().slerp(desired, 1.0 - exp(-turn_speed * delta))


## Os clipes de caminhada e repouso têm o corpo atrás da origem, o que a posição de Visuals
## compensa. O clipe do bote já é centrado: sem desfazer isso, ele atravessaria o jogador.
func _update_visuals_offset(delta: float) -> void:
	var offset: float = 0.0 if state in [State.ATTACKING, State.BATTERING] else _visuals_rest.origin.z
	visuals.position.z = move_toward(visuals.position.z, offset, VISUALS_OFFSET_SPEED * delta)


func _update_animation() -> void:
	if state in [State.ATTACKING, State.DOWNED, State.BATTERING]:
		return
	var speed: float = Vector2(velocity.x, velocity.z).length()
	# Empurrado por um tiro, desliza para trás: não pode parecer que caminha.
	if speed > 0.15 and _flinch_timer <= 0.0:
		_play(ANIM_WALK)
		_animation_player.speed_scale = speed / WALK_CLIP_SPEED
	else:
		_play(ANIM_IDLE)


func _play(animation_name: StringName) -> void:
	if _animation_player.current_animation != animation_name:
		_animation_player.speed_scale = 1.0
		_animation_player.play(animation_name, ANIM_BLEND)
