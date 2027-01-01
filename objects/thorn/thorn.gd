extends Area2D

@export var base_damage: int = 10

var direction := Vector2.RIGHT
var bonus = 0.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	anim.animation_finished.connect(queue_free)
	anim.flip_h = direction.x < 0
	anim.play("rise")
	
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("receive_hit"):
		var mult = 1.0 + bonus + RunProgress.get_stat(Upgrade.Stat.DAMAGE)
		body.receive_hit(roundi(base_damage * mult))
		
	
	
