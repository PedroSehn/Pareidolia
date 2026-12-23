class_name ItemSlot
extends PanelContainer
## Item na grade do inventário: mostra o modelo 3D como ícone e a quantidade.
## O modelo gira no próprio eixo enquanto o seletor está sobre ele.
## Não conhece armas nem itens; quem escolhe o que mostrar e onde é o InventoryScreen.

## Voltas por segundo do item selecionado.
const TURNS_PER_SECOND: float = 0.3
## Parte do espaço que o modelo preenche.
const MODEL_FILL: float = 0.85

@export var normal_style: StyleBox
@export var selected_style: StyleBox

@onready var viewport: SubViewport = %Viewport
@onready var camera: Camera3D = %Camera3D
@onready var turntable: Node3D = %Turntable
@onready var amount_label: Label = %Amount

var _rest_angle: float = 0.0
## Tamanho do modelo visto de frente, antes de ajustado ao espaço.
var _model_size: Vector2 = Vector2.ONE
var _camera_rest_basis: Basis


func _ready() -> void:
	_camera_rest_basis = camera.basis
	set_selected(false)


func _process(delta: float) -> void:
	turntable.rotate_y(TURNS_PER_SECOND * TAU * delta)


## front_angle_degrees: giro que deixa o lado mais reconhecível do modelo de frente.
func show_item(model_scene: PackedScene, front_angle_degrees: float) -> void:
	_rest_angle = deg_to_rad(front_angle_degrees)
	turntable.basis = Basis(Vector3.UP, _rest_angle)
	var model: Node3D = model_scene.instantiate() as Node3D
	turntable.add_child(model)
	# Os modelos vêm de pacotes com origens diferentes: centraliza.
	var bounds: AABB = _get_bounds()
	model.global_position -= bounds.get_center()
	_model_size = Vector2(bounds.size.x, bounds.size.y)


## Ajusta o ícone ao espaço: base_cells é o tamanho do item sem girar.
## A câmera gira no lugar do modelo, que continua rodando no próprio eixo quando selecionado.
func fit(base_cells: Vector2i, is_rotated: bool) -> void:
	var roll: float = -PI / 2.0 if is_rotated else 0.0
	camera.basis = _camera_rest_basis * Basis(Vector3.BACK, roll)
	# A câmera enquadra 1 unidade na altura do espaço, qualquer que seja o tamanho dele.
	var cells_high: int = base_cells.x if is_rotated else base_cells.y
	var cell_scale: float = minf(base_cells.x / _model_size.x, base_cells.y / _model_size.y)
	turntable.scale = Vector3.ONE * MODEL_FILL * cell_scale / cells_high
	_redraw_once()


func set_selected(is_selected: bool) -> void:
	add_theme_stylebox_override("panel", selected_style if is_selected else normal_style)
	turntable.rotation.y = _rest_angle
	set_process(is_selected)
	if is_selected:
		viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	else:
		_redraw_once()


## Parado, o ícone só precisa ser desenhado uma vez.
func _redraw_once() -> void:
	if not is_processing():
		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _get_bounds() -> AABB:
	var bounds := AABB()
	for node: Node in turntable.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = node as MeshInstance3D
		if not mesh.visible:
			continue
		var mesh_bounds: AABB = mesh.global_transform * mesh.get_aabb()
		bounds = bounds.merge(mesh_bounds) if bounds.has_surface() else mesh_bounds
	return bounds
