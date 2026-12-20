class_name OwnedCard
extends RefCounted

var data: CardData
var levels: Dictionary = {}
var xp: Dictionary = {}

func _init(card: CardData) -> void:
	data = card
	for power in data.powers:
		levels[power.id] =  1
		xp[power.id] = 1
		
func get_level(power: PowerData) -> int:
	return levels[power.id]
	
func get_xp(power: PowerData) -> int:
	return levels[power.id]
	
func add_xp(amount: int) -> Array[PowerData]:
	var leveled: Array[PowerData] = []
	for power in data.powers:
		if _add_xp_to_power(power, amount):
			leveled.append(power)
	return leveled
	
func _add_xp_to_power(power: PowerData, amount:int) -> bool:
	var did_level := false
	xp[power.id] += amount
	while levels[power.id] < power.max_level():
		var needed: int = power.xp_per_level[levels[power.id] - 1]
		if xp[power.id] < needed:
			break
		xp[power.id] -= needed
		levels[power.id] += 1
		did_level = true
	if levels[power.id] >= power.max_level():
		xp[power.id] = 0
	return did_level
