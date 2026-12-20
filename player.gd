
extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var coin_label: Label = $"../HUD/CoinLabel"


# Controls whether up/down directions are available
var can_face_vertical := false

var last_direction = "right"

var health: int = 100

func _ready() -> void:
	coin_label.text = "Coins: " + str(coins)
	

func take_damage(amount: int) -> void:
	health -= amount
	print("health ", health)
	if health <= 0:
		get_tree().reload_current_scene()

var coins: = 0 

func add_coin(ammount: int = 1) -> void:
	coins += ammount
	coin_label.text = str("Coins: " + str(coins) )
	
func collect_potion(family: CardData.Family, xp: int) -> void:
	CardManager.add_xp(family,xp)


func spend_coins(amount: int) -> bool:
	if coins < amount:
		return false
	coins -= amount
	coin_label.text ="Coins: " + str(coins)
	return true

var last_horizontal_direction = "right"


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

	# Change facing direction
	if can_face_vertical:
		if Input.is_action_pressed("up"):
			last_direction = "up"
		elif Input.is_action_pressed("down"):
			last_direction = "down"
		elif direction < 0:
			last_direction = "left"
			last_horizontal_direction = "left"
		elif direction > 0:
			last_direction = "right"
			last_horizontal_direction = "right"
	else:
		if direction < 0:
			last_direction = "left"
			last_horizontal_direction = "left"
		elif direction > 0:
			last_direction = "right"
			last_horizontal_direction = "right"



	# Animations
	if direction != 0:
		sprite.play("walk_" + last_direction)
	else:
		sprite.play("idle_" + last_direction)

	move_and_slide()



func set_vertical_facing(enabled: bool) -> void:
	can_face_vertical = enabled

	if not enabled:
		last_direction = last_horizontal_direction
