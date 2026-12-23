class_name HUD
extends CanvasLayer
## Mira, indicação de interação, munição, área de disparo e fome. Apenas exibe estados; não controla nenhum sistema.
## Cada referência exportada é opcional: sem ela, o elemento correspondente fica oculto.

const INTERACT_KEY_HINT: String = "[E]"
const RELOADING_TEXT: String = "RECARREGANDO..."

@export var interaction_ray: InteractionRay
## Fonte da arma equipada. Sem ela, munição e área de disparo ficam ocultas.
@export var weapon_inventory: WeaponInventory
@export var hunger_component: HungerComponent
## Indicador provisório para testes; a ansiedade deverá ser percebida por efeitos, não por uma barra.
@export var anxiety_component: AnxietyComponent

## Ponto central, usado apenas quando não há arma.
@onready var crosshair: Control = $Crosshair
@onready var spread_reticle: SpreadReticle = $SpreadReticle
@onready var interaction_prompt: Label = $InteractionPrompt
@onready var ammo_label: Label = $AmmoLabel
@onready var hunger_meter: Control = $HungerMeter
@onready var hunger_fill: ColorRect = $HungerMeter/Background/Fill
@onready var anxiety_meter: Control = $AnxietyMeter
@onready var anxiety_fill: ColorRect = $AnxietyMeter/Background/Fill

## Arma equipada no momento (pode ser null antes de o jogador ter uma).
var weapon: Firearm = null


func _ready() -> void:
	interaction_prompt.hide()
	if interaction_ray:
		interaction_ray.target_changed.connect(_on_interaction_target_changed)

	if weapon_inventory:
		weapon_inventory.weapon_changed.connect(_on_weapon_changed)
		# O inventário fica pronto antes do HUD; lemos a arma inicial diretamente.
		_on_weapon_changed(weapon_inventory.current_weapon)
	else:
		_on_weapon_changed(null)

	hunger_meter.visible = hunger_component != null
	anxiety_meter.visible = anxiety_component != null
	if anxiety_component:
		anxiety_component.anxiety_changed.connect(_on_anxiety_changed)
		_on_anxiety_changed(anxiety_component.level)


func _process(_delta: float) -> void:
	# A área de disparo e o FOV mudam continuamente; o círculo é atualizado a cada quadro.
	if weapon and spread_reticle.visible:
		var camera: Camera3D = get_viewport().get_camera_3d()
		if camera:
			spread_reticle.set_spread(weapon.current_spread_degrees, camera.fov)
	if hunger_component:
		hunger_fill.anchor_right = hunger_component.level / HungerComponent.MAX_LEVEL
		hunger_fill.color = InventoryScreen.HUNGER_COLORS[hunger_component.stage]


func _on_interaction_target_changed(target: Interactable) -> void:
	if target:
		interaction_prompt.text = "%s %s" % [INTERACT_KEY_HINT, target.prompt_text]
		interaction_prompt.show()
	else:
		interaction_prompt.hide()


func _on_weapon_changed(new_weapon: Firearm) -> void:
	if weapon:
		weapon.ammo_changed.disconnect(_on_weapon_ammo_changed)
		weapon.reload_started.disconnect(_on_weapon_reload_started)
		weapon.aim_changed.disconnect(_on_weapon_aim_changed)
	weapon = new_weapon
	ammo_label.visible = weapon != null
	crosshair.visible = weapon == null
	spread_reticle.visible = weapon != null
	if weapon:
		weapon.ammo_changed.connect(_on_weapon_ammo_changed)
		weapon.reload_started.connect(_on_weapon_reload_started)
		weapon.aim_changed.connect(_on_weapon_aim_changed)
		_on_weapon_ammo_changed(weapon.magazine_ammo, weapon.reserve_ammo)


func _on_weapon_ammo_changed(magazine_ammo: int, reserve_ammo: int) -> void:
	ammo_label.text = "%d / %d" % [magazine_ammo, reserve_ammo]


func _on_weapon_reload_started() -> void:
	ammo_label.text = RELOADING_TEXT


## Mirando, a mira de ferro substitui o círculo da área de disparo.
func _on_weapon_aim_changed(is_aiming: bool, _aim_fov: float) -> void:
	spread_reticle.visible = not is_aiming


func _on_anxiety_changed(level: float) -> void:
	anxiety_fill.anchor_right = level
