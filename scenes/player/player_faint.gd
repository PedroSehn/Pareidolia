class_name PlayerFaint
extends CanvasLayer
## Desmaio de sono às 2h: os olhos piscam cada vez mais pesados e o protagonista cai no chão.
## Em casa, acorda mais tarde, com mais fome. Fora dela, morre.
##
## O jogo fica pausado durante a sequência; este nó roda assim mesmo. Anima só o CameraPivot
## (a queda) e as pálpebras.

const FAINT_HOUR: int = 2
const WAKE_HOUR: int = 10

## Altura e inclinação da cabeça de joelhos e, depois, deitada de lado no chão.
const KNEELING_HEIGHT: float = 0.95
const KNEELING_ROLL_DEGREES: float = -10.0
const LYING_HEIGHT: float = 0.2
const LYING_ROLL_DEGREES: float = -82.0
const LYING_PITCH_DEGREES: float = -4.0
## Quanto a cabeça quica ao bater no chão.
const IMPACT_BOUNCE: float = 0.05
## Quanto as mãos saem da visão, para baixo, ao perder os sentidos.
const HANDS_DROP: float = 0.7

@export var body: CharacterBody3D
@export var camera_pivot: Node3D
## O que o protagonista segura (arma e lanterna).
@export var held_items: Array[Node3D] = []
@export var health_component: HealthComponent
@export var hunger_component: HungerComponent
## Fome (0 a 100) acrescentada ao desmaiar em casa.
@export var faint_hunger: float = 25.0
## Tempo com a tela preta.
@export var black_duration: float = 2.0

@onready var eyelids: ColorRect = $Eyelids
@onready var day_label: Label = $Day

var _standing_height: float = 0.0
## Inclinação do olhar antes da queda, em graus.
var _standing_pitch: float = 0.0


func _ready() -> void:
	hide()
	_standing_height = camera_pivot.position.y
	GameClock.hour_changed.connect(_on_hour_changed)


func _on_hour_changed(hour: int) -> void:
	if hour == FAINT_HOUR and not health_component.is_dead:
		_faint()


func _faint() -> void:
	get_tree().paused = true
	_standing_pitch = camera_pivot.rotation_degrees.x
	day_label.text = ""
	_set_eyes_closed(0.0)
	show()

	var tween: Tween = create_tween()
	# Piscadas cada vez mais longas, com a cabeça pendendo.
	_blink(tween, 0.0, 0.0, 0.15, 0.05, 0.25)
	tween.tween_interval(0.5)
	_blink(tween, 0.0, 0.15, 0.25, 0.2, 0.45)
	tween.parallel().tween_property(camera_pivot, "rotation_degrees:z", 4.0, 0.45)
	tween.tween_interval(0.3)
	_blink(tween, 0.15, 0.35, 0.35, 0.45, 0.6)
	tween.parallel().tween_property(
		camera_pivot, "rotation_degrees", Vector3(_standing_pitch - 12.0, 0.0, -5.0), 0.6
	)
	# As pernas cedem.
	tween.tween_property(camera_pivot, "position:y", KNEELING_HEIGHT, 0.45) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(
		camera_pivot, "rotation_degrees:z", KNEELING_ROLL_DEGREES, 0.45
	)
	for item: Node3D in held_items:
		tween.parallel().tween_property(item, "position:y", -HANDS_DROP, 0.45).as_relative()
	# Tomba de lado até bater a cabeça.
	tween.tween_property(camera_pivot, "position:y", LYING_HEIGHT, 0.45) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(
		camera_pivot, "rotation_degrees",
		Vector3(LYING_PITCH_DEGREES, 0.0, LYING_ROLL_DEGREES), 0.45
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(camera_pivot, "position:y", LYING_HEIGHT + IMPACT_BOUNCE, 0.08)
	tween.tween_property(camera_pivot, "position:y", LYING_HEIGHT, 0.12)
	# Caído, ainda vê o chão por um instante.
	tween.tween_interval(0.5)
	tween.tween_method(_set_eyes_closed, 0.35, 1.0, 1.3)
	tween.tween_interval(0.6)
	tween.tween_callback(_end_faint)


func _end_faint() -> void:
	if HomeArea.has_body(body):
		_sleep_until_late()
	else:
		# Provisório: a criatura da madrugada, que o alcança aqui, ainda não existe.
		get_tree().paused = false
		health_component.kill()


func _sleep_until_late() -> void:
	GameClock.start_next_day(WAKE_HOUR)
	hunger_component.add_hunger(faint_hunger)
	day_label.text = "Dia %d" % GameClock.day

	var tween: Tween = create_tween()
	tween.tween_interval(black_duration)
	tween.tween_callback(day_label.set_text.bind(""))
	# Acorda onde caiu, pisca e se levanta.
	tween.tween_method(_set_eyes_closed, 1.0, 0.5, 0.9)
	_blink(tween, 0.5, 0.0, 0.2, 0.15, 0.5)
	tween.tween_interval(0.4)
	tween.tween_property(camera_pivot, "position:y", _standing_height, 1.6) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(
		camera_pivot, "rotation_degrees", Vector3(_standing_pitch, 0.0, 0.0), 1.6
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for item: Node3D in held_items:
		tween.parallel().tween_property(item, "position:y", HANDS_DROP, 0.6) \
				.as_relative().set_delay(1.0)
	tween.tween_callback(_wake_up)


func _wake_up() -> void:
	hide()
	get_tree().paused = false


## Acrescenta uma piscada. before e after: quanto os olhos estão fechados antes e depois dela.
func _blink(
	tween: Tween, before: float, after: float,
	close_time: float, closed_time: float, open_time: float
) -> void:
	tween.tween_method(_set_eyes_closed, before, 1.0, close_time)
	tween.tween_interval(closed_time)
	tween.tween_method(_set_eyes_closed, 1.0, after, open_time)


func _set_eyes_closed(amount: float) -> void:
	(eyelids.material as ShaderMaterial).set_shader_parameter("closed", amount)
