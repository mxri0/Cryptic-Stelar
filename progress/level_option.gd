class_name LevelOption
extends RefCounted

var title: String
var text: String
var weight: float
var apply: Callable


func _init(t: String, tx: String, w: float, fn: Callable) -> void:
	title = t
	text = tx
	weight = w
	apply = fn
