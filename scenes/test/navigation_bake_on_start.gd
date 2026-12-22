extends NavigationRegion3D
## Exclusivo de teste: gera a malha de navegação ao iniciar, a partir da geometria CSG da
## cena (a ferramenta de geração do editor não aceita CSG). Num nível real, a malha é
## gerada no editor e salva com a cena.


func _ready() -> void:
	# A geometria CSG só é construída depois do primeiro quadro.
	await get_tree().process_frame
	bake_navigation_mesh(false)
