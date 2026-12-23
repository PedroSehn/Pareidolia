class_name InventoryEntry
extends RefCounted
## Um item carregado e o lugar dele na grade do ItemInventory.

var item: ItemData
## Balas, se for munição; 1 nos demais.
var amount: int = 1
## Só nas armas: a arma instanciada no jogador.
var weapon: Firearm = null
## Quadradinho do canto superior esquerdo.
var cell: Vector2i = Vector2i.ZERO
## Deitado: girado 90 graus em relação à posição normal.
var is_rotated: bool = false
## Fora da grade enquanto o jogador organiza: na mão ou na área de apoio. Continua carregado.
var is_outside: bool = true


## Quadradinhos ocupados (largura, altura), já com o giro.
func get_size() -> Vector2i:
	return Vector2i(item.grid_size.y, item.grid_size.x) if is_rotated else item.grid_size


func get_rect() -> Rect2i:
	return Rect2i(cell, get_size())
