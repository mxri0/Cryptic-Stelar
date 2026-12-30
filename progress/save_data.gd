extends Node

const PATH = "user://save.cfg"

var cards: Array = []
var awake: Array = []
var died = false

func _ready() -> void:
	var file = ConfigFile.new()
	if file.load(PATH) == OK:
		cards = file.get_value("save", "cards", [])
		awake = file.get_value("save", "awake", [])
		CardManager.crystals = file.get_value("save", "crystals", CardManager.crystals)
	CardManager.slots_changed.connect(awaken)
	CardManager.crystals_changed.connect(awaken)

# discover equipped cards
func add_cards() -> void:
	for card in CardManager.equipped_cards():
		var id = String(card.data.id)
		if id not in cards:
			cards.append(id)
	save()

func awaken() -> void:
	for card in CardManager.equipped_cards():
		var id = String(card.data.id)
		var family = card.data.family
		if id not in awake and CardManager.get_crystals(family) >= 1:
			CardManager.crystals[family] -= 1
			awake.append(id)

		var power = card.data.awaken_power
		if id in awake and power and power not in card.unlocked:
			card.unlocked.append(power)
	save()

func is_awake(card: CardData) -> bool:
	return String(card.id) in awake

func save() -> void:
	var file = ConfigFile.new()
	file.set_value("save", "cards", cards)
	file.set_value("save", "awake", awake)
	file.set_value("save", "crystals", CardManager.crystals)
	file.save(PATH)
