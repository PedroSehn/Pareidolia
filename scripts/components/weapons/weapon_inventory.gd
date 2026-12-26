class_name WeaponInventory
extends Node
## Armas que o jogador carrega: instancia as obtidas, troca a equipada e informa a cada uma a
## munição que há para ela no ItemInventory, onde armas e munição ocupam espaço.
##
## Só a arma equipada fica ativa.
## Quem reage à arma (câmera, HUD, PlayerController) ouve os sinais repassados aqui,
## em vez de se ligar a uma arma específica.

signal weapon_changed(weapon: Firearm)
## Repassados da arma equipada (ver Firearm.fired, aim_changed e critical_kill).
signal weapon_fired(view_kick: Vector2, view_shake: float)
signal weapon_aim_changed(is_aiming: bool, aim_fov: float)
signal weapon_critical_kill
## Arma obtida no mundo. As armas iniciais não contam.
signal pickup_received
## A recarga ocupa a mão esquerda (a da lanterna) enquanto for true.
signal weapon_reloading_changed(is_reloading: bool)

## Nó, preso à câmera, onde as armas são instanciadas.
@export var weapon_holder: Node3D
@export var item_inventory: ItemInventory
## Armas com que o jogador começa. A primeira já vem equipada.
@export var starting_weapons: Array[PackedScene] = []
## Balas no pente das armas iniciais (-1 = cheio).
@export var starting_magazine_ammo: int = -1

var weapons: Array[Firearm] = []
var current_weapon: Firearm = null

var _aim_instability: float = 0.0


## Procura o WeaponInventory entre os filhos de quem interagiu (o corpo do jogador).
static func find_on(body: Node) -> WeaponInventory:
	if body == null:
		return null
	for child: Node in body.get_children():
		if child is WeaponInventory:
			return child as WeaponInventory
	return null


func _ready() -> void:
	item_inventory.contents_changed.connect(_update_reserves)
	for weapon_scene: PackedScene in starting_weapons:
		_add_weapon(weapon_scene, starting_magazine_ammo)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed("weapon_slot_1"):
		equip(0)
	elif event.is_action_pressed("weapon_slot_2"):
		equip(1)
	elif event.is_action_pressed("weapon_slot_3"):
		equip(2)
	elif event.is_action_pressed("weapon_next"):
		equip(wrapi(weapons.find(current_weapon) + 1, 0, weapons.size()))
	elif event.is_action_pressed("weapon_previous"):
		equip(wrapi(weapons.find(current_weapon) - 1, 0, weapons.size()))
	else:
		return
	get_viewport().set_input_as_handled()


## Adiciona a arma ao jogador, com magazine_ammo balas no pente (-1 = cheio). Se ele já tem essa
## arma, recebe só as balas. A primeira arma obtida é equipada; as outras ficam guardadas.
## Devolve false se não há espaço no inventário.
func acquire_weapon(weapon_scene: PackedScene, magazine_ammo: int = -1) -> bool:
	var owned: Firearm = _find_weapon_from_scene(weapon_scene)
	if owned:
		var bullets: int = magazine_ammo if magazine_ammo >= 0 else owned.data.magazine_size
		return bullets == 0 or item_inventory.add_item(owned.data.ammo, bullets) < bullets
	if not _add_weapon(weapon_scene, magazine_ammo):
		return false
	pickup_received.emit()
	return true


## Tira a arma do jogador (solta no mundo). Se era a equipada, saca a próxima, se houver.
func remove_weapon(weapon: Firearm) -> void:
	weapons.erase(weapon)
	weapon.set_active(false)
	if weapon == current_weapon:
		current_weapon = null
		if weapons.is_empty():
			weapon_changed.emit(null)
		else:
			_set_current(weapons[0])
	weapon.queue_free()


## Completa o pente da arma com esta pilha de munição, na hora e sem animação.
## Devolve false se a munição não é dessa arma, se o pente está cheio ou se ela está recarregando.
func load_weapon(weapon: Firearm, entry: InventoryEntry) -> bool:
	if weapon.data.ammo != entry.item or weapon.is_reloading:
		return false
	var amount: int = mini(weapon.data.magazine_size - weapon.magazine_ammo, entry.amount)
	if amount <= 0:
		return false
	weapon.load_instantly(amount)
	# Atualiza também a reserva da arma e, com ela, o HUD.
	item_inventory.spend(entry, amount)
	return true


func _add_weapon(weapon_scene: PackedScene, magazine_ammo: int = -1) -> bool:
	var weapon: Firearm = weapon_scene.instantiate() as Firearm
	if not item_inventory.add_weapon(weapon):
		weapon.free()
		return false
	weapon_holder.add_child(weapon)
	if magazine_ammo >= 0:
		weapon.magazine_ammo = magazine_ammo
	weapons.append(weapon)
	weapon.set_aim_instability(_aim_instability)
	weapon.fired.connect(weapon_fired.emit)
	weapon.aim_changed.connect(weapon_aim_changed.emit)
	weapon.critical_kill.connect(weapon_critical_kill.emit)
	weapon.reload_started.connect(weapon_reloading_changed.emit.bind(true))
	weapon.reload_finished.connect(weapon_reloading_changed.emit.bind(false))
	weapon.reserve_spent.connect(
		func(amount: int) -> void: item_inventory.take(weapon.data.ammo, amount)
	)
	weapon.set_reserve_ammo(item_inventory.get_amount(weapon.data.ammo))

	if current_weapon == null:
		_set_current(weapon)
	else:
		weapon.set_active(false)
	return true


func _update_reserves() -> void:
	for weapon: Firearm in weapons:
		weapon.set_reserve_ammo(item_inventory.get_amount(weapon.data.ammo))


## Equipa a arma da posição index (ordem em que foram obtidas).
## Não troca durante a recarga, que seria interrompida pela metade.
func equip(index: int) -> void:
	if index < 0 or index >= weapons.size():
		return
	var weapon: Firearm = weapons[index]
	if weapon == current_weapon or (current_weapon and current_weapon.is_reloading):
		return
	_set_current(weapon)


## Chamado pelo sinal anxiety_changed (ou outra fonte de instabilidade). Vale para todas as armas.
func set_aim_instability(amount: float) -> void:
	_aim_instability = amount
	for weapon: Firearm in weapons:
		weapon.set_aim_instability(amount)


func _set_current(weapon: Firearm) -> void:
	if current_weapon:
		current_weapon.set_active(false)
	current_weapon = weapon
	current_weapon.set_active(true)
	weapon_changed.emit(current_weapon)


func _find_weapon_from_scene(weapon_scene: PackedScene) -> Firearm:
	for weapon: Firearm in weapons:
		if weapon.scene_file_path == weapon_scene.resource_path:
			return weapon
	return null
