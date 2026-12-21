extends Area2D

@export var xp: int = 5

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("collect_potion"):
		body.collect_potion(xp)
		queue_free()
