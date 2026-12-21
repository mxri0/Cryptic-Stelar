class_name OwnedCard
extends RefCounted

var data: CardData

func _init(card: CardData) -> void:
	data = card
