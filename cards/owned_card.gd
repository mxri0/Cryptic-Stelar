class_name OwnedCard
extends RefCounted

var data: CardData
var unlocked: Array[PowerData] = []
var stacks = {}

func _init(card: CardData) -> void:
	data = card
	# first free power
	if not data.powers.is_empty():
		unlocked.append(data.powers[0])

func get_stat(power: PowerData, stat: Upgrade.Stat) -> float:
	var total = 0.0
	for up in power.upgrades:
		if up.stat == stat:
			total += up.amount * stacks.get(up.id, 0)
	return total  
