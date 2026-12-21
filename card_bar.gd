extends HBoxContainer


@export var empty_texture: Texture2D

@onready var slots: Array[TextureRect] = [$Slot1, $Slot2, $Slot3]

func _ready() -> void:
	CardManager.slots_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	for i in slots.size():
		var card: OwnedCard = CardManager.get_card(i)
		if card != null and card.data.icon != null:
			slots[i].texture = card.data.icon
		else:
			slots[i].texture = empty_texture
