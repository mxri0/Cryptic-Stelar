extends Area2D

@export var cost: int = 1

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var player: Node2D = null
var opened : = false



func _ready() -> void:
	sprite.play("chest close")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
func _on_body_entered(body: Node2D) -> void:
	if body.has_method("spend_coins"):
		player = body

func _on_body_exited(body: Node2D) -> void:
	if body == player:
		player = null
		
func _process(_delta: float) -> void:
	if opened or player == null:
		return
	if Input.is_action_just_pressed("interact"):
		if player.spend_coins(cost):
			opened = true
			sprite.play("chest open")
