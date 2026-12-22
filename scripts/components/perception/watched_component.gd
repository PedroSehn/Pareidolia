class_name WatchedComponent
extends Node
## Estado "estou sendo observado": guarda quais criaturas têm a entidade no campo de visão.
##
## Exclusivo do Vael e do VaelKor: as demais criaturas não devem usá-lo.
## Eles avisam com set_watcher(); efeitos (tela, som) reagem ao sinal watched_changed,
## sem conhecer as criaturas. Para ser encontrado, deve ser filho direto do corpo da entidade.

signal watched_changed(is_watched: bool)

var is_watched: bool = false

var _watchers: Array[Node] = []


func set_watcher(watcher: Node, is_watching: bool) -> void:
	if is_watching and not _watchers.has(watcher):
		_watchers.append(watcher)
	elif not is_watching:
		_watchers.erase(watcher)
	_update()


func _physics_process(_delta: float) -> void:
	# Um observador removido da cena sem avisar não pode manter o estado ativo.
	var count: int = _watchers.size()
	_watchers = _watchers.filter(func(watcher: Node) -> bool: return is_instance_valid(watcher))
	if _watchers.size() != count:
		_update()


func _update() -> void:
	var watched: bool = not _watchers.is_empty()
	if watched != is_watched:
		is_watched = watched
		watched_changed.emit(is_watched)
