extends Area2D

@export var family: CardData.Family = CardData.Family.RED
@export var amount: int = 1

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("collect_crystal"):
		body.collect_crystal(family, amount)
		queue_free()
