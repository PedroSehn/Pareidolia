class_name Firearm
extends Node3D
## Arma de fogo em primeira pessoa (pistola, revólver, espingarda). O disparo é
## instantâneo (hitscan), sai dos olhos do jogador e cai num ponto aleatório dentro da
## área de disparo (cone). A área cresce com o movimento e com a instabilidade
## (current_spread_degrees). Com WeaponData.pellet_count > 1, cada disparo lança vários
## projéteis espalhados em volta desse ponto.
##
## Controla disparo, cadência, munição, recarga, mira de ferro, dispersão, coice e
## efeitos (clarão, mecanismo, sons, impacto no cenário). Efeitos fora da arma, como o
## coice da câmera e o zoom, são pedidos pelos sinais fired e aim_changed.
## A instabilidade da mira vem de fora, por set_aim_instability(): a arma não
## sabe se a origem é ansiedade, ferimento ou outra coisa.
## Os números de cada arma ficam no WeaponData; a cena define modelo, posições,
## sons e a peça do mecanismo (ferrolho, pump...).
##
## Com arms definido (modelo com braços animados), sacar, atirar, recarregar e caminhar usam
## os clipes do modelo; sem ele, são movimentos feitos por código.
##
## Hierarquia: <Arma> (posicionada nos olhos) > SwayPivot (gira em torno dos olhos,
## carrega tremor e balanço; mirando, é o centro da área de disparo) > Model
## (posição baixa ou de mira, coice visual) > Muzzle (FlashLight, FlashSprite).

signal fired(view_kick: Vector2, view_shake: float)
signal aim_changed(is_aiming: bool, aim_fov: float)
signal ammo_changed(magazine_ammo: int, reserve_ammo: int)
signal reload_started
signal reload_finished
## A recarga tirou esta quantidade da reserva.
signal reserve_spent(amount: int)
## Emitido por projétil que acerta algo. Ainda sem receptor.
signal target_hit(collider: Object, hit_position: Vector3, hit_normal: Vector3, damage: float)
## Um tiro num ponto crítico matou.
signal critical_kill

# Tremor (instabilidade da mira)
## Desvio máximo da mira com instabilidade 1.0.
const MAX_TREMOR_DEGREES: float = 3.0
const CALM_TREMOR_SPEED: float = 1.5
const PANIC_TREMOR_SPEED: float = 7.0
## Distância entre as amostras de ruído, para que yaw e pitch tremam de forma independente.
const TREMOR_NOISE_OFFSET: float = 1000.0

# Coice: sobe rápido em direção ao impulso e volta devagar.
const RECOIL_RISE_SPEED: float = 35.0
const RECOIL_RETURN_SPEED: float = 9.0
## Limite de acúmulo de coice em disparos seguidos.
const MAX_RECOIL_STACK: float = 1.6
const RECOIL_YAW_DEGREES: float = 2.0
const RECOIL_ROLL_DEGREES: float = 3.0

# Balanço da arma com o mouse (a arma "atrasa" em relação à visão).
const MOUSE_SWAY_STRENGTH: float = 0.0005
const MAX_MOUSE_SWAY_RADIANS: float = 0.06
const SWAY_RETURN_SPEED: float = 8.0
const AIM_SWAY_MULTIPLIER: float = 0.3

# Balanço ao caminhar, calculado pelo deslocamento da própria arma.
## Radianos de fase por metro percorrido (um ciclo a cada dois passos).
const BOB_PHASE_PER_METER: float = 4.2
const BOB_FULL_SPEED: float = 3.0
const BOB_AMPLITUDE: Vector2 = Vector2(0.010, 0.006)
const AIM_BOB_MULTIPLIER: float = 0.2

# Área de disparo
## Velocidade de deslocamento em que a penalidade de movimento é máxima (correndo).
const MOVEMENT_SPREAD_FULL_SPEED: float = 4.5
## Quão rápido a área cresce/encolhe até o valor desejado.
const SPREAD_CHANGE_SPEED: float = 8.0

# Recarga
const RELOAD_POSE_SPEED: float = 5.0
const RELOAD_TILT_RADIANS: float = 0.7
const RELOAD_LOWER: float = 0.06
## Instabilidade a partir da qual a recarga fica mais lenta.
const RELOAD_SLOWDOWN_THRESHOLD: float = 0.6

# Sacar a arma: ela sobe de baixo da tela e só atira depois de levantada.
const EQUIP_TIME: float = 0.3
const EQUIP_LOWER: float = 0.25
## Velocidade do clipe Draw: a arma fica em posição ao fim de EQUIP_TIME.
const ARMS_DRAW_SPEED: float = 1.5

# Efeitos
const MUZZLE_FLASH_DURATION: float = 0.045
const SHOT_PITCH_VARIATION: float = 0.06
## Camada de física 3 ("creatures"): corpos das criaturas, usados só para movimento.
const CREATURE_BODY_LAYER: int = 4
## Impacto em superfícies sem um efeito próprio (ver SurfaceData).
const DEFAULT_IMPACT: PackedScene = preload("res://scenes/effects/bullet_impact/bullet_impact.tscn")

@export var data: WeaponData

@export_group("Posições")
## Posição do modelo com a arma baixa, relativa aos olhos.
@export var hip_position: Vector3 = Vector3(0.17, -0.16, -0.38)
## Posição do modelo mirando: coloca o topo da massa de mira no centro da tela.
@export var aim_position: Vector3 = Vector3(0.0, -0.025, -0.26)
## Rotação do modelo com a arma baixa, em graus (ex.: yaw positivo vira o cano para o centro e
## mostra a lateral da arma). Mirando, volta a zero para alinhar as miras.
@export var hip_rotation_degrees: Vector3 = Vector3.ZERO

@export_group("Braços")
## Braços animados que seguram a arma. Opcional.
@export var arms: FirstPersonArms

@export_group("Recarga")
## Momentos da recarga, em fração da duração da recarga: x = início (tirar o pente),
## y = inserção (a munição entra), z = fim (soltar o ferrolho).
@export var reload_moments: Vector3 = Vector3(0.12, 0.6, 0.85)
## O mesmo, recarregando com o mecanismo travado aberto (outro clipe dos braços).
@export var locked_reload_moments: Vector3 = Vector3(0.12, 0.6, 0.85)

@export_group("Mecanismo")
## Peça que se move a cada disparo (ferrolho, pump). Opcional.
@export var action_part: Node3D
## Deslocamento máximo da peça, no espaço do nó pai dela.
@export var action_travel: Vector3 = Vector3.ZERO
## Espera entre o disparo e o início do movimento (ex.: o tempo até bombear).
@export var action_delay: float = 0.0
## Tempo para ir até o fim do curso (0 = instantâneo, como um ferrolho).
@export var action_out_time: float = 0.0
## Tempo para voltar à posição de repouso.
@export var action_back_time: float = 0.07
## A peça trava aberta quando a munição acaba (ferrolho de pistola).
@export var action_locks_when_empty: bool = false

@export_group("Sons")
@export var shot_sound: AudioStream
## Altura do som do disparo (o mesmo som provisório serve a várias armas).
@export var shot_pitch: float = 1.0
@export var dry_fire_sound: AudioStream
## Tocam ao sacar a arma e ao começar a mirar. Opcionais.
@export var draw_sound: AudioStream
@export var aim_sound: AudioStream
## Toca quando o mecanismo começa a se mover após o disparo (ex.: bombear).
@export var action_sound: AudioStream
## Recarga: início (tirar o pente, abrir o tambor), inserção e fim
## (soltar o ferrolho, fechar o tambor). O de fim só toca em armas sem trava
## ou quando a peça estava travada aberta.
@export var reload_start_sound: AudioStream
@export var reload_insert_sound: AudioStream
@export var reload_end_sound: AudioStream

@onready var sway_pivot: Node3D = $SwayPivot
@onready var model: Node3D = $SwayPivot/Model
@onready var flash_light: OmniLight3D = $SwayPivot/Model/Muzzle/FlashLight
@onready var flash_sprite: MeshInstance3D = $SwayPivot/Model/Muzzle/FlashSprite
@onready var shot_audio: AudioStreamPlayer = $ShotAudio
@onready var mechanism_audio: AudioStreamPlayer = $MechanismAudio

var magazine_ammo: int = 0
## Munição desta arma no inventário, informada pelo WeaponInventory.
var reserve_ammo: int = 0
var is_reloading: bool = false
var is_aiming: bool = false
## 0.0 = mira estável, 1.0 = tremor máximo.
var aim_instability: float = 0.0
## Raio atual, em graus, do cone onde o próximo tiro pode cair. Lido pelo HUD para desenhar a área.
var current_spread_degrees: float = 0.0

var _cooldown: float = 0.0
var _aim_blend: float = 0.0
var _recoil: float = 0.0
var _recoil_target: float = 0.0
## Direção lateral aleatória (-1 a 1) do coice do disparo atual.
var _recoil_side: float = 0.0
## Tempo desde o último disparo, para animar o mecanismo. Negativo = parado.
var _action_time: float = -1.0
var _action_locked: bool = false
var _action_sound_played: bool = true
var _action_rest_position: Vector3 = Vector3.ZERO
var _reload_pose: float = 0.0
## 0 = abaixada (sacando), 1 = pronta.
var _equip_blend: float = 1.0
var _flash_time: float = 0.0
var _tremor_time: float = 0.0
## x = yaw, y = pitch, em radianos.
var _tremor: Vector2 = Vector2.ZERO
var _tremor_noise: FastNoiseLite = FastNoiseLite.new()
## x = yaw, y = pitch, em radianos.
var _mouse_sway: Vector2 = Vector2.ZERO
var _bob_phase: float = 0.0
var _bob_amount: float = 0.0
## 0 = parado, 1 = velocidade máxima de penalidade.
var _movement_amount: float = 0.0
var _last_position: Vector3 = Vector3.ZERO


func _ready() -> void:
	magazine_ammo = data.magazine_size
	current_spread_degrees = data.hip_spread_degrees
	_tremor_noise.frequency = 1.0
	_last_position = global_position
	model.position = hip_position
	shot_audio.stream = shot_sound
	if action_part:
		_action_rest_position = action_part.position
	_hide_muzzle_flash()
	_disable_shadows(model)


func _unhandled_input(event: InputEvent) -> void:
	# Com o cursor livre, o clique serve para recapturá-lo, não para atirar.
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event is InputEventMouseMotion:
		# Não marcamos como tratado: o PlayerController também usa o movimento do mouse.
		var motion: Vector2 = (event as InputEventMouseMotion).relative * MOUSE_SWAY_STRENGTH
		_mouse_sway = (_mouse_sway + motion).limit_length(MAX_MOUSE_SWAY_RADIANS)
	elif event.is_action_pressed("fire"):
		try_fire()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("reload"):
		reload()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_equip_blend = move_toward(_equip_blend, 1.0, delta / EQUIP_TIME)
	_update_aim(delta)
	_update_tremor(delta)
	_update_sway_and_bob(delta)
	_update_spread(delta)
	_update_recoil(delta)
	_update_action(delta)
	_update_pose()
	if _flash_time > 0.0:
		_flash_time -= delta
		if _flash_time <= 0.0:
			_hide_muzzle_flash()


func set_aim_instability(amount: float) -> void:
	aim_instability = clampf(amount, 0.0, 1.0)


## Ativa (saca) ou desativa (guarda) a arma. Inativa, ela fica invisível e parada.
func set_active(active: bool) -> void:
	visible = active
	process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if active:
		_equip_blend = 0.0
		if arms:
			arms.play(&"Draw", ARMS_DRAW_SPEED, 0.0)
		_last_position = global_position
		_play_mechanism_sound(draw_sound)
	elif is_aiming:
		# Sem isso, o zoom e a lentidão da mira ficariam presos ao trocar de arma.
		is_aiming = false
		_aim_blend = 0.0
		aim_changed.emit(false, data.aim_fov)


func is_ready_to_use() -> bool:
	return _equip_blend >= 1.0


func set_reserve_ammo(amount: int) -> void:
	if amount == reserve_ammo:
		return
	reserve_ammo = amount
	# Durante a recarga, o HUD só volta a mostrar os números no fim dela.
	if not is_reloading:
		ammo_changed.emit(magazine_ammo, reserve_ammo)


## Põe balas no pente sem animação (inventário). Quem chama toca o som e gasta a munição.
func load_instantly(amount: int) -> void:
	magazine_ammo += amount
	if not _action_locked:
		return
	_action_locked = false
	_action_time = -1.0
	if action_part:
		action_part.position = _action_rest_position
	if arms:
		arms.is_action_locked = false


func try_fire() -> void:
	if is_reloading or _cooldown > 0.0 or not is_ready_to_use():
		return
	_cooldown = 1.0 / data.fire_rate
	if magazine_ammo <= 0:
		_play_mechanism_sound(dry_fire_sound)
		if arms:
			arms.play(&"DryFire")
		return

	magazine_ammo -= 1
	var center_direction: Vector3 = _shot_direction()
	for i: int in data.pellet_count:
		_cast_projectile(_pellet_direction(center_direction))

	_recoil_target = minf(_recoil_target + 1.0, MAX_RECOIL_STACK)
	_recoil_side = randf_range(-1.0, 1.0)
	_action_locked = action_locks_when_empty and magazine_ammo == 0
	# Com a arma vazia não há próximo cartucho para preparar: o mecanismo só se move se travar aberto.
	if magazine_ammo > 0 or _action_locked:
		_action_time = 0.0
		_action_sound_played = false
	if arms:
		arms.is_action_locked = _action_locked
		arms.play(&"FireLast" if _action_locked else &"Fire", 1.0, 0.0)
	_show_muzzle_flash()
	shot_audio.pitch_scale = shot_pitch + randf_range(-SHOT_PITCH_VARIATION, SHOT_PITCH_VARIATION)
	shot_audio.play()

	var view_kick := Vector2(data.view_kick_degrees, randf_range(-1.0, 1.0) * data.view_kick_yaw_degrees)
	fired.emit(view_kick, data.view_shake)
	ammo_changed.emit(magazine_ammo, reserve_ammo)


func reload() -> void:
	if is_reloading or magazine_ammo >= data.magazine_size or reserve_ammo <= 0 or not is_ready_to_use():
		return
	is_reloading = true
	reload_started.emit()
	var tree: SceneTree = get_tree()
	# Definida no início: mudar a duração no meio tiraria a animação de sincronia com os sons.
	var duration: float = _reload_duration()
	# Os timers usam process_always = false: a recarga para junto com o jogo (inventário aberto).
	var moments: Vector3 = locked_reload_moments if _action_locked else reload_moments
	if arms:
		# O clipe já começa com o ferrolho aberto e o solta no momento certo.
		arms.is_action_locked = false
		arms.play_for(&"ReloadEmpty" if _action_locked else &"Reload", duration)

	await tree.create_timer(duration * moments.x, false).timeout
	_play_mechanism_sound(reload_start_sound)

	await tree.create_timer(duration * (moments.y - moments.x), false).timeout
	_play_mechanism_sound(reload_insert_sound)
	var loaded: int = mini(data.magazine_size - magazine_ammo, reserve_ammo)
	magazine_ammo += loaded
	reserve_ammo -= loaded
	reserve_spent.emit(loaded)

	await tree.create_timer(duration * (moments.z - moments.y), false).timeout
	if _action_locked or not action_locks_when_empty:
		_play_mechanism_sound(reload_end_sound)
	if _action_locked:
		_action_locked = false
		_action_time = -1.0

	await tree.create_timer(duration * (1.0 - moments.z), false).timeout
	is_reloading = false
	reload_finished.emit()
	ammo_changed.emit(magazine_ammo, reserve_ammo)


## Abaixo do limiar, o tempo normal; acima, cresce até o máximo com instabilidade 1.0.
func _reload_duration() -> float:
	var slowdown: float = clampf(inverse_lerp(RELOAD_SLOWDOWN_THRESHOLD, 1.0, aim_instability), 0.0, 1.0)
	return data.reload_time * lerpf(1.0, data.instability_reload_multiplier, slowdown)


func _update_aim(delta: float) -> void:
	var wants_to_aim: bool = (
		Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		and Input.is_action_pressed("aim")
		and not is_reloading
		and is_ready_to_use()
	)
	if wants_to_aim != is_aiming:
		is_aiming = wants_to_aim
		if is_aiming:
			_play_mechanism_sound(aim_sound)
		aim_changed.emit(is_aiming, data.aim_fov)
	if arms:
		arms.is_steady = is_aiming
	_aim_blend = move_toward(_aim_blend, 1.0 if is_aiming else 0.0, delta / data.aim_time)


func _update_tremor(delta: float) -> void:
	_tremor_time += delta * lerpf(CALM_TREMOR_SPEED, PANIC_TREMOR_SPEED, aim_instability)
	var amplitude: float = deg_to_rad(MAX_TREMOR_DEGREES) * aim_instability
	_tremor = Vector2(
		_tremor_noise.get_noise_1d(_tremor_time),
		_tremor_noise.get_noise_1d(_tremor_time + TREMOR_NOISE_OFFSET)
	) * amplitude


func _update_sway_and_bob(delta: float) -> void:
	_mouse_sway = _mouse_sway.lerp(Vector2.ZERO, 1.0 - exp(-SWAY_RETURN_SPEED * delta))

	var moved: Vector3 = global_position - _last_position
	moved.y = 0.0
	_last_position = global_position
	var speed: float = moved.length() / delta if delta > 0.0 else 0.0
	_bob_amount = lerpf(_bob_amount, clampf(speed / BOB_FULL_SPEED, 0.0, 1.0), 1.0 - exp(-8.0 * delta))
	_bob_phase = fmod(_bob_phase + moved.length() * BOB_PHASE_PER_METER, TAU)
	_movement_amount = clampf(speed / MOVEMENT_SPREAD_FULL_SPEED, 0.0, 1.0)


## Área = base (sem mirar ou mirando) + movimento + instabilidade. Mirando, as penalidades são reduzidas.
func _update_spread(delta: float) -> void:
	var aim_weight: float = smoothstep(0.0, 1.0, _aim_blend)
	var penalty_scale: float = lerpf(1.0, data.aim_penalty_multiplier, aim_weight)
	var target_spread: float = (
		lerpf(data.hip_spread_degrees, data.aim_spread_degrees, aim_weight)
		+ (data.movement_spread_degrees * _movement_amount
			+ data.instability_spread_degrees * aim_instability) * penalty_scale
	)
	current_spread_degrees = lerpf(current_spread_degrees, target_spread, 1.0 - exp(-SPREAD_CHANGE_SPEED * delta))


func _update_recoil(delta: float) -> void:
	_recoil_target = lerpf(_recoil_target, 0.0, 1.0 - exp(-RECOIL_RETURN_SPEED * delta))
	_recoil = lerpf(_recoil, _recoil_target, 1.0 - exp(-RECOIL_RISE_SPEED * delta))
	_reload_pose = move_toward(_reload_pose, 1.0 if is_reloading else 0.0, RELOAD_POSE_SPEED * delta)


## Curso da peça do mecanismo: espera, vai até o fim e volta. Travada, fica no fim.
func _update_action(delta: float) -> void:
	if action_part == null or _action_time < 0.0:
		return
	_action_time += delta
	var t: float = _action_time - action_delay
	if t >= 0.0 and not _action_sound_played:
		_action_sound_played = true
		_play_mechanism_sound(action_sound)

	var amount: float = 0.0
	if t < 0.0:
		amount = 0.0
	elif t < action_out_time:
		amount = t / action_out_time
	elif _action_locked:
		amount = 1.0
	elif t < action_out_time + action_back_time:
		amount = 1.0 - (t - action_out_time) / action_back_time
	else:
		_action_time = -1.0
	action_part.position = _action_rest_position + action_travel * amount


func _update_pose() -> void:
	var aim_weight: float = smoothstep(0.0, 1.0, _aim_blend)

	var sway: Vector2 = _mouse_sway * lerpf(1.0, AIM_SWAY_MULTIPLIER, aim_weight)
	sway_pivot.rotation = Vector3(_tremor.y + sway.y, _tremor.x + sway.x, 0.0)

	var bob_strength: float = _bob_amount * lerpf(1.0, AIM_BOB_MULTIPLIER, aim_weight)
	var bob := Vector3(
		sin(_bob_phase) * BOB_AMPLITUDE.x,
		sin(_bob_phase * 2.0) * BOB_AMPLITUDE.y,
		0.0
	) * bob_strength
	var equip_lower: float = (1.0 - smoothstep(0.0, 1.0, _equip_blend)) * EQUIP_LOWER
	var reload_pose: float = _reload_pose
	if arms:
		# Os clipes já trazem esses movimentos. Mirando, o clipe fica parado e o balanço volta.
		bob *= aim_weight
		equip_lower = 0.0
		reload_pose = 0.0

	model.position = (
		hip_position.lerp(aim_position, aim_weight)
		+ bob
		+ Vector3(0.0, -reload_pose * RELOAD_LOWER - equip_lower, _recoil * data.recoil_push_back)
	)
	var hip_rotation: Vector3 = hip_rotation_degrees * (PI / 180.0) * (1.0 - aim_weight)
	model.rotation = hip_rotation + Vector3(
		_recoil * deg_to_rad(data.recoil_kick_degrees) - reload_pose * RELOAD_TILT_RADIANS,
		_recoil * _recoil_side * deg_to_rad(RECOIL_YAW_DEGREES),
		_recoil * _recoil_side * deg_to_rad(RECOIL_ROLL_DEGREES) + reload_pose * RELOAD_TILT_RADIANS * 0.6
	)


func _cast_projectile(direction: Vector3) -> void:
	var origin: Vector3 = sway_pivot.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * data.max_range)
	# Hitboxes de criaturas são áreas.
	query.collide_with_areas = true
	# O corpo da criatura envolve as hitboxes e pararia o tiro antes delas.
	query.collision_mask &= ~CREATURE_BODY_LAYER
	var result: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if result.is_empty():
		return
	if result.collider is Hitbox:
		var distance: float = origin.distance_to(result.position)
		var was_critical_kill: bool = (result.collider as Hitbox).receive_hit(
			data.damage, result.position, result.normal, distance <= data.point_blank_distance
		)
		if was_critical_kill:
			critical_kill.emit()
	else:
		# Sem marca em criaturas: ela ficaria flutuando quando o alvo se movesse.
		_spawn_impact(result.collider, result.position, result.normal)
	target_hit.emit(result.collider, result.position, result.normal, data.damage)


## Ponto aleatório dentro da área de disparo.
## Sem mirar, a área fica centrada na tela (onde o HUD a desenha). Mirando, ela acompanha
## as miras (SwayPivot), que incluem tremor e balanço.
func _shot_direction() -> Vector3:
	var aim_weight: float = smoothstep(0.0, 1.0, _aim_blend)
	var screen_center_basis: Basis = (sway_pivot.get_parent() as Node3D).global_basis
	var center_basis: Basis = screen_center_basis.orthonormalized().slerp(
		sway_pivot.global_basis.orthonormalized(), aim_weight
	)
	return -(center_basis * _random_cone_offset(current_spread_degrees)).z


## Direção de um projétil: espalhado em volta da direção do disparo (espingarda).
func _pellet_direction(center_direction: Vector3) -> Vector3:
	if data.pellet_spread_degrees <= 0.0:
		return center_direction
	var up: Vector3 = Vector3.UP if absf(center_direction.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	var center_basis := Basis.looking_at(center_direction, up)
	return -(center_basis * _random_cone_offset(data.pellet_spread_degrees)).z


## Rotação para um ponto aleatório dentro de um cone de raio dado.
## sqrt distribui os pontos de maneira uniforme pela área do círculo, e não concentrados no centro.
func _random_cone_offset(radius_degrees: float) -> Basis:
	var spread: float = deg_to_rad(radius_degrees) * sqrt(randf())
	var spread_angle: float = randf() * TAU
	return Basis.from_euler(Vector3(sin(spread_angle) * spread, cos(spread_angle) * spread, 0.0))


## A arma fica colada na câmera: a sombra dela, projetada pela lanterna, cobriria o cenário.
func _disable_shadows(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child: Node in node.get_children():
		_disable_shadows(child)


func _show_muzzle_flash() -> void:
	_flash_time = MUZZLE_FLASH_DURATION
	flash_light.show()
	flash_sprite.show()
	flash_sprite.scale = Vector3.ONE * randf_range(0.8, 1.3)


func _hide_muzzle_flash() -> void:
	flash_light.hide()
	flash_sprite.hide()


func _play_mechanism_sound(stream: AudioStream) -> void:
	if stream == null:
		return
	mechanism_audio.stream = stream
	mechanism_audio.play()


## O efeito depende da superfície atingida; sem superfície definida, vale o padrão.
func _spawn_impact(collider: Object, hit_position: Vector3, hit_normal: Vector3) -> void:
	var surface: SurfaceData = SurfaceData.find(collider)
	var impact_scene: PackedScene = DEFAULT_IMPACT
	if surface and surface.bullet_impact:
		impact_scene = surface.bullet_impact
	BulletImpact.spawn(impact_scene, get_tree(), collider, hit_position, hit_normal)
