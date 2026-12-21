extends Area2D

@export var xp: int = 5
@export var pull_speed: float = 250.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	
func _physics_process(delta: float) -> void:
	var dist: float = RunProgress.get_stat(Upgrade.Stat.MAGNET)
	var player = get_parent().get_node_or_null("Player")
	if dist <= 0.0 or player == null:
		return
	var target: Vector2 = player.get_node("CollisionShape2D").global_position
	if global_position.distance_to(target) < dist:
		global_position = global_position.move_toward(target, pull_speed * delta)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("collect_potion"):
		body.collect_potion(xp)
		queue_free()
