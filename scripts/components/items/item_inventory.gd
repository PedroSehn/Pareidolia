class_name ItemInventory
extends Node
## Tudo o que o jogador carrega, organizado numa grade: armas, munição, cura e alimentos.
##
## Guarda os itens, diz onde cabem e aplica o uso. O funcionamento das armas fica no
## WeaponInventory, e quem deixa o jogador organizar a grade é o InventoryScreen.

## Itens obtidos no mundo. Os iniciais não contam.
signal item_added
signal ammo_added
## Qualquer mudança no que é carregado. Mover um item na grade não conta.
signal contents_changed

const COLUMNS: int = 10
const ROWS: int = 5

@export var health_component: HealthComponent
@export var hunger_component: HungerComponent
## Itens com que o jogador começa, além das armas (WeaponInventory), e a quantidade.
@export var starting_items: Dictionary[ItemData, int] = {}

var entries: Array[InventoryEntry] = []


## Procura o ItemInventory entre os filhos de quem interagiu (o corpo do jogador).
static func find_on(body: Node) -> ItemInventory:
	if body == null:
		return null
	for child: Node in body.get_children():
		if child is ItemInventory:
			return child as ItemInventory
	return null


func _ready() -> void:
	for item: ItemData in starting_items:
		_store(item, starting_items[item])


## Guarda o que couber e devolve o que sobrou.
func add_item(item: ItemData, amount: int = 1) -> int:
	var leftover: int = _store(item, amount)
	if leftover < amount:
		if item is AmmoItemData:
			ammo_added.emit()
		else:
			item_added.emit()
	return leftover


## Devolve false se a arma não cabe.
func add_weapon(weapon: Firearm) -> bool:
	var entry := InventoryEntry.new()
	entry.item = weapon.data
	entry.weapon = weapon
	if not _put_in_free_spot(entry):
		return false
	entries.append(entry)
	contents_changed.emit()
	return true


func remove(entry: InventoryEntry) -> void:
	entries.erase(entry)
	contents_changed.emit()


## Quantidade carregada de um item, somando as pilhas.
func get_amount(item: ItemData) -> int:
	var total: int = 0
	for entry: InventoryEntry in entries:
		if entry.item == item:
			total += entry.amount
	return total


## Gasta amount unidades de um item, começando pelas pilhas menores.
func take(item: ItemData, amount: int) -> void:
	var stacks: Array[InventoryEntry] = entries.filter(
		func(entry: InventoryEntry) -> bool: return entry.item == item
	)
	stacks.sort_custom(
		func(a: InventoryEntry, b: InventoryEntry) -> bool: return a.amount < b.amount
	)
	for entry: InventoryEntry in stacks:
		var taken: int = mini(entry.amount, amount)
		amount -= taken
		entry.amount -= taken
		if entry.amount <= 0:
			entries.erase(entry)
	contents_changed.emit()


## Gasta uma unidade de cura ou alimento e aplica o efeito. Devolve false, sem gastar, se não haveria efeito.
func use(entry: InventoryEntry) -> bool:
	if not entries.has(entry) or not _apply_effect(entry.item):
		return false
	spend(entry, 1)
	return true


## Gasta amount unidades deste item; se acabar, ele deixa a grade.
func spend(entry: InventoryEntry, amount: int) -> void:
	entry.amount -= amount
	if entry.amount <= 0:
		entries.erase(entry)
	contents_changed.emit()


## Itens da grade que ocupam algum quadradinho da área.
func get_entries_in(area: Rect2i) -> Array[InventoryEntry]:
	return entries.filter(
		func(entry: InventoryEntry) -> bool:
			return not entry.is_outside and entry.get_rect().intersects(area)
	)


## Tira o item da grade, sem deixar de carregá-lo.
func lift(entry: InventoryEntry) -> void:
	entry.is_outside = true


## Põe na grade um item que está fora dela. Devolve false se o lugar não serve.
func place(entry: InventoryEntry, cell: Vector2i) -> bool:
	var area := Rect2i(cell, entry.get_size())
	if not _is_free(area):
		return false
	entry.cell = cell
	entry.is_outside = false
	return true


## Passa munição de uma pilha para outra igual. Devolve false se nada pôde passar.
func merge(from: InventoryEntry, into: InventoryEntry) -> bool:
	if from.item != into.item or not from.item is AmmoItemData:
		return false
	var moved: int = mini(from.amount, (into.item as AmmoItemData).max_stack - into.amount)
	if moved <= 0:
		return false
	into.amount += moved
	from.amount -= moved
	if from.amount <= 0:
		entries.erase(from)
	contents_changed.emit()
	return true


## Devolve à grade os itens que estão fora dela, de preferência ao último lugar de cada um.
## Devolve false se algum não couber; ele continua fora.
func return_outside_entries() -> bool:
	var all_returned: bool = true
	for entry: InventoryEntry in entries:
		if entry.is_outside and not place(entry, entry.cell) and not _put_in_free_spot(entry):
			all_returned = false
	return all_returned


func _store(item: ItemData, amount: int) -> int:
	var max_stack: int = 1
	if item is AmmoItemData:
		max_stack = (item as AmmoItemData).max_stack
		for entry: InventoryEntry in entries:
			if entry.item == item:
				var added: int = mini(amount, max_stack - entry.amount)
				entry.amount += added
				amount -= added
	while amount > 0:
		var entry := InventoryEntry.new()
		entry.item = item
		entry.amount = mini(amount, max_stack)
		if not _put_in_free_spot(entry):
			break
		entries.append(entry)
		amount -= entry.amount
	contents_changed.emit()
	return amount


## Primeiro lugar livre, na orientação atual ou girado.
func _put_in_free_spot(entry: InventoryEntry) -> bool:
	for attempt: int in 2:
		var size: Vector2i = entry.get_size()
		for y: int in ROWS - size.y + 1:
			for x: int in COLUMNS - size.x + 1:
				if place(entry, Vector2i(x, y)):
					return true
		# Na segunda vez, volta à orientação original.
		entry.is_rotated = not entry.is_rotated
	return false


func _is_free(area: Rect2i) -> bool:
	return Rect2i(0, 0, COLUMNS, ROWS).encloses(area) and get_entries_in(area).is_empty()


func _apply_effect(item: ItemData) -> bool:
	if item is FoodItemData:
		return hunger_component.eat((item as FoodItemData).hunger_reduction)
	if item is HealingItemData:
		return health_component.heal((item as HealingItemData).heal_amount)
	return false
