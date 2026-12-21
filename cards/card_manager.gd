extends Node

signal slots_changed
signal power_leveld_up(card: OwnedCard, power: PowerData, new_level: int)
signal crystals_changed



const  MAX_SLOTS := 3 


var crystals := {
	CardData.Family.RED: 0,
	CardData.Family.GREEN: 0,
	CardData.Family.BLUE: 0,
}

var slots: Array[OwnedCard] = []

func  _init() -> void:
	slots.resize(MAX_SLOTS)

func reset_run() -> void:
	slots.clear()
	slots.resize(MAX_SLOTS)
	slots.resize(MAX_SLOTS)
	slots_changed.emit()
	
func get_card(slot: int) -> OwnedCard:
	return slots[slot]
	
func equipped_cards() -> Array[OwnedCard]:
	var result: Array[OwnedCard] = []
	for card in slots:
		if card != null:
			result.append(card)
	return result
	
func  first_free_slot() -> int:
	return slots.find(null)
	
func has_free_slot() -> bool:
	return first_free_slot() != -1
	
func owns(card: CardData) -> bool:
	for owned in equipped_cards():
		if owned.data == card:
			return	true
	return false
		
func add_card(card: CardData) -> bool:
	if owns(card) or not has_free_slot():
		return false
	slots[first_free_slot()] = OwnedCard.new(card)
	slots_changed.emit()
	return true

func replace_card(slot: int, card: CardData) -> bool:
	if slot < 0 or slot >= MAX_SLOTS or owns(card):
		return false
	slots[slot] = OwnedCard.new(card)
	slots_changed.emit()
	return true	
	
func add_xp(family: CardData.Family, amount: int) -> void:
	for owned in equipped_cards():
		if owned.data.family != family:
			continue
		for power in owned.add_xp(amount):
			power_leveld_up.emit(owned, power, owned.get_level(power))

func add_crystals(family: CardData.Family, amount: int) -> void:
	crystals[family] += amount
	crystals_changed.emit()
	
func get_crystals(family: CardData.Family) -> int:
	return crystals[family]
