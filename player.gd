
extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var last_direction = "right"


func _physics_process(delta: float) -> void:

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movement left and right
	var direction = Input.get_axis("left", "right")

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# Change facing direction (without movement)
	if Input.is_action_pressed("up"):
		last_direction = "up"
	elif Input.is_action_pressed("down"):
		last_direction = "down"
	elif direction < 0:
		last_direction = "left"
	elif direction > 0:
		last_direction = "right"

	# Animations
	if direction != 0:
		sprite.play("walk_" + last_direction)
	else:
		sprite.play("idle_" + last_direction)

	move_and_slide()
