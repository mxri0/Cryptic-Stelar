class_name PowerData
extends Resource

enum Kind {ACTIVE, PASSIVE }

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var kind: Kind = Kind.PASSIVE
@export var icon: Texture2D
@export var effect_scene: PackedScene
@export var cooldown: float = 1.0
@export var projectile_count: int =1
@export var shot_delay: float = 0.05

##xp for boock

@export var xp_per_level: Array[int] = [10,25,50]

func max_level() -> int:
	return xp_per_level.size() + 1
	
	
