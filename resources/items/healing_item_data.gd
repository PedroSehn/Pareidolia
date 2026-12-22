class_name HealingItemData
extends Resource
## Dados de um item de cura. O mesmo recurso é usado pelo item no mundo e pelo inventário.

@export var display_name: String = ""
@export_multiline var description: String = ""
## Vida recuperada ao usar. O jogador tem 100.
@export var heal_amount: float = 35.0
## Modelo usado como ícone no inventário e o giro, em graus, que o deixa de frente.
@export var icon_model: PackedScene
@export var icon_angle_degrees: float = 0.0
