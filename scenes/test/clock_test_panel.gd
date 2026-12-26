extends StaticBody3D
## Exclusivo de teste: mostra o dia e a hora e adianta o relógio em uma hora a cada uso.
## Adianta só o relógio: a fome não acompanha.

@onready var label: Label3D = $Label


func _process(_delta: float) -> void:
	label.text = GameClock.get_display_text()


func _on_interactable_interacted(_interactor: Node3D) -> void:
	GameClock.advance(GameClock.MINUTES_PER_HOUR)
