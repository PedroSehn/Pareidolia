class_name VaelKor
extends CharacterBody3D
## VaelKor: olho gigante sobre quatro pernas. Caçador furtivo.
##
## - INVESTIGATING: anda pelo ambiente, para e encara pontos, como se examinasse detalhes.
## - Na primeira vez que vê o jogador (ALERTED), não o persegue: vai se esconder num ponto
##   fora da vista dele (HIDING) e fica de emboscada (AMBUSH). Se o jogador se aproximar,
##   ataca com um bote (ATTACKING).
## - Depois de ter se escondido uma vez, toda nova avistagem vira perseguição implacável
##   (CHASING): corre atrás do jogador e dá botes seguidos, sem voltar a se esconder.
## - Depois de um tempo escondido, sai à caça (HUNTING): vai à última posição conhecida do
##   jogador e vasculha o ambiente, preferindo lugares atrás de obstáculos e ainda não
##   visitados, sempre olhando em volta.
## - Enquanto vê o jogador, aumenta a ansiedade e o avisa pelo WatchedComponent.
## - Tiro na íris mata (IrisHitbox). Tiro no resto do olho (SkinHitbox) causa o dano
##   normal da arma. Tiro numa perna (hitboxes "Leg*") o faz cambalear e
##   o deixa mais lento por alguns segundos, sem causar dano.
##
## O modelo não tem animações de ataque, dano nem morte: bote, cambaleio e morte são por código.
## Na morte, tomba para trás com o impacto, fica de pernas para cima como uma aranha,
## recolhe as pernas e tem espasmos.

enum State { INVESTIGATING, ALERTED, HIDING, AMBUSH, ATTACKING, CHASING, HUNTING, STAGGERED, DEAD }

const GRAVITY: float = 9.8
## Altura aproximada dos olhos do jogador acima da origem do corpo dele.
const TARGET_EYE_HEIGHT: float = 1.5
const ANIM_WALK: StringName = &"walk"
const ANIM_IDLE: StringName = &"idle move eye"
const ANIM_ALERT: StringName = &"alert"
const ARRIVE_DISTANCE: float = 0.6
## Tentativas ao procurar pontos (esconderijo, busca, olhar).
const POINT_SAMPLES: int = 24
## Cadeias de ossos de cada perna (quadril → coxa → canela → pé), no esqueleto Armature_001.
const LEG_CHAINS: Array[Array] = [
	["Bone.012", "Bone.013", "Bone.014", "Bone.015"],
	["Bone.016", "Bone.017", "Bone.018", "Bone.019"],
	["Bone.020", "Bone.021", "Bone.022", "Bone.023"],
	["Bone.024", "Bone.025", "Bone.026", "Bone.027"],
]
## Quanto (rad) cada osso da cadeia se dobra ao recolher a perna sobre a barriga.
const DEATH_CURL_ANGLES: Array[float] = [0.3, 0.55, 0.75, 0.45]
const DEATH_FLIP_TIME: float = 0.3
const DEATH_SPASM_TIME: float = 1.0
## Amplitude (rad) inicial dos espasmos; diminui até zero.
const DEATH_SPASM_STRENGTH: float = 0.45
## Altura do pulo ao virar e altura do centro do olho quando caído.
const DEATH_HOP_HEIGHT: float = 0.25
## Quanto (m) o corpo é empurrado para trás pelo impacto ao tombar.
const DEATH_KNOCKBACK_DISTANCE: float = 0.45
const DEAD_BODY_CENTER_HEIGHT: float = 0.55
## Raio (m) em que um ponto conta como já vasculhado.
const VISITED_RADIUS: float = 3.0
const MAX_VISITED: int = 12
## Limite de quadros esperando a malha de navegação ficar pronta.
const NAVIGATION_WAIT_FRAMES: int = 120

@export_group("Percepção")
## Abertura (graus) do campo de visão, à frente do corpo. O alcance é o da DetectionArea.
@export var view_angle_degrees: float = 140.0
@export var anxiety_per_second: float = 0.1

@export_group("Movimento")
@export var walk_speed: float = 1.4
## Velocidade ao correr para um esconderijo.
@export var hide_speed: float = 3.6
@export var acceleration: float = 10.0
@export var turn_speed: float = 5.0

@export_group("Investigação")
## Raio (m) em volta da posição inicial onde ele vagueia.
@export var wander_radius: float = 12.0
## Quantos pontos ele encara a cada parada.
@export var looks_per_stop: int = 3
@export var look_time_min: float = 1.0
@export var look_time_max: float = 2.5

@export_group("Esconderijo e emboscada")
## Faixa de distância (m) do jogador para um bom esconderijo: perto o bastante para emboscar.
@export var hide_distance_min: float = 4.0
@export var hide_distance_max: float = 10.0
## Tempo (s) escondido antes de sair à caça.
@export var ambush_time: float = 12.0
## Distância (m) do jogador que dispara o bote.
@export var attack_trigger_distance: float = 4.0

@export_group("Ataque")
@export var attack_windup: float = 0.45
@export var lunge_speed: float = 9.0
@export var lunge_duration: float = 0.5
## Distância (m) do jogador em que o bote acerta.
@export var hit_distance: float = 1.4
@export var attack_damage: float = 34.0
@export var attack_anxiety: float = 0.35
## Quanto (rad/s) o bote corrige a direção para acompanhar o jogador.
@export var lunge_steering: float = 3.0
## Pausa (s) depois de um bote, antes de voltar a perseguir.
@export var attack_recovery: float = 1.2

@export_group("Perseguição")
@export var chase_speed: float = 3.8
## Intervalo (s) entre atualizações do caminho até o jogador.
@export var chase_repath_interval: float = 0.25

@export_group("Caça")
## Raio (m) em volta da última posição conhecida do jogador onde ele vasculha.
@export var search_radius: float = 12.0
## Pontos vasculhados antes de desistir e voltar a investigar.
@export var search_points: int = 6

@export_group("Reações")
@export var stagger_time: float = 0.7
@export var slow_time: float = 4.0
@export var slow_multiplier: float = 0.45

@onready var visuals: Node3D = $Visuals
@onready var skeleton: Skeleton3D = $Visuals/Armature_001/Skeleton3D
@onready var body_center: Node3D = $Visuals/Armature_001/Skeleton3D/SkinAttachment/SkinHitbox
@onready var eye_point: Node3D = $EyePoint
@onready var navigation_agent: NavigationAgent3D = $NavigationAgent3D
@onready var health: HealthComponent = $HealthComponent
@onready var detection_area: Area3D = $DetectionArea

var state: State = State.INVESTIGATING

var _target: Node3D
var _target_anxiety: AnxietyComponent
var _target_watched: WatchedComponent
var _target_health: HealthComponent
var _sees_target: bool = false
var _last_known_target_position: Vector3
var _has_last_known_position: bool = false

var _home: Vector3
var _state_timer: float = 0.0
var _moving: bool = false
var _move_speed: float = 0.0
var _looks_left: int = 0
var _look_target: Vector3
var _has_look_target: bool = false
var _visited: Array[Vector3] = []
var _search_points_left: int = 0
var _lunge_direction: Vector3
var _lunge_hit: bool = false
var _slow_timer: float = 0.0
## Já se escondeu uma vez: daqui em diante, ver o jogador significa atacar.
var _aggressive: bool = false
var _repath_timer: float = 0.0
var _visuals_rest: Transform3D
var _navigation_ready: bool = false

## Morte: tempo desde a morte, centro do corpo e ossos das pernas.
var _death_time: float = -1.0
var _death_pivot: Vector3
var _death_bones: Array[Dictionary] = []

var _animation_player: AnimationPlayer


func _ready() -> void:
	_home = global_position
	_visuals_rest = visuals.transform
	detection_area.body_entered.connect(_on_body_entered)
	detection_area.body_exited.connect(_on_body_exited)
	health.died.connect(_die)
	for node: Node in find_children("*", "Area3D", true, false):
		if node is Hitbox:
			(node as Hitbox).hit_received.connect(_on_hit_received)
	_animation_player = visuals.find_children("*", "AnimationPlayer").front() as AnimationPlayer
	for animation_name: StringName in [ANIM_WALK, ANIM_IDLE]:
		if _animation_player.has_animation(animation_name):
			_animation_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR
	_wait_for_navigation()


## O mapa de navegação só fica pronto alguns quadros depois do início (e mais tarde ainda
## se a malha for gerada em tempo de execução). Espera haver malha sob os próprios pés.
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
	_start_investigating()


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		_update_death(delta)
	if state == State.DEAD or not _navigation_ready:
		_apply_gravity(delta)
		move_and_slide()
		return

	_set_sees_target(_can_see_target())
	if _sees_target:
		_last_known_target_position = _target.global_position
		_has_last_known_position = true
		_target_anxiety.add_anxiety(anxiety_per_second * delta)

	_slow_timer = maxf(_slow_timer - delta, 0.0)
	_state_timer -= delta

	match state:
		State.INVESTIGATING:
			_update_investigating()
		State.ALERTED:
			_face(_last_known_target_position, delta)
			if _state_timer <= 0.0:
				_start_hiding()
		State.HIDING:
			if _target_in_attack_range():
				_start_attack()
			elif not _moving:
				_start_ambush()
		State.AMBUSH:
			_face(_last_known_target_position, delta)
			if _target_in_attack_range():
				_start_attack()
			elif _sees_target:
				# Já se escondeu uma vez: ao ver o jogador de novo, parte para cima.
				_start_chase()
			elif _state_timer <= 0.0:
				_start_hunting()
		State.ATTACKING:
			_update_attack(delta)
		State.CHASING:
			_update_chasing(delta)
		State.HUNTING:
			_update_hunting()
		State.STAGGERED:
			if _state_timer <= 0.0:
				visuals.transform = _visuals_rest
				_resume_after_stagger()

	if state != State.ATTACKING:
		_update_movement(delta)
	_update_animation()


# --- Percepção ---------------------------------------------------------------

func _on_body_entered(body: Node3D) -> void:
	var anxiety: AnxietyComponent = _find_component(body, AnxietyComponent)
	if anxiety:
		_target = body
		_target_anxiety = anxiety
		_target_watched = _find_component(body, WatchedComponent)
		_target_health = _find_component(body, HealthComponent)


func _on_body_exited(body: Node3D) -> void:
	if body == _target:
		_set_sees_target(false)
		_target = null
		_target_anxiety = null
		_target_watched = null
		_target_health = null


func _set_sees_target(sees: bool) -> void:
	if sees == _sees_target:
		return
	_sees_target = sees
	if _target_watched:
		_target_watched.set_watcher(self, sees)
	if not sees:
		return
	if _aggressive and state in [State.INVESTIGATING, State.HUNTING, State.AMBUSH]:
		_start_chase()
	elif state in [State.INVESTIGATING, State.HUNTING]:
		if _target_in_attack_range():
			_start_attack()
		else:
			_start_alert()


func _can_see_target() -> bool:
	if _target == null:
		return false
	var target_point: Vector3 = _target_eye_position()
	var to_target: Vector3 = target_point - eye_point.global_position
	var forward: Vector3 = -global_basis.z
	if forward.angle_to(Vector3(to_target.x, 0.0, to_target.z)) > deg_to_rad(view_angle_degrees) * 0.5:
		return false
	return _has_line_of_sight(eye_point.global_position, target_point, _target)


func _has_line_of_sight(from: Vector3, to: Vector3, expected: Object = null) -> bool:
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return true
	return expected != null and hit.collider == expected


func _target_eye_position() -> Vector3:
	return _target.global_position + Vector3.UP * TARGET_EYE_HEIGHT


func _target_in_attack_range() -> bool:
	return (
		_target != null
		and global_position.distance_to(_target.global_position) <= attack_trigger_distance
		and _has_line_of_sight(eye_point.global_position, _target_eye_position(), _target)
	)


## Procura um componente entre os filhos diretos do corpo. O jogador é identificado por
## ter um AnxietyComponent, como na AnxietyZone.
func _find_component(body: Node, component_type: Script) -> Node:
	for child: Node in body.get_children():
		if is_instance_of(child, component_type):
			return child
	return null


# --- Investigação ------------------------------------------------------------

func _start_investigating() -> void:
	state = State.INVESTIGATING
	_walk_to(_random_navigation_point(_home, wander_radius), walk_speed)


func _update_investigating() -> void:
	_update_wandering_with_looks(func() -> void:
		_walk_to(_random_navigation_point(_home, wander_radius), walk_speed)
	)


## Andar até o destino, depois encarar alguns pontos ao redor; então chama next_point.
func _update_wandering_with_looks(next_point: Callable) -> void:
	if _moving:
		return
	if _looks_left > 0 and _state_timer > 0.0:
		return
	if _looks_left > 0:
		_looks_left -= 1
		_pick_look_target()
		_state_timer = randf_range(look_time_min, look_time_max)
		return
	next_point.call()


## Escolhe um ponto de uma superfície ao redor para encarar, como se examinasse um detalhe.
func _pick_look_target() -> void:
	var origin: Vector3 = eye_point.global_position
	var forward: Vector3 = -global_basis.z
	var yaw: float = randf_range(-PI * 0.75, PI * 0.75)
	var pitch: float = randf_range(-0.5, 0.15)
	var direction: Vector3 = forward.rotated(Vector3.UP, yaw)
	direction = direction.rotated(direction.cross(Vector3.UP).normalized(), pitch)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 8.0)
	query.exclude = [get_rid()]
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	_look_target = hit.position if not hit.is_empty() else origin + direction * 5.0
	_has_look_target = true


# --- Alerta, esconderijo e emboscada ------------------------------------------

func _start_alert() -> void:
	state = State.ALERTED
	_stop()
	_state_timer = 0.8
	_play(ANIM_ALERT)


func _start_hiding() -> void:
	state = State.HIDING
	var spot: Variant = _find_hiding_spot()
	if spot == null:
		_start_ambush()
		return
	_walk_to(spot, hide_speed)


## Ponto da navegação fora da vista do jogador, a uma distância boa para emboscar.
func _find_hiding_spot() -> Variant:
	var threat: Vector3 = _last_known_target_position + Vector3.UP * TARGET_EYE_HEIGHT
	var eye_height: float = eye_point.global_position.y - global_position.y
	var best: Variant = null
	var best_distance: float = INF
	for i: int in POINT_SAMPLES:
		var candidate: Vector3 = _random_navigation_point(_last_known_target_position, hide_distance_max)
		var distance_to_threat: float = candidate.distance_to(_last_known_target_position)
		if distance_to_threat < hide_distance_min or distance_to_threat > hide_distance_max:
			continue
		if _has_line_of_sight(threat, candidate + Vector3.UP * eye_height):
			continue
		var distance: float = global_position.distance_to(candidate)
		if distance < best_distance:
			best = candidate
			best_distance = distance
	return best


func _start_ambush() -> void:
	state = State.AMBUSH
	_aggressive = true
	_stop()
	_state_timer = ambush_time


# --- Ataque ------------------------------------------------------------------

func _start_attack() -> void:
	state = State.ATTACKING
	_stop()
	_state_timer = attack_windup + lunge_duration
	_lunge_hit = false
	_play(ANIM_ALERT)


func _update_attack(delta: float) -> void:
	var elapsed: float = attack_windup + lunge_duration - _state_timer
	if elapsed < attack_windup:
		# Preparação: encara o jogador e se abaixa, avisando do bote.
		if _target:
			_face(_target.global_position, delta)
			_lunge_direction = _target.global_position - global_position
			_lunge_direction.y = 0.0
			_lunge_direction = _lunge_direction.normalized()
		var crouch: float = elapsed / attack_windup
		visuals.transform = _visuals_rest.translated(Vector3.DOWN * 0.25 * crouch)
		velocity.x = 0.0
		velocity.z = 0.0
	else:
		visuals.transform = _visuals_rest
		if _target:
			# Corrige a direção durante o bote: desviar no último instante não basta.
			var to_target: Vector3 = _target.global_position - global_position
			to_target.y = 0.0
			if to_target.length() > 0.1:
				var angle: float = _lunge_direction.signed_angle_to(to_target.normalized(), Vector3.UP)
				_lunge_direction = _lunge_direction.rotated(
					Vector3.UP, clampf(angle, -lunge_steering * delta, lunge_steering * delta)
				)
		velocity.x = _lunge_direction.x * lunge_speed
		velocity.z = _lunge_direction.z * lunge_speed
		if not _lunge_hit and _target and global_position.distance_to(_target.global_position) <= hit_distance:
			_lunge_hit = true
			if _target_health:
				_target_health.apply_damage(attack_damage, _target.global_position - global_position)
			if _target_anxiety:
				_target_anxiety.add_anxiety(attack_anxiety)
			velocity.x = 0.0
			velocity.z = 0.0
			_state_timer = 0.0
	_apply_gravity(delta)
	move_and_slide()
	if _state_timer <= 0.0:
		visuals.transform = _visuals_rest
		if _target:
			_last_known_target_position = _target.global_position
		# Depois de se esconder uma vez, não recua mais: continua atacando.
		_aggressive = true
		_start_chase(attack_recovery)


# --- Perseguição -------------------------------------------------------------

func _start_chase(pause: float = 0.0) -> void:
	state = State.CHASING
	_stop()
	_state_timer = pause
	_repath_timer = 0.0


func _update_chasing(delta: float) -> void:
	if _state_timer > 0.0:
		if _target:
			_face(_target.global_position, delta)
		return
	if _target_in_attack_range():
		_start_attack()
		return
	_repath_timer -= delta
	if _repath_timer <= 0.0:
		_repath_timer = chase_repath_interval
		var destination: Vector3 = _target.global_position if _sees_target else _last_known_target_position
		navigation_agent.target_position = destination
		_move_speed = chase_speed
		_moving = true
	# Chegou à última posição conhecida sem ver o jogador: vasculha.
	if not _moving and not _sees_target:
		_start_hunting()


# --- Caça --------------------------------------------------------------------

func _start_hunting() -> void:
	state = State.HUNTING
	_search_points_left = search_points
	_visited.clear()
	_walk_to(_last_known_target_position if _has_last_known_position else global_position, walk_speed)


func _update_hunting() -> void:
	_update_wandering_with_looks(func() -> void:
		if _search_points_left <= 0:
			_start_investigating()
			return
		_search_points_left -= 1
		_walk_to(_next_search_point(), walk_speed)
	)


## Próximo ponto a vasculhar: não visitado, de preferência atrás de algum obstáculo
## (fora da vista atual), sem ir longe demais.
func _next_search_point() -> Vector3:
	var center: Vector3 = _last_known_target_position if _has_last_known_position else global_position
	var best: Vector3 = global_position
	var best_score: float = INF
	for i: int in POINT_SAMPLES:
		var candidate: Vector3 = _random_navigation_point(center, search_radius)
		var already_visited: bool = false
		for visited: Vector3 in _visited:
			if visited.distance_to(candidate) < VISITED_RADIUS:
				already_visited = true
				break
		if already_visited:
			continue
		var score: float = global_position.distance_to(candidate)
		var eye_height: Vector3 = Vector3.UP * (eye_point.global_position.y - global_position.y)
		if not _has_line_of_sight(eye_point.global_position, candidate + eye_height):
			score *= 0.4
		if score < best_score:
			best = candidate
			best_score = score
	_visited.append(best)
	if _visited.size() > MAX_VISITED:
		_visited.pop_front()
	return best


# --- Dano e morte ------------------------------------------------------------

func _on_hit_received(hitbox: Hitbox, _damage: float, _hit_position: Vector3, hit_normal: Vector3) -> void:
	if state == State.DEAD:
		return
	if _target:
		# Levou um tiro: sabe de onde o jogador está.
		_last_known_target_position = _target.global_position
		_has_last_known_position = true
	if hitbox.name.begins_with("Leg"):
		_slow_timer = slow_time
		state = State.STAGGERED
		_state_timer = stagger_time
		_stop()
		# Cambaleia para trás e para o lado do tiro.
		visuals.transform = _visuals_rest.rotated_local(Vector3.RIGHT, 0.25).translated(-hit_normal * 0.05)
	elif _aggressive:
		_start_chase()
	elif state in [State.INVESTIGATING, State.HUNTING, State.AMBUSH]:
		_start_alert()


func _resume_after_stagger() -> void:
	# Já agressivo: volta a perseguir. Senão, ferido, foge para um esconderijo.
	if _aggressive:
		_start_chase()
	elif _has_last_known_position:
		_start_hiding()
	else:
		_start_investigating()


func _die() -> void:
	_set_sees_target(false)
	state = State.DEAD
	_stop()
	_animation_player.pause()
	CorpseCollision.disable(self)
	visuals.transform = _visuals_rest
	_death_pivot = to_local(body_center.global_position)
	_death_time = 0.0
	_prepare_leg_curl()


## Guarda, para cada osso das pernas, a pose atual e o eixo (no espaço do osso) que dobra
## a perna para dentro, por baixo do corpo, como uma aranha morta.
func _prepare_leg_curl() -> void:
	_death_bones.clear()
	for chain: Array in LEG_CHAINS:
		var hip: int = skeleton.find_bone(chain[0])
		if hip < 0:
			continue
		var outward: Vector3 = skeleton.get_bone_global_pose(hip).origin
		outward.y = 0.0
		# Girar em torno de (cima × para fora) leva a ponta da perna para o centro do corpo.
		var curl_axis: Vector3 = Vector3.UP.cross(outward.normalized())
		var spasm_rate: float = randf_range(18.0, 30.0)
		var spasm_phase: float = randf() * TAU
		for i: int in chain.size():
			var bone: int = skeleton.find_bone(chain[i])
			if bone < 0:
				continue
			var bone_basis: Basis = skeleton.get_bone_global_pose(bone).basis.orthonormalized()
			_death_bones.append({
				"bone": bone,
				"pose": skeleton.get_bone_pose_rotation(bone),
				"axis": (bone_basis.inverse() * curl_axis).normalized(),
				"curl": DEATH_CURL_ANGLES[mini(i, DEATH_CURL_ANGLES.size() - 1)],
				"rate": spasm_rate * randf_range(0.8, 1.2),
				"phase": spasm_phase + i * 0.7,
			})


## Vira o corpo de pernas para cima, recolhe as pernas e aplica espasmos que somem em
## DEATH_SPASM_TIME. Depois disso, fica completamente parado.
func _update_death(delta: float) -> void:
	if _death_time < 0.0 or _death_time >= DEATH_FLIP_TIME + DEATH_SPASM_TIME:
		return
	_death_time = minf(_death_time + delta, DEATH_FLIP_TIME + DEATH_SPASM_TIME)

	var flip: float = clampf(_death_time / DEATH_FLIP_TIME, 0.0, 1.0)
	# Começa rápido e desacelera: um tranco, como quem cede ao impacto dos tiros.
	var eased: float = ease(flip, 0.5)
	# Tomba para trás em torno do centro do olho (eixo lateral): o olho sobe e o corpo
	# recua (+Z é a traseira) até cair de pernas para cima, com um pequeno pulo.
	var center: Vector3 = _death_pivot
	center.y = lerpf(_death_pivot.y, DEAD_BODY_CENTER_HEIGHT, eased) + sin(flip * PI) * DEATH_HOP_HEIGHT
	center.z += DEATH_KNOCKBACK_DISTANCE * eased
	var tumble := Transform3D(Basis(Vector3.RIGHT, PI * eased), Vector3.ZERO)
	visuals.transform = Transform3D(Basis.IDENTITY, center) * tumble \
		* Transform3D(Basis.IDENTITY, -_death_pivot) * _visuals_rest

	var spasm: float = 0.0
	if _death_time > DEATH_FLIP_TIME:
		var fade: float = 1.0 - (_death_time - DEATH_FLIP_TIME) / DEATH_SPASM_TIME
		spasm = DEATH_SPASM_STRENGTH * fade * fade
	for entry: Dictionary in _death_bones:
		var twitch: float = sin(_death_time * entry.rate + entry.phase) * spasm
		var angle: float = entry.curl * eased + twitch
		skeleton.set_bone_pose_rotation(entry.bone, entry.pose * Quaternion(entry.axis, angle))


# --- Movimento e animação ----------------------------------------------------

func _walk_to(destination: Vector3, speed: float) -> void:
	navigation_agent.target_position = destination
	_move_speed = speed
	_moving = true
	_has_look_target = false
	_looks_left = looks_per_stop
	_state_timer = 0.0


func _stop() -> void:
	_moving = false
	velocity.x = 0.0
	velocity.z = 0.0


func _update_movement(delta: float) -> void:
	var desired := Vector3.ZERO
	if _moving:
		if navigation_agent.is_navigation_finished() or global_position.distance_to(navigation_agent.target_position) < ARRIVE_DISTANCE:
			_moving = false
		else:
			var next: Vector3 = navigation_agent.get_next_path_position()
			desired = next - global_position
			desired.y = 0.0
			var speed: float = _move_speed * (slow_multiplier if _slow_timer > 0.0 else 1.0)
			desired = desired.normalized() * speed
			_face(global_position + desired, delta)
	elif _has_look_target and state in [State.INVESTIGATING, State.HUNTING]:
		_face(_look_target, delta)
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)
	_apply_gravity(delta)
	move_and_slide()


func _apply_gravity(delta: float) -> void:
	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= GRAVITY * delta


## Gira o corpo inteiro (só no eixo vertical) para encarar um ponto.
func _face(point: Vector3, delta: float) -> void:
	var direction: Vector3 = point - global_position
	direction.y = 0.0
	if direction.length() < 0.05:
		return
	var desired := Basis.looking_at(direction, Vector3.UP)
	global_basis = global_basis.orthonormalized().slerp(desired, 1.0 - exp(-turn_speed * delta))


func _update_animation() -> void:
	if _animation_player.current_animation == ANIM_ALERT and _animation_player.is_playing():
		return
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > 0.2:
		_play(ANIM_WALK)
		_animation_player.speed_scale = clampf(horizontal_speed / walk_speed, 0.5, 2.5)
	else:
		_play(ANIM_IDLE)
		_animation_player.speed_scale = 1.0


func _play(animation_name: StringName) -> void:
	if _animation_player.current_animation != animation_name and _animation_player.has_animation(animation_name):
		_animation_player.speed_scale = 1.0
		_animation_player.play(animation_name, 0.2)


## Ponto aleatório da malha de navegação dentro de um raio.
func _random_navigation_point(center: Vector3, radius: float) -> Vector3:
	var offset := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized() * radius * sqrt(randf())
	return NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, center + offset)
