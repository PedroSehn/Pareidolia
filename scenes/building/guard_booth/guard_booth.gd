class_name GuardBooth
extends Node3D
## Guarita: entrega as câmeras ao tablet e envia comandos à porta e à luz. O comportamento de
## cada uma pertence a ela mesma. Os controles ficam na parede: não dá para usá-los com o tablet
## erguido.

const LAMP_ON := Color(0.95, 0.85, 0.35)
const DOOR_CONSUMER: StringName = &"door"
const LIGHT_CONSUMER: StringName = &"light"

## Uma por corredor, do 1º andar ao último.
@export var cameras: Array[SecurityCamera] = []
@export var door: ApartmentDoor
@export var light: RemoteLight
## Energia gasta por segundo com cada controle ligado.
@export var door_drain: float = 1.5
@export var light_drain: float = 0.8

@onready var power: BoothPower = $BoothPower
@onready var tablet: CameraTablet = $CameraTablet
@onready var _tablet_prop: Node3D = $TabletProp
@onready var _clock_label: Label3D = $ClockLabel
@onready var _energy_label: Label3D = $Controls/EnergyLabel
@onready var _door_button: PanelButton = $Controls/DoorButton
@onready var _light_button: PanelButton = $Controls/LightButton
@onready var _alert_audio: AudioStreamPlayer3D = $AlertAudio


func _ready() -> void:
	tablet.set_cameras(cameras)
	tablet.raised_changed.connect(_on_tablet_raised_changed)
	for camera: SecurityCamera in cameras:
		camera.motion_changed.connect(_on_camera_motion_changed)
	_door_button.pressed.connect(_toggle_door)
	_light_button.pressed.connect(_toggle_light)
	power.depleted.connect(_on_power_depleted)
	($InsideArea as Area3D).body_entered.connect(_on_body_entered)
	($InsideArea as Area3D).body_exited.connect(_on_body_exited)
	_update_control_lamps()


func _process(_delta: float) -> void:
	var percent: int = ceili(power.energy / power.max_energy * 100.0)
	_energy_label.text = "ENERGIA\n%d%%" % percent
	tablet.show_energy(percent)


func show_time(text: String) -> void:
	_clock_label.text = text
	tablet.show_time(text)


func _on_body_entered(body: Node3D) -> void:
	if body is PlayerController:
		tablet.set_user(body as PlayerController)


func _on_body_exited(body: Node3D) -> void:
	if body is PlayerController:
		tablet.set_user(null)


func _on_tablet_raised_changed(is_raised: bool) -> void:
	_tablet_prop.visible = not is_raised


func _on_camera_motion_changed(has_motion: bool) -> void:
	if has_motion:
		_alert_audio.play()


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
