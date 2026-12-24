extends Node

const PATH ="user://save.cfg"

var cards: Array = []
var died = false

func _ready() -> void:
	var file = ConfigFile.new()
	if file.load(PATH) == OK:
		cards = file.get_value("save", "cards", [])

# discover equipped cards

func add_cards() -> void:
	for card in CardManager.equipped_cards():
		var id = String(card.data.id)
		if id not in cards:
			cards.append(id)
			
	var file = ConfigFile.new()
	file.set_value("save", "cards", cards)
	file.save(PATH)
