class_name Footsteps
extends Node
## Som dos passos de um corpo: um passo a cada STRIDE metros percorridos no chão, com o som
## da superfície pisada (ver SurfaceData). Deve ser filho direto do corpo.
##
## Só o som. O ruído que as criaturas ouvem é do NoiseEmitter.

## Distância entre passos (m): um por ciclo do balanço da arma (Firearm.BOB_PHASE_PER_METER).
const STRIDE: float = 1.5
## Abaixo desta velocidade (m/s), o corpo é considerado parado.
const MIN_SPEED: float = 0.4
## O volume vai do primeiro valor (passo lento, mirando) ao segundo (correndo).
const SLOW_SPEED: float = 1.6
const FAST_SPEED: float = 4.6
const SLOW_VOLUME_DB: float = -22.4
const FAST_VOLUME_DB: float = -3.4
## Trecho vertical (m) em volta dos pés onde o chão é procurado.
const RAY_ABOVE: float = 0.3
const RAY_BELOW: float = 0.5
## Camada de física 1 ("world"): cenário.
const WORLD_LAYER: int = 1

## Usada em chão sem superfície definida.
@export var default_surface: SurfaceData

@onready var audio: AudioStreamPlayer = $Audio
@onready var _body: CharacterBody3D = get_parent() as CharacterBody3D

## Distância percorrida desde o último passo.
var _distance: float = 0.0


func _physics_process(delta: float) -> void:
	# Velocidade real: empurrar uma parede não faz barulho de passo.
	var velocity: Vector3 = _body.get_real_velocity()
	var speed: float = Vector2(velocity.x, velocity.z).length()
	if not _body.is_on_floor() or speed < MIN_SPEED:
		# O primeiro passo vem logo depois de começar a andar.
		_distance = STRIDE * 0.5
		return
	_distance += speed * delta
	if _distance >= STRIDE:
		_distance -= STRIDE
		_play_step(speed)


func _play_step(speed: float) -> void:
	var surface: SurfaceData = _surface_below()
	audio.stream = surface.footsteps
	audio.volume_db = surface.footstep_volume_db + clampf(
		remap(speed, SLOW_SPEED, FAST_SPEED, SLOW_VOLUME_DB, FAST_VOLUME_DB), SLOW_VOLUME_DB, FAST_VOLUME_DB
	)
	audio.play()


func _surface_below() -> SurfaceData:
	var feet: Vector3 = _body.global_position
	var query := PhysicsRayQueryParameters3D.create(
		feet + Vector3.UP * RAY_ABOVE, feet + Vector3.DOWN * RAY_BELOW, WORLD_LAYER
	)
	var hit: Dictionary = _body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return default_surface
	var surface: SurfaceData = SurfaceData.find(hit.collider)
	return surface if surface else default_surface
