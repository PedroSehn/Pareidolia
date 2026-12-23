class_name ItemDropper
extends Node
## Solta no chão, perto do jogador, itens tirados do inventário.

## Distâncias (m) e direções (graus, a partir da frente) testadas, em ordem, até achar lugar.
const DISTANCES: Array[float] = [0.75, 1.1]
const ANGLES_DEGREES: Array[float] = [0.0, 35.0, -35.0, 70.0, -70.0, 110.0, -110.0, 180.0]
## Altura (m), a partir dos pés, de onde o item é solto.
const RELEASE_HEIGHT: float = 0.9
const MAX_FALL: float = 3.0
const WORLD_MASK: int = 1
## Espaço livre exigido para o item, e a folga até o chão.
const CLEARANCE: Vector3 = Vector3(0.28, 0.1, 0.28)
const FLOOR_GAP: float = 0.04

@export var body: CharacterBody3D
@export var item_inventory: ItemInventory
@export var weapon_inventory: WeaponInventory

var _pending: Array[InventoryEntry] = []


## Tira o item do inventário e o solta. Devolve false se ele não pode ser solto agora.
func drop(entry: InventoryEntry) -> bool:
	if entry.weapon:
		if entry.weapon.is_reloading:
			return false
		entry.amount = entry.weapon.magazine_ammo
		weapon_inventory.remove_weapon(entry.weapon)
	item_inventory.remove(entry)
	_pending.append(entry)
	return true


## Um por quadro, já fora da pausa do inventário: assim cada item enxerga os anteriores no chão.
func _physics_process(_delta: float) -> void:
	if not _pending.is_empty():
		_spawn(_pending.pop_front())


func _spawn(entry: InventoryEntry) -> void:
	var pickup: Node3D = (load(entry.item.pickup_scene_path) as PackedScene).instantiate()
	if pickup is WeaponPickup:
		(pickup as WeaponPickup).magazine_ammo = entry.amount
	elif pickup is ItemPickup:
		(pickup as ItemPickup).amount = entry.amount
	get_tree().current_scene.add_child(pickup)
	pickup.global_position = _find_spot()
	pickup.global_rotation.y = body.global_rotation.y


func _find_spot() -> Vector3:
	var start: Vector3 = body.global_position + Vector3.UP * RELEASE_HEIGHT
	var space: PhysicsDirectSpaceState3D = body.get_world_3d().direct_space_state
	var clearance := BoxShape3D.new()
	clearance.size = CLEARANCE
	for distance: float in DISTANCES:
		for angle: float in ANGLES_DEGREES:
			var direction: Vector3 = (-body.global_basis.z).rotated(Vector3.UP, deg_to_rad(angle))
			var above: Vector3 = start + direction * distance
			# Parede ou móvel entre o jogador e o ponto.
			var reach: Vector3 = above + direction * CLEARANCE.x * 0.5
			if not space.intersect_ray(_ray(start, reach)).is_empty():
				continue
			var ground: Dictionary = space.intersect_ray(_ray(above, above + Vector3.DOWN * MAX_FALL))
			# Outro item no chão não serve de apoio.
			if ground.is_empty() or ground.collider is ItemPickup or ground.collider is WeaponPickup:
				continue
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = clearance
			query.collision_mask = WORLD_MASK
			query.transform = Transform3D(
				body.global_basis, ground.position + Vector3.UP * (CLEARANCE.y * 0.5 + FLOOR_GAP)
			)
			if space.intersect_shape(query, 1).is_empty():
				return ground.position
	# Cercado: aos pés do jogador.
	return body.global_position


func _ray(from: Vector3, to: Vector3) -> PhysicsRayQueryParameters3D:
	return PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
