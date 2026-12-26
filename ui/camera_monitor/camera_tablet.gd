class_name CameraTablet
extends CanvasLayer
## Tablet das câmeras, que cobre a tela inteira: com ele erguido, o jogador não vê nada ao redor
## nem se move, mas continua ouvindo, e o jogo não para. Levar dano o derruba.
##
## Quem diz se ele pode ser usado é a guarita (set_user). Só a câmera escolhida é renderizada, e
## só com ele erguido.

signal raised_changed(is_raised: bool)

const LAMP_STILL := Color(0.08, 0.32, 0.12)
const LAMP_MOTION := Color(0.85, 0.08, 0.05)
const LAMP_NO_SIGNAL := Color(0.5, 0.34, 0.04)
const LAMP_OFF := Color(0.1, 0.03, 0.03)
const SELECTED_BORDER := Color(0.9, 0.95, 0.85)
const BLINK_INTERVAL_MSEC: int = 300
const BUTTON_SIZE := Vector2(170.0, 44.0)

## Tempo (s) para erguer ou baixar.
@export var slide_time: float = 0.22
## Intervalo (s) entre os quadros da imagem.
@export var frame_interval: float = 0.12
@export var burst_time: float = 0.3

@onready var _hint: Label = $Hint
@onready var _panel: Control = $Panel
@onready var _image: TextureRect = $Panel/Image
@onready var _image_material: ShaderMaterial = _image.material
@onready var _name_label: Label = $Panel/CameraName
@onready var _no_signal_label: Label = $Panel/NoSignal
@onready var _clock_label: Label = $Panel/Clock
@onready var _energy_label: Label = $Panel/Energy
@onready var _button_list: VBoxContainer = $Panel/Map/Cameras
@onready var _viewport: SubViewport = $Viewport
@onready var _viewport_camera: Camera3D = $Viewport/Camera3D

var is_raised: bool = false
var selected_index: int = 0

var _cameras: Array[SecurityCamera] = []
var _button_styles: Array[StyleBoxFlat] = []
## Quem está na guarita. Sem ninguém, o tablet não pode ser erguido.
var _user: PlayerController = null
var _was_mouse_captured: bool = false
var _frame_timer: float = 0.0
var _slide: Tween


func _ready() -> void:
	_panel.hide()
	_hint.hide()
	_image.texture = _viewport.get_texture()


## Do andar mais baixo ao mais alto: no mapa, o primeiro fica embaixo.
func set_cameras(cameras: Array[SecurityCamera]) -> void:
	_cameras = cameras
	for i: int in cameras.size():
		var button := Button.new()
		button.text = cameras[i].display_name
		button.custom_minimum_size = BUTTON_SIZE
		# Sem foco: a barra de espaço baixa o tablet, e não aperta o botão.
		button.focus_mode = Control.FOCUS_NONE
		var style := StyleBoxFlat.new()
		for state: StringName in [&"normal", &"hover", &"pressed"]:
			button.add_theme_stylebox_override(state, style)
		_button_styles.append(style)
		button.pressed.connect(select_camera.bind(i))
		_button_list.add_child(button)
		_button_list.move_child(button, 0)


func set_user(user: PlayerController) -> void:
	if user == null:
		lower()
	_user = user
	_hint.visible = _user != null


func show_time(text: String) -> void:
	_clock_label.text = text


func show_energy(percent: int) -> void:
	_energy_label.text = "ENERGIA %d%%" % percent


func select_camera(index: int) -> void:
	selected_index = index
	_frame_timer = 0.0
	_image_material.set_shader_parameter("burst", 1.0)
	create_tween().tween_property(_image_material, "shader_parameter/burst", 0.0, burst_time)


func raise() -> void:
	if is_raised or _user == null or get_tree().paused:
		return
	is_raised = true
	_was_mouse_captured = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_user.set_controls_enabled(false)
	_user.get_node("HealthComponent").damaged.connect(_on_user_damaged)
	_hint.hide()
	_panel.show()
	select_camera(selected_index)
	_start_slide(_panel.size.y, 0.0)
	raised_changed.emit(true)


func lower() -> void:
	if not is_raised:
		return
	is_raised = false
	if _was_mouse_captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_user.set_controls_enabled(true)
	_user.get_node("HealthComponent").damaged.disconnect(_on_user_damaged)
	_hint.show()
	_start_slide(_panel.position.y, _panel.size.y)
	_slide.tween_callback(_panel.hide)
	raised_changed.emit(false)


## _input, e não _unhandled_input: Espaço e Esc também são teclas da interface.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_tablet") and _user and not get_tree().paused:
		if is_raised:
			lower()
		else:
			raise()
		get_viewport().set_input_as_handled()
	elif is_raised and event.is_action_pressed("ui_cancel"):
		lower()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not is_raised or _cameras.is_empty():
		return
	var camera: SecurityCamera = _cameras[selected_index]
	_name_label.text = "CÂMERA - %s" % camera.display_name
	_no_signal_label.visible = not camera.is_working
	_image_material.set_shader_parameter("has_signal", camera.is_working)
	_update_buttons()
	_frame_timer -= delta
	if _frame_timer <= 0.0 and camera.is_working:
		_frame_timer = frame_interval
		_viewport_camera.global_transform = camera.view_point.global_transform
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func _update_buttons() -> void:
	var is_blink_lit: bool = (Time.get_ticks_msec() / BLINK_INTERVAL_MSEC) % 2 == 0
	for i: int in _cameras.size():
		var color: Color = LAMP_STILL
		if not _cameras[i].is_working:
			color = LAMP_NO_SIGNAL
		elif _cameras[i].has_motion:
			color = LAMP_MOTION if is_blink_lit else LAMP_OFF
		_button_styles[i].bg_color = color
		_button_styles[i].border_color = SELECTED_BORDER
		_button_styles[i].set_border_width_all(3 if i == selected_index else 0)


func _start_slide(from: float, to: float) -> void:
	if _slide:
		_slide.kill()
	_panel.position.y = from
	_slide = create_tween()
	_slide.tween_property(_panel, "position:y", to, slide_time).set_trans(Tween.TRANS_QUAD)


func _on_user_damaged(_amount: float, _direction: Vector3) -> void:
	lower()
