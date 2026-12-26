class_name GuardBooth
extends Node3D
## Painel da guarita: mostra as câmeras e envia comandos à porta e à luz. O comportamento de cada
## uma pertence a ela mesma. Só a câmera escolhida é renderizada, e só com o jogador na guarita.

const LAMP_STILL := Color(0.1, 0.55, 0.15)
const LAMP_MOTION := Color(1.0, 0.08, 0.05)
const LAMP_NO_SIGNAL := Color(0.75, 0.5, 0.05)
const LAMP_ON := Color(0.95, 0.85, 0.35)
const DOOR_CONSUMER: StringName = &"door"
const LIGHT_CONSUMER: StringName = &"light"

## Uma por botão do painel, na mesma ordem.
@export var cameras: Array[SecurityCamera] = []
@export var door: ApartmentDoor
@export var light: RemoteLight
## Energia gasta por segundo com cada controle ligado.
@export var door_drain: float = 1.5
@export var light_drain: float = 0.8
## Intervalo (s) entre os quadros da imagem.
@export var frame_interval: float = 0.12

@onready var power: BoothPower = $BoothPower
@onready var _viewport: SubViewport = $MonitorViewport
@onready var _viewport_camera: Camera3D = $MonitorViewport/Camera3D
@onready var _screen_material: ShaderMaterial = ($Monitor/Screen as MeshInstance3D).mesh.surface_get_material(0)
@onready var _camera_label: Label3D = $Monitor/CameraLabel
@onready var _clock_label: Label3D = $Monitor/ClockLabel
@onready var _energy_label: Label3D = $Controls/EnergyLabel
@onready var _camera_buttons: Array[PanelButton] = [$CameraButtons/Button1, $CameraButtons/Button2, $CameraButtons/Button3]
@onready var _door_button: PanelButton = $Controls/DoorButton
@onready var _light_button: PanelButton = $Controls/LightButton
@onready var _alert_audio: AudioStreamPlayer3D = $Monitor/AlertAudio

var selected_index: int = 0
var is_player_inside: bool = false
var _frame_timer: float = 0.0


func _ready() -> void:
	_screen_material.set_shader_parameter("image", _viewport.get_texture())
	for i: int in cameras.size():
		_camera_buttons[i].pressed.connect(select_camera.bind(i))
		cameras[i].motion_changed.connect(_on_camera_motion_changed)
		cameras[i].working_changed.connect(_on_camera_working_changed)
	_door_button.pressed.connect(_toggle_door)
	_light_button.pressed.connect(_toggle_light)
	power.depleted.connect(_on_power_depleted)
	($InsideArea as Area3D).body_entered.connect(_on_player_presence_changed.bind(true))
	($InsideArea as Area3D).body_exited.connect(_on_player_presence_changed.bind(false))
	# As câmeras podem ficar prontas depois da guarita.
	_refresh.call_deferred()
	_update_control_lamps()


func _process(delta: float) -> void:
	_energy_label.text = "ENERGIA\n%d%%" % ceili(power.energy / power.max_energy * 100.0)
	_frame_timer -= delta
	if _frame_timer <= 0.0 and is_player_inside and _has_signal():
		_frame_timer = frame_interval
		_viewport_camera.global_transform = cameras[selected_index].view_point.global_transform
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


func show_time(text: String) -> void:
	_clock_label.text = text


func select_camera(index: int) -> void:
	selected_index = index
	_frame_timer = 0.0
	_refresh()


func _has_signal() -> bool:
	return selected_index < cameras.size() and cameras[selected_index].is_working


func _refresh() -> void:
	for i: int in cameras.size():
		if not cameras[i].is_working:
			_camera_buttons[i].set_lamp(LAMP_NO_SIGNAL)
		elif cameras[i].has_motion:
			_camera_buttons[i].set_lamp(LAMP_MOTION, true)
		else:
			_camera_buttons[i].set_lamp(LAMP_STILL)
	_screen_material.set_shader_parameter("has_signal", _has_signal())
	if selected_index < cameras.size():
		var suffix: String = "" if _has_signal() else " - SEM SINAL"
		_camera_label.text = cameras[selected_index].display_name + suffix


func _on_camera_motion_changed(has_motion: bool) -> void:
	if has_motion:
		_alert_audio.play()
	_refresh()


func _on_camera_working_changed(_is_working: bool) -> void:
	_refresh()


func _on_player_presence_changed(_body: Node3D, is_inside: bool) -> void:
	is_player_inside = is_inside


func _toggle_door() -> void:
	var locked: bool = not door.is_remote_locked
	if power.set_consumer(DOOR_CONSUMER, locked, door_drain):
		door.set_remote_lock(locked)
	_update_control_lamps()


func _toggle_light() -> void:
	var turned_on: bool = not light.is_on
	if power.set_consumer(LIGHT_CONSUMER, turned_on, light_drain):
		light.set_on(turned_on)
	_update_control_lamps()


func _on_power_depleted() -> void:
	door.set_remote_lock(false)
	light.set_on(false)
	_update_control_lamps()


func _update_control_lamps() -> void:
	_door_button.set_lamp(LAMP_ON if door and door.is_remote_locked else Color.BLACK)
	_light_button.set_lamp(LAMP_ON if light and light.is_on else Color.BLACK)
