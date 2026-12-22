class_name Hitbox
extends Area3D
## Região do corpo de uma criatura que pode ser atingida.
## Determina o resultado do impacto (multiplicador de dano, morte instantânea) e o repassa
## ao HealthComponent. Reações específicas (recuo, atordoamento, animação) ficam a cargo da
## criatura, que escuta hit_received.

signal hit_received(hitbox: Hitbox, damage: float, hit_position: Vector3, hit_normal: Vector3)

## Tiro à queima-roupa numa região crítica: multiplica o dano e, se matar, o sangue.
const POINT_BLANK_DAMAGE_MULTIPLIER: float = 2.0
const POINT_BLANK_BLOOD_MULTIPLIER: float = 2.0

@export var health_component: HealthComponent
## Multiplicador aplicado ao dano base da arma. 0 = o impacto não causa dano.
@export var damage_multiplier: float = 1.0
## Um acerto aqui mata, independente da vida restante.
@export var instant_kill: bool = false
## Ponto vital (ex.: cabeça, íris): recebe o bônus de tiro à queima-roupa.
@export var is_critical: bool = false
## Efeito criado no ponto do impacto quando um acerto nesta região mata (ex.: jorro de
## sangue num ponto vital). Aponta na direção da normal do impacto e acompanha a hitbox.
@export var lethal_hit_effect: PackedScene
## O mesmo, para acertos que causam dano e não matam. Num acerto fatal, só é usado se não
## houver lethal_hit_effect.
@export var hit_effect: PackedScene


func _ready() -> void:
	# A hitbox só precisa ser encontrada por raios; não detecta nada.
	monitoring = false


## Devolve true se foi um acerto crítico fatal, para quem atirou dar o retorno ao jogador.
## is_point_blank: quem atira decide, pela distância (ver WeaponData.point_blank_distance).
func receive_hit(
	base_damage: float, hit_position: Vector3, hit_normal: Vector3, is_point_blank: bool = false
) -> bool:
	var damage: float = base_damage * damage_multiplier
	var has_bonus: bool = is_point_blank and is_critical
	if has_bonus:
		damage *= POINT_BLANK_DAMAGE_MULTIPLIER
	var is_fatal: bool = false
	if health_component:
		var was_alive: bool = not health_component.is_dead
		if instant_kill:
			health_component.kill()
		else:
			health_component.apply_damage(damage)
		is_fatal = was_alive and health_component.is_dead
		if is_fatal and lethal_hit_effect:
			var blood: float = POINT_BLANK_BLOOD_MULTIPLIER if has_bonus else 1.0
			_spawn_effect(lethal_hit_effect, hit_position, hit_normal, blood)
		elif was_alive and hit_effect and damage > 0.0:
			_spawn_effect(hit_effect, hit_position, hit_normal)
	hit_received.emit(self, damage, hit_position, hit_normal)
	return is_fatal and is_critical


func _spawn_effect(
	effect_scene: PackedScene, hit_position: Vector3, hit_normal: Vector3, amount_multiplier: float = 1.0
) -> void:
	var effect: Node3D = effect_scene.instantiate()
	# Fica na cena, e não na hitbox, para não herdar a escala do modelo da criatura.
	if "anchor" in effect:
		effect.set("anchor", self)
	if "amount_multiplier" in effect:
		effect.set("amount_multiplier", amount_multiplier)
	get_tree().current_scene.add_child(effect)
	var up: Vector3 = Vector3.UP if absf(hit_normal.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
	effect.global_transform = Transform3D(Basis.looking_at(hit_normal, up), hit_position)
