class_name ItemData
extends Resource
## Dados comuns a tudo o que ocupa espaço no inventário. O mesmo recurso é usado pelo item no mundo e
## pelo inventário. O que é próprio de cada tipo fica em HealingItemData, FoodItemData,
## AmmoItemData e WeaponData.

@export var display_name: String = ""
@export_multiline var description: String = ""
## Modelo usado como ícone no inventário e o giro, em graus, que o deixa de frente.
@export var icon_model: PackedScene
@export var icon_angle_degrees: float = 0.0
## Quadradinhos ocupados na grade do inventário (largura, altura), sem girar.
@export var grid_size: Vector2i = Vector2i.ONE
## Cena do item no mundo, criada ao soltá-lo. É um caminho, e não a cena, porque a cena já usa
## este recurso.
@export_file("*.tscn") var pickup_scene_path: String = ""


## Se o jogador pode usá-lo pelo inventário.
func is_usable() -> bool:
	return false
