class_name InventoryGrid
extends Control
## Desenha os quadradinhos do inventário e converte entre eles e posições na tela.
## Não conhece os itens; quem os posiciona é o InventoryScreen.

const GRID_SIZE: Vector2i = Vector2i(ItemInventory.COLUMNS, ItemInventory.ROWS)
## Lado de um quadradinho, em unidades da interface.
const CELL_SIZE: float = 72.0
const CELL_COLOR: Color = Color(0.05, 0.06, 0.065)
const LINE_COLOR: Color = Color(0.2, 0.22, 0.22)
const CURSOR_COLOR: Color = Color(0.85, 0.78, 0.45)
const LINE_WIDTH: float = 2.0

## Quadradinho vazio marcado pelo seletor. Fora da grade = nenhum.
var cursor_cell: Vector2i = -Vector2i.ONE:
	set(value):
		cursor_cell = value
		queue_redraw()


func _ready() -> void:
	custom_minimum_size = Vector2(GRID_SIZE) * CELL_SIZE


func _draw() -> void:
	for row: int in GRID_SIZE.y:
		for column: int in GRID_SIZE.x:
			var cell: Rect2 = get_area(Rect2i(column, row, 1, 1))
			draw_rect(cell, CELL_COLOR)
			draw_rect(cell, LINE_COLOR, false, LINE_WIDTH)
	if contains(cursor_cell):
		draw_rect(get_area(Rect2i(cursor_cell, Vector2i.ONE)), CURSOR_COLOR, false, LINE_WIDTH)


## Área, no espaço deste nó, ocupada por um conjunto de quadradinhos.
func get_area(cells: Rect2i) -> Rect2:
	return Rect2(Vector2(cells.position) * CELL_SIZE, Vector2(cells.size) * CELL_SIZE)


func get_cell_at(point: Vector2) -> Vector2i:
	return Vector2i((point / CELL_SIZE).floor())


func contains(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, GRID_SIZE).has_point(cell)


## Lugar dentro da grade que deixa um item de tamanho cells centralizado no ponto.
func snap(point: Vector2, cells: Vector2i) -> Vector2i:
	return clamp_cell(Vector2i((point / CELL_SIZE - Vector2(cells) * 0.5).round()), cells)


func clamp_cell(cell: Vector2i, cells: Vector2i) -> Vector2i:
	return cell.clamp(Vector2i.ZERO, GRID_SIZE - cells)
