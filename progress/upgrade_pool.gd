class_name UpgradePool
extends RefCounted

static func roll(count: int, level: int) -> Array[LevelOption]:
	var result: Array[LevelOption] = []
	var locked = _unlocks()
	var pool = _upgrades()
	
	var give_unlock = randf() < RunProgress.config.unlock_chance
	if level in RunProgress.config.unlock_levels:
		give_unlock = true
		
	
	if give_unlock and locked.size() > 0:
		result.append(locked.pick_random())
		
	while  result.size() < count and pool.size() > 0:
		var option = _pick(pool)
		result.append(option)
		pool.erase(option)
		
	return result
		
static func _unlocks() -> Array[LevelOption]:
	var list: Array[LevelOption] = []
	
	for card in CardManager.equipped_cards():
		for power in card.data.powers:
			if power in card.unlocked:
				continue
			var title = "Unlock " + power.display_name
			var unlock = func(): card.unlocked.append(power)
			list.append(LevelOption.new(title, power.description, 1.0, unlock))
	return list
	
	
static func _upgrades() -> Array[LevelOption]:
	var list: Array[LevelOption] = []
		
	#general
	for up in RunProgress.config.upgrades:
		if RunProgress.stacks_of(up) >= up.max_stacks:
			continue
		var take = func(): RunProgress.take(up)
		list.append(LevelOption.new(up.title, up.text, up.weight, take))
		
	# card powers
	for card in CardManager.equipped_cards():
		for power in card.unlocked:
			for up in power.upgrades:
				if card.stacks.get(up.id,0) >= up.max_stacks:
					continue
				var take = func(): card.take(up)
				var text = power.display_name + ": " + up.text
				list.append(LevelOption.new(up.title, text, up.weight, take))
	return list
	
static func _pick(pool: Array[LevelOption]) -> LevelOption:
	var total = 0.0
	for option in pool:
		total += option.weight
		
	var number = randf() * total
	for option in pool:
		number -= option.weight
		if number <= 0.0:
			return option
	return pool.back()

			
