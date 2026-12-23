extends Area2D

@export var speed: float = 300.0
@export var base_damage: int = 10
@export var lifetime: float = 2.0

var direction := Vector2.RIGHT
var bonus = 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if direction.x < 0:
		scale.x = -1
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		return  # e playerul, il ignor
	if body.has_method("receive_hit"):
		var mult: float = 1.0 + bonus + RunProgress.get_stat(Upgrade.Stat.DAMAGE)
		body.receive_hit(roundi(base_damage * mult))
