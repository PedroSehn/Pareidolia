class_name Hitbox
extends Area3D
## Região do corpo de uma criatura que pode ser atingida.
## Determina o resultado do impacto (multiplicador de dano, morte instantânea) e o repassa
## ao HealthComponent. Reações específicas (recuo, atordoamento, animação) ficam a cargo da
## criatura, que escuta hit_received.

signal hit_received(hitbox: Hitbox, damage: float, hit_position: Vector3, hit_normal: Vector3)

@export var health_component: HealthComponent
## Multiplicador aplicado ao dano base da arma. 0 = o impacto não causa dano.
@export var damage_multiplier: float = 1.0
## Um acerto aqui mata, independente da vida restante.
@export var instant_kill: bool = false
## Efeito criado no ponto do impacto quando um acerto nesta região mata (ex.: jorro de
## sangue num ponto vital). Aponta na direção da normal do impacto e acompanha a hitbox.
@export var lethal_hit_effect: PackedScene
## O mesmo, para acertos que causam dano e não matam. Num acerto fatal, só é usado se não
## houver lethal_hit_effect.
@export var hit_effect: PackedScene


func _ready() -> void:
	# A hitbox só precisa ser encontrada por raios; não detecta nada.
	monitoring = false


func receive_hit(base_damage: float, hit_position: Vector3, hit_normal: Vector3) -> void:
	var damage: float = base_damage * damage_multiplier
	if health_component:
		var was_alive: bool = not health_component.is_dead
		if instant_kill:
			health_component.kill()
		else:
			health_component.apply_damage(damage)
		if was_alive and health_component.is_dead and lethal_hit_effect:
			_spawn_effect(lethal_hit_effect, hit_position, hit_normal)
		elif was_alive and hit_effect and damage > 0.0:
			_spawn_effect(hit_effect, hit_position, hit_normal)
	hit_received.emit(self, damage, hit_position, hit_normal)


func _spawn_effect(effect_scene: PackedScene, hit_position: Vector3, hit_normal: Vector3) -> void:
	var effect: Node3D = effect_scene.instantiate()
	# Fica na cena, e não na hitbox, para não herdar a escala do modelo da criatura.
	if "anchor" in effect:
		effect.set("anchor", self)
	get_tree().current_scene.add_child(effect)
	var up: Vector3 = Vector3.UP if absf(hit_normal.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	effect.global_transform = Transform3D(Basis.looking_at(hit_normal, up), hit_position)
