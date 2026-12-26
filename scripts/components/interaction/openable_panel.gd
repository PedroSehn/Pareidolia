class_name OpenablePanel
extends AnimatableBody3D
## Parte móvel que abre e fecha ao ser utilizada: porta, porta de armário, gaveta.
##
## Gira em torno da própria origem (a dobradiça), desliza, ou os dois. A posição na cena é a
## fechada. Precisa de um Interactable e de CollisionShape3D em caixa como filhos diretos.
## O que estiver dentro de uma gaveta deve ser filho dela, para acompanhá-la.
##
## No começo do movimento (PASS_THROUGH_TIME), passa por quem estiver no caminho. Depois fica
## sólido: quem ainda estiver dentro é afastado pela física, e o movimento espera o caminho livre.

## Camadas de quem pode estar no caminho: jogador (2) e corpos das criaturas (4).
const BODY_MASK: int = 2 | 4
## Grupo de todos os painéis, para quem precisa ignorá-los (o fantasma os atravessa).
const GROUP: StringName = &"openable_panels"
## Tempo (s), desde o uso, em que o painel pode atravessar alguém.
const PASS_THROUGH_TIME: float = 0.5
## Folga (m) da consulta. Atravessando, ela cresce, para alcançar quem está só encostado; sólido,
## encolhe, para que encostar não segure o movimento.
const CONTACT_TOLERANCE: float = 0.02

## Giro em torno do eixo vertical. Positivo leva o lado +X para -Z.
@export var open_angle_degrees: float = 0.0
## Deslocamento (m) ao abrir, nos eixos do nó pai.
@export var open_offset: Vector3 = Vector3.ZERO
## Tempo (s) para abrir ou fechar por completo.
@export var move_duration: float = 0.7

var is_open: bool = false

## 0 = fechada, 1 = totalmente aberta.
var _openness: float = 0.0
var _pass_through_left: float = 0.0
var _closed_transform: Transform3D
var _collisions: Array[CollisionShape3D] = []
## Uma consulta por colisão, na mesma ordem.
var _body_queries: Array[PhysicsShapeQueryParameters3D] = []
## Quem está sendo atravessado; a colisão com ele fica desligada.
var _ignored_bodies: Array[PhysicsBody3D] = []
## O painel e os itens dentro dele. Sem tipo: itens coletados deixam de existir.
var _solid_parts: Array = []


func _ready() -> void:
	add_to_group(GROUP)
	_closed_transform = transform
	_solid_parts = [self] + find_children("*", "PhysicsBody3D", true, false)
	for child: Node in get_children():
		if child is Interactable:
			(child as Interactable).interacted.connect(_on_interacted)
		elif child is CollisionShape3D:
			_add_body_query(child as CollisionShape3D)
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	var target: float = 1.0 if is_open else 0.0
	var next_openness: float = move_toward(_openness, target, delta / move_duration)
	var next_transform: Transform3D = _get_transform_at(next_openness)
	if _pass_through_left > 0.0:
		_pass_through_left -= delta
		var bodies: Array[PhysicsBody3D] = _find_bodies_in_the_way(next_transform, CONTACT_TOLERANCE)
		# A física só leva o painel para a nova posição no próximo passo: a atual ainda conta.
		for body: PhysicsBody3D in _find_bodies_in_the_way(transform, CONTACT_TOLERANCE):
			if not bodies.has(body):
				bodies.append(body)
		_ignore_only(bodies)
	else:
		_ignore_only([])
		if not _find_bodies_in_the_way(next_transform, -CONTACT_TOLERANCE).is_empty():
			return
	_openness = next_openness
	transform = next_transform
	if _openness == target and _ignored_bodies.is_empty():
		set_physics_process(false)


func _on_interacted(_interactor: Node3D) -> void:
	toggle()


## Abre se está fechado e fecha se está aberto.
func toggle() -> void:
	is_open = not is_open
	_pass_through_left = PASS_THROUGH_TIME
	set_physics_process(true)


func _add_body_query(collision: CollisionShape3D) -> void:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = BoxShape3D.new()
	query.collision_mask = BODY_MASK
	_collisions.append(collision)
	_body_queries.append(query)


func _get_transform_at(openness: float) -> Transform3D:
	var amount: float = smoothstep(0.0, 1.0, openness)
	var rotation_basis := Basis(Vector3.UP, deg_to_rad(open_angle_degrees) * amount)
	return Transform3D(
		_closed_transform.basis * rotation_basis, _closed_transform.origin + open_offset * amount
	)


func _find_bodies_in_the_way(panel_transform: Transform3D, tolerance: float) -> Array[PhysicsBody3D]:
	var bodies: Array[PhysicsBody3D] = []
	var panel_global: Transform3D = (get_parent() as Node3D).global_transform * panel_transform
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	for i: int in _collisions.size():
		var size: Vector3 = (_collisions[i].shape as BoxShape3D).size + Vector3.ONE * tolerance
		(_body_queries[i].shape as BoxShape3D).size = size.maxf(0.001)
		_body_queries[i].transform = panel_global * _collisions[i].transform
		for hit: Dictionary in space.intersect_shape(_body_queries[i]):
			var body := hit.collider as PhysicsBody3D
			if body and not bodies.has(body):
				bodies.append(body)
	return bodies


func _ignore_only(bodies: Array[PhysicsBody3D]) -> void:
	for body: PhysicsBody3D in bodies:
		if not _ignored_bodies.has(body):
			_set_ignored(body, true)
	for body: Variant in _ignored_bodies:
		# Sem tipo: uma criatura pode ter sido removida da cena.
		if is_instance_valid(body) and not bodies.has(body):
			_set_ignored(body, false)
	_ignored_bodies = bodies


func _set_ignored(body: PhysicsBody3D, ignored: bool) -> void:
	for part: Variant in _solid_parts:
		if not is_instance_valid(part):
			continue
		if ignored:
			part.add_collision_exception_with(body)
		else:
			part.remove_collision_exception_with(body)
