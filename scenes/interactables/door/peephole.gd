class_name Peephole
extends StaticBody3D
## Olho mágico de uma porta: mostra, em tela cheia, o que há do outro lado.
##
## Deve ser filho do painel da porta, com a origem no meio da espessura dele: -Z é o lado de quem
## espia, e a câmera fica do outro lado. O jogo continua rodando, e o jogador fica parado. Qualquer
## tecla ou clique sai, assim como a pausa (inventário, desmaio).
##
## A imagem vem de um SubViewport, que só é desenhado durante o uso. A câmera do jogador continua
## sendo a principal: quem se orienta por ela (criaturas, sons, efeitos) não percebe a espiada.

## Tempo (s) até a imagem aparecer por inteiro.
const OPEN_DURATION: float = 0.3

@onready var interactable: Interactable = $Interactable
@onready var viewport: SubViewport = $View
@onready var camera: Camera3D = $View/Camera3D
@onready var outer_point: Marker3D = $OuterPoint
@onready var screen: CanvasLayer = $Screen
@onready var lens: ColorRect = $Screen/Lens

var _viewer: Node3D
var _lens_material: ShaderMaterial
var _tween: Tween


func _ready() -> void:
	_lens_material = lens.material as ShaderMaterial
	_lens_material.set_shader_parameter("view", viewport.get_texture())
	interactable.interacted.connect(_start_looking)
	screen.hide()
	set_process(false)
	set_process_input(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED and _viewer:
		_stop_looking()


## O SubViewport não herda a posição da porta, que pode estar se movendo.
func _process(_delta: float) -> void:
	camera.global_transform = outer_point.global_transform


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
	elif (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed() and not event.is_echo():
		_stop_looking()
		get_viewport().set_input_as_handled()


func _start_looking(viewer: Node3D) -> void:
	_viewer = viewer
	_viewer.set_physics_process(false)
	if _viewer is CharacterBody3D:
		(_viewer as CharacterBody3D).velocity = Vector3.ZERO
	camera.global_transform = outer_point.global_transform
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	set_process(true)
	set_process_input(true)
	screen.show()
	_set_opening(0.0)
	_tween = create_tween()
	_tween.tween_method(_set_opening, 0.0, 1.0, OPEN_DURATION)


func _stop_looking() -> void:
	_tween.kill()
	screen.hide()
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	set_process(false)
	set_process_input(false)
	_viewer.set_physics_process(true)
	_viewer = null


func _set_opening(amount: float) -> void:
	_lens_material.set_shader_parameter("opening", amount)
