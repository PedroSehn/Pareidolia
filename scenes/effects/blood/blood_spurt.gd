class_name BloodSpurt
extends Node3D
## Jorro de sangue de um ferimento: fatal (blood_spurt.tscn) ou comum, com um só pulso
## (blood_hit.tscn).
##
## Jorra em pulsos que enfraquecem (como batimentos), na direção -Z do nó. Cada pulso
## solta uma névoa fina (Mist, só visual) e gotas grossas com trajetória balística. Ao
## atingir uma superfície, cada gota deixa uma mancha ali, esticada quando a gota bate
## de raspão. As manchas ficam na cena depois que o jorro termina.
##
## O renderer Compatibility não suporta Decal: as manchas são quadrados com textura,
## como as marcas de tiro da pistola.

const PULSE_INTERVAL: float = 0.32
## Abertura do cone de cada pulso (graus).
const SPRAY_ANGLE_DEGREES: float = 22.0
const DROP_SPEED_MIN: float = 2.5
const DROP_SPEED_MAX: float = 5.0
const GRAVITY := Vector3(0.0, -9.8, 0.0)
## Resistência do ar: fração da velocidade perdida por segundo.
const DROP_DRAG: float = 0.6
const DROP_MAX_LIFETIME: float = 3.0
const STAIN_SIZE_MIN: float = 0.15
const STAIN_SIZE_MAX: float = 0.4
## Esticamento máximo de uma mancha de gota que bate de raspão.
const STAIN_MAX_STRETCH: float = 2.5
## Afastamento da superfície, contra z-fighting; varia por mancha para manchas sobrepostas.
const STAIN_OFFSET_MIN: float = 0.003
const STAIN_OFFSET_MAX: float = 0.008
## Limite de manchas em toda a cena; as mais antigas são removidas.
const MAX_STAINS: int = 200

static var _stains: Array[Node3D] = []

## Intensidade de cada pulso; o número de pulsos é o tamanho da lista.
@export var pulse_strengths: Array[float] = [1.0, 0.65, 0.35]
@export var drops_per_pulse: int = 12
@export var stain_textures: Array[Texture2D] = []
@export var blood_color: Color = Color(0.32, 0.01, 0.01)

## Nó que o jorro acompanha (ex.: a hitbox do ferimento numa criatura caindo).
var anchor: Node3D

@onready var mist: CPUParticles3D = $Mist
@onready var drops_mesh: MultiMeshInstance3D = $Drops

var _anchor_offset: Vector3
var _anchor_offset_ready: bool = false
var _pulse_index: int = 0
var _pulse_timer: float = 0.0
var _drop_positions: PackedVector3Array = []
var _drop_velocities: PackedVector3Array = []
var _drop_ages: PackedFloat32Array = []
var _drop_sizes: PackedFloat32Array = []
var _stain_mesh := QuadMesh.new()
var _stain_materials: Array[StandardMaterial3D] = []


func _ready() -> void:
	drops_mesh.top_level = true
	drops_mesh.global_transform = Transform3D.IDENTITY
	drops_mesh.multimesh.instance_count = pulse_strengths.size() * drops_per_pulse
	drops_mesh.multimesh.visible_instance_count = 0
	for texture: Texture2D in stain_textures:
		var material := StandardMaterial3D.new()
		material.albedo_texture = texture
		material.albedo_color = blood_color
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = 0.5
		# Úmido: brilho especular discreto sob a lanterna.
		material.roughness = 0.35
		_stain_materials.append(material)


func _physics_process(delta: float) -> void:
	if anchor and is_instance_valid(anchor):
		# Medido no primeiro quadro: quem cria o efeito o posiciona depois de adicioná-lo à cena.
		if not _anchor_offset_ready:
			_anchor_offset = anchor.global_transform.affine_inverse() * global_position
			_anchor_offset_ready = true
		global_position = anchor.global_transform * _anchor_offset

	_pulse_timer -= delta
	if _pulse_index < pulse_strengths.size() and _pulse_timer <= 0.0:
		_emit_pulse(pulse_strengths[_pulse_index])
		_pulse_index += 1
		_pulse_timer = PULSE_INTERVAL

	_simulate_drops(delta)

	var finished: bool = _pulse_index >= pulse_strengths.size() and _drop_positions.is_empty()
	if finished and not mist.emitting:
		queue_free()


func _emit_pulse(strength: float) -> void:
	mist.restart()
	var forward: Vector3 = -global_basis.z.normalized()
	var cone: float = deg_to_rad(SPRAY_ANGLE_DEGREES)
	for i: int in drops_per_pulse:
		var axis: Vector3 = forward.cross(Vector3.UP if absf(forward.y) < 0.99 else Vector3.RIGHT).normalized()
		axis = axis.rotated(forward, randf() * TAU)
		var direction: Vector3 = forward.rotated(axis, cone * sqrt(randf()))
		_drop_positions.append(global_position)
		_drop_velocities.append(direction * randf_range(DROP_SPEED_MIN, DROP_SPEED_MAX) * lerpf(0.6, 1.0, strength))
		_drop_ages.append(0.0)
		_drop_sizes.append(randf_range(STAIN_SIZE_MIN, STAIN_SIZE_MAX) * lerpf(0.6, 1.0, strength))


func _simulate_drops(delta: float) -> void:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var i: int = 0
	while i < _drop_positions.size():
		var velocity: Vector3 = (_drop_velocities[i] + GRAVITY * delta) * (1.0 - DROP_DRAG * delta)
		var from: Vector3 = _drop_positions[i]
		var to: Vector3 = from + velocity * delta
		_drop_velocities[i] = velocity
		_drop_positions[i] = to
		_drop_ages[i] += delta

		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
		var landed: bool = not hit.is_empty()
		if landed and not (hit.collider is CharacterBody3D):
			# Corpos que se movem (jogador, criaturas) não recebem manchas: ficariam flutuando.
			_spawn_stain(hit.position, hit.normal, velocity, _drop_sizes[i])
		if landed or _drop_ages[i] > DROP_MAX_LIFETIME:
			_drop_positions.remove_at(i)
			_drop_velocities.remove_at(i)
			_drop_ages.remove_at(i)
			_drop_sizes.remove_at(i)
		else:
			i += 1

	var multimesh: MultiMesh = drops_mesh.multimesh
	multimesh.visible_instance_count = _drop_positions.size()
	for d: int in _drop_positions.size():
		# Gotas esticadas na direção do movimento.
		var velocity: Vector3 = _drop_velocities[d]
		var drop_basis := Basis.IDENTITY
		if velocity.length() > 0.1:
			var up: Vector3 = Vector3.UP if absf(velocity.normalized().y) < 0.99 else Vector3.RIGHT
			drop_basis = Basis.looking_at(velocity, up).scaled(Vector3(1.0, 1.0, 1.0 + velocity.length() * 0.4))
		multimesh.set_instance_transform(d, Transform3D(drop_basis, _drop_positions[d]))


func _spawn_stain(hit_position: Vector3, normal: Vector3, velocity: Vector3, size: float) -> void:
	if _stain_materials.is_empty():
		return
	var stain := MeshInstance3D.new()
	stain.mesh = _stain_mesh
	stain.material_override = _stain_materials.pick_random()
	stain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	get_tree().current_scene.add_child(stain)

	# O eixo longo da mancha segue a direção da gota sobre a superfície.
	var along: Vector3 = velocity - normal * velocity.dot(normal)
	var stretch: float = 1.0
	if along.length() > 0.01:
		along = along.normalized()
		var impact_steepness: float = absf(velocity.normalized().dot(normal))
		stretch = clampf(1.0 / maxf(impact_steepness, 0.01), 1.0, STAIN_MAX_STRETCH)
	else:
		along = normal.cross(Vector3.UP if absf(normal.y) < 0.99 else Vector3.RIGHT).normalized()
		along = along.rotated(normal, randf() * TAU)
	# QuadMesh fica no plano XY, voltado para +Z: Z = normal, Y = direção da gota.
	var side: Vector3 = along.cross(normal).normalized()
	var stain_basis := Basis(side * size, along * size * stretch, normal)
	var offset: float = randf_range(STAIN_OFFSET_MIN, STAIN_OFFSET_MAX)
	stain.global_transform = Transform3D(stain_basis, hit_position + normal * offset)

	_stains.append(stain)
	while _stains.size() > MAX_STAINS:
		var oldest: Node3D = _stains.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()
