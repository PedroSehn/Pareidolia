class_name FirstPersonArms
extends Node3D
## Braços em primeira pessoa com um item na mão (modelos de assets/models/viewmodels).
##
## Toca os clipes do modelo: em repouso, alterna sozinho entre Idle, Walk e Run conforme a
## velocidade; os demais (Draw, Fire, Reload...) são pedidos por quem usa o item, com play().
## Não conhece armas nem lanterna. O modelo foi feito no espaço da câmera: com este nó na
## posição dos olhos, os braços já ficam no lugar.

## Camada visual dos braços. Permite que uma luz os ignore (ver os feixes da lanterna).
const VISUAL_LAYER: int = 2
const IDLE_CLIP: StringName = &"Idle"
const WALK_CLIP: StringName = &"Walk"
const RUN_CLIP: StringName = &"Run"
## Termina com o item fora da tela; os braços ficam assim até o próximo play().
const HOLSTER_CLIP: StringName = &"Holster"
const LOOP_BLEND_TIME: float = 0.2
const WALK_MIN_SPEED: float = 0.5
const RUN_MIN_SPEED: float = 3.7
const SPEED_SMOOTHING: float = 10.0

## Osso da peça que pode travar aberta (ferrolho). Vazio = nenhum.
@export var action_bone: StringName = &""
## Deslocamento da peça travada, no espaço do osso.
@export var action_locked_offset: Vector3 = Vector3.ZERO

## Congela o repouso no início do Idle, para as miras não oscilarem enquanto se mira.
var is_steady: bool = false
var is_action_locked: bool = false

var _animation_player: AnimationPlayer
var _skeleton: Skeleton3D
var _action_bone_index: int = -1
## Clipe pedido por play() ainda em curso. Vazio = em repouso.
var _active_clip: StringName = &""
var _speed: float = 0.0
var _last_position: Vector3 = Vector3.ZERO


func _ready() -> void:
	_animation_player = find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	_skeleton = find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	if action_bone != &"":
		_action_bone_index = _skeleton.find_bone(action_bone)
	for mesh: Node in find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).layers = 1 << (VISUAL_LAYER - 1)
		# Colados na câmera: a sombra deles, projetada pela lanterna, cobriria o cenário.
		(mesh as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_animation_player.animation_finished.connect(_on_animation_finished)
	_animation_player.mixer_applied.connect(_apply_action_lock)
	_last_position = global_position
	_play_loop(0.0)


func _process(delta: float) -> void:
	var moved: Vector3 = global_position - _last_position
	moved.y = 0.0
	_last_position = global_position
	_speed = lerpf(_speed, moved.length() / delta, 1.0 - exp(-SPEED_SMOOTHING * delta))
	if _active_clip == &"":
		_play_loop(LOOP_BLEND_TIME)


## Toca um clipe do início e depois volta ao repouso (exceto Holster).
func play(clip: StringName, speed: float = 1.0, blend_time: float = 0.05) -> void:
	_active_clip = clip
	_animation_player.play(clip, blend_time, speed)
	_animation_player.seek(0.0, true)


func clip_length(clip: StringName) -> float:
	return _animation_player.get_animation(clip).length


## Toca um clipe ajustando a velocidade para que dure duration segundos.
func play_for(clip: StringName, duration: float) -> void:
	play(clip, clip_length(clip) / duration)


func _play_loop(blend_time: float) -> void:
	var clip: StringName = IDLE_CLIP
	if not is_steady and _speed >= RUN_MIN_SPEED:
		clip = RUN_CLIP
	elif not is_steady and _speed >= WALK_MIN_SPEED:
		clip = WALK_CLIP
	var clip_speed: float = 0.0 if is_steady else 1.0
	if _animation_player.current_animation == clip and _animation_player.get_playing_speed() == clip_speed:
		return
	_animation_player.play(clip, blend_time, clip_speed)
	if is_steady:
		_animation_player.seek(0.0)


func _on_animation_finished(clip: StringName) -> void:
	if clip == _active_clip and clip != HOLSTER_CLIP:
		_active_clip = &""
		_play_loop(LOOP_BLEND_TIME)


## Os clipes de repouso fecham o ferrolho; travado, ele é reaberto depois de cada quadro da animação.
func _apply_action_lock() -> void:
	if is_action_locked and _action_bone_index >= 0:
		_skeleton.set_bone_pose_position(
			_action_bone_index,
			_skeleton.get_bone_rest(_action_bone_index).origin + action_locked_offset
		)
