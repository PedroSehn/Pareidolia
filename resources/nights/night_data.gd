class_name NightData
extends Resource
## Configuração de uma noite: ritmo do turno e o que acontece nela. As horas são do jogo (0 a 6),
## com fração: 1.5 = 1h30.

## Duração real (s) do turno, da 0h às 6h.
@export var duration_seconds: float = 600.0
## Horas em que o morador sai para uma volta pelo prédio.
@export var resident_round_hours: Array[float] = []
## Índice da câmera que falha, na ordem do painel, e a hora. Índice -1 = nenhuma falha.
@export var failing_camera_index: int = -1
@export var camera_failure_hour: float = 0.0
## Hora em que The Wrapper surge. Negativa = não surge.
@export var wrapper_hour: float = -1.0
