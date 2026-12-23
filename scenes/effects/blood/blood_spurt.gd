class_name BloodSpurt
extends Node3D
## Jorro de sangue de um ferimento: fatal (blood_spurt.tscn) ou comum, com um só pulso
## (blood_hit.tscn).
##
## - No impacto: nuvem (Cloud), som, pedaços de carne e a saída do tiro, que atravessa o
##   corpo e suja o que estiver atrás.
## - Depois, um jato na direção -Z do nó, em pulsos que enfraquecem como batimentos. Ele
##   acompanha o ferimento, inclusive a rotação: um corpo que cai muda a direção do jato.
## - Gotas têm trajetória balística e mancham o que atingem; nas paredes, o sangue escorre.
## - Manchas são recortadas no limite da superfície: nada fica no ar depois de uma quina.
## - Manchas numa superfície que se move, como uma porta, são filhas dela e a acompanham.
## - No fim, uma poça cresce sob o ferimento.
##
## O renderer Compatibility não suporta Decal: as manchas são quadrados com textura,
## como as marcas de tiro da pistola.

const PULSE_INTERVAL: float = 0.32
## Fração das gotas de um pulso que sai de uma vez; o resto sai ao longo do jato.
const PULSE_BURST_FRACTION: float = 0.35
## Fração do intervalo em que o jato corre antes de falhar até o próximo pulso.
const PULSE_STREAM_FRACTION: float = 0.75
## Abertura (graus) e velocidade (m/s) do jato e da saída do tiro.
const SPRAY_ANGLE_DEGREES: float = 16.0
const DROP_SPEED_MIN: float = 2.2
const DROP_SPEED_MAX: float = 4.8
const EXIT_ANGLE_DEGREES: float = 24.0
const EXIT_SPEED_MIN: float = 4.0
const EXIT_SPEED_MAX: float = 9.0
## Quanto o jato sobe quando o corpo tomba: virado para longe, ele ficaria escondido atrás do corpo.
const FALLEN_UPWARD_BIAS: float = 1.6
const CHUNK_ANGLE_DEGREES: float = 65.0
const CHUNK_SPEED_MIN: float = 1.5
const CHUNK_SPEED_MAX: float = 4.0
const GRAVITY := Vector3(0.0, -9.8, 0.0)
## Resistência do ar: fração da velocidade perdida por segundo.
const DROP_DRAG: float = 0.6
const DROP_MAX_LIFETIME: float = 3.0
## Tamanho da mancha de cada gota (m). A gota no ar acompanha o tamanho da mancha.
const STAIN_SIZE_MIN: float = 0.06
const STAIN_SIZE_MAX: float = 0.38
const DROP_SCALE_MIN: float = 0.6
const DROP_SCALE_MAX: float = 1.6
## Raio (m) dos pedaços de carne.
const CHUNK_RADIUS_MIN: float = 0.018
const CHUNK_RADIUS_MAX: float = 0.045
## Esticamento máximo de uma mancha de gota que bate de raspão.
const STAIN_MAX_STRETCH: float = 2.5
## Afastamento da superfície, contra z-fighting; varia por mancha para manchas sobrepostas.
const STAIN_OFFSET_MIN: float = 0.003
const STAIN_OFFSET_MAX: float = 0.008
# Recorte das manchas em quinas
## Distância (m) entre os pontos em que o apoio da mancha é verificado, e máximo de divisões por lado.
const CLIP_CELL_SIZE: float = 0.1
const CLIP_MAX_CELLS: int = 8
## Desnível (m) da superfície ainda aceito como apoio.
const SUPPORT_DEPTH: float = 0.03
## Refinamentos da posição da borda: cada um reduz o erro à metade.
const EDGE_SEARCH_STEPS: int = 4
# Sangue que escorre das manchas maiores em paredes.
const DRIP_MIN_STAIN_SIZE: float = 0.14
const DRIP_WIDTH: float = 0.014
const DRIP_LENGTH_MIN: float = 0.15
const DRIP_LENGTH_MAX: float = 0.7
const DRIP_TIME: float = 3.0
# Poça
const POOL_TIME: float = 5.0
const POOL_START_SCALE: float = 0.2
## Distância (m) abaixo do ferimento em que o chão é procurado.
const POOL_FLOOR_RANGE: float = 2.5
## Só cenário (camada 1, "world"): criaturas e jogador não servem de apoio para manchas e poça.
const WORLD_LAYER: int = 1
## O som sai pouco depois do disparo, que o encobriria (como no BulletImpact).
const SOUND_DELAY: float = 0.05
## Limite de manchas, pedaços e poças em toda a cena; os mais antigos são removidos.
const MAX_STAINS: int = 450

static var _stains: Array[Node3D] = []

## Intensidade de cada pulso; o número de pulsos é o tamanho da lista.
@export var pulse_strengths: Array[float] = [1.0, 0.8, 0.6, 0.4, 0.25]
@export var drops_per_pulse: int = 30
## Gotas que saem por trás do corpo, no sentido do tiro.
@export var exit_drops: int = 34
## Pedaços de carne que voam e ficam no chão.
@export var chunk_count: int = 9
## Tamanho final (m) da poça. 0 = sem poça.
@export var pool_size: float = 1.1
@export var stain_textures: Array[Texture2D] = []
@export var blood_color: Color = Color(0.32, 0.01, 0.01)

## Nó que o jorro acompanha (ex.: a hitbox do ferimento numa criatura caindo).
var anchor: Node3D
## Multiplica a quantidade de sangue. Definir antes de adicionar o jorro à cena.
var amount_multiplier: float = 1.0

@onready var mist: CPUParticles3D = $Mist
@onready var cloud: CPUParticles3D = $Cloud
@onready var drops_mesh: MultiMeshInstance3D = $Drops
## Ainda sem som: basta definir o stream em cada cena.
@onready var sound: AudioStreamPlayer3D = $Sound

var _anchor_offset: Transform3D
var _started: bool = false
var _initial_direction: Vector3
var _pulse_index: int = -1
var _pulse_age: float = 0.0
## Gotas do jato que ainda faltam sair; a parte fracionária passa ao próximo quadro.
var _pending_drops: float = 0.0
var _pool_done: bool = false
var _drop_positions: PackedVector3Array = []
var _drop_velocities: PackedVector3Array = []
var _drop_ages: PackedFloat32Array = []
## Tamanho da mancha, em gotas; raio, em pedaços de carne.
var _drop_sizes: PackedFloat32Array = []
## 1 = pedaço de carne.
var _drop_is_chunk: PackedByteArray = []
var _stain_mesh := QuadMesh.new()
var _stain_materials: Array[StandardMaterial3D] = []
var _drip_material: StandardMaterial3D


func _ready() -> void:
	drops_per_pulse = roundi(drops_per_pulse * amount_multiplier)
	exit_drops = roundi(exit_drops * amount_multiplier)
	chunk_count = roundi(chunk_count * amount_multiplier)
	mist.amount = roundi(mist.amount * amount_multiplier)
	cloud.amount = roundi(cloud.amount * amount_multiplier)
	# O dobro de sangue é o dobro da área, não do lado.
	pool_size *= sqrt(amount_multiplier)

	drops_mesh.top_level = true
	drops_mesh.global_transform = Transform3D.IDENTITY
	drops_mesh.multimesh.instance_count = (
		pulse_strengths.size() * (drops_per_pulse + 1) + exit_drops + chunk_count
	)
	drops_mesh.multimesh.visible_instance_count = 0
	for texture: Texture2D in stain_textures:
		var material: StandardMaterial3D = _create_blood_material()
		material.albedo_texture = texture
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = 0.5
		_stain_materials.append(material)
	_drip_material = _create_blood_material()


func _physics_process(delta: float) -> void:
	# No primeiro quadro, e não em _ready: quem cria o efeito o posiciona depois de adicioná-lo à cena.
	if not _started:
		_started = true
		_initial_direction = -global_basis.z.normalized()
		if anchor:
			_anchor_offset = anchor.global_transform.orthonormalized().affine_inverse() * global_transform
		_burst()
	elif is_instance_valid(anchor):
		_follow_anchor()

	_update_pulses(delta)
	_simulate_drops(delta)

	if _pulse_index < pulse_strengths.size():
		return
	if not _pool_done:
		_pool_done = true
		_spawn_pool()
	if _drop_positions.is_empty() and not mist.emitting and not cloud.emitting and not sound.playing:
		queue_free()


## O corpo pode cair através de uma parede: o ferimento para nela, para o sangue não sumir.
func _follow_anchor() -> void:
	var target: Transform3D = anchor.global_transform.orthonormalized() * _anchor_offset
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(global_position, target.origin, WORLD_LAYER)
	)
	if not hit.is_empty():
		target.origin = global_position
	global_transform = target


## Direção do ferimento, desviada para cima conforme o corpo gira desde o impacto.
func _stream_direction() -> Vector3:
	var forward: Vector3 = -global_basis.z.normalized()
	var turned: float = (1.0 - forward.dot(_initial_direction)) * 0.5
	return (forward + Vector3.UP * FALLEN_UPWARD_BIAS * turned).normalized()


func _create_blood_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = blood_color
	# Úmido: brilho especular discreto sob a lanterna.
	material.roughness = 0.35
	return material


# --- Emissão -----------------------------------------------------------------

## Tudo o que sai de uma vez, no impacto.
func _burst() -> void:
	cloud.restart()
	var forward: Vector3 = -global_basis.z.normalized()
	for i: int in exit_drops:
		_add_drop(
			_random_in_cone(-forward, EXIT_ANGLE_DEGREES) * randf_range(EXIT_SPEED_MIN, EXIT_SPEED_MAX),
			_random_stain_size()
		)
	for i: int in chunk_count:
		# Metade para cada lado do corpo.
		var direction: Vector3 = forward if i % 2 == 0 else -forward
		_add_drop(
			_random_in_cone(direction, CHUNK_ANGLE_DEGREES) * randf_range(CHUNK_SPEED_MIN, CHUNK_SPEED_MAX),
			randf_range(CHUNK_RADIUS_MIN, CHUNK_RADIUS_MAX),
			true
		)
	if sound.stream:
		get_tree().create_timer(SOUND_DELAY, false, false, true).timeout.connect(sound.play)


func _update_pulses(delta: float) -> void:
	if _pulse_index >= pulse_strengths.size():
		return
	_pulse_age += delta
	if _pulse_index < 0 or _pulse_age >= PULSE_INTERVAL:
		_pulse_index += 1
		_pulse_age = 0.0
		if _pulse_index >= pulse_strengths.size():
			return
		mist.restart()
		_pending_drops = drops_per_pulse * PULSE_BURST_FRACTION
	var stream_time: float = PULSE_INTERVAL * PULSE_STREAM_FRACTION
	if _pulse_age < stream_time:
		_pending_drops += drops_per_pulse * (1.0 - PULSE_BURST_FRACTION) * delta / stream_time

	# O jato perde pressão ao longo de cada pulso e de um pulso para o outro.
	var pressure: float = lerpf(0.5, 1.0, pulse_strengths[_pulse_index])
	pressure *= lerpf(1.0, 0.6, minf(_pulse_age / stream_time, 1.0))
	var forward: Vector3 = _stream_direction()
	while _pending_drops >= 1.0:
		_pending_drops -= 1.0
		_add_drop(
			_random_in_cone(forward, SPRAY_ANGLE_DEGREES)
			* randf_range(DROP_SPEED_MIN, DROP_SPEED_MAX) * pressure,
			_random_stain_size()
		)


func _add_drop(velocity: Vector3, size: float, is_chunk: bool = false) -> void:
	_drop_positions.append(global_position)
	_drop_velocities.append(velocity)
	_drop_ages.append(0.0)
	_drop_sizes.append(size)
	_drop_is_chunk.append(1 if is_chunk else 0)


## Ao quadrado: muitas gotas pequenas, poucas grandes.
func _random_stain_size() -> float:
	return lerpf(STAIN_SIZE_MIN, STAIN_SIZE_MAX, pow(randf(), 2.0))


func _random_in_cone(direction: Vector3, angle_degrees: float) -> Vector3:
	var axis: Vector3 = direction.cross(Vector3.UP if absf(direction.y) < 0.99 else Vector3.RIGHT).normalized()
	axis = axis.rotated(direction, randf() * TAU)
	return direction.rotated(axis, deg_to_rad(angle_degrees) * sqrt(randf()))


# --- Gotas no ar -------------------------------------------------------------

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
			_land_drop(i, hit.collider, hit.position, hit.normal, velocity)
		if landed or _drop_ages[i] > DROP_MAX_LIFETIME:
			_drop_positions.remove_at(i)
			_drop_velocities.remove_at(i)
			_drop_ages.remove_at(i)
			_drop_sizes.remove_at(i)
			_drop_is_chunk.remove_at(i)
		else:
			i += 1
	_draw_drops()


func _draw_drops() -> void:
	var multimesh: MultiMesh = drops_mesh.multimesh
	multimesh.visible_instance_count = _drop_positions.size()
	var mesh_radius: float = (multimesh.mesh as SphereMesh).radius
	for i: int in _drop_positions.size():
		var velocity: Vector3 = _drop_velocities[i]
		var drop_basis := Basis.IDENTITY
		if _drop_is_chunk[i]:
			drop_basis = _chunk_basis(_drop_ages[i] * 12.0).scaled(Vector3.ONE * _drop_sizes[i] / mesh_radius)
		elif velocity.length() > 0.1:
			# Gotas esticadas na direção do movimento.
			var up: Vector3 = Vector3.UP if absf(velocity.normalized().y) < 0.99 else Vector3.RIGHT
			var size: float = remap(
				_drop_sizes[i], STAIN_SIZE_MIN, STAIN_SIZE_MAX, DROP_SCALE_MIN, DROP_SCALE_MAX
			)
			drop_basis = Basis.looking_at(velocity, up).scaled_local(
				Vector3(size, size, size * (1.0 + velocity.length() * 0.7))
			)
		multimesh.set_instance_transform(i, Transform3D(drop_basis, _drop_positions[i]))


## Pedaço irregular, girando conforme o ângulo.
func _chunk_basis(angle: float) -> Basis:
	return Basis(Vector3(0.6, 0.3, 0.74).normalized(), angle).scaled_local(Vector3(1.0, 0.6, 1.4))


# --- O que fica na cena ------------------------------------------------------

func _land_drop(
	index: int, surface: Object, hit_position: Vector3, normal: Vector3, velocity: Vector3
) -> void:
	if not _drop_is_chunk[index]:
		_spawn_stain(surface, hit_position, normal, velocity, _drop_sizes[index])
		return
	var radius: float = _drop_sizes[index]
	_spawn_stain(surface, hit_position, normal, velocity, radius * 6.0)
	var chunk := MeshInstance3D.new()
	chunk.mesh = drops_mesh.multimesh.mesh
	_add_remains(chunk, surface)
	var mesh_radius: float = (chunk.mesh as SphereMesh).radius
	chunk.global_transform = Transform3D(
		_chunk_basis(randf() * TAU).scaled(Vector3.ONE * radius / mesh_radius),
		hit_position + normal * radius * 0.4
	)


func _spawn_stain(
	surface: Object, hit_position: Vector3, normal: Vector3, velocity: Vector3, size: float
) -> void:
	if _stain_materials.is_empty():
		return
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
	var stain: MeshInstance3D = _create_quad(_stain_materials.pick_random(), surface)
	stain.global_transform = _quad_transform(hit_position, normal, along, Vector2(size, size * stretch))
	stain.mesh = _clip_to_surface(stain.global_transform, surface)
	if absf(normal.y) < 0.3 and size >= DRIP_MIN_STAIN_SIZE:
		_spawn_drip(surface, hit_position, normal)


## Filete que desce pela parede, até no máximo o chão ou o fim da superfície.
func _spawn_drip(surface: Object, hit_position: Vector3, normal: Vector3) -> void:
	var length: float = randf_range(DRIP_LENGTH_MIN, DRIP_LENGTH_MAX)
	var down: Vector3 = (Vector3.DOWN - normal * Vector3.DOWN.dot(normal)).normalized()
	var supported_length: float = 0.0
	while supported_length < length:
		var next_length: float = minf(supported_length + CLIP_CELL_SIZE, length)
		var from: Vector3 = hit_position + down * supported_length
		var to: Vector3 = hit_position + down * next_length
		if not _is_supported(to, hit_position, normal, surface):
			length = hit_position.distance_to(_find_edge(from, to, hit_position, normal, surface))
			break
		supported_length = next_length
	# Mancha bem na borda: não há por onde escorrer.
	if length < DRIP_WIDTH:
		return
	var drip: MeshInstance3D = _create_quad(_drip_material, surface)
	var full: Transform3D = _quad_transform(hit_position + down * length * 0.5, normal, down, Vector2(DRIP_WIDTH, length))
	# Cresce a partir de cima: começa curto e centrado na mancha.
	var start_basis: Basis = full.basis.scaled_local(Vector3(1.0, 0.02, 1.0))
	drip.global_transform = full
	# Transformação local: o filete continua no lugar se a superfície se mover enquanto ele cresce.
	var full_local: Transform3D = drip.transform
	drip.global_transform = Transform3D(start_basis, full.origin - down * length * 0.5)
	var tween: Tween = drip.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(drip, "transform", full_local, DRIP_TIME * randf_range(0.7, 1.3))


func _spawn_pool() -> void:
	if pool_size <= 0.0 or _stain_materials.is_empty():
		return
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP * 0.2, global_position + Vector3.DOWN * POOL_FLOOR_RANGE, WORLD_LAYER
	))
	if hit.is_empty():
		return
	var pool: MeshInstance3D = _create_quad(_stain_materials.pick_random(), hit.collider)
	var along: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
	pool.global_transform = _quad_transform(hit.position, hit.normal, along, Vector2.ONE * pool_size)
	pool.mesh = _clip_to_surface(pool.global_transform, hit.collider)
	var full_scale: Vector3 = pool.scale
	pool.scale = Vector3(full_scale.x * POOL_START_SCALE, full_scale.y * POOL_START_SCALE, full_scale.z)
	var tween: Tween = pool.create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(pool, "scale", full_scale, POOL_TIME)


func _create_quad(material: StandardMaterial3D, surface: Object) -> MeshInstance3D:
	var quad := MeshInstance3D.new()
	quad.mesh = _stain_mesh
	quad.material_override = material
	_add_remains(quad, surface)
	return quad


## Malha da mancha sem as partes que passariam de uma quina ou entrariam numa parede.
## Divide o quadrado em células e corta as que cruzam a borda. Sem borda, usa a malha comum.
func _clip_to_surface(quad: Transform3D, surface: Object) -> Mesh:
	var normal: Vector3 = quad.basis.z.normalized()
	var columns: int = clampi(ceili(quad.basis.x.length() / CLIP_CELL_SIZE), 1, CLIP_MAX_CELLS)
	var rows: int = clampi(ceili(quad.basis.y.length() / CLIP_CELL_SIZE), 1, CLIP_MAX_CELLS)
	# Pontos no espaço da QuadMesh, de -0.5 a 0.5.
	var points: PackedVector3Array = []
	var supported: Array[bool] = []
	for row: int in rows + 1:
		for column: int in columns + 1:
			var point := Vector3(float(column) / columns - 0.5, float(row) / rows - 0.5, 0.0)
			points.append(point)
			supported.append(_is_supported(quad * point, quad.origin, normal, surface))
	if not supported.has(false):
		return _stain_mesh

	var vertices: PackedVector3Array = []
	for row: int in rows:
		for column: int in columns:
			var first: int = row * (columns + 1) + column
			# Sentido horário, a face da frente no Godot.
			var corners: Array[int] = [first, first + columns + 1, first + columns + 2, first + 1]
			var polygon: PackedVector3Array = []
			for i: int in corners.size():
				var current: int = corners[i]
				var next: int = corners[(i + 1) % corners.size()]
				if supported[current]:
					polygon.append(points[current])
				if supported[current] != supported[next]:
					var inside: int = current if supported[current] else next
					var outside: int = next if supported[current] else current
					var edge: Vector3 = _find_edge(
						quad * points[inside], quad * points[outside], quad.origin, normal, surface
					)
					polygon.append(quad.affine_inverse() * edge)
			for i: int in range(1, polygon.size() - 1):
				vertices.append_array([polygon[0], polygon[i], polygon[i + 1]])
	return _create_flat_mesh(vertices)


## Triângulos no plano XY, com as mesmas normais e coordenadas de textura da QuadMesh.
func _create_flat_mesh(vertices: PackedVector3Array) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	if vertices.is_empty():
		return mesh
	var normals: PackedVector3Array = []
	var uvs: PackedVector2Array = []
	for vertex: Vector3 in vertices:
		normals.append(Vector3.BACK)
		uvs.append(Vector2(vertex.x + 0.5, 0.5 - vertex.y))
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## Há superfície sob o ponto, no mesmo plano da mancha e sem parede entre ele e o centro dela?
func _is_supported(point: Vector3, center: Vector3, normal: Vector3, surface: Object) -> bool:
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var lift: Vector3 = normal * SUPPORT_DEPTH
	var hit: Dictionary = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(point + lift, point - lift, WORLD_LAYER)
	)
	if hit.is_empty() or normal.dot(hit.normal) < 0.9:
		return false
	# Parede e porta não dividem uma mancha: ela se partiria quando a porta se movesse.
	if hit.collider != surface and (hit.collider is AnimatableBody3D or surface is AnimatableBody3D):
		return false
	return space.intersect_ray(
		PhysicsRayQueryParameters3D.create(center + lift, point + lift, WORLD_LAYER)
	).is_empty()


## Último ponto com apoio entre um que tem (inside) e um que não tem (outside).
func _find_edge(
	inside: Vector3, outside: Vector3, center: Vector3, normal: Vector3, surface: Object
) -> Vector3:
	for step: int in EDGE_SEARCH_STEPS:
		var middle: Vector3 = (inside + outside) * 0.5
		if _is_supported(middle, center, normal, surface):
			inside = middle
		else:
			outside = middle
	return inside


## QuadMesh fica no plano XY, voltado para +Z: Z = normal, Y = along.
func _quad_transform(center: Vector3, normal: Vector3, along: Vector3, size: Vector2) -> Transform3D:
	var up: Vector3 = (along - normal * along.dot(normal)).normalized()
	var side: Vector3 = up.cross(normal).normalized()
	var offset: float = randf_range(STAIN_OFFSET_MIN, STAIN_OFFSET_MAX)
	return Transform3D(Basis(side * size.x, up * size.y, normal), center + normal * offset)


## Fica na cena depois que o jorro termina.
func _add_remains(remains: MeshInstance3D, surface: Object) -> void:
	remains.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var parent: Node = surface as Node if surface is AnimatableBody3D else get_tree().current_scene
	parent.add_child(remains)
	_stains.append(remains)
	while _stains.size() > MAX_STAINS:
		# Sem tipo: um nó já liberado (cena recarregada) não pode ser atribuído a Node3D.
		var oldest: Variant = _stains.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()
