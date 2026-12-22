class_name HeartMonitor
extends Control
## Monitor de batimentos: mostra a condição do jogador pela cor e pelo ritmo do traçado,
## sem revelar o valor da vida. Apenas desenha; quem informa a vida é o InventoryScreen.

## Frações de vida: acima da primeira, verde; até a segunda, amarelo; abaixo dela, vermelho.
## Em terços, para que as três cores apareçam mesmo com os golpes mais fortes (34 de dano).
const CAUTION_RATIO: float = 2.0 / 3.0
const DANGER_RATIO: float = 1.0 / 3.0

const FINE_COLOR: Color = Color(0.25, 0.95, 0.35)
const CAUTION_COLOR: Color = Color(0.98, 0.82, 0.2)
const DANGER_COLOR: Color = Color(0.95, 0.16, 0.13)

## Batimentos por segundo.
const FINE_BEAT_RATE: float = 1.1
const CAUTION_BEAT_RATE: float = 1.6
const DANGER_BEAT_RATE: float = 2.4
## Altura do traçado (1 = normal). Com pouca vida, o pulso é rápido e fraco.
const FINE_AMPLITUDE: float = 1.0
const CAUTION_AMPLITUDE: float = 0.8
const DANGER_AMPLITUDE: float = 0.5

## Segundos que o traçado leva para atravessar o painel.
const SWEEP_TIME: float = 2.6
## Fração do painel, à frente do cursor, em que o traçado antigo já se apagou.
const SWEEP_GAP: float = 0.12
## Tamanho do "pixel" do monitor, em unidades da interface.
const PIXEL_SIZE: float = 3.0
const GRID_SPACING: float = 24.0
const GRID_ALPHA: float = 0.1
const BACKGROUND_COLOR: Color = Color(0.01, 0.025, 0.02)
## Posição da linha de base e altura do pico, em frações da altura do painel.
const BASELINE: float = 0.6
const PEAK_HEIGHT: float = 0.45

var trace_color: Color = FINE_COLOR

var _beat_rate: float = FINE_BEAT_RATE
var _amplitude: float = FINE_AMPLITUDE
var _time: float = 0.0


## ratio: vida atual dividida pela máxima (0 a 1).
func set_health_ratio(ratio: float) -> void:
	if ratio > CAUTION_RATIO:
		trace_color = FINE_COLOR
		_beat_rate = FINE_BEAT_RATE
		_amplitude = FINE_AMPLITUDE
	elif ratio > DANGER_RATIO:
		trace_color = CAUTION_COLOR
		_beat_rate = CAUTION_BEAT_RATE
		_amplitude = CAUTION_AMPLITUDE
	else:
		trace_color = DANGER_COLOR
		_beat_rate = DANGER_BEAT_RATE
		_amplitude = DANGER_AMPLITUDE
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)
	_draw_grid()
	_draw_trace()
	draw_rect(Rect2(Vector2.ZERO, size), Color(trace_color, 0.5), false, PIXEL_SIZE)


func _draw_grid() -> void:
	var grid_color := Color(trace_color, GRID_ALPHA)
	var x: float = GRID_SPACING
	while x < size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), grid_color, 1.0)
		x += GRID_SPACING
	var y: float = GRID_SPACING
	while y < size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), grid_color, 1.0)
		y += GRID_SPACING


## O cursor varre o painel da esquerda para a direita e o traçado se apaga atrás dele.
## Cada coluna mostra o pulso do instante em que o cursor passou por ela.
func _draw_trace() -> void:
	var columns: int = int(size.x / PIXEL_SIZE)
	var head: float = fposmod(_time / SWEEP_TIME, 1.0)
	var previous_y: float = _trace_y(_age_at(0.0, head))
	for column: int in columns:
		var age: float = _age_at(float(column) / columns, head)
		var y: float = _trace_y(age)
		var alpha: float = clampf((1.0 - SWEEP_GAP - age) / (1.0 - SWEEP_GAP), 0.0, 1.0)
		if alpha > 0.0:
			# A coluna vai da altura anterior até a atual, para a linha não ter buracos nos picos.
			var top: float = minf(y, previous_y)
			var height: float = absf(y - previous_y) + PIXEL_SIZE
			draw_rect(Rect2(column * PIXEL_SIZE, top, PIXEL_SIZE, height), Color(trace_color, alpha))
		previous_y = y


## Há quanto tempo, em varreduras (0 a 1), o cursor passou pela posição.
func _age_at(position_ratio: float, head: float) -> float:
	return fposmod(head - position_ratio, 1.0)


func _trace_y(age: float) -> float:
	var beat_phase: float = fposmod((_time - age * SWEEP_TIME) * _beat_rate, 1.0)
	var height: float = _pulse(beat_phase) * _amplitude * PEAK_HEIGHT * size.y
	return snappedf(BASELINE * size.y - height, PIXEL_SIZE)


## Forma de um batimento num eletrocardiograma: ondas P, Q, R, S e T.
func _pulse(phase: float) -> float:
	return (
		0.12 * _bump(phase, 0.2, 0.03)
		- 0.15 * _bump(phase, 0.33, 0.012)
		+ 1.0 * _bump(phase, 0.37, 0.014)
		- 0.35 * _bump(phase, 0.415, 0.014)
		+ 0.22 * _bump(phase, 0.62, 0.045)
	)


func _bump(phase: float, center: float, width: float) -> float:
	var distance: float = (phase - center) / width
	return exp(-0.5 * distance * distance)
