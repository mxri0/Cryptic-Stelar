extends Node


signal xp_changed(xp: int, xp_needed: int, level: int)
signal leveled_up(new_level: int)

const XP_BASE := 20
const XP_GROWTH:= 1.3

var xp := 0
var level := 1

func xp_needed(for_level: int = level) -> int:
	return roundi(XP_BASE * pow(XP_GROWTH, for_level -1))
	
func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_needed(),level)
	
func reset_run() -> void:
	xp = 0
	level = 1
	xp_changed.emit(xp, xp_needed(), level)	
