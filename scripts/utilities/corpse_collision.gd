class_name CorpseCollision
## Desliga a colisão de uma criatura morta.
##
## - O corpo sai de todas as camadas: deixa de bloquear o jogador, outras criaturas,
##   tiros e raios de interação.
## - A máscara fica só com o cenário: o cadáver continua apoiado no chão (o script da
##   criatura ainda aplica gravidade), mas não colide com o jogador nem com criaturas.
##   Sem isso, o próprio cadáver se afastava ao ser sobreposto, como se fosse empurrado.
## - Todas as Area3D da criatura (hitboxes, detecção e outros gatilhos) deixam de
##   detectar e de ser detectadas.

## Camada de física 1 ("world"): cenário estático.
const WORLD_LAYER: int = 1


static func disable(body: CollisionObject3D) -> void:
	# Deferido: a morte costuma acontecer durante uma consulta de física (o tiro).
	body.set_deferred("collision_layer", 0)
	body.set_deferred("collision_mask", WORLD_LAYER)
	for node: Node in body.find_children("*", "Area3D", true, false):
		node.set_deferred("monitoring", false)
		node.set_deferred("monitorable", false)
		node.set_deferred("collision_layer", 0)
