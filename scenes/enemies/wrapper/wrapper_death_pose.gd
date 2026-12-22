class_name WrapperDeathPose
extends SkeletonModifier3D
## Corpo do Wrapper ao morrer, por cima da animação: amolece durante a queda, a cabeça bate
## no chão e quica, o corpo tem espasmos e, por fim, a cabeça tomba para o lado.
##
## Só dobra os ossos; quem tomba o corpo inteiro é o wrapper.gd, que avisa o início da
## queda (collapse) e a batida no chão (land).

## Quanto o corpo amolece antes de bater no chão (0 a 1) e em quanto tempo (s).
const FALL_LIMPNESS: float = 0.5
const FALL_TIME: float = 0.6
## Tempo (s) para se esparramar por completo depois da batida.
const SETTLE_TIME: float = 0.15
## Batida da cabeça: perda de força (1/s) e ritmo (rad/s) dos quiques.
const HEAD_BOUNCE_DAMPING: float = 7.0
const HEAD_BOUNCE_SPEED: float = 13.0
const SPASM_DELAY: float = 0.35
const SPASM_TIME: float = 1.3
## A cabeça só tomba quando os espasmos estão no fim.
const HEAD_ROLL_DELAY: float = 1.1
const HEAD_ROLL_TIME: float = 0.5
const HEAD_ROLL_ANGLE: float = 0.9

## Direção de cada osso com o corpo esparramado, do pai para o filho:
## [osso, ao longo do corpo (1 = cabeça, -1 = pés), para o lado, para o chão, força do espasmo,
## grupo do espasmo]. Espasmo positivo afasta o osso do chão. Ossos do mesmo grupo se contraem
## juntos: a coxa sobe enquanto a canela desce, e o pé não atravessa o chão.
const LIMP_POSE: Array[Array] = [
	["hips", 1.0, 0.0, 0.0, 0.0, 0],
	["spine", 1.0, 0.05, 0.0, 0.6, 0],
	["chest", 1.0, 0.08, 0.05, -0.25, 0],
	["neck", 1.0, 0.1, 0.35, 0.5, 1],
	["head", 1.0, 0.15, 0.1, 0.6, 1],
	["thigh.L", -1.0, 0.3, 0.08, 0.8, 2],
	["shin.L", -1.0, -0.1, 0.03, -0.7, 2],
	["thigh.R", -1.0, -0.12, 0.08, 0.6, 3],
	["shin.R", -1.0, -0.2, 0.03, -0.5, 3],
]
## De bruços, os pés se esticam; senão, as pontas entrariam no chão.
const TOE_BONES: Array[String] = ["toe.L", "toe.R"]
const HEAD_BONES: Array[String] = ["neck", "head"]

## Sentido do chão com o corpo deitado, no espaço do esqueleto.
var _floor_direction: Vector3
## Tempos desde o início da queda e desde a batida no chão. Negativos = ainda não.
var _fall_time: float = -1.0
var _land_time: float = -1.0
var _roll_side: float = 1.0
var _spasm_rate: float = 20.0


## floor_direction: para que lado do corpo ele vai cair, no mundo, ainda de pé.
func collapse(floor_direction: Vector3) -> void:
	_floor_direction = (get_skeleton().global_basis.orthonormalized().inverse() * floor_direction).normalized()
	_roll_side = 1.0 if randf() < 0.5 else -1.0
	_spasm_rate = randf_range(17.0, 23.0)
	_fall_time = 0.0


func land() -> void:
	_land_time = 0.0


func _process_modification_with_delta(delta: float) -> void:
	if _fall_time < 0.0:
		return
	_fall_time += delta
	if _land_time >= 0.0:
		_land_time += delta
	var landed: float = maxf(_land_time, 0.0)

	var limpness: float = FALL_LIMPNESS * smoothstep(0.0, FALL_TIME, _fall_time)
	limpness = lerpf(limpness, 1.0, smoothstep(0.0, SETTLE_TIME, landed))
	# 0 = cabeça erguida, 1 = no chão. O módulo do cosseno faz a cabeça quicar.
	var head_drop: float = 1.0 - exp(-HEAD_BOUNCE_DAMPING * landed) * absf(cos(HEAD_BOUNCE_SPEED * landed))

	var skeleton: Skeleton3D = get_skeleton()
	var sideways: Vector3 = Vector3.UP.cross(Vector3.BACK)
	for entry: Array in LIMP_POSE:
		var toward_floor: float = entry[3]
		var weight: float = limpness
		if entry[0] in HEAD_BONES:
			toward_floor = lerpf(-0.4, toward_floor, head_drop)
			weight = maxf(limpness, head_drop)
		toward_floor -= entry[4] * _spasm_at(landed, entry[5])
		var direction: Vector3 = Vector3.UP * entry[1] + sideways * entry[2] + _floor_direction * toward_floor
		_point_bone(skeleton, entry[0], direction.normalized(), weight)

	# O modelo olha para +Z: chão desse lado significa que caiu de bruços.
	if _floor_direction.z > 0.0:
		for bone_name: String in TOE_BONES:
			_point_bone(skeleton, bone_name, Vector3.DOWN, limpness)

	var roll: float = smoothstep(HEAD_ROLL_DELAY, HEAD_ROLL_DELAY + HEAD_ROLL_TIME, landed)
	_roll_bone(skeleton, "head", HEAD_ROLL_ANGLE * _roll_side * roll)


## Contrações de 0 a 1, com ritmo próprio por grupo, que enfraquecem até parar.
func _spasm_at(landed: float, group: int) -> float:
	var progress: float = (landed - SPASM_DELAY) / SPASM_TIME
	if progress <= 0.0 or progress >= 1.0:
		return 0.0
	var fade: float = (1.0 - progress) * smoothstep(0.0, 0.08, progress)
	return maxf(sin(landed * _spasm_rate * (1.0 + 0.07 * group) + group * 1.3), 0.0) * fade


## Aponta o osso (eixo Y dele) para uma direção no espaço do esqueleto. Os filhos acompanham.
func _point_bone(skeleton: Skeleton3D, bone_name: String, direction: Vector3, weight: float) -> void:
	var bone: int = skeleton.find_bone(bone_name)
	var pose: Transform3D = skeleton.get_bone_global_pose(bone)
	var turn := Quaternion(pose.basis.y.normalized(), direction)
	pose.basis = Basis(Quaternion.IDENTITY.slerp(turn, weight)) * pose.basis
	skeleton.set_bone_global_pose(bone, pose)


func _roll_bone(skeleton: Skeleton3D, bone_name: String, angle: float) -> void:
	var bone: int = skeleton.find_bone(bone_name)
	var pose: Transform3D = skeleton.get_bone_global_pose(bone)
	pose.basis = Basis(pose.basis.y.normalized(), angle) * pose.basis
	skeleton.set_bone_global_pose(bone, pose)
