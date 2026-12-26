extends Node
## Autoload GameClock: dia e hora do jogo. O dia vai das 7h às 7h; a madrugada pertence ao dia
## que ainda não terminou.
##
## Apenas guarda e comunica o tempo. Quem depende da hora (iluminação, portas, eventos) conecta-se
## aos sinais ou lê o estado. Para com o jogo pausado, como nos menus e no inventário.

## Emitido a cada hora cheia, inclusive ao começar um dia.
signal hour_changed(hour: int)
## Emitido quando o dia começa: às 7h ou, depois de um desmaio, mais tarde.
signal day_started(day: int)

const FIRST_DAY: int = 1
const DAY_START_HOUR: int = 7
## A partir desta hora, e até o dia terminar, dá para dormir.
const BEDTIME_HOUR: int = 22
const HOURS_PER_DAY: int = 24
const MINUTES_PER_HOUR: float = 60.0

## Ritmo do jogo: segundos reais, fora das pausas, para cada minuto do relógio.
var real_seconds_per_minute: float = 2.0

var day: int = FIRST_DAY
var hour: int = DAY_START_HOUR
var minute: float = 0.0


func _process(delta: float) -> void:
	advance(delta / real_seconds_per_minute)


## Adianta o relógio, passando por todas as horas e dias no caminho.
func advance(minutes: float) -> void:
	minute += minutes
	while minute >= MINUTES_PER_HOUR:
		minute -= MINUTES_PER_HOUR
		if (hour + 1) % HOURS_PER_DAY == DAY_START_HOUR:
			start_next_day(DAY_START_HOUR, minute)
		else:
			hour = (hour + 1) % HOURS_PER_DAY
			hour_changed.emit(hour)


func can_sleep() -> bool:
	return hour >= BEDTIME_HOUR or hour < DAY_START_HOUR


## Pula para o dia seguinte, às 7h ou mais tarde, sem passar pelas horas no caminho.
func start_next_day(start_hour: int = DAY_START_HOUR, start_minute: float = 0.0) -> void:
	day += 1
	hour = start_hour
	minute = start_minute
	day_started.emit(day)
	hour_changed.emit(hour)


## Volta ao começo do primeiro dia. Não emite sinais: é para antes de carregar a cena.
func reset() -> void:
	day = FIRST_DAY
	hour = DAY_START_HOUR
	minute = 0.0


## Ex.: "Dia 1 - 07:05".
func get_display_text() -> String:
	return "Dia %d - %02d:%02d" % [day, hour, int(minute)]
