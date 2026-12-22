class_name WeaponData
extends Resource
## Dados configuráveis de uma arma de fogo. O comportamento fica na cena da arma.

@export var display_name: String = "Pistola"
## Calibre usado. Liga a arma às caixas de munição (AmmoPickup.ammo_type).
## Valores em uso: &"9mm", &"38_special", &"12g".
@export var ammo_type: StringName = &"9mm"
## Modelo usado como ícone no inventário e o giro, em graus, que o deixa de frente.
@export var icon_model: PackedScene
@export var icon_angle_degrees: float = 0.0

@export_group("Disparo")
@export var damage: float = 25.0
## Disparos por segundo.
@export var fire_rate: float = 3.0
## Alcance máximo do disparo, em metros.
@export var max_range: float = 50.0
## Até esta distância (m) dos olhos, o tiro é à queima-roupa: bônus em regiões críticas (Hitbox).
@export var point_blank_distance: float = 2.0
## Projéteis por disparo (1 = bala; espingarda > 1). O dano é por projétil.
@export var pellet_count: int = 1
## Raio, em graus, em que os projéteis se espalham em volta do ponto sorteado na área de disparo.
@export var pellet_spread_degrees: float = 0.0

@export_group("Munição")
@export var magazine_size: int = 12
## Duração da recarga, em segundos.
@export var reload_time: float = 1.6
## Quantas vezes a recarga demora mais com instabilidade máxima (ex.: ansiedade em pânico).
@export var instability_reload_multiplier: float = 1.75

@export_group("Precisão")
## A área de disparo é um cone: base + movimento + instabilidade. Raios em graus.
## Dispersão base atirando sem mirar.
@export var hip_spread_degrees: float = 1.5
## Dispersão base mirando pela mira de ferro.
@export var aim_spread_degrees: float = 0.25
## Dispersão extra com o jogador em velocidade máxima.
@export var movement_spread_degrees: float = 3.5
## Dispersão extra com instabilidade máxima (ex.: ansiedade em pânico).
@export var instability_spread_degrees: float = 4.0
## Fração das penalidades de movimento e instabilidade aplicada enquanto mira.
@export var aim_penalty_multiplier: float = 0.4

@export_group("Mira")
## Campo de visão da câmera durante a mira.
@export var aim_fov: float = 55.0
## Tempo, em segundos, para levantar a arma até a mira.
@export var aim_time: float = 0.18

@export_group("Coice")
## Quanto o modelo da arma gira para cima a cada disparo, em graus.
@export var recoil_kick_degrees: float = 10.0
## Quanto o modelo recua em direção ao jogador a cada disparo, em metros.
@export var recoil_push_back: float = 0.07
## Quanto a visão sobe a cada disparo, em graus.
@export var view_kick_degrees: float = 2.2
## Desvio horizontal aleatório máximo da visão a cada disparo, em graus.
@export var view_kick_yaw_degrees: float = 0.6
## Intensidade do tremor de câmera a cada disparo (0 a 1).
@export var view_shake: float = 0.35
