extends Area2D

@export var freeze_time: float = 2.0

var direction := Vector2.RIGHT	
var bonus = 0.0

func _ready() -> void:
	
	body_entered.connect(_on_body_entered)
	await  get_tree().create_timer(0.2).timeout
	queue_free()
	
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("freeze"):
		body.freeze(freeze_time)
		
		
		var block = $Block.duplicate()
		var col = body.get_node("CollisionShape2D")
		var bottom = col.position.y + col.shape.size.y / 2
		block.position = Vector2(0, bottom - 16)
		body.add_child(block)
		block.show()
		block.animation_finished.connect(block.queue_free)
		block.play("freeze")
