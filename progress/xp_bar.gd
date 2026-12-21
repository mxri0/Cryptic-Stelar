extends ProgressBar

@onready var level_label: Label = $LevelLabel

var _tween: Tween


func _ready() -> void:
	RunProgress.xp_changed.connect(_refresh)
	_refresh(RunProgress.xp, RunProgress.xp_needed(), RunProgress.level)


func _refresh(xp: int, needed: int, level: int) -> void:
	max_value = needed
	level_label.text = "Nivel %d" % level
	if _tween:
		_tween.kill()
	if xp < value:
		value = xp
	else:
		_tween = create_tween()
		_tween.tween_property(self, "value", float(xp), 0.15)
