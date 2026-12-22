class_name BulletImpact
extends Node3D
## Impacto de um tiro no cenário: clarão curto, poeira, lascas, faíscas, som e a marca.
##
## O nó aponta com -Z para fora da superfície. Os efeitos (nó Effects) somem ao terminar;
## a marca (Mark) fica na cena até o limite MAX_IMPACTS.
##
## bullet_impact.tscn é o concreto, usado como padrão. As outras superfícies são cenas
## herdadas dele, ligadas em SurfaceData.bullet_impact. Um efeito invisível na cena é ignorado.

const GROUP: StringName = &"bullet_impacts"
## Limite de marcas em toda a cena; as mais antigas são removidas.
const MAX_IMPACTS: int = 60
const FLASH_DURATION: float = 0.05
## O som sai um pouco depois do disparo, que o encobriria.
const SOUND_DELAY: float = 0.06
## Tempo até remover os efeitos; cobre a partícula e o som mais longos.
const EFFECTS_LIFETIME: float = 2.0
const MARK_SCALE_MIN: float = 0.85
const MARK_SCALE_MAX: float = 1.2
## Afastamento da superfície, contra z-fighting; varia para marcas sobrepostas.
const MARK_OFFSET_MIN: float = 0.003
const MARK_OFFSET_MAX: float = 0.008

@onready var mark: MeshInstance3D = $Mark
@onready var effects: Node3D = $Effects
@onready var flash: Node3D = $Effects/Flash
@onready var flash_sprite: MeshInstance3D = $Effects/Flash/Sprite
@onready var sound: AudioStreamPlayer3D = $Effects/Sound


## Cria o impacto na cena atual, no ponto e na normal atingidos.
static func spawn(scene: PackedScene, tree: SceneTree, hit_position: Vector3, normal: Vector3) -> void:
	var impact: Node3D = scene.instantiate()
	var up: Vector3 = Vector3.UP if absf(normal.y) < 0.99 else Vector3.FORWARD
	# Posicionado antes de entrar na cena: as partículas são emitidas já no _ready.
	impact.transform = Transform3D(Basis.looking_at(normal, up), hit_position)
	tree.current_scene.add_child(impact)


func _ready() -> void:
	add_to_group(GROUP)
	_remove_oldest_impacts()

	mark.position.z = -randf_range(MARK_OFFSET_MIN, MARK_OFFSET_MAX)
	mark.rotate_object_local(Vector3.BACK, randf() * TAU)
	mark.scale = Vector3.ONE * randf_range(MARK_SCALE_MIN, MARK_SCALE_MAX)
	flash_sprite.scale = Vector3.ONE * randf_range(0.8, 1.3)

	for effect: Node in effects.get_children():
		if effect is CPUParticles3D and (effect as CPUParticles3D).visible:
			(effect as CPUParticles3D).emitting = true

	var tween: Tween = create_tween()
	tween.tween_interval(FLASH_DURATION)
	tween.tween_callback(flash.hide)
	tween.tween_interval(SOUND_DELAY - FLASH_DURATION)
	tween.tween_callback(sound.play)
	tween.tween_interval(EFFECTS_LIFETIME)
	tween.tween_callback(effects.queue_free)


func _remove_oldest_impacts() -> void:
	# Os nós do grupo vêm na ordem da cena: os mais antigos primeiro.
	var impacts: Array[Node] = get_tree().get_nodes_in_group(GROUP)
	for i: int in impacts.size() - MAX_IMPACTS:
		impacts[i].queue_free()
