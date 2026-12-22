class_name Vael
extends CharacterBody3D
## Vael: olho gigante.
##
## - Repousa no chão, olhando ao redor, e só enxerga dentro de um cone à frente.
## - Ao ver o jogador (ou ao ser atingido), levanta voo e passa a se mover de forma
##   evasiva: dispara de um ponto a outro em volta do jogador, com pausas curtas,
##   sempre encarando-o. Isso dificulta acertar a íris.
## - Enquanto mantém o jogador no campo de visão, aumenta a ansiedade dele e o avisa
##   pelo WatchedComponent (o jogador reage com efeitos de tela e som).
## - Só morre com um tiro no centro da íris (IrisHitbox, morte instantânea). Tiros na
##   pele (SkinHitbox) não causam dano, apenas o empurram e o fazem piscar.
## - Se perder o jogador de vista por um tempo, pousa e volta a repousar.

enum State { RESTING, FLYING, LANDING, DEAD }

const GRAVITY: float = 9.8
## Altura aproximada dos olhos do jogador acima da origem do corpo dele.
const TARGET_EYE_HEIGHT: float = 1.5
## Osso do modelo que move a íris; a IrisHitbox o acompanha.
const IRIS_BONE: String = "Bone.011"
const ANIM_RESTING: StringName = &"turning eye"
const ANIM_FLYING: StringName = &"ArmatureAction"
const ANIM_BLINK: StringName = &"blinking"
## Distância (m) em que um ponto de esquiva é considerado alcançado.
const DODGE_ARRIVE_DISTANCE: float = 0.3
## Folga (m) mantida entre o ponto de esquiva e obstáculos no caminho.
const DODGE_WALL_MARGIN: float = 0.8

@export_group("Percepção")
## Abertura (graus) do campo de visão enquanto repousa. Voando, ele vê em qualquer direção.
@export var resting_view_angle_degrees: float = 120.0
## Tempo (s) sem ver o jogador até desistir e pousar.
@export var lose_interest_time: float = 8.0
@export var anxiety_per_second: float = 0.12

@export_group("Voo")
## Faixa de altura (m) do centro do olho, acima do chão onde ele repousava.
@export var hover_height_min: float = 1.3
@export var hover_height_max: float = 2.4
## Faixa de distância (m) que ele tenta manter do jogador.
@export var preferred_distance_min: float = 4.0
@export var preferred_distance_max: float = 9.0
## Deslocamento lateral (m) de cada esquiva.
@export var dodge_distance_min: float = 1.5
@export var dodge_distance_max: float = 3.5
@export var dodge_speed: float = 7.0
@export var acceleration: float = 20.0
## Pausa (s) entre esquivas: janelas curtas para o jogador acertar.
@export var dodge_pause_min: float = 0.2
@export var dodge_pause_max: float = 0.7
@export var turn_speed: float = 8.0
@export var landing_speed: float = 1.5

@export_group("Reações")
## Velocidade (m/s) do empurrão ao levar um tiro na pele.
@export var hit_knockback: float = 5.0
@export var blink_interval_min: float = 2.5
@export var blink_interval_max: float = 6.0

@onready var eye_pivot: Node3D = $EyePivot
@onready var visuals: Node3D = $EyePivot/Visuals
@onready var health: HealthComponent = $HealthComponent
@onready var iris_hitbox: Hitbox = $EyePivot/Visuals/HitboxContainer/IrisHitbox
@onready var hitbox_container: Node3D = $EyePivot/Visuals/HitboxContainer
@onready var detection_area: Area3D = $DetectionArea

var state: State = State.RESTING

var _target: Node3D
var _target_anxiety: AnxietyComponent
var _target_watched: WatchedComponent
var _sees_target: bool = false
var _time_since_seen: float = 0.0
var _ground_height: float = 0.0
var _dodge_target: Vector3
var _dodge_pause: float = 0.0
var _blink_timer: float = 0.0

var _animation_player: AnimationPlayer
var _skeleton: Skeleton3D
var _iris_bone: int = -1
## Posição da IrisHitbox relativa ao osso da íris, medida na pose de repouso.
var _iris_offset: Transform3D


func _ready() -> void:
	_ground_height = global_position.y
	_blink_timer = randf_range(blink_interval_min, blink_interval_max)
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	health.died.connect(_die)
	for hitbox: Node in hitbox_container.get_children():
		if hitbox is Hitbox:
			(hitbox as Hitbox).hit_received.connect(_on_hit_received)
	_setup_model()
	_play_state_animation()


func _setup_model() -> void:
	_animation_player = visuals.find_children("*", "AnimationPlayer").front() as AnimationPlayer
	for animation_name: StringName in [ANIM_RESTING, ANIM_FLYING]:
		if _animation_player.has_animation(animation_name):
			_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_animation_player.animation_finished.connect(_on_animation_finished)

	_skeleton = visuals.find_children("*", "Skeleton3D").front() as Skeleton3D
	_iris_bone = _skeleton.find_bone(IRIS_BONE)
	if _iris_bone == -1:
		push_warning("Vael: osso '%s' não encontrado; a IrisHitbox não acompanhará a íris." % IRIS_BONE)
		return
	var bone_rest: Transform3D = _skeleton.global_transform * _skeleton.get_bone_global_rest(_iris_bone)
	_iris_offset = bone_rest.affine_inverse() * iris_hitbox.global_transform


func _physics_process(delta: float) -> void:
	_follow_iris_bone()
	if state == State.DEAD:
		_fall(delta)
		return

	_set_sees_target(_can_see_target())
	if _sees_target:
		_time_since_seen = 0.0
		_target_anxiety.add_anxiety(anxiety_per_second * delta)
	else:
		_time_since_seen += delta

	match state:
		State.RESTING:
			_fall(delta)
			if _sees_target:
				_take_off()
		State.FLYING:
			_fly(delta)
			if _time_since_seen > lose_interest_time:
				_set_state(State.LANDING)
		State.LANDING:
			_land(delta)
			if _sees_target:
				_take_off()

	_face_target(delta)
	_update_blink(delta)


# --- Percepção ---------------------------------------------------------------

func _on_body_entered(body: Node3D) -> void:
	var anxiety: AnxietyComponent = _find_component(body, AnxietyComponent)
	if anxiety:
		_target = body
		_target_anxiety = anxiety
		_target_watched = _find_component(body, WatchedComponent)


func _on_body_exited(body: Node3D) -> void:
	if body == _target:
		_set_sees_target(false)
		_target = null
		_target_anxiety = null
		_target_watched = null


func _set_sees_target(sees: bool) -> void:
	if sees == _sees_target:
		return
	_sees_target = sees
	if _target_watched:
		_target_watched.set_watcher(self, sees)


func _can_see_target() -> bool:
	if _target == null:
		return false
	var eye_position: Vector3 = eye_pivot.global_position
	var target_point: Vector3 = _target.global_position + Vector3.UP * TARGET_EYE_HEIGHT
	if state == State.RESTING:
		var to_target: Vector3 = target_point - eye_position
		if _eye_forward().angle_to(to_target) > deg_to_rad(resting_view_angle_degrees) * 0.5:
			return false
	var query := PhysicsRayQueryParameters3D.create(eye_position, target_point)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider == _target


## Direção para onde o olho (íris) aponta. O EyePivot é orientado com -Z para a frente.
func _eye_forward() -> Vector3:
	return -eye_pivot.global_basis.z.normalized()


## Procura um componente entre os filhos diretos do corpo, como a AnxietyZone faz.
## O jogador é identificado por ter um AnxietyComponent.
func _find_component(body: Node, component_type: Script) -> Node:
	for child: Node in body.get_children():
		if is_instance_of(child, component_type):
			return child
	return null


# --- Movimento ---------------------------------------------------------------

func _set_state(new_state: State) -> void:
	state = new_state
	_play_state_animation()


func _take_off() -> void:
	_set_state(State.FLYING)
	# Primeiro movimento: subir até a altura de voo, antes de começar a esquivar.
	_dodge_target = Vector3(
		global_position.x,
		_ground_height + randf_range(hover_height_min, hover_height_max) - eye_pivot.position.y,
		global_position.z
	)
	_dodge_pause = 0.0


func _fly(delta: float) -> void:
	var desired_velocity := Vector3.ZERO
	if _dodge_pause > 0.0:
		_dodge_pause -= delta
		if _dodge_pause <= 0.0:
			_pick_dodge_target()
	else:
		var to_dodge: Vector3 = _dodge_target - global_position
		if to_dodge.length() < DODGE_ARRIVE_DISTANCE:
			_dodge_pause = randf_range(dodge_pause_min, dodge_pause_max)
		else:
			desired_velocity = to_dodge.normalized() * dodge_speed
	velocity = velocity.move_toward(desired_velocity, acceleration * delta)
	move_and_slide()
	# Bateu em algo no caminho: escolhe outro ponto.
	if get_slide_collision_count() > 0 and _dodge_pause <= 0.0:
		_pick_dodge_target()


## Escolhe um ponto ao lado do jogador, dentro da faixa de distância e de altura.
func _pick_dodge_target() -> void:
	var center: Vector3 = _target.global_position if _target else global_position
	var away: Vector3 = global_position - center
	away.y = 0.0
	if away.length() < 0.1:
		away = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	var distance: float = clampf(
		away.length() + randf_range(-1.5, 1.5), preferred_distance_min, preferred_distance_max
	)
	away = away.normalized()
	var side: Vector3 = away.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0)
	var point: Vector3 = center + away * distance + side * randf_range(dodge_distance_min, dodge_distance_max)
	point.y = _ground_height + randf_range(hover_height_min, hover_height_max) - eye_pivot.position.y

	# Encurta o trajeto se houver uma parede no caminho.
	var from: Vector3 = eye_pivot.global_position
	var to: Vector3 = point + eye_pivot.position
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var path: Vector3 = to - from
		var free_length: float = maxf(from.distance_to(hit.position) - DODGE_WALL_MARGIN, 0.0)
		point = from + path.normalized() * free_length - eye_pivot.position
	_dodge_target = point


func _land(delta: float) -> void:
	velocity = velocity.move_toward(Vector3.DOWN * landing_speed, acceleration * delta)
	move_and_slide()
	if is_on_floor():
		_set_state(State.RESTING)


func _fall(delta: float) -> void:
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
	else:
		velocity.y -= GRAVITY * delta
	move_and_slide()


func _face_target(delta: float) -> void:
	# Repousando sem ver o jogador, o olho fica parado e a animação o faz olhar ao redor.
	if _target == null or (state == State.RESTING and not _sees_target):
		return
	var direction: Vector3 = (_target.global_position + Vector3.UP * TARGET_EYE_HEIGHT) - eye_pivot.global_position
	if direction.length() < 0.01 or absf(direction.normalized().dot(Vector3.UP)) > 0.99:
		return
	var desired := Basis.looking_at(direction, Vector3.UP)
	eye_pivot.global_basis = eye_pivot.global_basis.orthonormalized().slerp(
		desired, 1.0 - exp(-turn_speed * delta)
	)


# --- Dano e morte ------------------------------------------------------------

func _on_hit_received(_hitbox: Hitbox, _damage: float, _hit_position: Vector3, hit_normal: Vector3) -> void:
	if state == State.DEAD:
		return
	velocity += -hit_normal * hit_knockback
	_blink()
	if state == State.FLYING:
		# Assustado: foge imediatamente para outro ponto.
		_dodge_pause = 0.0
		_pick_dodge_target()
	else:
		_time_since_seen = 0.0
		_take_off()


func _die() -> void:
	_set_sees_target(false)
	state = State.DEAD
	CorpseCollision.disable(self)
	# Fecha o olho: para a animação de piscar no meio, com as pálpebras fechadas.
	if _animation_player.has_animation(ANIM_BLINK):
		_animation_player.play(ANIM_BLINK)
		_animation_player.seek(_animation_player.current_animation_length * 0.5, true)
		_animation_player.pause()


# --- Animação ----------------------------------------------------------------

func _play_state_animation() -> void:
	if _animation_player == null:
		return
	var animation_name: StringName = ANIM_FLYING if state == State.FLYING else ANIM_RESTING
	if _animation_player.has_animation(animation_name):
		_animation_player.play(animation_name, 0.2)


func _blink() -> void:
	if _animation_player.has_animation(ANIM_BLINK):
		_animation_player.play(ANIM_BLINK, 0.05)


func _update_blink(delta: float) -> void:
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_blink_timer = randf_range(blink_interval_min, blink_interval_max)
		_blink()


func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == ANIM_BLINK and state != State.DEAD:
		_play_state_animation()


## Mantém a IrisHitbox sobre a íris quando uma animação move o osso dela.
func _follow_iris_bone() -> void:
	if _iris_bone == -1:
		return
	iris_hitbox.global_transform = (
		_skeleton.global_transform * _skeleton.get_bone_global_pose(_iris_bone) * _iris_offset
	)
