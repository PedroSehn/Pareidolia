class_name Subtitles
extends CanvasLayer
## Legenda com o que o protagonista pensa ou fala. Exibe uma frase por vez e some sozinha.
##
## Fica no jogador, para que qualquer objeto ou evento a encontre a partir dele (find_on).
## Não interrompe o jogo. Uma fala nova substitui a que estiver na tela.

## Tempo de leitura: mínimo por frase, mais um acréscimo por caractere.
@export var minimum_duration: float = 1.8
@export var seconds_per_character: float = 0.055
## Largura máxima do texto; acima dela, a frase quebra em mais linhas.
@export var max_text_width: float = 640.0

@onready var line_label: Label = $Line
@onready var line_timer: Timer = $LineTimer

var _lines: Array[String] = []
var _line_index: int = 0
## Id, e não referência: quem falou pode ter sido removido da cena (item coletado).
var _source_id: int = 0


## Procura a legenda entre os filhos de quem interagiu (o corpo do jogador).
static func find_on(body: Node) -> Subtitles:
	if body == null:
		return null
	for child: Node in body.get_children():
		if child is Subtitles:
			return child as Subtitles
	return null


func _ready() -> void:
	hide()
	line_timer.timeout.connect(_advance)


## Exibe as frases em sequência. Se source já está falando, passa para a próxima frase.
func say(lines: Array[String], source: Object) -> void:
	if visible and source.get_instance_id() == _source_id:
		_advance()
		return
	if lines.is_empty():
		return
	_lines = lines
	_source_id = source.get_instance_id()
	_line_index = 0
	_show_line()


func _advance() -> void:
	_line_index += 1
	if _line_index < _lines.size():
		_show_line()
	else:
		line_timer.stop()
		hide()


func _show_line() -> void:
	line_label.text = _lines[_line_index]
	_fit_width_to_text()
	line_timer.start(minimum_duration + line_label.text.length() * seconds_per_character)
	show()


## Com quebra automática, o Label não se ajusta sozinho ao texto, e o fundo ficaria largo demais.
func _fit_width_to_text() -> void:
	var font: Font = line_label.get_theme_font("font")
	var font_size: int = line_label.get_theme_font_size("font_size")
	var text_size: Vector2 = font.get_multiline_string_size(
		line_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
	)
	var margins: float = line_label.get_theme_stylebox("normal").get_minimum_size().x
	line_label.custom_minimum_size.x = ceilf(minf(text_size.x, max_text_width)) + margins
