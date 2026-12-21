class_name UpgradePool
extends RefCounted

static func roll(count: int) -> Array[LevelOption]:
	var pool := _all_options()
	var result: Array[LevelOption] = []
	while result.size() < count and not pool.is_empty():
		var pick := _pick(pool)
		result.append(pick)
		pool.erase(pick)
	return result

static func _all_options() -> Array[LevelOption]:
	var list: Array[LevelOption] = []
	for up in RunProgress.config.upgrades:
		if RunProgress.stacks_of(up) >= up.max_stacks:
			continue
		list.append(LevelOption.new(up.title, up.text, up.weight, func(): RunProgress.take(up)))
	return list

static  func _pick(pool: Array[LevelOption]) -> LevelOption:
	var total := 0.0
	for o in pool:
		total += o.weight
	var r := randf() * total
	for o in pool:
		r -= o.weight
		if r <= 0.0:
			return o
	return pool.back()
