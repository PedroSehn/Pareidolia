class_name InventoryScreen
extends CanvasLayer
## Tela de inventário: grade com o que o jogador carrega e, no canto, retrato, monitor de batimentos,
## fome, dia e hora. Pausa o jogo enquanto está aberta. É o único lugar em que a vida do jogador e
## a hora aparecem.
##
## Mostra os itens do ItemInventory. Escolher um abre o ItemMenu (usar, mover, soltar). Mover entra
## no modo de organização: o item fica na mão, encaixado na grade, e duas áreas aparecem ao lado,
## uma de apoio e outra para soltar no mundo.
## Quem guarda, aplica o uso e diz o que cabe é o ItemInventory; quem solta é o ItemDropper.
## Funciona pelo mouse e pelo teclado.

## LOAD: escolher a arma que recebe a munição usada.
enum Mode { BROWSE, MENU, ORGANIZE, LOAD }
## Onde está o seletor ou o item na mão.
enum Zone { GRID, STAGING, DROP }

const ITEM_SLOT: PackedScene = preload("res://ui/inventory/item_slot.tscn")
const EQUIPPED_SUFFIX: String = " (equipada)"
const EMPTY_TEXT: String = "Nada."
const NOT_HURT_TEXT: String = "Não estou ferido."
const NOT_HURT_BUT_WEAK_TEXT: String = "Não estou ferido, só fraco de fome."
const NOT_HUNGRY_TEXT: String = "Não estou com fome."
const RELOADING_TEXT: String = "Preciso terminar de recarregar."
const NO_WEAPON_TEXT: String = "Não tenho uma arma para isso."
const WRONG_WEAPON_TEXT: String = "Essa munição não serve aqui."
const LOADED_TEXT: String = "A arma já está carregada."
const BLOCKED_TEXT: String = "Há mais de um item no caminho."
const OUTSIDE_TEXT: String = "Ainda há itens fora do lugar."
const BROWSE_HINT: String = "[Clique / E] Opções"
const ORGANIZE_HINT: String = "[Clique / E] Pegar e colocar   [R] Girar   [Esc] Concluir"
const LOAD_HINT: String = "[Clique / E] Carregar a arma   [Esc] Cancelar"
const CHOOSE_WEAPON_TEXT: String = "Clique na arma que vai receber a munição."
const LOAD_PREVIEW_TEXT: String = "Carregar: %d > %d balas no pente."
## Texto e cor de cada faixa de fome (HungerComponent.stage).
const HUNGER_TEXTS: Array[String] = ["Sem fome", "Com fome", "Muita fome", "Fraco de fome"]
const HUNGER_COLORS: Array[Color] = [
	HeartMonitor.FINE_COLOR,
	HeartMonitor.CAUTION_COLOR,
	HeartMonitor.CAUTION_COLOR,
	HeartMonitor.DANGER_COLOR,
]
## O item na mão fica um pouco acima do lugar em que vai cair, e deixa ver o que está embaixo.
const HELD_OFFSET: Vector2 = Vector2(-5.0, -8.0)
## A munição a carregar fica ao lado do cursor, para não cobrir a arma apontada.
const CARRIED_AMMO_OFFSET: Vector2 = Vector2(18.0, 18.0)
const HELD_COLOR: Color = Color(1.0, 1.0, 1.0, 0.85)
## Itens que não podem receber a munição, ao escolher a arma.
const DIMMED_COLOR: Color = Color(1.0, 1.0, 1.0, 0.3)
const BLOCKED_COLOR: Color = Color(1.0, 0.4, 0.35, 0.85)

@export var weapon_inventory: WeaponInventory
@export var item_inventory: ItemInventory
@export var health_component: HealthComponent
@export var hunger_component: HungerComponent
@export var item_dropper: ItemDropper

@export_group("Sons")
@export var open_sound: AudioStream
@export var close_sound: AudioStream
@export var move_sound: AudioStream
@export var use_sound: AudioStream
@export var denied_sound: AudioStream

@onready var heart_monitor: HeartMonitor = %HeartMonitor
@onready var hunger_label: Label = %Hunger
@onready var clock_label: Label = %Clock
@onready var grid: InventoryGrid = %InventoryGrid
## Pai dos ItemSlot, na mesma origem da grade.
@onready var slots_root: Control = %Slots
@onready var side_areas: Control = %SideAreas
@onready var staging_area: DashedArea = %StagingArea
@onready var drop_area: DashedArea = %DropArea
@onready var item_menu: ItemMenu = %ItemMenu
@onready var item_name: Label = %ItemName
## Descrição do item selecionado, ou o motivo de uma ação ter sido recusada.
@onready var message: Label = %Message
@onready var hint: Label = %Hint
@onready var audio: AudioStreamPlayer = $Audio

var _mode: Mode = Mode.BROWSE
var _slots: Dictionary[InventoryEntry, ItemSlot] = {}
var _selected: InventoryEntry = null
var _held: InventoryEntry = null
## Munição na mão, à espera da escolha da arma. O lugar dela na grade continua reservado.
var _ammo_to_load: InventoryEntry = null
## Centro de cada item na área de apoio, no espaço da grade.
var _staged: Dictionary[InventoryEntry, Vector2] = {}
var _zone: Zone = Zone.GRID
## Quadradinho do seletor ou, com um item na mão, o canto superior esquerdo dele.
var _cell: Vector2i = Vector2i.ZERO
## Ponto do seletor no espaço da grade; decide onde o item cai na área de apoio.
var _pointer: Vector2 = Vector2.ZERO
## Centro do item na mão antes de encaixar na grade. Girar parte sempre dele, e não do lugar já
## arredondado, para o item não andar a cada giro.
var _held_center: Vector2 = Vector2.ZERO
## Se a última entrada veio do mouse, e não do teclado.
var _is_using_mouse: bool = false
var _was_mouse_captured: bool = false


func _ready() -> void:
	hide()
	item_menu.option_chosen.connect(_on_option_chosen)


## _input, e não _unhandled_input: Tab também é a tecla de navegação de foco da interface.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if visible:
			close()
		else:
			open()
	elif not visible:
		return
	elif event is InputEventMouse:
		_is_using_mouse = true
		_pointer = (event as InputEventMouse).position - grid.global_position
		_handle_mouse(event as InputEventMouse)
		return
	elif event.is_action_pressed("ui_cancel"):
		_go_back()
	elif _mode == Mode.MENU:
		_handle_menu_key(event)
	else:
		_handle_grid_key(event)
	# Aberto, nenhuma tecla chega ao resto do jogo.
	get_viewport().set_input_as_handled()


func open() -> void:
	# Pausado por outro sistema, ou morto: não abre.
	if visible or get_tree().paused or health_component.is_dead:
		return
	get_tree().paused = true
	_was_mouse_captured = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_mode(Mode.BROWSE)
	_zone = Zone.GRID
	_cell = item_inventory.entries[0].cell if not item_inventory.entries.is_empty() else Vector2i.ZERO
	_refresh()
	show()
	_play(open_sound)


## Não fecha se algum item estiver fora da grade e não couber de volta.
func close() -> void:
	if not visible or not _finish_organizing():
		return
	_set_mode(Mode.BROWSE)
	hide()
	get_tree().paused = false
	if _was_mouse_captured and get_window().has_focus():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_play(close_sound)


func _go_back() -> void:
	match _mode:
		Mode.BROWSE:
			close()
		Mode.MENU:
			_set_mode(Mode.BROWSE)
		Mode.LOAD:
			_set_mode(Mode.BROWSE)
			_refresh()
			_play(move_sound)
		Mode.ORGANIZE:
			if _finish_organizing():
				_set_mode(Mode.BROWSE)
				_refresh()
				_play(move_sound)


func _set_mode(mode: Mode) -> void:
	_mode = mode
	side_areas.visible = mode == Mode.ORGANIZE
	item_menu.visible = mode == Mode.MENU
	match mode:
		Mode.ORGANIZE:
			hint.text = ORGANIZE_HINT
		Mode.LOAD:
			hint.text = LOAD_HINT
		_:
			hint.text = BROWSE_HINT
	if mode != Mode.LOAD:
		_ammo_to_load = null
	if mode != Mode.ORGANIZE:
		_zone = Zone.GRID


# --- Entrada ---

func _handle_mouse(event: InputEventMouse) -> void:
	var button := event as InputEventMouseButton
	var is_click: bool = button != null and button.pressed
	if is_click and button.button_index == MOUSE_BUTTON_RIGHT:
		if _mode != Mode.BROWSE:
			_go_back()
	elif _mode == Mode.MENU:
		# Dentro da janela, quem trata o clique são os botões dela.
		if not is_click or item_menu.get_global_rect().has_point(event.position):
			return
		_set_mode(Mode.BROWSE)
	elif event is InputEventMouseMotion or (is_click and button.button_index == MOUSE_BUTTON_LEFT):
		_point_at(event.position)
		if is_click and _is_pointing_at_something(event.position):
			_activate()
	get_viewport().set_input_as_handled()


func _handle_menu_key(event: InputEvent) -> void:
	_is_using_mouse = false
	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_forward"):
		item_menu.move_focus(-1)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_back"):
		item_menu.move_focus(1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		item_menu.confirm()


func _handle_grid_key(event: InputEvent) -> void:
	_is_using_mouse = false
	if event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		_step(Vector2i.LEFT)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		_step(Vector2i.RIGHT)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("move_forward"):
		_step(Vector2i.UP)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_back"):
		_step(Vector2i.DOWN)
	elif event.is_action_pressed("ui_accept"):
		_activate()
	elif event.is_action_pressed("rotate_item"):
		_rotate_held()
	elif event.is_action_pressed("interact"):
		_activate()


# --- Seletor ---

## Leva o seletor, ou o item na mão, ao ponto do mouse.
func _point_at(screen_point: Vector2) -> void:
	_pointer = screen_point - grid.global_position
	_zone = Zone.GRID
	if _mode == Mode.ORGANIZE:
		if staging_area.get_global_rect().has_point(screen_point):
			_zone = Zone.STAGING
		elif drop_area.get_global_rect().has_point(screen_point):
			_zone = Zone.DROP
	if _held:
		_held_center = _pointer
		_cell = grid.snap(_held_center, _held.get_size())
	elif _zone == Zone.GRID:
		var cell: Vector2i = grid.get_cell_at(_pointer)
		if not grid.contains(cell):
			_update_carried_ammo_slot()
			return
		_cell = cell
	_update_selection()


## Com um item na mão, um clique fora da grade vale para o lugar em que ele está encaixado.
func _is_pointing_at_something(screen_point: Vector2) -> bool:
	return _held != null or _zone != Zone.GRID or grid.get_global_rect().has_point(screen_point)


## Anda com o seletor pelo teclado. À esquerda da grade, no modo de organização, ficam as áreas.
func _step(direction: Vector2i) -> void:
	if _zone != Zone.GRID:
		if direction == Vector2i.RIGHT:
			_zone = Zone.GRID
		elif direction.y != 0:
			_zone = Zone.DROP if direction == Vector2i.DOWN else Zone.STAGING
	else:
		var size: Vector2i = _held.get_size() if _held else Vector2i.ONE
		var target: Vector2i = _cell + direction
		if not _held and _selected:
			# Sai do item inteiro, e não só do quadradinho atual.
			var area: Rect2i = _selected.get_rect()
			while area.has_point(target):
				target += direction
		if target.x < 0 and _mode == Mode.ORGANIZE:
			_zone = Zone.STAGING
		elif grid.clamp_cell(target, size) == target:
			_cell = target
			_center_held_on_cell()
	match _zone:
		Zone.STAGING:
			_pointer = _get_local_rect(staging_area).get_center()
		Zone.DROP:
			_pointer = _get_local_rect(drop_area).get_center()
	_update_selection()
	_play(move_sound)


func _update_selection() -> void:
	var previous: InventoryEntry = _selected
	_selected = _held if _held else _find_entry_at_cursor()
	if previous != _selected:
		if _slots.has(previous):
			_slots[previous].set_selected(false)
		if _selected:
			_slots[_selected].set_selected(true)
	staging_area.is_active = _zone == Zone.STAGING
	drop_area.is_active = _zone == Zone.DROP
	var shows_cursor: bool = _selected == null and _zone == Zone.GRID
	grid.cursor_cell = _cell if shows_cursor else -Vector2i.ONE
	_update_held_slot()
	_update_carried_ammo_slot()
	_update_info()


func _find_entry_at_cursor() -> InventoryEntry:
	match _zone:
		Zone.GRID:
			var found: Array[InventoryEntry] = item_inventory.get_entries_in(
				Rect2i(_cell, Vector2i.ONE)
			)
			# O lugar da munição que está na mão conta como vazio.
			if found.is_empty() or found[0] == _ammo_to_load:
				return null
			return found[0]
		Zone.STAGING:
			# O último deixado fica por cima.
			var staged: Array = _staged.keys()
			staged.reverse()
			for entry: InventoryEntry in staged:
				if _get_staged_rect(entry).has_point(_pointer):
					return entry
	return null


func _update_info() -> void:
	if _mode == Mode.LOAD:
		_update_load_info()
		return
	if _selected == null:
		item_name.text = EMPTY_TEXT if item_inventory.entries.is_empty() else ""
		message.text = ""
		return
	item_name.text = _selected.item.display_name
	if _selected.weapon and _selected.weapon == weapon_inventory.current_weapon:
		item_name.text += EQUIPPED_SUFFIX
	message.text = _selected.item.description


## Diz o que está na mão e o que fazer com ele ou, sobre uma arma compatível, o resultado.
func _update_load_info() -> void:
	item_name.text = "%s (%d)" % [_ammo_to_load.item.display_name, _ammo_to_load.amount]
	message.text = CHOOSE_WEAPON_TEXT
	if _selected and _accepts_ammo(_selected, _ammo_to_load):
		var weapon: Firearm = _selected.weapon
		var loaded: int = mini(weapon.magazine_ammo + _ammo_to_load.amount, weapon.data.magazine_size)
		if loaded == weapon.magazine_ammo:
			message.text = LOADED_TEXT
		else:
			message.text = LOAD_PREVIEW_TEXT % [weapon.magazine_ammo, loaded]


# --- Ações ---

## Clique, E ou Enter no lugar do seletor.
func _activate() -> void:
	if _held:
		_put_down_held()
	elif _mode == Mode.LOAD and _ammo_to_load.get_rect().has_point(_cell):
		# Devolvida ao lugar de onde saiu.
		_go_back()
	elif _selected == null:
		return
	elif _mode == Mode.ORGANIZE:
		_pick_up(_selected)
	elif _mode == Mode.LOAD:
		_load_weapon(_selected)
	else:
		_set_mode(Mode.MENU)
		var area: Rect2 = _slots[_selected].get_global_rect()
		item_menu.open(area, get_viewport().get_visible_rect(), _selected.item.is_usable())
		_play(move_sound)


func _on_option_chosen(option: ItemMenu.Option) -> void:
	var entry: InventoryEntry = _selected
	_set_mode(Mode.BROWSE)
	match option:
		ItemMenu.Option.USE:
			_use(entry)
		ItemMenu.Option.MOVE:
			_set_mode(Mode.ORGANIZE)
			_pick_up(entry)
		ItemMenu.Option.DROP:
			_drop(entry)


func _use(entry: InventoryEntry) -> void:
	if entry.item is AmmoItemData:
		_choose_weapon_for(entry)
	elif item_inventory.use(entry):
		_refresh()
		_play(use_sound)
	else:
		_deny(_get_denied_text(entry.item))


## Põe a munição na mão e espera o jogador escolher a arma. Pelo teclado, o seletor já vai para a
## primeira que a aceita.
func _choose_weapon_for(ammo: InventoryEntry) -> void:
	for entry: InventoryEntry in item_inventory.entries:
		if _accepts_ammo(entry, ammo):
			_set_mode(Mode.LOAD)
			_ammo_to_load = ammo
			if not _is_using_mouse:
				_cell = entry.cell
			_refresh()
			_play(move_sound)
			return
	_deny(NO_WEAPON_TEXT)


func _load_weapon(target: InventoryEntry) -> void:
	if not _accepts_ammo(target, _ammo_to_load):
		_deny(WRONG_WEAPON_TEXT)
	elif weapon_inventory.load_weapon(target.weapon, _ammo_to_load):
		_set_mode(Mode.BROWSE)
		_refresh()
		# Tocado aqui, e não pela arma, que está parada com o jogo em pausa.
		_play(target.weapon.reload_insert_sound)
	else:
		_deny(RELOADING_TEXT if target.weapon.is_reloading else LOADED_TEXT)


func _drop(entry: InventoryEntry) -> void:
	if not item_dropper.drop(entry):
		_deny(RELOADING_TEXT)
		return
	if entry == _held:
		_held = null
	_refresh()
	_play(move_sound)


func _pick_up(entry: InventoryEntry) -> void:
	if not entry.is_outside:
		_cell = entry.cell
	item_inventory.lift(entry)
	_staged.erase(entry)
	_held = entry
	_center_held_on_cell()
	_refresh()
	_play(move_sound)


func _put_down_held() -> void:
	match _zone:
		Zone.DROP:
			_drop(_held)
			return
		Zone.STAGING:
			_staged[_held] = _pointer
			_held = null
		Zone.GRID:
			var covered: Array[InventoryEntry] = _get_covered_entries()
			if covered.size() > 1:
				_deny(BLOCKED_TEXT)
				return
			if covered.size() == 1 and item_inventory.merge(_held, covered[0]):
				if _held.amount <= 0:
					_held = null
			else:
				_swap_held_with(covered[0] if covered.size() == 1 else null)
	_refresh()
	_play(move_sound)


## Põe o item da mão na grade. Quem ocupava o lugar vai para a mão.
func _swap_held_with(covered: InventoryEntry) -> void:
	if covered:
		item_inventory.lift(covered)
	item_inventory.place(_held, _cell)
	_held = covered
	if _held:
		_cell = grid.clamp_cell(_cell, _held.get_size())
		_center_held_on_cell()


## Alterna entre a posição normal e a girada.
func _rotate_held() -> void:
	if _held == null:
		return
	_held.is_rotated = not _held.is_rotated
	_cell = grid.snap(_held_center, _held.get_size())
	_update_held_slot()
	_play(move_sound)


func _center_held_on_cell() -> void:
	if _held:
		_held_center = grid.get_area(Rect2i(_cell, _held.get_size())).get_center()


## Devolve à grade o que estiver na mão e na área de apoio.
func _finish_organizing() -> bool:
	if _mode != Mode.ORGANIZE:
		return true
	# O item na mão vai para onde está sendo mostrado, se couber.
	if _held and _zone == Zone.GRID:
		item_inventory.place(_held, _cell)
	var all_returned: bool = item_inventory.return_outside_entries()
	if _held and not _held.is_outside:
		_held = null
	for entry: InventoryEntry in _staged.keys():
		if not entry.is_outside:
			_staged.erase(entry)
	if not all_returned:
		_refresh()
		_deny(OUTSIDE_TEXT)
	return all_returned


func _get_covered_entries() -> Array[InventoryEntry]:
	return item_inventory.get_entries_in(Rect2i(_cell, _held.get_size()))


func _get_denied_text(item: ItemData) -> String:
	if item is FoodItemData:
		return NOT_HUNGRY_TEXT
	return NOT_HURT_BUT_WEAK_TEXT if hunger_component.stage > 0 else NOT_HURT_TEXT


func _deny(text: String) -> void:
	message.text = text
	_play(denied_sound)


func _play(sound: AudioStream) -> void:
	audio.stream = sound
	audio.play()


# --- Exibição ---

func _refresh() -> void:
	clock_label.text = GameClock.get_display_text()
	# Sobre a vida normal, e não a máxima atual, para que a fraqueza da fome também apareça.
	heart_monitor.set_health_ratio(
		health_component.current_health / health_component.normal_max_health
	)
	hunger_label.text = HUNGER_TEXTS[hunger_component.stage]
	hunger_label.add_theme_color_override("font_color", HUNGER_COLORS[hunger_component.stage])
	_update_slots()
	_update_selection()


func _update_slots() -> void:
	for entry: InventoryEntry in _slots.keys():
		if not item_inventory.entries.has(entry):
			_slots[entry].queue_free()
			_slots.erase(entry)
	for entry: InventoryEntry in item_inventory.entries:
		if not _slots.has(entry):
			var slot: ItemSlot = ITEM_SLOT.instantiate() as ItemSlot
			slots_root.add_child(slot)
			slot.show_item(entry.item.icon_model, entry.item.icon_angle_degrees)
			_slots[entry] = slot
		_slots[entry].amount_label.text = _get_amount_text(entry)
		if entry != _held:
			_slots[entry].modulate = DIMMED_COLOR if _is_dimmed(entry) else Color.WHITE
			var area: Rect2 = (
				_get_staged_rect(entry) if entry.is_outside else grid.get_area(entry.get_rect())
			)
			_place_slot(entry, area)
	for entry: InventoryEntry in _staged:
		_slots[entry].move_to_front()


func _update_held_slot() -> void:
	if _held == null:
		return
	var area: Rect2 = grid.get_area(Rect2i(_cell, _held.get_size()))
	if _zone != Zone.GRID:
		area.position = _pointer - area.size * 0.5
	area.position += HELD_OFFSET
	var is_blocked: bool = _zone == Zone.GRID and _get_covered_entries().size() > 1
	_slots[_held].modulate = BLOCKED_COLOR if is_blocked else HELD_COLOR
	_slots[_held].move_to_front()
	_place_slot(_held, area)


## Pelo mouse, segue o cursor; pelo teclado, fica sobre o que está selecionado.
func _update_carried_ammo_slot() -> void:
	if _ammo_to_load == null:
		return
	var point: Vector2 = _pointer
	if not _is_using_mouse:
		var target: Rect2i = _selected.get_rect() if _selected else Rect2i(_cell, Vector2i.ONE)
		point = grid.get_area(target).get_center()
	var size: Vector2 = Vector2(_ammo_to_load.get_size()) * InventoryGrid.CELL_SIZE
	_slots[_ammo_to_load].move_to_front()
	_place_slot(_ammo_to_load, Rect2(point + CARRIED_AMMO_OFFSET, size))


func _place_slot(entry: InventoryEntry, area: Rect2) -> void:
	var slot: ItemSlot = _slots[entry]
	slot.position = area.position
	slot.size = area.size
	slot.fit(entry.item.grid_size, entry.is_rotated)


func _get_amount_text(entry: InventoryEntry) -> String:
	if entry.weapon:
		return "%d / %d" % [entry.weapon.magazine_ammo, entry.weapon.data.magazine_size]
	return str(entry.amount) if entry.item is AmmoItemData else ""


## Ao escolher a arma, só ficam acesas a munição na mão e as armas que a aceitam.
func _is_dimmed(entry: InventoryEntry) -> bool:
	if _mode != Mode.LOAD or entry == _ammo_to_load:
		return false
	return not _accepts_ammo(entry, _ammo_to_load)


func _accepts_ammo(entry: InventoryEntry, ammo: InventoryEntry) -> bool:
	return entry.weapon != null and entry.weapon.data.ammo == ammo.item


## Área de um item no apoio: centrada onde foi deixado, sem sair da área.
func _get_staged_rect(entry: InventoryEntry) -> Rect2:
	var bounds: Rect2 = _get_local_rect(staging_area)
	var size: Vector2 = Vector2(entry.get_size()) * InventoryGrid.CELL_SIZE
	var center: Vector2 = _staged.get(entry, bounds.get_center())
	var limit: Vector2 = (bounds.end - size).max(bounds.position)
	return Rect2((center - size * 0.5).clamp(bounds.position, limit), size)


## Área de um controle no espaço da grade.
func _get_local_rect(control: Control) -> Rect2:
	var area: Rect2 = control.get_global_rect()
	area.position -= grid.global_position
	return area
