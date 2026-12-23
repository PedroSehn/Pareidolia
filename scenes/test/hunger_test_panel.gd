extends StaticBody3D
## Exclusivo de teste: mostra fome e vida em números e aumenta a fome a cada uso, sem esperar o tempo.

const HUNGER_STEP: float = 20.0

@export var hunger_component: HungerComponent
@export var health_component: HealthComponent

@onready var label: Label3D = $Label


func _process(_delta: float) -> void:
	label.text = "Fome %.1f / 100\nVida %.1f / %.1f" % [
		hunger_component.level, health_component.current_health, health_component.max_health
	]


func _on_interactable_interacted(_interactor: Node3D) -> void:
	hunger_component.add_hunger(HUNGER_STEP)
