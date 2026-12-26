class_name Bed
extends StaticBody3D
## Cama do protagonista: a partir das 22h, dormir encerra o dia. A tela escurece, mostra o novo dia
## e volta com o jogo parado durante a transição.

const TOO_EARLY_LINES: Array[String] = ["Ainda é cedo para dormir."]

## Fome (0 a 100) acumulada durante a noite.
@export var night_hunger: float = 10.0
@export var fade_duration: float = 1.2
## Tempo com a tela preta, mostrando o novo dia.
@export var black_duration: float = 2.0

@onready var interactable: Interactable = $Interactable
@onready var sleep_screen: CanvasLayer = $SleepScreen
@onready var black: ColorRect = $SleepScreen/Black
@onready var day_label: Label = $SleepScreen/Black/Day


func _ready() -> void:
	sleep_screen.hide()
	interactable.interacted.connect(_on_interacted)


func _on_interacted(interactor: Node3D) -> void:
	if GameClock.can_sleep():
		_sleep(interactor)
		return
	var subtitles: Subtitles = Subtitles.find_on(interactor)
	if subtitles:
		subtitles.say(TOO_EARLY_LINES, self)


func _sleep(sleeper: Node3D) -> void:
	get_tree().paused = true
	day_label.text = ""
	black.modulate.a = 0.0
	sleep_screen.show()
	# Criado pela tela, que roda com o jogo pausado; a cama para junto com o jogo.
	var tween: Tween = sleep_screen.create_tween()
	tween.tween_property(black, "modulate:a", 1.0, fade_duration)
	tween.tween_callback(_pass_night.bind(sleeper))
	tween.tween_interval(black_duration)
	tween.tween_property(black, "modulate:a", 0.0, fade_duration)
	tween.tween_callback(_wake_up)


func _pass_night(sleeper: Node3D) -> void:
	GameClock.start_next_day()
	day_label.text = "Dia %d" % GameClock.day
	var hunger: HungerComponent = HungerComponent.find_on(sleeper)
	if hunger:
		hunger.add_hunger(night_hunger)


func _wake_up() -> void:
	sleep_screen.hide()
	get_tree().paused = false
