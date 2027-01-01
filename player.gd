extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var coin_label: Label = $"../HUD/CoinLabel"

var  casting = false

# Controls whether up/down directions are available
var can_face_vertical := false

var last_direction = "right"

var health: int = 100

var power_cooldowns: Dictionary = {}

func _ready() -> void:
	coin_label.text = "Coins: " + str(coins)
	sprite.animation_finished.connect(_on_anim_finished)
	RunProgress.taken.connect(_on_upgrade)
	
func _process(delta: float) -> void:
	for id in power_cooldowns.keys():
		power_cooldowns[id] = max(0.0, power_cooldowns[id] - delta)

	for slot in CardManager.MAX_SLOTS:
		if Input.is_action_just_pressed("power_%d" % (slot + 1)):
			_use_slot_power(slot)
			
func _use_slot_power(slot: int) -> void:
	var card: OwnedCard = CardManager.get_card(slot)
	if card == null:
		return
	for power in card.unlocked:
		if power.kind == PowerData.Kind.ACTIVE:
			_use_power(card, power)
			return
			
func _use_power(card: OwnedCard, power: PowerData) -> void:
	if casting:
		return
	
	if power.spacing > 0 and not is_on_floor():
		return
	
	if power.effect_scene == null:
		return
	if power_cooldowns.get(power.id, 0.0) > 0.0:
		return
	var less = card.get_stat(power, Upgrade.Stat.COOLDOWN)
	power_cooldowns[power.id] = power.cooldown * (1.0 - less)

	var dir := Vector2.LEFT if last_horizontal_direction == "left" else Vector2.RIGHT
	var count = power.projectile_count + int(card.get_stat(power, Upgrade.Stat.COUNT))
	var damage = card.get_stat(power, Upgrade.Stat.DAMAGE)
	if SaveData.is_awake(card.data):
		damage += RunProgress.config.awake_bonus
		
		
	if sprite.sprite_frames.has_animation(power.id):
		casting = true
		sprite.flip_h = last_horizontal_direction == "left"
		sprite.play(power.id)
	
	if power.start_delay > 0:
		await get_tree().create_timer(power.start_delay).timeout
	
	var feet = $CollisionShape2D.global_position + Vector2(0, 28)
	
	for i in count:
		_spawn_effect(power, dir, damage, feet, i)
		if i < count - 1:
			await get_tree().create_timer(power.shot_delay).timeout
			if not is_inside_tree():
				return

func _spawn_effect(power: PowerData, dir: Vector2, damage: float, feet: Vector2, i: int) -> void:
	var effect = power.effect_scene.instantiate()
	effect.direction = dir
	effect.bonus = damage
	var offset = Vector2(28 * dir.x, 14 + randf_range(-3.0, 3.0))
	effect.position = sprite.global_position + offset
	if power.spacing > 0:
		effect.position = feet + Vector2(power.spacing * (i + 1) * dir.x, 0)
	get_parent().add_child(effect)
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_K:
		var enemy = get_node_or_null("../Enemy")
		if enemy:
			enemy.receive_hit(999)

func _on_upgrade(up: Upgrade) -> void:
	if up.stat == Upgrade.Stat.HEALTH:
		health += int(up.amount)


func take_damage(amount: int) -> void:
	if casting and sprite.frame >= 2 and sprite.frame <= 5:
		return
	health -= amount
	print("health ", health)
	if health <= 0:
		SaveData.add_cards()
		SaveData.died =true
		RunProgress.reset_run()
		CardManager.reset_run()
		get_tree().reload_current_scene()

var coins: = 0 

func add_coin(ammount: int = 1) -> void:
	coins += ammount
	coin_label.text = str("Coins: " + str(coins) )
	
func collect_potion(xp: int) -> void:
	RunProgress.add_xp(xp)

func collect_crystal(family: CardData.Family, amount: int) -> void:
	CardManager.add_crystals(family,amount)

func spend_coins(amount: int) -> bool:
	if coins < amount:
		return false
	coins -= amount
	coin_label.text ="Coins: " + str(coins)
	return true

var last_horizontal_direction = "right"


func _physics_process(delta: float) -> void:

	if not is_on_floor():
	
		if casting and sprite.frame <= 5:
			velocity.y = 0
		else:
			velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor() and not casting:
		velocity.y = JUMP_VELOCITY

	# left and right
	var direction = Input.get_axis("left", "right")
	if casting:
		direction = 0
	var speed: float = SPEED * (1.0 + RunProgress.get_stat(Upgrade.Stat.SPEED))

	if direction:
		velocity.x = direction * speed
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	# facing direction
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

	if not casting:
		if direction != 0:
			sprite.play("walk_" + last_direction)
		else:
			sprite.play("idle_" + last_direction)

	move_and_slide()

func _on_anim_finished() -> void:
	casting = false
	sprite.flip_h = false

func set_vertical_facing(enabled: bool) -> void:
	can_face_vertical = enabled

	if not enabled:
		last_direction = last_horizontal_direction
