class_name SurfaceData
extends Resource
## Como uma superfície (madeira, concreto...) soa ao ser pisada e reage a um tiro.
##
## É ligada ao chão pelo metadado "surface", procurado nesta ordem:
## 1. no colisor: exceções, como uma escada, que soa diferente do material dela;
## 2. no material do colisor: o caso comum. Todo chão com aquele material já soa certo.

const META_KEY: StringName = &"surface"

## Som de um passo. Um AudioStreamRandomizer varia as amostras.
@export var footsteps: AudioStream
## Compensa a diferença de volume entre as gravações.
@export var footstep_volume_db: float = 0.0
## Cena BulletImpact criada quando um tiro atinge a superfície. Vazio = impacto padrão (concreto).
@export var bullet_impact: PackedScene


## Superfície do colisor, ou null se nada foi definido.
static func find(collider: Object) -> SurfaceData:
	if collider.has_meta(META_KEY):
		return collider.get_meta(META_KEY) as SurfaceData
	var material: Material = ColliderMaterial.find(collider)
	if material and material.has_meta(META_KEY):
		return material.get_meta(META_KEY) as SurfaceData
	return null
