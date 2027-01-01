extends CharacterBody2D

@export var boss = false
@export var speed: float = 80.0
@export var damage: int = 25
@export var attack_cooldown:float = 1.0
@export var health: int = 50
@export var potion_scene: PackedScene

var target: Node2D = null
var can_attack := true
var frozen = false

@onready var detection: Area2D = $DetectionArea
@onready var hit_area:Area2D = $HitArea

func _ready() -> void:

	
	detection.body_entered.connect(_on_detect_entered)
	detection.body_exited.connect(_on_detect_exited)

func _on_detect_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		target = body
		
func _on_detect_exited(body: Node2D) -> void:
	if body == target:
		target = null
		
func _physics_process(delta:float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if target:
		var dir = sign(target.global_position.x - global_position.x)
		velocity.x = dir * speed
		if dir != 0:
			$Sprite2D.flip_h = dir < 0 
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
	
	if frozen:
		velocity.x = 0
		if $Sprite2D is AnimatedSprite2D:
			$Sprite2D.pause()
		move_and_slide()
		return
	
	if $Sprite2D is AnimatedSprite2D:
		if velocity.x != 0:
			$Sprite2D.play("walk")
		else:
			$Sprite2D.play("idle")
	
	move_and_slide()
	_try_attack()
	
func _try_attack() -> void:
	if not can_attack:
		return
	for body in hit_area.get_overlapping_bodies():
		if body.has_method("take_damage"):
			can_attack = false
			var timer = get_tree().create_timer(attack_cooldown)
			body.take_damage(damage)
			await  timer.timeout
			can_attack = true
			return
			
			
func receive_hit(amount: int) -> void:
	health -= amount
	if health <= 0:
		_die()

func _die() -> void:
	if potion_scene:
		var potion := potion_scene.instantiate()
		potion.position = position
		get_parent().add_child.call_deferred(potion)
	if boss:
		get_tree().current_scene.get_node("CardScreen").show_boss()
	queue_free()
	
func freeze(time: float) -> void:	
	frozen = true
	await get_tree().create_timer(time).timeout
	frozen = false
