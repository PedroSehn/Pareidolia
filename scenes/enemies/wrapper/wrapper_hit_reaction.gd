class_name WrapperHitReaction
extends SkeletonModifier3D
## Reação do corpo do Wrapper aos tiros: dobra os ossos da região atingida no sentido do
## impacto, por cima da animação em curso. Chega ao máximo quase na hora e volta balançando.
##
## Dobrar para trás quase não aparece para quem atira de frente. Por isso todo tiro também
## torce e inclina o corpo para um lado.

const RISE_TIME: float = 0.04
const DURATION: float = 0.9
## Quão rápido o balanço perde força (1/s) e a velocidade dele (rad/s).
const DAMPING: float = 3.5
const SWING_SPEED: float = 7.0
## Distância lateral (m) do impacto ao eixo do corpo que causa a torção máxima.
const FULL_TWIST_OFFSET: float = 0.15

## Ângulo (rad) de cada osso, do pai para o filho. Negativo = contra o impacto (inércia).
const HEAD_BEND: Dictionary[String, float] = {"chest": 0.3, "neck": 0.5, "head": 0.8}
const TORSO_BEND: Dictionary[String, float] = {"spine": 0.55, "chest": 0.45, "head": -0.7}
const LEG_BEND: Dictionary[String, float] = {"spine": -0.35, "chest": -0.2}
## Torção e inclinação lateral (rad) máximas do tronco ou da cabeça.
const TWIST_ANGLE: float = 0.8
const LEAN_ANGLE: float = 0.5
## Fração mínima delas, para tiros no centro do corpo (lado sorteado).
const MIN_SIDE_AMOUNT: float = 0.6

## Impactos em andamento: bend, axis, side_axis, side, twist_bone e time.
var _impacts: Array[Dictionary] = []


## push_direction: sentido horizontal do tiro, no mundo.
func react(hitbox_name: String, hit_position: Vector3, push_direction: Vector3) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	var to_skeleton: Basis = skeleton.global_basis.orthonormalized().inverse()
	var bend: Dictionary[String, float] = TORSO_BEND
	var twist_bone: String = "spine"
	if hitbox_name.begins_with("Head"):
		bend = HEAD_BEND
		twist_bone = "neck"
	elif hitbox_name.begins_with("Leg"):
		bend = LEG_BEND
	var bone_origin: Vector3 = skeleton.global_transform * skeleton.get_bone_global_pose(
		skeleton.find_bone(twist_bone)
	).origin
	var lateral_offset: float = (hit_position - bone_origin).cross(push_direction).y
	var side: float = clampf(lateral_offset / FULL_TWIST_OFFSET, -1.0, 1.0)
	if absf(side) < MIN_SIDE_AMOUNT:
		side = MIN_SIDE_AMOUNT * (1.0 if randf() < 0.5 else -1.0)
	_impacts.append({
		"bend": bend,
		"axis": (to_skeleton * Vector3.UP.cross(push_direction)).normalized(),
		"side_axis": (to_skeleton * push_direction).normalized(),
		"side": side,
		"twist_bone": twist_bone,
		"time": 0.0,
	})


func _process_modification_with_delta(delta: float) -> void:
	var skeleton: Skeleton3D = get_skeleton()
	for impact: Dictionary in _impacts:
		impact.time += delta
		var strength: float = _strength_at(impact.time)
		for bone_name: String in impact.bend:
			_rotate_bone(skeleton, bone_name, impact.axis, impact.bend[bone_name] * strength)
		_rotate_bone(skeleton, impact.twist_bone, Vector3.UP, impact.side * TWIST_ANGLE * strength)
		_rotate_bone(skeleton, impact.twist_bone, impact.side_axis, impact.side * LEAN_ANGLE * strength)
	_impacts = _impacts.filter(func(impact: Dictionary) -> bool: return impact.time < DURATION)


func _strength_at(time: float) -> float:
	if time < RISE_TIME:
		return time / RISE_TIME
	var elapsed: float = time - RISE_TIME
	var fade: float = 1.0 - clampf(time / DURATION, 0.0, 1.0)
	return exp(-DAMPING * elapsed) * cos(SWING_SPEED * elapsed) * sqrt(fade)


## Gira o osso no lugar, com o eixo no espaço do esqueleto. Os filhos acompanham.
func _rotate_bone(skeleton: Skeleton3D, bone_name: String, axis: Vector3, angle: float) -> void:
	var bone: int = skeleton.find_bone(bone_name)
	var pose: Transform3D = skeleton.get_bone_global_pose(bone)
	pose.basis = Basis(axis, angle) * pose.basis
	skeleton.set_bone_global_pose(bone, pose)
