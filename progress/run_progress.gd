extends Node

signal xp_changed(xp: int, xp_needed: int, level: int)
signal leveled_up(new_level: int)
signal taken(up: Upgrade)

var config: ProgressConfig = load("res://progress/config.tres")


var xp := 0
var level := 1
var stacks := {}
var bonus := {}


func xp_needed(for_level: int = level) -> int:
	return roundi(config.xp_base * pow(config.xp_growth, for_level - 1))




func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_needed(), level)


func take(up: Upgrade) -> void:
	stacks[up.id] = stacks_of(up) + 1
	bonus[up.stat] = get_stat(up.stat) + up.amount
	taken.emit(up)


func stacks_of(up: Upgrade) -> int:
	return stacks.get(up.id, 0)

func get_stat(stat: Upgrade.Stat) -> float:
	return bonus.get(stat, 0.0)



func reset_run() -> void:
	xp = 0
	level = 1
	stacks.clear()
	bonus.clear()
	xp_changed.emit(xp, xp_needed(), level)
