class_name WeaponInventory
extends Node
## Armas que o jogador carrega: guarda as armas obtidas, troca a arma equipada e
## guarda a munição de calibres ainda sem arma.
##
## Provisório até existir o inventário completo. Só a arma equipada fica ativa.
## Quem reage à arma (câmera, HUD, PlayerController) ouve os sinais repassados aqui,
## em vez de se ligar a uma arma específica.

signal weapon_changed(weapon: Firearm)
## Repassados da arma equipada (ver Firearm.fired, aim_changed e critical_kill).
signal weapon_fired(view_kick: Vector2, view_shake: float)
signal weapon_aim_changed(is_aiming: bool, aim_fov: float)
signal weapon_critical_kill
## Arma ou munição obtida no mundo. As armas iniciais não contam.
signal pickup_received
## A recarga ocupa a mão esquerda (a da lanterna) enquanto for true.
signal weapon_reloading_changed(is_reloading: bool)

## Nó, preso à câmera, onde as armas são instanciadas.
@export var weapon_holder: Node3D
## Armas com que o jogador começa. A primeira já vem equipada.
@export var starting_weapons: Array[PackedScene] = []

var weapons: Array[Firearm] = []
var current_weapon: Firearm = null

var _aim_instability: float = 0.0
## Munição de calibres sem arma correspondente; vai para a arma quando ela for obtida.
var _loose_ammo: Dictionary[StringName, int] = {}


## Procura o WeaponInventory entre os filhos de quem interagiu (o corpo do jogador).
static func find_on(body: Node) -> WeaponInventory:
	if body == null:
		return null
	for child: Node in body.get_children():
		if child is WeaponInventory:
			return child as WeaponInventory
	return null


func _ready() -> void:
	for weapon_scene: PackedScene in starting_weapons:
		_add_weapon(weapon_scene)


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


## Adiciona a arma ao jogador. Se ele já tem essa arma, recebe um carregamento de munição.
## A primeira arma obtida é equipada; as outras ficam guardadas.
func acquire_weapon(weapon_scene: PackedScene) -> void:
	_add_weapon(weapon_scene)
	pickup_received.emit()


func _add_weapon(weapon_scene: PackedScene) -> void:
	var owned: Firearm = _find_weapon_from_scene(weapon_scene)
	if owned:
		owned.add_reserve_ammo(owned.data.magazine_size)
		return

	var weapon: Firearm = weapon_scene.instantiate() as Firearm
	weapon_holder.add_child(weapon)
	weapons.append(weapon)
	weapon.set_aim_instability(_aim_instability)
	weapon.fired.connect(weapon_fired.emit)
	weapon.aim_changed.connect(weapon_aim_changed.emit)
	weapon.critical_kill.connect(weapon_critical_kill.emit)
	weapon.reload_started.connect(weapon_reloading_changed.emit.bind(true))
	weapon.reload_finished.connect(weapon_reloading_changed.emit.bind(false))
	var loose: int = _loose_ammo.get(weapon.data.ammo_type, 0)
	if loose > 0:
		_loose_ammo.erase(weapon.data.ammo_type)
		weapon.add_reserve_ammo(loose)

	if current_weapon == null:
		_set_current(weapon)
	else:
		weapon.set_active(false)


func add_ammo(ammo_type: StringName, amount: int) -> void:
	pickup_received.emit()
	for weapon: Firearm in weapons:
		if weapon.data.ammo_type == ammo_type:
			weapon.add_reserve_ammo(amount)
			return
	_loose_ammo[ammo_type] = _loose_ammo.get(ammo_type, 0) + amount


## Munição fora dos pentes, por calibre: a reserva das armas e a que ainda não tem arma.
func get_carried_ammo() -> Dictionary[StringName, int]:
	var ammo: Dictionary[StringName, int] = _loose_ammo.duplicate()
	for weapon: Firearm in weapons:
		if weapon.reserve_ammo > 0:
			ammo[weapon.data.ammo_type] = ammo.get(weapon.data.ammo_type, 0) + weapon.reserve_ammo
	return ammo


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
