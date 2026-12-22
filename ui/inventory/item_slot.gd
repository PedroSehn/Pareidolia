class_name ItemSlot
extends PanelContainer
## Espaço da grade do inventário: mostra o modelo 3D do item como ícone e a quantidade.
## O modelo gira no próprio eixo enquanto o seletor está sobre ele.
## Sem show_item(), é um espaço vazio. Não conhece armas nem itens; quem escolhe o que
## mostrar é o InventoryScreen.

## Voltas por segundo do item selecionado.
const TURNS_PER_SECOND: float = 0.3
## Diâmetro da esfera em que qualquer modelo é encaixado, no espaço da câmera do ícone.
const MODEL_SIZE: float = 1.0

@export var normal_style: StyleBox
@export var selected_style: StyleBox

@onready var viewport: SubViewport = %Viewport
@onready var turntable: Node3D = %Turntable
@onready var amount_label: Label = %Amount

var item_name: String = ""
var description: String = ""

var _rest_angle: float = 0.0


func _ready() -> void:
	set_selected(false)


func _process(delta: float) -> void:
	turntable.rotate_y(TURNS_PER_SECOND * TAU * delta)


## front_angle_degrees: giro que deixa o lado mais reconhecível do modelo de frente.
func show_item(
	model_scene: PackedScene,
	front_angle_degrees: float,
	new_name: String,
	amount: String,
	new_description: String = ""
) -> void:
	item_name = new_name
	description = new_description
	amount_label.text = amount
	_rest_angle = deg_to_rad(front_angle_degrees)
	if model_scene:
		var model: Node3D = model_scene.instantiate() as Node3D
		turntable.add_child(model)
		_fit_model(model)
	set_selected(false)


func set_selected(is_selected: bool) -> void:
	add_theme_stylebox_override("panel", selected_style if is_selected else normal_style)
	turntable.rotation.y = _rest_angle
	set_process(is_selected)
	# Parado, o ícone só precisa ser desenhado uma vez.
	viewport.render_target_update_mode = (
		SubViewport.UPDATE_WHEN_VISIBLE if is_selected else SubViewport.UPDATE_ONCE
	)


## Os modelos vêm de pacotes com escalas e origens diferentes: centraliza e iguala o tamanho.
func _fit_model(model: Node3D) -> void:
	var to_turntable: Transform3D = turntable.global_transform.affine_inverse()
	var bounds := AABB()
	for node: Node in turntable.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node as MeshInstance3D
		if not mesh.visible:
			continue
		var mesh_bounds: AABB = to_turntable * mesh.global_transform * mesh.get_aabb()
		bounds = bounds.merge(mesh_bounds) if bounds.has_surface() else mesh_bounds
	if not bounds.has_surface():
		return
	var fit := Transform3D.IDENTITY.scaled(Vector3.ONE * MODEL_SIZE / bounds.size.length())
	model.transform = fit * Transform3D(Basis.IDENTITY, -bounds.get_center()) * model.transform
